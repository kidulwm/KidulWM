const std = @import("std");
const c = @import("dm").c;

/// Moon phase descriptor.
pub const Phase = struct {
    /// Fraction illuminated, 0..1.
    illumination: f64,
    /// Days since new moon, 0..29.53.
    age: f64,
    /// Phase name.
    name: []const u8,
};

/// Reference new moon: 2000-01-06 18:14 UTC.
const ref_new_moon_j2000: f64 = 2451549.2596;
const synodic_month: f64 = 29.53058867;

/// Convert Unix seconds to Julian Date.
fn unixToJulianDate(utc_s: i64) f64 {
    return @as(f64, @floatFromInt(utc_s)) / 86400.0 + 2440587.5;
}

/// Compute phase for the given Unix timestamp (UTC).
pub fn phaseForUnixSeconds(utc_s: i64) Phase {
    const jd = unixToJulianDate(utc_s);
    const days_since_ref = jd - ref_new_moon_j2000;
    const cycles = days_since_ref / synodic_month;
    const age = (cycles - std.math.floor(cycles)) * synodic_month;
    const frac = age / synodic_month;

    const angle = frac * 2.0 * std.math.pi;
    const illumination = 0.5 * (1.0 - std.math.cos(angle));

    const name = phaseName(frac);
    return .{
        .illumination = illumination,
        .age = age,
        .name = name,
    };
}

fn phaseName(frac: f64) []const u8 {
    if (frac < 0.03) return "New Moon";
    if (frac < 0.22) return "Waxing Crescent";
    if (frac < 0.28) return "First Quarter";
    if (frac < 0.47) return "Waxing Gibbous";
    if (frac < 0.53) return "Full Moon";
    if (frac < 0.72) return "Waning Gibbous";
    if (frac < 0.78) return "Last Quarter";
    if (frac < 0.97) return "Waning Crescent";
    return "New Moon";
}

/// How the moon's rim is drawn. The rim is the widget's ONLY warning channel when the
/// producer is late (Barticus, 2026-12-02: "the moon border color in the warning color is
/// more our style, simple & obvious ... the balls are too much for there"), so its width
/// and its breathing are arguments, not constants.
pub const Ring = struct {
    /// DEVICE px. The caller owns the scale (`style.lineScale`); a 1.5 authored px was a
    /// hairline on the 4K pair, where the moon is 2.6x bigger and nothing else is thin.
    border_px: f64 = 1.5,
    /// Multiplier on the rim's own alpha — the breathing warning (1.0 = steady).
    ink_alpha: f64 = 1.0,
    /// Soft halo outside the rim, in the rim's ink. 0 = none.
    glow_alpha: f64 = 0.0,
};

/// Render a moon into a Cairo context.
/// Uses a shaded-sphere look: spherical body, soft terminator, radial limb darkening.
pub fn renderMoon(cr: *c.cairo_t, cx: f64, cy: f64, r: f64, phase: Phase, outline_color: [4]f64, shadow_color: [4]f64, ring: Ring) void {
    const frac = phase.age / synodic_month;
    const phase_angle = frac * 2.0 * std.math.pi;

    const border = @max(0.5, ring.border_px);
    const gap = @max(1.0, border * 0.8);
    // Stroke centre so the rim's OUTER edge is exactly r — the varargs of the old fill
    // trick (outer disc, shadow disc at r-0.75) made a 1.5 "border" a 0.75 px hairline.
    const ring_r = r - border * 0.5;
    const body_r = @max(0.0, ring_r - border * 0.5 - gap);

    c.cairo_save(cr);

    // 0. THE BREATHING HALO — outside the rim, in the rim's own ink, so a warning reads as
    // "working on it" without a single extra colour. A radial fade, because two hard rings
    // look like a target at TV distance.
    if (ring.glow_alpha > 0.002) {
        const halo_w = @max(2.0, border * 2.0);
        const halo = c.cairo_pattern_create_radial(cx, cy, r, cx, cy, r + halo_w);
        defer c.cairo_pattern_destroy(halo);
        const a = @max(0.0, @min(1.0, ring.glow_alpha));
        c.cairo_pattern_add_color_stop_rgba(halo, 0.0, outline_color[0], outline_color[1], outline_color[2], a);
        c.cairo_pattern_add_color_stop_rgba(halo, 0.55, outline_color[0], outline_color[1], outline_color[2], a * 0.4);
        c.cairo_pattern_add_color_stop_rgba(halo, 1.0, outline_color[0], outline_color[1], outline_color[2], 0.0);
        c.cairo_set_source(cr, halo);
        c.cairo_arc(cr, cx, cy, r + halo_w, 0, 2 * std.math.pi);
        c.cairo_fill(cr);
    }

    // 1. Solid system border ring at the very outside, width asked for not assumed.
    const ink_a = outline_color[3] * @max(0.0, @min(1.0, ring.ink_alpha));
    c.cairo_set_source_rgba(cr, outline_color[0], outline_color[1], outline_color[2], ink_a);
    c.cairo_set_line_width(cr, border);
    c.cairo_arc(cr, cx, cy, ring_r, 0, 2 * std.math.pi);
    c.cairo_stroke(cr);

    // 2. Background gap ring so the moon body separates cleanly from the rim.
    c.cairo_set_source_rgba(cr, shadow_color[0], shadow_color[1], shadow_color[2], shadow_color[3]);
    c.cairo_arc(cr, cx, cy, @max(0.0, ring_r - border * 0.5), 0, 2 * std.math.pi);
    c.cairo_fill(cr);

    // 3. Moon body base (dark side).
    c.cairo_set_source_rgba(cr, shadow_color[0], shadow_color[1], shadow_color[2], shadow_color[3]);
    c.cairo_arc(cr, cx, cy, body_r, 0, 2 * std.math.pi);
    c.cairo_fill(cr);

    // 4. Lit cap as a cosine-shaped mask across the body disc.
    const terminator_x = -body_r * std.math.cos(phase_angle);
    const lit_fraction = 0.5 * (1.0 - std.math.cos(phase_angle));

    if (lit_fraction > 0.001) {
        c.cairo_save(cr);
        c.cairo_arc(cr, cx, cy, body_r, 0, 2 * std.math.pi);
        c.cairo_clip(cr);

        const soft: f64 = body_r * 0.35;
        const grad = c.cairo_pattern_create_linear(terminator_x - soft, 0.0, terminator_x + soft, 0.0);
        defer c.cairo_pattern_destroy(grad);

        if (frac < 0.5) {
            c.cairo_pattern_add_color_stop_rgba(grad, 0.0, outline_color[0], outline_color[1], outline_color[2], 0.0);
            c.cairo_pattern_add_color_stop_rgba(grad, 0.5, outline_color[0], outline_color[1], outline_color[2], outline_color[3]);
            c.cairo_pattern_add_color_stop_rgba(grad, 1.0, outline_color[0], outline_color[1], outline_color[2], outline_color[3]);
        } else {
            c.cairo_pattern_add_color_stop_rgba(grad, 0.0, outline_color[0], outline_color[1], outline_color[2], outline_color[3]);
            c.cairo_pattern_add_color_stop_rgba(grad, 0.5, outline_color[0], outline_color[1], outline_color[2], outline_color[3]);
            c.cairo_pattern_add_color_stop_rgba(grad, 1.0, outline_color[0], outline_color[1], outline_color[2], 0.0);
        }

        c.cairo_set_source(cr, grad);
        c.cairo_arc(cr, cx, cy, body_r, 0, 2 * std.math.pi);
        c.cairo_fill(cr);

        // 5. Subtle spherical shading overlay.
        const sphere = c.cairo_pattern_create_radial(cx - body_r * 0.3, cy - body_r * 0.3, 0.0, cx, cy, body_r);
        defer c.cairo_pattern_destroy(sphere);
        c.cairo_pattern_add_color_stop_rgba(sphere, 0.0, outline_color[0], outline_color[1], outline_color[2], 0.18);
        c.cairo_pattern_add_color_stop_rgba(sphere, 0.55, outline_color[0], outline_color[1], outline_color[2], 0.05);
        c.cairo_pattern_add_color_stop_rgba(sphere, 1.0, 0.0, 0.0, 0.0, 0.35);
        c.cairo_set_source(cr, sphere);
        c.cairo_arc(cr, cx, cy, body_r, 0, 2 * std.math.pi);
        c.cairo_fill(cr);

        c.cairo_restore(cr);
    }

    c.cairo_restore(cr);
}

pub fn renderMoonForBox(cr: *c.cairo_t, box: anytype, top_padding: i32, phase: Phase, outline_color: [4]f64, shadow_color: [4]f64, ring: Ring) void {
    const box_w: f64 = @floatFromInt(box.width);
    const cx = box.x + box.width / 2;
    const cy = box.y + top_padding + @divTrunc(box.height - top_padding, 4);
    const r: f64 = @min(box_w / 2.8, @as(f64, @floatFromInt(@divTrunc(box.height - top_padding, 5))));
    renderMoon(cr, @floatFromInt(cx), @floatFromInt(cy), r, phase, outline_color, shadow_color, ring);
}

/// Write a 5-phase moon test strip to the provided PNG path using Cairo.
pub fn renderMoonTestStrip(path: []const u8, outline_color: [4]f64, shadow_color: [4]f64) !void {
    const w = 900;
    const h = 140;
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, w, h) orelse return error.CairoSurfaceFailed;
    defer c.cairo_surface_destroy(surface);
    const cr = c.cairo_create(surface) orelse return error.CairoCreateFailed;
    defer c.cairo_destroy(cr);

    c.cairo_set_source_rgba(cr, 0.13, 0.14, 0.15, 1.0);
    c.cairo_paint(cr);

    const phases = [_]f64{ 0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875 };
    const step: f64 = @as(f64, w) / phases.len;
    for (phases, 0..) |frac, i| {
        const px = step * @as(f64, @floatFromInt(i)) + step / 2.0;
        const py = @as(f64, h) / 2.0;
        const r = 48.0;
        const age = frac * synodic_month;
        const illum = 0.5 * (1.0 - std.math.cos(frac * 2.0 * std.math.pi));
        const ph: Phase = .{ .illumination = illum, .age = age, .name = phaseName(frac) };
        renderMoon(cr, px, py, r, ph, outline_color, shadow_color, .{ .border_px = 2.0 });
    }

    _ = c.cairo_surface_write_to_png(surface, path.ptr);
}

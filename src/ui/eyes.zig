// SPDX-License-Identifier: GPL-3.0-or-later
// Bob's eyes — vendored from kbrain/src/ui/Renderer.zig:184 (the top of the bobPI
// app, the face Barticus already knows).
//
// Two whispy almond outlines. Blink closes on the butterfly phase — one slow turn
// per 60 seconds, a narrow window at the sine crest. Gaze drifts on slower sines,
// thinking narrows the eyes, typing drops the gaze.
//
// VENDORED, never a shared lib. Same rule as bobs_dot.zig: the caller passes its
// own cairo namespace, so this file has ZERO cross-repo coupling and one copy per
// app. The constants below are NOT ours to improve — they match kbrain to the
// pixel so the two faces agree until docket #55 (overlay Bob) replaces one with
// the other. That duplication is scheduled death, not drift: record the hand-off
// in docs/law/assistant-eyes.md when the overlay lands.

const std = @import("std");

/// One frame of the face's expression, derived from the butterfly phase.
/// Everything the eye needs is a pure function of (phase, thinking, typing) —
/// no stored animation state, so the eyes cannot drift, and cannot die across a
/// suspend: the phase is recomputed from the clock every time.
pub const Pose = struct {
    /// Vertical openness: 1.0 open, ~0.15 at the blink crest, 0.55 thinking.
    open: f64,
    /// Pupil offset in unscaled px (gaze drift).
    gaze_x: f64,
    gaze_y: f64,

    pub fn eql(a: Pose, b: Pose, eps: f64) bool {
        return @abs(a.open - b.open) < eps and
            @abs(a.gaze_x - b.gaze_x) < eps and
            @abs(a.gaze_y - b.gaze_y) < eps;
    }
};

/// The blink window. One lid-close per 60s turn, brief, at the crest of the sine.
/// Kept as a named constant because the tick predicate needs to know when a
/// frame is worth re-rendering without recomputing the pose twice.
pub const BLINK_CREST: f64 = 0.985;
pub const THINK_SQUINT: f64 = 0.55;
pub const TYPING_GAZE_DROP: f64 = 3.0;

/// Full width of the pair at scale 1.0: (2 * eye_sep) + eye_w. THE SIZING LAW —
/// a peek cell narrower than this clips the outer wing of each eye, and a peek
/// cell that clips an eye looks broken, not tight. The AI segment's inner width
/// is 270 (280 - 2*5 inset), so scale must stay <= 0.9; 0.85 gives 255 and a
/// clean 7px margin each side.
pub const PAIR_W: f64 = 2.0 * 105.0 + 90.0;

pub fn pose(phase: f64, thinking: bool, typing: bool) Pose {
    const blink_wave = @sin(phase);
    const openness: f64 = if (blink_wave > BLINK_CREST) 0.15 else 1.0;
    const squint: f64 = if (thinking) THINK_SQUINT else 1.0;
    return .{
        .open = openness * squint,
        // Gaze drift — slow figure wander on a third of the phase.
        .gaze_x = @sin(phase * 0.37) * 4.0,
        .gaze_y = @cos(phase * 0.23) * 1.5 + (if (typing) TYPING_GAZE_DROP else 0.0),
    };
}

/// Draw the pair at (cx, cy). `scale` multiplies every geometric constant so the
/// same face serves a 280px pill peek and a full-screen overlay.
pub fn drawEyes(
    comptime c: type,
    cr: *c.cairo_t,
    cx: f64,
    cy: f64,
    gold: [4]f64,
    phase: f64,
    thinking: bool,
    typing: bool,
    scale: f64,
) void {
    const p = pose(phase, thinking, typing);
    const open_f = p.open;

    const eye_sep: f64 = 105.0 * scale;
    const eye_w: f64 = 90.0 * scale;
    const eye_h: f64 = 52.0 * scale * open_f;

    var side_i: usize = 0;
    while (side_i < 2) : (side_i += 1) {
        const side: f64 = if (side_i == 0) -1.0 else 1.0;
        const ex = cx + side * eye_sep;

        // Whispy almond outline (two arcs), squashed vertically by openness.
        c.cairo_save(cr);
        c.cairo_translate(cr, ex, cy);
        c.cairo_scale(cr, 1.0, @max(0.08, open_f));
        c.cairo_translate(cr, -ex, -cy);
        c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 0.85);
        c.cairo_set_line_width(cr, 2.0 * scale);
        c.cairo_new_path(cr);
        c.cairo_move_to(cr, ex - eye_w * 0.5, cy);
        c.cairo_curve_to(cr, ex - eye_w * 0.25, cy - eye_h, ex + eye_w * 0.25, cy - eye_h, ex + eye_w * 0.5, cy);
        c.cairo_curve_to(cr, ex + eye_w * 0.25, cy + eye_h, ex - eye_w * 0.25, cy + eye_h, ex - eye_w * 0.5, cy);
        c.cairo_stroke(cr);
        c.cairo_restore(cr);

        // Pupil — scaled to the bigger eye.
        if (open_f > 0.3) {
            c.cairo_new_path(cr);
            c.cairo_arc(cr, ex + p.gaze_x * 2.2 * scale, cy + p.gaze_y * 2.2 * scale, 12.0 * scale, 0, 2.0 * std.math.pi);
            c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 0.85 * open_f);
            c.cairo_fill(cr);
        }
    }
}

/// House cairo gold — #948e7b, the same value as PILL_GOLD in users_bar.zig and
/// the crumb colour in bobs_dot.zig. One gold, three files, on purpose.
pub const GOLD: [4]f64 = .{
    148.0 / 255.0,
    142.0 / 255.0,
    123.0 / 255.0,
    1.0,
};

// ── Standalone render harness (house pattern: static PNG beats a VM reboot) ──
// Renders a strip of phases onto one dark surface and counts lit pixels per
// cell, so the geometry is checked by NUMBERS as well as by eye.
pub fn renderTestStrip(comptime c: type, path: [*:0]const u8) !void {
    const cells = 6;
    // Cell must be wider than PAIR_W*scale or the eyes bleed into the neighbour
    // and the strip reads as "one eye, a stray line" — a harness lie, not a
    // drawing fault. 340 = 300 pair + 20 margin each side.
    const cell_w: c_int = 340;
    const cell_h: c_int = 220;
    const w = cell_w * cells;
    const h = cell_h;

    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, w, h) orelse return error.OutOfMemory;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return error.CairoSurface;
    }
    defer c.cairo_surface_destroy(surface);
    const cr = c.cairo_create(surface) orelse return error.CairoContext;
    defer c.cairo_destroy(cr);

    // Backdrop: the house track fill, so the gold reads exactly as it will on the bar.
    c.cairo_set_source_rgb(cr, 10.0 / 255.0, 10.0 / 255.0, 10.0 / 255.0);
    c.cairo_paint(cr);

    // Phases chosen to hit every branch: rest, mid-drift, blink crest, trough,
    // and a thinking frame (squint) so the difference is visible side by side.
    const phases = [cells]f64{ 0.0, 0.9, 1.7, std.math.pi * 0.5, std.math.pi * 1.5, 3.4 };
    const thinking = [cells]bool{ false, false, false, false, false, true };

    var counts = [cells]usize{ 0, 0, 0, 0, 0, 0 };
    var i: usize = 0;
    while (i < cells) : (i += 1) {
        const cx = @as(f64, @floatFromInt(@as(c_int, @intCast(i)) * cell_w)) + @as(f64, cell_w) * 0.5;
        const cy = @as(f64, cell_h) * 0.5;
        drawEyes(c, cr, cx, cy, GOLD, phases[i], thinking[i], false, 1.0);
    }

    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
    const stride = c.cairo_image_surface_get_stride(surface);
    // Count gold-ish pixels per cell (ARGB32 little-endian: B,G,R,A in memory).
    i = 0;
    while (i < cells) : (i += 1) {
        const x0: usize = i * @as(usize, @intCast(cell_w));
        const x1 = x0 + @as(usize, @intCast(cell_w));
        var y: usize = 0;
        while (y < @as(usize, @intCast(h))) : (y += 1) {
            const row = data + y * @as(usize, @intCast(stride));
            var x = x0;
            while (x < x1) : (x += 1) {
                const px = row + x * 4;
                if (px[0] > 40 or px[1] > 40 or px[2] > 40) counts[i] += 1;
            }
        }
    }

    std.debug.print("eyes test strip: {d} cells @ {d}x{d}\n", .{ cells, cell_w, cell_h });
    for (counts, 0..) |n, k| {
        std.debug.print("  cell {d}  phase {d:.2}  thinking={}  lit px {d}\n", .{ k, phases[k], thinking[k], n });
    }
    const blink = counts[3];
    const rest = counts[0];
    const squint = counts[5];
    std.debug.print("  blink crest {d} < rest {d} ? {}\n", .{ blink, rest, blink < rest });
    std.debug.print("  thinking {d} < rest {d} ? {}\n", .{ squint, rest, squint < rest });

    if (c.cairo_surface_write_to_png(surface, path) != c.CAIRO_STATUS_SUCCESS) return error.PngWrite;
    std.debug.print("  wrote {s}\n", .{path});

    if (!(blink < rest)) return error.BlinkNotClosed;
    if (!(squint < rest)) return error.SquintNotVisible;
}

comptime {
    // Force analysis of the un-wired render path: Zig type-checks a struct's
    // decls lazily, so a typo inside drawEyes would otherwise surface at the
    // first runtime frame instead of at build time.
    _ = pose;
}

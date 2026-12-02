// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for the usersBar (the five pills) — pixels, no compositor, no seat.
//
//   zig build usersbar-test
//
// Proves, with the real paint pass (users_bar.UsersBar.renderCard) and no copy of it:
//
//   1. THE TRACK IS THE BROWSER'S HEIGHT. Boot 33 (Barticus): "we need to make the
//      usersBar the same size as the browsers searchBar" — the browser's address bar is
//      authored at 80 logical px, and kwidgets.BAR_TRACK_H is the one constant both the
//      bar and the kwidget pair's seat read. 56 -> 80 is checked here as a number.
//   2. THE LABEL FITS ITS PILL AT THE BIGGER TYPE. "bigger text for Granny on the pills"
//      must not become clipped text: every label is measured with the SAME font and size
//      the bar paints (users_bar.pillFont) and must clear the pill's inside width.
//   3. THE PILL PAIR STILL CLEARS THE TRACK. Inset 5 top and bottom, so the stadium's
//      radius is (80 - 10) / 2 and the label's cap height fits inside it.
//
// Writes /tmp/usersbar_1080.png and /tmp/usersbar_1080_2x.png so a human can look.
const std = @import("std");
const c = @import("dm").c;
const Style = @import("core/style.zig").Style;
const ub = @import("ui/users_bar.zig");
const kw = @import("ui/kwidgets.zig");

const LABEL_MARGIN: f64 = 12.0; // logical px of air each side of a label, minimum

/// Leftmost/rightmost non-background pixel in one scanline — how the harness proves a
/// DRAWN edge (the track's own border) instead of re-reading the number it drew from.
fn rowInkX(surface: *c.cairo_surface_t, y: usize) struct { x0: usize, x1: usize, n: usize } {
    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse return .{ .x0 = 0, .x1 = 0, .n = 0 };
    const stride: usize = @intCast(c.cairo_image_surface_get_stride(surface));
    const W: usize = @intCast(c.cairo_image_surface_get_width(surface));
    var x0: usize = W;
    var x1: usize = 0;
    var n: usize = 0;
    var x: usize = 0;
    while (x < W) : (x += 1) {
        const i = y * stride + x * 4;
        const b: i32 = data[i]; // cairo ARGB32 is BGRA in memory on little-endian
        const g: i32 = data[i + 1];
        const r: i32 = data[i + 2];
        // the harness's glass is 0.055/0.055/0.065 -> 14,14,17
        if (@abs(r - 14) > 6 or @abs(g - 14) > 6 or @abs(b - 17) > 6) {
            n += 1;
            if (x < x0) x0 = x;
            if (x > x1) x1 = x;
        }
    }
    return .{ .x0 = x0, .x1 = x1, .n = n };
}

fn render(w: usize, h: usize, s: i32, path: [:0]const u8, style_: Style) !void {
    const sf: f64 = @floatFromInt(s);
    const pw: i32 = @intCast(w * @as(usize, @intCast(s)));
    const ph: i32 = @intCast(h * @as(usize, @intCast(s)));

    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, pw, ph) orelse return error.NoSurface;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) return error.BadSurface;
    const cr = c.cairo_create(surface) orelse return error.NoContext;
    defer c.cairo_destroy(cr);

    // The glass the card sits on.
    c.cairo_set_source_rgb(cr, 0.055, 0.055, 0.065);
    c.cairo_paint(cr);

    var bar = ub.UsersBar{};
    bar.renderCard(cr, @floatFromInt(pw), @floatFromInt(ph), style_, sf);

    // ── 1. the track is the browser's 80, and it is dead-centre ──
    if (kw.BAR_TRACK_H != 80.0) return error.TrackNotBrowserHeight;
    const track_top_logical = ub.UsersBar.trackTopLogical(@floatFromInt(h));
    const want_top = (@as(f64, @floatFromInt(h)) - kw.BAR_TRACK_H) * 0.5;
    if (@abs(track_top_logical - want_top) > 1e-9) return error.TrackNotCentred;

    // ── 2. every label fits its pill at the painted type size ──
    const w_log: f64 = @floatFromInt(w);
    const pill_w_logical = ub.segmentWidth(w_log) - 2.0 * ub.PILL_INSET;
    const font = ub.pillFont(style_, sf);
    c.cairo_select_font_face(cr, "Fantasque Sans Mono", c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);
    c.cairo_set_font_size(cr, font);

    var widest: f64 = 0.0;
    var widest_label: [:0]const u8 = "";
    var i: usize = 0;
    while (i < ub.PILL_COUNT) : (i += 1) {
        const label = ub.appLabel(ub.appFromIndex(i));
        var ext: c.cairo_text_extents_t = undefined;
        c.cairo_text_extents(cr, label.ptr, &ext);
        if (ext.width > widest) {
            widest = ext.width;
            widest_label = label;
        }
    }
    // extents are in device px at this point (cairo's CTM is 1:1 here), so compare in
    // logical px — the pill width is authored in logical px.
    const widest_logical = widest / sf;
    if (widest_logical + 2.0 * LABEL_MARGIN > pill_w_logical) return error.LabelOverflowsPill;

    // ── 3. the pill is a stadium inside the track, type inside the stadium ──
    const pill_h_logical = kw.BAR_TRACK_H - 2.0 * ub.PILL_INSET;
    var ext2: c.cairo_text_extents_t = undefined;
    c.cairo_text_extents(cr, "Library", &ext2);
    if ((ext2.height / sf) > pill_h_logical - 2.0) return error.TypeTallerThanPill;

    // ── 4. THE LENGTH IS THE BROWSER'S — measured on the pixels, not read off a
    // constant. kidul-browser authors its searchbar as `w * 0.80`, so the track's two
    // drawn edges must land where the browser's bar edges land. (Boot 34: "the usersBar
    // can be a little longer — the same overall length as the Browsers searchBar".)
    {
        const want_w = w_log * 0.80;
        const want_x0 = (w_log - want_w) * 0.5 * sf;
        const row_y: f64 = (track_top_logical + kw.BAR_TRACK_H * 0.5) * sf;
        const got = rowInkX(surface, @intFromFloat(row_y));
        const got_x0: f64 = @floatFromInt(got.x0);
        const got_w: f64 = @as(f64, @floatFromInt(got.x1)) - got_x0 + 1.0;
        if (@abs(got_x0 - want_x0) > 2.0 * sf) return error.TrackNotAtBrowserX;
        if (@abs(got_w - want_w * sf) > 4.0 * sf) return error.TrackNotBrowserWidth;
        std.debug.print(
            "  track pixels: x {d:.0}..{d:.0} = {d:.0}px wide (browser's {d:.0}px at x {d:.0})\n",
            .{ got_x0 / sf, (got_x0 + got_w) / sf, got_w / sf, want_w, want_x0 / sf },
        );
    }

    // ── 4b. THE FIVE PILLS CARRY FIVE TONES (Barticus, boot 34: "too much of the
    // same color ... the actual pills themselves need a bit of color"). Measured on
    // the pixels: read the mean of a patch inside each inner pill (left of the label),
    // then prove three things — every pill differs from the track's own fill, the five
    // differ from EACH OTHER, and the focused pill is the brightest of the five (one
    // hue, two levels: docs/law/theme.md — focus is the same colour, brighter, never a
    // different one).
    {
        c.cairo_surface_flush(surface);
        const tdata = c.cairo_image_surface_get_data(surface) orelse return error.NoPixelsHere;
        const tst: usize = @intCast(c.cairo_image_surface_get_stride(surface));
        const track_w_px = ub.trackWidth(w_log) * sf;
        const track_x0_px = (@as(f64, @floatFromInt(pw)) - track_w_px) * 0.5;
        const seg_px = track_w_px / @as(f64, @floatFromInt(ub.PILL_COUNT));
        const patch_cy: f64 = (track_top_logical + kw.BAR_TRACK_H * 0.5) * sf;
        var means: [ub.PILL_COUNT][3]f64 = undefined;
        var lum: [ub.PILL_COUNT]f64 = undefined;
        for (0..ub.PILL_COUNT) |pi| {
            const px_c = track_x0_px + (@as(f64, @floatFromInt(pi)) + 0.5) * seg_px - seg_px * 0.34;
            const x0p: usize = @intFromFloat(px_c - 4.0);
            const y0p: usize = @intFromFloat(patch_cy - 4.0);
            var acc: [3]f64 = .{ 0, 0, 0 };
            var n: f64 = 0;
            var dy: usize = 0;
            while (dy < 8) : (dy += 1) {
                var dx: usize = 0;
                while (dx < 8) : (dx += 1) {
                    const ii = (y0p + dy) * tst + (x0p + dx) * 4;
                    acc[0] += @floatFromInt(tdata[ii + 2]); // BGRA in memory
                    acc[1] += @floatFromInt(tdata[ii + 1]);
                    acc[2] += @floatFromInt(tdata[ii]);
                    n += 1.0;
                }
            }
            means[pi] = .{ acc[0] / n, acc[1] / n, acc[2] / n };
            lum[pi] = 0.2126 * means[pi][0] + 0.7152 * means[pi][1] + 0.0722 * means[pi][2];
            std.debug.print("  pill {d} ({s}): rgb {d:.0},{d:.0},{d:.0}  luminance {d:.1}\n", .{
                pi, ub.appLabel(ub.appFromIndex(pi)), means[pi][0], means[pi][1], means[pi][2], lum[pi],
            });
        }
        // a) never the bare track fill under a pill
        for (0..ub.PILL_COUNT) |pi| {
            if (@abs(means[pi][0] - 10.0) < 2.0 and @abs(means[pi][1] - 10.0) < 2.0 and @abs(means[pi][2] - 10.0) < 2.0) {
                return error.PillWearsNoTone;
            }
        }
        // b) five tones, not one tone five times
        for (0..ub.PILL_COUNT) |pa| {
            for (pa + 1..ub.PILL_COUNT) |pb2| {
                var dmax: f64 = 0;
                for (0..3) |ch| dmax = @max(dmax, @abs(means[pa][ch] - means[pb2][ch]));
                if (dmax < 8.0) return error.PillsShareOneTone;
            }
        }
        // c) the focused pill (Library, centre) is the brightest — same hue, brighter
        const focus_i = ub.displayIndex(.library);
        for (0..ub.PILL_COUNT) |pi| {
            if (pi == focus_i) continue;
            if (lum[focus_i] <= lum[pi] + 2.0) return error.FocusNotBrighterThanIdle;
        }
    }

    // ── 5. THE HOME FACE — the top third's middle column: dead-centre horizontally,
    // centred in the band above the CFC'd bar, with the logo room left above it.
    {
        const h_log: f64 = @floatFromInt(h);
        const band_h = ub.UsersBar.trackTopLogical(h_log);
        const fr = ub.homeFaceRect(w_log, h_log);
        if (@abs((fr.x * 2.0 + fr.w) - w_log) > 0.5) return error.FaceNotCentredX;
        if (@abs((fr.y) - (band_h - (fr.y + fr.h))) > 0.5) return error.FaceNotCentredInBand;
        if (@abs(fr.y - ub.HOME_FACE_LOGO_ROOM) > 0.5) return error.FaceLogoRoomWrong;
        if (fr.y + fr.h >= band_h) return error.FaceEntersTheBar;
        // Draw it exactly as the node does: the pill's face at .attend, the FIRST
        // attempt restored (see homeFaceRect's accidental-perfect law).
        const eyes = @import("ui/eyes.zig");
        const fit = @min(fr.w / eyes.PAIR_W, fr.h / eyes.PAIR_H);
        const fcx: f64 = (fr.x + fr.w * 0.5) * sf;
        const fcy: f64 = (fr.y + fr.h * 0.5) * sf;
        eyes.drawEyes(c, cr, fcx, fcy, eyes.GOLD, 0.33, .attend, 0.0, false, fit * sf);
        std.debug.print(
            "  home face: box {d:.0}x{d:.0} at ({d:.0},{d:.0}) — {d:.0}px of logo room above, {d:.0}px to the bar\n",
            .{ fr.w, fr.h, fr.x, fr.y, fr.y, band_h - (fr.y + fr.h) },
        );

        // WITNESS 1 — it is the BOBPI shape, not the pill's: no EYE_SHRINK, so the ink
        // FILLS the box (before this carve it filled 90% of it).
        c.cairo_surface_flush(surface);
        {
            const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
            const st: usize = @intCast(c.cairo_image_surface_get_stride(surface));
            const W: usize = @intCast(c.cairo_image_surface_get_width(surface));
            const H: usize = @intCast(c.cairo_image_surface_get_height(surface));
            const x0: usize = @intFromFloat(@max(0.0, fr.x * sf));
            const x1: usize = @intFromFloat(@min(@as(f64, @floatFromInt(W)) - 1.0, (fr.x + fr.w) * sf));
            const y0: usize = @intFromFloat(@max(0.0, fr.y * sf));
            const y1: usize = @intFromFloat(@min(@as(f64, @floatFromInt(H)) - 1.0, (fr.y + fr.h) * sf));
            var ink_lo: usize = W;
            var ink_hi: usize = 0;
            var yy = y0;
            while (yy <= y1) : (yy += 1) {
                var xx = x0;
                while (xx <= x1) : (xx += 1) {
                    const ip = yy * st + xx * 4;
                    if (@abs(@as(i32, data[ip + 2]) - 14) > 6 or @abs(@as(i32, data[ip]) - 16) > 6) {
                        if (xx < ink_lo) ink_lo = xx;
                        if (xx > ink_hi) ink_hi = xx;
                    }
                }
            }
            const ink_w: f64 = @floatFromInt(ink_hi - ink_lo + 1);
            std.debug.print("  home face ink: {d:.0}px in a {d:.0}px box (the 0.9 pair is the look)\n", .{ ink_w / sf, fr.w });
            // WITNESS 1 — the shrink is PART of the hit: the ink fills 90% of the box,
            // not all of it. If someone "fixes" the shrink away, this fails.
            if (@abs(ink_w / sf - 0.90 * fr.w) > 0.03 * fr.w) return error.FaceLostTheShrink;

            // WITNESS 2 — the nose is the PILL's, by POSITION: its softer stroke hangs
            // from 4.5 units under the eye centre to 15 (bobPI's L lives at 44..69,
            // far lower). Probe the ±30-unit gap between the eyes' inner wings.
            var nose_lo: usize = y1;
            var nose_hi: usize = 0;
            var seen = false;
            var xx = @as(usize, @intFromFloat(fcx - 30.0 * fit * sf));
            const gx1: usize = @intFromFloat(fcx + 30.0 * fit * sf);
            while (xx <= gx1) : (xx += 1) {
                var yy2 = y0;
                while (yy2 <= y1) : (yy2 += 1) {
                    const ii = yy2 * st + xx * 4;
                    if (@abs(@as(i32, data[ii + 2]) - 14) > 6 or @abs(@as(i32, data[ii]) - 16) > 6) {
                        // MIN/MAX across every column: the foot of the L hangs LEFT of
                        // the stroke, so "first hit in the leftmost column" reads the
                        // foot (y+60) and calls a bobPI nose a pill one.
                        if (yy2 < nose_lo) nose_lo = yy2;
                        if (yy2 > nose_hi) nose_hi = yy2;
                        seen = true;
                    }
                }
            }
            if (!seen) return error.NoseMissing;
            const nose_top_u: f64 = (@as(f64, @floatFromInt(nose_lo)) - fcy) / (fit * sf);
            const nose_bot_u: f64 = (@as(f64, @floatFromInt(nose_hi)) - fcy) / (fit * sf);
            std.debug.print("  home face nose: ink {d:.1}..{d:.1} units under the eye centre (pill 4..14)\n", .{ nose_top_u, nose_bot_u });
            if (nose_top_u < 1.5 or nose_top_u > 9.0) return error.NoseNotThePillOne;
            if (nose_bot_u < 9.0 or nose_bot_u > 22.0) return error.NoseNotThePillOne;
        }
    }

    c.cairo_surface_flush(surface);
    _ = c.cairo_surface_write_to_png(surface, path.ptr);
    c.cairo_surface_destroy(surface);

    std.debug.print(
        "wrote {s} — {d}x{d} @{d}x | track {d:.0}px (browser parity), track W {d:.0}px of {d:.0}, pill {d:.0}px, type {d:.1}px, widest label '{s}' {d:.1}px in {d:.0}px\n",
        .{ path, w, h, s, kw.BAR_TRACK_H, ub.trackWidth(w_log), w_log, pill_h_logical, font / sf, widest_label, widest_logical, pill_w_logical },
    );
}

pub fn main() !void {
    const style_ = Style{};
    try render(1920, 1080, 1, "/tmp/usersbar_1080.png", style_);
    try render(1920, 1080, 2, "/tmp/usersbar_1080_2x.png", style_);
    std.debug.print("usersBar: same as the browser's searchbar and readable at Granny size\n", .{});
}

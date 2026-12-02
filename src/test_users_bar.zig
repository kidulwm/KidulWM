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

    const w_log: f64 = @floatFromInt(w);

    // ── 1b. THE MIRROR — the focused app's bar, ONE SIZE for every bar ──
    // (users-home.md §4; Barticus 2026-12-03: same height, same pill size, length by
    // pill count.) Proven by number for all five apps, not just the one on glass.
    inline for ([_]ub.UsersBarApp{ .ai, .games, .library, .search, .signin }) |app| {
        const labels = ub.mirrorPillLabels(app);
        const r = ub.mirrorRect(app, w_log, @floatFromInt(h));
        const want_w = ub.PILL_SEG_W * @as(f64, @floatFromInt(labels.len));
        if (@abs(r.w - want_w) > 1e-9) return error.MirrorWrongLength;
        if (@abs(r.h - ub.PILL_TRACK_H) > 1e-9) return error.MirrorWrongHeight;
        if (@abs(r.x + r.w * 0.5 - w_log * 0.5) > 1e-9) return error.MirrorNotCentred;
        if (r.y <= track_top_logical + kw.BAR_TRACK_H) return error.MirrorNotBelowTheBar;
        const want_y = track_top_logical + kw.BAR_TRACK_H + ub.MIRROR_GAP;
        if (@abs(r.y - want_y) > 1e-9) return error.MirrorWrongOffset;
    }
    std.debug.print("mirror: ai {d:.0}px / games {d:.0} / library {d:.0} / search {d:.0} / signin {d:.0} wide, all {d:.0} high, gap {d:.0}\n", .{
        ub.mirrorRect(.ai, w_log, @floatFromInt(h)).w,
        ub.mirrorRect(.games, w_log, @floatFromInt(h)).w,
        ub.mirrorRect(.library, w_log, @floatFromInt(h)).w,
        ub.mirrorRect(.search, w_log, @floatFromInt(h)).w,
        ub.mirrorRect(.signin, w_log, @floatFromInt(h)).w,
        ub.PILL_TRACK_H,
        ub.MIRROR_GAP,
    });

    // ── 2. every label fits its pill at the painted type size ──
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

    // ── 4b. COLOUR IS THE FOCUS, AND NOTHING ELSE IS COLOURED (Barticus, boot 34:
    // "THE NON FOCUSED PILLS are not actually pills — they are blank with the TEXT
    // ONLY showing ... the colour comes in ONLY when the pill is in focus"). Measured
    // on the pixels: a patch inside each pill's body, left of its label. The four idle
    // segments must be the TRACK's own fill — no pill is drawn on them at all — and
    // the focused one must be lifted visibly off it. A second witness reads the LABEL
    // ink colour: idle words are the track border's grey, not a tone.
    {
        c.cairo_surface_flush(surface);
        const tdata = c.cairo_image_surface_get_data(surface) orelse return error.NoPixelsHere;
        const tst: usize = @intCast(c.cairo_image_surface_get_stride(surface));
        const track_w_px = ub.trackWidth(w_log) * sf;
        const track_x0_px = (@as(f64, @floatFromInt(pw)) - track_w_px) * 0.5;
        const seg_px = track_w_px / @as(f64, @floatFromInt(ub.PILL_COUNT));
        const patch_cy: f64 = (track_top_logical + kw.BAR_TRACK_H * 0.5) * sf;
        const focus_i = ub.displayIndex(.library);
        var means: [ub.PILL_COUNT][3]f64 = undefined;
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
            std.debug.print("  pill {d} ({s}): rgb {d:.0},{d:.0},{d:.0}{s}\n", .{
                pi, ub.appLabel(ub.appFromIndex(pi)), means[pi][0], means[pi][1], means[pi][2],
                if (pi == focus_i) "  <- focused (the tone lives here)" else "  (blank: the track shows through)",
            });
        }
        // a) every IDLE pill is blank: the track's #0a0a0a, nothing else
        for (0..ub.PILL_COUNT) |pi| {
            if (pi == focus_i) continue;
            for (0..3) |ch| {
                if (@abs(means[pi][ch] - 10.0) > 3.0) return error.IdlePillWearsColour;
            }
        }
        // b) the FOCUSED pill carries the colour, and it is not the track
        var dmax: f64 = 0;
        for (0..3) |ch| dmax = @max(dmax, @abs(means[focus_i][ch] - 10.0));
        if (dmax < 8.0) return error.FocusedPillIsBlank;
        std.debug.print("  focused pill lifts {d:.0} levels off the track — colour is the focus\n", .{dmax});

        // c) an idle LABEL is the track border's grey (#4d4a40 = 77,74,64), never a
        // tone: the whole idle pill is the word, and the word is the bar's own colour.
        {
            const seg_i = ub.displayIndex(.games);
            const sx0: usize = @intFromFloat(track_x0_px + @as(f64, @floatFromInt(seg_i)) * seg_px + 20.0 * sf);
            const sx1: usize = @intFromFloat(track_x0_px + @as(f64, @floatFromInt(seg_i + 1)) * seg_px - 20.0 * sf);
            const sy0: usize = @intFromFloat((track_top_logical + 10.0) * sf);
            const sy1: usize = @intFromFloat((track_top_logical + kw.BAR_TRACK_H - 10.0) * sf);
            var best: [3]i32 = .{ 0, 0, 0 };
            var best_l: f64 = -1.0;
            var yy = sy0;
            while (yy <= sy1) : (yy += 1) {
                var xx = sx0;
                while (xx <= sx1) : (xx += 1) {
                    const ii = yy * tst + xx * 4;
                    const r: i32 = tdata[ii + 2];
                    const g: i32 = tdata[ii + 1];
                    const b: i32 = tdata[ii];
                    const l = 0.2126 * @as(f64, @floatFromInt(r)) + 0.7152 * @as(f64, @floatFromInt(g)) + 0.0722 * @as(f64, @floatFromInt(b));
                    if (l > best_l) {
                        best_l = l;
                        best = .{ r, g, b };
                    }
                }
            }
            std.debug.print("  idle label ink: rgb {d},{d},{d} (the border's 77,74,64)\n", .{ best[0], best[1], best[2] });
            if (@abs(best[0] - 77) > 14 or @abs(best[1] - 74) > 14 or @abs(best[2] - 64) > 14) return error.IdleLabelIsNotTheBorderColour;
        }
    }

    // ── 5. THE HOME FACE — px for px with the bobPI app (Barticus, boot 34: "that is
    // the only nice one ... match the face in the BobPi app px for px ... if it needs
    // to be bigger we do that after we get it correct first"). Dead-centre on the
    // output, centred in the band above the CFC'd bar, logo room above it — and the
    // box IS the reference's footprint, not a fit that fills the band (that fit grew a
    // 784px face on 1080p: "WAY TOO BIG").
    {
        const h_log: f64 = @floatFromInt(h);
        const band_h = ub.UsersBar.trackTopLogical(h_log);
        const fr = ub.homeFaceRect(w_log, h_log);
        if (@abs((fr.x * 2.0 + fr.w) - w_log) > 0.5) return error.FaceNotCentredX;
        if (@abs((fr.y) - (band_h - (fr.y + fr.h))) > 0.5) return error.FaceNotCentredInBand;
        if (fr.y < ub.HOME_FACE_LOGO_ROOM) return error.FaceLogoRoomWrong;
        if (fr.y + fr.h >= band_h) return error.FaceEntersTheBar;

        const eyes = @import("ui/eyes.zig");
        // PX FOR PX: the box is the bobPI footprint at the reference scale.
        if (@abs(fr.w - eyes.BOBPI_W * eyes.BOBPI_SCALE) > 0.5) return error.FaceNotPxForPx;
        if (@abs(fr.h - eyes.BOBPI_FACE_H * eyes.BOBPI_SCALE) > 0.5) return error.FaceNotPxForPx;

        // Draw it EXACTLY as the node does: the same box helper, and the node's buffer
        // IS this box — a translate is the only difference.
        c.cairo_save(cr);
        c.cairo_translate(cr, fr.x * sf, fr.y * sf);
        const fs = eyes.drawFaceBobPiInBox(c, cr, fr.w * sf, fr.h * sf, eyes.GOLD, 0.33, false, false, eyes.BOBPI_SCALE * sf);
        c.cairo_restore(cr);
        if (@abs(fs - eyes.BOBPI_SCALE * sf) > 1e-9) return error.FaceNotPxForPx;

        const fcx: f64 = fr.x * sf + fr.w * sf * 0.5;
        const fcy: f64 = fr.y * sf + eyes.BOBPI_EYE_FROM_TOP * fs;
        std.debug.print(
            "  home face: box {d:.0}x{d:.0} at ({d:.0},{d:.0}) — the bobPI footprint at {d:.2}x, {d:.0}px of air to the bar\n",
            .{ fr.w, fr.h, fr.x, fr.y, fs / sf, band_h - (fr.y + fr.h) },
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
            std.debug.print("  home face ink: {d:.0}px of the {d:.0}px footprint (bobPI: no shrink, ink fills it)\n", .{ ink_w / sf, fr.w });
            // WITNESS 1 — the pair is the REFERENCE pair: uncut, so the ink spans the
            // footprint (300 units + a 1px stroke) edge to edge. EYE_SHRINK would leave
            // it at 90% — that is the pill's face, and it is not what the home wears.
            if (@abs(ink_w / sf - eyes.BOBPI_W * (fs / sf)) > 0.04 * eyes.BOBPI_W) return error.FaceIsNotTheBobPiPair;

            // WITNESS 2 — the nose is bobPI's L-STROKE, by POSITION: it hangs from 44
            // units under the eye centre to ~66 (drop 44 + curl), where the pill's
            // softer hook lived at 4.5..14. Probe the ±30-unit gap between the eyes'
            // inner wings (which end at 60 units), so only nose ink can be found.
            var nose_lo: usize = y1;
            var nose_hi: usize = 0;
            var seen = false;
            var xx = @as(usize, @intFromFloat(fcx - 30.0 * fs));
            const gx1: usize = @intFromFloat(fcx + 30.0 * fs);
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
            const nose_top_u: f64 = (@as(f64, @floatFromInt(nose_lo)) - fcy) / fs;
            const nose_bot_u: f64 = (@as(f64, @floatFromInt(nose_hi)) - fcy) / fs;
            std.debug.print("  home face nose: ink {d:.1}..{d:.1} units under the eye centre (bobPI's L: 44..66)\n", .{ nose_top_u, nose_bot_u });
            if (nose_top_u < 40.0 or nose_top_u > 48.0) return error.NoseIsNotTheBobPiStroke;
            if (nose_bot_u < 58.0 or nose_bot_u > 72.0) return error.NoseIsNotTheBobPiStroke;
        }
    }

    // ── 6. THE THIRD EYE — the master emblem on Bob's brow ──
    // Barticus 2026-12-02, on the glass: "we give you the indian 3rd eye dot with the
    // logo so it would need to be a little smaller & just above the eyes". The art is
    // DATA (src/ui/emblem.zig: embedded, decoded by cairo, theme-immune); this proves
    // the PLACEMENT — its own ink, its own emerald, the keyhole CUT, dead-centre, and
    // its point sitting just above the lids (not floating in the air above the face).
    c.cairo_surface_flush(surface);
    {
        const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
        const st: usize = @intCast(c.cairo_image_surface_get_stride(surface));
        const W: usize = @intCast(c.cairo_image_surface_get_width(surface));
        const H: usize = @intCast(c.cairo_image_surface_get_height(surface));
        const h_log: f64 = @floatFromInt(h);
        const fr = ub.homeFaceRect(w_log, h_log);
        const want_cy = ub.markCentreY(fr); // one arithmetic: the painter's own

        var lo_x: usize = W;
        var hi_x: usize = 0;
        var lo_y: usize = H;
        var hi_y: usize = 0;
        var yy: usize = @intFromFloat(@max(0.0, (want_cy - ub.MARK_H) * sf));
        const y_end: usize = @intFromFloat(@min(@as(f64, @floatFromInt(H)) - 1.0, (want_cy + ub.MARK_H) * sf));
        while (yy <= y_end) : (yy += 1) {
            var xx: usize = 0;
            while (xx < W) : (xx += 1) {
                const ip = yy * st + xx * 4;
                const r: i32 = data[ip + 2];
                const g: i32 = data[ip + 1];
                const b: i32 = data[ip];
                if (g > r + 40 and g > b + 30) {
                    if (xx < lo_x) lo_x = xx;
                    if (xx > hi_x) hi_x = xx;
                    if (yy < lo_y) lo_y = yy;
                    if (yy > hi_y) hi_y = yy;
                }
            }
        }
        if (hi_x <= lo_x or hi_y <= lo_y) return error.MarkMissing;
        const ink_h = @as(f64, @floatFromInt(hi_y - lo_y + 1)) / sf;
        const ink_cx = @as(f64, @floatFromInt(lo_x + hi_x)) * 0.5;
        const ink_cy = @as(f64, @floatFromInt(lo_y + hi_y)) * 0.5 / sf;
        const point = @as(f64, @floatFromInt(hi_y)) / sf;
        if (@abs(ink_h - ub.MARK_H) > 0.08 * ub.MARK_H) return error.MarkNotItsHeight;
        if (@abs(ink_cx - @as(f64, @floatFromInt(W)) * 0.5) > 2.0 * sf) return error.MarkNotCentred;
        if (@abs(ink_cy - want_cy) > 2.0) return error.MarkIsNotOnTheBrow;
        // JUST ABOVE THE EYES, not in the air above the head: the point lands within a
        // brow's reach of the lid line and clears it by MARK_BROW_GAP (±2px).
        if (point > fr.y - ub.MARK_BROW_GAP + 2.0) return error.MarkIsOnTheLids;
        if (point < fr.y - 40.0) return error.MarkFloatsAboveTheBrow;
        // THE KEYHOLE IS THE ART'S OWN CUT, not painted over: the centre column runs
        // through background INSIDE the shape. A solid diamond would leave zero rows.
        var cut_rows: usize = 0;
        const cx: usize = @intFromFloat(ink_cx);
        var cyy = lo_y;
        while (cyy <= hi_y) : (cyy += 1) {
            const ip = cyy * st + cx * 4;
            const r: i32 = data[ip + 2];
            const g: i32 = data[ip + 1];
            const b: i32 = data[ip];
            if (!(g > r + 40 and g > b + 30)) cut_rows += 1;
        }
        if (cut_rows < 4) return error.MarkHasNoKeyhole;
        std.debug.print(
            "  third eye: {d:.0}px tall, ink {d:.0}..{d:.0} at x={d:.0} (lid line {d:.0}, gap {d:.0}), keyhole {d} rows of cut\n",
            .{ ink_h, @as(f64, @floatFromInt(lo_y)) / sf, point, ink_cx, fr.y, fr.y - point, cut_rows },
        );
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

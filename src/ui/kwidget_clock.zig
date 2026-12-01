// SPDX-License-Identifier: GPL-3.0-or-later
//! THE CLOCK / BEACON COLUMN — one painter, two hosts.
//!
//! WHY THIS FILE EXISTS (2026-12-01, Barticus): "the same everything JUST painted on a
//! different layer is all that is needed ... you have the code for both sitting in the
//! logs 'px perfect' ... find the code we want & copy paste it on the new surface".
//!
//! So this is not a new look. It is the RIGHT PEEK's clock widget, lifted out of
//! src/ui/peek.zig UNCHANGED — network strip / beacon in a 34*scale band at the top,
//! 24-hour time in the house gold beneath it, the 3-line date block (weekday / day /
//! month) in muted grey under that — and made callable from anywhere.
//!
//! The peek keeps calling it (peek.drawClockWidget) until it retires, and the kwidget
//! pair on the UserHome card calls it too. One copy, so "exactly as the peek" is a
//! property of the compiler rather than of two careful transcriptions that drift.
//!
//! The only parameter that is not the peek's is `scale`: the pair hands in a design
//! factor on top of the output's DPI scale, which multiplies every logical px in here
//! (type, strip, gaps, glyph) as ONE unit. Proportions cannot change, only size.
//!
//! Geometry is the old tray's, ported verbatim
//! (e12ff6e~1:src/ui/tray.zig drawWidget, lines 2461-2660). Do not re-tune.

const std = @import("std");
const c = @import("dm").c;
const Style = @import("../core/style.zig").Style;
const network = @import("network.zig");
const kw_text = @import("kwidget_text.zig");

/// The look's face. The tree asks for Fantasque Sans Mono; this host substitutes Noto
/// Sans Mono, and that substitution IS the approved look (kwidgets.FONT_FAMILY notes it).
/// Kept by name here so the peek and the pair cannot drift onto different faces.
pub const FONT: [*:0]const u8 = "Fantasque Sans Mono";

/// The 34-logical-px status strip at the top of the pill (the beacon's row).
pub const STRIP_H: f64 = 34.0;

/// Everything the painter needs to know about its own layout, in DEVICE px for the
/// scale it was asked for. One source: `paint` draws from these numbers, and a host
/// that must size a box before painting asks for them instead of re-deriving them —
/// which is how the date block ends up at its authored size instead of shrunk to fit
/// a box someone guessed.
pub const Metrics = struct {
    strip_h: f64,
    time_size: f64,
    time_baseline: f64,
    date_size: f64,
    line_gap: f64,
    date_block_top: f64,
    /// The natural height of the whole column. A box this tall never triggers the
    /// date-shrink guard, so the block paints at its authored size.
    total_h: f64,
};

/// `num_str` is the clock string the caller will paint ("21:47"). Monospace digits
/// make the extents the same for any such string, but it is measured rather than
/// assumed, and the same string reaches `paint`.
pub fn metrics(cr: *c.cairo_t, style_: Style, scale: f64, num_str: [:0]const u8) Metrics {
    const strip_h: f64 = STRIP_H * scale;
    const top_pad: f64 = strip_h + 10.0 * scale;

    const time_size: f64 = @as(f64, style_.font_size_m) * 1.9 * scale;
    c.cairo_select_font_face(cr, FONT, c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);
    c.cairo_set_font_size(cr, time_size);
    var num_ext: c.cairo_text_extents_t = undefined;
    c.cairo_text_extents(cr, num_str.ptr, &num_ext);

    // 3-line date block below the time, each line centred.
    const date_size: f64 = @as(f64, style_.font_size_s) * 1.3 * scale;
    const line_gap: f64 = date_size * 1.25;
    const time_baseline: f64 = num_ext.height + top_pad;
    const date_block_top: f64 = time_baseline + line_gap * 1.5;

    return .{
        .strip_h = strip_h,
        .time_size = time_size,
        .time_baseline = time_baseline,
        .date_size = date_size,
        .line_gap = line_gap,
        .date_block_top = date_block_top,
        // The guard in paint() trips when this exceeds h_d. Sized to be exactly
        // satisfied, so a caller that uses total_h gets the authored block.
        .total_h = time_baseline + line_gap * 3.6 + date_size * 0.3,
    };
}

/// Paint the column into the CURRENT cairo context, with the column's own origin at
/// (0,0) and `dev_w x dev_h` device px to paint in. The caller owns the buffer, the
/// clip and the translate — this function paints and nothing else, so the same call
/// serves a peek's own scene buffer and the card's one paint pass.
///
/// `net` is the network widget: the strip at the top IS the beacon, so it is the same
/// renderer the peek uses, not a second drawing of the same idea. `show_net` exists for
/// hosts that carry the clock without a net link (a sign-in screen): the whole beacon
/// row then stays blank rather than showing a stale or invented state.
pub fn paint(
    cr: *c.cairo_t,
    dev_w: i32,
    dev_h: i32,
    style_: Style,
    scale: f64,
    net: *const network.NetworkWidget,
    show_net: bool,
) void {
    const w_d: f64 = @floatFromInt(dev_w);
    const h_d: f64 = @floatFromInt(dev_h);

    var clock_buf: [8]u8 = undefined;
    const num_str = kw_text.formatClock(&clock_buf);

    const m = metrics(cr, style_, scale, num_str);
    const muted = style_.color_text_muted.toF64();
    const gold = style_.color_border_focused.toF64();

    c.cairo_select_font_face(cr, FONT, c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);

    // ── the beacon row: network icon(s) in the top strip, nudged 7 px left ──
    if (show_net) {
        c.cairo_save(cr);
        c.cairo_set_operator(cr, c.CAIRO_OPERATOR_OVER);
        c.cairo_translate(cr, -7.0 * scale, 0.0);
        net.renderPeek(cr, .{
            .x = 0,
            .y = 0,
            .width = dev_w,
            .height = @as(i32, @intFromFloat(m.strip_h)),
        }, style_, @floatCast(scale));
        c.cairo_restore(cr);
    }

    // ── 24-hour time, natural font proportions, no squish, in the house gold ──
    c.cairo_set_font_size(cr, m.time_size);
    var num_ext: c.cairo_text_extents_t = undefined;
    c.cairo_text_extents(cr, num_str.ptr, &num_ext);
    const time_x = (w_d - num_ext.width) * 0.5 - 9.0 * scale;

    c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 1.0);
    c.cairo_move_to(cr, time_x, m.time_baseline);
    c.cairo_show_text(cr, num_str.ptr);

    // ── the 3-line date block: weekday / day / month, each centred, muted ──
    const tm = kw_text.localTm();
    const weekday_name = kw_text.weekdayName(tm.tm_wday);
    const day = @as(i32, @intCast(tm.tm_mday));
    // SENTINEL, not bufPrint: cairo reads a C string, so every line handed to it must
    // be NUL-terminated. A plain slice here draws the weekday and silently loses the day
    // and the month (cairo runs past the end of the non-terminated bytes).
    var day_buf: [32:0]u8 = undefined;
    @memset(&day_buf, 0);
    const day_str = std.fmt.bufPrintSentinel(&day_buf, "{d}{s}", .{ day, kw_text.ordinalSuffix(day) }, 0) catch "1st";
    const month_name = kw_text.monthName(tm.tm_mon);

    var date_size = m.date_size;
    var line_gap = m.line_gap;
    // The old guard, kept: a box too short for the authored block shrinks it rather
    // than clipping it. A host that sizes its box from metrics().total_h never trips.
    while (m.time_baseline + line_gap * 3.6 + date_size * 0.3 > h_d and date_size > 6.0) {
        date_size *= 0.92;
        line_gap *= 0.92;
    }
    const date_block_top = m.time_baseline + line_gap * 1.5;

    const date_lines = [_][]const u8{ weekday_name, day_str, month_name };
    for (date_lines, 0..) |line_txt, i| {
        var line_buf: [48:0]u8 = undefined;
        const n = @min(line_txt.len, line_buf.len - 1);
        @memcpy(line_buf[0..n], line_txt[0..n]);
        line_buf[n] = 0;
        const line: [:0]const u8 = line_buf[0..n :0];

        fitAndDraw(
            cr,
            FONT,
            date_size,
            c.CAIRO_FONT_WEIGHT_NORMAL,
            line,
            muted[0],
            muted[1],
            muted[2],
            0.95,
            w_d,
            4.0 * scale,
        );
        var ext2: c.cairo_text_extents_t = undefined;
        c.cairo_text_extents(cr, line.ptr, &ext2);
        const y = date_block_top + @as(f64, @floatFromInt(i)) * line_gap;
        // Date sits 7 px left with the clock, plus 3 px back right.
        c.cairo_move_to(cr, (w_d - ext2.width) * 0.5 - 4.0 * scale, y);
        c.cairo_show_text(cr, line.ptr);
    }
}

/// Ported verbatim from peek.zig (which took it from the old tray): select the face at
/// `base_size`, shrink it only if the line cannot fit `max_w`, and set the ink.
/// It sets the source but draws nothing — the caller positions and strokes.
fn fitAndDraw(
    cr: *c.cairo_t,
    font: [*:0]const u8,
    base_size: f64,
    weight: c.cairo_font_weight_t,
    txt: []const u8,
    r: f64,
    g: f64,
    b: f64,
    a: f64,
    max_w: f64,
    margin: f64,
) void {
    c.cairo_select_font_face(cr, font, c.CAIRO_FONT_SLANT_NORMAL, weight);
    var size = base_size;
    c.cairo_set_font_size(cr, size);
    var ext: c.cairo_text_extents_t = undefined;
    c.cairo_text_extents(cr, @ptrCast(txt.ptr), &ext);
    while (ext.width > max_w - 2.0 * margin and size > 6.0) {
        size *= 0.92;
        c.cairo_set_font_size(cr, size);
        c.cairo_text_extents(cr, @ptrCast(txt.ptr), &ext);
    }
    c.cairo_set_source_rgba(cr, r, g, b, a);
}

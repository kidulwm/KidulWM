// SPDX-License-Identifier: GPL-3.0-or-later
//! kwidgets — THE PAIR: two columns above the CFC'd bar.
//!
//! PLACEMENT LIVES HERE. PAINTING DOES NOT: the right column is
//! src/ui/kwidget_clock.zig — the right peek's own clock/beacon painter, unchanged —
//! and the left column is src/ui/kwidget_weather.zig — the left peek's weather pill,
//! restored from db3103f and unchanged. So this file is only the geometry contract
//! plus the two calls.
//!
//! WHY (2026-12-01, Barticus): "the same everything JUST painted on a different layer
//! is all that is needed ... find the code we want & copy paste it on the new surface".
//! The first seat of this pair invented a three-row grid with a one-line date, which was
//! "nothing like anything we have had before". It is gone from the paint path; the
//! peek's painters ARE the look, and this file moves them.
//!
//! THE PLACEMENT LAW (docs/design/kwidgets-toplayer.draft.md §8):
//!   - ABOVE the CFC'd bar, never below it, never on it: "possition each Kwidget above
//!     where the CFC'd bar is".
//!   - Time on the RIGHT, Weather on the LEFT, breathing room from the edges — "not hard
//!     up against the edge of the screen, they have breathing room now".
//!   - ONE factor for the whole column (type, strip, gaps, glyph): "maybe 4x bigger"
//!     and "the same look identical" are the same rule. The factor is solved from the
//!     room above the bar and capped, so a short panel scales the pair down instead of
//!     clipping it or shoving it into the bar.
//!   - 3/4 OF THE SOLVED SIZE, and closer to the right edge (2026-12-01, Barticus on
//!     the first live boot: "it is a bit too big, so maybe ... 1/4 smaller, so 3/4 of
//!     what it is now & further to the right"). PAIR_TRIM is that one quarter and
//!     PAIR_MARGIN is the nudge — both single numbers, because his eye moves them, not
//!     a redesign.
//!   - The same rects on the KidulHome and the UserHome: position is a property of the
//!     layer, not of the app, so the pair can be carried into the browser and the sign-in.

const std = @import("std");
const c = @import("dm").c;
const Style = @import("../core/style.zig").Style;
const kwidget_clock = @import("kwidget_clock.zig");
const kwidget_weather = @import("kwidget_weather.zig");
const kw_text = @import("kwidget_text.zig");
const network = @import("network.zig");

/// The pill track's authored height, logical px. The usersBar's PILL_TRACK_H reads
/// this one: the pair must know where the bar's TOP edge is, and a second copy of 56
/// is how the pair ends up floating a few px off the bar it is anchored to.
///
/// 56 -> 80 on boot 33 (Barticus): "we need to make the usersBar the same size as the
/// browsers searchBar". The browser's address bar is authored at 80 (kidul-browser
/// Renderer.zig), so the two bars now read as one component family on the same glass.
/// The pair's solve reads this too, so the anchor stays honest by construction.
pub const BAR_TRACK_H: f64 = 80.0;

/// The column's authored width — the OLD clock pill's 185 was this number PLUS the pill's
/// air (the authored digits are ~91). With the pill's background retired there is no air to
/// see, so the 185 was pure invisible slack: at 1080 it made a 409 px box around 190 px of
/// ink, and the boot-32 gap he measured as "the sides" was 158 px of nothing while the top
/// read 56. The box is the INK's box now, sized to the widest thing either column draws
/// (the date line) plus the painters' own 4 px fit margin, so what the box is inset by is
/// what the eye sees. Same visible column — the factor `k` sizes the type, not this.
pub const PAIR_PILL_W: f64 = 94.0;
/// THE ONE INSET: the gap from the TOP edge and from BOTH SIDE edges, logical px.
/// 28 -> 16 on Barticus's first boot verdict ("& further to the right"); 16 -> 8 on
/// boot 31 ("up & in closer to the top corners"); 8 -> 54 on boot 32, which replaced the
/// two-gap experiment with an EQUALITY: "the distance from the sides should be equal to
/// the distance from the top ... the top is closer i think, so make the top a little
/// closer 'if 68px -> 54px' & match the side gap the same 54px". Boot 31 seated the pair
/// by PAIR_RISE (a fraction of the bar-anchored solve) while the sides stayed at 8, so the
/// pair was edge-flush sideways and floating low — the inequality he was looking at.
/// ONE number for the TOP edge. Boot 33 (Barticus): "if we keep the height as they are &
/// just a little more gap on the side than on the top ... give the sides an extra say
/// 9px". So the equality is retired by his eye, not by a rescale: the top keeps THIS
/// number and the sides get PAIR_SIDE_EXTRA on top of it.
pub const PAIR_MARGIN: f64 = 54.0;
/// The extra air the SIDES get over the top, logical px (scaled by DPI like everything
/// else). One number — his eye moved it, so it is a nudge, not a second design.
pub const PAIR_SIDE_EXTRA: f64 = 9.0;
/// Gap between the pair's bottom and the bar's top edge — the collision floor. The pair is
/// solved to sit above the bar and is never allowed to breach this.
pub const PAIR_BREATH: f64 = 24.0;
/// THE CLOCK'S OWN NUDGE, given back — and then the residual, measured.
///
/// The clock painter centres each row and then nudges it left inside the box
/// (beacon 7, time 9, date 4 px, all × the passed scale) — a compensation authored
/// for the old peek's pill. With the box hugging the ink that nudge is visible as a
/// wider gap on the RIGHT, so the time column is seated this much further right.
/// 6 was the first guess, measured on boot 33: the harness then read
/// `left 63 / right 70` at 1080 (7 px — exactly the "handful of PX's, just noticable"
/// Barticus saw on the glass: "the left seems a little closer than the right").
/// 9.0 closes it: the ink gaps now land within ~1 px of each other on the laptop and
/// the 4K TV (proved by `zig build kwidget-test`, which prints them every run).
pub const PAIR_INK_SHIFT: f64 = 9.0;
/// The ceiling on the single design factor ("maybe 4x bigger").
pub const PAIR_SCALE_MAX: f64 = 4.0;
/// The trim on the solved factor: the boot verdict was "3/4 of what it is now".
/// Applied AFTER the ceiling, so the largest panel is 3x the authored column and
/// a short one is still floored at 1x (never shrunk into unreadable type).
pub const PAIR_TRIM: f64 = 0.75;

pub const Rect = struct { x: f64, y: f64, w: f64, h: f64 };

pub const Placement = struct {
    /// False when even 1x does not fit above the bar — then nothing paints at all,
    /// because half a pair is worse than none (the draft's "no shoved in").
    fits: bool,
    /// The ONE design factor applied to the whole column.
    k: f64,
    /// Device-px boxes. The time column is painted; the weather column is where it will
    /// be painted, hoisted from the same numbers so the twins stay level by construction.
    time: Rect,
    weather: Rect,
};

/// Solve the pair's boxes for a card of `w_dev x h_dev` device px at DPI `scale_f`.
///
/// `unit_h` is the clock column's natural height at 1x (kwidget_clock.metrics), so the
/// factor that fills the room above the bar is exact rather than estimated, and the
/// painter never has to shrink its own date block to fit a box that was guessed.
pub fn place(w_dev: f64, h_dev: f64, scale_f: f64, unit_h: f64) Placement {
    const inset = PAIR_MARGIN * scale_f;
    const side = (PAIR_MARGIN + PAIR_SIDE_EXTRA) * scale_f;
    const bar_top = (h_dev / scale_f - BAR_TRACK_H) * 0.5 * scale_f;
    const room = bar_top - inset - PAIR_BREATH * scale_f;
    const solved: f64 = @min(PAIR_SCALE_MAX, room / @max(1.0, unit_h));
    const k: f64 = @max(1.0, solved * PAIR_TRIM);

    const box_w: f64 = PAIR_PILL_W * scale_f * k;
    const box_h: f64 = unit_h * k;
    // THE SEAT IS THE TOP CORNER: `inset` down from the top, `side` in from each edge —
    // the sides a nudge wider than the top, by his eye. The factor is solved from the room
    // the TOP seat leaves above the bar, so a bigger inset buys a smaller pair instead of a
    // collision — and on a panel too short for even 1x the pair refuses to paint rather
    // than breaching the bar or the edge.
    // The clock carries its painter's own left nudge back (weather is centred and does
    // not need it). The painter is handed `scale_f * k`, so its nudge scales with BOTH —
    // matching only k is what left the 4K TV 8 px out (the nudge was twice the give-back).
    const shift = PAIR_INK_SHIFT * scale_f * k;
    const y = inset;
    const fits = y + box_h <= bar_top - PAIR_BREATH * scale_f + 1e-9 and
        2.0 * (box_w + side) <= w_dev + 1e-9;

    return .{
        .fits = fits,
        .k = k,
        .time = .{ .x = w_dev - side - box_w + shift, .y = y, .w = box_w, .h = box_h },
        .weather = .{ .x = side, .y = y, .w = box_w, .h = box_h },
    };
}

/// Paint the pair onto the cairo context the card's own pass is already using.
/// Returns how many columns actually stroked — 0 when the panel cannot hold the pair,
/// otherwise 2 (the weather column has no placeholder state any more: it always has a
/// moon, and its numbers appear when the cache does).
pub fn paintPair(
    cr: *c.cairo_t,
    w_dev: f64,
    h_dev: f64,
    scale_f: f64,
    style_: Style,
    net: *const network.NetworkWidget,
    wx: *const kwidget_weather.Column,
) usize {
    var clock_buf: [8]u8 = undefined;
    const num_str = kw_text.formatClock(&clock_buf);
    const unit_h = kwidget_clock.metrics(cr, style_, scale_f, num_str).total_h;
    const p = place(w_dev, h_dev, scale_f, unit_h);
    if (!p.fits) return 0;

    var painted: usize = 0;
    {
        const r = p.time;
        c.cairo_save(cr);
        c.cairo_translate(cr, r.x, r.y);
        kwidget_clock.paint(
            cr,
            @intFromFloat(r.w),
            @intFromFloat(r.h),
            style_,
            scale_f * p.k,
            net,
            true,
        );
        c.cairo_restore(cr);
        painted += 1;
    }
    // THE WEATHER COLUMN — the beacon's twin: same box, same top edge, same one
    // factor. The painter inside is the LEFT PEEK's weather pill, restored from
    // db3103f (moon in the 34*scale strip, big temp, min/max, condition glyph), so
    // the pair's two columns are the same look at the same size by construction.
    {
        const r = p.weather;
        c.cairo_save(cr);
        c.cairo_translate(cr, r.x, r.y);
        if (wx.paint(cr, @intFromFloat(r.w), @intFromFloat(r.h), style_, scale_f * p.k)) {
            painted += 1;
        }
        c.cairo_restore(cr);
    }
    return painted;
}

// ── tests ────────────────────────────────────────────────────────────────────────

test "the seat: PAIR_MARGIN from the top, PAIR_MARGIN + PAIR_SIDE_EXTRA from each side" {
    const unit = 150.0;
    for ([_]struct { w: f64, h: f64, s: f64 }{
        .{ .w = 1920, .h = 1080, .s = 1.0 },
        .{ .w = 3840, .h = 2160, .s = 2.0 },
    }) |panel| {
        const p = place(panel.w, panel.h, panel.s, unit * panel.s);
        try std.testing.expect(p.fits);
        const bar_top = (panel.h / panel.s - BAR_TRACK_H) * 0.5 * panel.s;
        // Boot 32 made top and sides equal; boot 33 gave the sides 9px more — "just a
        // little more gap on the side than on the top". The top never moves.
        // The clock's painter nudge (PAIR_INK_SHIFT * scale_f * k) moves the BOX right, so
        // it is taken back out before the seat is measured — the seat is the box, not the nudge.
        const side = (PAIR_MARGIN + PAIR_SIDE_EXTRA) * panel.s;
        const time_box_x = p.time.x - PAIR_INK_SHIFT * panel.s * p.k;
        try std.testing.expectApproxEqAbs(PAIR_MARGIN * panel.s, p.time.y, 1e-6);
        try std.testing.expectApproxEqAbs(side, panel.w - (time_box_x + p.time.w), 1e-6);
        try std.testing.expectApproxEqAbs(side, p.weather.x, 1e-6);
        try std.testing.expectApproxEqAbs(p.time.y, p.weather.y, 1e-9);
        try std.testing.expect(side > PAIR_MARGIN * panel.s);
        // And the pair still clears the bar by at least the breath.
        try std.testing.expect(bar_top - (p.time.y + p.time.h) >= PAIR_BREATH * panel.s - 1e-6);
    }
}

test "the pair sits above the bar's top edge on the laptop and the 4K" {
    const unit = 150.0;
    const w1: f64 = 1920;
    const h1: f64 = 1080;
    const w2: f64 = 3840;
    const h2: f64 = 2160;
    for ([_]struct { w: f64, h: f64 }{
        .{ .w = w1, .h = h1 },
        .{ .w = w2, .h = h2 },
    }) |panel| {
        const p = place(panel.w, panel.h, 1.0, unit);
        try std.testing.expect(p.fits);
        const bar_top = (panel.h - BAR_TRACK_H) * 0.5;
        try std.testing.expect(p.time.y + p.time.h <= bar_top - PAIR_BREATH + 1e-6);
        try std.testing.expect(p.time.y >= PAIR_MARGIN - 1e-6);
    }
}

test "Time is on the right, Weather on the left, both the same size and level" {
    const p = place(1920, 1080, 1, 150);
    try std.testing.expectApproxEqAbs(p.time.y, p.weather.y, 1e-9);
    try std.testing.expectApproxEqAbs(p.time.w, p.weather.w, 1e-9);
    try std.testing.expect(p.time.x > 1920.0 * 0.5);
    try std.testing.expect(p.weather.x < 1920.0 * 0.5);
    // Breathing room from the right edge, not edge-flush, and a touch wider on the
    // sides than on the top (boot 33). PAIR_INK_SHIFT is the clock painter's own nudge,
    // applied to the box, so it comes back out of the measurement.
    try std.testing.expectApproxEqAbs(1920.0 - (p.time.x - PAIR_INK_SHIFT * p.k + p.time.w),
        PAIR_MARGIN + PAIR_SIDE_EXTRA, 1e-6);
}

test "the factor is capped, trimmed to 3/4, and never below 1x" {
    const huge = place(7680, 4320, 1, 100);
    try std.testing.expectApproxEqAbs(PAIR_SCALE_MAX * PAIR_TRIM, huge.k, 1e-9);
    const tiny = place(1920, 200, 1, 150);
    try std.testing.expect(tiny.k >= 1.0);
}

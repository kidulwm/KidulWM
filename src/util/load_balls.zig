// SPDX-License-Identifier: GPL-3.0-or-later
//! LOADING BALLS — the house "something is happening" mark, VERTICAL.
//!
//! WHERE THIS LIVES NOW (2026-12-02, Barticus, after the first boot that drew them):
//!
//!   "the balls are too much for there ... BUT keep the code for the 'Downloads' in the
//!    browser 'if something is downloading' then we use the same theory/code ... So 1,2,3
//!    displays ONLY the one in focus & for downloads 'they should start small at the top &
//!    big at the bottom virtically'".
//!
//! So the weather column's wait is the moon's warning rim alone (src/ui/weather.zig), and
//! this file is the painter that a DOWNLOADS indicator uses: three balls in ASCENDING size
//! stacked DOWNWARD (small at the top, big at the bottom — the shape of a transfer filling
//! down), and at any instant EXACTLY ONE is on the glass. The other two are not painted at
//! all — not dimmed, absent. It is a heartbeat, not a progress bar: the position says
//! "alive", never "how far".
//!
//! Honesty rules (the same ones the weather loader obeyed, because a loader is a claim):
//!   (a) the phase is DERIVED from the clock, never accumulated — a frame drop, a suspend
//!       or a slow repaint cannot desync it, and a harness can render any frame;
//!   (b) the caller owns start/stop and expiry: this module never decides how long a
//!       transfer may be claimed to be running.
//!
//! WHY NOT SHARED WITH kbrowser YET: the browser is its own repo (user-owned front-end), so
//! its Downloads indicator copies these four numbers and the geometry rule; the reference
//! implementation and its proofs stay here, in the house's own harness.

const std = @import("std");
const c = @import("dm").c;

/// One ball step. Three steps ≈ 1.26 s a cycle: alive at a glance, calm enough not to
/// twitch on a TV three metres away.
pub const step_ms: u64 = 420;

/// Small, medium, large — Barticus's "1, 2, 3".
pub const count: usize = 3;

/// Radius of the smallest ball at 1x, DEVICE px. The other two are multiples of it.
pub const base_r: f64 = 3.2;

pub const Geom = struct {
    cx: f64,
    /// Centres, TOP FIRST.
    y: [count]f64,
    r: [count]f64,
};

/// Stack the trio downward from `top`, centred on `cx`.
/// Ascending radii, edge-to-edge gap so the column breathes; `scale_f` is the panel's
/// design factor, exactly as every other painter in this house takes it.
pub fn geom(cx: f64, top: f64, scale_f: f64) Geom {
    const r0: f64 = base_r * scale_f;
    const radii = [count]f64{ r0, r0 * 1.55, r0 * 2.2 };
    const gap: f64 = r0 * 0.9;

    var y: [count]f64 = undefined;
    var cursor = top;
    for (radii, 0..) |r, i| {
        y[i] = cursor + r;
        cursor += r * 2.0 + gap;
    }
    return .{ .cx = cx, .y = y, .r = radii };
}

/// Which ball is lit, 0..2, derived from the clock.
pub fn phaseAt(now_ms: u64) usize {
    return @intCast((now_ms / step_ms) % count);
}

/// Paint ONLY the lit ball. The other two are absent by design — see the header.
pub fn render(cr: *c.cairo_t, g: Geom, now_ms: u64, ink: [4]f64) void {
    const lit = phaseAt(now_ms);
    c.cairo_set_operator(cr, c.CAIRO_OPERATOR_OVER);
    c.cairo_set_source_rgba(cr, ink[0], ink[1], ink[2], ink[3]);
    c.cairo_arc(cr, g.cx, g.y[lit], g.r[lit], 0.0, 2.0 * std.math.pi);
    c.cairo_fill(cr);
}

/// Default ink for a download claim: the house gold, fully opaque — a filled ball reads at
/// TV distance, a hairline does not.
pub const ink_gold: [4]f64 = .{ 0.58, 0.557, 0.482, 1.0 };

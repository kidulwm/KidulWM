// SPDX-License-Identifier: GPL-3.0-or-later
//! THE WEATHER COLUMN — the left kwidget, and the twin of the clock column.
//!
//! WHY THIS FILE EXISTS (2026-12-01, Barticus): "where is the weather Kwidget?
//! ... we had just spent months getting them sitting perfectly in the peeks ...
//! place it on the left hand side opposite the now working Time Kwidget".
//!
//! He is right, and the code was never lost: it was deleted on 2026-09-17 by
//! 46757df ("remove the weather widget entirely — still all over the place")
//! and the last state before that deletion is db3103f ("weather pill pinned to
//! peek top, moon unclipped — WEATHER TOP LAW"). That painter is restored here
//! byte-for-byte (`src/ui/weather.zig`, and `src/util/moon.zig` with it) and
//! hosted instead of re-invented — exactly the rule the clock column followed:
//! the look is the peek's, the HOST is what changed.
//!
//! So this file adds no look and no tuning. It is the adapter:
//!   - `Column` owns the widget's state (the cache reader; the numbers are the
//!     fetcher's, never invented here — docket 92's GATE),
//!   - `update()` is the one poll, on the server's existing minute tick,
//!   - `paint()` is `WeatherWidget.renderPeek` into the pair's box at the pair's
//!     one design factor, so the moon is the beacon's twin and the temps are
//!     the size of the clock digits by construction.
//!
//! WHAT PAINTS WITH NO PRODUCER: the moon. Its phase is computed from the clock
//! (`moon.phaseForUnixSeconds`), so it is real at every boot. Temps / min-max /
//! condition glyph need `$HOME/.cache/kidulwm/weather/home.json`, exactly as
//! before; on KSD that resolves to `/var/lib/kidulwm/.cache/kidulwm/weather/`
//! (the conductor's pinned HOME). A missing cache draws NO number — a blank cell
//! is honest, a plausible 18° is a lie.

const std = @import("std");
const c = @import("dm").c;
const Style = @import("../core/style.zig").Style;
const weather_mod = @import("weather.zig");

pub const Column = struct {
    inner: weather_mod.WeatherWidget,

    pub fn init(allocator: std.mem.Allocator) Column {
        return .{ .inner = weather_mod.WeatherWidget.init(allocator) };
    }

    pub fn deinit(self: *Column) void {
        self.inner.deinit();
    }

    /// The cache poll. The reader inside rate-limits itself to one file read per
    /// ten minutes, so calling this on the minute tick costs a stat and nothing
    /// else on the other nine.
    pub fn update(self: *Column) void {
        self.inner.update();
    }

    /// True when a real reading is on file (the numbers paint). The moon paints
    /// either way.
    pub fn hasReading(self: *const Column) bool {
        return self.inner.state().available;
    }

    /// Paint into the CURRENT context with the column's origin at (0,0) and
    /// `dev_w x dev_h` device px. The caller owns the buffer, the clip and the
    /// translate, so the same call serves the card pass and the harness.
    pub fn paint(
        self: *const Column,
        cr: *c.cairo_t,
        dev_w: i32,
        dev_h: i32,
        style_: Style,
        scale: f64,
    ) bool {
        if (dev_w < 8 or dev_h < 8) return false;
        self.inner.renderPeek(
            cr,
            .{ .x = 0, .y = 0, .width = dev_w, .height = dev_h },
            style_,
            @floatCast(scale),
        );
        return true;
    }
};

// ── tests ────────────────────────────────────────────────────────────────────────

test "a box too small to hold a column strokes nothing" {
    var col = Column.init(std.testing.allocator);
    defer col.deinit();
    // The guard runs before the context is touched, so the null context is never read.
    try std.testing.expect(!col.paint(undefined, 4, 4, Style{}, 1.0));
}

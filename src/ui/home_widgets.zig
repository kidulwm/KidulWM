// SPDX-License-Identifier: GPL-3.0-or-later
//! THE HOME WIDGET STACK — the survivor of the peeks.
//!
//! Until 2026-12-01 this lived in `ui/peek.zig`, a per-output edge band that drew
//! EXIT dots, slide counts, a KSD logo, gauge/drives pills and the clock. The pair
//! (`ui/kwidgets.zig`) took the clock and the weather column, Barticus retired the
//! EXIT dot-matrix ("we are going to put you balls instead" — Barry), and the band
//! itself came out with them (docket 80's second half).
//!
//! What is left is the ONLY stateful widget the compositor still owns: the live
//! network status, whose beacon strip paints inside the clock column and whose
//! 2-second scan is the compositor's only reader of it. The gauge and drives pills
//! had no painter outside the peek band and went with it; the logo went with it too
//! (the balls are the mark now).
const std = @import("std");
const Theme = @import("../core/theme.zig").Theme;
const NetworkWidget = @import("network.zig").NetworkWidget;

/// Initialized at server init — never lazily. `update()` (network's own 2s scan)
/// runs from the server's widget timer on the minute tick; the pair reads
/// `.network` at paint time.
pub const Widgets = struct {
    allocator: std.mem.Allocator,
    network: NetworkWidget,
    theme: *const Theme,

    pub fn init(allocator: std.mem.Allocator, theme: *const Theme) Widgets {
        return .{
            .allocator = allocator,
            .network = NetworkWidget.init(allocator),
            .theme = theme,
        };
    }

    pub fn deinit(self: *Widgets) void {
        self.network.deinit();
    }

    /// Poll the stateful widget — call from the server's widget timer.
    pub fn update(self: *Widgets) void {
        self.network.update();
    }
};

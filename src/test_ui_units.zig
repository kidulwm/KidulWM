// SPDX-License-Identifier: GPL-3.0-or-later
//! THE UI ARITHMETIC'S TEST ROOT.
//!
//! `zig build test` only ever ran layout.zig, boot_config.zig and kwidget_grid.zig. The
//! pair's own assertions — the seat (top vs sides), the factor solve, the bar anchor —
//! lived in src/ui/kwidgets.zig and were compiled by nothing, so a change to a gap
//! constant was proved by the eye alone. This file is the module root that pulls them in;
//! it sits in src/ so the ui/* imports of ../core/* stay inside the module path.
//!
//! Add a UI module here when it grows assertions worth failing a build over. Painting is
//! proved by the render harnesses (kwidget-test, home-test), not by this file.

comptime {
    _ = @import("ui/kwidgets.zig");
}

test {
    _ = @import("ui/kwidgets.zig");
}

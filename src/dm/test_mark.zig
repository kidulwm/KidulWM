// SPDX-License-Identifier: GPL-3.0-or-later
// mark-test — proves the LOGIN MARK decodes, with no GPU, no seat, no
// compositor. The mark is compiled into kiduldm (src/dm/render.zig
// @embedFile via build.zig's anonymous import), so the only runtime variable
// left is "does this cairo accept these bytes". That is what this asserts.
//
// 2026-12-01: the mark used to be read from a dev-tree path that no longer
// existed, so every draw silently fell through to the gold hexagon. A missing
// or unreadable mark must fail here, loudly, instead of at a login screen.
const std = @import("std");
const c = @import("dm").c;
const render = @import("render.zig");

pub fn main() !void {
    const surface = render.markSurface() orelse {
        std.debug.print("FAIL: the embedded mark did not decode (null surface)\n", .{});
        std.process.exit(1);
    };
    const w: f64 = @floatFromInt(c.cairo_image_surface_get_width(surface));
    const h: f64 = @floatFromInt(c.cairo_image_surface_get_height(surface));
    std.debug.print("mark decodes: {d}x{d} px\n", .{ w, h });

    // The emblem is square art; anything else means the wrong file got wired.
    if (w != h or w < 256.0) {
        std.debug.print("FAIL: expected a square mark of at least 256 px\n", .{});
        std.process.exit(1);
    }

    // It must be paintable: fill a scratch surface with it, no alpha surprises.
    const target = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, 128, 128);
    defer c.cairo_surface_destroy(target);
    const cr = c.cairo_create(target);
    defer c.cairo_destroy(cr);
    c.cairo_set_source_surface(cr, surface, 0.0, 0.0);
    c.cairo_paint_with_alpha(cr, 1.0);
    c.cairo_surface_flush(target);

    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        std.debug.print("FAIL: surface went bad after paint\n", .{});
        std.process.exit(1);
    }
    std.debug.print("PASS: the mark is embedded, decodable and paintable\n", .{});
}

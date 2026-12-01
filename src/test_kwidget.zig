// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for the kwidget pair. Proves, without booting a compositor:
//
//   1. THE TWO RULING NUMBERS on real panels: 1920x1080 (laptop) and 3840x2160 (the
//      4K here) — the pair spreads 1.7x horizontally and does NOT grow vertically.
//   2. LEVEL: on every row, the left cell and the right cell are drawn on one baseline,
//      and both have ink — a row that silently lost a cell is a red build.
//   3. NOTHING SHOVED IN: on a museum panel the plan is hidden and the painter strokes
//      nothing at all (zero ink anywhere on the surface).
//
// Writes /tmp/kwidget_1080.png, /tmp/kwidget_2160.png, /tmp/kwidget_720.png so a human
// can look at the thing instead of reading about it.
const std = @import("std");
const c = @import("dm").c;
const grid = @import("ui/kwidget_grid.zig");
const kw = @import("ui/kwidgets.zig");

const BG: [3]f64 = .{ 0.06, 0.06, 0.07 };
const FACE_INK: [3]f64 = .{ 0.18, 0.17, 0.15 };

const Model = kw.Model;

fn sampleModel() Model {
    return .{
        .moon = "☾ 84%",
        .temps = "CPU 47°  GPU 52°",
        .icons = "〇 12km/h   ᘛ 63%",
        .tray = "◉ ◈ ▤",
        .time = "21:47",
        .date = "Mon 1st Dec",
    };
}

const Surface = struct {
    s: *c.cairo_surface_t,
    cr: *c.cairo_t,

    fn create(w: usize, h: usize) !Surface {
        const s = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, @intCast(w), @intCast(h)) orelse return error.NoSurface;
        if (c.cairo_surface_status(s) != c.CAIRO_STATUS_SUCCESS) return error.BadSurface;
        const cr = c.cairo_create(s) orelse return error.NoContext;
        return .{ .s = s, .cr = cr };
    }

    fn destroy(self: Surface) void {
        c.cairo_destroy(self.cr);
        c.cairo_surface_destroy(self.s);
    }

    fn fillBg(self: Surface, w: f64, h: f64, rgb: [3]f64) void {
        c.cairo_set_source_rgba(self.cr, rgb[0], rgb[1], rgb[2], 1.0);
        c.cairo_rectangle(self.cr, 0, 0, w, h);
        c.cairo_fill(self.cr);
    }

    fn writePng(self: Surface, path: [:0]const u8) void {
        c.cairo_surface_flush(self.s);
        _ = c.cairo_surface_write_to_png(self.s, path.ptr);
        std.debug.print("wrote {s}\n", .{path});
    }

    /// Ink bbox over the whole surface, in device px. Null when nothing was painted.
    fn inkBox(self: Surface, w: usize, h: usize) ?struct { x0: usize, y0: usize, x1: usize, y1: usize, n: usize } {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return null;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        var x0: usize = w;
        var y0: usize = h;
        var x1: usize = 0;
        var y1: usize = 0;
        var n: usize = 0;
        var y: usize = 0;
        while (y < h) : (y += 1) {
            var x: usize = 0;
            while (x < w) : (x += 1) {
                const a = data[y * stride + x * 4 + 3];
                if (a == 0) continue;
                n += 1;
                if (x < x0) x0 = x;
                if (y < y0) y0 = y;
                if (x > x1) x1 = x;
                if (y > y1) y1 = y;
            }
        }
        if (n == 0) return null;
        return .{ .x0 = x0, .y0 = y0, .x1 = x1, .y1 = y1, .n = n };
    }

    /// Per-row ink count inside a cell rect (device px). Used to prove BOTH cells of a
    /// row actually stroked, rather than one of them being silently missing.
    fn inkInRect(self: Surface, r: grid.Rect, scale: f64) usize {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return 0;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const x0: i64 = @intFromFloat(@max(0, r.x * scale));
        const y0: i64 = @intFromFloat(@max(0, r.y * scale));
        const x1: i64 = @intFromFloat(@min(@as(f64, @floatFromInt(W)), (r.x + r.w) * scale));
        const y1: i64 = @intFromFloat(@min(@as(f64, @floatFromInt(H)), (r.y + r.h) * scale));
        var n: usize = 0;
        var y = y0;
        while (y < y1) : (y += 1) {
            var x = x0;
            while (x < x1) : (x += 1) {
                if (data[@as(usize, @intCast(y)) * stride + @as(usize, @intCast(x)) * 4 + 3] != 0) n += 1;
            }
        }
        return n;
    }
};

fn faceRectOf(w: f64, h: f64) grid.Rect {
    // The face sits a little below centre, as it does on the userhome. Same proportions
    // at every panel size — the geometry under test is what adapts, not the fixture.
    const fw = h * 0.37;
    const fh = h * 0.28;
    return .{ .x = (w - fw) * 0.5, .y = h * 0.42, .w = fw, .h = fh };
}

fn renderPair(w_u: u32, h_u: u32, path: [:0]const u8, with_face: bool) !grid.Plan {
    const w: f64 = @floatFromInt(w_u);
    const h: f64 = @floatFromInt(h_u);
    const face = faceRectOf(w, h);
    const p = grid.plan(w, h, face, 0);

    const sf = try Surface.create(w_u, h_u);
    defer sf.destroy();
    if (with_face) sf.fillBg(w, h, BG);

    if (with_face) {
        // A faint face block, so the gap and the pair's relationship are visible.
        c.cairo_set_source_rgba(sf.cr, FACE_INK[0], FACE_INK[1], FACE_INK[2], 1.0);
        c.cairo_rectangle(sf.cr, p.face.x, p.face.y, p.face.w, p.face.h);
        c.cairo_fill(sf.cr);
    }

    _ = kw.paint(sf.cr, p, sampleModel(), 18.0, 1.0);
    sf.writePng(path);
    return p;
}

pub fn main() !void {
    // No allocator: the harness draws into fixed cairo surfaces and asserts on pixels.

    // ── the two panels that matter ──
    const p1 = try renderPair(1920, 1080, "/tmp/kwidget_1080.png", true);
    const p4 = try renderPair(3840, 2160, "/tmp/kwidget_2160.png", true);
    try std.testing.expect(p1.shown() and p4.shown());
    try std.testing.expectEqual(grid.Visible.full, p1.visible);
    try std.testing.expectEqual(grid.Visible.full, p4.visible);

    const g1 = p1.grid.?;
    const g4 = p4.grid.?;

    // 1. HEIGHT DOES NOT GROW — the rows are identical logical px on both panels.
    try std.testing.expectApproxEqAbs(g1.h, g4.h, 1e-9);
    var i: usize = 0;
    while (i < grid.ROWS) : (i += 1) {
        try std.testing.expectApproxEqAbs(g1.rows[i].h, g4.rows[i].h, 1e-9);
        try std.testing.expectApproxEqAbs(g1.rows[i].baseline, g4.rows[i].baseline, 1e-9);
    }

    // 2. WIDTH SPREADS 1.7 — the gap either side of the face carries the ruling.
    const gap1 = p1.face.x - (g1.weather[0].x + g1.weather[0].w);
    const gap4 = p4.face.x - (g4.weather[0].x + g4.weather[0].w);
    try std.testing.expectApproxEqAbs(1.7, gap4 / gap1, 1e-2);

    // 3. BOTH CELLS OF EVERY ROW CARRY INK, at both panels — nothing half-drawn.
    for ([_]grid.Grid{ g1, g4 }) |g| {
        i = 0;
        while (i < grid.ROWS) : (i += 1) {
            try std.testing.expect(g.weather[i].w > 0 and g.time[i].w > 0);
        }
    }
    // Pixels, on the pair-only surfaces (no background, no face block).
    for ([_]struct { w: u32, h: u32, path: [:0]const u8 }{
        .{ .w = 1920, .h = 1080, .path = "/tmp/kwidget_pair_1080.png" },
        .{ .w = 3840, .h = 2160, .path = "/tmp/kwidget_pair_2160.png" },
    }) |cse| {
        const wf: f64 = @floatFromInt(cse.w);
        const hf: f64 = @floatFromInt(cse.h);
        const p = grid.plan(wf, hf, faceRectOf(wf, hf), 0);
        const g = p.grid.?;
        const sf = try Surface.create(cse.w, cse.h);
        defer sf.destroy();
        const drawn = kw.paint(sf.cr, p, sampleModel(), 18.0, 1.0);
        try std.testing.expectEqual(@as(usize, 6), drawn);
        // Ink exists and stays inside the grid's own box (plus a hair for antialiasing).
        const box = sf.inkBox(cse.w, cse.h) orelse return error.NoInkAtAll;
        const pad: f64 = 2.0;
        try std.testing.expect(@as(f64, @floatFromInt(box.x0)) >= g.x - pad);
        try std.testing.expect(@as(f64, @floatFromInt(box.x1)) <= g.x + g.w + pad);
        try std.testing.expect(@as(f64, @floatFromInt(box.y0)) >= g.y - pad);
        try std.testing.expect(@as(f64, @floatFromInt(box.y1)) <= g.y + g.h + pad);
        // Every individual cell has ink.
        i = 0;
        while (i < grid.ROWS) : (i += 1) {
            try std.testing.expect(sf.inkInRect(g.weather[i], 1.0) > 0);
            try std.testing.expect(sf.inkInRect(g.time[i], 1.0) > 0);
        }
        sf.writePng(cse.path);
    }

    // 4. MUSEUM PANEL: the pair does not exist, and the painter strokes nothing.
    const small = try renderPair(800, 600, "/tmp/kwidget_720.png", true);
    try std.testing.expect(!small.shown());
    try std.testing.expectEqual(grid.Visible.hidden_below_floor, small.visible);
    {
        const sf = try Surface.create(800, 600);
        defer sf.destroy();
        const drawn = kw.paint(sf.cr, small, sampleModel(), 18.0, 1.0);
        try std.testing.expectEqual(@as(usize, 0), drawn);
        try std.testing.expect(sf.inkBox(800, 600) == null);
    }

    std.debug.print(
        "\nrows {d}px tall on both panels · gap {d:.1} -> {d:.1} (x{d:.2}) · all six cells inked · museum panel silent\n",
        .{ g1.h, gap1, gap4, gap4 / gap1 },
    );
}

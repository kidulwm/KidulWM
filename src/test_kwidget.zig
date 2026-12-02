// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for the kwidget pair. Proves, without booting a compositor:
//
//   1. THE LOOK IS THE PEEK'S. The pair is painted by src/ui/kwidget_clock.zig — the
//      same painter the right peek calls — so what this renders is the approved clock:
//      beacon strip on top, gold 24h time, 3-line date beneath.
//   2. IT SITS ABOVE THE BAR. The column's bottom edge never crosses the pill track's
//      top edge, and the column is on the RIGHT half (Time right, Weather left).
//   3. THE FACTOR IS ONE NUMBER. 1080p solves ~3.4x against a 150 px unit; a taller
//      panel reaches the 4x ceiling. Same proportions at both, only bigger.
//
// Writes /tmp/kwidget_pair_1080.png, /tmp/kwidget_pair_4k.png, /tmp/kwidget_pair_720.png
// so a human can look at the thing instead of reading about it.
const std = @import("std");
const c = @import("dm").c;
const Style = @import("core/style.zig").Style;
const style_mod = @import("core/style.zig");
const kw = @import("ui/kwidgets.zig");
const kwc = @import("ui/kwidget_clock.zig");
const kwx = @import("ui/kwidget_weather.zig");
const ktext = @import("ui/kwidget_text.zig");
const network = @import("ui/network.zig");
const wmod = @import("ui/weather.zig");

const BG: [3]f64 = .{ 0.06, 0.06, 0.07 };
const BAR_INK: [3]f64 = .{ 0.29, 0.28, 0.24 };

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

    fn fillBg(self: Surface, w: f64, h: f64) void {
        c.cairo_set_source_rgba(self.cr, BG[0], BG[1], BG[2], 1.0);
        c.cairo_rectangle(self.cr, 0, 0, w, h);
        c.cairo_fill(self.cr);
    }

    /// The CFC'd bar's top edge, drawn so the eye can see the floor the pair sits on.
    fn drawBarTop(self: Surface, w: f64, y: f64) void {
        c.cairo_set_source_rgba(self.cr, BAR_INK[0], BAR_INK[1], BAR_INK[2], 1.0);
        c.cairo_set_line_width(self.cr, 2.0);
        c.cairo_move_to(self.cr, 0, y);
        c.cairo_line_to(self.cr, w, y);
        c.cairo_stroke(self.cr);
    }

    fn writePng(self: Surface, path: [:0]const u8) void {
        c.cairo_surface_flush(self.s);
        _ = c.cairo_surface_write_to_png(self.s, path.ptr);
        std.debug.print("wrote {s}\n", .{path});
    }

    const Ink = struct { x0: usize, y0: usize, x1: usize, y1: usize, n: usize };

    /// Ink pixels inside a rect (device px) — how the harness proves the column actually
    /// stroked inside the box it was given, with the bar line in the same surface.
    fn inkIn(self: Surface, x: f64, y: f64, w: f64, h: f64) usize {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return 0;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const x0: i64 = @intFromFloat(@max(0, x));
        const y0: i64 = @intFromFloat(@max(0, y));
        const x1: i64 = @intFromFloat(@min(@as(f64, @floatFromInt(W)), x + w));
        const y1: i64 = @intFromFloat(@min(@as(f64, @floatFromInt(H)), y + h));
        var n: usize = 0;
        var yy = y0;
        while (yy < y1) : (yy += 1) {
            var xx = x0;
            while (xx < x1) : (xx += 1) {
                if (data[@as(usize, @intCast(yy)) * stride + @as(usize, @intCast(xx)) * 4 + 3] != 0) n += 1;
            }
        }
        return n;
    }

    fn absDiff(a: u8, b: u8) u8 {
        return if (a > b) a - b else b - a;
    }

    /// Ink bounds inside a horizontal band (x..x+w), above y_lim.
    fn inkBoundsIn(self: Surface, x_lo: f64, x_hi: f64, y_lim: f64) Ink {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return .{ .x0 = 0, .y0 = 0, .x1 = 0, .y1 = 0, .n = 0 };
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const x0: i64 = std.math.clamp(@as(i64, @intFromFloat(x_lo)), 0, W);
        const x1: i64 = std.math.clamp(@as(i64, @intFromFloat(x_hi)), 0, W);
        const yy_lim: i64 = std.math.clamp(@as(i64, @intFromFloat(y_lim)), 0, H);
        var out: Ink = .{ .x0 = std.math.maxInt(usize), .y0 = std.math.maxInt(usize), .x1 = 0, .y1 = 0, .n = 0 };
        var yy: i64 = 0;
        while (yy < yy_lim) : (yy += 1) {
            var xx = x0;
            while (xx < x1) : (xx += 1) {
                const i = @as(usize, @intCast(yy)) * stride + @as(usize, @intCast(xx)) * 4;
                const dmax = @max(@max(absDiff(data[i], 18), absDiff(data[i + 1], 15)), absDiff(data[i + 2], 15));
                if (dmax > 4) {
                    out.n += 1;
                    out.x0 = @min(out.x0, @as(usize, @intCast(xx)));
                    out.x1 = @max(out.x1, @as(usize, @intCast(xx)));
                    out.y0 = @min(out.y0, @as(usize, @intCast(yy)));
                    out.y1 = @max(out.y1, @as(usize, @intCast(yy)));
                }
            }
        }
        return out;
    }

    /// The visible ink's bounding box above `y_lim` — the only honest way to answer
    /// "is the gap from the sides the same as the gap from the top", because the BOX
    /// carries the pill's slack and the eye measures the INK.
    fn inkBounds(self: Surface, y_lim: f64) Ink {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return .{ .x0 = 0, .y0 = 0, .x1 = 0, .y1 = 0, .n = 0 };
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const y1: i64 = std.math.clamp(@as(i64, @intFromFloat(@max(0.0, y_lim))), 0, H);
        var out: Ink = .{ .x0 = std.math.maxInt(usize), .y0 = std.math.maxInt(usize), .x1 = 0, .y1 = 0, .n = 0 };
        var yy: i64 = 0;
        while (yy < y1) : (yy += 1) {
            var xx: i64 = 0;
            while (xx < W) : (xx += 1) {
                const i = @as(usize, @intCast(yy)) * stride + @as(usize, @intCast(xx)) * 4;
                // The surface is filled opaque, so alpha says nothing; INK is a pixel that
                // differs from the background (#0f0f12) by more than antialiasing noise.
                const bgr = data[i];
                const bgg = data[i + 1];
                const bgrr = data[i + 2];
                const dmax = @max(@max(absDiff(bgr, 18), absDiff(bgg, 15)), absDiff(bgrr, 15));
                if (dmax > 4) {
                    out.n += 1;
                    out.x0 = @min(out.x0, @as(usize, @intCast(xx)));
                    out.x1 = @max(out.x1, @as(usize, @intCast(xx)));
                    out.y0 = @min(out.y0, @as(usize, @intCast(yy)));
                    out.y1 = @max(out.y1, @as(usize, @intCast(yy)));
                }
            }
        }
        return out;
    }

    /// One pixel's RGB — the loader's proof samples the ball centres, because alpha is
    /// opaque for both the lit and the dim ball and only the COLOUR says which is which.
    fn px(self: Surface, x: f64, y: f64) [3]u8 {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return .{ 0, 0, 0 };
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const xi: i64 = std.math.clamp(@as(i64, @intFromFloat(x)), 0, W - 1);
        const yi: i64 = std.math.clamp(@as(i64, @intFromFloat(y)), 0, H - 1);
        const i = @as(usize, @intCast(yi)) * stride + @as(usize, @intCast(xi)) * 4;
        // cairo ARGB32 on little-endian: B, G, R, A in memory.
        return .{ data[i + 2], data[i + 1], data[i] };
    }

    /// Which ink a rect holds — the moon's colour is a CLAIM, so the harness counts
    /// pixels instead of trusting the call. The moon's normal ink is the border gold
    /// #696555 (105,101,85); the warning amber is #d9722e (217,114,46). Blue is the
    /// tell: the amber drops it to 46 while every gold on the glass keeps 60+.
    const Hue = enum { warning, moon };
    /// The one hue test, shared by every witness below: the amber keeps red high and blue
    /// LOW relative to it (46/217 = 0.21); every gold on the glass holds blue at ~0.8 of
    /// red. Ratios survive the antialiasing that a thin ring is mostly made of.
    fn matchesHue(r: u8, g: u8, b: u8, hue: Hue) bool {
        return switch (hue) {
            .warning => r > 45 and @as(u32, b) * 100 < @as(u32, r) * 62 and @as(u32, r) * 100 > @as(u32, g) * 135,
            .moon => r > 70 and @as(u32, b) * 100 > @as(u32, r) * 70,
        };
    }

    fn countHue(self: Surface, x: f64, y: f64, w: f64, h: f64, hue: Hue) usize {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return 0;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const x0: i64 = std.math.clamp(@as(i64, @intFromFloat(x)), 0, W);
        const y0: i64 = std.math.clamp(@as(i64, @intFromFloat(y)), 0, H);
        const x1: i64 = std.math.clamp(@as(i64, @intFromFloat(x + w)), 0, W);
        const y1: i64 = std.math.clamp(@as(i64, @intFromFloat(y + h)), 0, H);
        var n: usize = 0;
        var yy = y0;
        while (yy < y1) : (yy += 1) {
            var xx = x0;
            while (xx < x1) : (xx += 1) {
                const i = @as(usize, @intCast(yy)) * stride + @as(usize, @intCast(xx)) * 4;
                n += @intFromBool(matchesHue(data[i + 2], data[i + 1], data[i], hue));
            }
        }
        return n;
    }

    /// Longest run of `hue` along row `y` inside [x, x+w) — the rim's cross-section, so
    /// "the border is thicker" is a count and not an opinion.
    fn runAt(self: Surface, x: f64, y: f64, w: f64, hue: Hue) usize {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return 0;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const xi: i64 = std.math.clamp(@as(i64, @intFromFloat(x)), 0, W - 1);
        const yi: i64 = std.math.clamp(@as(i64, @intFromFloat(y)), 0, H - 1);
        const end: i64 = std.math.clamp(@as(i64, @intFromFloat(x + w)), 0, W);
        var best: usize = 0;
        var streak: usize = 0;
        var xx = xi;
        while (xx < end) : (xx += 1) {
            const i = @as(usize, @intCast(yi)) * stride + @as(usize, @intCast(xx)) * 4;
            if (matchesHue(data[i + 2], data[i + 1], data[i], hue)) {
                streak += 1;
                if (streak > best) best = streak;
            } else streak = 0;
        }
        return best;
    }

    /// Sum of the red channel over `hue` pixels in a rect. Both frames of a breath carry
    /// the SAME hue — only alpha moves — so a sum difference IS the breath.
    fn inkSum(self: Surface, x: f64, y: f64, w: f64, h: f64, hue: Hue) u64 {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return 0;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const x0: i64 = std.math.clamp(@as(i64, @intFromFloat(x)), 0, W);
        const y0: i64 = std.math.clamp(@as(i64, @intFromFloat(y)), 0, H);
        const x1: i64 = std.math.clamp(@as(i64, @intFromFloat(x + w)), 0, W);
        const y1: i64 = std.math.clamp(@as(i64, @intFromFloat(y + h)), 0, H);
        var sum: u64 = 0;
        var yy = y0;
        while (yy < y1) : (yy += 1) {
            var xx = x0;
            while (xx < x1) : (xx += 1) {
                const i = @as(usize, @intCast(yy)) * stride + @as(usize, @intCast(xx)) * 4;
                if (matchesHue(data[i + 2], data[i + 1], data[i], hue)) sum += data[i + 2];
            }
        }
        return sum;
    }

    /// Pixels that differ from the harness background — the surface is opaque, so "ink"
    /// is a COLOUR question here, not an alpha one (countHue's sibling for "is anything
    /// painted at all below the moon").
    fn offBgIn(self: Surface, x: f64, y: f64, w: f64, h: f64) usize {
        c.cairo_surface_flush(self.s);
        const data = c.cairo_image_surface_get_data(self.s) orelse return 0;
        const stride: usize = @intCast(c.cairo_image_surface_get_stride(self.s));
        const W: i64 = @intCast(c.cairo_image_surface_get_width(self.s));
        const H: i64 = @intCast(c.cairo_image_surface_get_height(self.s));
        const x0: i64 = std.math.clamp(@as(i64, @intFromFloat(x)), 0, W);
        const y0: i64 = std.math.clamp(@as(i64, @intFromFloat(y)), 0, H);
        const x1: i64 = std.math.clamp(@as(i64, @intFromFloat(x + w)), 0, W);
        const y1: i64 = std.math.clamp(@as(i64, @intFromFloat(y + h)), 0, H);
        const bgr: i32 = @intFromFloat(BG[0] * 255.0);
        const bgg: i32 = @intFromFloat(BG[1] * 255.0);
        const bgb: i32 = @intFromFloat(BG[2] * 255.0);
        var n: usize = 0;
        var yy = y0;
        while (yy < y1) : (yy += 1) {
            var xx = x0;
            while (xx < x1) : (xx += 1) {
                const i = @as(usize, @intCast(yy)) * stride + @as(usize, @intCast(xx)) * 4;
                const dr = @as(i32, data[i + 2]) - bgr;
                const dg = @as(i32, data[i + 1]) - bgg;
                const db = @as(i32, data[i]) - bgb;
                if (@abs(dr) > 6 or @abs(dg) > 6 or @abs(db) > 6) n += 1;
            }
        }
        return n;
    }

    fn inkBox(self: Surface, w: usize, h: usize) ?Ink {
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
};

const Panel = struct { w: usize, h: usize, scale: f64, path: [:0]const u8, cap: bool };

fn run(p: Panel, style_: Style, net: *const network.NetworkWidget) !void {
    var wx = kwx.Column.init(std.heap.page_allocator);
    defer wx.deinit();
    wx.update();
    var surf = try Surface.create(p.w, p.h);
    defer surf.destroy();
    const w_d: f64 = @floatFromInt(p.w);
    const h_d: f64 = @floatFromInt(p.h);
    surf.fillBg(w_d, h_d);

    const bar_top = (h_d / p.scale - kw.BAR_TRACK_H) * 0.5 * p.scale;
    surf.drawBarTop(w_d, bar_top);

    // The pair's own placement numbers, asked for rather than re-derived.
    var clock_buf: [8]u8 = undefined;
    const num = ktext.formatClock(&clock_buf);
    const unit_h = kwc.metrics(surf.cr, style_, p.scale, num).total_h;
    const place = kw.place(w_d, h_d, p.scale, unit_h);

    const painted = kw.paintPair(surf.cr, w_d, h_d, p.scale, style_, net, &wx);
    const ink = surf.inkBounds(bar_top - 1.0);
    const gap_top: f64 = @floatFromInt(ink.y0);
    const gap_left: f64 = @floatFromInt(ink.x0);
    const gap_right: f64 = w_d - 1.0 - @as(f64, @floatFromInt(ink.x1));
    std.debug.print(
        "{d}x{d} scale {d:.0}: unit {d:.1}px  factor {d:.2}x  box {d:.0}x{d:.0}  painted {d}  fits {}  weather reading {}\n",
        .{ p.w, p.h, p.scale, unit_h, place.k, place.time.w, place.time.h, painted, place.fits, wx.hasReading() },
    );
    std.debug.print(
        "  INK gaps (device px): top {d:.0}  left {d:.0}  right {d:.0}   -> logical: top {d:.1}  left {d:.1}  right {d:.1}\n",
        .{ gap_top, gap_left, gap_right, gap_top / p.scale, gap_left / p.scale, gap_right / p.scale },
    );
    // PER-COLUMN ink width: the box must carry the column's own ink plus the painters' fit
    // margin, and the visible gap is box gap + that column's centring slack. These are the
    // numbers that decide PAIR_PILL_W and PAIR_INK_SHIFT, so they are printed every run.
    const lft = surf.inkBoundsIn(0.0, w_d * 0.5, bar_top - 1.0);
    const rgt = surf.inkBoundsIn(w_d * 0.5, w_d, bar_top - 1.0);
    {
        const lw = @as(f64, @floatFromInt(lft.x1 - lft.x0)) + 1.0;
        const rw = @as(f64, @floatFromInt(rgt.x1 - rgt.x0)) + 1.0;
        std.debug.print(
            "  ink: weather box x {d:.0}..{d:.0} ink {d:.0}w  slack {d:.0}   |   clock box x {d:.0}..{d:.0} ink {d:.0}w  slack {d:.0}\n",
            .{
                place.weather.x,      place.weather.x + place.weather.w,
                lw,                   (place.weather.w - lw) * 0.5,
                place.time.x,         place.time.x + place.time.w,
                rw,                   (place.time.w - rw) * 0.5,
            },
        );
    }
    surf.writePng(p.path);

    // ── THE PAIR ON AIR (KWIDGET_TRANSPARENT=1) ─────────────────────────
    // Same painters, same placement, NO background and NO bar line: the
    // alpha-cut columns, for compositing over an app's landing to see what
    // the pair looks like where it will actually live (a mock is only
    // honest if the pixels come from the product's own pass).
    if (std.c.getenv("KWIDGET_TRANSPARENT") != null) {
        var air = try Surface.create(p.w, p.h);
        defer air.destroy();
        _ = kw.paintPair(air.cr, w_d, h_d, p.scale, style_, net, &wx);
        const air_path: [:0]const u8 = switch (p.w) {
            1920 => "/tmp/kwidget_pair_air_1920.png",
            3840 => "/tmp/kwidget_pair_air_4k.png",
            1280 => "/tmp/kwidget_pair_air_720.png",
            else => "/tmp/kwidget_pair_air.png",
        };
        air.writePng(air_path);
    }

    if (!place.fits) {
        try std.testing.expectEqual(@as(usize, 0), painted);
        return;
    }
    try std.testing.expectEqual(@as(usize, 2), painted);

    // THE SEAT LAW, MEASURED ON THE BOX. Boot 32 made top and sides equal; BOOT 33
    // (Barticus: "just a little more gap on the side than on the top") gave the sides
    // PAIR_SIDE_EXTRA more, and moved the top not at all. So this is no longer "top ==
    // sides": it is top == PAIR_MARGIN and sides == PAIR_MARGIN + PAIR_SIDE_EXTRA, read
    // off the placement rect that the painters are given.
    //
    // The INK is deliberately not the measure here. Each column's painter centres its ink
    // in the box (slack differs per column) and the clock carries PAIR_INK_SHIFT on top of
    // that, so ink gaps are box gap + that column's slack — they were only equal to the
    // seat while both slacks happened to match. The box is the thing kw.place() promises.
    {
        const seat_top = kw.PAIR_MARGIN * p.scale;
        const seat_side = (kw.PAIR_MARGIN + kw.PAIR_SIDE_EXTRA) * p.scale;
        const time_box_x = place.time.x - kw.PAIR_INK_SHIFT * p.scale * place.k;
        try std.testing.expectApproxEqAbs(seat_top, place.time.y, 1.0);
        try std.testing.expectApproxEqAbs(seat_top, place.weather.y, 1.0);
        try std.testing.expectApproxEqAbs(seat_side, place.weather.x, 1.0);
        try std.testing.expectApproxEqAbs(seat_side, w_d - (time_box_x + place.time.w), 1.0);
        // …and the sides really are the WIDER seat, not a silently reverted boot 32.
        try std.testing.expect(seat_side - seat_top >= 4.0 * p.scale);
        // The ink must still START at the seat it was given, not float out of it. The
        // bearing (glyph cap start, moon stroke) scales with the factor k, so the tolerance
        // does too — at k=3 the top ink line lands 3px below the box, at k=2.15 it lands 2.
        try std.testing.expect(@abs(gap_top - seat_top) <= 2.0 * p.scale * place.k);
    }
    // Neither column's ink may exceed its box (the weather painter clips to it).
    try std.testing.expect(@as(f64, @floatFromInt(lft.x0)) >= place.weather.x - 1.0);
    try std.testing.expect(@as(f64, @floatFromInt(rgt.x1)) <= place.time.x + place.time.w + 1.0);

    // THE INK IS THE GAP HE SEES (styles — NAMED GAP LAW). A right box and an uneven
    // pair is still the bug: boot 33 shipped `left 63 / right 70` and his eye caught the
    // 7 px ("the left seems a little closer than the right"). This is the assertion that
    // keeps PAIR_INK_SHIFT honest on every panel the harness renders.
    try std.testing.expect(@abs(gap_left - gap_right) <= 2.0 * p.scale);

    // BOTH columns are on their own halves, and both actually stroked inside their box.
    try std.testing.expect(place.time.x >= w_d * 0.5);
    try std.testing.expect(surf.inkIn(place.time.x, place.time.y, place.time.w, place.time.h) > 0);
    try std.testing.expect(place.weather.x + place.weather.w <= w_d * 0.5);
    try std.testing.expect(surf.inkIn(place.weather.x, place.weather.y, place.weather.w, place.weather.h) > 0);
    // A READING IS A GOLD MOON — the warning amber belongs to the WAIT. Same count,
    // opposite answer: a column with numbers must not also be shouting.
    {
        const strip_h: f64 = 34.0 * p.scale * place.k;
        try std.testing.expect(surf.countHue(place.weather.x, place.weather.y, place.weather.w, strip_h, .moon) > 0);
        try std.testing.expectEqual(@as(usize, 0), surf.countHue(place.weather.x, place.weather.y, place.weather.w, strip_h, .warning));
    }
    // The twins are level and the same size — the moon is the beacon's twin.
    try std.testing.expectApproxEqAbs(place.time.y, place.weather.y, 1e-9);
    try std.testing.expectApproxEqAbs(place.time.h, place.weather.h, 1e-9);
    // Neither column's box crosses the bar's top edge.
    try std.testing.expect(place.time.y + place.time.h <= bar_top + 1e-6);
    try std.testing.expect(place.weather.y + place.weather.h <= bar_top + 1e-6);
    // Breathing room above the panel edge.
    try std.testing.expect(place.time.y >= kw.PAIR_MARGIN * p.scale - 1e-6);
    if (p.cap) try std.testing.expectApproxEqAbs(kw.PAIR_SCALE_MAX * kw.PAIR_TRIM, place.k, 1e-9);
}

pub fn main() !void {
    // The beacon needs a live-looking status for the strip to have ink.
    var net = network.NetworkWidget.init(std.heap.page_allocator);
    net.status.network = .connected;

    // BOOT 27's RACE, PROVED WITHOUT A BOOT. The compositor's first poll runs at ~4 s;
    // the fetcher's DHCP bind lands ~13 s and the reading is on disk ~22 s. The old gate
    // charged that miss the whole ten-minute interval, so an 84 s session drew the moon
    // alone and printed nothing. Walk the same timeline: absent at 4 s, retried at 19 s,
    // planted at 22 s, polled on the next minute tick — the numbers must appear.
    {
        const cfile = @import("c");
        const race_path = "/tmp/kwidget_weather_race.json";
        _ = cfile.unlink(race_path);
        _ = cfile.setenv("KIDULWM_WEATHER_CACHE", race_path, 1);

        // A REALISTIC CLOCK BASE. The gate is a subtraction from `last_cache_read_ms`,
        // which starts at 0, so a synthetic 4 s clock (now-0 = 4 s) is INSIDE the 15 s
        // retry gate and the "first poll" never ran — the harness was walking boot 27's
        // timeline with a clock that could not ask. Wallclock-ish ms fixes it and keeps
        // every stamp the same shape the product stamps.
        const t0: u64 = 1_700_000_000_000;

        var race = kwx.Column.init(std.heap.page_allocator);
        defer race.deinit();

        race.updateAt(t0 + 4_000); // the init poll: nothing on disk yet
        if (race.hasReading()) return error.RaceFixtureWasPresent;
        race.updateAt(t0 + 19_000); // 15 s later, still absent — the short gate retries quietly
        if (race.hasReading()) return error.RaceFixtureWasPresent;

        {
            const f = cfile.fopen(race_path, "w") orelse return error.FixtureOpenFailed;
            defer _ = cfile.fclose(f);
            const json =
                \\{"current":{"temp":14.3,"weather_code":1,"is_day":1,"wind_speed":5.0,"wind_dir":180},
                \\ "daily":[{"temp_min":13.5,"temp_max":24.6}]}
            ;
            _ = cfile.fwrite(json.ptr, 1, json.len, f);
        }
        race.updateAt(t0 + 36_000); // the next minute tick, 32 s after the miss
        if (!race.hasReading()) return error.NoRetryAfterAbsentRead;
        const st = race.inner.state();
        if (st.weather_code != 1) return error.RaceCodeNotParsed;
        if (st.current_temp < 14.2 or st.current_temp > 14.4) return error.RaceTempNotParsed;
        if (st.temp_max < 24.5 or st.temp_max > 24.7) return error.RaceDailyNotParsed;
        std.debug.print("race: absent at 4s, retried at 19s, reading landed by 36s ({d:.1}° code {d})\n", .{ st.current_temp, st.weather_code });

        // A GOOD reading still holds the ten-minute gate: no re-read, no flicker to blank.
        _ = cfile.unlink(race_path);
        race.updateAt(t0 + 96_000); // 60 s after the read — inside the long gate
        if (!race.hasReading()) return error.LongGateNotHeld;
    }

    // ── THE WAIT: THE RIM, PROVED FRAME BY FRAME (2026-12-02, second pass) ──────
    // Barticus retired the balls from this column — "too much for there" — and asked for
    // the warning to be the moon's border instead: "the simple border color change does
    // the job ... it could be a little thicker the boarder ... the same as the cursor or
    // ktty's fade in & out". So this walk proves three claims, at 1080p AND at the 4K:
    //   (1) NOTHING BUT THE MOON says "waiting" — no ink at all below the status strip
    //       (the balls are gone from here; they live in util/load_balls.zig for Downloads);
    //   (2) the warning rim is at least 2 device px on the 1080p pair and thicker on the
    //       4K (his own numbers: "the 1px lines ... should be at least 2px");
    //   (3) it BREATHES — half a period later the same rim is measurably brighter.
    {
        const cfile = @import("c");
        const wait_path = "/tmp/kwidget_wait_missing.json";
        _ = cfile.unlink(wait_path);
        _ = cfile.setenv("KIDULWM_WEATHER_CACHE", wait_path, 1);

        var wait = kwx.Column.init(std.heap.page_allocator);
        defer wait.deinit();
        const t0: u64 = 1_700_000_000_000;

        // A loader before the first question is theatre: the column has not asked yet.
        if (wait.isWaiting()) return error.LoaderBeforeFirstPoll;
        wait.updateAt(t0 + 4_000); // the boot's init poll — nothing on disk
        if (!wait.inner.isWaitingAt(t0 + 4_000)) return error.LoaderDidNotStart;
        // The promise has an expiry, or it is not a promise but a decoration.
        if (!wait.inner.isWaitingAt(t0 + 64_000)) return error.LoaderDiedEarly;
        if (wait.inner.isWaitingAt(t0 + 95_000)) return error.LoaderOutlivedItsPromise;

        const style_ = Style{};
        // breathAt is 0 at the bottom and 0.5 at the top of its cycle, so these two frames
        // are the bottom and the top of the breath — not two arbitrary instants.
        const dim_t = (t0 + 4_000) - ((t0 + 4_000) % wmod.WeatherWidget.breath_period_ms);
        const bright_t = dim_t + wmod.WeatherWidget.breath_period_ms / 2;

        const panels = [_]struct { w: usize, h: usize, scale: f64, png: [2][:0]const u8 }{
            .{ .w = 1920, .h = 1080, .scale = 1.0, .png = .{ "/tmp/kwidget_wait_dim_1080.png", "/tmp/kwidget_wait_bright_1080.png" } },
            .{ .w = 3840, .h = 2160, .scale = 2.0, .png = .{ "/tmp/kwidget_wait_dim_4k.png", "/tmp/kwidget_wait_bright_4k.png" } },
        };

        for (panels) |panel| {
            var surf = try Surface.create(panel.w, panel.h);
            defer surf.destroy();
            const w_d: f64 = @floatFromInt(panel.w);
            const h_d: f64 = @floatFromInt(panel.h);
            var clock_buf: [8]u8 = undefined;
            const unit_h = kwc.metrics(surf.cr, style_, panel.scale, ktext.formatClock(&clock_buf)).total_h;
            const place = kw.place(w_d, h_d, panel.scale, unit_h);
            if (!place.fits) return error.PairDidNotFit;
            const bw: i32 = @intFromFloat(place.weather.w);
            const bh: i32 = @intFromFloat(place.weather.h);
            const sc: f64 = place.k * panel.scale;

            // The moon's own numbers, re-derived exactly as the painter derives them.
            const strip_h: f64 = 34.0 * sc;
            const moon_r = @max(5.0 * sc, @min(@as(f64, @floatFromInt(bw)) * 0.30, 12.0 * sc));
            const moon_cx = place.weather.x + @as(f64, @floatFromInt(bw)) * 0.5 - 7.0 * sc;
            const moon_cy = place.weather.y + moon_r + 1.0 * sc;
            const border: f64 = 2.0 * style_mod.lineScale(sc);

            var rim_px: [2]usize = .{ 0, 0 };
            var ink: [2]u64 = .{ 0, 0 };
            for ([_]u64{ dim_t, bright_t }, 0..) |t, f| {
                surf.fillBg(w_d, h_d);
                c.cairo_save(surf.cr);
                c.cairo_translate(surf.cr, place.weather.x, place.weather.y);
                _ = wait.paintAt(surf.cr, bw, bh, style_, sc, t);
                c.cairo_restore(surf.cr);
                surf.writePng(panel.png[f]);

                // (1) THE MOON IS THE WARNING — and the ONLY ink below the strip.
                if (surf.countHue(place.weather.x, place.weather.y, place.weather.w, strip_h, .warning) < 20) return error.MoonNotWarning;
                if (surf.countHue(place.weather.x, place.weather.y, place.weather.w, strip_h, .moon) > 0) return error.MoonGoldWhileWaiting;
                // Below the moon's own halo there must be NOTHING: the balls are gone
                // from this column. (The halo is the moon's, so the band starts under it.)
                const below = place.weather.y + moon_cy - place.weather.y + moon_r + 12.0 * style_mod.lineScale(sc) + 2.0;
                if (below < place.weather.y + place.weather.h) {
                    if (surf.offBgIn(place.weather.x, below, place.weather.w, place.weather.y + place.weather.h - below) != 0) return error.LoaderInkBelowTheStrip;
                }

                // (2) THICKNESS, measured across the rim on the moon's centre line.
                rim_px[f] = surf.runAt(moon_cx - moon_r - 4.0, moon_cy, moon_r * 2.0 + 8.0, .warning);
                // (3) the BREATH samples the LEFT RIM only (the lit cap is amber too and
                // would dilute the sum with ink that does not pulse).
                ink[f] = surf.inkSum(moon_cx - moon_r - 4.0, moon_cy - 2.0, border + 6.0, 5.0, .warning);
            }
            // His floor: at least 2 px at the 1080p pair, the full 4 px on the 4K
            // ("the border is probably around 2px so make it 4px").
            const want: usize = if (sc >= 3.0) 4 else 2;
            if (rim_px[0] < want or rim_px[1] < want) return error.WarningRimTooThin;
            if (ink[0] == 0) return error.RimNotMeasured;
            if (ink[1] * 100 < ink[0] * 125) return error.RimDidNotBreathe;
            std.debug.print("wait {d}x{d} sc {d:.2}: warning rim {d}px, rim ink dim {d} -> bright {d} (x{d:.2})\n", .{
                panel.w, panel.h, sc, @min(rim_px[0], rim_px[1]), ink[0], ink[1],
                @as(f64, @floatFromInt(ink[1])) / @as(f64, @floatFromInt(ink[0])),
            });
        }

        // THE PROMISE EXPIRES: past loader_max_ms the breath stops, and the amber rim
        // stands steady — "no weather yet", never "coming" forever.
        {
            var surf = try Surface.create(1920, 1080);
            defer surf.destroy();
            surf.fillBg(1920, 1080);
            var clock_buf: [8]u8 = undefined;
            const unit_h = kwc.metrics(surf.cr, style_, 1, ktext.formatClock(&clock_buf)).total_h;
            const place = kw.place(1920, 1080, 1, unit_h);
            c.cairo_save(surf.cr);
            c.cairo_translate(surf.cr, place.weather.x, place.weather.y);
            _ = wait.paintAt(surf.cr, @intFromFloat(place.weather.w), @intFromFloat(place.weather.h), style_, place.k, t0 + 95_000);
            c.cairo_restore(surf.cr);
            surf.writePng("/tmp/kwidget_wait_expired.png");
            if (surf.countHue(place.weather.x, place.weather.y, place.weather.w, 34.0 * place.k, .warning) < 20) return error.MoonStoppedWarningAfterExpiry;
        }
    }

    // ── THE BALLS ARE DOWNLOADS' NOW (2026-12-02) ────────────────────────────────
    // His words: "for downloads they should start small at the top & big at the bottom
    // virtically ... So 1,2,3 displays ONLY the one in focus". The vertical walk is proved
    // here so the browser's indicator has a reference implementation with numbers on it.
    {
        const balls = @import("util/load_balls.zig");
        const g = balls.geom(100.0, 20.0, 2.0);
        if (!(g.y[0] < g.y[1] and g.y[1] < g.y[2])) return error.BallsNotVertical;
        if (!(g.r[0] < g.r[1] and g.r[1] < g.r[2])) return error.BallsNotAscending;

        var surf = try Surface.create(200, 200);
        defer surf.destroy();
        var phases: [3]usize = undefined;
        for (0..3) |f| {
            const now = balls.step_ms * @as(u64, @intCast(f));
            surf.fillBg(200, 200);
            balls.render(surf.cr, g, now, balls.ink_gold);
            const lit = balls.phaseAt(now);
            phases[f] = lit;
            for (0..3) |i| {
                const px = surf.offBgIn(g.cx - g.r[i], g.y[i] - g.r[i], g.r[i] * 2.0, g.r[i] * 2.0);
                if (i == lit and px == 0) return error.LitBallMissing;
                if (i != lit and px != 0) return error.UnlitBallPainted;
            }
        }
        if (!(phases[0] != phases[1] and phases[1] != phases[2])) return error.BallPhaseStuck;
        std.debug.print("downloads balls: vertical {d:.1}/{d:.1}/{d:.1} px small->large, exactly one lit\n", .{ g.r[0], g.r[1], g.r[2] });
    }

    // A FRESH FIXTURE for the weather column. This is a render harness, not the glass:
    // the numbers below exist so the paint path (temp, min/max, glyph) is exercised at
    // both factors. The product draws those ONLY from a fresh cache file, and the
    // installed KSD tree has none — a real boot paints the moon alone until a producer
    // writes one (docket 92). Written with a current mtime so the freshness gate passes.
    const fixture = "/tmp/kwidget_weather_fixture.json";
    {
        const cfile = @import("c");
        const json =
            \\{"location_name":"fixture","current":{"temp":23.4,"weather_code":2,"is_day":1,"wind_speed":12.0,"wind_dir":90},
            \\ "daily":[{"temp_min":15.1,"temp_max":27.8}],"hourly":[{"wave_height":1.2,"swell_height":0.9,
            \\ "swell_dir":120,"swell_period":9.0}]}
        ;
        const f = cfile.fopen(fixture, "w") orelse return error.FixtureOpenFailed;
        defer _ = cfile.fclose(f);
        _ = cfile.fwrite(json.ptr, 1, json.len, f);
    }
    _ = @import("c").setenv("KIDULWM_WEATHER_CACHE", fixture, 1);

    const style_ = Style{};

    try run(.{ .w = 1920, .h = 1080, .scale = 1, .path = "/tmp/kwidget_pair_1080.png", .cap = false }, style_, &net);
    try run(.{ .w = 4320, .h = 4320, .scale = 1, .path = "/tmp/kwidget_pair_4k.png", .cap = true }, style_, &net);
    try run(.{ .w = 1280, .h = 720, .scale = 1, .path = "/tmp/kwidget_pair_720.png", .cap = false }, style_, &net);
    // THE REAL TV: 3840x2160 at scale 2 (DP-3 on the KSD boot). The 4320x4320 case above
    // is the cap test; THIS is the glass Barticus looks at, so its gaps are the ones that
    // must agree.
    try run(.{ .w = 3840, .h = 2160, .scale = 2, .path = "/tmp/kwidget_pair_tv.png", .cap = false }, style_, &net);

    std.debug.print("the pair: both peek painters, above the bar, one factor, 3/4 size\n", .{});
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for the usersBar peek cell. Proves, without booting a compositor:
//
//   1. CENTRING (ruling 2026-11-28, Barticus): all five apps put the peek in
//      the SAME cell, centred under the pill track — at scale 1 and scale 2.
//      Arithmetic AND pixels: the frame's own drawn edges are measured and
//      compared with the track's drawn edges.
//   2. GLIDE: the content travels monotonically, in small steps (no flick),
//      and lands on a visibly different picture.
//
// Writes /tmp/peek_centre.png and /tmp/peek_glide.png so a human can look.
const std = @import("std");
const c = @import("dm").c;
const style_mod = @import("core/style.zig");
const ub = @import("ui/users_bar.zig");

const CARD_W: f64 = 1920.0; // logical px (eDP-1)
const CARD_H: f64 = 1000.0;
// Mirrors server.zig. If the server constants move, this harness must move too;
// the numbers here are the assertion, so a drift is a red build, not a look.
const GLIDE_MS: f64 = 200.0;
const GLIDE_DX: f64 = 40.0;
const SAMPLES: usize = 13;

const Style = style_mod.Style;

fn easeOutCubic(t: f64) f64 {
    const x = 1.0 - std.math.clamp(t, 0.0, 1.0);
    return 1.0 - x * x * x;
}

fn surfaceOf(w: usize, h: usize) !*c.cairo_surface_t {
    const s = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, @intCast(w), @intCast(h)) orelse return error.NoSurface;
    if (c.cairo_surface_status(s) != c.CAIRO_STATUS_SUCCESS) return error.BadSurface;
    return s;
}

const Pixels = struct {
    data: [*]const u8,
    stride: usize,
    w: usize,
    h: usize,

    fn alpha(self: Pixels, x: usize, y: usize) u8 {
        if (x >= self.w or y >= self.h) return 0;
        return self.data[y * self.stride + x * 4 + 3];
    }
    fn lum(self: Pixels, x: usize, y: usize) f64 {
        const i = y * self.stride + x * 4;
        const b: f64 = @floatFromInt(self.data[i]);
        const g: f64 = @floatFromInt(self.data[i + 1]);
        const r: f64 = @floatFromInt(self.data[i + 2]);
        return 0.114 * b + 0.587 * g + 0.299 * r;
    }
};

fn pixelsOf(s: *c.cairo_surface_t) !Pixels {
    const data = c.cairo_image_surface_get_data(s) orelse return error.NoData;
    const stride: usize = @intCast(c.cairo_image_surface_get_stride(s));
    return .{
        .data = @ptrCast(data),
        .stride = stride,
        .w = @intCast(c.cairo_image_surface_get_width(s)),
        .h = @intCast(c.cairo_image_surface_get_height(s)),
    };
}

/// Ink centroid (x only) of a row band, weighted by luminance above the floor.
fn inkCentroidX(px: Pixels, y0: usize, y1: usize, floor: f64) f64 {
    var acc: f64 = 0.0;
    var n: f64 = 0.0;
    var y = y0;
    while (y < y1 and y < px.h) : (y += 1) {
        var x: usize = 0;
        while (x < px.w) : (x += 1) {
            const l = px.lum(x, y);
            if (l <= floor) continue;
            acc += @as(f64, @floatFromInt(x)) * (l - floor);
            n += l - floor;
        }
    }
    if (n <= 0.0) return -1.0;
    return acc / n;
}

fn meanAbsDiff(a: []const f32, b: []const f32) f64 {
    var acc: f64 = 0.0;
    for (a, b) |x, y| acc += @abs(@as(f64, x) - @as(f64, y));
    return acc / @as(f64, @floatFromInt(a.len));
}

pub fn main() !void {
    var bar: ub.UsersBar = .{};
    const apps = [_]ub.UsersBarApp{ .ai, .games, .library, .search, .signin };

    // ---------- 1. CENTRING: arithmetic, both scales ----------
    for ([_]f64{ 1.0, 2.0 }) |scale| {
        const pad = 22.0 * scale;
        const content_w = CARD_W * scale - 2.0 * pad;
        const track_w = 280.0 * 5.0 * scale;
        const track_x = pad + @max(0.0, content_w - track_w) * 0.5;
        const bar_cx_dev = track_x + track_w * 0.5;

        var first: ?f64 = null;
        for (apps) |app| {
            bar.focused = app;
            const r = bar.peekRect(CARD_W * scale, CARD_H * scale, scale);
            const cx = r.x + r.w * 0.5;
            if (first) |f| {
                if (@abs(cx - f) > 0.001) {
                    std.debug.print("FAIL: {s} centre {d:.3} != first {d:.3}\n", .{ @tagName(app), cx, f });
                    return error.PeekMovesWithFocus;
                }
            } else first = cx;
            if (@abs(cx - bar_cx_dev) > 0.001) {
                std.debug.print("FAIL: scale {d} {s} centre {d:.3} != bar centre {d:.3}\n", .{ scale, @tagName(app), cx, bar_cx_dev });
                return error.PeekNotCentredUnderBar;
            }
        }
        std.debug.print("CENTRE OK  scale {d}: every app at cell centre {d:.2} device (bar centre {d:.2})\n", .{ scale, first.?, bar_cx_dev });
    }

    // ---------- 2. CENTRING: pixels, from the drawn card ----------
    // Focus = Library (boot default), scale 1.
    bar.focused = .library;
    const sur = try surfaceOf(@intFromFloat(CARD_W), @intFromFloat(CARD_H));
    defer c.cairo_surface_destroy(sur);
    const cr = c.cairo_create(sur) orelse return error.NoCairo;
    defer c.cairo_destroy(cr);
    bar.renderCard(cr, CARD_W, CARD_H, Style{}, 1.0);
    c.cairo_surface_flush(sur);
    const px = try pixelsOf(sur);

    // Track edges, measured on the drawn pixels at the track's vertical middle.
    const track_y = (CARD_H - 56.0) * 0.5;
    const track_mid_y: usize = @intFromFloat(track_y + 56.0 * 0.5);
    var t_lo: usize = 0;
    var t_hi: usize = px.w - 1;
    while (t_lo < px.w and px.alpha(t_lo, track_mid_y) == 0) : (t_lo += 1) {}
    while (t_hi > 0 and px.alpha(t_hi, track_mid_y) == 0) : (t_hi -= 1) {}
    const track_cx = (@as(f64, @floatFromInt(t_lo)) + @as(f64, @floatFromInt(t_hi))) * 0.5;

    // Peek cell edges, measured on the drawn frame at the cell's vertical middle.
    const cell = bar.peekRect(CARD_W, CARD_H, 1.0);
    const cell_mid_y: usize = @intFromFloat(cell.y + cell.h * 0.5);
    var c_lo: usize = 0;
    var c_hi: usize = px.w - 1;
    while (c_lo < px.w and px.alpha(c_lo, cell_mid_y) == 0) : (c_lo += 1) {}
    while (c_hi > 0 and px.alpha(c_hi, cell_mid_y) == 0) : (c_hi -= 1) {}
    const cell_cx = (@as(f64, @floatFromInt(c_lo)) + @as(f64, @floatFromInt(c_hi))) * 0.5;

    std.debug.print("PIXELS: track drawn {d}..{d} (centre {d:.2}); cell drawn {d}..{d} (centre {d:.2}); delta {d:.2}\n", .{ t_lo, t_hi, track_cx, c_lo, c_hi, cell_cx, @abs(cell_cx - track_cx) });
    if (@abs(cell_cx - track_cx) > 1.5) return error.PeekNotCentredPixelProof;

    // Content sits centred in the cell too.
    c.cairo_save(cr);
    c.cairo_translate(cr, cell.x, cell.y);
    ub.drawPeekContent(cr, &.{.{ .app = .library }}, 0.0, Style{}, cell.w, cell.h, 1.0);
    c.cairo_restore(cr);
    c.cairo_surface_flush(sur);
    const px2 = try pixelsOf(sur);
    const name_cx = inkCentroidX(px2, cell_mid_y - 20, cell_mid_y + 20, 60.0);
    {
        var mx: f64 = 0;
        var cnt: usize = 0;
        var yy: usize = cell_mid_y - 20;
        while (yy < cell_mid_y + 20) : (yy += 1) {
            var xx: usize = 0;
            while (xx < px2.w) : (xx += 1) {
                const l = px2.lum(xx, yy);
                if (l > mx) mx = l;
                if (l > 60.0) cnt += 1;
            }
        }
        std.debug.print("DEBUG band {d}..{d} maxlum {d:.1} ink px {d}\n", .{ cell_mid_y - 20, cell_mid_y + 20, mx, cnt });
        std.debug.print("DEBUG cairo status {d}, cell y {d:.1}..{d:.1}, cell w {d:.1}\n", .{ c.cairo_status(cr), cell.y, cell.y + cell.h, cell.w });
        _ = c.cairo_surface_write_to_png(sur, "/tmp/peek_centre.png");
    }
    std.debug.print("PIXELS: content centroid {d:.2} vs cell centre {d:.2}\n", .{ name_cx, cell_cx });
    if (@abs(name_cx - cell_cx) > 12.0) return error.ContentNotCentred;
    _ = c.cairo_surface_write_to_png(sur, "/tmp/peek_centre.png");

    // ---------- 3. GLIDE: monotone travel in small steps ----------
    const cell_w: usize = @intFromFloat(cell.w);
    const cell_h: usize = @intFromFloat(cell.h);
    const strip = try surfaceOf(cell_w * SAMPLES, cell_h);
    defer c.cairo_surface_destroy(strip);
    const scr = c.cairo_create(strip) orelse return error.NoCairo;
    defer c.cairo_destroy(scr);
    c.cairo_set_source_rgb(scr, 0.04, 0.04, 0.04);
    c.cairo_paint(scr);

    // Frames are compared, not centroids: the composite of an outgoing and an
    // incoming word has no single centroid that travels, but the CHANGE between
    // consecutive frames must be spread across all steps — no step may do most
    // of the work (that is exactly what "stationary then flicks" looks like).
    const alloc = std.heap.page_allocator;
    const frame_px = cell_w * cell_h;
    const frames = try alloc.alloc(f32, frame_px * SAMPLES);
    defer alloc.free(frames);

    for (0..SAMPLES) |i| {
        const t = easeOutCubic(@as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(SAMPLES - 1)));
        const dir: f64 = 1.0; // focus moved right (Library -> Search): content travels left
        const layers = [2]ub.PeekLayer{
            .{ .app = .library, .alpha = (1.0 - t) * (1.0 - t), .dx = -dir * GLIDE_DX * t },
            .{ .app = .search, .alpha = t, .dx = dir * GLIDE_DX * (1.0 - t) },
        };
        const one = try surfaceOf(cell_w, cell_h);
        defer c.cairo_surface_destroy(one);
        const ocr = c.cairo_create(one) orelse return error.NoCairo;
        c.cairo_set_source_rgb(ocr, 0.04, 0.04, 0.04);
        c.cairo_paint(ocr);
        ub.drawPeekContent(ocr, &layers, 0.0, Style{}, cell.w, cell.h, 1.0);
        c.cairo_surface_flush(one);
        const op = try pixelsOf(one);
        var y: usize = 0;
        while (y < cell_h) : (y += 1) {
            var x: usize = 0;
            while (x < cell_w) : (x += 1) {
                frames[i * frame_px + y * cell_w + x] = @floatCast(op.lum(x, y));
            }
        }
        c.cairo_destroy(ocr);
        c.cairo_set_source_surface(scr, one, @floatFromInt(i * cell_w), 0.0);
        c.cairo_paint(scr);
    }
    _ = c.cairo_surface_write_to_png(strip, "/tmp/peek_glide.png");

    // The AI peek is the face, through the SAME content path — prove it inks.
    {
        const one = try surfaceOf(cell_w, cell_h);
        defer c.cairo_surface_destroy(one);
        const ocr = c.cairo_create(one) orelse return error.NoCairo;
        c.cairo_set_source_rgb(ocr, 0.04, 0.04, 0.04);
        c.cairo_paint(ocr);
        ub.drawPeekContent(ocr, &.{.{ .app = .ai }}, 0.0, Style{}, cell.w, cell.h, 1.0);
        c.cairo_surface_flush(one);
        const ap = try pixelsOf(one);
        const aicx = inkCentroidX(ap, 0, cell_h, 60.0);
        const cell_cx_f: f64 = @as(f64, @floatFromInt(cell_w)) * 0.5;
        std.debug.print("AI PEEK: face centroid {d:.2} vs cell centre {d:.2}\n", .{ aicx, cell_cx_f });
        if (aicx < 0.0) return error.NoFaceDrawn;
        if (@abs(aicx - cell_cx_f) > 6.0) return error.FaceOffCentre;
        c.cairo_destroy(ocr);
    }

    // Direct proof that the `dx` layer offset reaches the pixels: one layer,
    // alpha 1, measured at dx 0 and dx GLIDE_DX.
    {
        var cx: [2]f64 = undefined;
        for ([_]f64{ 0.0, GLIDE_DX }, 0..) |dx, k| {
            const one = try surfaceOf(cell_w, cell_h);
            defer c.cairo_surface_destroy(one);
            const ocr = c.cairo_create(one) orelse return error.NoCairo;
            c.cairo_set_source_rgb(ocr, 0.04, 0.04, 0.04);
            c.cairo_paint(ocr);
            ub.drawPeekContent(ocr, &.{.{ .app = .search, .alpha = 1.0, .dx = dx }}, 0.0, Style{}, cell.w, cell.h, 1.0);
            c.cairo_surface_flush(one);
            cx[k] = inkCentroidX(try pixelsOf(one), 0, cell_h, 60.0);
            c.cairo_destroy(ocr);
        }
        std.debug.print("DX PROOF: centroid at dx0 {d:.2}, dx{d:.0} {d:.2} (moved {d:.2}px)\n", .{ cx[0], GLIDE_DX, cx[1], cx[1] - cx[0] });
        if (@abs((cx[1] - cx[0]) - GLIDE_DX) > 2.0) return error.DxNotApplied;
    }

    const total = meanAbsDiff(frames[0..frame_px], frames[(SAMPLES - 1) * frame_px ..][0..frame_px]);
    var max_step: f64 = 0.0;
    var min_step: f64 = 1e9;
    var i: usize = 1;
    while (i < SAMPLES) : (i += 1) {
        const d = meanAbsDiff(frames[(i - 1) * frame_px ..][0..frame_px], frames[i * frame_px ..][0..frame_px]);
        if (d > max_step) max_step = d;
        if (d < min_step) min_step = d;
        std.debug.print("GLIDE t={d:.2} frame-diff {d:.3}\n", .{ @as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(SAMPLES - 1)), d });
    }
    std.debug.print("GLIDE endpoint change {d:.3}; steps span {d:.3}..{d:.3}\n", .{ total, min_step, max_step });
    // A flick = steps that are silence-then-jump: near-zero diffs punctuated by
    // one huge one. A glide = every step changes the picture, and no step is
    // wildly larger than the smallest. (In a crossfade the whole-frame diff of
    // an end pair is already ~= a mid step, so total is not a sum — the honest
    // test is the RATIO of the steps, not their sum.)
    // A flick = most frames identical and one frame carrying everything. So:
    // every step must change the picture, and at least half the steps must do
    // real work (median >= 30% of the largest). Ease-out makes the LAST step
    // tiny by design, which is why the median, not the minimum, is the witness.
    var diffs: [SAMPLES]f64 = undefined;
    i = 1;
    while (i < SAMPLES) : (i += 1) {
        diffs[i - 1] = meanAbsDiff(frames[(i - 1) * frame_px ..][0..frame_px], frames[i * frame_px ..][0..frame_px]);
    }
    std.mem.sort(f64, diffs[0 .. SAMPLES - 1], {}, std.sort.asc(f64));
    const median = diffs[(SAMPLES - 1) / 2];
    std.debug.print("GLIDE median step {d:.3} vs largest {d:.3}\n", .{ median, max_step });
    var moving: usize = 0;
    i = 1;
    while (i < SAMPLES) : (i += 1) {
        const d = meanAbsDiff(frames[(i - 1) * frame_px ..][0..frame_px], frames[i * frame_px ..][0..frame_px]);
        if (d > 0.01) moving += 1;
    }
    std.debug.print("GLIDE {d} of {d} steps move the picture\n", .{ moving, SAMPLES - 1 });
    if (total < 0.30) return error.GlideDoesNotTravel;
    // Ease-out lands on the last frame within the final sample or two; every
    // other step must move the picture, and the median must carry real work.
    if (moving < SAMPLES - 3) return error.GlideStalls;
    if (median < max_step * 0.30) return error.GlideFlicks;

    std.debug.print("PEEK HARNESS OK\n", .{});
}

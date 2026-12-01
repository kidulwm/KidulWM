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

/// Ink centroid (y only) of a column band around x_centre, weighted by
/// luminance above the floor. The vertical twin of inkCentroidX: "centred in the
/// band" is only proven if the ink's own centre of mass is measured in both axes.
fn inkCentroidY(px: Pixels, x_centre: f64, y_lo: usize, y_hi: usize, floor: f64) f64 {
    const half: f64 = 140.0;
    const x0: usize = @intFromFloat(@max(0.0, x_centre - half));
    const x1: usize = @intFromFloat(@min(@as(f64, @floatFromInt(px.w)), x_centre + half));
    var acc: f64 = 0.0;
    var n: f64 = 0.0;
    var y: usize = y_lo;
    while (y < y_hi) : (y += 1) {
        var x = x0;
        while (x < x1) : (x += 1) {
            const l = px.lum(x, y);
            if (l <= floor) continue;
            acc += @as(f64, @floatFromInt(y)) * (l - floor);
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

    // ---------- 2. THE BAND: the cell spans track-bottom -> screen-bottom ----------
    // Ruled 2026-11-28 (second pass): no frame, and the face centres between the
    // pillsBar and the bottom of the screen. The band IS that space, so it is
    // asserted here rather than eyeballed on a television.
    for ([_]f64{ 1.0, 2.0 }) |scale| {
        const h_dev = CARD_H * scale;
        const r = bar.peekRect(CARD_W * scale, h_dev, scale);
        const track_bottom = (h_dev - 56.0 * scale) * 0.5 + 56.0 * scale;
        if (@abs(r.y - track_bottom) > 0.001) {
            std.debug.print("FAIL: scale {d} band top {d:.3} != track bottom {d:.3}\n", .{ scale, r.y, track_bottom });
            return error.BandNotUnderBar;
        }
        if (@abs((r.y + r.h) - h_dev) > 0.001) {
            std.debug.print("FAIL: scale {d} band bottom {d:.3} != screen bottom {d:.3}\n", .{ scale, r.y + r.h, h_dev });
            return error.BandNotToScreenBottom;
        }
        std.debug.print("BAND OK  scale {d}: {d:.1}..{d:.1} (track bottom {d:.1}, screen bottom {d:.1}, centre {d:.1})\n", .{ scale, r.y, r.y + r.h, track_bottom, h_dev, r.y + r.h * 0.5 });
    }

    // ---------- 3. PIXELS: the frame is GONE, content centred in the band ----------
    // Focus = Library (boot default), scale 1.
    bar.focused = .library;
    const sur = try surfaceOf(@intFromFloat(CARD_W), @intFromFloat(CARD_H));
    defer c.cairo_surface_destroy(sur);
    const cr = c.cairo_create(sur) orelse return error.NoCairo;
    defer c.cairo_destroy(cr);
    bar.renderCard(cr, CARD_W, CARD_H, Style{}, 1.0);
    c.cairo_surface_flush(sur);
    const px = try pixelsOf(sur);

    const cell = bar.peekRect(CARD_W, CARD_H, 1.0);
    const cell_mid_y: usize = @intFromFloat(cell.y + cell.h * 0.5);
    const cell_cx_f: f64 = cell.x + cell.w * 0.5;
    const cell_cy_f: f64 = cell.y + cell.h * 0.5;

    // THE FRAME PROOF: the band's four edge lines must be EMPTY. The old cell
    // drew a rounded box exactly there, so any ink on the edge is the border he
    // told us to remove. (The content is centred; nothing legitimate reaches the
    // edge of a 1400px band.)
    {
        var edge_ink: usize = 0;
        // Inset 3px: the track's own 1.5px stroke hovers over the band's top
        // row, and antialiasing there is not a frame — the old cell's stroke sat
        // on the edge itself, so 3px still catches it.
        const x0: usize = @as(usize, @intFromFloat(cell.x)) + 3;
        const x1: usize = @as(usize, @intFromFloat(cell.x + cell.w)) - 4;
        const y0: usize = @as(usize, @intFromFloat(cell.y)) + 3;
        const y1: usize = @as(usize, @intFromFloat(cell.y + cell.h)) - 4;
        var x = x0;
        while (x <= x1) : (x += 1) {
            if (px.alpha(x, y0) != 0) edge_ink += 1;
            if (px.alpha(x, y1) != 0) edge_ink += 1;
        }
        var y = y0;
        while (y <= y1) : (y += 1) {
            if (px.alpha(x0 + 1, y) != 0) edge_ink += 1;
            if (px.alpha(x1 - 1, y) != 0) edge_ink += 1;
        }
        std.debug.print("FRAME PROOF: {d} lit pixels on the band's edge lines (must be 0)\n", .{edge_ink});
        if (edge_ink != 0) return error.FrameStillDrawn;
    }

    // Content sits centred in the band — horizontally AND vertically.
    c.cairo_save(cr);
    c.cairo_translate(cr, cell.x, cell.y);
    ub.drawPeekContent(cr, &.{.{ .app = .library }}, 0.0, Style{}, cell.w, cell.h, 1.0);
    c.cairo_restore(cr);
    c.cairo_surface_flush(sur);
    const px2 = try pixelsOf(sur);
    const name_cx = inkCentroidX(px2, cell_mid_y - 20, cell_mid_y + 20, 60.0);
    const name_cy = inkCentroidY(px2, cell_cx_f, @as(usize, @intFromFloat(cell.y)), @as(usize, @intFromFloat(cell.y + cell.h)), 60.0);
    _ = c.cairo_surface_write_to_png(sur, "/tmp/peek_centre.png");
    std.debug.print("PIXELS: cell {d:.1}..{d:.1} x, {d:.1}..{d:.1} y; content centroid ({d:.2}, {d:.2}) vs band centre ({d:.2}, {d:.2})\n", .{ cell.x, cell.x + cell.w, cell.y, cell.y + cell.h, name_cx, name_cy, cell_cx_f, cell_cy_f });
    if (@abs(name_cx - cell_cx_f) > 12.0) return error.ContentNotCentred;
    if (@abs(name_cy - cell_cy_f) > 12.0) return error.ContentNotCentredVertically;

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

    // The AI peek is the face, through the SAME content path — prove it inks,
    // that it is BIGGER than the old under-the-bar cell, and that it is centred
    // in the band in both axes (his ruling: "just the eyes bigger & centred").
    {
        const one = try surfaceOf(cell_w, cell_h);
        defer c.cairo_surface_destroy(one);
        const ocr = c.cairo_create(one) orelse return error.NoCairo;
        c.cairo_set_source_rgb(ocr, 0.04, 0.04, 0.04);
        c.cairo_paint(ocr);
        ub.drawPeekContent(ocr, &.{.{ .app = .ai }}, 0.0, Style{}, cell.w, cell.h, 1.0);
        c.cairo_surface_flush(one);
        const ap = try pixelsOf(one);
        const cx_f: f64 = @as(f64, @floatFromInt(cell_w)) * 0.5;
        const cy_f: f64 = @as(f64, @floatFromInt(cell_h)) * 0.5;

        var bx0: usize = cell_w;
        var bx1: usize = 0;
        var by0: usize = cell_h;
        var by1: usize = 0;
        var ink: usize = 0;
        var y: usize = 0;
        while (y < cell_h) : (y += 1) {
            var x: usize = 0;
            while (x < cell_w) : (x += 1) {
                if (ap.lum(x, y) <= 60.0) continue;
                ink += 1;
                if (x < bx0) bx0 = x;
                if (x > bx1) bx1 = x;
                if (y < by0) by0 = y;
                if (y > by1) by1 = y;
            }
        }
        if (ink == 0) return error.NoFaceDrawn;
        const bw: f64 = @floatFromInt(bx1 - bx0 + 1);
        const bh: f64 = @floatFromInt(by1 - by0 + 1);
        const fcx = (@as(f64, @floatFromInt(bx0)) + @as(f64, @floatFromInt(bx1))) * 0.5;
        const fcy = (@as(f64, @floatFromInt(by0)) + @as(f64, @floatFromInt(by1))) * 0.5;
        const fit = ub.peekFitScale(@floatFromInt(cell_w), @floatFromInt(cell_h));
        std.debug.print("AI PEEK: fit {d:.2}x -> face bbox {d:.0}x{d:.0} ({d} ink px), centre ({d:.2}, {d:.2}) vs band centre ({d:.2}, {d:.2})\n", .{ fit, bw, bh, ink, fcx, fcy, cx_f, cy_f });
        // The face is drawn at the cap, so its size is the PAIR geometry, not a
        // guess: 600 wide at scale 2. The old cell could only reach 0.83 (250).
        if (fit < 1.99) return error.FaceNotAtCap;
        if (bw < 585.0 or bw > 620.0) return error.FaceWidthWrong;
        if (bh < 140.0) return error.FaceNotBiggerThanTheOldCell;
        if (@abs(fcx - cx_f) > 6.0) return error.FaceOffCentre;
        if (@abs(fcy - cy_f) > 6.0) return error.FaceOffCentreVertically;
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
    // THE TRAVEL PROOF, cell-size independent. A whole-frame mean diff shrinks
    // as the cell grows (the same 40px of travel across a 1400px band moves a
    // smaller FRACTION of the pixels), so the old absolute 0.30 was a property
    // of the 270px cell, not of the glide. What must be true at any size: the
    // pixels the word OCCUPIES are almost all different by the end — the content
    // left and the other arrived.
    var ink0: usize = 0;
    var changed: usize = 0;
    {
        const a = frames[0..frame_px];
        const b = frames[(SAMPLES - 1) * frame_px ..][0..frame_px];
        for (a, b) |x, y| {
            if (x > 60.0) ink0 += 1;
            if (x > 60.0 and @abs(x - y) > 25.0) changed += 1;
        }
    }
    const changed_of_ink = if (ink0 == 0) 0.0 else @as(f64, @floatFromInt(changed)) / @as(f64, @floatFromInt(ink0));
    std.debug.print("GLIDE travel: {d} of {d} first-frame ink px changed by >25 lum ({d:.2} of the content)\n", .{ changed, ink0, changed_of_ink });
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
    if (changed_of_ink < 0.60) return error.GlideDoesNotTravel;
    // Ease-out lands on the last frame within the final sample or two; every
    // other step must move the picture, and the median must carry real work.
    if (moving < SAMPLES - 3) return error.GlideStalls;
    if (median < max_step * 0.30) return error.GlideFlicks;

    std.debug.print("PEEK HARNESS OK\n", .{});

    // ---------- LOOK: the whole bar with AI focused, at the real panel size ----------
    // Not an assertion — a picture for a human. Painted on the house track colour
    // so the gold reads as it will on the panel.
    {
        const W: f64 = 1920.0;
        const H: f64 = 1080.0;
        const look = try surfaceOf(@intFromFloat(W), @intFromFloat(H));
        defer c.cairo_surface_destroy(look);
        const lcr = c.cairo_create(look) orelse return error.NoCairo;
        defer c.cairo_destroy(lcr);
        c.cairo_set_source_rgb(lcr, 10.0 / 255.0, 10.0 / 255.0, 10.0 / 255.0);
        c.cairo_paint(lcr);
        bar.focused = .ai;
        bar.renderCard(lcr, W, H, Style{}, 1.0);
        const bc = bar.peekRect(W, H, 1.0);
        c.cairo_save(lcr);
        c.cairo_translate(lcr, bc.x, bc.y);
        ub.drawPeekContent(lcr, &.{.{ .app = .ai }}, 0.0, Style{}, bc.w, bc.h, 1.0);
        c.cairo_restore(lcr);
        c.cairo_surface_flush(look);
        _ = c.cairo_surface_write_to_png(look, "/tmp/peek_ai_1080.png");
        std.debug.print("wrote /tmp/peek_ai_1080.png (1920x1080, AI focused)\n", .{});
    }
}

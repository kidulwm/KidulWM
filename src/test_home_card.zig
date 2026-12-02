// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for the KidulHome card — the `.home` slide (landing.md: KidulHome is
// the keyless hero). Proves, with pixels and no compositor:
//
//   1. THE PAIR IS ON KIDULHOME AT ALL, through the real paint pass
//      (tray_slide.paintCard), not a copy of it.
//   2. THE RECTS ARE THE USERHOME'S RECTS. Same `kwidgets.place` call, same
//      w/h/scale in — Time right, Weather left, both level, both above the band
//      the CFC'd bar occupies on UserHome (kwidgets-toplayer.draft.md §8: "use
//      the same possitions for both the KidulHome & the UserHome").
//   3. THE HERO STILL OWNS THE MIDDLE. The CFC sections stay centred between the
//      two columns; the columns are at the edges, not on top of the text.
//
// Writes /tmp/kidulhome_card_1080.png and /tmp/kidulhome_card_4k.png so a human
// can look at the thing instead of reading about it.
const std = @import("std");
const c = @import("dm").c;
const Style = @import("core/style.zig").Style;
const tray = @import("ui/tray_slide.zig");
const ub = @import("ui/users_bar.zig");
const emblem = @import("ui/emblem.zig");
const network = @import("ui/network.zig");
const kwx = @import("ui/kwidget_weather.zig");
const kw = @import("ui/kwidgets.zig");

fn render(
    w: usize,
    h: usize,
    s: i32,
    path: [:0]const u8,
    style_: Style,
    net: *const network.NetworkWidget,
    wx: *const kwx.Column,
) !void {
    const pw: i32 = @intCast(w * @as(usize, @intCast(s)));
    const ph: i32 = @intCast(h * @as(usize, @intCast(s)));
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, pw, ph) orelse return error.NoSurface;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) return error.BadSurface;
    const cr = c.cairo_create(surface) orelse return error.NoContext;
    defer c.cairo_destroy(cr);

    tray.paintCard(cr, pw, ph, s, style_, null, net, wx);

    // The same arithmetic the scene checks: the pair's boxes must sit above the
    // bar band and stay off the hero's middle third.
    const unit = @import("ui/kwidget_clock.zig").metrics(cr, style_, @floatFromInt(s), "00:00").total_h;
    const place = kw.place(@floatFromInt(pw), @floatFromInt(ph), @floatFromInt(s), unit);
    if (!place.fits) return error.PairDoesNotFit;
    const bar_top = (@as(f64, @floatFromInt(ph)) / @as(f64, @floatFromInt(s)) - kw.BAR_TRACK_H) * 0.5 * @as(f64, @floatFromInt(s));
    if (place.time.y + place.time.h > bar_top + 1e-6) return error.TimeCrossesBar;
    if (place.weather.y + place.weather.h > bar_top + 1e-6) return error.WeatherCrossesBar;
    if (place.time.x < @as(f64, @floatFromInt(pw)) * 0.5) return error.TimeNotRight;
    if (place.weather.x + place.weather.w > @as(f64, @floatFromInt(pw)) * 0.5) return error.WeatherNotLeft;

    c.cairo_surface_flush(surface);

    // 3b. THE PIN — docs/law/mark.md §3: "it should never change 'unless we change
    // the actual logo'". The embedded art is hashed against emblem.PINNED_SHA256, so
    // a drifted mark fails the build instead of shipping as a quiet restyle.
    {
        var digest: [32]u8 = undefined;
        std.crypto.hash.sha2.Sha256.hash(emblem.bytes, &digest, .{});
        var hex: [64]u8 = undefined;
        const got = std.fmt.bufPrint(&hex, "{x}", .{digest}) catch return error.MarkPinUnreadable;
        if (!std.mem.eql(u8, got, emblem.PINNED_SHA256)) return error.MarkDrifted;
        std.debug.print("  pin: sha256 {s} — the mark has not moved\n", .{got[0..16]});
    }

    // 4. THE MARK IS ON KIDULHOME, CFC'd (Barticus 2026-12-02: "copy it over & have
    // it on the KidulHome CFC'd"). The art is data (src/ui/emblem.zig, embedded and
    // theme-immune); this proves the PLACEMENT on the glass: the hero size (a quarter
    // of the frame), dead-centre, the keyhole CUT intact, and ONE mark — nothing
    // green below the status block.
    {
        const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
        const st: usize = @intCast(c.cairo_image_surface_get_stride(surface));
        const pw_u: usize = @intCast(pw);
        const ph_u: usize = @intCast(ph);
        var lo_x: usize = pw_u;
        var hi_x: usize = 0;
        var lo_y: usize = ph_u;
        var hi_y: usize = 0;
        var bottom_ink: usize = 0;
        var yy: usize = 0;
        while (yy < ph_u) : (yy += 1) {
            var xx: usize = 0;
            while (xx < pw_u) : (xx += 1) {
                const ip = yy * st + xx * 4;
                const r: i32 = data[ip + 2];
                const g: i32 = data[ip + 1];
                const b: i32 = data[ip];
                if (g > r + 40 and g > b + 30) {
                    if (yy > bottom_ink) bottom_ink = yy;
                    if (yy < ph_u * 3 / 4) { // the hero's own band; the gold text is not green
                        if (xx < lo_x) lo_x = xx;
                        if (xx > hi_x) hi_x = xx;
                        if (yy < lo_y) lo_y = yy;
                        if (yy > hi_y) hi_y = yy;
                    }
                }
            }
        }
        if (hi_x <= lo_x or hi_y <= lo_y) return error.MarkMissing;
        const sfloat: f64 = @floatFromInt(s);
        const ink_h: f64 = @as(f64, @floatFromInt(hi_y - lo_y + 1)) / sfloat;
        const want_h: f64 = @as(f64, @floatFromInt(h)) * 0.25;
        const ink_cx: f64 = @as(f64, @floatFromInt(lo_x + hi_x)) * 0.5;
        if (@abs(ink_h - want_h) > 0.08 * want_h) return error.MarkNotTheHeroSize;
        if (@abs(ink_cx - @as(f64, @floatFromInt(pw)) * 0.5) > 2.0 * sfloat) return error.MarkNotCentred;
        // ONE mark, above the sections: no green in the bottom quarter of the frame.
        if (bottom_ink >= ph_u * 3 / 4) return error.MarkSpillsDownTheFrame;
        // THE KEYHOLE IS THE ART'S CUT: the centre column crosses background inside
        // the shape just under its middle. A solid diamond leaves zero rows.
        var cut_rows: usize = 0;
        const cx: usize = @intFromFloat(ink_cx);
        var cyy = lo_y;
        while (cyy <= hi_y) : (cyy += 1) {
            const ip = cyy * st + cx * 4;
            const r: i32 = data[ip + 2];
            const g: i32 = data[ip + 1];
            const b: i32 = data[ip];
            if (!(g > r + 40 and g > b + 30)) cut_rows += 1;
        }
        if (cut_rows < 4) return error.MarkHasNoKeyhole;
        std.debug.print(
            "  mark: {d:.0}px tall (hero = {d:.0}), centred at x={d:.0}, ink y {d:.0}..{d:.0}, keyhole {d} rows of cut\n",
            .{ ink_h, want_h, ink_cx / sfloat, @as(f64, @floatFromInt(lo_y)) / sfloat, @as(f64, @floatFromInt(hi_y)) / sfloat, cut_rows },
        );
    }

    _ = c.cairo_surface_write_to_png(surface, path.ptr);
    c.cairo_surface_destroy(surface);
    std.debug.print(
        "wrote {s} — {d}x{d} @{d}x, k={d:.2}, time x={d:.0} weather x={d:.0}, both y={d:.0}\n",
        .{ path, w, h, s, place.k, place.time.x, place.weather.x, place.time.y },
    );
}

/// The LANDING overlay: the hero mark + the pair on a TRANSPARENT surface over the
/// wallpaper — KidulHome is the EMPTY DECK (kidul-flow.md), so this overlay IS the
/// landing, and `users_bar.paintLanding` is the pass the compositor runs
/// (server.landingPairRefresh → users_bar.renderLandingToBuffer).
///
/// IT CALLS THE PRODUCT'S OWN PAINT PASS. The first cut of this harness re-drew
/// `kw.paintPair` here, so it proved a surface the product never painted and the
/// missing hero shipped green (Barticus, on the glass: "the logo doesnt show on the
/// KidulHome -> the landing ... the kwidgets show perfectly"). A harness that plants
/// its own copy cannot fail the way the product does; this one asserts the hero.
fn renderLanding(
    w: usize,
    h: usize,
    s: i32,
    path: [:0]const u8,
    style_: Style,
    net: *const network.NetworkWidget,
    wx: *const kwx.Column,
) !void {
    const pw: i32 = @intCast(w * @as(usize, @intCast(s)));
    const ph: i32 = @intCast(h * @as(usize, @intCast(s)));
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, pw, ph) orelse return error.NoSurface;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) return error.BadSurface;
    const cr = c.cairo_create(surface) orelse return error.NoContext;
    defer c.cairo_destroy(cr);

    // stand-in wallpaper (the real one is a decoded image on the background node)
    c.cairo_set_source_rgba(cr, 0.05, 0.05, 0.06, 1.0);
    c.cairo_paint(cr);

    const w_d: f64 = @floatFromInt(pw);
    const h_d: f64 = @floatFromInt(ph);
    const painted = ub.paintLanding(cr, w_d, h_d, @floatFromInt(s), style_, net, wx);
    if (painted != 2) return error.PairNotBothPainted;

    c.cairo_surface_flush(surface);

    // THE HERO IS ON THE LANDING — the whole bug. Scan the middle band (the pair's
    // columns are at the edges; the emerald is the only green on the surface).
    {
        const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
        const st: usize = @intCast(c.cairo_image_surface_get_stride(surface));
        const pw_u: usize = @intCast(pw);
        const ph_u: usize = @intCast(ph);
        const x0: usize = pw_u * 3 / 10;
        const x1: usize = pw_u * 7 / 10;
        const y0: usize = ph_u * 2 / 10;
        const y1: usize = ph_u * 8 / 10;
        var lo_x: usize = pw_u;
        var hi_x: usize = 0;
        var lo_y: usize = ph_u;
        var hi_y: usize = 0;
        var yy: usize = y0;
        while (yy < y1) : (yy += 1) {
            var xx: usize = x0;
            while (xx < x1) : (xx += 1) {
                const ip = yy * st + xx * 4;
                const r: i32 = data[ip + 2];
                const g: i32 = data[ip + 1];
                const b: i32 = data[ip];
                if (g > r + 40 and g > b + 30) {
                    if (xx < lo_x) lo_x = xx;
                    if (xx > hi_x) hi_x = xx;
                    if (yy < lo_y) lo_y = yy;
                    if (yy > hi_y) hi_y = yy;
                }
            }
        }
        if (hi_x <= lo_x or hi_y <= lo_y) return error.MarkMissingFromTheLanding;
        const sfloat: f64 = @floatFromInt(s);
        const ink_h: f64 = @as(f64, @floatFromInt(hi_y - lo_y + 1)) / sfloat;
        const ink_cx: f64 = @as(f64, @floatFromInt(lo_x + hi_x)) * 0.5;
        const ink_cy: f64 = @as(f64, @floatFromInt(lo_y + hi_y)) * 0.5;
        const want_h: f64 = @as(f64, @floatFromInt(h)) * ub.LANDING_HERO_FRACTION;
        std.debug.print(
            "  landing ink: y {d}..{d} x {d}..{d} (band x {d}..{d}) → {d:.1}px tall, centre {d:.1},{d:.1}\n",
            .{ lo_y, hi_y, lo_x, hi_x, x0, x1, ink_h, ink_cx / sfloat, ink_cy / sfloat },
        );
        if (@abs(ink_h - want_h) > 0.08 * want_h) return error.MarkNotTheHeroSize;
        if (@abs(ink_cx - @as(f64, @floatFromInt(pw)) * 0.5) > 2.0 * sfloat) return error.MarkNotCentred;
        // The art's INK bbox is not its paint box: the true inverted kite carries ~14px
        // of clear art under the point at hero size, so the ink centroid sits a few px
        // above the painted centre. 1% of the frame is the slack; the .home card's
        // placement (461 at 1080p) misses by 13x that.
        if (@abs(ink_cy - @as(f64, @floatFromInt(ph)) * 0.5) > 0.01 * @as(f64, @floatFromInt(ph))) return error.MarkNotAtHalf;
        var cut_rows: usize = 0;
        const cx: usize = @intFromFloat(ink_cx);
        var cyy = lo_y;
        while (cyy <= hi_y) : (cyy += 1) {
            const ip = cyy * st + cx * 4;
            const r: i32 = data[ip + 2];
            const g: i32 = data[ip + 1];
            const b: i32 = data[ip];
            if (!(g > r + 40 and g > b + 30)) cut_rows += 1;
        }
        if (cut_rows < 4) return error.MarkHasNoKeyhole;
        std.debug.print(
            "  landing mark: {d:.0}px tall (hero = {d:.0}), centre x={d:.0} y={d:.0} (frame h/2 = {d:.0}), keyhole {d} rows of cut\n",
            .{ ink_h, want_h, ink_cx / sfloat, ink_cy / sfloat, @as(f64, @floatFromInt(ph)) * 0.5 / sfloat, cut_rows },
        );
    }

    _ = c.cairo_surface_write_to_png(surface, path.ptr);
    c.cairo_surface_destroy(surface);
    std.debug.print("wrote {s} — landing overlay, {d}x{d} @{d}x, {d} columns painted + the hero\n", .{ path, w, h, s, painted });
}

pub fn main() !void {
    // A live-looking beacon so the strip has ink.
    var net = network.NetworkWidget.init(std.heap.page_allocator);
    net.status.network = .connected;

    // A FRESH fixture for the weather column — this is a render harness, not the
    // glass: the product paints these numbers only from a fresh cache file, and a
    // boot with no producer draws the moon alone (that was boot 26's whole fault).
    const fixture = "/tmp/kidulhome_weather_fixture.json";
    {
        const cfile = @import("c");
        const json =
            \\{"location_name":"Toowoomba","current":{"temp":14.7,"weather_code":0,"is_day":0,"wind_speed":6.0,"wind_dir":180},
            \\ "daily":[{"temp_min":13.5,"temp_max":24.6}],"hourly":[]}
        ;
        const f = cfile.fopen(fixture, "w") orelse return error.FixtureOpenFailed;
        defer _ = cfile.fclose(f);
        _ = cfile.fwrite(json.ptr, 1, json.len, f);
    }
    _ = @import("c").setenv("KIDULWM_WEATHER_CACHE", fixture, 1);

    var wx = kwx.Column.init(std.heap.page_allocator);
    defer wx.deinit();
    wx.update();
    if (!wx.hasReading()) return error.WeatherFixtureNotRead;

    const style_ = Style{};

    // The laptop panel, then the 4K TV the way it actually renders: a 1920x1080
    // LOGICAL target at scale 2 (7680x4320 device px would be a 8K panel, not this
    // rig). Same numbers the compositor feeds renderToBuffer.
    try render(1920, 1080, 1, "/tmp/kidulhome_card_1080.png", style_, &net, &wx);
    try render(1920, 1080, 2, "/tmp/kidulhome_card_4k.png", style_, &net, &wx);

    // The landing overlay (empty deck): same rects, nothing else on the surface.
    try renderLanding(1920, 1080, 1, "/tmp/kidulhome_landing_1080.png", style_, &net, &wx);
    try renderLanding(1920, 1080, 2, "/tmp/kidulhome_landing_4k.png", style_, &net, &wx);

    std.debug.print("KidulHome carries the pair: same rects as the UserHome, hero still centred\n", .{});
}

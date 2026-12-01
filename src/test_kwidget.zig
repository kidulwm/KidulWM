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
                const r = data[i + 2];
                const g = data[i + 1];
                const b = data[i];
                n += switch (hue) {
                    // Amber keeps red high and blue LOW relative to it (46/217 = 0.21);
                    // every gold on the glass holds blue at ~0.8 of red. Ratios survive
                    // the antialiasing that a 1.5 px ring is mostly made of.
                    .warning => @intFromBool(r > 45 and @as(u32, b) * 100 < @as(u32, r) * 62 and @as(u32, r) * 100 > @as(u32, g) * 135),
                    .moon => @intFromBool(r > 70 and @as(u32, b) * 100 > @as(u32, r) * 70),
                };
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
    std.debug.print(
        "{d}x{d} scale {d:.0}: unit {d:.1}px  factor {d:.2}x  box {d:.0}x{d:.0}  painted {d}  fits {}  weather reading {}\n",
        .{ p.w, p.h, p.scale, unit_h, place.k, place.time.w, place.time.h, painted, place.fits, wx.hasReading() },
    );
    surf.writePng(p.path);

    if (!place.fits) {
        try std.testing.expectEqual(@as(usize, 0), painted);
        return;
    }
    try std.testing.expectEqual(@as(usize, 2), painted);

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

    // ── BOB'S BALLS: the wait, proved frame by frame (2026-12-02) ────────────────
    // Barticus, after the first boot that showed weather: "we need a something to show
    // Granny 'your weather is coming' ... a couple of loading balls & the moon goes
    // warning color just like the beacon". The wait is the producer's twenty seconds,
    // so it is walked here as boot 27 lived it: no file at the first poll, no reading
    // for ninety seconds after. The loader is a pure function of the clock, so the
    // three frames can be RENDERED, not waited for.
    {
        const cfile = @import("c");
        const wait_path = "/tmp/kwidget_wait_missing.json";
        _ = cfile.unlink(wait_path);
        _ = cfile.setenv("KIDULWM_WEATHER_CACHE", wait_path, 1);

        var wait = kwx.Column.init(std.heap.page_allocator);
        defer wait.deinit();

        // Same wallclock base as the race walk above: the gate subtracts from 0.
        const t0: u64 = 1_700_000_000_000;

        // A loader before the first question is theatre: the column has not asked yet.
        if (wait.isWaiting()) return error.LoaderBeforeFirstPoll;
        wait.updateAt(t0 + 4_000); // the boot's init poll — nothing on disk
        if (!wait.inner.isWaitingAt(t0 + 4_000)) return error.LoaderDidNotStart;
        // The promise has an expiry, or it is not a promise but a decoration.
        if (!wait.inner.isWaitingAt(t0 + 64_000)) return error.LoaderDiedEarly;
        if (wait.inner.isWaitingAt(t0 + 95_000)) return error.LoaderOutlivedItsPromise;

        const style_ = Style{};
        var surf = try Surface.create(1920, 1080);
        defer surf.destroy();
        const w_d: f64 = 1920;
        const h_d: f64 = 1080;
        surf.fillBg(w_d, h_d);
        var clock_buf: [8]u8 = undefined;
        const unit_h = kwc.metrics(surf.cr, style_, 1, ktext.formatClock(&clock_buf)).total_h;
        const place = kw.place(w_d, h_d, 1, unit_h);
        const bw: i32 = @intFromFloat(place.weather.w);
        const bh: i32 = @intFromFloat(place.weather.h);
        const sc: f64 = place.k;
        // The PAINTER's geometry, asked for — the test samples what was drawn.
        const g = wmod.WeatherWidget.loaderGeom(@floatFromInt(bw), @floatFromInt(bh), 34.0 * sc, sc);

        const paths = [3][:0]const u8{
            "/tmp/kwidget_wait_1.png",
            "/tmp/kwidget_wait_2.png",
            "/tmp/kwidget_wait_3.png",
        };
        var lit_seen: [3]usize = undefined;
        for (0..3) |f| {
            const now = t0 + 4_000 + f * kwx.Column.LOADER_STEP_MS;
            surf.fillBg(w_d, h_d);
            c.cairo_save(surf.cr);
            c.cairo_translate(surf.cr, place.weather.x, place.weather.y);
            _ = wait.paintAt(surf.cr, bw, bh, style_, sc, now);
            c.cairo_restore(surf.cr);
            surf.writePng(paths[f]);

            // THE MOON IS THE WARNING — counted here, not claimed in a comment.
            const strip_h = 34.0 * sc;
            if (surf.countHue(place.weather.x, place.weather.y, place.weather.w, strip_h, .warning) < 20) return error.MoonNotWarning;
            if (surf.countHue(place.weather.x, place.weather.y, place.weather.w, strip_h, .moon) > 0) return error.MoonGoldWhileWaiting;

            const lit = wmod.WeatherWidget.loaderPhaseAt(now);
            lit_seen[f] = lit;
            var found_lit: ?usize = null;
            for (0..3) |i| {
                const p = surf.px(place.weather.x + g.x[i], place.weather.y + g.cy);
                // gold #948e7b (r=148) is the lit ball; dim #5e5a4c (r=94) the others.
                const is_lit = p[0] > 120;
                if (is_lit) {
                    if (found_lit != null) return error.TwoBallsLitAtOnce;
                    found_lit = i;
                }
            }
            if (found_lit == null) return error.NoBallLit;
            if (found_lit.? != lit) return error.LitBallDoesNotMatchPhase;
            std.debug.print("wait frame {d}: ball {d} gold, radii {d:.1}/{d:.1}/{d:.1} at scale {d:.2}\n", .{ f, lit, g.r[0], g.r[1], g.r[2], sc });
        }
        // The walk is a WALK: three frames, three different balls. A stuck phase would
        // pass every single-frame check above and still be a still picture.
        if (!(lit_seen[0] != lit_seen[1] and lit_seen[1] != lit_seen[2])) return error.LoaderPhaseStuck;

        // THE PROMISE EXPIRES: past loader_max_ms the balls are gone and the amber moon
        // stands alone — "no weather yet", never "coming" forever.
        {
            surf.fillBg(w_d, h_d);
            c.cairo_save(surf.cr);
            c.cairo_translate(surf.cr, place.weather.x, place.weather.y);
            _ = wait.paintAt(surf.cr, bw, bh, style_, sc, t0 + 95_000);
            c.cairo_restore(surf.cr);
            surf.writePng("/tmp/kwidget_wait_expired.png");
            if (surf.countHue(place.weather.x, place.weather.y, place.weather.w, 34.0 * sc, .warning) < 20) return error.MoonStoppedWarningAfterExpiry;
            for (0..3) |i| {
                if (surf.px(place.weather.x + g.x[i], place.weather.y + g.cy)[0] > 60) return error.BallSurvivedItsPromise;
            }
        }
        std.debug.print("wait: gold walks {d} -> {d} -> {d}, the moon is amber on all three, and after 90 s the balls are gone and it is STILL amber\n", .{ lit_seen[0], lit_seen[1], lit_seen[2] });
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

    std.debug.print("the pair: both peek painters, above the bar, one factor, 3/4 size\n", .{});
}

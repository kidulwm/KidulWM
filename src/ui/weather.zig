const std = @import("std");
const c_std = @import("c");
const c = @import("dm").c;
// Legacy alias to avoid churn below
const c_cairo = c;
const style = @import("../core/style.zig");
const theme_mod = @import("../core/theme.zig");
const moon = @import("../util/moon.zig");

// Picture widget (Barticus 2026-09-17): this widget is JUST a picture that
// changes with time & weather. No card, no click-to-open, no IPC, no slide
// linkage — slides have absolutely nothing to do with it.

pub const WeatherWidget = struct {
    allocator: std.mem.Allocator,
    last_draw_minute: i32 = -1,

    cached_state: WeatherState = .{},
    last_cache_read_ms: u64 = 0,
    /// One line per absence, not one per retry — see tryReadCache's stat branch.
    reported_absent: bool = false,

    pub const WeatherState = struct {
        available: bool = false,
        current_temp: f64 = 0,
        temp_min: f64 = 0,
        temp_max: f64 = 0,
        weather_code: i32 = 0,
        is_day: i32 = 0,
        wind_speed: f64 = 0,
        wind_dir: i32 = 0,
        wave_height: f64 = 0,
        swell_height: f64 = 0,
        swell_dir: i32 = 0,
        swell_period: f64 = 0,
        location_name: [32]u8 = std.mem.zeroes([32]u8),
    };

    pub fn init(allocator: std.mem.Allocator) WeatherWidget {
        return .{ .allocator = allocator };
    }

    pub fn deinit(self: *WeatherWidget) void {
        _ = self;
    }

    pub fn update(self: *WeatherWidget) void {
        self.updateAt(nowMs());
    }

    /// The poll with the clock handed in, so the gate is provable without waiting
    /// ten minutes for a test to become true.
    pub fn updateAt(self: *WeatherWidget, now_ms: u64) void {
        if (now_ms -% self.last_cache_read_ms < self.gateMs()) return;
        self.tryReadCache();
        self.last_cache_read_ms = now_ms;
    }

    /// Ten minutes after a reading, fifteen seconds after NOTHING. A failed read used
    /// to own the long gate, so the first poll of a boot (t≈4 s, before the fetcher's
    /// file exists) locked the column out until t=600 s: boot 27 ran 84 s, drew the
    /// moon alone, and printed no line to say why.
    fn gateMs(self: *const WeatherWidget) u64 {
        return if (self.cached_state.available) cache_read_interval_ms else cache_retry_interval_ms;
    }

    pub fn needsRedraw(self: *const WeatherWidget, current_minute: i32) bool {
        return self.last_draw_minute != current_minute;
    }

    pub fn markDrawn(self: *WeatherWidget, minute: i32) void {
        self.last_draw_minute = minute;
    }

    pub fn state(self: *const WeatherWidget) *const WeatherState {
        return &self.cached_state;
    }

    pub fn renderMoonTest(self: *const WeatherWidget, path: []const u8, theme: *const theme_mod.Theme) !void {
        _ = self;
        const outline = theme.style.color_border_focused.toF64();
        const shadow = theme.style.color_background.toF64();
        try moon.renderMoonTestStrip(path, outline, shadow);
    }

    pub const PeekBox = struct { x: i32, y: i32, width: i32, height: i32 };

    pub fn renderPeek(self: *const WeatherWidget, cr: *c_cairo.cairo_t, box: PeekBox, style_: style.Style, scale: f32) void {
        const w_d: f64 = @floatFromInt(box.width);
        const h_d: f64 = @floatFromInt(box.height);
        if (w_d < 8.0 or h_d < 8.0) return;

        const gold = style_.color_border_focused.toF64();
        const muted = style_.color_text_muted.toF64();
        const bg = style_.color_background.toF64();
        const state_ = self.state();
        const scale_f: f64 = @as(f64, scale);

        // Nothing — glyph strokes, wind barbs, sun rays — ever paints
        // outside the pill rect (2026-09-17 overflow law).
        c_cairo.cairo_save(cr);
        c_cairo.cairo_rectangle(cr, 0.0, 0.0, w_d, h_d);
        c_cairo.cairo_clip(cr);

        // Mirror of the clock painter, line for line (peek.zig drawClockWidget):
        // same status strip, same -7*scale icon shift, same anchors. The moon
        // IS the weather side's sigs icon — pinned at the sigs coordinates,
        // everything else falls in below at the clock's rhythm. No adaptive
        // budgets, no per-element x drift (2026-09-17 mirror law).
        const status_strip_h: f64 = 34.0 * scale_f;

        // Sigs icon: cy = strip*0.55, cx = w*0.5, whole strip shifted -7*scale.
        const moon_r = @max(5.0 * scale_f, @min(w_d * 0.30, 12.0 * scale_f));
        const moon_cx = w_d * 0.5 - 7.0 * scale_f;
        // WEATHER TOP LAW: the moon is the topmost element. Its top edge
        // sits at 1*scale from the pill top — never clipped by the strip,
        // never pinned to anything below. (2026-09-17: moon_cy was
        // 18.7*scale < moon_r 20*scale → top clipped; moon read as
        // "pinned to the bottom".)
        const moon_cy_top = moon_r + 1.0 * scale_f;
        const phase = moon.phaseForUnixSeconds(@intCast(c_std.time(null)));
        moon.renderMoon(cr, moon_cx, moon_cy_top, moon_r, phase, gold, bg);

        // NO PRODUCER, NO NUMBER (docket 92's gate). The moon above is computed from
        // the clock, so it is always real; the temp / min-max / glyph come from the
        // fetcher's cache and are DRAWN ONLY WHEN A READING EXISTS. An empty state
        // used to fall through with current_temp = 0 and paint a gold "0°" — a lie
        // of exactly the shape the gate forbids.
        if (!state_.available) {
            c_cairo.cairo_restore(cr);
            return;
        }

        c_cairo.cairo_select_font_face(cr, @ptrCast("Fantasque Sans Mono"), c_cairo.CAIRO_FONT_SLANT_NORMAL, c_cairo.CAIRO_FONT_WEIGHT_NORMAL);

        // Big temp — same size, same fit loop, same anchor as the clock digits.
        var current_buf: [16:0]u8 = undefined;
        @memset(&current_buf, 0);
        const current_str = std.fmt.bufPrintSentinel(&current_buf, "{d:.0}°", .{state_.current_temp}, 0) catch "--°";

        const big_font_size: f64 = @as(f64, style_.font_size_m) * 1.9 * scale_f;
        var ext: c_cairo.cairo_text_extents_t = undefined;
        var current_size = big_font_size;
        c_cairo.cairo_set_font_size(cr, current_size);
        c_cairo.cairo_text_extents(cr, current_str, &ext);
        while (ext.width > w_d - 8.0 and current_size > 6.0) {
            current_size *= 0.92;
            c_cairo.cairo_set_font_size(cr, current_size);
            c_cairo.cairo_text_extents(cr, current_str, &ext);
        }
        const top_pad: f64 = status_strip_h + 10.0 * scale_f;
        const tmp_y = ext.height + top_pad;
        c_cairo.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], gold[3]);
        c_cairo.cairo_move_to(cr, (w_d - ext.width) * 0.5 - 9.0 * scale_f, tmp_y);
        c_cairo.cairo_show_text(cr, current_str);

        // Min/max — sits where the date block sits on the clock side.
        var minmax_buf: [32:0]u8 = undefined;
        @memset(&minmax_buf, 0);
        const minmax_str = std.fmt.bufPrintSentinel(&minmax_buf, "{d:.0}° / {d:.0}°", .{ state_.temp_min, state_.temp_max }, 0) catch "-- / --";

        const mm_size: f64 = @as(f64, style_.font_size_s) * 1.3 * scale_f;
        const line_gap: f64 = mm_size * 1.25;
        c_cairo.cairo_set_font_size(cr, mm_size);
        var mm_ext: c_cairo.cairo_text_extents_t = undefined;
        c_cairo.cairo_text_extents(cr, minmax_str, &mm_ext);
        const mm_y = tmp_y + line_gap * 1.5;
        c_cairo.cairo_set_source_rgba(cr, muted[0], muted[1], muted[2], muted[3]);
        c_cairo.cairo_move_to(cr, (w_d - mm_ext.width) * 0.5 - 4.0 * scale_f, mm_y);
        c_cairo.cairo_show_text(cr, minmax_str);

        // Condition icon flows at the same line_gap rhythm below the min/max —
        // the weather side's third date line, drawn as a glyph. Fixed radius,
        // centered on the SAME -7*shift column as the moon above it; only a
        // shrink if it would cross the pill bottom (never a reposition).
        var icon_r: f64 = 34.0 * scale_f;
        const icon_gap: f64 = line_gap * 1.2;
        const max_r_bottom: f64 = (h_d - (mm_y + icon_gap) - 4.0 * scale_f) * 0.5;
        const max_r_width: f64 = w_d * 0.5 - 4.0 * scale_f;
        icon_r = @min(icon_r, @max(0.0, @min(max_r_bottom, max_r_width)));
        if (icon_r >= 8.0 * scale_f) {
            const icon_cx = w_d * 0.5 - 7.0 * scale_f;
            const icon_cy = mm_y + icon_gap + icon_r;
            // Bare sun rays clip tighter than the moon's full-bleed disc; the
            // +9/-10 nudge puts its optical center on the column like the moon.
            const sun = state_.weather_code == 0 and state_.is_day != 0;
            const draw_cx = icon_cx + if (sun) 9.0 * scale_f else 0.0;
            const draw_cy = icon_cy + if (sun) -10.0 * scale_f else 0.0;
            renderConditionIcon(cr, draw_cx, draw_cy, icon_r, state_.weather_code, state_.is_day != 0, state_.wind_speed, gold);
        }

        if (!state_.available) {
            // Location prompt intentionally suppressed; location lives in
            // ~/.config/kidulwm/weather.conf (fetch-weather.py reads it).
        }

        c_cairo.cairo_restore(cr);
    }

    fn renderConditionIcon(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, code: i32, is_day: bool, wind_speed: f64, gold: [4]f64) void {
        c_cairo.cairo_set_line_cap(cr, c_cairo.CAIRO_LINE_CAP_ROUND);
        c_cairo.cairo_set_line_join(cr, c_cairo.CAIRO_LINE_JOIN_ROUND);
        c_cairo.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], gold[3]);

        const wind_level: u2 = if (wind_speed >= 40.0) 2 else if (wind_speed >= 20.0) 1 else 0;
        const lean: f64 = if (wind_level > 0) 0.05 else 0.0;

        c_cairo.cairo_save(cr);
        if (lean != 0.0) {
            c_cairo.cairo_translate(cr, cx, cy);
            c_cairo.cairo_rotate(cr, lean);
            c_cairo.cairo_translate(cr, -cx, -cy);
        }

        switch (code) {
            0 => if (is_day) drawSun(cr, cx, cy, r, gold) else drawClearNight(cr, cx, cy, r, gold),
            1 => if (is_day) drawMostlyClearDay(cr, cx, cy, r, gold) else drawMostlyClearNight(cr, cx, cy, r, gold),
            2 => drawPartlyCloudy(cr, cx, cy, r, gold),
            3 => drawOvercast(cr, cx, cy, r, gold),
            45, 48 => drawFog(cr, cx, cy, r, gold),
            51, 53, 55 => drawDrizzle(cr, cx, cy, r, gold),
            56, 57 => drawFreezingDrizzle(cr, cx, cy, r, gold),
            61, 63, 65 => drawRain(cr, cx, cy, r, gold),
            66, 67 => drawFreezingRain(cr, cx, cy, r, gold),
            71, 73, 75, 77, 85, 86 => drawSnow(cr, cx, cy, r, gold),
            80, 81, 82 => drawHeavyRain(cr, cx, cy, r, gold),
            95, 96, 97, 99 => drawThunderstorm(cr, cx, cy, r, gold),
            else => drawOvercast(cr, cx, cy, r, gold),
        }

        c_cairo.cairo_restore(cr);
        drawWindStreaks(cr, cx, cy, r, wind_level, gold);
    }

    /// Cadence for a GOOD reading (the producer polls every 10 minutes).
    const cache_read_interval_ms: u64 = 10 * 60 * 1000;
    /// Cadence for a MISSING one. The boot's first poll always runs before the
    /// producer has written anything — DHCP binds at ~13 s and the reading lands
    /// at ~22 s — so "no file yet" must retry on a short gate, never the long one.
    /// A stat every 15 s costs nothing; ten minutes of moon-only costs a session.
    const cache_retry_interval_ms: u64 = 15 * 1000;

    fn tryReadCache(self: *WeatherWidget) void {
        const path = cachePath(self.allocator) catch |err| {
            std.log.warn("KidulWM: weather cache path failed: {}", .{err});
            return;
        };
        defer self.allocator.free(path);

        var st: c_std.struct_stat = undefined;
        // ONE sentinel for both stat and fopen: pathZ() allocSentinel'd per call and
        // never freed, which a 15 s retry would have turned into a leak.
        const zpath = self.allocator.allocSentinel(u8, path.len, 0) catch return;
        defer self.allocator.free(zpath);
        @memcpy(zpath[0..path.len], path);

        if (c_std.stat(zpath.ptr, &st) != 0) {
            self.cached_state.available = false;
            // THE SILENT PATH THAT COST BOOT 27 ITS DIAGNOSIS: a miss drew nothing and
            // printed nothing, so a log-first read saw "no weather at all" and sent the
            // session hunting a missing widget instead of a missing file. Say it once
            // per absence, never per retry, and say it again when the reading lands.
            if (!self.reported_absent) {
                std.log.warn("KidulWM: no weather reading at {s} — moon only, retrying every {d}s", .{ path, cache_retry_interval_ms / 1000 });
                self.reported_absent = true;
            }
            return;
        }
        if (st.st_size == 0 or st.st_size > 512 * 1024) {
            std.log.warn("KidulWM: weather cache size out of range: {}", .{st.st_size});
            return;
        }
        // FRESHNESS — a reading older than this is the same lie as an invented number:
        // a September file rendered in December reads as "now" on the glass. The fetcher
        // polls every 10 min and the file lives on tmpfs under /run, so six hours is
        // already generous (a boot that never got a network reading draws the moon only).
        const stale_after_s: i64 = 6 * 60 * 60;
        const now_s: i64 = @intCast(c_std.time(null));
        const mtime_s: i64 = @intCast(st.st_mtim.tv_sec);
        if (mtime_s > 0 and now_s - mtime_s > stale_after_s) {
            self.cached_state.available = false;
            std.log.warn("KidulWM: weather cache is stale ({}s old) — nothing drawn", .{now_s - mtime_s});
            return;
        }
        const size: usize = @intCast(st.st_size);

        const json_text = self.allocator.alloc(u8, size) catch |err| {
            std.log.warn("KidulWM: weather cache alloc failed: {}", .{err});
            return;
        };
        defer self.allocator.free(json_text);

        const file = c_std.fopen(zpath.ptr, "r") orelse {
            self.cached_state.available = false;
            return;
        };
        defer _ = c_std.fclose(file);
        if (c_std.fread(json_text.ptr, 1, size, file) != size) {
            std.log.warn("KidulWM: weather cache read incomplete", .{});
            return;
        }

        self.parseCacheJson(json_text);

        // The recovery line. A boot's log now names both ends of the race: the absent
        // poll and the reading that landed — the proof is in the block, not in a mtime.
        if (self.cached_state.available) {
            self.reported_absent = false;
            std.log.info("KidulWM: weather reading loaded from {s}: {d:.1}° code {d}", .{ path, self.cached_state.current_temp, self.cached_state.weather_code });
        }
    }

    fn parseCacheJson(self: *WeatherWidget, json_text: []const u8) void {
        const parsed = std.json.parseFromSlice(std.json.Value, self.allocator, json_text, .{}) catch |err| {
            std.log.warn("KidulWM: weather cache JSON parse failed: {}", .{err});
            return;
        };
        defer parsed.deinit();

        const root = parsed.value;
        const obj = switch (root) {
            .object => |o| o,
            else => {
                self.cached_state.available = false;
                std.log.warn("KidulWM: weather cache is not a JSON object — nothing drawn", .{});
                return;
            },
        };

        // A file with no `current` block is NOT a reading. `available` used to be set
        // before this check, so half-written or shape-shifted JSON painted a gold "0°"
        // — the exact lie the no-producer gate exists to forbid.
        const current_v = obj.get("current") orelse {
            self.cached_state.available = false;
            std.log.warn("KidulWM: weather cache has no 'current' block — nothing drawn", .{});
            return;
        };
        const current = switch (current_v) {
            .object => |o| o,
            else => {
                self.cached_state.available = false;
                std.log.warn("KidulWM: weather cache 'current' is not an object — nothing drawn", .{});
                return;
            },
        };
        self.cached_state.available = true;

        {
            self.cached_state.current_temp = jsonF64(current.get("temp"));
            self.cached_state.weather_code = jsonI32(current.get("weather_code"));
            self.cached_state.is_day = jsonI32(current.get("is_day"));
            self.cached_state.wind_speed = jsonF64(current.get("wind_speed"));
            self.cached_state.wind_dir = jsonI32(current.get("wind_dir"));
        }

        if (obj.get("daily")) |daily_v| switch (daily_v) {
            .array => |daily_arr| if (daily_arr.items.len > 0) {
                switch (daily_arr.items[0]) {
                    .object => |first| {
                        self.cached_state.temp_min = jsonF64(first.get("temp_min"));
                        self.cached_state.temp_max = jsonF64(first.get("temp_max"));
                    },
                    else => {},
                }
            },
            else => {},
        };

        if (obj.get("hourly")) |hourly_v| switch (hourly_v) {
            .array => |hourly_arr| for (hourly_arr.items) |hour| {
                const h = switch (hour) {
                    .object => |o| o,
                    else => continue,
                };
                const wave = h.get("wave_height");
                const swell = h.get("swell_height");
                if (wave != null or swell != null) {
                    self.cached_state.wave_height = jsonF64(wave);
                    self.cached_state.swell_height = jsonF64(swell);
                    self.cached_state.swell_dir = jsonI32(h.get("swell_dir"));
                    self.cached_state.swell_period = jsonF64(h.get("swell_period"));
                    break;
                }
            },
            else => {},
        };

        if (obj.get("location_name")) |loc| {
            const s = switch (loc) {
                .string => |str| str,
                else => "—",
            };
            const len = @min(s.len, self.cached_state.location_name.len - 1);
            @memset(&self.cached_state.location_name, 0);
            @memcpy(self.cached_state.location_name[0..len], s[0..len]);
        }
    }

    fn nowMs() u64 {
        // libc's wallclock via the consolidated `c` module — this is the only clock
        // read in the file (the cache reader's 10-minute gate), and seconds×1000 is
        // all the gate needs.
        const secs = c_std.time(null);
        return if (secs < 0) 0 else @as(u64, @intCast(secs)) * 1000;
    }

    /// Where the reading lives. THREE names, in this order, because the writer and the
    /// reader may not share a $HOME:
    ///   1. $KIDULWM_WEATHER_CACHE — an explicit override (a rig, a test).
    ///   2. /run/kidulwm/weather/home.json — the SYSTEM-OWNED copy, written by the boot's
    ///      fetcher (kweather-fetch, a root act) and readable by the conductor, which is
    ///      data-blind and has no $HOME of its own. Fixed path, never $HOME-derived.
    ///   3. $HOME/.cache/kidulwm/weather/home.json — the old per-user path, kept so the
    ///      host, the harness and the kweather app read the same file they always did.
    fn cachePath(allocator: std.mem.Allocator) ![]const u8 {
        if (c_std.getenv("KIDULWM_WEATHER_CACHE")) |override| {
            const s = std.mem.sliceTo(override, 0);
            if (s.len > 0) return allocator.dupe(u8, s);
        }
        const system_path = "/run/kidulwm/weather/home.json";
        var st_sys: c_std.struct_stat = undefined;
        if (c_std.stat(system_path, &st_sys) == 0) return allocator.dupe(u8, system_path);

        const home_c = c_std.getenv("HOME");
        const home: []const u8 = if (home_c) |p| std.mem.sliceTo(p, 0) else "/tmp";
        return std.fs.path.join(allocator, &[_][]const u8{ home, ".cache", "kidulwm", "weather", "home.json" });
    }
};

fn jsonF64(v: ?std.json.Value) f64 {
    const val = v orelse return 0;
    return switch (val) {
        .float => |f| f,
        .integer => |i| @floatFromInt(i),
        else => 0,
    };
}

fn jsonI32(v: ?std.json.Value) i32 {
    const val = v orelse return 0;
    return switch (val) {
        .integer => |i| @intCast(i),
        .float => |f| @intFromFloat(@floor(f)),
        else => 0,
    };
}

fn setStroke(cr: *c_cairo.cairo_t, gold: [4]f64, width: f64, alpha: f64) void {
    c_cairo.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], gold[3] * alpha);
    c_cairo.cairo_set_line_width(cr, width);
}

fn drawCardLine(cr: *c_cairo.cairo_t, txt: []const u8, x: f64, y: f64, max_w: f64, color: [4]f64) void {
    c_cairo.cairo_set_source_rgba(cr, color[0], color[1], color[2], color[3]);
    var ext: c_cairo.cairo_text_extents_t = undefined;
    c_cairo.cairo_text_extents(cr, @ptrCast(txt.ptr), &ext);
    // No reliable font-size getter in the generated bindings; scale down from a reasonable base.
    var cur: f64 = 12.0;
    while (ext.width > max_w and cur > 6.0) {
        cur *= 0.92;
        c_cairo.cairo_set_font_size(cr, cur);
        c_cairo.cairo_text_extents(cr, @ptrCast(txt.ptr), &ext);
    }
    c_cairo.cairo_move_to(cr, x, y);
    c_cairo.cairo_show_text(cr, @ptrCast(txt.ptr));
}

fn weatherCodeText(code: i32) [:0]const u8 {
    return switch (code) {
        0 => "Clear sky",
        1 => "Mostly clear",
        2 => "Partly cloudy",
        3 => "Overcast",
        45, 48 => "Fog",
        51, 53, 55 => "Drizzle",
        56, 57 => "Freezing drizzle",
        61, 63, 65 => "Rain",
        66, 67 => "Freezing rain",
        71, 73, 75, 77, 85, 86 => "Snow",
        80, 81, 82 => "Heavy rain",
        95, 96, 97, 99 => "Thunderstorm",
        else => "Overcast",
    };
}

fn roundedRect(cr: *c_cairo.cairo_t, x: f64, y: f64, w: f64, h: f64, r: f64) void {
    const radius = @min(r, w / 2.0, h / 2.0);
    if (radius <= 0.0) {
        c_cairo.cairo_rectangle(cr, x, y, w, h);
        return;
    }
    c_cairo.cairo_new_sub_path(cr);
    c.cairo_arc(cr, x + w - radius, y + radius, radius, -std.math.pi / 2.0, 0);
    c.cairo_arc(cr, x + w - radius, y + h - radius, radius, 0, std.math.pi / 2.0);
    c.cairo_arc(cr, x + radius, y + h - radius, radius, std.math.pi / 2.0, std.math.pi);
    c.cairo_arc(cr, x + radius, y + radius, radius, std.math.pi, -std.math.pi / 2.0);
    c.cairo_close_path(cr);
}

fn cloudPath(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64) void {
    c_cairo.cairo_new_path(cr);
    const steps: usize = 56;
    const lobes: f64 = 7.0;
    const base_r: f64 = 0.68 * r;
    const amp: f64 = 0.14 * r;
    var i: usize = 0;
    while (i <= steps) : (i += 1) {
        const t = @as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(steps));
        const a = t * 2.0 * std.math.pi;
        const rr = base_r + amp * std.math.cos(lobes * a);
        const px = cx + rr * std.math.cos(a);
        const py = cy + rr * std.math.sin(a);
        if (i == 0) {
            c_cairo.cairo_move_to(cr, px, py);
        } else {
            c_cairo.cairo_line_to(cr, px, py);
        }
    }
    c_cairo.cairo_close_path(cr);
}

fn drawCloudAt(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    cloudPath(cr, cx, cy, r);
    setStroke(cr, gold, 1.2, 1.0);
    c_cairo.cairo_stroke(cr);
}

fn sunRays(cr: *c_cairo.cairo_t, cx: f64, cy: f64, inner: f64, outer: f64, count: usize, start_angle: f64) void {
    var i: usize = 0;
    while (i < count) : (i += 1) {
        const a = start_angle + @as(f64, @floatFromInt(i)) * 2.0 * std.math.pi / @as(f64, @floatFromInt(count));
        const ca = std.math.cos(a);
        const sa = std.math.sin(a);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx + ca * inner, cy + sa * inner);
        c_cairo.cairo_line_to(cr, cx + ca * outer, cy + sa * outer);
        c_cairo.cairo_stroke(cr);
    }
}

fn drawSun(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    setStroke(cr, gold, 1.2, 1.0);
    c_cairo.cairo_new_path(cr);
    c_cairo.cairo_arc(cr, cx, cy, r * 0.26, 0, 2 * std.math.pi);
    c_cairo.cairo_stroke(cr);
    // Rays kept well inside the bounding circle: the bare sun at full r
    // sprawled ~150% past the cloud/rain glyphs' visual mass.
    sunRays(cr, cx, cy, r * 0.33, r * 0.56, 12, 0);
}

fn drawStar4(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    setStroke(cr, gold, 1.3, 1.0);
    var i: usize = 0;
    while (i < 4) : (i += 1) {
        const a = std.math.pi / 4.0 + @as(f64, @floatFromInt(i)) * std.math.pi / 2.0;
        const ca = std.math.cos(a);
        const sa = std.math.sin(a);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx - ca * r * 0.55, cy - sa * r * 0.55);
        c_cairo.cairo_line_to(cr, cx + ca * r * 0.55, cy + sa * r * 0.55);
        c_cairo.cairo_stroke(cr);
    }
    i = 0;
    while (i < 4) : (i += 1) {
        const a = @as(f64, @floatFromInt(i)) * std.math.pi / 2.0;
        const ca = std.math.cos(a);
        const sa = std.math.sin(a);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx - ca * r * 0.18, cy - sa * r * 0.18);
        c_cairo.cairo_line_to(cr, cx + ca * r * 0.18, cy + sa * r * 0.18);
        c_cairo.cairo_stroke(cr);
    }
}

fn drawSparkle(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    setStroke(cr, gold, 1.0, 1.0);
    var i: usize = 0;
    while (i < 4) : (i += 1) {
        const a = @as(f64, @floatFromInt(i)) * std.math.pi / 4.0;
        const ca = std.math.cos(a);
        const sa = std.math.sin(a);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx - ca * r, cy - sa * r);
        c_cairo.cairo_line_to(cr, cx + ca * r, cy + sa * r);
        c_cairo.cairo_stroke(cr);
    }
}

fn drawAsterisk(cr: *c_cairo.cairo_t, cx: f64, cy: f64, len: f64, gold: [4]f64) void {
    setStroke(cr, gold, 1.0, 1.0);
    var i: usize = 0;
    while (i < 3) : (i += 1) {
        const a = @as(f64, @floatFromInt(i)) * std.math.pi / 3.0;
        const ca = std.math.cos(a);
        const sa = std.math.sin(a);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx - ca * len, cy - sa * len);
        c_cairo.cairo_line_to(cr, cx + ca * len, cy + sa * len);
        c_cairo.cairo_stroke(cr);
    }
}

fn drawClearNight(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawStar4(cr, cx, cy, r, gold);
    drawSparkle(cr, cx + r * 0.55, cy - r * 0.18, r * 0.09, gold);
    drawSparkle(cr, cx + r * 0.76, cy + r * 0.06, r * 0.06, gold);
    drawSparkle(cr, cx + r * 0.90, cy + r * 0.30, r * 0.04, gold);
}

fn drawMostlyClearDay(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawSun(cr, cx - r * 0.20, cy - r * 0.18, r * 0.42, gold);
    cloudPath(cr, cx + r * 0.22, cy + r * 0.22, r * 0.34);
    setStroke(cr, gold, 1.1, 1.0);
    c_cairo.cairo_stroke(cr);
}

fn drawMostlyClearNight(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawStar4(cr, cx - r * 0.10, cy - r * 0.10, r * 0.40, gold);
    drawSparkle(cr, cx + r * 0.50, cy - r * 0.12, r * 0.07, gold);
    drawSparkle(cr, cx + r * 0.72, cy + r * 0.16, r * 0.04, gold);
    cloudPath(cr, cx + r * 0.24, cy + r * 0.24, r * 0.32);
    setStroke(cr, gold, 1.0, 1.0);
    c_cairo.cairo_stroke(cr);
}

fn drawPartlyCloudy(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawSun(cr, cx - r * 0.30, cy - r * 0.32, r * 0.44, gold);
    drawCloudAt(cr, cx + r * 0.04, cy + r * 0.06, r * 0.82, gold);
}

fn drawOvercast(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy, r * 0.85, gold);
}

fn drawFog(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.18, r * 0.70, gold);
    setStroke(cr, gold, 1.0, 1.0);
    const y_base = cy + r * 0.22;
    const spread = r * 0.90;
    var i: usize = 0;
    while (i < 3) : (i += 1) {
        const y = y_base + @as(f64, @floatFromInt(i)) * 0.18 * r;
        const w = spread * (1.0 - @as(f64, @floatFromInt(i)) * 0.10);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx - w * 0.5, y);
        c_cairo.cairo_line_to(cr, cx + w * 0.5, y);
        c_cairo.cairo_stroke(cr);
    }
}

fn precipLines(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, count: usize, length: f64, angle: f64, width: f64, flake_end: bool, gold: [4]f64) void {
    setStroke(cr, gold, width, 1.0);
    const spread = r * 0.70;
    const y = cy + r * 0.08;
    var i: usize = 0;
    while (i < count) : (i += 1) {
        const t = if (count > 1) @as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(count - 1)) else 0.5;
        const x = cx - spread * 0.5 + t * spread;
        const dx = length * std.math.sin(angle);
        const dy = length * std.math.cos(angle);
        const x0 = x - dx * 0.5;
        const y0 = y - dy * 0.5;
        const x1 = x + dx * 0.5;
        const y1 = y + dy * 0.5;
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, x0, y0);
        c_cairo.cairo_line_to(cr, x1, y1);
        c_cairo.cairo_stroke(cr);
        if (flake_end) {
            drawSparkle(cr, x1, y1, r * 0.045, gold);
        }
    }
}

fn drawDrizzle(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.16, r * 0.66, gold);
    precipLines(cr, cx, cy + r * 0.04, r, 3, r * 0.30, 0.18, 1.0, false, gold);
}

fn drawFreezingDrizzle(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.16, r * 0.66, gold);
    precipLines(cr, cx, cy + r * 0.04, r, 3, r * 0.28, 0.25, 1.0, true, gold);
}

fn drawRain(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.16, r * 0.70, gold);
    precipLines(cr, cx, cy + r * 0.04, r, 4, r * 0.42, 0.45, 1.0, false, gold);
}

fn drawFreezingRain(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.16, r * 0.70, gold);
    precipLines(cr, cx, cy + r * 0.04, r, 4, r * 0.44, 0.40, 1.0, true, gold);
}

fn drawHeavyRain(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.14, r * 0.72, gold);
    precipLines(cr, cx, cy + r * 0.06, r, 5, r * 0.52, 0.40, 1.2, false, gold);
}

fn drawSnow(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.16, r * 0.70, gold);
    drawAsterisk(cr, cx - r * 0.22, cy + r * 0.32, r * 0.10, gold);
    drawAsterisk(cr, cx + r * 0.02, cy + r * 0.42, r * 0.09, gold);
    drawAsterisk(cr, cx + r * 0.24, cy + r * 0.30, r * 0.10, gold);
}

fn drawThunderstorm(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, gold: [4]f64) void {
    drawCloudAt(cr, cx, cy - r * 0.16, r * 0.68, gold);
    setStroke(cr, gold, 1.5, 1.0);
    const xs = [_]f64{ cx - 0.10 * r, cx + 0.10 * r, cx + 0.00 * r, cx + 0.18 * r, cx - 0.05 * r, cx + 0.14 * r };
    const ys = [_]f64{ cy + 0.20 * r, cy + 0.36 * r, cy + 0.36 * r, cy + 0.56 * r, cy + 0.56 * r, cy + 0.82 * r };
    c_cairo.cairo_new_path(cr);
    c_cairo.cairo_move_to(cr, xs[0], ys[0]);
    var i: usize = 1;
    while (i < xs.len) : (i += 1) {
        c_cairo.cairo_line_to(cr, xs[i], ys[i]);
    }
    c_cairo.cairo_stroke(cr);
}

fn drawWindStreaks(cr: *c_cairo.cairo_t, cx: f64, cy: f64, r: f64, level: u2, gold: [4]f64) void {
    if (level == 0) return;
    if (level == 1) {
        setStroke(cr, gold, 1.0, 0.9);
        const y0 = cy - 0.12 * r;
        const y1 = cy + 0.20 * r;
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx + 0.55 * r, y0);
        c_cairo.cairo_line_to(cr, cx + 0.85 * r, y0 - 0.05 * r);
        c_cairo.cairo_line_to(cr, cx + 1.05 * r, y0 + 0.03 * r);
        c_cairo.cairo_stroke(cr);
        c_cairo.cairo_new_path(cr);
        c_cairo.cairo_move_to(cr, cx + 0.55 * r, y1);
        c_cairo.cairo_line_to(cr, cx + 0.85 * r, y1 + 0.05 * r);
        c_cairo.cairo_line_to(cr, cx + 1.05 * r, y1 - 0.03 * r);
        c_cairo.cairo_stroke(cr);
    } else {
        setStroke(cr, gold, 1.1, 0.95);
        const starts = [_]f64{ cy - 0.25 * r, cy - 0.06 * r, cy + 0.12 * r, cy + 0.30 * r };
        const ends = [_]f64{ cy - 0.34 * r, cy - 0.08 * r, cy + 0.18 * r, cy + 0.44 * r };
        var i: usize = 0;
        while (i < starts.len) : (i += 1) {
            c_cairo.cairo_new_path(cr);
            c_cairo.cairo_move_to(cr, cx + 0.55 * r, starts[i]);
            c_cairo.cairo_line_to(cr, cx + 1.00 * r, ends[i]);
            c_cairo.cairo_stroke(cr);
        }
    }
}

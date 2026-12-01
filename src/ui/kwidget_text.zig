// SPDX-License-Identifier: GPL-3.0-or-later
//! THE PAIR'S TEXT — the clock and the date the kwidget pair paints.
//!
//! WHY THIS FILE EXISTS. The pair's strings were born inside peek.zig, because the
//! right peek's Time seat was the only clock in the tree. The side peeks are
//! RETIRING (docket 80: "RIP side peeks"); the pair is not. A producer that
//! outlives its file must not live in it — otherwise the retirement commit takes
//! the pair's clock with it, silently, with a green build.
//!
//! It FORMATS ONLY: no poll, no cache, no stored state. Call it, paint it, forget
//! it, so the pair's pose stays a pure function of the wall clock.
const std = @import("std");
const linux = std.os.linux;
const kwidgets = @import("kwidgets.zig");

extern "c" fn time(timep: ?*i64) i64;
extern "c" fn localtime_r(timep: *const i64, result: *Tm) ?*Tm;

pub const Tm = extern struct {
    tm_sec: c_int,
    tm_min: c_int,
    tm_hour: c_int,
    tm_mday: c_int,
    tm_mon: c_int,
    tm_year: c_int,
    tm_wday: c_int,
    tm_yday: c_int,
    tm_isdst: c_int,
    tm_gmtoff: i64,
    tm_zone: ?[*:0]const u8,
};

pub fn localTm() Tm {
    var now: i64 = time(null);
    var tm: Tm = undefined;
    if (localtime_r(&now, &tm) == null) return std.mem.zeroes(Tm);
    return tm;
}

pub fn localOffsetSeconds(now: i64) i64 {
    var tm: Tm = undefined;
    if (localtime_r(&now, &tm) == null) return 0;
    return tm.tm_gmtoff;
}

/// "HH:MM", formatted from the kernel's REALTIME clock with the host's own local
/// offset applied via libc — no TZ parsing on our side.
pub fn formatClock(buf: *[8]u8) [:0]const u8 {
    var ts: linux.timespec = undefined;
    _ = linux.clock_gettime(linux.CLOCK.REALTIME, &ts);
    const off = localOffsetSeconds(@as(i64, ts.sec));
    const local_secs: u64 = @intCast(@max(0, @as(i64, ts.sec) + off));
    const lh = (local_secs % 86400) / 3600;
    const lm = (local_secs % 3600) / 60;
    return std.fmt.bufPrintSentinel(buf, "{d:0>2}:{d:0>2}", .{ lh, lm }, 0) catch "--:--";
}

// Date helpers ported verbatim from e12ff6e~1:src/ui/tray.zig.

pub fn ordinalSuffix(n: i32) []const u8 {
    const m = @mod(n, 100);
    if (m >= 11 and m <= 13) return "th";
    return switch (@mod(n, 10)) {
        1 => "st",
        2 => "nd",
        3 => "rd",
        else => "th",
    };
}

pub fn weekdayName(wday: c_int) []const u8 {
    return switch (wday) {
        0 => "Sunday",
        1 => "Monday",
        2 => "Tuesday",
        3 => "Wednesday",
        4 => "Thursday",
        5 => "Friday",
        6 => "Saturday",
        else => "",
    };
}

pub fn monthName(mon: c_int) []const u8 {
    return switch (mon) {
        0 => "January",
        1 => "February",
        2 => "March",
        3 => "April",
        4 => "May",
        5 => "June",
        6 => "July",
        7 => "August",
        8 => "September",
        9 => "October",
        10 => "November",
        11 => "December",
        else => "",
    };
}

/// THE PAIR'S MODEL — the clock half of users-home.md §7.
///
/// WHAT IS DELIBERATELY EMPTY: moon / temps / icons have no producer in the tree
/// (the weather pill and its poller were removed 2026-09-17), and the beacon is a
/// cairo ICON rather than a string. They are left blank because a plausible "18°"
/// invented here would be a lie; kwidgets draws nothing for a link that does not
/// exist. Seating them is a design call, not a formatting one — the kweather
/// producer is the next docket, not a guess in this file.
///
/// The buffers live in the CALLER's frame because a Model borrows them; that is
/// why this is a struct with a model() method and not a function returning
/// strings out of its own stack.
pub const ModelText = struct {
    clock: [8]u8 = undefined,
    date: [40]u8 = undefined,

    pub fn model(self: *ModelText) kwidgets.Model {
        const tm = localTm();
        const day = @as(i32, @intCast(tm.tm_mday));
        var day_buf: [8]u8 = undefined;
        const day_str = std.fmt.bufPrint(&day_buf, "{d}{s}", .{ day, ordinalSuffix(day) }) catch "";
        return .{
            .time = formatClock(&self.clock),
            .date = std.fmt.bufPrint(&self.date, "{s} {s} {s}", .{ weekdayName(tm.tm_wday), day_str, monthName(tm.tm_mon) }) catch "",
        };
    }
};

// SPDX-License-Identifier: GPL-3.0-or-later
const std = @import("std");
const Server = @import("server.zig").Server;
// RETIRED 2026-12-01: `const kmedia = @import("core/kmedia.zig");` lived here only to
// start its capture thread at boot. Both stay in the tree for phase 3; see the note
// in main() where the call used to be.
const build_stamp = @import("build_stamp");

pub fn main(init: std.process.Init.Minimal) !void {
    std.log.info("KidulWM boot (kidulwm={s} kmedia={s})", .{ build_stamp.kidulwm_rev, build_stamp.kmedia_rev });

    // Ignore SIGCHLD so children spawned by keybindings are auto-reaped.
    var sa = std.os.linux.Sigaction{
        .handler = .{ .handler = @as(std.os.linux.Sigaction.handler_fn, @ptrFromInt(1)) },
        .mask = std.os.linux.sigemptyset(),
        .flags = 0,
    };
    _ = std.os.linux.sigaction(.CHLD, &sa, null);

    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const force_pixman = blk: {
        const val = std.process.Environ.getPosix(init.environ, "WLR_RENDERER") orelse break :blk false;
        break :blk std.mem.eql(u8, val, "pixman");
    };

    // ENVIRONMENT CONTRACT — read it ALL here, once, BEFORE Server.init.
    // Server.init -> applyTitleBarEnvironment -> setenv() reallocates libc's
    // environ VECTOR; `init.environ` is a snapshot of that vector, so any
    // getPosix() after the realloc is a use-after-free (crashed at 0x0 on the
    // KIDULWM_NO_BACKEND lookup once the GBM/wallpaper allocations clobbered the
    // freed chunk). Capture every value we depend on now, while it is valid.
    // XDG_RUNTIME_DIR is REQUIRED — kushd mints it (mintSession). A missing
    // value means the usher's contract broke: fail NAMED, never guess "/tmp".
    const runtime_dir: [:0]const u8 = std.process.Environ.getPosix(init.environ, "XDG_RUNTIME_DIR") orelse {
        std.log.err("KidulWM: FATAL — environ missing XDG_RUNTIME_DIR (kushd contract broken; seat not minted)", .{});
        return error.MissingRuntimeDir;
    };
    const no_backend = std.process.Environ.getPosix(init.environ, "KIDULWM_NO_BACKEND") != null;
    const maybe_wayland_display = std.process.Environ.getPosix(init.environ, "KIDULWM_WAYLAND_DISPLAY");
    // ---- end environment contract ----

    var server = try Server.init(allocator, force_pixman);
    errdefer server.deinit();

    const socket_path = try std.fs.path.join(allocator, &.{ runtime_dir, "kidulwm-control.sock" });
    defer allocator.free(socket_path);

    try server.createIpcSocket(socket_path);
    std.log.info("KidulWM: IPC control socket at {s}", .{socket_path});

    // RETIRED 2026-12-01 — the in-process kmedia capture is a GHOST, and this is
    // where it was paying rent. `kmedia.start()` spawned a PipeWire monitor thread
    // whose only reader was src/ui/media.zig:1210 (bands() -> the rungs), inside the
    // widget the media card can no longer reach: since C2/R2 the card IS the kmedia
    // CLIENT (src/server.zig:3164-3183), and the comment there already calls this
    // machinery "wired but unreachable from the toggle ... retires in phase 3".
    // Every boot it printed "stream connect failed: pw_stream_connect rc=-112 (Host
    // is down)" at 0.547 s — 26 of 26 compositor blocks — and the boot report read
    // that line as a live widget fault. It was never a fault; it was a retired
    // widget talking to itself. The module and the widget stay for phase 3; the
    // thread does not start. Proof on the next boot: that rc=-112 line is GONE.
    // kmedia.start();

    try server.start(no_backend, maybe_wayland_display);

    server.deinit();
}

// SPDX-License-Identifier: GPL-3.0-or-later
const std = @import("std");
const Scanner = @import("wayland").Scanner;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // ── C translation (replaces @cImport, removed in Zig 0.17) ────────────
    // The per-file @cImport blocks were consolidated into two shared
    // translation units: libc (src/c.h) and cairo (src/dm/c.h). `c_mod` is
    // imported under the name "c" by every module that used a libc @cImport;
    // `dm_c_mod` wraps src/dm/c.zig and is imported under the name "dm".
    const c_translate = b.addTranslateC(.{
        .root_source_file = b.path("src/c.h"),
        .target = target,
        .optimize = optimize,
    });
    const c_mod = c_translate.createModule();

    const dm_c_translate = b.addTranslateC(.{
        .root_source_file = b.path("src/dm/c.h"),
        .target = target,
        .optimize = optimize,
    });
    dm_c_translate.linkSystemLibrary("cairo", .{});
    const dm_c_translate_mod = dm_c_translate.createModule();

    const dm_c_mod = b.createModule(.{
        .root_source_file = b.path("src/dm/c.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    dm_c_mod.addImport("c", dm_c_translate_mod);
    dm_c_mod.linkSystemLibrary("cairo", .{});

    // ── compile-time provenance stamps ─────────────────────────────────
    // KidulWM statically includes kmedia as source modules (../kmedia/src)
    // — a kmedia change is INVISIBLE at runtime until KidulWM is rebuilt
    // and redeployed. Stamp both HEADs into the binary so session.log can
    // always prove which player code is actually running (2026-09-09: the
    // census hunt lost a morning to "deployed" probes that weren't).
    // THE STAMP MUST NEVER BE A CACHED ANSWER. `zig build` replays its configuration
    // when build.zig is unchanged, so the replayed `git rev-parse` stamps the PREVIOUS
    // commit onto a binary built from the new one — caught 2026-12-02: an artifact
    // carrying 1b7079b held aeea9b9's code, and the boot header would have lied about
    // which bytes were on the glass. A deploy passes -Drev/-Dkmedia-rev explicitly (the
    // value is part of the build graph, so the compile is genuinely new); the git
    // fallback is for a one-off dev build.
    const kidulwm_rev_opt = b.option([]const u8, "rev", "kidulwm provenance rev (default: git HEAD)");
    const kmedia_rev_opt = b.option([]const u8, "kmedia-rev", "kmedia provenance rev (default: git HEAD)");
    const kidulwm_rev: []const u8 = kidulwm_rev_opt orelse b.run(&.{ "git", "-C", b.root.toString(b.allocator) catch @panic("OOM"), "rev-parse", "--short", "HEAD" });
    const kmedia_rev: []const u8 = kmedia_rev_opt orelse b.run(&.{ "git", "-C", b.root.joinString(b.allocator, "../kmedia") catch @panic("OOM"), "rev-parse", "--short", "HEAD" });
    const stamp = b.addOptions();
    stamp.addOption([]const u8, "kidulwm_rev", std.mem.trim(u8, kidulwm_rev, " \n\r"));
    stamp.addOption([]const u8, "kmedia_rev", std.mem.trim(u8, kmedia_rev, " \n\r"));

    const scanner = Scanner.create(b, .{});

    scanner.addSystemProtocol("stable/xdg-shell/xdg-shell.xml");
    scanner.addSystemProtocol("unstable/xdg-decoration/xdg-decoration-unstable-v1.xml");
    scanner.addSystemProtocol("staging/ext-session-lock/ext-session-lock-v1.xml");
    scanner.addSystemProtocol("staging/cursor-shape/cursor-shape-v1.xml");
    scanner.addSystemProtocol("staging/tearing-control/tearing-control-v1.xml");
    scanner.addSystemProtocol("staging/color-management/color-management-v1.xml");
    scanner.addSystemProtocol("staging/color-representation/color-representation-v1.xml");

    scanner.addCustomProtocol(b.path("protocol/wlr-layer-shell-unstable-v1.xml"));
    scanner.addCustomProtocol(b.path("protocol/wlr-output-power-management-unstable-v1.xml"));
    scanner.addCustomProtocol(b.path("protocol/kidul-settings-tray-v1.xml"));
    // xdg-foreign v2 (CARD 2b): the internal client exports the video
    // slide's host surface; kplayd imports the handle.
    scanner.addCustomProtocol(b.path("protocol/xdg-foreign-unstable-v2.xml"));

    scanner.generate("wl_compositor", 4);
    scanner.generate("wl_subcompositor", 1);
    scanner.generate("wl_shm", 1);
    scanner.generate("wl_output", 4);
    scanner.generate("wl_seat", 7);
    scanner.generate("wl_data_device_manager", 3);

    scanner.generate("xdg_wm_base", 2);
    scanner.generate("zxdg_decoration_manager_v1", 1);
    scanner.generate("ext_session_lock_manager_v1", 1);
    scanner.generate("wp_cursor_shape_manager_v1", 1);
    scanner.generate("wp_tearing_control_manager_v1", 1);
    scanner.generate("wp_color_manager_v1", 1);
    scanner.generate("wp_color_representation_manager_v1", 1);

    scanner.generate("zwlr_layer_shell_v1", 5);
    scanner.generate("zwlr_output_power_manager_v1", 1);
    scanner.generate("kidul_settings_tray_v1", 1);
    scanner.generate("zxdg_exporter_v2", 1);
    scanner.generate("zxdg_importer_v2", 1);

    const wayland = b.createModule(.{ .root_source_file = scanner.result });

    const xkbcommon = b.dependency("xkbcommon", .{}).module("xkbcommon");
    const pixman = b.dependency("pixman", .{}).module("pixman");
    const toml = b.dependency("toml", .{}).module("toml");

    const wlroots = b.dependency("wlroots", .{}).module("wlroots");
    wlroots.addImport("wayland", wayland);
    wlroots.addImport("xkbcommon", xkbcommon);
    wlroots.addImport("pixman", pixman);
    wlroots.resolved_target = target;
    wlroots.linkSystemLibrary("wlroots-0.20", .{});

    // Weather + moon modules REMOVED 2026-09-17 (Barticus: "remove the
    // weather widget ASAP") — widget, painter, moon renderer and test
    // targets all deleted.

    // ── libkmedia dependency / module ──────────────────────────────────────
    // Mirrors ../kmedia/build.zig (kmedia is statically included as source).
    const c_kmedia_tc = b.addTranslateC(.{
        .root_source_file = b.path("../kmedia/src/c.h"),
        .target = target,
        .optimize = optimize,
    });
    c_kmedia_tc.addSystemIncludePath(b.path("../kmedia/protocol"));
    const c_kmedia_bindings = c_kmedia_tc.createModule();

    const c_kmedia_mod = b.createModule(.{
        .root_source_file = b.path("../kmedia/src/c.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{
            .{ .name = "c_bindings", .module = c_kmedia_bindings },
        },
    });
    c_kmedia_mod.linkSystemLibrary("cairo", .{});
    c_kmedia_mod.linkSystemLibrary("wayland-client", .{});
    c_kmedia_mod.linkSystemLibrary("wayland-cursor", .{});
    c_kmedia_mod.linkSystemLibrary("wayland-egl", .{});
    c_kmedia_mod.linkSystemLibrary("EGL", .{});
    c_kmedia_mod.linkSystemLibrary("GLESv2", .{});
    c_kmedia_mod.linkSystemLibrary("xkbcommon", .{});
    c_kmedia_mod.addSystemIncludePath(b.path("../kmedia/protocol"));

    const av_kmedia_tc = b.addTranslateC(.{
        .root_source_file = b.path("../kmedia/src/av.h"),
        .target = target,
        .optimize = optimize,
    });
    const av_kmedia_bindings = av_kmedia_tc.createModule();

    const av_mod = b.createModule(.{
        .root_source_file = b.path("../kmedia/src/av.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{
            .{ .name = "av_bindings", .module = av_kmedia_bindings },
        },
    });
    av_mod.linkSystemLibrary("avformat", .{});
    av_mod.linkSystemLibrary("avcodec", .{});
    av_mod.linkSystemLibrary("avutil", .{});
    av_mod.linkSystemLibrary("swscale", .{});
    av_mod.linkSystemLibrary("swresample", .{});
    av_mod.linkSystemLibrary("va", .{});
    av_mod.linkSystemLibrary("va-drm", .{});
    av_mod.linkSystemLibrary("pulse", .{});
    av_mod.linkSystemLibrary("pulse-simple", .{});
    av_mod.linkSystemLibrary("pthread", .{});

    const c_std_kmedia_tc = b.addTranslateC(.{
        .root_source_file = b.path("../kmedia/src/c_std.h"),
        .target = target,
        .optimize = optimize,
    });
    const c_std_kmedia_mod = c_std_kmedia_tc.createModule();

    const c_import_kmedia_tc = b.addTranslateC(.{
        .root_source_file = b.path("../kmedia/src/c_import.h"),
        .target = target,
        .optimize = optimize,
    });
    const c_import_kmedia_mod = c_import_kmedia_tc.createModule();

    const libkmedia_mod = b.createModule(.{
        .root_source_file = b.path("../kmedia/src/libkmedia.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
        .imports = &.{
            .{ .name = "c", .module = c_kmedia_mod },
            .{ .name = "av", .module = av_mod },
            .{ .name = "c_std", .module = c_std_kmedia_mod },
            .{ .name = "c_import", .module = c_import_kmedia_mod },
        },
    });
    libkmedia_mod.linkSystemLibrary("cairo", .{});
    libkmedia_mod.linkSystemLibrary("curl", .{});
    libkmedia_mod.linkSystemLibrary("avformat", .{});
    libkmedia_mod.linkSystemLibrary("avcodec", .{});
    libkmedia_mod.linkSystemLibrary("avutil", .{});
    libkmedia_mod.linkSystemLibrary("swscale", .{});
    libkmedia_mod.linkSystemLibrary("swresample", .{});
    libkmedia_mod.linkSystemLibrary("pulse", .{});
    libkmedia_mod.linkSystemLibrary("pulse-simple", .{});
    libkmedia_mod.linkSystemLibrary("pthread", .{});
    libkmedia_mod.addCSourceFile(.{
        .file = b.path("../kmedia/src/img_shim.c"),
        .flags = &.{ "-std=c99", "-O2" },
    });

    const root_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });

    root_mod.addImport("wayland", wayland);
    root_mod.addImport("wlroots", wlroots);
    root_mod.addImport("xkbcommon", xkbcommon);
    root_mod.addImport("pixman", pixman);
    root_mod.addImport("toml", toml);
    root_mod.addImport("kmedia", libkmedia_mod);
    root_mod.addOptions("build_stamp", stamp);
    root_mod.addImport("c", c_mod);
    root_mod.addImport("dm", dm_c_mod);

    root_mod.linkSystemLibrary("wayland-server", .{});
    root_mod.linkSystemLibrary("wlroots-0.20", .{});
    root_mod.linkSystemLibrary("xkbcommon", .{});
    root_mod.linkSystemLibrary("pixman-1", .{});
    root_mod.linkSystemLibrary("libinput", .{});
    root_mod.linkSystemLibrary("cairo", .{});
    root_mod.linkSystemLibrary("pipewire-0.3", .{});
    root_mod.linkSystemLibrary("avformat", .{});
    root_mod.linkSystemLibrary("avcodec", .{});
    root_mod.linkSystemLibrary("avutil", .{});
    root_mod.linkSystemLibrary("swscale", .{});
    root_mod.linkSystemLibrary("swresample", .{});
    root_mod.linkSystemLibrary("pulse", .{});
    root_mod.linkSystemLibrary("pulse-simple", .{});
    root_mod.linkSystemLibrary("pthread", .{});
    root_mod.linkSystemLibrary("va", .{});
    root_mod.addCSourceFile(.{
        .file = b.path("src/core/kmedia_shim.c"),
        .flags = &.{
            "-I/usr/include/pipewire-0.3",
            "-I/usr/include/spa-0.2",
            "-D_REENTRANT",
        },
    });
    root_mod.addCSourceFile(.{
        .file = b.path("src/core/kimg_shim.c"),
        .flags = &.{"-O2"},
    });

    const dm_mod = b.createModule(.{
        .root_source_file = b.path("src/dm/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    dm_mod.linkSystemLibrary("cairo", .{});
    dm_mod.linkSystemLibrary("png16", .{});
    dm_mod.linkSystemLibrary("drm", .{});
    dm_mod.linkSystemLibrary("seat", .{});
    dm_mod.addImport("dm", dm_c_mod);

    // THE MARK IS EMBEDDED, NOT READ (2026-12-01). The login screen used to
    // load its logo from "/home/dad/dev/KidulWM/rkt-dashboard/assets/bobHat.png",
    // a dev-tree path whose directory no longer exists — so every draw fell
    // through to the gold-hexagon fallback and nothing said so. An anonymous
    // import lets @embedFile reach art OUTSIDE this module's package root
    // (src/dm), so the canonical file stays in src/ui/assets/bob.
    dm_mod.addAnonymousImport("emblem_mask.png", .{
        .root_source_file = b.path("src/ui/assets/bob/emblem_mask.png"),
    });

    const dm_exe = b.addExecutable(.{ .name = "kiduldm", .root_module = dm_mod });
    b.installArtifact(dm_exe);

    const exe = b.addExecutable(.{ .name = "kidulwm", .root_module = root_mod });
    b.installArtifact(exe);

    const control_mod = b.createModule(.{
        .root_source_file = b.path("src/kidulwm-control.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    control_mod.addImport("ipc", b.createModule(.{ .root_source_file = b.path("src/ipc.zig") }));
    const control_exe = b.addExecutable(.{ .name = "kidulwm-control", .root_module = control_mod });
    b.installArtifact(control_exe);

    // TODO: replace python bridge with native Zig D-Bus service.
    // The Zig bridge scaffold lives in src/notify-bridge/ but is not yet
    // compiling; leaving it out of the build keeps `zig build` green while
    // notifications flow through the Python bridge installed as a systemd
    // user service (config/systemd/user/kidulwm-notify-bridge.service).

    // gauge-test RETIRED 2026-12-01 with the gauges themselves — the painter, its
    // data/config readers and its wave assets live in
    // docs/archive/edge-furniture-retired-2026-12-01/ and are not built.

    // Eyes strip — checks the vendored eye primitive without booting anything.
    const eyes_test_mod = b.createModule(.{
        .root_source_file = b.path("src/test_eyes.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    eyes_test_mod.addImport("dm", dm_c_mod);
    eyes_test_mod.linkSystemLibrary("cairo", .{});
    const eyes_test_exe = b.addExecutable(.{ .name = "eyes-test", .root_module = eyes_test_mod });
    const eyes_test_run = b.addRunArtifact(eyes_test_exe);
    eyes_test_run.step.dependOn(b.getInstallStep());
    const eyes_test_step = b.step("eyes-test", "Render the eyes phase strip to /tmp/eyes_test.png");
    eyes_test_step.dependOn(&eyes_test_run.step);

    // Peek strip test RETIRED 2026-12-01 with the band itself — the source lives in
    // docs/archive/peek-retired-2026-12-01/ and is not built.

    // Kwidget pair — proves the scale law on real panels by pixels: same row heights at
    // 1080 and 4K, a 1.7x spread, all six cells inked, and silence on museum panels.
    const kwidget_test_mod = b.createModule(.{
        .root_source_file = b.path("src/test_kwidget.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    kwidget_test_mod.addImport("dm", dm_c_mod);
    kwidget_test_mod.addImport("c", c_mod);
    kwidget_test_mod.linkSystemLibrary("cairo", .{});
    const kwidget_test_exe = b.addExecutable(.{ .name = "kwidget-test", .root_module = kwidget_test_mod });
    const kwidget_test_run = b.addRunArtifact(kwidget_test_exe);
    kwidget_test_run.step.dependOn(b.getInstallStep());
    const kwidget_test_step = b.step("kwidget-test", "Render the kwidget pair at 1080/4K to /tmp");
    kwidget_test_step.dependOn(&kwidget_test_run.step);

    // KidulHome card — the pair on `.home`, proved with pixels and no compositor.
    // Same paint pass the compositor calls (tray_slide.paintCard), so "the same
    // rects on both homes" is checked against the real code, not a mock.
    const home_test_mod = b.createModule(.{
        .root_source_file = b.path("src/test_home_card.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    home_test_mod.addImport("dm", dm_c_mod);
    home_test_mod.addImport("c", c_mod);
    home_test_mod.addImport("wayland", wayland);
    home_test_mod.addImport("wlroots", wlroots);
    home_test_mod.addImport("xkbcommon", xkbcommon);
    home_test_mod.addImport("pixman", pixman);
    home_test_mod.linkSystemLibrary("cairo", .{});
    home_test_mod.linkSystemLibrary("wayland-server", .{});
    home_test_mod.linkSystemLibrary("wlroots-0.20", .{});
    home_test_mod.linkSystemLibrary("xkbcommon", .{});
    home_test_mod.linkSystemLibrary("pixman-1", .{});
    const home_test_exe = b.addExecutable(.{ .name = "home-test", .root_module = home_test_mod });
    const home_test_run = b.addRunArtifact(home_test_exe);
    home_test_run.step.dependOn(b.getInstallStep());
    const home_test_step = b.step("home-test", "Render the KidulHome card at 1080/4K to /tmp");
    home_test_step.dependOn(&home_test_run.step);

    // usersBar — the five pills. Boot 33 asked for browser-searchbar parity (track 80)
    // and bigger pill type for Granny; this proves both with pixels and numbers.
    const usersbar_test_mod = b.createModule(.{
        .root_source_file = b.path("src/test_users_bar.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    usersbar_test_mod.addImport("dm", dm_c_mod);
    usersbar_test_mod.addImport("c", c_mod);
    usersbar_test_mod.addImport("wayland", wayland);
    usersbar_test_mod.addImport("wlroots", wlroots);
    usersbar_test_mod.addImport("xkbcommon", xkbcommon);
    usersbar_test_mod.addImport("pixman", pixman);
    usersbar_test_mod.linkSystemLibrary("cairo", .{});
    usersbar_test_mod.linkSystemLibrary("wayland-server", .{});
    usersbar_test_mod.linkSystemLibrary("wlroots-0.20", .{});
    usersbar_test_mod.linkSystemLibrary("xkbcommon", .{});
    usersbar_test_mod.linkSystemLibrary("pixman-1", .{});
    const usersbar_test_exe = b.addExecutable(.{ .name = "usersbar-test", .root_module = usersbar_test_mod });
    const usersbar_test_run = b.addRunArtifact(usersbar_test_exe);
    usersbar_test_run.step.dependOn(b.getInstallStep());
    const usersbar_test_step = b.step("usersbar-test", "Render the usersBar at 1080 to /tmp");
    usersbar_test_step.dependOn(&usersbar_test_run.step);

    // Mark test — proves the EMBEDDED login mark decodes and paints, with no
    // GPU, no seat and no compositor. A missing/unreadable mark fails here
    // instead of at a login screen behind a silent hexagon fallback.
    const mark_test_mod = b.createModule(.{
        .root_source_file = b.path("src/dm/test_mark.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    mark_test_mod.addImport("dm", dm_c_mod);
    mark_test_mod.linkSystemLibrary("cairo", .{});
    mark_test_mod.addAnonymousImport("emblem_mask.png", .{
        .root_source_file = b.path("src/ui/assets/bob/emblem_mask.png"),
    });
    const mark_test_exe = b.addExecutable(.{ .name = "mark-test", .root_module = mark_test_mod });
    const mark_test_run = b.addRunArtifact(mark_test_exe);
    const mark_test_step = b.step("mark-test", "Decode + paint the embedded house mark (no GPU)");
    mark_test_step.dependOn(&mark_test_run.step);

    b.installFile("config/keybinds.conf", "share/kidulwm/keybinds.conf");

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "Run KidulWM");
    run_step.dependOn(&run_cmd.step);

    const files_mod = b.createModule(.{
        .root_source_file = b.path("tools/kidul-files/main.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    files_mod.addImport("c", c_mod);
    const files_exe = b.addExecutable(.{ .name = "kidul-files", .root_module = files_mod });
    b.installArtifact(files_exe);

    const kmedia_test_mod = b.createModule(.{
        .root_source_file = b.path("src/test_kmedia.zig"),
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    kmedia_test_mod.linkSystemLibrary("pipewire-0.3", .{});
    kmedia_test_mod.addCSourceFile(.{
        .file = b.path("src/core/kmedia_shim.c"),
        .flags = &.{
            "-I/usr/include/pipewire-0.3",
            "-I/usr/include/spa-0.2",
            "-D_REENTRANT",
        },
    });
    const kmedia_test_exe = b.addExecutable(.{ .name = "kmedia-test", .root_module = kmedia_test_mod });
    b.installArtifact(kmedia_test_exe);

    const layout_tests = b.addTest(.{
        .name = "layout-test",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/core/layout.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    const boot_config_tests = b.addTest(.{
        .name = "boot-config-test",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/core/boot_config.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    const kwidget_grid_tests = b.addTest(.{
        .name = "kwidget-grid-test",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/ui/kwidget_grid.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    const test_step = b.step("test", "Run layout tests");
    // NOTE: depending on an addTest() COMPILE step alone does not execute the test
    // binary under this build runner — it compiled them and reported success, so a
    // failing assertion in layout.zig, boot_config.zig, kwidget_grid.zig or kwidgets.zig
    // could not fail the build. Each one is run explicitly here.
    test_step.dependOn(&b.addRunArtifact(layout_tests).step);
    test_step.dependOn(&b.addRunArtifact(boot_config_tests).step);
    test_step.dependOn(&b.addRunArtifact(kwidget_grid_tests).step);

    // ZOMBIE SCAN (docs/law/zombie-code.md, docs/ZOMBIE-LEDGER.md): an inventory of
    // declarations nothing reaches — orphan files and dead declarations. Not a gate:
    // it prints the list, and the cut is a recorded decision with a build proof.
    const zombie_step = b.step("zombies", "List orphan files and dead declarations");
    zombie_step.dependOn(&b.addSystemCommand(&.{ "python3", "tools/zombie-scan.py", "." }).step);

    // The PAIR's own arithmetic: the seat (top vs sides), the factor solve, the bar
    // anchor. These assertions lived in kwidgets.zig but no build step ever ran them,
    // so a change to a gap constant was proved by nothing but the eye. The root file
    // sits in src/ so ui/*.zig's ../core imports stay inside the module path.
    const kwidgets_unit_tests = b.addTest(.{
        .name = "kwidgets-test",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/test_ui_units.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });
    kwidgets_unit_tests.root_module.addImport("dm", dm_c_mod);
    kwidgets_unit_tests.root_module.linkSystemLibrary("cairo", .{});
    test_step.dependOn(&b.addRunArtifact(kwidgets_unit_tests).step);
}

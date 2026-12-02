// SPDX-License-Identifier: GPL-3.0-or-later
const std = @import("std");
const linux = std.os.linux;
const wl = @import("wayland").server.wl;
const wlr = @import("wlroots");
const ipc = @import("ipc.zig");
const Window = @import("window.zig").Window;
const layer_mod = @import("layer.zig");
const LayerSurface = layer_mod.LayerSurface;
const InputManager = @import("input.zig").InputManager;
const PointerManager = @import("input/pointer.zig").PointerManager;
const KeyboardManager = @import("input/keyboard.zig").KeyboardManager;
const style = @import("core/style.zig");
const theme_mod = @import("core/theme.zig");
const Theme = theme_mod.Theme;
const slidedeck = @import("core/slidedeck.zig");
const output_layout_config = @import("core/output_layout_config.zig");
const boot_config = @import("core/boot_config.zig");
const animation = @import("core/animation.zig");
const render_image = @import("render/image.zig");
const DataBuffer = @import("render/buffer.zig").DataBuffer;

/// Boot reveal effects for the wallpaper (palette-locked, picked at random
/// per boot). All run ~2.2s with a smoothstep ramp; the per-pixel ones
/// blend master vs theme-tinted copies so no foreign colours ever show.
pub const WallpaperEffect = enum { fade };

/// Fullscreen-video present phases (fullscreen.md: fullscreen is a MODE, not
/// a deck position). The card never moves; a black curtain + the kplayd
/// surface fade in/out in a controlled sequence (kidul present law: the
/// video fades in, it never pops in on the first decoded frame).
pub const FullscreenPhase = enum {
    idle, // no transition in flight
    fade_to_black, // curtain 0->1: deck + peeks fade to black
    wait_video, // black; waiting for kplayd's surface to map
    fade_video_in, // kplay surface 0->1 over black
    fade_video_out, // kplay surface 1->0 -> black (exit)
    fade_from_black, // curtain 1->0: deck fades back in
};

/// THE PEEK GLIDE (2026-11-28, Barticus: "the movement is not smooth like the
/// sacred butterfly of old" / "stationary then flicks to the new position").
/// The cell is fixed and centred; the CONTENT travels between apps. 200ms at
/// ~60fps on one derived clock — the butterfly law (archive 2026-09): all
/// motion rides ONE clock, never a stepped state.
///
/// Ease-OUT cubic, not smoothstep: smoothstep sits still for the first third
/// of the run, which is the very hesitance he called out. Ease-out leaves on
/// the first frame and lands gently, so the eye reads TRAVEL, not a dissolve.
const PEEK_GLIDE_MS: f64 = 200.0;
/// How far the content travels, in layout px. Wide enough that the movement is
/// legible at peek size, and still well inside the 270px cell.
const PEEK_GLIDE_DX: f64 = 40.0;

fn easeOutCubic(t: f64) f64 {
    const x = 1.0 - std.math.clamp(t, 0.0, 1.0);
    return 1.0 - x * x * x;
}

/// Monotonic nanoseconds — the ONE clock the glide measures against. Derived at
/// the moment of use, never accumulated, so a suspend cannot bank time.
fn nowNs() u64 {
    var ts: linux.timespec = undefined;
    _ = linux.clock_gettime(.MONOTONIC, &ts);
    return @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
}

/// The beacon's poll interval. The network widget gates its own scan at 2 s, so this is
/// the cadence at which a new state can even exist; the paint follows the change.
const NET_TICK_MS: c_int = 2000;

/// Entry-slide dim (re-seat slice 3): the house-lights fade state.
pub const DimPhase = enum {
    off, // no dim on screen
    fading_in, // dim 0->1: the frozen deck settles under the lights
    on, // dim held at full; the prompt is the one living element
    fading_out, // dim 1->0: lights back up on thaw
};

/// Pixel handoff from the wallpaper worker thread to the main thread.
pub const WallpaperResult = struct {
    pixels: []u8, // page_allocator-owned ARGB32
    width: i32,
    height: i32,
    stride: i32,
    ok: bool,
};
const chrome_renderer = @import("render/chrome.zig");
const cairo = @import("dm").c;
const overview_card = @import("render/overview_card.zig");
const overview_slide_mod = @import("ui/overview_slide.zig");
const tray_slide_mod = @import("ui/tray_slide.zig");
const media_slide_mod = @import("ui/media_slide.zig");
const signin_mod = @import("ui/signin.zig");
const users_bar_mod = @import("ui/users_bar.zig");
const kplay_client_mod = @import("ipc/kplay_client.zig");
const media_mod = @import("ui/media.zig");
const home_widgets_mod = @import("ui/home_widgets.zig");
const kwidget_text = @import("ui/kwidget_text.zig");
const kwidget_weather = @import("ui/kwidget_weather.zig");
const keybinds = @import("config/keybinds.zig");
const c = @import("c");
const c_std = @import("c");

extern fn setenv(name: [*:0]const u8, value: [*:0]const u8, overwrite: c_int) c_int;
extern fn unsetenv(name: [*:0]const u8) c_int;

// wlroots 0.20.2 moved wlr_pixman_renderer_create out of wlr_renderer.h into
// wlr/render/pixman.h; zig-wlroots 0.20.2-dev dropped the `Renderer.createPixman`
// wrapper. The symbol still exists in libwlroots, so re-declare it locally to
// preserve the WLR_RENDERER=pixman software-rendering fallback.
extern fn wlr_pixman_renderer_create() ?*wlr.Renderer;

fn applyTitleBarEnvironment(show_title_bars: bool) void {
    if (show_title_bars) {
        std.log.info("KidulWM: enabling client title bars", .{});
        _ = unsetenv("GTK_CSD");
        _ = unsetenv("GDK_DEBUG");
        _ = unsetenv("QT_WAYLAND_DISABLE_WINDOWDECORATION");
    } else {
        std.log.info("KidulWM: disabling client title bars", .{});
        _ = setenv("GTK_CSD", "0", 1);
        _ = setenv("GDK_DEBUG", "no-csd", 1);
        _ = setenv("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1", 1);
    }
}

const InputDeviceCounts = packed struct { pointer: u32 = 0, keyboard: u32 = 0 };

/// One observed pressed key event, recorded for the debug probe.
/// `swallowed_by` names the subsystem that consumed the event without a
/// keybind match ("" = forwarded to client or matched a bind).
pub const KeyRingEntry = struct {
    sym: u32 = 0,
    mod4: bool = false,
    ctrl: bool = false,
    action: [24]u8 = @splat(0),
    action_len: u8 = 0,

    pub fn setAction(self: *KeyRingEntry, name: []const u8) void {
        const n = @min(name.len, self.action.len);
        @memcpy(self.action[0..n], name[0..n]);
        self.action_len = @intCast(n);
    }
};

/// CARD 2b slice 4: extension sniff for the media_play IPC verb — music
/// paths play headless in kplayd (no video surface); everything else enters
/// fullscreen mode. Granny-simple v1; kplayd makes its own decode call.
fn isMusicPath(path: []const u8) bool {
    const exts = [_][]const u8{ ".mp3", ".flac", ".ogg", ".opus", ".m4a", ".aac", ".wav", ".wma" };
    const ext = std.fs.path.extension(path);
    for (exts) |e| {
        if (std.ascii.eqlIgnoreCase(ext, e)) return true;
    }
    return false;
}

pub const Output = struct {
    server: *Server,
    wlr_output: *wlr.Output,
    scene_output: *wlr.SceneOutput,
    link: wl.list.Link,
    frame: wl.Listener(*wlr.Output),
    destroy: wl.Listener(*wlr.Output),
    /// Phase 2 step 2 (verdict 50+): per-output render counter. handleFrame
    /// bumps THIS (plus the global server.ft_rendered) so FRAMETRACE can
    /// split the idle frame rate per output — the global counter folds a
    /// 144Hz + 60Hz two-output rig into one number and hides who wakes.
    ft_rendered: u64 = 0,
    deck: slidedeck.SlideDeck,
    /// Overview slide for THIS output's deck (per-output by ruling).
    overview: overview_slide_mod.OverviewSlide = .{},
    /// Home slide content painter state (TASKCARD-3): the slide itself is a
    /// real deck.slides entry (kind .home); this holds tree + buffers only.
    home_slide: tray_slide_mod.TraySlide = .{},
    /// Media player slide content painter state (kind .media_player slide).
    media_slide: media_slide_mod.MediaSlide = .{},
    /// usersBar slide state — the apps list (environment.md).
    user_home_slide: users_bar_mod.UserHomeSlide = .{},
    /// Sign In slide content painter state (kind .signin slide) — settings.md.
    signin_slide: signin_mod.SignInSlide = .{},
    /// CARD 2b slice 2: the exported host toplevel (kplayd parents its video
    /// surface to this via xdg-foreign). One per fullscreen session — lives
    /// on the output that owns the media card, NOT a deck slide.
    video_host_surface: ?*@import("ipc/internal_client.zig").HostSurface = null,
    video_kplay_client: ?@import("ipc/kplay_client.zig").KplayClient = null,
    /// Per-output wallpaper scene buffer (fill-contain, no crop). The master
    /// pixel buffer lives on server.background.image_buffer; each output gets
    /// its own scene buffer referencing it, sized to that output's logical
    /// box. This kills the "one global wallpaper only spans the first output"
    /// bug and the resulting mirror/top-center artifacts.
    wallpaper_scene_buffer: ?*wlr.SceneBuffer = null,
    /// Transient boot-reveal overlay: fullscreen tinted copy fading out over the
    /// master wallpaper. Self-destroys at the end of the fade; the
    /// permanent wallpaper buffer is never mutated by the animation.
    wallpaper_reveal_buffer: ?*wlr.SceneBuffer = null,
    /// THE LANDING PAIR — KidulHome is the EMPTY DECK (kidul-flow.md), so the
    /// kwidget pair has no slide card to ride there: this one TRANSPARENT overlay
    /// carries it over the wallpaper at the SAME rects the UserHome card uses
    /// (kwidgets-toplayer.draft.md §8: "the same possitions for both the KidulHome
    /// & the UserHome"). Shown only while the deck is empty.
    landing_pair_tree: ?*wlr.SceneTree = null,
    landing_pair_buffer: ?*wlr.SceneBuffer = null,
    landing_pair_w: i32 = 0,
    landing_pair_h: i32 = 0,
    landing_pair_net_gen: u64 = 0,
    landing_pair_dirty: bool = false,
    /// Last visibility handed to the overlay node. The transition is the only
    /// interesting event (boot ON, ↓ OFF, ↑ ON again), so it is the only thing
    /// logged — a boot log then answers "did the walk up come back to KidulHome".
    landing_pair_visible: bool = false,

    pub fn init(self: *Output, server: *Server, wlr_output: *wlr.Output, scene_output: *wlr.SceneOutput) void {
        self.* = .{
            .server = server,
            .wlr_output = wlr_output,
            .scene_output = scene_output,
            .link = undefined,
            .frame = wl.Listener(*wlr.Output).init(handleFrame),
            .destroy = wl.Listener(*wlr.Output).init(handleDestroy),
            .deck = slidedeck.SlideDeck.init(server.allocator),
            .overview = .{},
            .home_slide = .{},
            .media_slide = .{},
            .user_home_slide = .{},
            .signin_slide = .{},
            .wallpaper_scene_buffer = null,
            .wallpaper_reveal_buffer = null,
        };
        server.outputs.append(self);
        wlr_output.events.frame.add(&self.frame);
        wlr_output.events.destroy.add(&self.destroy);
    }

    /// Create or refresh this output's wallpaper scene buffer from the master
    /// image buffer. Fill-contain: scale the image to fit entirely inside the
    /// output's logical box, centered, with the theme background color filling
    /// any letterbox bars. No crop.
    pub fn setupWallpaper(self: *Output, server: *Server) void {
        // Tear down any existing per-output wallpaper node first.
        if (self.wallpaper_scene_buffer) |sb| {
            sb.node.destroy();
            self.wallpaper_scene_buffer = null;
        }

        const master = server.background.image_buffer orelse return;
        var box: wlr.Box = undefined;
        server.output_layout.getBox(self.wlr_output, &box);
        if (box.width <= 0 or box.height <= 0) return;

        const scene_buffer = server.scene.tree.createSceneBuffer(master) catch return;
        // Fill-contain: preserve aspect, fit entirely inside the box.
        const iw: f64 = @floatFromInt(master.width);
        const ih: f64 = @floatFromInt(master.height);
        const bw: f64 = @floatFromInt(box.width);
        const bh: f64 = @floatFromInt(box.height);
        var dest_w: i32 = box.width;
        var dest_h: i32 = box.height;
        var x: i32 = box.x;
        var y: i32 = box.y;
        if (iw / ih > bw / bh) {
            // Image wider than output: letterbox top/bottom.
            dest_w = box.width;
            dest_h = @intFromFloat(@floor(bw * (ih / iw)));
            y = box.y + @divTrunc(box.height - dest_h, 2);
        } else {
            // Image taller than output: pillarbox left/right.
            dest_h = box.height;
            dest_w = @intFromFloat(@floor(bh * (iw / ih)));
            x = box.x + @divTrunc(box.width - dest_w, 2);
        }
        scene_buffer.setDestSize(dest_w, dest_h);
        scene_buffer.node.setPosition(x, y);
        self.wallpaper_scene_buffer = scene_buffer;
        // Wallpaper is the BOTTOM of the stack, never the top. A freshly
        // created scene node lands above every sibling — windows included —
        // which veiled the whole screen in the wallpaper image whenever an
        // output's wallpaper was (re)created after clients mapped (the
        // "mythical mist" bug, 2026-09-05). Lower it explicitly, then
        // re-assert overlay-topmost so the peeks and widgets stay visible.
        scene_buffer.node.lowerToBottom();
        // lowerToBottom puts the wallpaper under the solid bg_rect too —
        // raise it back to sit directly above the background colour.
        if (server.background.node) |bg_node| {
            scene_buffer.node.placeAbove(bg_node);
        }
        server.overlay_tree.node.raiseToTop();
    }

    /// Create or destroy this output's transient boot-reveal overlay: a
    /// fullscreen tinted copy fading out above the permanent wallpaper.
    pub fn setupWallpaperReveal(self: *Output, server: *Server, tinted_buffer: ?*wlr.Buffer) void {
        if (self.wallpaper_reveal_buffer) |sb| {
            sb.node.destroy();
            self.wallpaper_reveal_buffer = null;
        }
        const buf = tinted_buffer orelse return;
        var box: wlr.Box = undefined;
        server.output_layout.getBox(self.wlr_output, &box);
        if (box.width <= 0 or box.height <= 0) return;
        const scene_buffer = server.scene.tree.createSceneBuffer(buf) catch return;
        scene_buffer.setDestSize(box.width, box.height);
        scene_buffer.node.setPosition(box.x, box.y);
        scene_buffer.setOpacity(1.0);
        // Sit directly above the permanent wallpaper, below everything else.
        if (self.wallpaper_scene_buffer) |wp| {
            scene_buffer.node.placeAbove(&wp.node);
        } else {
            scene_buffer.node.lowerToBottom();
        }
        server.overlay_tree.node.raiseToTop();
        self.wallpaper_reveal_buffer = scene_buffer;
    }

    pub fn deinit(self: *Output) void {
        self.frame.link.remove();
        self.destroy.link.remove();
        self.deck.deinit();
        if (self.wallpaper_reveal_buffer) |sb| {
            sb.node.destroy();
            self.wallpaper_reveal_buffer = null;
        }
        if (self.wallpaper_scene_buffer) |sb| {
            sb.node.destroy();
            self.wallpaper_scene_buffer = null;
        }
        // The landing pair's tree is a child of overlay_tree (destroyed with it),
        // but the pointers here must die with the output, not linger.
        if (self.landing_pair_tree) |tree| {
            tree.node.destroy();
            self.landing_pair_tree = null;
            self.landing_pair_buffer = null;
        }
        // Home/media/video slide surfaces die with the output (their scene
        // trees live in the output's render path). Playback itself lives in
        // kplayd (out of process) — nothing here can dangle decoded frames.
        while (!self.server.scene_mutex.tryLock()) std.atomic.spinLoopHint();
        defer self.server.scene_mutex.unlock();
        if (self.home_slide.tree) |tree| {
            tree.node.destroy();
            self.home_slide.tree = null;
            self.home_slide.card_buffer = null;
            self.home_slide.chrome_buffer = null;
        }
        if (self.signin_slide.tree) |tree| {
            tree.node.destroy();
            self.signin_slide.tree = null;
            self.signin_slide.card_buffer = null;
        }
    }

    fn handleFrame(listener: *wl.Listener(*wlr.Output), wlr_output: *wlr.Output) void {
        const self: *Output = @fieldParentPtr("frame", listener);
        _ = wlr_output;
        // SCENE LOCK: hold for the whole frame — slide buffers and
        // scene_output.commit walk the graph the IPC thread can mutate.
        while (!self.server.scene_mutex.tryLock()) std.atomic.spinLoopHint();
        defer self.server.scene_mutex.unlock();
        const now_us = animation.nowUs();
        self.server.ft_rendered += 1;
        self.ft_rendered += 1;
        if (now_us -| self.server.ft_last_log_us >= 1_000_000) {
            self.server.ft_last_log_us = now_us;
            std.log.info("KidulWM: FRAMETRACE rendered={d} layout={d} scale={d} reveal={d} notify={d} commit={d} ghostty={d} kplay={d} other={d}", .{
                self.server.ft_rendered,     self.server.ft_layout,         self.server.ft_scale,
                self.server.ft_reveal,       self.server.ft_notify,
                self.server.ft_commit,       self.server.ft_commit_ghostty, self.server.ft_commit_kplay,
                self.server.ft_commit_other,
            });
            var oit = self.server.outputs.iterator(.forward);
            while (oit.next()) |out| {
                std.log.info("KidulWM: FRAMETRACE-OUT {s} rendered={d}", .{ out.wlr_output.name, out.ft_rendered });
            }
        }
        var it = self.server.windows.iterator(.forward);
        while (it.next()) |window| {
            _ = window.tickAnimation(now_us);
        }
        self.server.tickWallpaperReveal(now_us);
        self.server.tickFullscreen(now_us);
        self.server.tickDim(now_us);

        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(linux.CLOCK.MONOTONIC, &ts);
        const ok = self.scene_output.commit(null);
        if (!ok) {
            std.log.warn("KidulWM: scene output commit failed, skipping frame done", .{});
            return;
        }
        self.scene_output.sendFrameDone(@ptrCast(&ts));
    }

    fn handleDestroy(listener: *wl.Listener(*wlr.Output), wlr_output: *wlr.Output) void {
        const self: *Output = @fieldParentPtr("destroy", listener);
        self.link.remove();
        self.deinit();
        self.server.allocator.destroy(self);
        _ = wlr_output;
    }
};

/// How a fullscreen exit ends (app-node.md §5): QUIT closes the stream, RETIRE
/// pauses at position and parks the session so a press resumes like nothing
/// happened. Declared before Server because Server holds one.
pub const VideoExitMode = enum { quit, retire };

pub const Server = struct {
    allocator: std.mem.Allocator,
    socket_path: []const u8,
    wl_server: *wl.Server,
    backend: *wlr.Backend,
    renderer: *wlr.Renderer,
    renderer_allocator: *wlr.Allocator,
    compositor: *wlr.Compositor,
    scene: *wlr.Scene,
    /// Layer-shell strata, bottom to top: background, bottom, top, overlay.
    /// Created before overlay_tree so the compositor chrome/peeks stay above
    /// every layer client (slurp draws beneath our widgets).
    layer_trees: [4]*wlr.SceneTree,
    overlay_tree: *wlr.SceneTree,
    output_layout: *wlr.OutputLayout,
    scene_output_layout: *wlr.SceneOutputLayout,
    output_arrangement: output_layout_config.OutputLayout,
    xdg_shell: *wlr.XdgShell,
    layer_shell: *wlr.LayerShellV1,
    output_manager: *wlr.OutputManagerV1,

    shm: *wlr.Shm,
    subcompositor: *wlr.Subcompositor,
    data_device_manager: *wlr.DataDeviceManager,
    /// ext-data-control-v1: lets klipd (a surface-less daemon) observe AND own
    /// the seat's clipboard/primary selection — the "single authority" seam
    /// (docs/law/klipboard.md). Supersedes the deprecated zwlr data-control.
    ext_data_control_manager: *wlr.ExtDataControlManagerV1,
    /// wp_primary_selection_v1: the PRIMARY (middle-click) protocol for foreign
    /// Wayland apps — klipd owns .primary the same way it owns .standard.
    primary_selection_manager: *wlr.PrimarySelectionDeviceManagerV1,
    viewporter: *wlr.Viewporter,
    screencopy_manager: *wlr.ScreencopyManagerV1,
    fractional_scale_manager: *wlr.FractionalScaleManagerV1,

    seat: *wlr.Seat,
    cursor: *wlr.Cursor,
    xcursor_manager: *wlr.XcursorManager,
    input_manager: *InputManager,
    pointer: PointerManager,
    keyboard: KeyboardManager,
    cursor_x: f64,
    cursor_y: f64,

    ipc_server: ipc.control.Server,
    /// klip.sock client fd — the compositor's relay line to klipd (v0.4):
    /// forwards `seat-set <slot> <app_id>` so klipd can tag a foreign copy with
    /// its real app_id. -1 = not connected (klipd is kushd-cued, starts after
    /// us; reconnects lazily on the next relay).
    klip_fd: linux.fd_t = -1,
    /// KUSHD ROUTE (settings.md step 3): the Sign In slide's client line to
    /// kushd's cue socket. When the key prompt ("waiting for tap") is entered,
    /// kidulwm writes "homes-gate" and reads the proof verdict kushd relays back
    /// on the same connection. The slide never owns the gate — it only cues the
    /// usher and renders the verdict. gate_fd < 0 = not cued.
    gate_fd: linux.fd_t = -1,
    gate_source: ?*wl.EventSource = null,
    gate_buf: [256]u8 = undefined,
    gate_buf_len: usize = 0,
    gate_output: ?*Output = null,
    /// Entry-slide freeze (re-seat slice 3): true while the Sign In key prompt is
    /// up and the data tentacles are SIGSTOPped by kushd. Transition-gated so
    /// re-entering the prompt doesn't spam the cue socket.
    tentacles_frozen: bool = false,
    /// Entry-slide state (privacy guard): true once ANY user has proved in
    /// (a TRUSTED role=<r> verdict landed). Monotonic within a boot — no
    /// sign-out / park this slice, so once personal data has appeared, every
    /// later freeze blurs/frosts. The flag comes from the crypto-gated gate
    /// verdict on kidulwm's OWN connection (unspoofable), NOT a kushd-pushed
    /// or client-cueable verb (the cue socket is 0666, not a trust boundary).
    seat_signed_in: bool = false,
    /// Guards the wlroots scene graph against cross-thread mutation.
    /// (Phase 0 retires the IPC thread, so this is now uncontended on the
    /// main loop — kept as a no-op guard pending a dedicated removal card.)
    /// Held per-frame; scene touch that could cross threads waits ≤ 1 vsync.
    scene_mutex: std.atomic.Mutex = .unlocked,

    state: State,
    theme: style.Style,
    theme_runtime: Theme,
    deck_split: slidedeck.Split,
    deck_orientation: slidedeck.Orientation,
    windows: wl.list.Head(Window, .link),
    layer_surfaces: wl.list.Head(LayerSurface, .link),

    deck: slidedeck.SlideDeck,
    layout_pipe: [2]c_int,
    layout_source: *wl.EventSource,
    layout_requested: std.atomic.Value(bool),

    focused_window: ?*Window,
    keybinds: keybinds.Keybinds,
    focused_window_id: u32 = 0,
    focused_output: ?*Output = null,
    /// Set while warping the cursor to follow focus, so the resulting motion
    /// event does not retrigger focus-follows-cursor (the two halves of
    /// "follow the leader" must not chase each other).
    suppress_focus_follow: bool = false,
    last_focused_slide_id: u32 = 0,
    current_transition_kind: animation.AnimationKind = .snap,
    next_window_id: u32 = 1,

    /// Phase 2 step 2 (verdict 45): frame-source diagnostic counters. Single-
    /// threaded main loop, so plain u64 (no atomics). ft_rendered counts
    /// handleFrame invocations; each ft_* site counts scheduleFrame arms;
    /// FRAMETRACE logs once per second from handleFrame so the per-source rate
    /// names whoever schedules frames at idle.
    ft_rendered: u64 = 0,
    ft_layout: u64 = 0,
    ft_scale: u64 = 0,
    ft_reveal: u64 = 0,
    /// The face's clock: ONE 100ms wl timer, armed only while the AI pill is the
    /// focused pill. Never a per-frame re-arm, never a permanent tick — the eyes
    /// must cost nothing when the bar is closed or the focus is elsewhere.
    eye_timer: ?*wl.EventSource = null,
    /// The peek glide's clock: 16ms, armed ONLY while the content is travelling
    /// between apps (PEEK_GLIDE_MS), and it falls silent by itself when it
    /// lands. Same law as the eye timer — never a permanent tick.
    peek_glide_timer: ?*wl.EventSource = null,
    ft_eyes: u64 = 0,
    ft_notify: u64 = 0,
    ft_commit: u64 = 0,
    ft_commit_ghostty: u64 = 0,
    ft_commit_kplay: u64 = 0,
    ft_commit_other: u64 = 0,
    ft_last_log_us: u64 = 0,

    /// Minimal notification feed (stage 2 demolition): replaces the dead
    /// overlay tray's NotificationWidget. Rendered by the home slide's
    /// NOTIFICATIONS CFC section.
    notifications: tray_slide_mod.NotificationStore = .{},
    /// The media PLAYER's home (Barticus law 2026-09-15): Server owns the
    /// MediaWidget. CARD 2b slice 4: playback itself is out of process in
    /// kplayd; this widget is the card UI + the now-playing MIRROR (cached
    /// metadata set on kplay open, cleared on close).
    media_player: media_mod.MediaWidget,
    // Overview lens: virtual cursor (recency position among unparked minis).
    // The ring node lives per-output (Output.overview_ring) — the lens is
    // per-output by ruling.
    overview_cursor: usize = 0,
    input_device_counts: InputDeviceCounts,
    backend_started: bool = false,
    /// A5 boot ladder latch: the media PLAYER slide is spawned once, on the
    /// first output to land.
    boot_player_spawned: bool = false,
    /// Boot-target setting (boot-state.md LOCKED 2026-10-19): WHICH app the
    /// system seats as PRIMARY on cold boot. Read from boot.toml; `tv` maps
    /// to the in-process media player ladder below; the rest are post-#24.
    boot: boot_config.BootConfig,
    /// FULLSCREEN-IS-A-MODE (fullscreen.md): true while a video plays
    /// fullscreen over its card. The card stays a normal focused slide; the
    /// deck does NOT move; kplayd's surface is pinned edge-to-edge over this
    /// output; a black curtain fades the deck in/out. One per session.
    video_fullscreen: bool = false,
    /// Output owning the fullscreen video (the card's row). Null while off.
    video_fullscreen_output: ?*Output = null,
    /// RETIRE ≠ QUIT (app-node.md §5, fullscreen.md §3). A retired video is
    /// PAUSED and its kplayd session PARKED: daemon alive, position kept, the
    /// surface node disabled. Re-entering fullscreen resumes from that position
    /// — never autoplays; the press that re-enters IS the play press.
    video_parked: bool = false,
    /// Is the parked/playing stream a LIVE rail? fullscreen.md §3: "Live TV
    /// retire drops the stream; resume re-tunes (there is no 'pause' on a live
    /// rail)". Set by kplayOpenLive, cleared by kplayOpen and videoTeardown, so
    /// videoPark can DROP a live rail instead of pretending to pause it.
    /// 2026-12-01 boot 23: parking a live rail disabled the surface while the
    /// channel kept playing audio — "when i turned off the TV the sound kept
    /// playing". A live rail has no pause to give.
    video_is_live: bool = false,
    /// How the fade-out in flight will end: .quit closes the stream, .retire
    /// parks it paused. Set by videoFullscreenExit/Retire, consumed by tick.
    video_exit_mode: VideoExitMode = .quit,
    /// Deferred fullscreen-enter. handleRequest runs INSIDE control.zig's
    /// readClient parse loop (a main-loop fd-source callback). Entering
    /// fullscreen -> videoHostSpawn -> InternalClient.create ->
    /// pumpRoundtrip -> event_loop.dispatch(1) RE-ENTERS the loop, re-firing
    /// the control-socket fd source and corrupting readClient's in-flight
    /// buffer. So the enter is deferred to handleLayoutEventFd (the layout
    /// pipe), the one fd-source that is already the proven-safe re-entry point.
    pending_video_spawn: ?*Output = null,
    /// Black fade curtain: a fullscreen 1x1 black scene buffer, opacity-ramped
    /// only (Fade-only law — GPU-free, one float on the node). Created on
    /// fullscreen enter, destroyed at rest. Sits above the deck + peeks, below
    /// kplayd (z: deck < overlay_tree < curtain < kplay_window).
    curtain_buffer: ?*wlr.SceneBuffer = null,
    /// Curtain fade state machine. ~180ms per phase, smoothstepped, driven
    /// per-frame like the wallpaper reveal (tickFullscreen).
    curtain_anim: struct {
        phase: FullscreenPhase = .idle,
        start_us: u64 = 0,
    } = .{},
    /// Entry-slide dim (re-seat slice 3): a fullscreen 1x1 translucent-black
    /// scene buffer, opacity-ramped (Fade-only law) — the "house lights down"
    /// over the frozen deck. Created on freeze, destroyed at rest. Sits above
    /// deck + peeks, below the Sign In prompt (z: deck < overlay_tree < dim <
    /// homes). Same recipe as curtain_buffer, but partial-alpha so the frozen
    /// frame stays visible through it.
    dim_buffer: ?*wlr.SceneBuffer = null,
    dim_phase: DimPhase = .off,
    dim_start_us: u64 = 0,
    dim_output: ?*Output = null,
    /// The home widget stack's timer (network poll + weather column refresh on
    /// the minute).
    widget_timer: ?*wl.EventSource = null,
    /// THE WEATHER LOADER'S TICK — the pair is a STATIC re-render on the minute, so
    /// the wait's three-frame walk needs a cadence of its own. Armed only while the
    /// column is waiting and disarmed by its own tick the moment a reading lands, so
    /// a Granny with numbers costs zero frames. (Same self-silencing shape as the
    /// eye timer.)
    weather_load_timer: ?*wl.EventSource = null,
    /// THE BEACON'S OWN TICK (2026-12-02, boot 31: "the weather beat the beacon"). The
    /// network scan was called from the MINUTE tick, so a link that came up at ~7 s and a
    /// reading that landed at ~22 s left the beacon showing its pre-boot state until the
    /// next minute boundary — the weather's own 2 s loader tick simply overtook it. The
    /// beacon is a CONNECTED DISPLAY: this tick polls on the widget's own 2 s gate and
    /// repaints ONLY when the link actually changed, so a settled link costs no frames.
    net_timer: ?*wl.EventSource = null,
    /// The breath's cadence witness — one line per wait, so the next boot says whether
    /// the tick interval or a slow paint was what the eye saw as a stutter.
    breath_frames: u32 = 0,
    breath_last_ms: u64 = 0,
    breath_max_gap_ms: u64 = 0,
    breath_max_paint_ms: u64 = 0,
    /// Shared home widget state (live network status, the beacon strip's
    /// producer). Initialized at server init — never lazily.
    home_widgets: home_widgets_mod.Widgets = undefined,
    /// THE WEATHER COLUMN's state — the left kwidget's cache reader. Held here so the
    /// pair reads a producer that outlives the peeks (retired 2026-12-01): the
    /// weather column did not go with them.
    kw_weather: kwidget_weather.Column = undefined,
    chrome_style_generation: u32,

    /// Last N pressed key events for the bobPI/debug probe. Lock-free enough:
    /// written on the main thread only, read by the IPC thread via memcpy.
    key_ring: [32]KeyRingEntry = @splat(.{}),
    key_ring_pos: usize = 0,
    key_events_seen: u64 = 0,

    decoration_manager: *wlr.XdgDecorationManagerV1,

    /// xdg-foreign (CARD 2b, kplay attack): the media slide exports its
    /// surface, kplayd imports the handle and parents its video surface.
    /// Registry first, then the v2 globals (exporter + importer).
    xdg_foreign_registry: *wlr.XdgForeignRegistry,
    xdg_foreign_v2: *wlr.XdgForeignV2,

    /// CARD 2b slice 1: the compositor's own Wayland client for slide-host
    /// surfaces (one host xdg_toplevel per fullscreen video session). Created
    /// lazily on first fullscreen enter; null until then.
    internal_client: ?*@import("ipc/internal_client.zig").InternalClient = null,

    /// CARD 2b slice 3: kplayd's video toplevel (app_id "com.kidulworks.kplay"),
    /// tracked server-side OUTSIDE the deck/windows list — no deck slide,
    /// no chrome, no focus. Its scene tree is pinned edge-to-edge over the
    /// fullscreen output (placeKplayWindow). Null while kplayd has no
    /// video surface up.
    kplay_window: ?*Window = null,

    new_output: wl.Listener(*wlr.Output),
    new_toplevel_decoration: wl.Listener(*wlr.XdgToplevelDecorationV1),
    backend_destroy: wl.Listener(*wlr.Backend),
    new_xdg_toplevel: wl.Listener(*wlr.XdgToplevel),
    new_layer_surface: wl.Listener(*wlr.LayerSurfaceV1),
    output_layout_change: wl.Listener(*wlr.OutputLayout),
    /// Clipboard authority seam (klipboard.md): honor a client's selection
    /// request (standard wl_data_device AND ext-data-control both arrive here)
    /// by calling wlr_seat_set_selection — without this the standard clipboard
    /// and klipd's data-control ownership both no-op.
    request_set_selection: wl.Listener(*wlr.Seat.event.RequestSetSelection),
    request_set_primary_selection: wl.Listener(*wlr.Seat.event.RequestSetPrimarySelection),

    background: struct {
        node: ?*wlr.SceneNode,
        color: [4]f32,
        rect: ?*wlr.SceneRect,
        image_buffer: ?*wlr.Buffer,
        image_scene_buffer: ?*wlr.SceneBuffer,
    },
    /// Async wallpaper pipeline (2026-09-05): the PNG decodes on a worker
    /// thread so boot paints widgets instantly on the theme-colour rect;
    /// the worker signals wallpaper_pipe and the main thread builds the
    /// DataBuffer + per-output nodes in handleWallpaperEventFd, then runs
    /// a ~2.2s palette-locked reveal animation chosen at random per boot.
    wallpaper_pipe: [2]c_int,
    wallpaper_source: ?*wl.EventSource,
    wallpaper_thread: ?std.Thread,
    /// Worker->main handoff. Written ONLY by the worker before the pipe
    /// byte; read ONLY by the main thread after reading the pipe byte.
    wallpaper_result: ?WallpaperResult,
    /// Transient tinted-copy buffer for the boot reveal overlay. Owned by
    /// the server, dropped when the fade completes (or on wallpaper
    /// reload/deinit). The permanent wallpaper buffer holds MASTER pixels
    /// from the start and is never touched by the animation.
    wallpaper_reveal_wlr_buffer: ?*wlr.Buffer = null,
    wallpaper_anim: struct {
        active: bool,
        start_us: u64,
        effect: WallpaperEffect,
        progress: f64,
    },
    outputs: wl.list.Head(Output, .link),
    /// Screens-off state (anti-burn blanking). While true, every output is
    /// committed disabled; any key press or another screen_off press wakes.
    screens_off: bool = false,
    /// smartLock (2026-09-17): idle-blank machinery. last_input_us is
    /// stamped on every key/button/motion/axis; a minute-tick timer fires
    /// screensOffSet(true) when idle >= keybinds.blank.timeout_s and
    /// playbackInhibitsBlank() is false.
    last_input_us: u64 = 0,
    blank_timer: ?*wl.EventSource = null,
    /// gracePeriod (2026-09-19): MONOTONIC-µs deadline while input is
    /// swallowed after a fade-into-existence (wake). Blind input — a
    /// password typed at a black screen, an accidental two-key mash, a
    /// blind click — is discarded, never forwarded to the focused slide.
    /// 0 = not in grace. Checked by keyboard.zig handleKey and every
    /// pointer.zig handler.
    input_grace_until_us: u64 = 0,
    /// Session master volume (2026-09-17): 0.0-1.0. Compositor-owned —
    /// ksound owns per-stream policy/floor, we own the user-facing knob.
    /// Applied via pactl set-sink-input-volume @DEFAULT_SINK@ per press
    /// (same pactl pattern ksound's real_backend uses for unmute/100%).
    master_volume: f32 = 1.0,
    master_muted: bool = false,

    /// Catcher for dropped outputs. Every early-return error path in
    /// handleNewOutput records (name, stage, err) here instead of vanishing
    /// into the log scroll. Surfaced in writeBootCheck so a black screen is
    /// one file-read away from its cause. Fixed-size: drops beyond the cap
    /// still hit the log, just not the record.
    output_drops: [8]OutputDrop = undefined,
    output_drop_count: usize = 0,

    pub const DropStage = enum { init_render, commit_state, layout_add, scene_output, alloc };

    pub const OutputDrop = struct {
        name: [64]u8 = undefined,
        name_len: usize = 0,
        stage: DropStage = .alloc,
        err: ?anyerror = null,
    };

    fn recordOutputDrop(self: *Server, wlr_output: *wlr.Output, stage: DropStage, err: ?anyerror) void {
        if (self.output_drop_count >= self.output_drops.len) return;
        const rec = &self.output_drops[self.output_drop_count];
        const name_span = std.mem.span(wlr_output.name);
        const n = @min(name_span.len, rec.name.len);
        @memcpy(rec.name[0..n], name_span[0..n]);
        rec.name_len = n;
        rec.stage = stage;
        rec.err = err;
        self.output_drop_count += 1;
        std.log.err("KidulWM: OUTPUT DROPPED {s} stage={s} err={?}", .{ name_span, @tagName(stage), err });
    }

    fn getWindowsResponse(self: *Server) ipc.message.Response {
        var list = std.ArrayList(ipc.message.WindowInfo).initCapacity(self.allocator, 16) catch return .{ .ok = true, .windows = &[_]ipc.message.WindowInfo{} };
        defer list.deinit(self.allocator);
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            const info = ipc.message.WindowInfo{
                .window_id = window.id,
                .app_id = if (window.app_id.len > 0) self.allocator.dupe(u8, window.app_id.buf[0..window.app_id.len]) catch null else null,
                .title = if (window.title.len > 0) self.allocator.dupe(u8, window.title.buf[0..window.title.len]) catch null else null,
                .mapped = window.toplevel.base.surface.mapped,
            };
            list.append(self.allocator, info) catch continue;
        }
        return .{ .ok = true, .windows = list.toOwnedSlice(self.allocator) catch &[_]ipc.message.WindowInfo{} };
    }

    fn handleRequest(self: *Server, req: ipc.message.Request) ipc.message.Response {
        switch (req) {
            .quit => self.requestQuit(),
            .get_layout => return self.getLayoutResponse(),
            .at_home => |p| {
                // FLOW LEAVE (docs/law/flow-leave.md): the app declares where it is,
                // the composer owns the verb. Matched by app_id — never "whoever is
                // focused" — so an unfocused app updating its own state cannot move
                // someone else's bit.
                var n: usize = 0;
                var it = self.windows.iterator(.forward);
                while (it.next()) |win| {
                    const raw = win.toplevel.app_id orelse continue;
                    if (!std.mem.eql(u8, std.mem.sliceTo(raw, 0), p.app_id)) continue;
                    win.at_home = p.value;
                    win.home_depth = if (p.value) p.depth else 0;
                    n += 1;
                }
                std.log.info("KidulWM: at_home {s} <- {s} depth {d} ({d} window(s))", .{
                    p.app_id, if (p.value) "true" else "false", p.depth, n,
                });
                if (n == 0) return .{ .ok = false, .message = "no window with that app_id" };
                return .{ .ok = true };
            },
            .set_focus => |p| {
                self.focusWindowByIndex(p.window_id);
                return .{ .ok = true };
            },
            .focus_next => {
                self.focusNext();
                return .{ .ok = true };
            },
            .focus_prev => {
                self.focusPrev();
                return .{ .ok = true };
            },
            .set_theme => |p| {
                std.log.info("theme update: {s} = {s}", .{ p.key, p.value });
                self.applyTheme(p.key, p.value);
                // Mirror per-key changes into the runtime theme container so
                // TrayCard and other future widgets see them too.
                self.theme_runtime.style = self.theme;
                self.theme_runtime.bumpGeneration();
                return .{ .ok = true, .message = "theme updated" };
            },
            .reload_theme => {
                self.theme_runtime.reload(self.allocator) catch |err| {
                    std.log.err("theme reload failed: {}", .{err});
                    return .{ .ok = false, .message = "reload failed" };
                };
                self.theme = self.theme_runtime.style;
                applyTitleBarEnvironment(self.theme.show_title_bars);
                self.background.color = self.theme.color_background.toF32();
                if (self.background.image_scene_buffer == null) {
                    if (self.background.rect) |rect| {
                        rect.setColor(&self.background.color);
                    }
                }
                self.chrome_style_generation +%= 1;
                self.requestLayout();
                return .{ .ok = true, .message = "theme reloaded" };
            },
            .tray_toggle => {
                // Remote/IPC target (A6): same as the keybind — focus the
                // home slide if this row has one, else spawn one at index 0.
                self.homeSlideFocusOrSpawn();
                return .{ .ok = true };
            },
            .arrange_outputs => {
                // Re-read the declared arrangement (outputs.toml) and re-place
                // every output. Fixes a live mirrored session without restart.
                // VALIDATE FIRST: a broken config must never touch live state.
                var v = output_layout_config.validate(self.allocator);
                if (!v.ok()) {
                    const msg = v.problems.items[0];
                    self.notificationAdd("WM reset blocked", msg, "kidulwm", "high", null, null);
                    return .{ .ok = false, .message = msg };
                }
                self.arrangeOutputsLive();
                return .{ .ok = true, .message = "outputs re-arranged" };
            },
            .kadence => |p| {
                return self.setStageKadence(p.output, p.width, p.height, p.refresh_mhz, p.scale);
            },
            .media_card_toggle => {
                // C2 R2 (2026-11-26): media card = the kmedia CLIENT (an .app
                // slide). R1 landed the client's per-category wiring (TV +
                // music live, not presentation-only), un-reverting 46d3cd5.
                self.mediaCardToggle();
                return .{ .ok = true };
            },
            .media_play => |p| {
                // CARD 2b slice 4: playback = kplay.sock verbs only. The
                // compositor never decodes a frame; kplayd owns the player.
                self.kplayCloseAny(); // one player, one truth
                self.kplayOpen(p.path);
                // FULLSCREEN IS A MODE (fullscreen.md): non-music playback
                // enters fullscreen mode on the media card's output. The card
                // never moves; a curtain fades it out and the video fades in.
                if (!isMusicPath(p.path)) {
                    var oit = self.outputs.iterator(.forward);
                    while (oit.next()) |o| {
                        if (o.deck.findKind(.media_player) != null and o.media_slide.isOpen()) {
                            // DEFER to handleLayoutEventFd (main loop, layout
                            // pipe). Entering fullscreen spawns the host surface
                            // + pumps the event loop, which must not re-enter
                            // readClient's parse loop (buffer corruption). The
                            // deferral is about RE-ENTRANCY, not thread safety.
                            self.pending_video_spawn = o;
                            self.requestLayout();
                            break;
                        }
                    }
                }
                return .{ .ok = true, .message = "media play requested" };
            },
            .media_toggle => {
                self.kplayTogglePause();
                return .{ .ok = true };
            },
            .media_next => {
                return .{ .ok = true };
            },
            .media_prev => {
                return .{ .ok = true };
            },
            .media_seek => |p| {
                self.kplaySeekRel(p.seconds);
                return .{ .ok = true };
            },
            .notification_test => |p| {
                self.notificationAdd(p.title, p.body, p.source_id, p.priority, p.action_id, p.display_mode);
                return .{ .ok = true, .message = "notification added" };
            },
            .notification_clear => {
                self.notifications.clear();
                return .{ .ok = true, .message = "notifications cleared" };
            },
            .kfiles_navigate => |p| {
                // Write navigation target to a file kfiles polls. This avoids
                // adding a server socket inside the standalone client.
                const f = c.fopen("/tmp/kfiles-navigate", "w");
                if (f == null) {
                    return .{ .ok = false, .message = "failed to create navigate file" };
                }
                defer _ = c.fclose(f.?);
                _ = c.fprintf(f.?, "%s\n", p.path.ptr);
                return .{ .ok = true, .message = "navigate queued" };
            },
            .get_windows => return self.getWindowsResponse(),
            .debug_status => return self.getDebugStatusResponse(),
            .scene_dump => return self.getSceneDumpResponse(),
            else => return self.handleStateRequest(req),
        }
        return self.handleStateRequest(req);
    }

    pub const State = struct {
        gap: u32 = style.layout.gap,
    };

    /// Convert IPC split ratios + orientation into a Deck Split.  The deck owns
    /// the authoritative split state so all placement math stays in one place.
    fn splitFromRequest(self: *const Server, left_peek: f32, focus: f32, right_peek: f32) slidedeck.Split {
        _ = self;
        return .{ .left_peek = left_peek, .focus = focus, .right_peek = right_peek };
    }

    fn handleStateRequest(self: *Server, req: ipc.message.Request) ipc.message.Response {
        switch (req) {
            .ping => return .{ .ok = true, .message = "pong" },
            .get_layout => return self.getLayoutResponse(),
            .at_home => |p| {
                // One implementation only: the state path delegates to
                // handleRequest so the verb cannot fork (flow-leave.md).
                return self.handleRequest(.{ .at_home = p });
            },
            .set_gap => |p| {
                self.state.gap = p.gap;
            },
            .set_split => |p| {
                self.deck_split = self.splitFromRequest(p.left_peek, p.focus, p.right_peek);
            },
            .split_left => self.deck_split = self.splitFromRequest(
                style.layout.horizontal_split.left_peek,
                style.layout.horizontal_split.focus,
                style.layout.horizontal_split.right_peek,
            ),
            .split_right => self.deck_split = self.splitFromRequest(
                style.layout.horizontal_split.right_peek,
                style.layout.horizontal_split.focus,
                style.layout.horizontal_split.left_peek,
            ),
            .split_top => {
                self.deck_split = self.splitFromRequest(
                    style.layout.vertical_top_split.left_peek,
                    style.layout.vertical_top_split.focus,
                    style.layout.vertical_top_split.right_peek,
                );
                self.deck_orientation = .vertical;
            },
            .split_bottom => {
                self.deck_split = self.splitFromRequest(
                    style.layout.vertical_bottom_split.left_peek,
                    style.layout.vertical_bottom_split.focus,
                    style.layout.vertical_bottom_split.right_peek,
                );
                self.deck_orientation = .vertical;
            },
            .set_focus => {}, // handled at handleRequest level
            .focus_next => self.currentDeck().focusNext(),
            .focus_prev => self.currentDeck().focusPrev(),
            .subscribe => return .{ .ok = true, .message = "subscription registered" },
            .set_theme, .reload_theme, .arrange_outputs, .kadence, .tray_toggle, .media_card_toggle, .media_play, .media_toggle, .media_next, .media_prev, .media_seek, .notification_test, .notification_clear, .kfiles_navigate, .get_windows, .debug_status, .scene_dump, .quit => {},
        }
        self.requestLayout();
        return .{ .ok = true };
    }

    pub fn init(allocator: std.mem.Allocator, force_pixman: bool) !*Server {
        const server = try allocator.create(Server);
        errdefer allocator.destroy(server);

        const wl_server = try wl.Server.create();
        errdefer wl_server.destroy();

        const event_loop = wl_server.getEventLoop();

        // wlroots' wlr_backend_autocreate selects the nested Wayland backend when
        // WAYLAND_DISPLAY is set. kushd sets it session-wide (so kmedia/kplayd
        // children inherit it), but we are the compositor — the display we'd
        // connect to is the one we're about to create. Unset it so autocreate
        // picks DRM; start() re-sets it once the socket exists (server.zig:1140).
        _ = unsetenv("WAYLAND_DISPLAY");

        const backend = wlr.Backend.autocreate(event_loop, null) catch |err| {
            std.log.warn("wlroots backend autocreate failed ({}); falling back to headless skeleton", .{err});
            return error.BackendCreateFailed;
        };
        errdefer backend.destroy();

        const output_layout = try wlr.OutputLayout.create(wl_server);
        errdefer output_layout.destroy();

        const renderer = if (force_pixman)
            wlr_pixman_renderer_create() orelse return error.RendererCreateFailed
        else
            try wlr.Renderer.autocreate(backend);
        try renderer.initServer(wl_server);
        std.log.info("KidulWM: renderer pixman={} gles2={}", .{ renderer.isPixman(), renderer.isGles2() });

        const renderer_allocator = try wlr.Allocator.autocreate(backend, renderer);

        const output_manager = try wlr.OutputManagerV1.create(wl_server);
        // xdg-output: grim/slurp/wlr-randr and every screencopy client read
        // output names/logical boxes from zxdg_output_manager_v1. Without it
        // grim guessed a 0x0 layout and captured nothing (2026-09-16).
        // Auto-tracks the output layout; no per-output wiring needed.
        _ = try wlr.XdgOutputManagerV1.create(wl_server, output_layout);
        const compositor = try wlr.Compositor.create(wl_server, 6, renderer);
        const scene = try wlr.Scene.create();
        // zwlr_gamma_control_v1: night-light / colour-temperature clients
        // (gammastep, wlsunset, noctalia nightlight) submit per-output gamma
        // LUTs; the scene graph owns set_gamma and applies the LUT at commit.
        const gamma_control_manager = try wlr.GammaControlManagerV1.create(wl_server);
        scene.setGammaControlManagerV1(gamma_control_manager);
        const scene_output_layout = try scene.attachOutputLayout(output_layout);
        const xdg_shell = try wlr.XdgShell.create(wl_server, 6);
        // zwlr_layer_shell_v1 (version 5): slurp and any future layer
        // client. Scene-backed; surfaces live in the scene's own strata
        // below the compositor overlay_tree.
        const layer_shell = try wlr.LayerShellV1.create(wl_server, 5);
        const shm = try wlr.Shm.createWithRenderer(wl_server, 1, renderer);
        const subcompositor = try wlr.Subcompositor.create(wl_server);
        const data_device_manager = try wlr.DataDeviceManager.create(wl_server);
        // klipboard authority seam (klipboard.md): expose ext-data-control-v1
        // (version 1) so klipd can observe/own the selection without a surface,
        // and wp_primary_selection_v1 so foreign apps get the PRIMARY gem. The
        // deprecated zwlr_data_control_manager_v1 is deliberately NOT created.
        const ext_data_control_manager = try wlr.ExtDataControlManagerV1.create(wl_server, 1);
        const primary_selection_manager = try wlr.PrimarySelectionDeviceManagerV1.create(wl_server);
        const viewporter = try wlr.Viewporter.create(wl_server);
        const screencopy_manager = try wlr.ScreencopyManagerV1.create(wl_server);
        const fractional_scale_manager = try wlr.FractionalScaleManagerV1.create(wl_server, 1);
        const decoration_manager = try wlr.XdgDecorationManagerV1.create(wl_server);
        // xdg-foreign v2 (CARD 2b): registry shared by both globals.
        const xdg_foreign_registry = try wlr.XdgForeignRegistry.create(wl_server);
        const xdg_foreign_v2 = try wlr.XdgForeignV2.create(wl_server, xdg_foreign_registry);

        const seat = try wlr.Seat.create(wl_server, "seat0");
        seat.setCapabilities(.{ .pointer = true, .keyboard = true });

        const cursor = try wlr.Cursor.create();
        cursor.attachOutputLayout(output_layout);

        const xcursor_manager = try wlr.XcursorManager.create(null, 24);
        try xcursor_manager.load(1);
        cursor.setXcursor(xcursor_manager, "left_ptr");

        server.* = Server{
            .allocator = allocator,
            .socket_path = &.{},
            .wl_server = wl_server,
            .backend = backend,
            .renderer = renderer,
            .renderer_allocator = renderer_allocator,
            .compositor = compositor,
            .scene = scene,
            .output_layout = output_layout,
            .scene_output_layout = scene_output_layout,
            .output_arrangement = output_layout_config.load(allocator),
            .boot = boot_config.load(allocator),
            .xdg_shell = xdg_shell,
            .layer_shell = layer_shell,
            .output_manager = output_manager,
            .shm = shm,
            .subcompositor = subcompositor,
            .data_device_manager = data_device_manager,
            .ext_data_control_manager = ext_data_control_manager,
            .primary_selection_manager = primary_selection_manager,
            .viewporter = viewporter,
            .screencopy_manager = screencopy_manager,
            .fractional_scale_manager = fractional_scale_manager,
            .decoration_manager = decoration_manager,
            .xdg_foreign_registry = xdg_foreign_registry,
            .xdg_foreign_v2 = xdg_foreign_v2,
            .seat = seat,
            .cursor = cursor,
            .xcursor_manager = xcursor_manager,
            .input_manager = undefined,
            .pointer = undefined,
            .keyboard = undefined,
            .cursor_x = 0,
            .cursor_y = 0,
            .input_device_counts = .{},
            .layer_trees = undefined,
            .focused_window = null,
            .ipc_server = undefined,
            .state = .{},
            .theme = style.default(),
            .theme_runtime = Theme.initDefaults(),
            .deck_split = .{
                .left_peek = style.layout.horizontal_split.left_peek,
                .focus = style.layout.horizontal_split.focus,
                .right_peek = style.layout.horizontal_split.right_peek,
            },
            .deck_orientation = .horizontal,
            .windows = undefined,
            .layer_surfaces = undefined,
            .layout_requested = std.atomic.Value(bool).init(false),
            .keybinds = keybinds.Keybinds.load(allocator),
            .deck = slidedeck.SlideDeck.init(allocator),
            .layout_pipe = undefined,
            .layout_source = undefined,
            .new_output = undefined,
            .new_toplevel_decoration = undefined,
            .backend_destroy = undefined,
            .new_xdg_toplevel = undefined,
            .new_layer_surface = undefined,
            .output_layout_change = undefined,
            .request_set_selection = undefined,
            .request_set_primary_selection = undefined,
            .background = .{
                .node = null,
                .rect = null,
                .color = style.default_style.color_background.toF32(),
                .image_buffer = null,
                .image_scene_buffer = null,
            },
            .wallpaper_pipe = undefined,
            .wallpaper_source = null,
            .wallpaper_thread = null,
            .wallpaper_result = null,
            .wallpaper_anim = .{ .active = false, .start_us = 0, .effect = .fade, .progress = 0 },
            .overlay_tree = undefined,
            .outputs = undefined,
            .chrome_style_generation = 0,
            .media_player = undefined,
        };

        server.outputs.init();

        // Load the runtime theme once at startup.  If no theme file exists we
        // keep the built-in defaults; if one exists but is malformed we warn
        // and continue with defaults.
        server.theme_runtime.reload(allocator) catch |err| {
            std.log.warn("KidulWM: failed to load theme at startup ({}), using defaults", .{err});
        };
        server.theme = server.theme_runtime.style;
        applyTitleBarEnvironment(server.theme.show_title_bars);
        server.background.color = server.theme.color_background.toF32();

        var li: usize = 0;
        while (li < 4) : (li += 1) {
            server.layer_trees[li] = try server.scene.tree.createSceneTree();
        }
        // overlay_tree created AFTER the layer strata: sibling creation order
        // is stacking order, so compositor chrome/peeks render above every
        // layer client (slurp's scrim sits under our widgets).
        const overlay_tree = try server.scene.tree.createSceneTree();
        server.overlay_tree = overlay_tree;

        server.media_player = media_mod.MediaWidget.init(server.allocator);

        // Home widgets: initialized at server init, never lazily — the pair
        // paints from the first frame on every output birth.
        server.home_widgets = home_widgets_mod.Widgets.init(server.allocator, &server.theme_runtime);
        server.home_widgets.update();
        server.kw_weather = kwidget_weather.Column.init(server.allocator);
        server.kw_weather.update();

        const bg_rect = try server.scene.tree.createSceneRect(1, 1, &server.background.color);
        server.background.rect = bg_rect;
        server.background.node = &bg_rect.node;
        // The background colour is the floor of the stack — pin it there so
        // later nodes (wallpaper, windows) never slip beneath it.
        bg_rect.node.lowerToBottom();

        // Wallpaper decodes on a worker thread (widgets-first boot law,
        // 2026-09-05): the theme-colour rect above paints immediately, the
        // PNG lands when ready and a random palette-locked reveal animation
        // runs. The pipe fd below is armed next to layout_pipe; the worker
        // thread is spawned there too (it needs the pipe write end).
        server.spawnWallpaperWorker(event_loop) catch |err| {
            std.log.warn("KidulWM: wallpaper worker unavailable ({}), keeping theme colour", .{err});
        };

        // Background/wallpaper nodes were created after the overlay tree, so
        // ensure it stays on top of the background for immediate visibility.
        server.overlay_tree.node.raiseToTop();

        server.pointer.init(server);
        server.keyboard.init(server);
        server.windows.init();
        server.layer_surfaces.init();
        server.input_manager = try server.allocator.create(InputManager);
        InputManager.init(server.input_manager, server);

        // Media library is now LAZY (MEGA ROACH C1): scanned on first
        // media-card open, never at boot. No prewarm thread here.

        server.new_output = wl.Listener(*wlr.Output).init(handleNewOutput);
        server.new_output.link.init();
        backend.events.new_output.add(&server.new_output);

        server.new_toplevel_decoration = wl.Listener(*wlr.XdgToplevelDecorationV1).init(handleNewToplevelDecoration);
        server.new_toplevel_decoration.link.init();
        decoration_manager.events.new_toplevel_decoration.add(&server.new_toplevel_decoration);

        server.backend_destroy = wl.Listener(*wlr.Backend).init(handleBackendDestroy);
        server.backend_destroy.link.init();
        backend.events.destroy.add(&server.backend_destroy);

        server.new_xdg_toplevel = wl.Listener(*wlr.XdgToplevel).init(handleNewXdgToplevel);
        server.new_xdg_toplevel.link.init();
        xdg_shell.events.new_toplevel.add(&server.new_xdg_toplevel);

        server.new_layer_surface = wl.Listener(*wlr.LayerSurfaceV1).init(handleNewLayerSurface);
        server.new_layer_surface.link.init();
        layer_shell.events.new_surface.add(&server.new_layer_surface);

        server.output_layout_change = wl.Listener(*wlr.OutputLayout).init(handleOutputLayoutChange);
        server.output_layout_change.link.init();
        output_layout.events.change.add(&server.output_layout_change);

        server.request_set_selection = wl.Listener(*wlr.Seat.event.RequestSetSelection).init(handleRequestSetSelection);
        server.request_set_selection.link.init();
        seat.events.request_set_selection.add(&server.request_set_selection);

        server.request_set_primary_selection = wl.Listener(*wlr.Seat.event.RequestSetPrimarySelection).init(handleRequestSetPrimarySelection);
        server.request_set_primary_selection.link.init();
        seat.events.request_set_primary_selection.add(&server.request_set_primary_selection);

        server.layout_pipe = blk: {
            var fds: [2]c_int = undefined;
            const rc = linux.pipe(&fds);
            if (rc != 0) return error.PipeCreateFailed;
            break :blk fds;
        };
        server.layout_source = try event_loop.addFd(*Server, server.layout_pipe[0], .{ .readable = true }, handleLayoutEventFd, server);

        // Widget timer: the pair's clock repaint on the minute, plus the
        // network/weather state polls (weather reads its cache internally,
        // network scans every 2s internally; the minute tick just pokes both).
        server.widget_timer = try event_loop.addTimer(*Server, handleWidgetTimer, server);
        try server.widget_timer.?.timerUpdate(msToNextMinute());

        // smartLock (2026-09-17): idle-blank poll timer. Fires on a 30 s
        // cadence (or the conf'd timeout, whichever is sooner); blanks when
        // idle >= blankscreen_timeout and playback doesn't inhibit.
        server.blank_timer = try event_loop.addTimer(*Server, Server.handleBlankTimer, server);
        server.noteInputActivity();

        // THE BEACON'S OWN 2 s TICK — armed for the session, because a link can drop at
        // any moment and the beacon is a connected display, not a minute ornament. It
        // paints only when the network generation moves, so a settled link is silent.
        server.net_timer = try event_loop.addTimer(*Server, handleNetTimer, server);
        server.net_timer.?.timerUpdate(NET_TICK_MS) catch {};

        // The column's init poll has already run, so if it missed, the boot's wait is
        // happening RIGHT NOW — arm the loader here, not on the first minute tick,
        // because the twenty seconds before the producer lands are the whole point.
        if (server.kw_weather.isWaiting()) server.weatherLoadArm();

        return server;
    }

    fn msToNextMinute() c_int {
        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(linux.CLOCK.REALTIME, &ts);
        const into_min: i64 = @mod(@as(i64, ts.sec), 60);
        return @intCast((60 - into_min) * 1000);
    }

    fn handleWidgetTimer(self: *Server) c_int {
        self.home_widgets.update();
        // The left kwidget's own poll (the reader rate-limits itself to a stat per
        // minute and a read per ten, so a minute tick is the cheap place for it).
        self.kw_weather.update();
        // One reading can end the wait and one absence can begin it: the loader's tick
        // follows the column in BOTH directions, and stops on its own when it has no
        // reason to run.
        if (self.kw_weather.isWaiting()) self.weatherLoadArm() else self.weatherLoadStop();
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            // The UserHome card carries the kwidget pair (users-home.md §7) and
            // the card is a STATIC re-render, so this minute tick is what makes
            // its clock tick. Marked dirty here; the one painter does the rest.
            if (output.user_home_slide.isOpen()) {
                output.user_home_slide.card_dirty = true;
                self.userHomeRefresh(output);
            }
            // KidulHome carries the SAME pair (kwidgets-toplayer.draft.md §8), so it
            // needs the same minute poke — the card is static, the clock is not.
            if (output.home_slide.isOpen()) {
                output.home_slide.card_dirty = true;
                self.homeSlidePaint(output);
            }
            // KidulHome's landing overlay carries the same pair, on the wallpaper
            // layer — same minute poke, same reason.
            if (output.landing_pair_buffer != null) {
                output.landing_pair_dirty = true;
                self.landingPairRefresh(output, output.deck.atKidulHome());
            }
            output.wlr_output.scheduleFrame();
        }
        self.widget_timer.?.timerUpdate(msToNextMinute()) catch {};
        return 0;
    }

    // ── THE WARNING'S BREATH — the moon's amber rim while the fetcher is late ──────
    // (2026-12-02: this replaced BOB'S BALLS. Barticus — "the moon border color in the
    // warning color is more our style, simple & obvious ... a breathing warning glow
    // around the moons border ... just to make it look like its working to find the info".)
    //
    // The pair is a static re-render on the minute tick, so a breath of 3.6 s (docs/law/breath.md) needs a tick
    // that is NOT the minute. This one is armed only while the weather column is waiting
    // (`kwidget_weather.Column.isWaiting`) and DISARMS ITSELF on the first tick after a
    // reading lands — the eye timer's shape, for the same reason: a tick that never stops
    // is how a desktop loses a core. With numbers on file the whole mechanism is one
    // `isWaiting()` check per minute and no frames at all.
    //
    // IT ALSO POLLS. The reader's gate was fifteen seconds and the only caller was the
    // MINUTE tick, so a reading that landed 1 s after a miss could sit unread for 59 s —
    // the "it took ages compared to the beacon" boot. The gate is now two seconds, and this
    // tick asks on the same cadence it repaints: the fastest CORRECT display, which is what
    // he asked for ("dont need instant").
    //
    // What it repaints is EXACTLY what the minute tick repaints, in the same order, so the
    // breath cannot invent a fourth surface or paint one the pair is not on.
    fn handleWeatherLoadTimer(server: *@This()) c_int {
        server.weatherLoadTick();
        return 0;
    }

    fn weatherLoadTick(self: *Server) void {
        const t0_ms = nowNs() / 1_000_000;
        // ASK FIRST, PAINT SECOND: the reading may have landed since the last frame, and
        // the state this tick paints must be the state it just asked about.
        self.kw_weather.update();
        const waiting = self.kw_weather.isWaiting();

        self.pairRepaintAll();
        self.breathWitness(t0_ms);
        // This pass just painted the current state — the reading's first frame included —
        // so the tick's job is done either way. Nothing on the glass carries the pair (a
        // browser full-screen on the second stage, say) keeps the timer alive and figures
        // nothing.
        if (waiting) self.weatherLoadArm() else self.weatherLoadStop();
    }

    /// Every host that carries the pair, in one pass: the UserHome card, the KidulHome
    /// card, and the landing overlay on the wallpaper. Both ticks call THIS, so the
    /// breath, the beacon and the minute tick cannot drift into painting different sets.
    fn pairRepaintAll(self: *Server) void {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            var did_work = false;
            if (output.user_home_slide.isOpen()) {
                output.user_home_slide.card_dirty = true;
                self.userHomeRefresh(output);
                did_work = true;
            }
            if (output.home_slide.isOpen()) {
                output.home_slide.card_dirty = true;
                self.homeSlidePaint(output);
                did_work = true;
            }
            if (output.landing_pair_buffer != null) {
                output.landing_pair_dirty = true;
                self.landingPairRefresh(output, output.deck.atKidulHome());
                did_work = true;
            }
            if (did_work) output.wlr_output.scheduleFrame();
        }
    }

    // ── THE BEACON'S TICK (2026-12-02, boot 31: "the weather beat the beacon") ────
    //
    // The network scan was reached from the MINUTE tick only, so on a boot the beacon's
    // first real poll happened after the link was already up — up to 59 s after the pair
    // was first painted, while the weather column had a 2 s reader. He saw the weather
    // win. Nothing was wrong with the beacon's plumbing; it was simply polled once a
    // minute. Same defect class as the weather's "ages" (a poll cadence measured against
    // the wrong event), so the same cure: the tick that owns the state polls it, and the
    // paint follows the state CHANGE rather than the clock.
    fn handleNetTimer(server: *@This()) c_int {
        server.netTick();
        return 0;
    }

    fn netTick(self: *Server) void {
        const before = self.home_widgets.network.generation;
        self.home_widgets.update(); // self-gates at 2 s; cheap file reads
        if (self.home_widgets.network.generation != before) self.pairRepaintAll();
        if (self.net_timer) |t| t.timerUpdate(NET_TICK_MS) catch {};
    }

    /// One line per wait, no line when nothing waited: frames drawn, the worst gap between
    /// them, and the worst single paint. A stutter that is really a slow paint looks
    /// nothing like one that is a tick interval, and this is the number that says which.
    fn breathWitness(self: *Server, t0_ms: u64) void {
        const t1_ms = nowNs() / 1_000_000;
        const paint_ms = t1_ms - t0_ms;
        if (self.breath_frames > 0) {
            const gap = t0_ms - self.breath_last_ms;
            if (gap > self.breath_max_gap_ms) self.breath_max_gap_ms = gap;
        }
        if (paint_ms > self.breath_max_paint_ms) self.breath_max_paint_ms = paint_ms;
        self.breath_last_ms = t0_ms;
        self.breath_frames +%= 1;
    }

    fn weatherLoadArm(self: *Server) void {
        if (self.weather_load_timer == null) {
            const event_loop = self.wl_server.getEventLoop();
            self.weather_load_timer = event_loop.addTimer(*@This(), handleWeatherLoadTimer, self) catch |err| {
                std.log.err("KidulWM: weather loader timer: {}", .{err});
                return;
            };
        }
        self.weather_load_timer.?.timerUpdate(@intCast(kwidget_weather.Column.BREATH_STEP_MS)) catch |err| std.log.err("KidulWM: weather warning arm: {}", .{err});
    }

    fn weatherLoadStop(self: *Server) void {
        const t = self.weather_load_timer orelse return;
        t.timerUpdate(0) catch {};
        if (self.breath_frames > 0) {
            std.log.info("KidulWM: weather loader: {d} frame(s), worst gap {d} ms, worst paint {d} ms", .{
                self.breath_frames, self.breath_max_gap_ms, self.breath_max_paint_ms,
            });
        }
        self.breath_frames = 0;
        self.breath_last_ms = 0;
        self.breath_max_gap_ms = 0;
        self.breath_max_paint_ms = 0;
    }

    pub fn createIpcSocket(self: *Server, path: []const u8) !void {
        self.socket_path = path;
        self.ipc_server = try ipc.control.Server.create(self.allocator, .{
            .socket_path = path,
            .event_loop = self.wl_server.getEventLoop(),
            .state = self,
            .handler = struct {
                fn handle(s: *anyopaque, req: ipc.message.Request) ipc.message.Response {
                    return @as(*Server, @ptrCast(@alignCast(s))).handleRequest(req);
                }
            }.handle,
        });
        // Phase 0 (I5): the control socket is a main-loop fd source, not a
        // thread. handleLine/handleRequest run on the main loop.
        try self.ipc_server.start();
    }

    pub fn start(self: *Server, no_backend: bool, maybe_socket_name: ?[:0]const u8) !void {
        const name = if (maybe_socket_name) |socket_name| blk: {
            try self.wl_server.addSocket(socket_name);
            break :blk socket_name;
        } else blk: {
            var socket_name: [11]u8 = undefined;
            const n = try self.wl_server.addSocketAuto(&socket_name);
            break :blk n;
        };
        std.log.info("KidulWM: Wayland socket {s}", .{name});

        // I1 single-authority seed (Card 1.5): publish our socket name as
        // WAYLAND_DISPLAY in our OWN environment, so every spawned tentacle
        // inherits it downstream — never re-typed in a spawn string. setenv
        // copies, so this is safe even when `name` points into the
        // auto-socket stack buffer.
        _ = setenv("WAYLAND_DISPLAY", name.ptr, 1);

        if (!no_backend) {
            try self.backend.start();
            self.backend_started = true;
            std.log.info("KidulWM: backend started", .{});
            self.writeBootCheck();
        } else {
            std.log.info("KidulWM: skipping backend start", .{});
            const event_loop = self.wl_server.getEventLoop();
            const shutdown_source = try event_loop.addTimer(*@This(), handleShutdownTimer, self);
            try shutdown_source.timerUpdate(8000);
        }

        // CARD 2b slice 1 smoke test (KIDULWM_INTERNAL_CLIENT_TEST=1):
        // exercise the internal client + export handshake at boot and log
        // the handle. Opt-in only; normal boots skip it entirely.
        if (std.c.getenv("KIDULWM_INTERNAL_CLIENT_TEST") != null) {
            std.log.info("KidulWM: [2b-smoke] env set, running smoke test", .{});
            self.runInternalClientSmokeTest();
        }

        self.wl_server.run();
    }

    pub fn deinit(self: *Server) void {
        // Internal client teardown before destroyClients — it IS a client.
        if (self.internal_client) |ic| {
            ic.destroy();
            self.internal_client = null;
        }
        // Disconnect all clients before tearing down globals, otherwise
        // wl_display_destroy asserts if clients are still connected.
        self.wl_server.destroyClients();

        self.ipc_server.destroy();

        self.homesGateCancel(); // drop any in-flight proof cue

        self.media_player.deinit();
        self.keybinds.deinit();

        self.input_manager.deinit();
        self.allocator.destroy(self.input_manager);
        self.pointer.deinit();
        self.keyboard.deinit();
        self.deck.deinit();

        _ = linux.close(self.layout_pipe[0]);
        _ = linux.close(self.layout_pipe[1]);

        // Tear down outputs BEFORE overlay_tree: the card buffers and slide trees
        // are children of overlay_tree, so destroying the parent first leaves the
        // children's destroy() touching freed wlroots state (nested-smoke teardown
        // segfault, first found in the peek era).
        while (self.outputs.first()) |output| {
            output.link.remove();
            output.deinit();
            self.allocator.destroy(output);
        }
        self.overlay_tree.node.destroy();

        self.output_layout_change.link.remove();
        self.new_xdg_toplevel.link.remove();
        self.new_layer_surface.link.remove();
        self.new_output.link.remove();
        self.backend_destroy.link.remove();
        self.new_toplevel_decoration.link.remove();

        self.cursor.destroy();
        self.xcursor_manager.destroy();

        // scene/scene_output_layout and most globals do not expose destroy()
        // wrappers in this zig-wlroots version; the display teardown frees them.
        // Destroy only the singletons that have explicit wrappers.
        // Seat listeners must be detached BEFORE wlr_seat_destroy: wlroots 0.20
        // asserts every seat event's listener_list is empty, and the failed
        // backend-init path (libinput cold-plug finds zero devices) drives here
        // with request_set_selection / request_set_primary_selection still
        // attached -> SIGABRT. (crash law, seat variant)
        self.request_set_selection.link.remove();
        self.request_set_primary_selection.link.remove();
        self.seat.destroy();
        // output_manager has no explicit destroy wrapper in this version.
        self.output_layout.destroy();

        if (self.backend_started) {
            self.backend.destroy();
        } else {
            std.log.info("KidulWM: backend was not started, skipping destroy", .{});
        }

        self.renderer_allocator.destroy();
        self.renderer.destroy();
        self.wl_server.destroy();
        const allocator = self.allocator;
        allocator.destroy(self);
    }

    pub fn requestLayout(self: *Server) void {
        const was_requested = self.layout_requested.swap(true, .acquire);
        if (was_requested) return;
        _ = linux.write(self.layout_pipe[1], &[_]u8{1}, 1);
        var output_it = self.outputs.iterator(.forward);
        while (output_it.next()) |output| {
            self.ft_layout += 1;
            output.wlr_output.scheduleFrame();
        }
    }

    pub fn requestUpdateCapabilities(self: *Server) void {
        self.seat.setCapabilities(.{
            .pointer = self.input_device_counts.pointer > 0,
            .keyboard = self.input_device_counts.keyboard > 0,
        });
    }

    /// Record one pressed key event into the debug ring. Called from the
    /// keyboard handler before any swallow decision; `note` is the keybind
    /// action name or the subsystem that swallowed the event.
    pub fn recordKeyEvent(self: *Server, sym: u32, mod4: bool, ctrl: bool, note: []const u8) void {
        var entry = &self.key_ring[self.key_ring_pos % self.key_ring.len];
        entry.* = .{ .sym = sym, .mod4 = mod4, .ctrl = ctrl };
        entry.setAction(note);
        self.key_ring_pos += 1;
        self.key_events_seen += 1;
    }

    /// Boot checklist: runs after backend start, writes a plain-text verdict
    /// for bobPI / post-mortem reading. Same content goes to the session log.
    pub fn writeBootCheck(self: *Server) void {
        var report = std.ArrayList(u8).empty;
        defer report.deinit(self.allocator);

        report.appendSlice(self.allocator, "kidulwm bootcheck\n") catch return;

        var output_count: usize = 0;
        var out_it = self.outputs.iterator(.forward);
        while (out_it.next()) |output| {
            output_count += 1;
            var box: wlr.Box = undefined;
            self.output_layout.getBox(output.wlr_output, &box);
            const wo = output.wlr_output;
            report.print(self.allocator, "output[{d}]: {s} mode={d}x{d}@{d} scale={d:.2} box={d},{d} {d}x{d} enabled={}\n", .{
                output_count,
                wo.name,
                wo.width,
                wo.height,
                wo.refresh,
                wo.scale,
                box.x,
                box.y,
                box.width,
                box.height,
                wo.enabled,
            }) catch return;
        }
        if (output_count == 0) report.appendSlice(self.allocator, "output: NONE — no displays attached\n") catch return;

        // The catcher: any output that hit an early-return error path in
        // handleNewOutput is named here with the exact stage that killed it.
        if (self.output_drop_count > 0) {
            report.print(self.allocator, "output_drops: {d}\n", .{self.output_drop_count}) catch return;
            for (self.output_drops[0..self.output_drop_count]) |drop| {
                report.print(self.allocator, "  drop: {s} stage={s} err={?}\n", .{
                    drop.name[0..drop.name_len],
                    @tagName(drop.stage),
                    drop.err,
                }) catch return;
            }
        }

        report.print(self.allocator, "keyboards: {d} pointers: {d}\n", .{
            self.input_device_counts.keyboard,
            self.input_device_counts.pointer,
        }) catch return;
        report.print(self.allocator, "keybinds: {d} loaded (source={s})\n", .{
            self.keybinds.binds.items.len,
            if (self.keybinds.fallback) "built-in" else "user config",
        }) catch return;
        report.print(self.allocator, "ipc_socket: {s}\n", .{self.socket_path}) catch return;
        report.appendSlice(self.allocator, "verdict: ") catch return;
        if (output_count == 0) {
            report.appendSlice(self.allocator, "FAIL no outputs\n") catch return;
        } else if (self.output_drop_count > 0) {
            report.print(self.allocator, "FAIL {d} output(s) dropped\n", .{self.output_drop_count}) catch return;
        } else if (self.keybinds.binds.items.len == 0) {
            report.appendSlice(self.allocator, "FAIL no keybinds\n") catch return;
        } else {
            report.appendSlice(self.allocator, "OK\n") catch return;
        }

        std.log.info("bootcheck:\n{s}", .{report.items});
        // Persistent path: /tmp is tmpfs and wiped on reboot — the exact
        // failure mode this report exists for. Session log lives in the
        // same dir via kidulwm-session.
        const dir_z = "/home/dad/.local/state/kidulwm";
        _ = linux.mkdir(dir_z, 0o755);
        const path_z = "/home/dad/.local/state/kidulwm/bootcheck.txt";
        const fd = linux.open(path_z, .{ .ACCMODE = .WRONLY, .CREAT = true, .TRUNC = true }, 0o644);
        if (@as(isize, @bitCast(fd)) >= 0) {
            defer _ = linux.close(@intCast(fd));
            _ = linux.write(@intCast(fd), report.items.ptr, report.items.len);
        }
    }

    /// Scene-graph dump for `kidulwm-control scene_dump` — writes every scene
    /// node (type, enabled, world coords, dest size, opacity, owning window id
    /// for chrome trees tagged via node.data) to
    /// /home/dad/.local/state/kidulwm/scene_dump.txt. Read-only walk; used to
    /// hunt the "mist layer" and leaked chrome nodes across outputs.
    fn getSceneDumpResponse(self: *Server) ipc.message.Response {
        const alloc = self.allocator;
        var buf = std.ArrayList(u8).empty;
        defer buf.deinit(alloc);

        buf.appendSlice(alloc, "kidulwm scene dump\n") catch return .{ .ok = false };

        // Output layout boxes for reference.
        var out_it = self.outputs.iterator(.forward);
        while (out_it.next()) |output| {
            var box: wlr.Box = undefined;
            self.output_layout.getBox(output.wlr_output, &box);
            buf.print(alloc, "output {s} box={d},{d} {d}x{d} scale={d:.2}\n", .{
                output.wlr_output.name, box.x, box.y, box.width, box.height, output.wlr_output.scale,
            }) catch return .{ .ok = false };
        }
        buf.appendSlice(alloc, "-- tree --\n") catch return .{ .ok = false };

        dumpSceneTree(&buf, alloc, &self.scene.tree, 0);

        const path_z = "/home/dad/.local/state/kidulwm/scene_dump.txt";
        const fd = linux.open(path_z, .{ .ACCMODE = .WRONLY, .CREAT = true, .TRUNC = true }, 0o644);
        if (@as(isize, @bitCast(fd)) < 0) {
            std.log.err("scene_dump: open failed", .{});
            return .{ .ok = false, .message = "scene_dump: open failed" };
        }
        defer _ = linux.close(@intCast(fd));
        _ = linux.write(@intCast(fd), buf.items.ptr, buf.items.len);
        return .{ .ok = true, .message = "scene dump written to scene_dump.txt" };
    }

    fn dumpSceneTree(buf: *std.ArrayList(u8), alloc: std.mem.Allocator, tree: *wlr.SceneTree, depth: usize) void {
        var it = tree.children.iterator(.forward);
        while (it.next()) |node| {
            var i: usize = 0;
            while (i < depth) : (i += 1) buf.appendSlice(alloc, "  ") catch return;
            var lx: c_int = 0;
            var ly: c_int = 0;
            const has_coords = node.coords(&lx, &ly);
            const owner: []const u8 = if (node.data) |d| blk: {
                const win: *Window = @ptrCast(@alignCast(d));
                break :blk std.fmt.allocPrint(alloc, " window_id={d}", .{win.id}) catch "";
            } else "";
            switch (node.type) {
                .tree => {
                    buf.print(alloc, "tree enabled={} at={d},{d}{s}\n", .{ node.enabled, lx, ly, owner }) catch return;
                    const sub: *wlr.SceneTree = @fieldParentPtr("node", node);
                    dumpSceneTree(buf, alloc, sub, depth + 1);
                },
                .rect => {
                    const rect: *wlr.SceneRect = @fieldParentPtr("node", node);
                    buf.print(alloc, "rect enabled={} at={d},{d} size={d}x{d}{s}\n", .{ node.enabled, lx, ly, rect.width, rect.height, owner }) catch return;
                },
                .buffer => {
                    const sb: *wlr.SceneBuffer = @fieldParentPtr("node", node);
                    buf.print(alloc, "buffer enabled={} at={d},{d} dest={d}x{d} opacity={d:.2}{s}\n", .{ node.enabled, lx, ly, sb.dst_width, sb.dst_height, sb.opacity, owner }) catch return;
                },
            }
            _ = has_coords;
        }
    }

    /// JSON debug status for `kidulwm-control debug_status` — the bobPI probe.
    /// Called from the IPC thread; only reads main-thread-written state.
    fn getDebugStatusResponse(self: *Server) ipc.message.Response {
        const alloc = self.allocator;
        var buf = std.ArrayList(u8).empty;
        defer buf.deinit(alloc);

        buf.appendSlice(alloc, "{\"outputs\":[") catch return .{ .ok = false };
        var first = true;
        var out_it = self.outputs.iterator(.forward);
        while (out_it.next()) |output| {
            if (!first) buf.appendSlice(alloc, ",") catch return .{ .ok = false };
            first = false;
            var box: wlr.Box = undefined;
            self.output_layout.getBox(output.wlr_output, &box);
            const wo = output.wlr_output;
            buf.print(alloc, "{{\"name\":\"{s}\",\"mode\":[{d},{d}],\"refresh\":{d},\"scale\":{d:.2},\"box\":[{d},{d},{d},{d}],\"enabled\":{},\"overview_open\":{},\"media_open\":{}}}", .{
                wo.name,
                wo.width,
                wo.height,
                wo.refresh,
                wo.scale,
                box.x,
                box.y,
                box.width,
                box.height,
                wo.enabled,
                output.deck.overview_slide_open,
                output.media_slide.isOpen(),
            }) catch return .{ .ok = false };
        }
        buf.print(alloc, "],\"devices\":{{\"keyboards\":{d},\"pointers\":{d}}}", .{
            self.input_device_counts.keyboard,
            self.input_device_counts.pointer,
        }) catch return .{ .ok = false };
        buf.print(alloc, ",\"keybinds\":{{\"count\":{d},\"fallback\":{}}}", .{
            self.keybinds.binds.items.len,
            self.keybinds.fallback,
        }) catch return .{ .ok = false };
        buf.print(alloc, ",\"flags\":{{}}", .{}) catch return .{ .ok = false };
        buf.print(alloc, ",\"key_events_seen\":{d},\"key_ring\":[", .{self.key_events_seen}) catch return .{ .ok = false };
        // Oldest-first replay of the ring.
        const ring_count = @min(self.key_ring_pos, self.key_ring.len);
        var i: usize = 0;
        while (i < ring_count) : (i += 1) {
            const idx = (self.key_ring_pos - ring_count + i) % self.key_ring.len;
            const e = self.key_ring[idx];
            if (i > 0) buf.appendSlice(alloc, ",") catch return .{ .ok = false };
            buf.print(alloc, "{{\"sym\":{d},\"mod4\":{},\"ctrl\":{},\"note\":\"{s}\"}}", .{
                e.sym,
                e.mod4,
                e.ctrl,
                e.action[0..e.action_len],
            }) catch return .{ .ok = false };
        }
        buf.appendSlice(alloc, "]}") catch return .{ .ok = false };

        const owned = buf.toOwnedSlice(alloc) catch return .{ .ok = false };
        return .{ .ok = true, .data = owned };
    }

    fn getLayoutResponse(self: *Server) ipc.message.Response {
        const window_count = self.windows.length();
        const deck = self.currentDeck();
        return .{
            .ok = true,
            .layout = ipc.message.LayoutResponse{
                .orientation = if (self.deck_orientation == .horizontal) "horizontal" else "vertical",
                .gap = self.state.gap,
                .left_peek = self.deck_split.left_peek,
                .focus = self.deck_split.focus,
                .right_peek = self.deck_split.right_peek,
                .focused_window = @intCast(deck.focused_index),
                .window_count = window_count,
                .slide_count = @intCast(deck.slides.items.len),
            },
        };
    }

    fn syncDeckFocus(self: *Server) void {
        const focused = self.focused_window orelse return;
        const deck = self.deckForWindow(focused);
        for (deck.slides.items, 0..) |slide, i| {
            if (slide.window_id == self.focused_window_id) {
                deck.focused_index = i;
                deck.empty_slot = .none;
                return;
            }
        }
    }

    pub fn focusWindowByIndex(self: *Server, idx: usize) void {
        const deck = self.currentDeck();
        if (idx >= deck.slides.items.len) return;
        if (deck.slides.items[idx].parked) return;
        deck.focused_index = idx;
        self.focused_window_id = deck.slides.items[idx].window_id;
        const window = self.windowById(self.focused_window_id) orelse return;
        if (window.toplevel.base.surface.mapped) {
            self.focusWindow(window);
            self.requestLayout();
        }
    }

    /// Return the deck that owns a window.  Windows created before any output
    /// exist fall back to the server-level deck so headless/smoke tests still run.
    pub fn deckForWindow(self: *Server, window: *Window) *slidedeck.SlideDeck {
        if (window.output) |output| return &output.deck;
        return &self.deck;
    }

    /// Return the deck currently receiving focus commands.
    fn currentDeck(self: *Server) *slidedeck.SlideDeck {
        if (self.focused_window) |window| {
            if (window.output) |output| return &output.deck;
        }
        if (self.focused_output) |output| return &output.deck;
        if (self.outputs.first()) |output| return &output.deck;
        return &self.deck;
    }

    /// Return the output under the pointer, or null. THE CURSOR IS THE FOCUS
    /// YOU CAN SEE (CFC law): a NEW slide (media card, home launcher) opens on
    /// the stage the pointer rests on — never the stage that merely last held
    /// keyboard focus. This is the "each screen is its own slideDeck, the two
    /// never meet" routing authority: spawn goes by the pointer, focus-follow
    /// goes by currentDeck. The single global focused_output is a focus-follow
    /// hint only; it must never decide where a new slide is born.
    fn cursorOutput(self: *Server) ?*Output {
        self.syncCursorMirror();
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |output| {
            var box: wlr.Box = undefined;
            self.output_layout.getBox(output.wlr_output, &box);
            if (self.cursor_x >= @as(f64, @floatFromInt(box.x)) and
                self.cursor_x < @as(f64, @floatFromInt(box.x + box.width)) and
                self.cursor_y >= @as(f64, @floatFromInt(box.y)) and
                self.cursor_y < @as(f64, @floatFromInt(box.y + box.height)))
            {
                return output;
            }
        }
        return null;
    }

    /// The deck that receives a NEW slide: cursor output first (CFC law),
    /// fall back to currentDeck for headless/smoke runs and boot edges.
    fn spawnDeck(self: *Server) *slidedeck.SlideDeck {
        if (self.cursorOutput()) |output| return &output.deck;
        return self.currentDeck();
    }

    /// Assign a window to the best available output when it maps.
    /// CFC law: everything follows focus, and the CURSOR is the focus you
    /// can see. When the pointer rests on a different stage than the focused
    /// window, the pointer's stage owns new slides — otherwise Granny moves
    /// the mouse to the TV, clicks, and the app opens on the other screen.
    /// Keyboard-driven focus changes warp the cursor along (warpCursorToFocus),
    /// so the two halves can't stay in disagreement for long either way.
    pub fn assignOutput(self: *Server, window: *Window) void {
        if (window.output != null) return;
        // CFC law: the CURSOR's stage owns a new window before any focus
        // hint. Granny moves the mouse to the TV, clicks, and the app opens
        // on the TV — not on the stage that last held keyboard focus.
        if (self.cursorOutput()) |output| {
            window.output = output;
            return;
        }
        if (self.focused_output) |output| {
            window.output = output;
            return;
        }
        if (self.focused_window) |focused| {
            if (focused.output) |output| {
                window.output = output;
                return;
            }
        }
        if (self.outputs.first()) |output| {
            window.output = output;
            return;
        }
    }
    /// Find a window by its stable deck id.
    pub fn windowById(self: *Server, id: u32) ?*Window {
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            if (window.id == id) return window;
        }
        return null;
    }

    /// Toggle the overview slide on the current deck's output.
    /// The lens machinery is gone; this is the whole mode switch.
    pub fn overviewToggle(self: *Server) void {
        const deck = self.currentDeck();
        if (deck.slides.items.len == 0) return;
        // Find the output that owns this deck.
        var owner: ?*Output = null;
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (&output.deck == deck) owner = output;
        }
        if (deck.overview_slide_open) {
            if (owner) |output| self.overviewSlideClose(output);
            deck.closeOverviewSlide();
            self.focusReturnFromOverview(deck);
        } else {
            // fullscreen.md LAW: navigation exits fullscreen — opening the
            // overview retires the playing video first (same as focusNext).
            // app-node.md §1: only if THIS stage owns it.
            self.retireVideoOnFocus();
            // Siblings never both: if a home slide holds this row, destroy
            // it before the overview takes over the slot state.
            if (deck.findKind(.home) != null) {
                self.homeSlideClose();
            }
            deck.openOverviewSlide();
            self.overview_cursor = 0;
            if (owner) |output| self.overviewSlideOpen(output);
        }
        self.requestLayout();
    }

    fn focusReturnFromOverview(self: *Server, deck: *slidedeck.SlideDeck) void {
        if (deck.slides.items.len == 0) {
            self.clearFocus();
            return;
        }
        const slide = deck.slides.items[deck.focused_index];
        self.focused_window_id = slide.window_id;
        if (self.windowById(slide.window_id)) |window| {
            if (window.toplevel.base.surface.mapped) self.focusWindow(window);
        }
    }

    /// currentDeck, made public for input handlers.
    pub fn currentDeckPub(self: *Server) *slidedeck.SlideDeck {
        return self.currentDeck();
    }

    /// Move the overview virtual cursor one step (recomputes the card ring
    /// on the next layout). dir: -1 left/prev, +1 right/next, -2 up, +2 down.
    /// Wraps within the unparked set. Only meaningful with the overview open.
    pub fn overviewMoveCursor(self: *Server, dir: i32) void {
        const deck = self.currentDeck();
        if (!deck.overview_slide_open) return;
        const n = deck.unparkedCount();
        if (n == 0) return;
        const cols: usize = slidedeck.SlideDeck.overview_cols;
        const cur: isize = @intCast(self.overview_cursor);
        var next: isize = switch (dir) {
            -1 => cur - 1,
            1 => cur + 1,
            -2 => cur - @as(isize, @intCast(cols)),
            2 => cur + @as(isize, @intCast(cols)),
            else => cur,
        };
        const total: isize = @intCast(n);
        next = @mod(next, total);
        self.overview_cursor = @intCast(next);
        // Redraw the card so the ring moves.
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (&output.deck == deck and output.overview.isOpen()) {
                self.overviewSlideClose(output);
                self.overviewSlideOpen(output);
            }
        }
        self.requestLayout();
    }

    /// Enter with the overview open: accept the slide under the virtual
    /// cursor (unparking if needed), close the overview, focus it.
    pub fn overviewAcceptFocused(self: *Server) void {
        const deck = self.currentDeck();
        if (!deck.overview_slide_open) return;
        if (deck.slides.items.len == 0) {
            self.overviewToggle();
            return;
        }
        const idx = deck.slideIndexAtRecency(self.overview_cursor) orelse blk: {
            break :blk @min(deck.overview_return_index, deck.slides.items.len - 1);
        };
        _ = deck.unparkIndex(idx);
        // Close first (restores reparented trees), then focus.
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (&output.deck == deck) self.overviewSlideClose(output);
        }
        deck.overview_slide_open = false;
        deck.empty_slot = .none;
        deck.focused_index = idx;
        const win_id = deck.slides.items[idx].window_id;
        self.focused_window_id = win_id;
        if (self.windowById(win_id)) |window| {
            if (window.toplevel.base.surface.mapped) self.focusWindow(window);
        }
        self.requestLayout();
    }

    /// Open the overview slide's scene: card background + reparented minis.
    /// Tile rects and the card are both full-output-space, so reparented
    /// slide trees position directly at tile coords — no offset needed.
    fn overviewSlideOpen(self: *Server, output: *Output) void {
        if (output.overview.isOpen()) return;
        const deck = &output.deck;
        const tree = self.scene.tree.createSceneTree() catch return;
        output.overview.tree = tree;
        tree.node.raiseToTop();

        // Tile layout (cursor at recency 0 on open).
        output.overview.tile_count = overview_card.layoutTiles(deck, &output.overview.tiles, self.overview_cursor);

        // Card background sized to the FULL output (the slide fills the
        // focused area via layout; the card is the whole slide).
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        const width = box.width;
        const height = box.height;
        const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
        deck.sync(@intCast(width), @intCast(height), self.state.gap, self.deck_split, self.deck_orientation);

        const surface = overview_card.renderCard(self.theme, width, height, scale, output.overview.tiles[0..output.overview.tile_count]) orelse {
            tree.node.destroy();
            output.overview.tree = null;
            return;
        };
        defer cairo.cairo_surface_destroy(surface);
        const pixels = overview_card.surfacePixels(surface);
        const buffer = DataBuffer.create(pixels.pixels, pixels.width, pixels.height, pixels.stride) catch {
            tree.node.destroy();
            output.overview.tree = null;
            return;
        };
        const card = tree.createSceneBuffer(buffer) catch {
            wlr.Buffer.drop(buffer);
            tree.node.destroy();
            output.overview.tree = null;
            return;
        };
        wlr.Buffer.drop(buffer);
        output.overview.card_buffer = card;
        // Same scale law as the media slide: rendered at physical pixels,
        // displayed at logical size.
        card.setDestSize(width, height);

        // Reparent each slide's scene tree into the card at its tile rect.
        for (output.overview.tiles[0..output.overview.tile_count], 0..) |t, i| {
            const slide = deck.slides.items[t.slide_index];
            const window = self.windowById(slide.window_id) orelse continue;
            output.overview.saved_parents[i] = &self.scene.tree;
            output.overview.saved_x[i] = @intFromFloat(@round(window.animation.cur_x));
            output.overview.saved_y[i] = @intFromFloat(@round(window.animation.cur_y));
            output.overview.saved_w[i] = @intFromFloat(@round(window.animation.cur_w));
            output.overview.saved_h[i] = @intFromFloat(@round(window.animation.cur_h));
            output.overview.saved_enabled[i] = window.scene_tree.node.enabled;
            window.scene_tree.node.reparent(tree);
            window.scene_tree.node.setPosition(t.x, t.y);
            window.scene_tree.node.setEnabled(true);
            window.setLayoutTarget(t.x, t.y, t.w, t.h);
            window.setSurfaceDestSize(@intCast(t.w), @intCast(t.h));
            window.applyContainment();
            window.clearChrome();
        }
        std.log.info("KidulWM: overview slide open on output, tiles={d}", .{output.overview.tile_count});
    }

    /// Close the overview slide: restore every reparented slide tree to the scene
    /// root with its saved geometry, then destroy the card tree.
    fn overviewSlideClose(self: *Server, output: *Output) void {
        if (!output.overview.isOpen()) return;
        const deck = &output.deck;
        for (output.overview.tiles[0..output.overview.tile_count], 0..) |t, i| {
            const slide = deck.slides.items[t.slide_index];
            const window = self.windowById(slide.window_id) orelse continue;
            if (output.overview.saved_parents[i]) |parent| {
                window.scene_tree.node.reparent(parent);
            }
            window.scene_tree.node.setEnabled(output.overview.saved_enabled[i]);
            window.setLayoutTarget(
                output.overview.saved_x[i],
                output.overview.saved_y[i],
                @intCast(@max(1, output.overview.saved_w[i])),
                @intCast(@max(1, output.overview.saved_h[i])),
            );
            window.scene_tree.node.setPosition(output.overview.saved_x[i], output.overview.saved_y[i]);
            window.setSurfaceDestSize(0, 0);
        }
        output.overview.tree.?.node.destroy();
        output.overview.tree = null;
        output.overview.card_buffer = null;
        output.overview.tile_count = 0;
        std.log.info("KidulWM: overview slide closed", .{});
    }

    // ── Home slide — REAL deck slide at index 0 (TASKCARD-3 stage 2) ─────

    /// Return the output that owns the given deck (compositor slide render
    /// target).
    fn outputForDeck(self: *Server, deck: *slidedeck.SlideDeck) ?*Output {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (&output.deck == deck) return output;
        }
        return null;
    }

    /// Focus the output that owns the given deck so follow-up focus changes
    /// keep landing on this row.
    fn focusOutputForDeck(self: *Server, deck: *slidedeck.SlideDeck) void {
        if (self.outputForDeck(deck)) |output| {
            self.focused_output = output;
        }
    }

    /// tray_toggle / weather_card / media_card target (A7): focus the home
    /// slide if this row has one, else spawn one at index 0 and focus it.
    /// At most one per row; never auto-respawned; standard quit destroys it.
    pub fn homeSlideFocusOrSpawn(self: *Server) void {
        const deck = self.spawnDeck();
        // Siblings never both: if the overview slide is open on this row,
        // close its scene tree before the home slide spawns into the row.
        if (deck.overview_slide_open) {
            if (self.outputForDeck(deck)) |output| self.overviewSlideClose(output);
            deck.overview_slide_open = false;
            deck.empty_slot = .none;
        }
        self.focusOutputForDeck(deck);
        if (deck.findKind(.home)) |idx| {
            deck.focusWindowByIndex(idx);
        } else {
            _ = deck.addCompositorSlide(.home, 0, true);
            if (self.outputForDeck(deck)) |output| {
                self.homeSlideOpen(output);
            }
        }
        self.clearFocus();
        self.requestLayout();
    }

    /// Standard quit on the home slide (A7): destroy it like any slide.
    /// Never auto-respawned; tray_toggle re-spawns on demand.
    pub fn homeSlideClose(self: *Server) void {
        const deck = self.currentDeck();
        if (deck.findKind(.home) == null) return;
        if (self.outputForDeck(deck)) |output| {
            self.homeSlideCloseOn(output);
        }
        _ = deck.removeCompositorSlide(.home);
        self.requestLayout();
    }

    /// EPHEMERAL LAW: activating a home-slide launcher item spawn/focuses
    /// the target slide, then the home slide destroys itself. v1: the
    /// launcher is keyboard-only CFC — wire the SELF-EJECT on any
    /// successful launch so the law exists.
    pub fn homeSlideLaunch(self: *Server, cmd: []const u8) void {
        const deck = self.currentDeck();
        const has_home = deck.findKind(.home) != null;
        self.spawnCommand(cmd);
        if (has_home) {
            // The spawn maps a client which takes focus via handleMap; the
            // home slide self-ejects NOW (successful launch = litter
            // otherwise). One flag, not an architecture.
            self.homeSlideClose();
        }
    }

    /// Create the home slide's scene tree on the output (card + stock chrome
    /// border — A1). Deck entry is created by the caller.
    fn homeSlideOpen(self: *Server, output: *Output) void {
        if (output.home_slide.isOpen()) return;
        const tree = self.scene.tree.createSceneTree() catch return;
        output.home_slide.tree = tree;
        tree.node.raiseToTop();
        self.homeSlidePaint(output);
        std.log.info("KidulWM: home slide open on output", .{});
    }

    /// (Re)render the home slide card + stock chrome into the slide's stock
    /// deck rect. Called on open and from applyLayout on every layout event
    /// while the slide exists; the repaint guard skips unchanged geometry so
    /// walking (slide position changes) re-positions, not re-renders.
    pub fn homeSlidePaint(self: *Server, output: *Output) void {
        const tree = output.home_slide.tree orelse return;
        const deck = &output.deck;
        const idx = deck.findKind(.home) orelse {
            // The deck entry died but the scene tree lives — teardown.
            self.homeSlideCloseOn(output);
            return;
        };
        var target = deck.targetForSlide(idx);
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        target.x += box.x;
        target.y += box.y;
        const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
        const buf_w: i32 = @intCast(target.width);
        const buf_h: i32 = @intCast(target.height);
        if (buf_w <= 0 or buf_h <= 0) return;
        const geom_same = (buf_w == output.home_slide.card_last_w and
            buf_h == output.home_slide.card_last_h);
        const feed_same = (self.notifications.generation == output.home_slide.card_last_notif_gen);
        // The pair is on this card too, so the beacon's generation and the minute
        // poke join the guard — a static card otherwise freezes the clock at the
        // minute it was first painted.
        const net_same = (self.home_widgets.network.generation == output.home_slide.card_last_net_gen);
        if (!geom_same or !feed_same or !net_same or output.home_slide.card_dirty or output.home_slide.card_buffer == null) {
            const buffer = tray_slide_mod.renderToBuffer(
                self.theme,
                buf_w,
                buf_h,
                scale,
                &self.notifications,
                &self.home_widgets.network,
                &self.kw_weather,
            ) orelse return;
            output.home_slide.card_dirty = false;
            if (output.home_slide.card_buffer) |old| old.node.destroy();
            const card = tree.createSceneBuffer(buffer) catch {
                wlr.Buffer.drop(buffer);
                return;
            };
            wlr.Buffer.drop(buffer);
            output.home_slide.card_buffer = card;
            // Rendered at physical pixels; pin the display size back to the
            // logical target rect (same scale law as the media slide).
            card.setDestSize(buf_w, buf_h);
            card.node.raiseToTop();
            output.home_slide.card_last_w = buf_w;
            output.home_slide.card_last_h = buf_h;
            output.home_slide.card_last_notif_gen = self.notifications.generation;
            output.home_slide.card_last_net_gen = self.home_widgets.network.generation;

            // A1: stock chrome border ring on top of the card.
            const chrome_buf = tray_slide_mod.renderChromeToBuffer(self.theme, buf_w, buf_h, scale);
            if (chrome_buf) |cb| {
                if (output.home_slide.chrome_buffer) |old| old.node.destroy();
                if (tree.createSceneBuffer(cb) catch null) |chrome| {
                    output.home_slide.chrome_buffer = chrome;
                    wlr.Buffer.drop(cb);
                    chrome.setDestSize(buf_w, buf_h);
                    chrome.node.raiseToTop();
                } else {
                    wlr.Buffer.drop(cb);
                }
            }
        }
        tree.node.setPosition(target.x, target.y);
    }

    fn homeSlideCloseOn(self: *Server, output: *Output) void {
        _ = self;
        if (!output.home_slide.isOpen()) return;
        output.home_slide.tree.?.node.destroy();
        output.home_slide.tree = null;
        output.home_slide.card_buffer = null;
        output.home_slide.chrome_buffer = null;
        output.home_slide.card_last_w = 0;
        output.home_slide.card_last_h = 0;
        output.home_slide.card_last_notif_gen = 0;
        output.home_slide.card_last_net_gen = 0;
        output.home_slide.card_dirty = false;
        std.log.info("KidulWM: home slide closed", .{});
    }

    /// KIDULHOME CARRIES THE PAIR TOO (kwidgets-toplayer.draft.md §8, Barticus:
    /// "use the same possitions for both the KidulHome & the UserHome"). KidulHome
    /// is the EMPTY DECK (kidul-flow.md), so the host is not a card — it is this one
    /// transparent overlay over the wallpaper, painted by the same
    /// `users_bar.paintLanding` → `kwidgets.paintPair` path and solved by the
    /// same `place()`, which is what makes the rects identical rather than similar.
    /// It carries THE HERO MARK TOO (`paintLanding`): KidulHome has no card at boot,
    /// so the keyless hero rides this overlay with the pair — the .home CARD is only
    /// ever spawned by tray_toggle, and a mark painted there never reached the glass.
    /// `visible` is the deck-empty state: the landing is only on the glass then.
    fn landingPairRefresh(self: *Server, output: *Output, visible: bool) void {
        if (!visible and output.landing_pair_buffer == null) return;
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        if (box.width <= 0 or box.height <= 0) return;
        const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
        const buf_w: i32 = @intCast(box.width);
        const buf_h: i32 = @intCast(box.height);

        if (output.landing_pair_tree == null) {
            output.landing_pair_tree = self.overlay_tree.createSceneTree() catch return;
        }
        const tree = output.landing_pair_tree.?;

        const geom_same = (buf_w == output.landing_pair_w and buf_h == output.landing_pair_h);
        const net_same = (self.home_widgets.network.generation == output.landing_pair_net_gen);
        if (output.landing_pair_buffer == null or !geom_same or !net_same or output.landing_pair_dirty) {
            const buffer = users_bar_mod.renderLandingToBuffer(
                self.theme,
                &self.home_widgets.network,
                &self.kw_weather,
                buf_w,
                buf_h,
                scale,
            ) orelse return;
            if (output.landing_pair_buffer) |old| old.node.destroy();
            const node = tree.createSceneBuffer(buffer) catch {
                wlr.Buffer.drop(buffer);
                return;
            };
            wlr.Buffer.drop(buffer);
            node.setDestSize(buf_w, buf_h);
            output.landing_pair_buffer = node;
            output.landing_pair_w = buf_w;
            output.landing_pair_h = buf_h;
            output.landing_pair_net_gen = self.home_widgets.network.generation;
            output.landing_pair_dirty = false;
        }
        if (output.landing_pair_buffer) |node| {
            node.node.setPosition(box.x, box.y);
            node.node.setEnabled(visible);
            if (visible) node.node.raiseToTop();
        }
        if (visible != output.landing_pair_visible) {
            output.landing_pair_visible = visible;
            std.log.info("KidulWM: KidulHome landing {s} (deck {s})", .{
                if (visible) "ON" else "OFF",
                if (output.deck.slides.items.len == 0) "empty" else "holds slides",
            });
        }
    }

    /// Spawn the UserHome slide (apps list) at index 0 — the boot home. Persistent (not
    /// ephemeral): "up ALWAYS = home" returns here. One per deck.
    pub fn userHomeSpawn(self: *Server) void {
        const deck = self.spawnDeck();
        if (deck.findKind(.user_home) != null) return;
        if (deck.overview_slide_open) {
            if (self.outputForDeck(deck)) |output| self.overviewSlideClose(output);
            deck.overview_slide_open = false;
            deck.empty_slot = .none;
        }
        self.focusOutputForDeck(deck);
        _ = deck.addCompositorSlide(.user_home, 0, false);
        if (self.outputForDeck(deck)) |output| {
            self.userHomeOpen(output);
        }
        self.clearFocus();
        self.requestLayout();
    }

    pub fn userHomeSummon(self: *Server) void {
        const deck = self.currentDeck();
        if (deck.findKind(.user_home)) |idx| {
            // usersBar already present (persistent) — just re-focus it. It is a
            // compositor slide (no client window), so clearFocus is correct.
            deck.focusWindowByIndex(idx);
            self.clearFocus();
            self.requestLayout();
            std.log.info("KidulWM: UserHome summoned (KidulHome → UserHome)", .{});
        } else {
            self.userHomeSpawn();
        }
    }

    /// FLOW LEAVE (columns.md §2 + §3 R6; Barticus 2026-11-29: "if userHome
    /// above = go >>> if not = don't go"). Called after a window leaves a deck:
    /// when the deck settled on its UserHome slide, the pills bar re-renders so
    /// the closed column goes cold. A deck with no UserHome above is a no-op.
    pub fn flowLeaveRefresh(self: *Server, deck: *slidedeck.SlideDeck) void {
        if (deck.focused_index >= deck.slides.items.len) return;
        if (deck.slides.items[deck.focused_index].kind != .user_home) return;
        const out = self.outputForDeck(deck) orelse return;
        self.userHomeRefresh(out);
        std.log.info("KidulWM: flow leave landed on UserHome (pills bar re-rendered)", .{});
    }

    fn userHomeOpen(self: *Server, output: *Output) void {
        if (output.user_home_slide.isOpen()) return;
        const tree = self.scene.tree.createSceneTree() catch return;
        output.user_home_slide.tree = tree;
        // Fresh slide: nothing is gliding, and the content starts AT the
        // focused app — a stale peek_placed would fire a glide on open.
        output.user_home_slide.peek_placed = output.user_home_slide.bar.focused;
        output.user_home_slide.peek_glide_from = null;
        tree.node.raiseToTop();
        self.overlay_tree.node.raiseToTop();
        self.userHomeRefresh(output);
        std.log.info("KidulWM: UserHome slide open on output", .{});
    }

    /// Render the usersBar into the slide's card buffer at the slide's stock
    /// deck rect (full output). Re-render guarded by geometry + state_generation.
    pub fn userHomeRefresh(self: *Server, output: *Output) void {
        const tree = output.user_home_slide.tree orelse return;
        const deck = &output.deck;
        const idx = deck.findKind(.user_home) orelse {
            self.userHomeCloseOn(output);
            return;
        };
        const target = deck.targetForSlide(idx);
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
        const buf_w: i32 = @intCast(target.width);
        const buf_h: i32 = @intCast(target.height);
        const pos_x: i32 = target.x + box.x;
        const pos_y: i32 = target.y + box.y;
        if (buf_w <= 0 or buf_h <= 0) return;
        const geom_same = (buf_w == output.user_home_slide.card_last_w and
            buf_h == output.user_home_slide.card_last_h);
        const gen_same = (output.user_home_slide.bar.state_generation == output.user_home_slide.card_last_gen and
            self.home_widgets.network.generation == output.user_home_slide.card_last_net_gen);
        if (geom_same and gen_same and !output.user_home_slide.card_dirty and output.user_home_slide.card_buffer != null) {
            if (output.user_home_slide.card_buffer) |card| {
                output.user_home_slide.tree.?.node.setPosition(pos_x, pos_y);
                card.node.raiseToTop();
            }
            // The card is above the peek after a raise — put the content back.
            if (output.user_home_slide.peek_buffer) |peek_node| peek_node.node.raiseToTop();
            if (output.user_home_slide.face_buffer) |face_node| face_node.node.raiseToTop();
            self.overlay_tree.node.raiseToTop();
            return;
        }
        output.user_home_slide.card_last_w = buf_w;
        output.user_home_slide.card_last_h = buf_h;
        output.user_home_slide.card_last_gen = output.user_home_slide.bar.state_generation;
        output.user_home_slide.card_last_net_gen = self.home_widgets.network.generation;
        output.user_home_slide.card_dirty = false;
        // The pair paints from live producers: the clock formats itself and the
        // beacon is the live network widget. No second poller, no model snapshot
        // — a picture that reads its link at paint time.
        const buffer = users_bar_mod.renderToBuffer(&output.user_home_slide.bar, self.theme, buf_w, buf_h, scale, &self.home_widgets.network, &self.kw_weather) orelse return;
        if (output.user_home_slide.card_buffer) |old| old.node.destroy();
        const card = tree.createSceneBuffer(buffer) catch {
            wlr.Buffer.drop(buffer);
            return;
        };
        wlr.Buffer.drop(buffer);
        output.user_home_slide.card_buffer = card;
        card.setDestSize(buf_w, buf_h);
        tree.node.setPosition(pos_x, pos_y);
        card.node.raiseToTop();

        // THE GLIDE: focus moves the CONTENT, never the cell. One 16ms tick
        // while it runs, then silence — same law as the eyes timer.
        const focused_now = output.user_home_slide.bar.focused;
        if (focused_now != output.user_home_slide.peek_placed) {
            const from_i: f64 = @floatFromInt(users_bar_mod.displayIndex(output.user_home_slide.peek_placed));
            const to_i: f64 = @floatFromInt(users_bar_mod.displayIndex(focused_now));
            output.user_home_slide.peek_glide_from = output.user_home_slide.peek_placed;
            output.user_home_slide.peek_glide_start_ns = nowNs();
            output.user_home_slide.peek_glide_dir = if (to_i >= from_i) 1.0 else -1.0;
            output.user_home_slide.peek_placed = focused_now;
            self.peekGlideArm();
        }
        self.userHomePlacePeek(output, buf_w, buf_h, scale);
        // THE HOME FACE — above the bar, between the pair. Always armed while the
        // UserHome is open (it blinks on its own clock), never when it is closed.
        self.userHomePlaceFace(output, buf_w, buf_h, scale);
        self.eyeTimerArm();
        self.overlay_tree.node.raiseToTop();
    }

    /// The peek's CONTENT in the one centred cell. Always drawn: the app's name
    /// for every pill, the face for AI (ruling 2026-11-28: the eyes ARE the
    /// Assistant's peek). While the glide runs, the outgoing app and the
    /// incoming one are drawn as two layers in ONE buffer — a crossfade that
    /// also travels — so there is never a frame where the cell is empty.
    /// Re-uses the node when one exists — setBuffer, not destroy-and-recreate,
    /// so a 16ms tick does not churn scene nodes.
    fn userHomePlacePeek(self: *Server, output: *Output, buf_w: i32, buf_h: i32, scale: u32) void {
        const s = &output.user_home_slide;
        const tree = s.tree orelse return;
        const scale_f: f64 = @floatFromInt(scale);
        // peekRect speaks DEVICE px (the card's cairo surface); the scene node
        // speaks LAYOUT px. Convert once, here — the old eyes path mixed the two
        // units, which put the face in the wrong place on a scale-2 output.
        const peek = s.bar.peekRect(@as(f64, @floatFromInt(buf_w)) * scale_f, @as(f64, @floatFromInt(buf_h)) * scale_f, scale_f);
        const pw_log: i32 = @intFromFloat(@max(8.0, peek.w / scale_f));
        const ph_log: i32 = @intFromFloat(@max(8.0, peek.h / scale_f));
        const px: i32 = @intFromFloat(peek.x / scale_f);
        const py: i32 = @intFromFloat(peek.y / scale_f);
        const phase = eyePhaseNow();

        const now_focused = s.bar.focused;
        var layers: [2]users_bar_mod.PeekLayer = undefined;
        var n: usize = 0;
        if (s.peek_glide_from) |outgoing| {
            const elapsed_ms = @as(f64, @floatFromInt(nowNs() -| s.peek_glide_start_ns)) / 1_000_000.0;
            const t = easeOutCubic(elapsed_ms / PEEK_GLIDE_MS);
            if (t >= 1.0) {
                s.peek_glide_from = null; // settle: the single-layer path below draws the rest state
            } else {
                layers[0] = .{ .app = outgoing, .alpha = (1.0 - t) * (1.0 - t), .dx = -s.peek_glide_dir * PEEK_GLIDE_DX * t };
                layers[1] = .{ .app = now_focused, .alpha = t, .dx = s.peek_glide_dir * PEEK_GLIDE_DX * (1.0 - t) };
                n = 2;
            }
        }
        if (n == 0) {
            layers[0] = .{ .app = now_focused, .alpha = 1.0, .dx = 0.0 };
            n = 1;
        }

        const buffer = users_bar_mod.renderPeekToBuffer(layers[0..n], phase, self.theme, pw_log, ph_log, scale) orelse return;

        if (s.peek_buffer) |node| {
            node.setBuffer(buffer);
            wlr.Buffer.drop(buffer);
            node.setDestSize(pw_log, ph_log);
            node.node.setPosition(px, py);
            node.node.raiseToTop();
            return;
        }
        const node = tree.createSceneBuffer(buffer) catch {
            wlr.Buffer.drop(buffer);
            return;
        };
        wlr.Buffer.drop(buffer);
        s.peek_buffer = node;
        node.setDestSize(pw_log, ph_log);
        node.node.setPosition(px, py);
        node.node.raiseToTop();
    }

    /// THE HOME FACE — Bob above the bar, centred between the two kwidgets and centred
    /// vertically in the band from the top of the screen to the CFC'd bar (Barticus,
    /// boot 34). Its own transparent node, re-rendered on the eyes tick, because it
    /// blinks: the card underneath is a static picture.
    fn userHomePlaceFace(self: *Server, output: *Output, buf_w: i32, buf_h: i32, scale: u32) void {
        _ = self;
        const s = &output.user_home_slide;
        const tree = s.tree orelse return;
        const rect = users_bar_mod.homeFaceRect(@as(f64, @floatFromInt(buf_w)), @as(f64, @floatFromInt(buf_h)));
        const fw_log: i32 = @intFromFloat(@max(8.0, rect.w));
        const fh_log: i32 = @intFromFloat(@max(8.0, rect.h));
        const fx: i32 = @intFromFloat(rect.x);
        const fy: i32 = @intFromFloat(rect.y);
        const phase = eyePhaseNow();
        const buffer = users_bar_mod.renderHomeFaceToBuffer(phase, fw_log, fh_log, scale) orelse return;

        if (s.face_buffer) |node| {
            node.setBuffer(buffer);
            wlr.Buffer.drop(buffer);
            node.setDestSize(fw_log, fh_log);
            node.node.setPosition(fx, fy);
            node.node.raiseToTop();
            return;
        }
        const node = tree.createSceneBuffer(buffer) catch {
            wlr.Buffer.drop(buffer);
            return;
        };
        wlr.Buffer.drop(buffer);
        s.face_buffer = node;
        node.setDestSize(fw_log, fh_log);
        node.node.setPosition(fx, fy);
        node.node.raiseToTop();
    }

    /// The butterfly clock: 2π per 60 seconds, DERIVED from CLOCK.MONOTONIC every
    /// time. No accumulator — a remembered phase drifts and dies across a
    /// suspend; a derived one cannot. Same cadence the old sacred butterfly used.
    fn eyePhaseNow() f64 {
        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(.MONOTONIC, &ts);
        const ns: u64 = @as(u64, @intCast(ts.sec)) * 1_000_000_000 + @as(u64, @intCast(ts.nsec));
        return @as(f64, @floatFromInt(ns % 60_000_000_000)) / 60_000_000_000.0 * 2.0 * std.math.pi;
    }

    fn handleEyeTimer(server: *@This()) c_int {
        server.eyeTick();
        return 0;
    }

    /// 10 fps. Refreshes the face and asks for one frame per live output. When no
    /// output has the bar open on AI it does NOT re-arm — the timer falls silent
    /// by itself. A tick that never stops is how a desktop loses a core.
    fn eyeTick(self: *Server) void {
        var did_work = false;
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (!output.user_home_slide.isOpen()) continue;
            const idx = output.deck.findKind(.user_home) orelse continue;
            const target = output.deck.targetForSlide(idx);
            if (target.width <= 0 or target.height <= 0) continue;
            const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
            // THE HOME FACE breathes whenever the UserHome is on the glass — it is the
            // centre of the top third, not a peek. The PEEK's face still only redraws
            // while AI is the focused pill (every other peek is a static name already
            // painted into its buffer).
            self.userHomePlaceFace(output, @intCast(target.width), @intCast(target.height), scale);
            if (output.user_home_slide.bar.focused == .ai and
                output.user_home_slide.peek_glide_from == null)
            {
                // The glide owns the peek buffer while it runs (it draws both layers);
                // a 10fps face painted over it would kill the crossfade.
                self.userHomePlacePeek(output, @intCast(target.width), @intCast(target.height), scale);
                self.ft_eyes += 1;
            }
            output.wlr_output.scheduleFrame();
            did_work = true;
        }
        if (did_work) self.eyeTimerArm();
    }

    fn eyeTimerArm(self: *Server) void {
        if (self.eye_timer == null) {
            const event_loop = self.wl_server.getEventLoop();
            self.eye_timer = event_loop.addTimer(*@This(), handleEyeTimer, self) catch |err| {
                std.log.err("KidulWM: eyes timer: {}", .{err});
                return;
            };
        }
        self.eye_timer.?.timerUpdate(100) catch |err| std.log.err("KidulWM: eyes timer arm: {}", .{err});
    }

    fn handlePeekGlideTimer(server: *@This()) c_int {
        server.peekGlideTick();
        return 0;
    }

    /// One tick of the peek glide at ~60fps. Draws both layers (outgoing and
    /// incoming) through userHomePlacePeek, which settles the state itself when
    /// the clock passes PEEK_GLIDE_MS. When nothing is gliding no output does
    /// work and the timer is NOT re-armed — a tick that never stops is how a
    /// desktop loses a core.
    fn peekGlideTick(self: *Server) void {
        var did_work = false;
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (!output.user_home_slide.isOpen()) continue;
            if (output.user_home_slide.peek_glide_from == null) continue;
            const idx = output.deck.findKind(.user_home) orelse continue;
            const target = output.deck.targetForSlide(idx);
            if (target.width <= 0 or target.height <= 0) continue;
            const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
            self.userHomePlacePeek(output, @intCast(target.width), @intCast(target.height), scale);
            output.wlr_output.scheduleFrame();
            did_work = true;
        }
        // Re-arm only while the glide is still running on some output.
        var still = false;
        var it2 = self.outputs.iterator(.forward);
        while (it2.next()) |output| {
            if (output.user_home_slide.peek_glide_from != null) still = true;
        }
        if (did_work and still) self.peekGlideArm();
    }

    fn peekGlideArm(self: *Server) void {
        if (self.peek_glide_timer == null) {
            const event_loop = self.wl_server.getEventLoop();
            self.peek_glide_timer = event_loop.addTimer(*@This(), handlePeekGlideTimer, self) catch |err| {
                std.log.err("KidulWM: peek glide timer: {}", .{err});
                return;
            };
        }
        self.peek_glide_timer.?.timerUpdate(16) catch |err| std.log.err("KidulWM: peek glide arm: {}", .{err});
    }

    fn userHomeCloseOn(self: *Server, output: *Output) void {
        _ = self;
        if (!output.user_home_slide.isOpen()) return;
        output.user_home_slide.tree.?.node.destroy();
        output.user_home_slide.tree = null;
        output.user_home_slide.card_buffer = null;
        output.user_home_slide.peek_buffer = null;
        output.user_home_slide.face_buffer = null;
        output.user_home_slide.peek_glide_from = null;
        output.user_home_slide.peek_placed = output.user_home_slide.bar.focused;
        output.user_home_slide.card_last_w = 0;
        output.user_home_slide.card_last_h = 0;
        output.user_home_slide.card_last_gen = std.math.maxInt(u32);
        output.user_home_slide.card_dirty = true;
        std.log.info("KidulWM: UserHome slide closed", .{});
    }

    /// Sign In slide (settings.md): focus-or-spawn, like the home slide (A7).
    /// At most one per row; never auto-respawned; standard quit destroys it.
    pub fn signinSlideFocusOrSpawn(self: *Server) void {
        const deck = self.spawnDeck();
        if (deck.overview_slide_open) {
            if (self.outputForDeck(deck)) |output| self.overviewSlideClose(output);
            deck.overview_slide_open = false;
            deck.empty_slot = .none;
        }
        self.focusOutputForDeck(deck);
        if (deck.findKind(.signin)) |idx| {
            deck.focusWindowByIndex(idx);
        } else {
            _ = deck.addCompositorSlide(.signin, 0, true);
            if (self.outputForDeck(deck)) |output| {
                self.signinSlideOpen(output);
            }
        }
        self.clearFocus();
        self.requestLayout();
    }

    /// Standard quit on the Sign In slide (A7): destroy it like any slide.
    pub fn signinSlideClose(self: *Server) void {
        const deck = self.currentDeck();
        if (deck.findKind(.signin) == null) return;
        if (self.outputForDeck(deck)) |output| {
            self.signinSlideCloseOn(output);
        }
        _ = deck.removeCompositorSlide(.signin);
        self.requestLayout();
    }

    /// Create the Sign In slide's scene tree on the output. Deck entry is
    /// created by the caller.
    fn signinSlideOpen(self: *Server, output: *Output) void {
        if (output.signin_slide.isOpen()) return;
        const tree = self.scene.tree.createSceneTree() catch return;
        output.signin_slide.tree = tree;
        tree.node.raiseToTop();
        self.signinSlideRefresh(output);
        std.log.info("KidulWM: Sign In slide open on output", .{});
    }

    /// Render the Sign In shell into the slide's card buffer at the slide's
    /// stock deck rect. Re-render guarded by geometry.
    pub fn signinSlideRefresh(self: *Server, output: *Output) void {
        const tree = output.signin_slide.tree orelse return;
        const deck = &output.deck;
        const idx = deck.findKind(.signin) orelse {
            self.signinSlideCloseOn(output);
            return;
        };
        const target = deck.targetForSlide(idx);
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
        const buf_w: i32 = @intCast(target.width);
        const buf_h: i32 = @intCast(target.height);
        const pos_x: i32 = target.x + box.x;
        const pos_y: i32 = target.y + box.y;
        if (buf_w <= 0 or buf_h <= 0) return;
        const geom_same = (buf_w == output.signin_slide.card_last_w and
            buf_h == output.signin_slide.card_last_h);
        const gen_same = (output.signin_slide.bar.state_generation == output.signin_slide.card_last_gen);
        if (geom_same and gen_same and !output.signin_slide.card_dirty and output.signin_slide.card_buffer != null) {
            if (output.signin_slide.card_buffer) |card| {
                output.signin_slide.tree.?.node.setPosition(pos_x, pos_y);
                card.node.raiseToTop();
            }
            self.overlay_tree.node.raiseToTop();
            return;
        }
        output.signin_slide.card_last_w = buf_w;
        output.signin_slide.card_last_h = buf_h;
        output.signin_slide.card_last_gen = output.signin_slide.bar.state_generation;
        output.signin_slide.card_dirty = false;
        const buffer = signin_mod.renderToBuffer(&output.signin_slide.bar, self.theme, buf_w, buf_h, scale) orelse return;
        if (output.signin_slide.card_buffer) |old| old.node.destroy();
        const card = tree.createSceneBuffer(buffer) catch {
            wlr.Buffer.drop(buffer);
            return;
        };
        wlr.Buffer.drop(buffer);
        output.signin_slide.card_buffer = card;
        card.setDestSize(buf_w, buf_h);
        tree.node.setPosition(pos_x, pos_y);
        card.node.raiseToTop();
        self.overlay_tree.node.raiseToTop();
    }

    fn signinSlideCloseOn(self: *Server, output: *Output) void {
        if (!output.signin_slide.isOpen()) return;
        output.signin_slide.tree.?.node.destroy();
        output.signin_slide.tree = null;
        output.signin_slide.card_buffer = null;
        output.signin_slide.card_last_w = 0;
        output.signin_slide.card_last_h = 0;
        output.signin_slide.card_last_gen = std.math.maxInt(u32);
        output.signin_slide.card_dirty = true;
        // A slide closed mid-proof leaves an orphaned cue — cancel it, and
        // release any entry-slide freeze (a prompt left by closing, not by ↑).
        self.homesGateCancel();
        self.setTentaclesFrozen(output, false);
        std.log.info("KidulWM: Sign In slide closed", .{});
    }

    /// INPUT LAW (settings.md) on the Sign In slide, two doors. Pill level: ←→
    /// switches Residents / KidulCrew (HARD STOPS), ↓ descends. Residents
    /// list: ↑↓ walks names, → consents (key prompt), ↑ at the top / ← / Esc
    /// ascend. KidulCrew: ↓ steps straight into the key prompt. Prompt: ↑ /
    /// ← / Esc back out — "dip your toe in", nothing commits until the key
    /// does. Mirrors userHomeKey: keys reach the slide only while it is the
    /// focused centre slide. Unconsumed keys fall through.
    pub fn signinSlideKey(self: *Server, sym: @import("xkbcommon").Keysym) bool {
        const xkb = @import("xkbcommon");
        const deck = self.currentDeck();
        if (deck.findKind(.signin) == null) return false;
        if (deck.empty_slot != .none) return false;
        if (deck.focused_index >= deck.slides.items.len) return false;
        if (deck.slides.items[deck.focused_index].kind != .signin) return false;
        var out_opt: ?*Output = null;
        {
            var it = self.outputs.iterator(.forward);
            while (it.next()) |o| {
                if (&o.deck == deck) {
                    out_opt = o;
                    break;
                }
            }
        }
        const out = out_opt orelse return false;
        if (!out.signin_slide.isOpen()) return false;

        // Claim ceremony (build order 3): while a claim candidate is up, the
        // claim ladder owns the keys — the two-door ladder is inert (empty roster).
        if (out.signin_slide.bar.inClaim()) {
            return self.signinClaimKey(out, sym);
        }

        switch (sym) {
            xkb.Keysym.Left => {
                _ = out.signin_slide.bar.moveLeft();
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Right => {
                _ = out.signin_slide.bar.moveRight();
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Up => {
                _ = out.signin_slide.bar.moveUp();
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Down => {
                _ = out.signin_slide.bar.moveDown();
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Return, xkb.Keysym.KP_Enter => {
                _ = out.signin_slide.bar.confirm();
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Escape => {
                _ = out.signin_slide.bar.back();
                self.signinSlideRefresh(out);
            },
            else => return false,
        }
        // KUSHD ROUTE: reconcile the cue with the bar level after every move.
        // Entering .prompt arms the proof; backing out cancels it.
        self.homesSyncGate(out);
        return true;
    }

    /// INPUT LAW (build order 3) on the claim ceremony. The claim ladder owns
    /// ←→ (walk letters / step the fill bar / flip the consent ball), Enter
    /// (drop a letter / advance / commit-or-cancel), Esc (step back a stage),
    /// and letter/digit keysyms (the keyboard path, writing the SAME name field
    /// / setting an exact %). Mirrors signinSlideKey: entries route here only
    /// while inClaim() is true and the slide is the focused centre slide.
    fn signinClaimKey(self: *Server, out: *Output, sym: @import("xkbcommon").Keysym) bool {
        const xkb = @import("xkbcommon");
        const bar = &out.signin_slide.bar;

        switch (sym) {
            xkb.Keysym.Left => {
                _ = bar.claimMove(-1);
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Right => {
                _ = bar.claimMove(1);
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Return, xkb.Keysym.KP_Enter => {
                switch (bar.claimConfirm()) {
                    .none => {},
                    .cancel => {
                        // consent default-cancel: back to the size stage, no carve.
                        _ = bar.claimBack();
                    },
                    .commit => {
                        // Fire the carve (build order step 4) — wired next cut.
                        // For now the surface has no consumer; this is the seam.
                        std.log.info("KidulWM: claim commit — name={s} size={d}% (carve wiring is step 4)", .{ bar.name_buf[0..bar.name_len], bar.size_pct });
                        _ = bar.claimBack();
                    },
                }
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.Escape, xkb.Keysym.Up => {
                _ = bar.claimBack();
                self.signinSlideRefresh(out);
            },
            xkb.Keysym.BackSpace => {
                if (bar.claim_stage == .name and bar.nameBackspace()) {
                    self.signinSlideRefresh(out);
                }
                // else: fall through to no-op (not swallowed elsewhere)
                return false;
            },
            else => {
                // The keyboard path: letters/space append to the name field,
                // digits on the size stage type an exact %.
                const v: u32 = @backingInt(sym);
                if (bar.claim_stage == .name) {
                    if ((v >= @as(u32, 'a') and v <= @as(u32, 'z')) or
                        (v >= @as(u32, 'A') and v <= @as(u32, 'Z')) or
                        v == @as(u32, ' '))
                    {
                        if (bar.nameChar(@intCast(v & 0xff))) {
                            self.signinSlideRefresh(out);
                            return true;
                        }
                        return false;
                    }
                } else if (bar.claim_stage == .size) {
                    if (v >= @as(u32, '0') and v <= @as(u32, '9')) {
                        const digit: u8 = @intCast(v - @as(u32, '0'));
                        if (bar.pctDigit(digit)) {
                            self.signinSlideRefresh(out);
                            return true;
                        }
                        return false;
                    }
                }
                return false;
            },
        }
        return true;
    }

    /// KUSHD ROUTE (settings.md step 3): reconcile the gate cue with the Sign In
    /// bar's level. The slide never owns the gate — on .prompt entry it cues
    /// kushd ("homes-gate") and reads the verdict back on the same connection;
    /// on exit it cancels any in-flight proof and resets to "waiting".
    fn homesSyncGate(self: *Server, out: *Output) void {
        if (out.signin_slide.bar.level == .prompt) {
            if (out.signin_slide.bar.verdict == .waiting and self.gate_fd < 0) {
                self.homesGateCue(out);
            }
            // Entry-slide freeze: entering "tap your kidulKey" freezes the data
            // tentacles (house lights down). Face + organs survive.
            self.setTentaclesFrozen(out, true);
        } else {
            self.homesGateCancel();
            self.setTentaclesFrozen(out, false);
            out.signin_slide.bar.resetVerdict();
        }
    }

    /// Connect to kushd's cue socket, send "homes-gate", and register a readable
    /// event source for the verdict. Fail-safe: on any connect/write/register
    /// failure the bar stays "waiting" (kushd not up yet — nothing to prove).
    fn homesGateCue(self: *Server, out: *Output) void {
        if (self.gate_fd >= 0) return; // already cued
        const path: []const u8 = blk: {
            if (std.c.getenv("KUSH_SOCK")) |s|
                break :blk std.mem.span(s);
            break :blk "/tmp/kushd.sock";
        };
        const fd: linux.fd_t = @intCast(linux.socket(linux.AF.UNIX, linux.SOCK.STREAM | linux.SOCK.CLOEXEC, 0));
        if (fd < 0) return;
        var addr: linux.sockaddr.un = .{ .family = linux.AF.UNIX, .path = @splat(0) };
        if (path.len >= addr.path.len) {
            _ = linux.close(fd);
            return;
        }
        @memcpy(addr.path[0..path.len], path);
        if (linux.connect(fd, @ptrCast(&addr), @sizeOf(linux.sockaddr.un)) != 0) {
            _ = linux.close(fd);
            return; // kushd not up — no proof possible, stay waiting
        }
        const cue = "homes-gate\n";
        const wn = linux.write(fd, cue.ptr, cue.len);
        if (@as(isize, @bitCast(wn)) <= 0) {
            _ = linux.close(fd);
            return;
        }
        self.gate_source = self.wl_server.getEventLoop().addFd(*Server, fd, .{ .readable = true }, handleGateReadable, self) catch {
            _ = linux.close(fd);
            return;
        };
        self.gate_fd = fd;
        self.gate_buf_len = 0;
        self.gate_output = out;
        std.log.info("KidulWM: Sign In gate cued to kushd", .{});
    }

    /// Cancel an in-flight proof (slide backed out / closed before the verdict).
    fn homesGateCancel(self: *Server) void {
        if (self.gate_source) |s| {
            s.remove();
            self.gate_source = null;
        }
        if (self.gate_fd >= 0) {
            _ = linux.close(self.gate_fd);
            self.gate_fd = -1;
        }
        self.gate_buf_len = 0;
        self.gate_output = null;
    }

    /// Entry-slide freeze (re-seat slice 3): transition-gated sender. Only the
    /// actual edge (prompt entered / left) hits the wire; kushd's SIGSTOP/SIGCONT
    /// are idempotent, so a duplicate would be harmless but noisy.
    fn setTentaclesFrozen(self: *Server, out: *Output, on: bool) void {
        if (self.tentacles_frozen == on) return;
        self.tentacles_frozen = on;
        self.sendFreezeCue(on);
        if (on) {
            // House lights down: fade the dim in over the frozen deck.
            self.dimEnsure(out);
            if (self.dim_buffer != null and self.dim_phase != .on) {
                self.dim_phase = .fading_in;
                self.dim_start_us = animation.nowUs();
                out.wlr_output.scheduleFrame();
            }
        } else {
            // Lights back up: fade the dim out, then destroy it at rest.
            if (self.dim_buffer != null) {
                self.dim_phase = .fading_out;
                self.dim_start_us = animation.nowUs();
                out.wlr_output.scheduleFrame();
            }
        }
    }

    /// Fire-and-forget "freeze"/"thaw" to kushd's cue socket. No verdict readback
    /// (unlike the gate) — the freeze just needs to land. Fail-safe: kushd down
    /// means nothing to freeze (the tentacles aren't seated yet).
    fn sendFreezeCue(_: *Server, on: bool) void {
        const path: []const u8 = blk: {
            if (std.c.getenv("KUSH_SOCK")) |s| break :blk std.mem.span(s);
            break :blk "/tmp/kushd.sock";
        };
        const fd: linux.fd_t = @intCast(linux.socket(linux.AF.UNIX, linux.SOCK.STREAM | linux.SOCK.CLOEXEC, 0));
        if (fd < 0) return;
        defer _ = linux.close(fd);
        var addr: linux.sockaddr.un = .{ .family = linux.AF.UNIX, .path = @splat(0) };
        if (path.len >= addr.path.len) return;
        @memcpy(addr.path[0..path.len], path);
        if (linux.connect(fd, @ptrCast(&addr), @sizeOf(linux.sockaddr.un)) != 0) return;
        const cue: []const u8 = if (on) "freeze\n" else "thaw\n";
        _ = linux.write(fd, cue.ptr, cue.len);
        if (on) {
            std.log.info("KidulWM: data tentacles frozen", .{});
        } else {
            std.log.info("KidulWM: data tentacles thawed", .{});
        }
    }

    /// Entry-slide dim / frost (re-seat slice 3 + privacy guard): create the
    /// fullscreen translucent-black buffer (1x1 stretched, Fade-only law) above
    /// deck + peeks. Opacity starts at 0; tickDim ramps it in. TWO weights:
    ///   - public (not signed in)  -> 140/~55% black: the public frame is
    ///     safe to show dimmed (re-seat.md: "public = no personal data").
    ///   - signed-in (seat_signed_in) -> 235/~92% black FROST: heavy house-black,
    ///     the sensitive frame is unreadable through it, never legible.
    ///   The frost is BLACK (Barticus 2026-11-23, GSI: white is off-theme; black
    ///   fading in/out is the house specialty, least cost). No shader, no layer
    ///   stack — a heavier black IS the frost. Blank (255) remains the fail-safe
    ///   floor if cost ever demands it.
    fn dimEnsure(self: *Server, output: *Output) void {
        if (self.dim_buffer != null) return;
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        if (box.width <= 0 or box.height <= 0) return;
        const a: u8 = if (self.seat_signed_in) 235 else 140;
        const dim_px = [_]u8{ 0, 0, 0, a }; // ARGB32 LE: B,G,R,A
        const buf = DataBuffer.create(&dim_px, 1, 1, 4) catch return;
        const sb = self.scene.tree.createSceneBuffer(buf) catch {
            wlr.Buffer.drop(buf);
            return;
        };
        sb.setDestSize(box.width, box.height);
        sb.node.setPosition(box.x, box.y);
        sb.setOpacity(0.0);
        self.dim_buffer = sb;
        self.dim_output = output;
        self.dimZOrder();
    }

    /// Remove the dim node. Curtain law: at rest the overlay is GONE, not parked.
    fn dimDestroy(self: *Server) void {
        if (self.dim_buffer) |sb| {
            sb.node.destroy();
            self.dim_buffer = null;
        }
    }

    /// Re-assert entry-slide z-order: deck < overlay_tree(peeks) < dim < homes
    /// prompt. The prompt is the one living element; the peeks + deck sit under
    /// the dim. Called every frame while the dim is up (applyLayout re-raises
    /// overlay_tree, so the freeze must pin the dim + prompt back above it).
    fn dimZOrder(self: *Server) void {
        if (self.dim_buffer) |sb| {
            self.overlay_tree.node.raiseToTop();
            sb.node.raiseToTop();
            if (self.dim_output) |o| {
                if (o.signin_slide.tree) |ht| ht.node.raiseToTop();
            }
        }
    }

    /// Smoothstepped 0..1 over ~280ms (house-lights settle). Mirrors the
    /// fullscreen curtain's ramp (t*t*(3-2t)) so both fades share one language.
    fn dimProgress(self: *Server, now_us: u64) f64 {
        const duration_us: u64 = 280_000;
        const elapsed = now_us -| self.dim_start_us;
        var t: f64 = @as(f64, @floatFromInt(elapsed)) / @as(f64, @floatFromInt(duration_us));
        if (t >= 1.0) t = 1.0;
        return t * t * (3.0 - 2.0 * t);
    }

    /// Per-frame entry-slide dim driver. Called from handleFrame. Re-arms
    /// scheduleFrame while fading; at rest it only re-asserts z-order (a layout
    /// may have fired mid-freeze).
    fn tickDim(self: *Server, now_us: u64) void {
        switch (self.dim_phase) {
            .off => return,
            .on => {
                self.dimZOrder();
                return;
            },
            .fading_in => {
                self.dimZOrder();
                const p = self.dimProgress(now_us);
                if (self.dim_buffer) |sb| sb.setOpacity(@floatCast(p));
                if (p >= 1.0) {
                    self.dim_phase = .on;
                } else if (self.dim_output) |o| o.wlr_output.scheduleFrame();
            },
            .fading_out => {
                self.dimZOrder();
                const p = self.dimProgress(now_us);
                if (self.dim_buffer) |sb| sb.setOpacity(@floatCast(1.0 - p));
                if (p >= 1.0) {
                    self.dim_phase = .off;
                    self.dimDestroy();
                    self.dim_output = null;
                } else if (self.dim_output) |o| o.wlr_output.scheduleFrame();
            },
        }
    }

    fn handleGateReadable(_fd: c_int, _mask: wl.EventMask, server: *Server) c_int {
        _ = _fd;
        _ = _mask;
        server.homesGateDrain();
        return 0;
    }

    fn homesGateDrain(self: *Server) void {
        if (self.gate_fd < 0) return;
        const room = self.gate_buf.len - self.gate_buf_len;
        const rc = linux.read(self.gate_fd, self.gate_buf[self.gate_buf_len..].ptr, room);
        const n = switch (linux.errno(rc)) {
            .SUCCESS => rc,
            .AGAIN, .INTR => return,
            else => {
                self.homesGateFinish(.untrusted, "");
                return;
            },
        };
        if (n == 0) {
            // EOF without a verdict (kushd closed early) — fail-closed.
            self.homesGateFinish(.untrusted, "");
            return;
        }
        self.gate_buf_len += @intCast(n);
        if (std.mem.indexOfScalar(u8, self.gate_buf[0..self.gate_buf_len], '\n')) |nl| {
            const line = std.mem.trim(u8, self.gate_buf[0..nl], " \t\r");
            self.homesGateApply(line);
        }
    }

    fn homesGateApply(self: *Server, line: []const u8) void {
        if (std.mem.startsWith(u8, line, "TRUSTED role=")) {
            const role = line["TRUSTED role=".len..];
            // Privacy guard: any proved user means the seat is now signed-in.
            // Monotonic — once set, every later freeze frosts (personal data
            // may be on screen). This is the ONLY writer of the flag, and it
            // fires from the crypto-gated verdict on our own connection.
            self.seat_signed_in = true;
            self.homesGateFinish(.trusted, role);
        } else if (std.mem.startsWith(u8, line, "CLAIM key=")) {
            // Empty-roster first-tap (claim-carve ruling E): the slide renders
            // the claim ceremony entry ("welcome — claim your home"). NOT a
            // sign-in — the claimant has no home yet, no personal data is on
            // screen, so seat_signed_in must stay false until a real trusted
            // verdict (the post-claim proof, build order step 7) lands.
            self.homesGateFinish(.claim, "");
        } else {
            // "UNTRUSTED", "busy" (a proof already in flight), or anything else
            // -> no access this tap. Re-entering the prompt re-cues.
            self.homesGateFinish(.untrusted, "");
        }
    }

    fn homesGateFinish(self: *Server, v: signin_mod.Verdict, role: []const u8) void {
        if (self.gate_source) |s| {
            s.remove();
            self.gate_source = null;
        }
        if (self.gate_fd >= 0) {
            _ = linux.close(self.gate_fd);
            self.gate_fd = -1;
        }
        self.gate_buf_len = 0;
        const out = self.gate_output orelse return;
        self.gate_output = null;
        out.signin_slide.bar.setVerdict(v, role);
        self.signinSlideRefresh(out);
    }

    /// INPUT LAW (environment.md) on the usersBar: ←→ move focus between the apps
    /// (HARD STOPS), ↓/Enter = lazy-open the focused app, Esc = hard stop at
    /// the top. Mirrors mediaSlideKey: keys reach the usersBar only while it is the
    /// focused centre slide. Unconsumed keys fall through — nothing swallowed.
    pub fn userHomeKey(self: *Server, sym: @import("xkbcommon").Keysym) bool {
        const xkb = @import("xkbcommon");
        const deck = self.currentDeck();
        if (deck.findKind(.user_home) == null) return false;
        if (deck.empty_slot != .none) return false;
        if (deck.focused_index >= deck.slides.items.len) return false;
        if (deck.slides.items[deck.focused_index].kind != .user_home) return false;
        var out_opt: ?*Output = null;
        {
            var it = self.outputs.iterator(.forward);
            while (it.next()) |o| {
                if (&o.deck == deck) {
                    out_opt = o;
                    break;
                }
            }
        }
        const out = out_opt orelse return false;
        if (!out.user_home_slide.isOpen()) return false;

        switch (sym) {
            xkb.Keysym.Left => {
                _ = out.user_home_slide.bar.moveFocus(-1);
                self.userHomeRefresh(out);
            },
            xkb.Keysym.Right => {
                _ = out.user_home_slide.bar.moveFocus(1);
                self.userHomeRefresh(out);
            },
            xkb.Keysym.Down, xkb.Keysym.Return, xkb.Keysym.KP_Enter => {
                // LAZY-OPEN: Sign In is a compositor slide (open it); the rest
                // cue an app. AI cues kushd (the door is the owner's, so the
                // face must not fork it), Library cues kmedia, Search spawns
                // the browser. Games is not built yet — no-op.
                if (out.user_home_slide.bar.focused == .signin) {
                    self.signinSlideFocusOrSpawn();
                } else switch (out.user_home_slide.bar.focused) {
                    // THE ASSISTANT — cue the usher, which seats `kassistant`
                    // (bill.kush: plain ktty, class user). Hermes is NOT on this
                    // drive (Barticus 2026-11-28): the door is a terminal and the
                    // agent lives on the workstation, reached later over ssh. The
                    // face never forks it: a fork would inherit the conductor.
                    .ai => self.cueKushd("kassistant"),
                    .search => self.spawnCommand("/usr/local/bin/launch-kbrowser.sh"),
                    .library => self.spawnCommand("/usr/local/bin/kmedia"),
                    else => {},
                }
            },
            xkb.Keysym.Up => {
                // Kidul Flow: ↑ from UserHome returns to KidulHome — the empty
                // slot before the usersBar. focusPrev from index 0 lands on
                // .before_first and clears focus (no client window to focus).
                self.focusPrev();
            },
            xkb.Keysym.Escape => {
                // Top level — hard stop, nothing to back out of.
            },
            else => return false,
        }
        return true;
    }

    /// ONE PLAYER PER SESSION (law: media-is-a-slide.md ruling 3). CARD 2b
    /// slice 4: the one player is kplayd, out of process — close whatever it
    /// has open before a new 'open' lands (take-over, granny-simple).
    fn kplayCloseAny(self: *Server) void {
        // Prefer an already-connected client (video slide owns one); else
        // a short-lived connection just for the close verb.
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |o| {
            if (o.video_kplay_client) |*kc| {
                kc.close() catch {};
                return;
            }
        }
        if (kplay_client_mod.KplayClient.connect(self.allocator)) |kc0| {
            var kc = kc0;
            defer kc.destroy();
            kc.close() catch {};
        } else |_| {}
    }

    /// kplay.sock 'open <path>' — start playback in kplayd (video spawns its
    /// shell; music is headless). Logged for the harness evidence line.
    pub fn kplayOpen(self: *Server, path: []const u8) void {
        if (path.len == 0) return;
        self.video_is_live = false; // a FILE can park; a live rail cannot (§3)
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |o| {
            if (o.video_kplay_client) |*kc| {
                kc.open(path) catch |err| {
                    std.log.warn("[kplay] open failed via slide client: {s}", .{@errorName(err)});
                };
                std.log.info("[kplay] open sent (slide client): {s}", .{path});
                return;
            }
        }
        if (kplay_client_mod.KplayClient.connect(self.allocator)) |kc0| {
            var kc = kc0;
            defer kc.destroy();
            std.log.info("[kplay] open sent: {s}", .{path});
            kc.open(path) catch |err| {
                std.log.warn("[kplay] open reply err: {s}", .{@errorName(err)});
                return;
            };
        } else |err| {
            std.log.warn("[kplay] connect failed (kplayd down?): {s}", .{@errorName(err)});
        }
    }

    /// kplay.sock 'open_live <url> <key>' — start LIVE playback. The URL is
    /// the channel's stream, key is the stable channel id (watch-state key).
    /// This is the ONLY door that engages kplayd's live handling (reconnect,
    /// watchdog, PTS-discontinuity recovery); `open` must never be used for
    /// TV. Logged for the harness evidence line.
    pub fn kplayOpenLive(self: *Server, url: []const u8, key: []const u8) void {
        if (url.len == 0) return;
        self.video_is_live = true; // live: retire DROPS the rail, never parks (§3)
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |o| {
            if (o.video_kplay_client) |*kc| {
                kc.openLive(url, key) catch |err| {
                    std.log.warn("[kplay] open_live failed via slide client: {s}", .{@errorName(err)});
                };
                std.log.info("[kplay] open_live sent (slide client): {s} ({s})", .{ url, key });
                return;
            }
        }
        if (kplay_client_mod.KplayClient.connect(self.allocator)) |kc0| {
            var kc = kc0;
            defer kc.destroy();
            std.log.info("[kplay] open_live sent: {s} ({s})", .{ url, key });
            kc.openLive(url, key) catch |err| {
                std.log.warn("[kplay] open_live reply err: {s}", .{@errorName(err)});
                return;
            };
        } else |err| {
            std.log.warn("[kplay] connect failed (kplayd down?): {s}", .{@errorName(err)});
        }
    }

    /// Toggle pause via kplay.sock. One player one truth = kplay.sock status;
    /// v1 flips the mirrored cached state optimistically (Granny law).
    pub fn kplayTogglePause(self: *Server) void {
        const do_resume = !self.media_player.cached.playing;
        if (kplay_client_mod.KplayClient.connect(self.allocator)) |kc0| {
            var kc = kc0;
            defer kc.destroy();
            if (do_resume) {
                kc.unpause() catch {};
            } else {
                kc.pause() catch {};
            }
        } else |_| {}
        if (self.media_player.cached.available) {
            self.media_player.cached.playing = do_resume;
        }
    }

    /// Relative seek via kplay.sock 'seek_rel <seconds>'.
    pub fn kplaySeekRel(self: *Server, seconds: f64) void {
        if (kplay_client_mod.KplayClient.connect(self.allocator)) |kc0| {
            var kc = kc0;
            defer kc.destroy();
            kc.seekRel(seconds) catch |err| {
                std.log.warn("[kplay] seek_rel failed: {s}", .{@errorName(err)});
            };
        } else |_| {}
    }

    /// Stop via kplay.sock 'close' + clear the now-playing mirror. If the video
    /// is fullscreen, exit fullscreen FIRST (fade out + teardown, sound dies)
    /// — STOP is a quit, so the stage must be yielded, not held by the curtain.
    pub fn kplayStop(self: *Server) void {
        if (self.video_fullscreen) {
            self.videoFullscreenExit();
            return;
        }
        self.kplayCloseAny();
        self.media_player.clearNowPlaying();
    }

    /// Toggle the media player slide (TASKCARD-3 stage 3): the player is a
    /// NORMAL compositor-owned app slide in the deck. Open = focus it if
    /// this row has one, else spawn one at index 0 (A5 boot also spawns it).
    /// Close = destroy it through the stock path — NO return-index
    /// bookkeeping; the deck settles back naturally.
    pub fn mediaSlideToggle(self: *Server) void {
        const deck = self.spawnDeck();
        if (deck.findKind(.media_player) != null) {
            // fullscreen.md: closing the card = QUIT. Exit fullscreen FIRST
            // (fade out + teardown, sound dies) — the same guard mediaSlideClose
            // and handleAction use. Without it, ESC on a fullscreen video removed
            // the card but left the curtain + kplay surface holding the stage
            // (black screen, deck buried, verdict 121).
            if (self.video_fullscreen) self.videoFullscreenExit();
            // Close in THIS deck (the cursor's stage), not currentDeck — a
            // toggle must be symmetric with where it opened.
            if (self.outputForDeck(deck)) |output| {
                self.mediaSlideCloseOn(output);
            }
            _ = deck.removeCompositorSlide(.media_player);
            self.requestLayout();
            return;
        }
        // Spawn: land right of the focused slide and become focused, pushing
        // the former focus LEFT (same as addWindow). The home slide is the
        // ONLY far-left (index 0) resident — the media player is a normal
        // slide, not a far-left sibling.
        if (deck.overview_slide_open) {
            if (self.outputForDeck(deck)) |output| self.overviewSlideClose(output);
            deck.overview_slide_open = false;
            deck.empty_slot = .none;
        }
        self.focusOutputForDeck(deck);
        const insert_at = @min(deck.focused_index + 1, deck.slides.items.len);
        _ = deck.addCompositorSlide(.media_player, insert_at, false);
        if (self.outputForDeck(deck)) |output| {
            self.mediaSlideOpen(output);
        }
        self.clearFocus();
        self.requestLayout();
    }

    /// Focus the media player slide (spawn if missing) — the
    /// media_card_toggle redirect target.
    pub fn mediaSlideFocusOrSpawn(self: *Server) void {
        const deck = self.spawnDeck();
        if (deck.findKind(.media_player)) |idx| {
            deck.focusWindowByIndex(idx);
            self.clearFocus();
            self.requestLayout();
            return;
        }
        self.mediaSlideToggle();
    }

    /// C2 Phase 1.1: the media card is the kmedia CLIENT (an .app slide).
    /// Focus-or-spawn: if a kmedia client slide already exists on the spawn
    /// row, focus it (wall state survives, no rescan); else spawn the client —
    /// its toplevel auto-seats as an .app slide via handleNewXdgToplevel.
    /// media.zig + the fullscreen-video machinery stay wired but unreachable
    /// from the toggle — they retire in phase 3.
    pub fn mediaCardToggle(self: *Server) void {
        const deck = self.spawnDeck();
        for (deck.slides.items, 0..) |slide, idx| {
            if (self.windowById(slide.window_id)) |window| {
                if (std.mem.eql(u8, window.app_id.asSlice(), "com.kidulworks.kmedia")) {
                    deck.focusWindowByIndex(idx);
                    self.clearFocus();
                    self.requestLayout();
                    return;
                }
            }
        }
        self.spawnCommand("/usr/local/bin/kmedia");
    }

    /// Destroy the media player slide: stock removeWindow path; focus
    /// settles on the neighbor — NO return-index bookkeeping. If the video is
    /// fullscreen, exit fullscreen first (fade out + teardown, sound dies).
    pub fn mediaSlideClose(self: *Server) void {
        if (self.video_fullscreen) self.videoFullscreenExit();
        const deck = self.currentDeck();
        if (deck.findKind(.media_player) == null) return;
        if (self.outputForDeck(deck)) |output| {
            self.mediaSlideCloseOn(output);
        }
        _ = deck.removeCompositorSlide(.media_player);
        self.requestLayout();
    }

    fn mediaSlideOpen(self: *Server, output: *Output) void {
        // SCENE LOCK: reachable from the IPC thread (media_card_toggle).
        while (!self.scene_mutex.tryLock()) std.atomic.spinLoopHint();
        defer self.scene_mutex.unlock();
        if (output.media_slide.isOpen()) return;
        // Reopen-lands-on-the-card LAW (Barticus, 2026-09-12): the widget IS
        // the card reference (cached title/art/selection), so keep it alive
        // across destroy/respawn while its music lives (out of process in
        // kplayd — the widget only mirrors now-playing state).
        const keep_widget = output.media_slide.widget_ready and
            output.media_slide.widget.is_music;
        if (output.media_slide.widget_ready and !keep_widget) {
            output.media_slide.widget.deinit();
            output.media_slide.widget = media_mod.MediaWidget.init(self.allocator);
        }
        const tree = self.scene.tree.createSceneTree() catch return;
        output.media_slide.tree = tree;
        tree.node.raiseToTop();
        self.overlay_tree.node.raiseToTop();
        self.mediaSlideRefresh(output);
        std.log.info("KidulWM: media player slide open on output", .{});
    }

    /// (Re)render the media widget into the slide's card buffer at the
    /// slide's stock deck rect. Called on open and whenever the widget's
    /// state_generation moves.
    pub fn mediaSlideRefresh(self: *Server, output: *Output) void {
        const tree = output.media_slide.tree orelse return;
        const deck = &output.deck;
        const widget = output.media_slide.ensureWidget(self.allocator);
        const idx = deck.findKind(.media_player) orelse {
            // The deck entry died but the scene tree lives — teardown.
            self.mediaSlideCloseOn(output);
            return;
        };
        const target = deck.targetForSlide(idx);
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        const scale: u32 = @intFromFloat(@max(1.0, output.wlr_output.scale));
        const buf_w: i32 = @intCast(target.width);
        const buf_h: i32 = @intCast(target.height);
        const pos_x: i32 = target.x + box.x;
        const pos_y: i32 = target.y + box.y;
        if (buf_w <= 0 or buf_h <= 0) return;
        // CHROME LAW (amended 2026-10-13): full-bleed = the media slide's own
        // rect fills the output (same geometry test as window chrome), so it
        // renders edge-to-edge with no self-drawn frame. Split/gap inset = the
        // frame returns. Uses the media slide's own target, NOT the focused
        // slide (the media card may render as a peek while unfocused).
        const full_bleed = target.width >= deck.width and target.height >= deck.height;
        // CARD REPAINT GUARD (verdict 17, 2026-09-12): applyLayout fires on
        // every layout event (window commit, focus change, etc.) while the
        // slide is open. renderToBuffer allocates a 33 MB ARGB32 cairo surface
        // each call; rapid re-fires pile up simultaneous GPU-held bufs →
        // 20-35 MB/s RSS growth in the prewarm window (active=false) → OOM.
        // Skip when geometry is unchanged AND no widget mutation has dirtied
        // the content. card_dirty is set on open, on key mutations in
        // mediaSlideKey, and on mediaSlideRefresh callers that know content
        // changed (art load, play stop, etc.).
        const geom_same = (buf_w == output.media_slide.card_last_w and
            buf_h == output.media_slide.card_last_h);
        const gen_same = (widget.state_generation == output.media_slide.card_last_gen);
        if (geom_same and gen_same and !output.media_slide.card_dirty and output.media_slide.card_buffer != null) {
            // Position may have changed even if size is the same (deck walk).
            if (output.media_slide.card_buffer) |card| {
                output.media_slide.tree.?.node.setPosition(pos_x, pos_y);
                card.node.raiseToTop();
            }
            self.overlay_tree.node.raiseToTop();
            return;
        }
        output.media_slide.card_last_w = buf_w;
        output.media_slide.card_last_h = buf_h;
        output.media_slide.card_last_gen = widget.state_generation;
        output.media_slide.card_dirty = false;
        const buffer = media_slide_mod.renderToBuffer(widget, self.theme, buf_w, buf_h, scale, full_bleed) orelse return;
        if (output.media_slide.card_buffer) |old| old.node.destroy();
        const card = tree.createSceneBuffer(buffer) catch {
            wlr.Buffer.drop(buffer);
            return;
        };
        // createSceneBuffer locks the buffer (refcount +1). Release the
        // creator's reference so the scene node holds the ONLY ref and
        // node-destroy actually frees the ~27MB pixel data. Missing this drop
        // is the per-cycle media-slide retention leak (uprobe-pinned 2026-09-29).
        wlr.Buffer.drop(buffer);
        output.media_slide.card_buffer = card;
        // The buffer was rendered at physical pixels (target × scale) for
        // crispness; the scene graph shows buffers 1:1 by default, which
        // blows the card up by the output scale on HiDPI (the "huge media
        // player, top-left corner only" bug). Pin the display size back to
        // the logical target rect.
        card.setDestSize(buf_w, buf_h);
        tree.node.setPosition(pos_x, pos_y);
        card.node.raiseToTop();
        // Not playing: the overlay tree (bands) sits above the slide.
        self.overlay_tree.node.raiseToTop();
    }

    fn mediaSlideCloseOn(self: *Server, output: *Output) void {
        // SCENE LOCK: this can run on the IPC thread; the render thread may
        // be mid-draw on the same nodes (2026-09-06 pixman abort).
        while (!self.scene_mutex.tryLock()) std.atomic.spinLoopHint();
        defer self.scene_mutex.unlock();
        if (!output.media_slide.isOpen()) return;
        // CARD 2b slice 4: closing the media slide never crashes — there is
        // nothing in-process to tear down. Playback (if any) lives in kplayd;
        // a video slide close sends the 'close' verb on its own path.
        // Destroy the card buffer node FIRST (leaking it left a stale frame
        // on screen — the "quit not clearing" bug), then the tree.
        if (output.media_slide.card_buffer) |buf| buf.node.destroy();
        output.media_slide.tree.?.node.destroy();
        output.media_slide.tree = null;
        output.media_slide.card_buffer = null;
        std.log.info("KidulWM: media player slide closed", .{});
    }

    // ── CARD 2b slice 1: internal client smoke test ────────────────────

    /// Lazily create the compositor's own Wayland client (socketpair →
    /// wl_client_create + connect_to_fd → registry roundtrip). One per
    /// server lifetime; slice 2 (slide lifecycle) will call this on first
    /// video-slide spawn.
    pub fn ensureInternalClient(self: *Server) !*@import("ipc/internal_client.zig").InternalClient {
        const ic_mod = @import("ipc/internal_client.zig");
        if (self.internal_client) |ic| return ic;
        const ic = try ic_mod.InternalClient.create(self.allocator, self.wl_server);
        self.internal_client = ic;
        return ic;
    }

    /// Boot smoke test (KIDULWM_INTERNAL_CLIENT_TEST=1): create the
    /// internal client, spawn one host toplevel, export it, and log the
    /// handle. Proves the socketpair handshake + registry + exporter
    /// end-to-end inside the live compositor.
    fn runInternalClientSmokeTest(self: *Server) void {
        const ic_mod = @import("ipc/internal_client.zig");
        const ic = self.ensureInternalClient() catch |err| {
            std.log.err("KidulWM: [2b-smoke] internal client FAILED: {s}", .{@errorName(err)});
            return;
        };
        const host = ic_mod.HostSurface.create(ic, "com.kidulworks.video-slide-host", "kplay host (smoke)") catch |err| {
            std.log.err("KidulWM: [2b-smoke] host surface export FAILED: {s}", .{@errorName(err)});
            return;
        };
        std.log.info("KidulWM: [2b-smoke] export handle = {s}", .{host.handle.?});
        host.destroy();
        std.log.info("KidulWM: [2b-smoke] PASS (client up, exported, handle received, torn down)", .{});
    }

    // ── Fullscreen video — a MODE the card enters and leaves (fullscreen.md) ──

    /// Output whose focused deck slot is the kmedia CLIENT — the media card
    /// since C2/R2. The client plays by opening kplayd itself, so the WM never
    /// hears a media_play verb; a kplay toplevel mapping over this output IS
    /// the play handoff. Null when no client card owns a stage.
    pub fn outputHostingKmedia(self: *Server) ?*Output {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            const deck = &output.deck;
            if (deck.empty_slot != .none) continue;
            if (deck.focused_index >= deck.slides.items.len) continue;
            const slide = deck.slides.items[deck.focused_index];
            if (slide.kind != .app) continue;
            const w = self.windowById(slide.window_id) orelse continue;
            if (std.mem.startsWith(u8, w.app_id.asSlice(), "com.kidulworks.kmedia")) return output;
        }
        return null;
    }

    /// Enter fullscreen mode (deferred via pending_video_spawn so the host
    /// surface + internal-client pump never re-enter readClient's parse loop).
    /// The card stays a normal focused slide and does NOT move; a black
    /// curtain fades the deck + peeks to black, then kplayd's surface fades in
    /// edge-to-edge over it. Idempotent — a second enter while fullscreen is a
    /// no-op (one player, one fullscreen).
    pub fn videoFullscreenEnter(self: *Server, output: *Output) void {
        if (self.video_fullscreen) return;
        self.video_exit_mode = .quit;
        // RESUME, NOT RESPAWN (app-node.md §5): a parked stream is unpaused where
        // it stopped. No autoplay — the press that got here is the play press.
        if (self.video_parked) {
            if (output.video_kplay_client) |*kc| {
                if (kc.unpause()) |_| {
                    self.video_parked = false;
                    self.video_fullscreen = true;
                    self.video_fullscreen_output = output;
                    self.curtainEnsure(output);
                    self.curtain_anim.phase = .fade_to_black;
                    self.curtain_anim.start_us = animation.nowUs();
                    self.placeKplayWindow();
                    output.wlr_output.scheduleFrame();
                    std.log.info("KidulWM: fullscreen RESUME — parked stream unpaused from its position", .{});
                    return;
                } else |err| {
                    std.log.warn("KidulWM: parked resume failed ({s}) — falling back to a fresh enter", .{@errorName(err)});
                    self.videoTeardown(output);
                }
            } else {
                // Parked flag with no daemon session: drop the lie and go fresh.
                self.video_parked = false;
            }
        }
        self.video_fullscreen = true;
        self.video_fullscreen_output = output;
        // HOST SPAWN ONLY WHEN WE OWN THE HOST. In the client path (kmedia as
        // the card) the CLIENT already exported its own toplevel and sent
        // `parent <handle>` to kplayd — its surface is mapped and tracked as
        // kplay_window. Spawning a second host would re-parent the surface to
        // the WM's own host for no gain, so mirror only.
        if (self.kplay_window == null) self.videoHostSpawn(output);
        self.curtainEnsure(output);
        self.curtain_anim.phase = .fade_to_black;
        self.curtain_anim.start_us = animation.nowUs();
        // An already-mapped kplayd surface was DISABLED by the placeKplayWindow
        // call on its map (video_fullscreen was still false then): enable,
        // position and raise it now, or the reveal fades in an invisible node.
        // Phase is already .fade_to_black, so the surface is held at opacity 0
        // until the deck is black — no pop.
        self.placeKplayWindow();
        output.wlr_output.scheduleFrame();
        std.log.info("KidulWM: fullscreen enter — curtain fading deck to black", .{});
    }

    /// TRUE when the stage the user is acting on is the video's OWNER output
    /// (app-node.md §1). This is the screen-sovereignty gate: an action on any
    /// other screen must never touch a playing video.
    pub fn videoOwnsStage(self: *Server) bool {
        const gate = @import("core/stage_gate.zig");
        return gate.retireApplies(
            self.video_fullscreen,
            if (self.video_fullscreen_output) |o| @intFromPtr(o) else null,
            if (self.focused_output) |o| @intFromPtr(o) else null,
        );
    }

    /// RETIRE the video if — and only if — this stage owns it. Every
    /// navigation/spawn/overview door calls THIS, never videoFullscreenExit:
    /// working on the second screen leaves the laptop's movie playing.
    pub fn retireVideoOnFocus(self: *Server) void {
        if (self.videoOwnsStage()) self.videoFullscreenRetire();
    }

    /// Exit fullscreen as QUIT: the stream ends (card closed, stop, surface
    /// died). The only exit that kills playback.
    pub fn videoFullscreenExit(self: *Server) void {
        if (!self.video_fullscreen) {
            // A PARKED stream still exists: quitting the card must close it, or
            // the daemon keeps a paused hold on the pipe forever (app-node.md §4).
            if (self.video_parked) self.closeParkedSession();
            return;
        }
        self.videoBeginExit(.quit);
    }

    /// Close whichever output is holding a parked kplay session.
    fn closeParkedSession(self: *Server) void {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |o| {
            if (o.video_kplay_client != null) {
                self.videoTeardown(o);
                return;
            }
        }
        self.video_parked = false;
    }

    /// The parked player surface vanished (its client quit). A parked stream with
    /// no surface cannot be resumed, so the park becomes a quit — never a zombie
    /// hold on kplayd (app-node.md §4/§5).
    pub fn videoParkedSurfaceLost(self: *Server) void {
        if (!self.video_parked) return;
        std.log.info("KidulWM: parked video surface lost — closing the session", .{});
        self.closeParkedSession();
    }

    /// Exit fullscreen as RETIRE (app-node.md §5, fullscreen.md §3): pause at
    /// the current position, park the session, fade the deck back in. The card
    /// persists and one press resumes from exactly here.
    pub fn videoFullscreenRetire(self: *Server) void {
        self.videoBeginExit(.retire);
    }

    fn videoBeginExit(self: *Server, mode: VideoExitMode) void {
        if (!self.video_fullscreen) return;
        const output = self.video_fullscreen_output orelse {
            self.video_fullscreen = false;
            return;
        };
        self.video_exit_mode = mode;
        switch (self.curtain_anim.phase) {
            .fade_from_black => return, // already exiting
            .fade_to_black, .wait_video => {
                // Video never came up (kplayd still spawning): nothing on screen
                // to pause, so park/teardown is moot — settle it now, then fade
                // the deck back in from the black we already reached.
                switch (mode) {
                    .retire => self.videoPark(output),
                    .quit => self.videoTeardown(output),
                }
                self.curtain_anim.phase = .fade_from_black;
                self.curtain_anim.start_us = animation.nowUs();
                output.wlr_output.scheduleFrame();
                return;
            },
            .idle, .fade_video_in, .fade_video_out => {},
        }
        self.curtain_anim.phase = .fade_video_out;
        self.curtain_anim.start_us = animation.nowUs();
        output.wlr_output.scheduleFrame();
        if (mode == .retire) {
            std.log.info("KidulWM: fullscreen exit — RETIRE (pause at position, session parked)", .{});
        } else {
            std.log.info("KidulWM: fullscreen exit — QUIT (stream ends)", .{});
        }
    }

    /// Park the stream: PAUSE it in kplayd (idempotent verb), keep the session +
    /// host alive, disable the surface node. Position is kplayd's truth, we never
    /// copy it. If the daemon cannot pause, parking would be a lie — quit instead.
    fn videoPark(self: *Server, output: *Output) void {
        // LIVE HAS NO PARK (fullscreen.md §3: "Live TV retire drops the stream;
        // resume re-tunes — there is no 'pause' on a live rail"). Until
        // 2026-12-01 this fn sent `pause` to a live player anyway: kplayd's
        // space is dead for live by design, the verb still replied ok, the
        // surface node was disabled — picture gone — and the channel kept
        // decoding and playing sound into the room. Boot 23: "when i turned off
        // the TV the sound kept playing". Drop the rail; never park it.
        if (self.video_is_live) {
            std.log.info("KidulWM: fullscreen exit — live rail DROPS (no park on live, fullscreen.md §3)", .{});
            self.videoTeardown(output);
            return;
        }
        if (output.video_kplay_client) |*kc| {
            if (kc.pause()) |_| {
                if (self.kplay_window) |kw| kw.scene_tree.node.setEnabled(false);
                self.video_parked = true;
                std.log.info("KidulWM: fullscreen PARKED — paused at position, card persists, no autoplay", .{});
                return;
            } else |err| {
                std.log.warn("KidulWM: park failed ({s}) — quitting the stream instead", .{@errorName(err)});
            }
        }
        self.videoTeardown(output);
    }

    /// Create the black fade curtain: a 1x1 black buffer stretched fullscreen,
    /// raised above the deck + peeks, below kplayd. Opacity starts at 0.
    fn curtainEnsure(self: *Server, output: *Output) void {
        if (self.curtain_buffer != null) return;
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        if (box.width <= 0 or box.height <= 0) return;
        const black = [_]u8{ 0, 0, 0, 255 }; // ARGB32 LE = opaque black
        const buf = DataBuffer.create(&black, 1, 1, 4) catch return;
        const sb = self.scene.tree.createSceneBuffer(buf) catch {
            wlr.Buffer.drop(buf);
            return;
        };
        sb.setDestSize(box.width, box.height);
        sb.node.setPosition(box.x, box.y);
        sb.setOpacity(0.0);
        self.curtain_buffer = sb;
        // deck < overlay_tree(peeks) < curtain < kplay_window
        self.overlay_tree.node.raiseToTop();
        sb.node.raiseToTop();
        if (self.kplay_window) |kw| kw.scene_tree.node.raiseToTop();
    }

    fn curtainDestroy(self: *Server) void {
        if (self.curtain_buffer) |sb| {
            sb.node.destroy();
            self.curtain_buffer = null;
        }
    }

    /// Set opacity on every buffer in kplayd's surface tree. The video fades
    /// its own pixels; the curtain fades its own. GPU-free (Fade-only law).
    fn kplaySetOpacity(self: *Server, opacity: f32) void {
        const window = self.kplay_window orelse return;
        var o = opacity;
        window.surface_tree.node.forEachBuffer(*f32, struct {
            fn iter(buffer: *wlr.SceneBuffer, sx: c_int, sy: c_int, data: *f32) void {
                _ = sx;
                _ = sy;
                buffer.setOpacity(data.*);
            }
        }.iter, &o);
    }

    /// Re-assert fullscreen z-order: deck < overlay_tree(peeks) < curtain <
    /// kplayd. applyLayout raises overlay_tree on every layout event, which
    /// would strand the peeks ABOVE the curtain mid-fade (peeks popping over
    /// the deck as it fades). Called every tick while fullscreen is active so
    /// the curtain always stays between the deck and the video.
    fn fullscreenZOrder(self: *Server) void {
        if (!self.video_fullscreen) return;
        if (self.curtain_buffer) |sb| {
            self.overlay_tree.node.raiseToTop();
            sb.node.raiseToTop();
        }
        if (self.kplay_window) |kw| kw.scene_tree.node.raiseToTop();
    }

    /// Smoothstepped 0..1 over ~180ms, then held. Mirrors the wallpaper reveal
    /// ramp (t*t*(3-2t)) so both transitions share one easing language.
    fn fullscreenProgress(self: *Server, now_us: u64) f64 {
        const duration_us: u64 = 180_000;
        const elapsed = now_us -| self.curtain_anim.start_us;
        var t: f64 = @as(f64, @floatFromInt(elapsed)) / @as(f64, @floatFromInt(duration_us));
        if (t >= 1.0) t = 1.0;
        return t * t * (3.0 - 2.0 * t);
    }

    /// Per-frame fullscreen transition driver. Called from handleFrame while
    /// fullscreen is active. Re-arms scheduleFrame until the phase settles.
    fn tickFullscreen(self: *Server, now_us: u64) void {
        if (!self.video_fullscreen) return;
        const output = self.video_fullscreen_output orelse return;
        self.fullscreenZOrder();
        const p = self.fullscreenProgress(now_us);
        switch (self.curtain_anim.phase) {
            .idle => return,
            .fade_to_black => {
                // Curtain 0->1: deck fades to black.
                if (self.curtain_buffer) |sb| sb.setOpacity(@floatCast(p));
                if (p >= 1.0) {
                    self.curtain_anim.phase = .wait_video;
                    self.curtain_anim.start_us = now_us;
                    // kplayd may already be up — reveal immediately.
                    if (self.kplay_window != null) self.curtainRevealVideo();
                }
                output.wlr_output.scheduleFrame();
            },
            .wait_video => {
                // Black held; placeKplayWindow triggers the reveal on map. No
                // frame re-arm — the map event schedules the next frame itself,
                // so the compositor idles at black (drain no energy) until the
                // surface is ready.
            },
            .fade_video_in => {
                // Video 0->1 over the black curtain (which stays at 1). The
                // video fades its own pixels into existence — controlled
                // present, never a pop-on-receive.
                self.kplaySetOpacity(@floatCast(p));
                if (p >= 1.0) {
                    self.curtain_anim.phase = .idle;
                    // Video is now the sole visible node: disable overlay_tree
                    // so wlroots can scan out directly (Card A).
                    self.syncScanoutOverlay();
                    std.log.info("KidulWM: fullscreen video revealed", .{});
                } else {
                    output.wlr_output.scheduleFrame();
                }
            },
            .fade_video_out => {
                // Video 1->0, revealing the black curtain behind it.
                self.kplaySetOpacity(@floatCast(1.0 - p));
                if (p >= 1.0) {
                    // RETIRE parks the stream (paused, session alive); QUIT kills it.
                    switch (self.video_exit_mode) {
                        .retire => self.videoPark(output),
                        .quit => self.videoTeardown(output),
                    }
                    self.curtain_anim.phase = .fade_from_black;
                    self.curtain_anim.start_us = now_us;
                    // Re-enable overlay_tree so the peeks fade back in with
                    // the deck as the curtain lifts.
                    self.syncScanoutOverlay();
                }
                output.wlr_output.scheduleFrame();
            },
            .fade_from_black => {
                // Curtain 1->0: deck fades back in from black.
                if (self.curtain_buffer) |sb| sb.setOpacity(@floatCast(1.0 - p));
                if (p >= 1.0) {
                    self.curtainDestroy();
                    self.video_fullscreen = false;
                    self.video_fullscreen_output = null;
                    self.video_exit_mode = .quit;
                    self.curtain_anim.phase = .idle;
                    self.requestLayout();
                    std.log.info("KidulWM: fullscreen exited", .{});
                } else {
                    output.wlr_output.scheduleFrame();
                }
            },
        }
    }

    /// kplayd's surface is mapped and the curtain is black: fade the video in
    /// from 0 over the black. The surface just mapped at full opacity, so snap
    /// it to 0 first — the fade-in is the controlled present, no pop.
    fn curtainRevealVideo(self: *Server) void {
        if (self.curtain_buffer == null) return;
        self.kplaySetOpacity(0.0);
        self.curtain_anim.phase = .fade_video_in;
        self.curtain_anim.start_us = animation.nowUs();
        if (self.video_fullscreen_output) |o| o.wlr_output.scheduleFrame();
    }

    /// Host surface + export + kplay parent handshake for the fullscreen
    /// video. Order: internal client → host toplevel (committed, exported) →
    /// kplay.sock connect → parent <handle>. kplayd replies 'err parent_failed'
    /// if its shell isn't up yet (no video playing) — logged, and the open
    /// path retries parent after 'open'.
    fn videoHostSpawn(self: *Server, output: *Output) void {
        const ic_mod = @import("ipc/internal_client.zig");
        const kplay_mod = @import("ipc/kplay_client.zig");
        const ic = self.ensureInternalClient() catch |err| {
            std.log.warn("KidulWM: video host: internal client unavailable ({s})", .{@errorName(err)});
            return;
        };
        const host = ic_mod.HostSurface.create(ic, "com.kidulworks.video-slide-host", "kplay host") catch |err| {
            std.log.warn("KidulWM: video host: surface/export failed ({s})", .{@errorName(err)});
            return;
        };
        output.video_host_surface = host;
        std.log.info("KidulWM: video host surface exported, handle={s}", .{host.handle.?});

        // kplayd may not be running (music-only session). Connect failure
        // is silent-ish: the open path (slice 3) connects again lazily.
        if (kplay_mod.KplayClient.connect(self.allocator)) |client| {
            output.video_kplay_client = client;
            var kc = output.video_kplay_client.?;
            kc.parent(host.handle.?) catch |err| {
                std.log.info("KidulWM: video host: kplay parent deferred ({s})", .{@errorName(err)});
            };
        } else |_| {
            std.log.info("KidulWM: video host: kplayd not reachable yet (parent deferred)", .{});
        }
    }

    /// Pin kplayd's video toplevel edge-to-edge over the fullscreen output.
    /// Fullscreen is a mode, not a slide — there is no rect to chase; the
    /// surface is the whole output, zero chrome. kplayd letterboxes INSIDE its
    /// own surface; we never paint matte. Also the reveal trigger: when the
    /// curtain has faded to black and kplayd maps, start the video fade-in.
    /// Called from: window map (window.zig handleMap) and applyLayout.
    pub fn placeKplayWindow(self: *Server) void {
        const window = self.kplay_window orelse return;
        const output = self.video_fullscreen_output orelse {
            window.scene_tree.node.setEnabled(false);
            return;
        };
        if (!self.video_fullscreen) {
            window.scene_tree.node.setEnabled(false);
            return;
        }
        var box: wlr.Box = undefined;
        self.output_layout.getBox(output.wlr_output, &box);
        if (box.width == 0 or box.height == 0) {
            window.scene_tree.node.setEnabled(false);
            return;
        }
        // Tell kplayd the surface size so it renders to fill (it letterboxes
        // internally); the compositor never scales video itself.
        const w_changed = window.animation.target_w != @as(f64, @floatFromInt(box.width));
        const h_changed = window.animation.target_h != @as(f64, @floatFromInt(box.height));
        if (w_changed or h_changed) {
            _ = window.toplevel.setSize(@intCast(box.width), @intCast(box.height));
        }
        window.setLayoutTarget(box.x, box.y, @intCast(box.width), @intCast(box.height));
        window.scene_tree.node.setEnabled(true);
        // kplayd above the curtain (z: deck < overlay < curtain < kplayd).
        if (self.curtain_buffer) |sb| sb.node.raiseToTop();
        window.scene_tree.node.raiseToTop();
        self.overlay_tree.node.raiseToTop();

        // Controlled present: while the curtain is still fading to black, the
        // video must stay hidden (opacity 0) — a surface that maps early must
        // never pop over the half-faded deck. Reveal only once black is held.
        switch (self.curtain_anim.phase) {
            .fade_to_black => self.kplaySetOpacity(0.0),
            .wait_video => self.curtainRevealVideo(),
            else => {},
        }
    }

    /// Teardown the fullscreen video: unparent + close over kplay.sock, then
    /// destroy the host toplevel (revokes the export handle). The card is not
    /// touched — it never moved. Clear the now-playing mirror (music close
    /// follows the same verb on its own path).
    fn videoTeardown(self: *Server, output: *Output) void {
        self.video_parked = false;
        self.video_is_live = false; // session over — the next open sets its own kind
        if (output.video_kplay_client) |*kc| {
            kc.unparent() catch {};
            kc.close() catch {};
            kc.destroy();
            output.video_kplay_client = null;
            self.media_player.clearNowPlaying();
        }
        if (output.video_host_surface) |host| {
            host.destroy();
            output.video_host_surface = null;
        }
        if (self.kplay_window) |kw| {
            kw.scene_tree.node.setEnabled(false);
        }
        std.log.info("KidulWM: fullscreen video torn down (card persists)", .{});
    }

    /// True while any output's media slide is open (keyboard routing).
    pub fn mediaSlideOpenAnywhere(self: *Server) bool {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (output.media_slide.isOpen()) return true;
        }
        return false;
    }

    /// INPUT LAW key table for the open media slide. Returns true when the
    /// key was consumed. Widget state changes trigger a re-render.
    fn mediaPrintableChar(sym: @import("xkbcommon").Keysym) ?u8 {
        const xkb = @import("xkbcommon");
        const v = @backingInt(sym);
        if (v >= @backingInt(xkb.Keysym.a) and v <= @backingInt(xkb.Keysym.z))
            return @as(u8, @intCast(v - @backingInt(xkb.Keysym.a))) + 'a';
        if (v >= @backingInt(xkb.Keysym.@"0") and v <= @backingInt(xkb.Keysym.@"9"))
            return @as(u8, @intCast(v - @backingInt(xkb.Keysym.@"0"))) + '0';
        if (sym == xkb.Keysym.space) return ' ';
        if (sym == xkb.Keysym.minus) return '-';
        if (sym == xkb.Keysym.period) return '.';
        return null;
    }

    pub fn mediaSlideKey(self: *Server, sym: @import("xkbcommon").Keysym) bool {
        const xkb = @import("xkbcommon");
        // Deck law (playback.md): keys route to the slide on the CURRENT-
        // FOCUS output only. No cross-output scanning — if the slide lives
        // somewhere else, the cursor isn't there, and neither is the typing.
        const deck = self.currentDeck();
        if (deck.findKind(.media_player) == null) return false;
        // FOCUS LAW (media-is-a-slide.md ruling 2, re-locked 2026-09-18):
        // keys reach the media slide ONLY while it is the focused centre
        // slide. A media slide parked elsewhere in the deck must never
        // capture, swallow, or redirect input.
        if (deck.empty_slot != .none) return false;
        if (deck.focused_index >= deck.slides.items.len) return false;
        if (deck.slides.items[deck.focused_index].kind != .media_player) return false;
        var out_opt: ?*Output = null;
        {
            var it = self.outputs.iterator(.forward);
            while (it.next()) |o| {
                if (&o.deck == deck) {
                    out_opt = o;
                    break;
                }
            }
        }
        const out = out_opt orelse return false;
        if (!out.media_slide.isOpen()) return false;
        const widget = &out.media_slide.widget;
        if (!out.media_slide.widget_ready) return false;
        var dirty = false;

        if (widget.search_focused) {
            switch (sym) {
                xkb.Keysym.Escape => {
                    widget.cancelSearch();
                    dirty = true;
                },
                xkb.Keysym.Return, xkb.Keysym.KP_Enter => {
                    const text = widget.acceptSearch();
                    if (text.len == 2) {
                        var lb: [2]u8 = undefined;
                        const code = std.ascii.lowerString(&lb, text);
                        if (std.mem.eql(u8, code, "mo")) widget.setCategory(.movies) else if (std.mem.eql(u8, code, "tv")) widget.setCategory(.tv) else if (std.mem.eql(u8, code, "mu")) widget.setCategory(.music) else widget.jumpToSearchPrefix(text);
                    } else if (text.len > 0) {
                        widget.jumpToSearchPrefix(text);
                    }
                    widget.focusControl(.result);
                    dirty = true;
                },
                xkb.Keysym.Left => {
                    if (widget.search_len > 0 and widget.search_caret > 0) widget.moveSearchCaret(-1) else widget.focusControl(.category);
                    dirty = true;
                },
                xkb.Keysym.Right => {
                    if (widget.search_caret < widget.search_len) widget.moveSearchCaret(1) else widget.focusSlider();
                    dirty = true;
                },
                xkb.Keysym.Up => {
                    widget.focusControl(.category);
                    dirty = true;
                },
                xkb.Keysym.Down => {
                    widget.focusControl(.result);
                    widget.selected_result = widget.grid_cols / 2;
                    widget.adjustScrollToSelection();
                    dirty = true;
                },
                xkb.Keysym.Home => {
                    widget.search_caret = 0;
                    dirty = true;
                },
                xkb.Keysym.End => {
                    widget.search_caret = widget.search_len;
                    dirty = true;
                },
                xkb.Keysym.BackSpace => {
                    widget.backspaceSearch();
                    dirty = true;
                },
                xkb.Keysym.Delete => {
                    widget.deleteSearch();
                    dirty = true;
                },
                xkb.Keysym.Tab => {
                    widget.focusSearch();
                    dirty = true;
                },
                else => {
                    if (mediaPrintableChar(sym)) |ch| {
                        widget.appendSearch(ch);
                        dirty = true;
                    }
                },
            }
            if (dirty) {
                out.media_slide.card_dirty = true;
                self.mediaSlideRefresh(out);
            }
            return true;
        }

        switch (sym) {
            xkb.Keysym.Escape => {
                // BACK through app (back-home.md): walk UP one level, hard
                // stop at the root. Never closes the slide — that is QUIT
                // (XF86HomePage / Mod4+Q close_focused).
                if (self.video_fullscreen) {
                    // fullscreen -> card (RETIRE, card persists — fullscreen.md §3).
                    self.retireVideoOnFocus();
                } else if (widget.subcategory_open) {
                    widget.closeSubcategory();
                    dirty = true;
                }
                // else: top level — hard stop, nothing to back out of.
                return true;
            },
            xkb.Keysym.Left => {
                switch (widget.focus) {
                    .category => widget.moveCategory(-1),
                    .subcategory => widget.moveSubcategory(-1),
                    .search => widget.moveSearchCaret(-1),
                    .result => widget.moveResultSelection(-1),
                    .slider => widget.focusControl(.result),
                }
                dirty = true;
            },
            xkb.Keysym.Right => {
                switch (widget.focus) {
                    .category => widget.moveCategory(1),
                    .subcategory => widget.moveSubcategory(1),
                    .search => widget.moveSearchCaret(1),
                    .result => {
                        if (widget.isResultLastColumn()) widget.focusSlider() else widget.moveResultSelection(1);
                    },
                    .slider => {},
                }
                dirty = true;
            },
            xkb.Keysym.Up => {
                switch (widget.focus) {
                    .category => {
                        if (widget.up_plus_one) {
                            // Already in UP+1: hard stop, no further up.
                        } else if (widget.hasResults()) {
                            // THE UP: from landing, ↑ puts row0 in center.
                            // Top peek empty, row1 half below. Pills gone.
                            widget.focusControl(.result);
                            widget.selected_result = widget.grid_cols / 2; // center col of row0
                            widget.adjustScrollToSelection();
                        }
                    },
                    .subcategory => widget.closeSubcategory(),
                    .search => widget.focusControl(.category),
                    .result => {
                        // Top row + Up = UP+1 (pills centered, row0 below).
                        if (widget.atResultTopRow()) {
                            widget.up_plus_one = true;
                            widget.focusControl(.category);
                        } else {
                            widget.moveResultVertical(-1);
                        }
                    },
                    .slider => widget.moveSliderVertical(-1),
                }
                dirty = true;
            },
            xkb.Keysym.Down => {
                switch (widget.focus) {
                    // Down from the pills goes to the TILES — search is
                    // letter-summoned only, never a navigation stop.
                    .category => {
                        if (widget.up_plus_one) {
                            // UP+1 + Down = back to THE UP (row0 centered).
                            widget.up_plus_one = false;
                            if (widget.hasResults()) {
                                widget.focusControl(.result);
                                widget.selected_result = widget.grid_cols / 2; // row0 center col
                                widget.adjustScrollToSelection();
                            }
                        } else if (widget.subcategory_open) {
                            widget.focusControl(.subcategory);
                        } else {
                            if (widget.hasResults()) {
                                // THE DOWN: from landing, ↓ puts row1 in center.
                                // Row0 becomes top peek, row2 becomes bottom peek.
                                widget.focusControl(.result);
                                widget.selected_result = widget.grid_cols + widget.grid_cols / 2; // row1 center col
                                widget.adjustScrollToSelection();
                            }
                        }
                    },
                    .subcategory => {
                        if (widget.hasResults()) {
                            widget.focusControl(.result);
                            widget.selected_result = widget.grid_cols / 2;
                            widget.adjustScrollToSelection();
                        }
                    },
                    .search => {
                        if (widget.hasResults()) {
                            widget.focusControl(.result);
                            widget.selected_result = widget.grid_cols / 2;
                            widget.adjustScrollToSelection();
                        } else {
                            widget.focusControl(.slider);
                        }
                    },
                    .result => widget.moveResultVertical(1),
                    .slider => widget.moveSliderVertical(1),
                }
                dirty = true;
            },
            xkb.Keysym.Tab => {
                switch (widget.focus) {
                    // Tab cycles pills <-> tiles; search is letter-summoned.
                    .category, .subcategory => {
                        if (widget.hasResults()) widget.focusControl(.result) else widget.focusControl(.slider);
                    },
                    .search => {
                        if (widget.hasResults()) widget.focusControl(.result) else widget.focusControl(.slider);
                    },
                    .result, .slider => widget.focusControl(.category),
                }
                dirty = true;
            },
            xkb.Keysym.Page_Up => {
                widget.pageList(-1);
                dirty = true;
            },
            xkb.Keysym.Page_Down => {
                widget.pageList(1);
                dirty = true;
            },
            xkb.Keysym.space, xkb.Keysym.Return, xkb.Keysym.KP_Enter => {
                switch (widget.focus) {
                    .category => {
                        if (widget.canOpenSubcategory()) widget.openSubcategory();
                    },
                    .subcategory => widget.closeSubcategory(),
                    .search => {},
                    .result => {
                        if (widget.category == .music) {
                            // MUSIC PATH: kplayd headless open (out of
                            // process), mirror now-playing, dismiss slide.
                            // Grab entry before closing (getLibrary is global).
                            const entry = widget.selectedResultEntry();
                            const path = widget.selectedResultPath();
                            if (path.len > 0 and entry != null) {
                                const e = entry.?;
                                self.kplayCloseAny();
                                self.kplayOpen(path);
                                self.media_player.setMusicNowPlaying(
                                    std.mem.sliceTo(e.title, 0),
                                    std.mem.sliceTo(e.artist, 0),
                                );
                            }
                            // Dismiss the slide — returns focus to the opening slide.
                            self.mediaSlideToggle();
                            return true;
                        }
                        // TV: LIVE open via open_live <url> <id> — engages
                        // kplayd's reconnect/watchdog/discontinuity recovery.
                        // Movies: kplayd open (file). Both enter FULLSCREEN
                        // MODE — the card stays put and a curtain fade hands
                        // the output to the video (fullscreen.md).
                        if (widget.category == .tv) {
                            if (widget.selectedLiveChannel()) |lc| {
                                self.kplayCloseAny();
                                self.kplayOpenLive(lc.url, lc.id);
                                self.videoFullscreenEnter(out);
                            }
                        } else {
                            const path = widget.selectedResultPath();
                            if (path.len > 0) {
                                self.kplayCloseAny();
                                self.kplayOpen(path);
                                self.videoFullscreenEnter(out);
                            }
                        }
                    },
                    .slider => {},
                }
                dirty = true;
            },
            else => {
                if (mediaPrintableChar(sym)) |ch| {
                    if (widget.focus == .search) {
                        widget.appendSearch(ch);
                    } else {
                        widget.focusControl(.result);
                        widget.jumpToLetter(if (ch >= 'a' and ch <= 'z') std.ascii.toUpper(ch) else ch);
                    }
                    dirty = true;
                }
            },
        }
        if (dirty) {
            out.media_slide.card_dirty = true;
            self.mediaSlideRefresh(out);
        }
        return true;
    }

    /// Hit-test a click in output-local coords against the overview's tiles.
    /// Returns the deck slide index to focus, or null (empty card space).
    pub fn overviewSlideHitTest(self: *Server, x: i32, y: i32) ?usize {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (!output.overview.isOpen()) continue;
            for (output.overview.tiles[0..output.overview.tile_count]) |t| {
                if (x >= t.x and x < t.x + @as(i32, @intCast(t.w)) and
                    y >= t.y and y < t.y + @as(i32, @intCast(t.h)))
                {
                    return t.slide_index;
                }
            }
        }
        return null;
    }

    /// Park (or unpark) the focused slide. Parked slides stay alive in the deck
    /// but are hidden from normal layout and skipped by navigation. Parking the
    /// only slide is refused (ruling 2026-08-19). When the last unparked slide
    /// is parked, the deck drops into the existing empty-slot state.
    pub fn parkToggleFocused(self: *Server) void {
        const deck = self.currentDeck();
        if (deck.slides.items.len == 0) return;
        if (deck.empty_slot != .none) return;
        const idx = deck.focused_index;
        if (deck.slides.items[idx].parked) {
            // Already parked (only reachable via overview in Task 2+) — unpark.
            _ = deck.unparkIndex(idx);
            self.requestLayout();
            return;
        }
        if (!deck.parkFocused()) return;
        if (deck.unparkedCount() == 0) {
            // Everything is parked: force the empty-slot state.
            deck.empty_slot = .after_last;
            self.clearFocus();
            self.requestLayout();
            return;
        }
        const slide = deck.slides.items[deck.focused_index];
        self.focused_window_id = slide.window_id;
        if (self.windowById(slide.window_id)) |window| {
            if (window.toplevel.base.surface.mapped) {
                self.focusWindow(window);
            }
        }
        self.requestLayout();
    }

    /// Focus the next slide, pushing into the virtual empty slot past the end
    /// instead of wrapping around.
    pub fn focusNext(self: *Server) void {
        // fullscreen.md LAW: fullscreen is a MODE, not a deck position. Any
        // deck-navigation input exits it — retire the playing video to its
        // card FIRST, then move. Never navigate with the video still up.
        // app-node.md §1/§5: retire (pause + park) only on the OWNER output.
        self.retireVideoOnFocus();
        const deck = self.currentDeck();
        if (deck.slides.items.len == 0) return;
        deck.focusNext();
        if (deck.empty_slot != .none) {
            self.clearFocus();
            self.requestLayout();
            return;
        }
        const slide = deck.slides.items[deck.focused_index];
        self.focused_window_id = slide.window_id;
        const window = self.windowById(slide.window_id) orelse return;
        if (window.toplevel.base.surface.mapped) {
            self.focusWindow(window);
            self.warpCursorToFocus();
            self.requestLayout();
        }
    }

    /// Focus the previous slide, pushing into the virtual empty slot before the
    /// first slide instead of wrapping around.
    pub fn focusPrev(self: *Server) void {
        // fullscreen.md LAW: navigation exits fullscreen — retire the video
        // to its card first, then move (mirror of focusNext).
        // app-node.md §1/§5: retire only on the video's own stage.
        self.retireVideoOnFocus();
        const deck = self.currentDeck();
        if (deck.slides.items.len == 0) return;
        deck.focusPrev();
        if (deck.empty_slot != .none) {
            self.clearFocus();
            self.requestLayout();
            return;
        }
        const slide = deck.slides.items[deck.focused_index];
        self.focused_window_id = slide.window_id;
        const window = self.windowById(slide.window_id) orelse return;
        if (window.toplevel.base.surface.mapped) {
            self.focusWindow(window);
            self.warpCursorToFocus();
            self.requestLayout();
        }
    }

    fn focusFirstMapped(self: *Server) void {
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            if (window.toplevel.base.surface.mapped) {
                self.focusWindow(window);
                self.requestLayout();
                return;
            }
        }
        self.clearFocus();
    }

    fn focusLastMapped(self: *Server) void {
        var it = self.windows.iterator(.reverse);
        while (it.next()) |window| {
            if (window.toplevel.base.surface.mapped) {
                self.focusWindow(window);
                self.requestLayout();
                return;
            }
        }
        self.clearFocus();
    }

    pub fn clearFocus(self: *Server) void {
        self.focused_window = null;
        self.focused_window_id = 0;
        self.seat.keyboardNotifyClearFocus();
    }

    pub fn focusWindow(self: *Server, window: *Window) void {
        if (self.focused_window == window) {
            // Ensure the seat focus is on this surface even if it already appears selected.
            window.focus(self.seat);
            self.focused_window_id = window.id;
            if (window.output) |output| self.focused_output = output;
            self.syncDeckFocus();
            return;
        }
        if (!window.toplevel.base.surface.mapped) {
            std.log.debug("KidulWM: refusing focus on unmapped surface", .{});
            return;
        }
        self.focused_window = window;
        self.focused_window_id = window.id;
        if (window.output) |output| self.focused_output = output;
        window.focus(self.seat);
        self.syncDeckFocus();
    }

    /// Mirror wlroots' clamped cursor position into the legacy cursor_x/y
    /// fields. SINGLE CURSOR TRUTH (2026-09-15): those fields are a read-only
    /// mirror for the many hit-test call sites; the wlr.Cursor is the only
    /// writer of record. Every cursor-consuming entry point syncs first so a
    /// missed mirror update can never again drift hit-testing off the screen.
    pub fn syncCursorMirror(self: *Server) void {
        self.cursor_x = self.cursor.x;
        self.cursor_y = self.cursor.y;
    }

    pub fn focusAtCursor(self: *Server) void {
        self.syncCursorMirror();
        const deck = self.currentDeck();
        if (deck.empty_slot != .none) return;
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            const node = &window.scene_tree.node;
            if (!window.toplevel.base.surface.mapped) continue;
            if (!node.enabled) continue;
            var nx: f64 = undefined;
            var ny: f64 = undefined;
            if (node.at(self.cursor_x, self.cursor_y, &nx, &ny)) |_| {
                self.focusWindow(window);
                return;
            }
        }
    }

    /// POINTER-ENTER FIX v2 (2026-09-15): never hit-test the GLOBAL scene
    /// tree for pointer-enter. The chrome overlay is a raw DataBuffer raised
    /// above every window at the same coords; a global node.at() returns the
    /// chrome buffer first, and SceneSurface.tryFromBuffer() on it is null —
    /// so pointer enter silently never happened and wlroots dropped every
    /// button/axis event (BTN-NOTIFY serial=0 focused=false flood). Walk the
    /// per-window trees instead (they contain only the client xdg surface;
    /// chrome lives in overlay_tree, outside them), mirroring focusAtCursor.
    /// SURFACE-LOCAL LAW (2026-09-15): returns the surface-local (sx, sy) of
    /// the cursor for the entered surface, or null if no client is under the
    /// pointer. wlr_seat_pointer_notify_motion/notify_enter take LOCAL
    /// coords — passing layout coords (cursor_x/y) shifts hit-testing by the
    /// window's layout position on x (slide at x=25 -> +25px; slide on the
    /// second stage -> +1920px, "spread out over both screens"). Y looked
    /// fine only because slides sit near y=0. All clients were affected;
    /// kbrowser's "click 25px left of the button" was this bug.
    pub fn pointerEnterAtCursor(self: *Server) ?struct { sx: f64, sy: f64 } {
        self.syncCursorMirror();
        // Layer surfaces first: overlay/top strata render above windows, so
        // a mapped layer client under the cursor (slurp's selection scrim)
        // owns the pointer. Walk the list once per stratum that outranks
        // windows — overlay, then top.
        var lit = self.layer_surfaces.iterator(.forward);
        while (lit.next()) |ls| {
            const layer = ls.layer_surface.current.layer;
            if (layer != .overlay and layer != .top) continue;
            if (!ls.layer_surface.surface.mapped) continue;
            const sls = ls.scene_layer_surface orelse continue;
            const lnode = &sls.tree.node;
            if (!lnode.enabled) continue;
            var nx: f64 = undefined;
            var ny: f64 = undefined;
            const node = lnode.at(self.cursor_x, self.cursor_y, &nx, &ny) orelse continue;
            if (node.type != .buffer) continue;
            const scene_buffer: *wlr.SceneBuffer = @fieldParentPtr("node", node);
            const scene_surface = wlr.SceneSurface.tryFromBuffer(scene_buffer) orelse continue;
            const surface = scene_surface.surface;
            if (self.seat.pointer_state.focused_surface != surface) {
                std.log.debug("KidulWM: PTR-ENTER layer ns={s} nx={d:.0} ny={d:.0}", .{ ls.layer_surface.namespace, nx, ny });
                self.seat.pointerNotifyEnter(surface, nx, ny);
            }
            return .{ .sx = nx, .sy = ny };
        }
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            const wnode = &window.scene_tree.node;
            if (!window.toplevel.base.surface.mapped or !wnode.enabled) continue;
            var nx: f64 = undefined;
            var ny: f64 = undefined;
            const node = wnode.at(self.cursor_x, self.cursor_y, &nx, &ny) orelse continue;
            if (node.type != .buffer) continue;
            const scene_buffer: *wlr.SceneBuffer = @fieldParentPtr("node", node);
            const scene_surface = wlr.SceneSurface.tryFromBuffer(scene_buffer) orelse continue;
            const surface = scene_surface.surface;
            if (self.seat.pointer_state.focused_surface != surface) {
                std.log.debug("KidulWM: PTR-ENTER id={d} surface={*} nx={d:.0} ny={d:.0}", .{ window.id, surface, nx, ny });
                self.seat.pointerNotifyEnter(surface, nx, ny);
            }
            return .{ .sx = nx, .sy = ny };
        }
        if (self.seat.pointer_state.focused_surface != null) {
            self.seat.pointerNotifyClearFocus();
            // No client under the pointer — re-assert the default cursor
            // or the last client's image (e.g. a text field's ibeam) sticks.
            self.cursor.setXcursor(self.xcursor_manager, "left_ptr");
        }
        return null;
    }

    /// Focus-follows-cursor half of "follow the leader": on pointer motion,
    /// if the cursor has crossed onto a different output than the one holding
    /// keyboard focus, hand focus to whatever window is under the cursor.
    /// Guarded: only fires when a mapped window is hit (an empty stage keeps
    /// the old focus — no flapping on bare wallpaper).
    pub fn focusFollowsCursor(self: *Server) void {
        if (self.suppress_focus_follow) return;
        self.syncCursorMirror();
        var cursor_output: ?*Output = null;
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |output| {
            var box: wlr.Box = undefined;
            self.output_layout.getBox(output.wlr_output, &box);
            const cx = self.cursor_x;
            const cy = self.cursor_y;
            if (cx >= @as(f64, @floatFromInt(box.x)) and
                cx < @as(f64, @floatFromInt(box.x + box.width)) and
                cy >= @as(f64, @floatFromInt(box.y)) and
                cy < @as(f64, @floatFromInt(box.y + box.height)))
            {
                cursor_output = output;
                break;
            }
        }
        const co = cursor_output orelse return;
        if (self.focused_output == co) return;
        // Only steal the stage if a window is actually under the cursor.
        var hit_any = false;
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            if (window.output != co) continue;
            const node = &window.scene_tree.node;
            if (!window.toplevel.base.surface.mapped) continue;
            if (!node.enabled) continue;
            var nx: f64 = undefined;
            var ny: f64 = undefined;
            if (node.at(self.cursor_x, self.cursor_y, &nx, &ny)) |_| {
                std.log.info("KidulWM: focusFollowsCursor hit id={d} on {s}, focusing", .{ window.id, co.wlr_output.name });
                self.focusWindow(window);
                return;
            }
            hit_any = true;
        }
        // Empty stage: still adopt it as the focused output so new windows
        // map there and Mod4+O behaves, but keep existing window focus.
        std.log.info("KidulWM: focusFollowsCursor {s} -> {s}: no hit (candidate_windows={}, cursor={d:.0},{d:.0})", .{
            if (self.focused_output) |fo| fo.wlr_output.name else "none",
            co.wlr_output.name,
            hit_any,
            self.cursor_x,
            self.cursor_y,
        });
        self.focused_output = co;
    }

    /// Cursor-follows-focus half of "follow the leader": warp the pointer to
    /// the centre of the focused window's current layout target. Called after
    /// any non-pointer focus change (hotkey, IPC, map, stage jump).
    pub fn warpCursorToFocus(self: *Server) void {
        const window = self.focused_window orelse return;
        const cx = window.animation.target_x + window.animation.target_w / 2.0;
        const cy = window.animation.target_y + window.animation.target_h / 2.0;
        self.suppress_focus_follow = true;
        _ = self.cursor.warp(null, cx, cy);
        self.cursor_x = cx;
        self.cursor_y = cy;
        // Enter the surface before notifying motion — wlroots drops
        // pointerNotifyMotion when no pointer surface is focused. And notify
        // in SURFACE-LOCAL coords (SURFACE-LOCAL LAW), not the layout cx/cy.
        if (self.pointerEnterAtCursor()) |p| {
            self.seat.pointerNotifyMotion(0, p.sx, p.sy);
        }
        self.suppress_focus_follow = false;
    }

    /// Toggle fullscreen on the focused slide (Mod4+f / F11). Fullscreen is
    /// a SIZE, not a mode: the slide fills the whole output until toggled
    /// back. Stock path — the video slide uses it too (A4 plays ball).
    pub fn fullscreenToggleFocused(self: *Server) void {
        const deck = self.currentDeck();
        const state = deck.fullscreenToggleFocused() orelse return;
        std.log.info("KidulWM: fullscreen toggle -> {s} (focused_index={d})", .{
            if (state) @as([]const u8, "FULL") else "windowed",
            deck.focused_index,
        });
        self.requestLayout();
    }

    /// Honor a client's xdg set_fullscreen request (C2 phase 2 — kmedia asks
    /// to go fullscreen on playback). Fullscreen is a SIZE: the slide fills
    /// the whole output, chrome law derives zero-chrome from full-bleed.
    pub fn windowSetFullscreen(self: *Server, window: *Window, on: bool) void {
        const deck = self.deckForWindow(window);
        if (deck.setFullscreenByWindow(window.id, on)) {
            std.log.info("KidulWM: client fullscreen -> {s} (window {d})", .{ if (on) "FULL" else "windowed", window.id });
            self.requestLayout();
        }
    }

    /// Mod4+O: jump keyboard focus to the other stage, and (leader law) pull
    /// the cursor along with it.
    pub fn focusOutputNext(self: *Server) void {
        var count: usize = 0;
        var it = self.outputs.iterator(.forward);
        while (it.next()) |_| count += 1;
        if (count < 2) return;

        const current = self.focused_output orelse self.outputs.first() orelse return;
        // Outputs form a ring; pick the next one after `current`.
        var next: ?*Output = null;
        var seen_current = false;
        it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (seen_current) {
                next = output;
                break;
            }
            if (output == current) seen_current = true;
        }
        if (next == null) next = self.outputs.first();
        const target = next orelse return;

        // Only move focus when the target stage has a real slide to hand it
        // to. The old shape set focused_output unconditionally, desyncing it
        // from the focused window on an empty stage (focus says eDP, window
        // still on HDMI) — the "everything weird" state.
        const deck = &target.deck;
        if (deck.slides.items.len == 0 or deck.empty_slot != .none) return;
        self.focused_output = target;
        const slide = deck.slides.items[deck.focused_index];
        if (self.windowById(slide.window_id)) |window| {
            self.focusWindow(window);
        }
        self.warpCursorToFocus();
        self.requestLayout();
    }

    /// Toggle DPMS-style output blanking on every output. Off commits
    /// enabled=false (the panel actually powers down — no burn); on commits
    /// the output back enabled with its existing mode. Mode/scale state is
    /// untouched, so wake is a plain re-enable.
    pub fn screensOffSet(self: *Server, off: bool) void {
        if (self.screens_off == off) return;
        self.screens_off = off;
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            var state = wlr.Output.State.init();
            defer state.finish();
            state.setEnabled(!off);
            if (!output.wlr_output.commitState(&state)) {
                std.log.err("KidulWM: screen_off commit failed for {s}", .{std.mem.span(output.wlr_output.name)});
            }
        }
        std.log.info("KidulWM: screens {s}", .{if (off) "OFF" else "ON"});
        // Waking (off -> on): park the cursor on the primary ("no1") screen.
        // The Kogan powers up seconds behind the laptop panel; a cursor left
        // on it resurfaces invisible on a still-black monitor and any stray
        // click/keystroke lands blind. No primary declared -> cursor stays.
        if (!off) self.warpCursorToPrimary();
    }

    pub fn screensOffToggle(self: *Server) void {
        self.screensOffSet(!self.screens_off);
    }

    /// Park the cursor on the "no1" screen — the output flagged primary in
    /// outputs.toml. Mirrors the boot-park idiom: warp to the logical box
    /// centre and adopt it as the cursor mirror (no relative deltas, per the
    /// single-cursor-truth law). No primary declared -> no-op.
    fn warpCursorToPrimary(self: *Server) void {
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            const name = std.mem.span(output.wlr_output.name);
            const p = self.output_arrangement.find(name) orelse continue;
            if (!p.primary) continue;
            var box: wlr.Box = undefined;
            self.output_layout.getBox(output.wlr_output, &box);
            const cx = @as(f64, @floatFromInt(box.x)) + @as(f64, @floatFromInt(box.width)) / 2.0;
            const cy = @as(f64, @floatFromInt(box.y)) + @as(f64, @floatFromInt(box.height)) / 2.0;
            _ = self.cursor.warp(null, cx, cy);
            self.cursor_x = cx;
            self.cursor_y = cy;
            std.log.info("KidulWM: wake cursor parked on primary {s} at {d:.0},{d:.0}", .{ name, cx, cy });
            return;
        }
        std.log.debug("KidulWM: no primary output declared; wake cursor left in place", .{});
    }

    /// smartLock: stamp input activity. Called from every input handler
    /// (keyboard key, pointer motion/button/axis). While screens are off a
    /// stamp alone does NOT wake — the wake decision lives in keyboard.zig
    /// (blind-first-press law) — it just resets the idle clock.
    pub fn noteInputActivity(self: *Server) void {
        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(.MONOTONIC, &ts);
        self.last_input_us = @as(u64, @intCast(ts.sec)) * 1_000_000 + @as(u64, @intCast(@divTrunc(ts.nsec, 1000)));
        // Rearm the poll so a long-idle machine doesn't tick forever.
        self.rearmBlankTimer();
    }

    /// gracePeriod open: swallow all input for 2s after a fade-into-
    /// existence (wake). Mirrors ksound's fade-in grace — nothing forwards
    /// to an app until the screen has visibly settled.
    pub fn beginInputGrace(self: *Server) void {
        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(.MONOTONIC, &ts);
        self.input_grace_until_us = @as(u64, @intCast(ts.sec)) * 1_000_000 + @as(u64, @intCast(@divTrunc(ts.nsec, 1000))) + 2_000_000; // 2s gracePeriod
    }

    /// True while inside the post-wake gracePeriod. Cheap in steady state:
    /// one compare when the deadline is already cleared.
    pub fn inInputGrace(self: *Server) bool {
        if (self.input_grace_until_us == 0) return false;
        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(.MONOTONIC, &ts);
        const now_us = @as(u64, @intCast(ts.sec)) * 1_000_000 + @as(u64, @intCast(@divTrunc(ts.nsec, 1000)));
        if (now_us >= self.input_grace_until_us) {
            self.input_grace_until_us = 0;
            return false;
        }
        return true;
    }

    fn rearmBlankTimer(self: *Server) void {
        const t = self.blank_timer orelse return;
        const timeout_s = self.keybinds.blank.timeout_s;
        if (timeout_s == 0) {
            t.timerUpdate(0) catch {}; // disabled
            return;
        }
        // Poll at the sooner of 30 s or the timeout — keeps the check cheap
        // while staying within seconds of the configured boundary.
        const poll_ms: c_int = @intCast(@min(@as(u64, timeout_s) * 1000, 30_000));
        t.timerUpdate(poll_ms) catch {};
    }

    /// The screen-blanking question is never "is something playing?" — it's
    /// "would blanking break what the user is watching right now?"
    ///   visual playback (video/karaoke/LIVE TV) + playing → inhibit
    ///   audio-only music + playing                        → inhibit iff conf
    ///   paused / stopped / nothing                        → never inhibit
    /// True while music is playing (mirrored from kplay open; the slideless
    /// blank-inhibit question — see playbackInhibitsBlank).
    pub fn playbackInhibitsBlank(self: *Server) bool {
        // FULLSCREEN VIDEO (movies / LIVE TV) is visual playback by
        // definition — the deck sits behind a curtain and kplayd's surface
        // owns the output. The music mirror (cached, set by setMusicNowPlaying)
        // only covers headless audio; the video path never touches it, so
        // without this a movie/TV got blanked every timeout_s (600s) — the
        // "cuts the movie every 10 min" bug. Inhibit iff visual-inhibit is set.
        if (self.video_fullscreen) return self.keybinds.blank.inhibit_visual;
        const mp = &self.media_player;
        if (!mp.cached.available or !mp.cached.playing) return false;
        if (!mp.is_music) return self.keybinds.blank.inhibit_visual;
        return self.keybinds.blank.inhibit_audio;
    }

    /// Step the session master volume by delta (±0.05 per press), clamp
    /// [0,1], unmute on any volume change, and push to the default sink
    /// through pactl (ksound's own verb pattern). Safe to call with the
    /// screen black — this is the blind-first-press volume door.
    pub fn volumeStep(self: *Server, delta: f32) void {
        self.master_volume = std.math.clamp(self.master_volume + delta, 0.0, 1.0);
        self.master_muted = false;
        self.volumeApply();
    }

    pub fn volumeToggleMute(self: *Server) void {
        self.master_muted = !self.master_muted;
        self.volumeApply();
    }

    fn volumeApply(self: *Server) void {
        var pctbuf: [16]u8 = undefined;
        const pct: u32 = @intFromFloat(self.master_volume * 100.0);
        const pct_s = std.fmt.bufPrintSentinel(&pctbuf, "{d}%", .{pct}, 0) catch return;
        var mutebuf: [8]u8 = undefined;
        const mute_s = std.fmt.bufPrintSentinel(&mutebuf, "{d}", .{@intFromBool(self.master_muted)}, 0) catch return;
        var cmdbuf: [128]u8 = undefined;
        const cmd = std.fmt.bufPrintSentinel(&cmdbuf, "pactl set-sink-volume @DEFAULT_SINK@ {s} ; pactl set-sink-mute @DEFAULT_SINK@ {s}", .{ pct_s, mute_s }, 0) catch return;
        _ = c_std.system(cmd.ptr);
        std.log.info("KidulWM: master volume {d}%{s}", .{ pct, if (self.master_muted) " MUTED" else "" });
    }

    fn handleBlankTimer(server: *Server) c_int {
        const timeout_s = server.keybinds.blank.timeout_s;
        if (timeout_s == 0) return 0; // disabled
        if (server.screens_off) return 0; // already blank; wake owns rearm
        var ts: linux.timespec = undefined;
        _ = linux.clock_gettime(.MONOTONIC, &ts);
        const now_us = @as(u64, @intCast(ts.sec)) * 1_000_000 + @as(u64, @intCast(@divTrunc(ts.nsec, 1000)));
        const idle_us = now_us -| server.last_input_us;
        if (idle_us >= @as(u64, timeout_s) * 1_000_000) {
            if (server.playbackInhibitsBlank()) {
                std.log.info("KidulWM: blankscreen idle {d}s >= {d}s but playback inhibits (visual={} music={})", .{ idle_us / 1_000_000, timeout_s, server.keybinds.blank.inhibit_visual, server.keybinds.blank.inhibit_audio });
            } else {
                std.log.info("KidulWM: blankscreen idle {d}s >= {d}s — screens OFF", .{ idle_us / 1_000_000, timeout_s });
                server.screensOffSet(true);
                return 0;
            }
        }
        server.rearmBlankTimer();
        return 0;
    }

    /// Mod4+Ctrl+O: send the focused slide to the other stage's deck.
    pub fn moveFocusedToOutputNext(self: *Server) void {
        const window = self.focused_window orelse return;
        const from_output = window.output orelse return;
        var it = self.outputs.iterator(.forward);
        var count: usize = 0;
        while (it.next()) |_| count += 1;
        if (count < 2) return;

        var next: ?*Output = null;
        var seen_current = false;
        it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (seen_current) {
                next = output;
                break;
            }
            if (output == from_output) seen_current = true;
        }
        if (next == null) next = self.outputs.first();
        const target = next orelse return;
        if (target == from_output) return;

        from_output.deck.removeWindow(window.id);
        target.deck.addWindow(window.id);
        window.output = target;
        // Re-enter surfaces so scale/layer hints follow the new stage.
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |output| {
            if (output == target) {
                window.toplevel.base.surface.sendEnter(output.wlr_output);
            } else if (output == from_output) {
                window.toplevel.base.surface.sendLeave(output.wlr_output);
            }
        }
        self.focused_output = target;
        self.focusWindow(window);
        self.warpCursorToFocus();
        self.requestLayout();
    }

    /// Card A (god code, render-path law): when the video slide is focused
    /// AND fullscreen, kplayd's buffer is the sole visible node and wlroots
    /// can scan it out directly — but the overlay_tree node (peek + chrome
    /// rings, already visually empty here) still stacks above it and defeats
    /// Scanout overlay toggle (Card A): when fullscreen video is REVEALED
    /// (idle phase — kplayd's buffer is the sole visible node), drop
    /// overlay_tree so wlroots can scan out directly. During the fade phases
    /// the overlay stays enabled so the peeks fade with the deck under the
    /// curtain. Called from applyLayout and the fullscreen tick's phase edges.
    fn syncScanoutOverlay(self: *Server) void {
        const scanout = self.video_fullscreen and self.curtain_anim.phase == .idle;
        if (scanout)
            std.log.info("KidulWM: scanout candidate — disabling overlay_tree (fullscreen video)", .{});
        self.overlay_tree.node.setEnabled(!scanout);
    }

    pub fn applyLayout(self: *Server) void {
        self.layout_requested.store(false, .monotonic);
        std.log.info("KidulWM: applyLayout called", .{});

        const active_deck = self.currentDeck();
        const current_focused_slide_id: u32 = if (active_deck.empty_slot == .none and active_deck.slides.items.len > 0)
            active_deck.slides.items[active_deck.focused_index].window_id
        else
            0;
        const focus_changed = self.last_focused_slide_id != current_focused_slide_id;

        var any_slides = false;

        var output_it = self.outputs.iterator(.forward);
        while (output_it.next()) |output| {
            const wlr_output = output.wlr_output;
            var box: wlr.Box = undefined;
            self.output_layout.getBox(wlr_output, &box);
            const width = @as(u32, @intCast(box.width));
            const height = @as(u32, @intCast(box.height));
            output.deck.sync(width, height, self.state.gap, self.deck_split, self.deck_orientation);

            // PEEKS RETIRED (2026-12-01, docket 80's second half): there is no
            // per-output edge band any more. The pair above the bar carries the
            // clock and the weather column; Barry's balls carry slide signage and
            // the walk. Nothing here shows or hides furniture on fullscreen — the
            // deck's own chrome does that.

            // KIDULHOME = NO FOCUSED SLIDE (Barticus 2026-12-02). KidulHome is the
            // empty deck, but it is ALSO the slot ABOVE the first slide: ↑ out of
            // the usersBar lands on `empty_slot == .before_first` while the deck
            // still holds the bar, and keying the overlay on `slides.len == 0`
            // alone switched the landing OFF there — the walk up came back to
            // wallpaper ("back up takes you to an empty screen"). The landing is
            // the state with nothing focused, by definition (kidul-flow.md).
            const at_kidulhome = output.deck.atKidulHome();
            self.landingPairRefresh(output, at_kidulhome);
            if (output.deck.slides.items.len == 0) continue;
            any_slides = true;
            // While the overview slide is open on this output, the
            // slides' scene trees are REPARENTED into the card with tile
            // geometry — the row layout below must not touch them.
            if (output.deck.overviewSlideOpen() and output.overview.isOpen()) {
                continue;
            }

            var focused_slide_window: ?*Window = null;
            var active_compositor: ?*Output = null;
            const deck_ptr = &output.deck;
            for (output.deck.slides.items, 0..) |slide, slide_idx| {
                // Compositor-owned slides (home / media player / video) have
                // no client window — they are painted after the loop, at
                // their stock deck rect.
                if (slide.kind != .app) {
                    if (output.deck.empty_slot == .none and slide_idx == output.deck.focused_index and !slide.parked) {
                        active_compositor = output;
                    }
                    continue;
                }
                const window = self.windowById(slide.window_id) orelse continue;
                if (!window.toplevel.base.surface.mapped) continue;

                // Translate output-local deck coords into global scene coords.
                const target = blk: {
                    var t = output.deck.targetForSlide(slide_idx);
                    t.x += box.x;
                    t.y += box.y;
                    break :blk t;
                };
                // When the deck is in an empty-slot state (past the ends of the
                // row), no slide is focused — disable everything.
                const is_focused = output.deck.empty_slot == .none and slide_idx == output.deck.focused_index and !slide.parked;
                const w_changed = window.animation.target_w != @as(f64, @floatFromInt(target.width));
                const h_changed = window.animation.target_h != @as(f64, @floatFromInt(target.height));
                const size_changed = w_changed or h_changed;
                window.setLayoutTarget(target.x, target.y, target.width, target.height);
                if (focus_changed) {
                    window.startTransition(self.current_transition_kind);
                }
                if (is_focused) {
                    // Focused slide: full screen, chrome border, surface scaled to fit.
                    window.scene_tree.node.setEnabled(true);
                    window.clearMiniScale();
                    if (size_changed) {
                        _ = window.toplevel.setSize(@intCast(target.width), @intCast(target.height));
                    }
                    window.setSurfaceOffsetForFocus();
                    window.applyContainment();
                    focused_slide_window = window;
                    // CHROME LAW (slide-unification-spec.md): zero chrome on a
                    // full-bleed slide (single slide fills the output), border
                    // chrome when slides share the output (split / peeks).
                    if (output.deck.focusedSlideIsFullBleed()) {
                        window.clearChrome();
                    } else {
                        window.updateChrome(true, .all);
                    }
                    window.scene_tree.node.raiseToTop();
                    self.overlay_tree.node.raiseToTop();
                } else {
                    // Non-focused slides: disabled, no rendering, no chrome.
                    window.scene_tree.node.setEnabled(false);
                    window.clearMiniScale();
                    window.clearChrome();
                }
            }

            // Compositor-owned slides paint at their stock deck rect (the
            // same targetForSlide geometry a client window gets — walks,
            // peeks, A4 fullscreen all through stock machinery), refreshed
            // after window layout and raised above this output's windows.
            if (output.home_slide.isOpen()) {
                self.homeSlidePaint(output);
            }
            if (output.media_slide.isOpen()) {
                self.mediaSlideRefresh(output);
                if (output.media_slide.tree) |tree| {
                    tree.node.raiseToTop();
                }
                self.overlay_tree.node.raiseToTop();
            }
            if (output.user_home_slide.isOpen()) {
                self.userHomeRefresh(output);
                if (output.user_home_slide.tree) |tree| {
                    tree.node.raiseToTop();
                }
                self.overlay_tree.node.raiseToTop();
            }
            if (output.signin_slide.isOpen()) {
                self.signinSlideRefresh(output);
                if (output.signin_slide.tree) |tree| {
                    tree.node.raiseToTop();
                }
                self.overlay_tree.node.raiseToTop();
            }

            if (deck_ptr == active_deck) {
                if (deck_ptr.empty_slot == .none) {
                    if (active_compositor != null) {
                        // Focus rests on a compositor-owned slide: no client
                        // surface owns the seat.
                        self.clearFocus();
                    } else if (focused_slide_window) |window| {
                        self.focusWindow(window);
                    }
                }
            }
        }

        // Fallback headless mode: no outputs yet.
        if (self.outputs.length() == 0) {
            self.deck.sync(1024, 768, self.state.gap, self.deck_split, self.deck_orientation);
            if (self.deck.slides.items.len > 0) {
                any_slides = true;
                for (self.deck.slides.items, 0..) |slide, slide_idx| {
                    const window = self.windowById(slide.window_id) orelse continue;
                    if (!window.toplevel.base.surface.mapped) continue;
                    const target = self.deck.targetForSlide(slide_idx);
                    const is_focused = self.deck.empty_slot == .none and slide_idx == self.deck.focused_index and !slide.parked;
                    const w_changed = window.animation.target_w != @as(f64, @floatFromInt(target.width));
                    const h_changed = window.animation.target_h != @as(f64, @floatFromInt(target.height));
                    const size_changed = w_changed or h_changed;
                    window.setLayoutTarget(target.x, target.y, target.width, target.height);
                    if (focus_changed) {
                        window.startTransition(self.current_transition_kind);
                    }
                    if (is_focused) {
                        window.scene_tree.node.setEnabled(true);
                        window.clearMiniScale();
                        if (size_changed) {
                            _ = window.toplevel.setSize(@intCast(target.width), @intCast(target.height));
                        }
                        window.setSurfaceOffsetForFocus();
                        window.applyContainment();
                        // CHROME LAW (slide-unification-spec.md): zero chrome on
                        // a full-bleed slide, border chrome when slides share.
                        if (self.deck.focusedSlideIsFullBleed()) {
                            window.clearChrome();
                        } else {
                            window.updateChrome(true, .all);
                        }
                        window.scene_tree.node.raiseToTop();
                        self.overlay_tree.node.raiseToTop();
                        if (self.deck.empty_slot == .none) {
                            self.focusWindow(window);
                        }
                    } else {
                        window.scene_tree.node.setEnabled(false);
                        window.clearMiniScale();
                        window.clearChrome();
                    }
                }
            }
        }

        // KidulHome is the boot root (kidul-flow.md): the deck boots EMPTY; the
        // UserHome (the usersBar) is summoned by ↓/TL, never autostarted.
        // userHomeSpawn is retained for a future autostart need (re-add a
        // boot latch if it is ever wanted).

        if (!any_slides or (active_deck.empty_slot != .none and !active_deck.overviewSlideOpen())) {
            self.clearFocus();
        }

        self.last_focused_slide_id = current_focused_slide_id;

        // Card A (god code): fullscreen video revealed = kplayd scans out.
        // Re-assert the fullscreen z-order FIRST: with the kmedia client as the
        // media card the deck loop above raises that window (black, fullscreen)
        // over kplayd's tree on every layout event, so a single applyLayout
        // would bury a live video — audio fine, screen black.
        self.fullscreenZOrder();
        self.syncScanoutOverlay();
    }

    fn handleLayoutEventFd(_fd: c_int, _mask: wl.EventMask, server: *Server) c_int {
        _ = _fd;
        _ = _mask;
        var buf: [16]u8 = undefined;
        _ = linux.read(server.layout_pipe[0], &buf, buf.len);
        server.applyLayout();
        // Deferred video-slide spawn (see pending_video_spawn). Runs here, on
        // the main loop, OUTSIDE the control socket's readClient parse loop —
        // the spawn's event-loop pump is a legal re-entry from this pipe
        // source, but corrupts readClient's buffer if done inline in
        // handleRequest.
        if (server.pending_video_spawn) |vout| {
            server.pending_video_spawn = null;
            server.videoFullscreenEnter(vout);
        }
        return 0;
    }

    fn pickOutputMode(wlr_output: *wlr.Output) ?*wlr.Output.Mode {
        // Virtual/QEMU outputs advertise a tiny preferred mode (e.g. 1280x800) while
        // offering huge 4K/5K modes. For software-raster GLES2 (kms_swrast) 4K is too
        // heavy, so pick the largest advertised mode up to 1920x1080. This keeps text
        // sharp while leaving enough CPU/GPU headroom for motion.
        const is_virtual = std.mem.startsWith(u8, std.mem.span(wlr_output.name), "Virtual");
        const preferred = wlr_output.preferredMode();
        if (!is_virtual) return preferred;

        var best: ?*wlr.Output.Mode = null;
        var best_pixels: i32 = 0;
        const max_pixels: i32 = 1920 * 1080;
        var it = wlr_output.modes.iterator(.forward);
        while (it.next()) |mode| {
            const pixels = mode.width * mode.height;
            if (pixels > best_pixels and pixels <= max_pixels) {
                best = mode;
                best_pixels = pixels;
            }
        }
        if (best) |b| return b;
        return preferred;
    }

    /// CFC scale law: integer scale only, from pixel density.
    /// TVs lie about physical size in EDID; pixels don't lie. The "retina"
    /// crossover for desktop use is FHD-per-scale-unit: anything at or above
    /// QHD-class (2560px wide) renders at 2x, everything below at 1x.
    /// 24-28" 4K → 2x (right), 27-32" 1440p → 2x (right), 1080p → 1x.
    /// Scale is decided HERE and nowhere else.
    fn pickIntegerScale(wlr_output: *wlr.Output) f32 {
        return pickIntegerScaleForWidth(wlr_output.width, wlr_output.name);
    }

    /// Decide scale from the MODE we are about to commit, never from live
    /// output state: wlr_output.width is 0 until the mode commit lands, and
    /// reading it early silently picks 1x on a 2x panel (Kogan 4K, 2026-09-04:
    /// "HDMI-A-1 0px wide -> scale 1", then mode 3840x2160 committed at
    /// scale 1 — slides quartered, tray stranded bottom-left).
    fn pickIntegerScaleForWidth(width: i32, name: [*c]const u8) f32 {
        const scale: f32 = if (width >= 2560) 2.0 else 1.0;
        std.log.info("KidulWM: output {s} {d}px wide -> scale {d:.0}", .{ name, width, scale });
        return scale;
    }

    /// Scale is decided in handleNewOutput and nowhere else. Every surface on
    /// this output must hear about it, or a client that mapped while the
    /// output was at scale 1 keeps committing scale-1 buffers — rendered 1:1
    /// physical on a 2x panel, they occupy the top-left quarter (the Kogan
    /// 4K bug, 2026-09-04).
    pub fn syncOutputScaleToWindows(self: *Server, wlr_output: *wlr.Output, scale: f32) void {
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            const wo = window.output orelse continue;
            if (wo.wlr_output != wlr_output) continue;
            const surface = window.toplevel.base.surface;
            wlr.FractionalScaleManagerV1.notifyScale(surface, scale);
            surface.sendEnter(wlr_output);
            const target = window.animation;
            const tw: i32 = @intFromFloat(@max(0.0, target.target_w));
            const th: i32 = @intFromFloat(@max(0.0, target.target_h));
            if (tw > 0 and th > 0) {
                _ = window.toplevel.setSize(tw, th);
                _ = window.toplevel.base.scheduleConfigure();
            }
            std.log.info("KidulWM: scale sync id={d} output={s} scale={d:.0} reconfigure={d}x{d}", .{ window.id, wlr_output.name, scale, tw, th });
        }
    }

    fn handleNewOutput(listener: *wl.Listener(*wlr.Output), wlr_output: *wlr.Output) void {
        const self: *Server = @fieldParentPtr("new_output", listener);

        if (!wlr_output.initRender(self.renderer_allocator, self.renderer)) {
            self.recordOutputDrop(wlr_output, .init_render, null);
            return;
        }

        var state = wlr.Output.State.init();
        defer state.finish();
        state.setEnabled(true);
        // Single enable+mode commit: the two-commit split (enable first,
        // then mode) left bare-metal connectors dark — some DRM drivers
        // reject enable-without-mode or the follow-up mode commit, and we
        // then dropped the output entirely. Reverted to the shape that
        // found the second screen.
        if (pickOutputMode(wlr_output)) |mode| {
            state.setMode(mode);
        } else {
            state.setCustomMode(1024, 768, 60_000);
        }
        // CFC scale law: integer scale only, auto from pixel density,
        // committed atomically with the mode so layout/clients never see a
        // 1x frame. Scale must be decided from the MODE WE JUST CHOSE —
        // wlr_output.width is still 0 here (mode not yet committed), which
        // is exactly how the Kogan 4K got scale 1 (2026-09-04).
        const committed_width: i32 = if (state.mode) |m| m.width else state.custom_mode.width;
        var scale = pickIntegerScaleForWidth(committed_width, wlr_output.name);
        // User fractional override from outputs.toml [arrange] — e.g.
        // scale = 1.7. Overrides the auto law for this output only; the
        // logical box is physical/scale so fractional gives a larger
        // logical desktop than integer 2x.
        if (self.output_arrangement.find(std.mem.span(wlr_output.name))) |p| {
            if (p.scale) |s| {
                scale = s;
                std.log.info("KidulWM: output {s} scale override {d:.2} (outputs.toml)", .{ wlr_output.name, s });
            }
        }
        state.setScale(scale);
        if (!wlr_output.commitState(&state)) {
            self.recordOutputDrop(wlr_output, .commit_state, null);
            return;
        }

        std.log.info("KidulWM: new output {s} {d}x{d} scale={d:.0} phys={d}x{d}mm drm_fd={d}", .{ wlr_output.name, wlr_output.width, wlr_output.height, scale, wlr_output.phys_width, wlr_output.phys_height, wlr_output.backend.getDrmFd() });
        // Placement is declared physical reality (outputs.toml [arrange]),
        // in logical units. Unknown outputs fall back to addAuto (extend right).
        // Two outputs must never land at the same origin — that is how the
        // mirror incident happened.
        if (self.output_arrangement.find(std.mem.span(wlr_output.name))) |p| {
            _ = self.output_layout.add(wlr_output, p.x, p.y) catch |err| {
                self.recordOutputDrop(wlr_output, .layout_add, err);
                return;
            };
            std.log.info("KidulWM: placed output {s} at {d},{d} (declared)", .{ wlr_output.name, p.x, p.y });
        } else {
            _ = self.output_layout.addAuto(wlr_output) catch |err| {
                self.recordOutputDrop(wlr_output, .layout_add, err);
                return;
            };
            std.log.info("KidulWM: placed output {s} via addAuto (no declared position)", .{wlr_output.name});
        }
        // Prefer the layout-managed scene output (attachOutputLayout creates
        // one per layout output and keeps its position synced to the layout
        // coordinates — this is what stops the mirror). But never drop an
        // output: if the layout-managed one is missing (e.g. the layout
        // remove/re-add cycle in arrangeOutputsLive raced us), fall back to
        // creating our own and pinning it to the declared layout position.
        // An output we refuse to drive is a black screen.
        const scene_output = self.scene.getSceneOutput(wlr_output) orelse blk: {
            std.log.warn("KidulWM: no layout-managed scene output for {s}; creating fallback", .{wlr_output.name});
            const so = self.scene.createSceneOutput(wlr_output) catch |err| {
                self.recordOutputDrop(wlr_output, .scene_output, err);
                return;
            };
            var box: wlr.Box = undefined;
            self.output_layout.getBox(wlr_output, &box);
            so.setPosition(box.x, box.y);
            break :blk so;
        };
        const output = self.allocator.create(Output) catch |err| {
            self.recordOutputDrop(wlr_output, .alloc, err);
            return;
        };
        output.init(self, wlr_output, scene_output);
        std.log.info("KidulWM: output added to layout", .{});
        // Give this output its own wallpaper node, sized to its logical box
        // with fill-contain (no crop). Must happen after placement so the box
        // coordinates are real.
        output.setupWallpaper(self);
        // Boot cursor placement: the hardware cursor starts at 0,0 — the
        // shared corner of the layout, a no-man's-land belonging to no stage
        // (top edge of the laptop when docked). The first output to land
        // claims it: warp to the centre of that output's box and adopt the
        // stage, so the very first click/keypress does something. When
        // docked, the declared main screen (origin 0,0 = Kogan) is driven
        // first and wins; undocked, the laptop is the only candidate.
        if (self.focused_output == null) {
            var box: wlr.Box = undefined;
            self.output_layout.getBox(wlr_output, &box);
            const cx = @as(f64, @floatFromInt(box.x)) + @as(f64, @floatFromInt(box.width)) / 2.0;
            const cy = @as(f64, @floatFromInt(box.y)) + @as(f64, @floatFromInt(box.height)) / 2.0;
            _ = self.cursor.warp(null, cx, cy);
            self.cursor_x = cx;
            self.cursor_y = cy;
            self.focused_output = output;
            std.log.info("KidulWM: boot cursor parked on {s} at {d:.0},{d:.0}", .{ wlr_output.name, cx, cy });
        }
        // Compute layout immediately so window panels appear on the first frame,
        // instead of waiting for the asynchronous layout-event loop tick.
        self.applyLayout();
        // PEEKS RETIRED (2026-12-01): the band was born here on every output
        // birth; nothing is born here now. The pair paints from the card pass.
        // BOOT LADDER (A5): the first output to land spawns the media
        // PLAYER appliance as a normal compositor-owned app slide — first
        // frame, first focus. No home slide exists at keyless boot.
        // BOOT TARGET (boot-state.md LOCKED 2026-10-19): the ladder is gated
        // by the boot-target SETTING (boot.toml), not a hardcoded env bool.
        // target=tv spawns the media PLAYER appliance (the A5 ladder);
        // pc/remember-last/<app-id> are the post-#24 far side and leave
        // keyless boot empty. KIDULWM_BOOT_MEDIA=1 is a DEPRECATED transition
        // shim: the TV golden image still sets it until its boot.toml ships
        // (then the shim is deleted).
        const boot_media = self.boot.target == .tv or blk: {
            const val = std.c.getenv("KIDULWM_BOOT_MEDIA") orelse break :blk false;
            break :blk std.mem.eql(u8, std.mem.span(val), "1");
        };
        if (boot_media and !self.boot_player_spawned) {
            self.boot_player_spawned = true;
            _ = output.deck.addCompositorSlide(.media_player, 0, false);
            self.mediaSlideOpen(output);
        }
        // Tell any windows already on this output about the committed scale
        // (they may have mapped while the output was still at scale 1).
        self.syncOutputScaleToWindows(wlr_output, scale);
        self.requestLayout();
        self.ft_scale += 1;
        wlr_output.scheduleFrame();
    }

    fn handleBackendDestroy(listener: *wl.Listener(*wlr.Backend), backend: *wlr.Backend) void {
        const self: *Server = @fieldParentPtr("backend_destroy", listener);
        _ = self;
        _ = backend;
        std.log.info("KidulWM: backend destroyed", .{});
    }

    fn handleNewToplevelDecoration(listener: *wl.Listener(*wlr.XdgToplevelDecorationV1), decoration: *wlr.XdgToplevelDecorationV1) void {
        const self: *Server = @fieldParentPtr("new_toplevel_decoration", listener);
        // Some clients create the decoration object before the xdg surface is
        // initialized.  wlroots asserts when scheduling a configure on an
        // uninitialized surface, so skip the explicit mode set in that case;
        // the client/server default will apply once the surface is ready.
        const toplevel = decoration.toplevel;
        if (!toplevel.base.initialized) {
            return;
        }
        // Default to server-side decorations (no client title bars). Honour the
        // user's explicit override when they want title bars, but signature look
        // means SSD by default.
        const mode: wlr.XdgToplevelDecorationV1.Mode = if (self.theme.show_title_bars) .client_side else .server_side;
        _ = decoration.setMode(mode);
    }

    fn handleNewXdgToplevel(listener: *wl.Listener(*wlr.XdgToplevel), toplevel: *wlr.XdgToplevel) void {
        const self: *Server = @fieldParentPtr("new_xdg_toplevel", listener);
        std.log.info("KidulWM: new toplevel", .{});
        const window = Window.create(self, toplevel) catch |err| {
            std.log.err("failed to create window for toplevel: {}", .{err});
            return;
        };
        // CARD 2b slice 3: kplayd's video surface (app_id "com.kidulworks.kplay")
        // is NOT a normal slide — no deck entry, no chrome, no focus. It is
        // tracked server-side and pinned over the video slide's rect every
        // layout (placeKplayWindow). It stays a toplevel child of the video
        // slide's host surface (xdg-foreign), never a wl_subsurface.
        if (toplevel.app_id) |app_id| {
            if (std.mem.eql(u8, std.mem.sliceTo(app_id, 0), "com.kidulworks.kplay")) {
                window.is_kplay = true;
                self.kplay_window = window;
                std.log.info("KidulWM: kplayd video toplevel tracked id={d} (no deck/chrome/focus)", .{window.id});
                return;
            }
        }
        self.windows.append(window);
    }

    /// kplayd sets its app_id ("com.kidulworks.kplay") AFTER xdg_toplevel creation
    /// (get_toplevel precedes set_app_id by protocol order), so
    /// handleNewXdgToplevel — which reads toplevel.app_id at creation — always
    /// sees null and appends kplayd's video surface to the normal window list.
    /// Re-classify here, on set_app_id, and pull the window out of the deck
    /// citizens: kplayd's video surface gets no slide, no chrome, no focus —
    /// placeKplayWindow pins it over the video slide rect instead.
    /// Idempotent: a toplevel already born with the app_id set (the early
    /// handleNewXdgToplevel path) is already is_kplay and is skipped.
    pub fn classifyKplay(self: *Server, window: *Window) void {
        if (window.is_kplay) return;
        if (!std.mem.eql(u8, window.app_id.asSlice(), "com.kidulworks.kplay")) return;
        window.is_kplay = true;
        self.kplay_window = window;
        if (window.link.prev != null) window.link.remove();
        std.log.info("KidulWM: kplayd video toplevel classified id={d} (no deck/chrome/focus)", .{window.id});
    }

    fn handleNewLayerSurface(listener: *wl.Listener(*wlr.LayerSurfaceV1), layer_surface: *wlr.LayerSurfaceV1) void {
        const self: *Server = @fieldParentPtr("new_layer_surface", listener);
        std.log.info("KidulWM: new layer surface ns={s} layer={s}", .{
            layer_surface.namespace,
            @tagName(layer_surface.pending.layer),
        });
        _ = LayerSurface.create(self, layer_surface) catch |err| {
            std.log.err("failed to create layer surface: {}", .{err});
            return;
        };
    }

    fn handleOutputLayoutChange(listener: *wl.Listener(*wlr.OutputLayout), output_layout_arg: *wlr.OutputLayout) void {
        const self: *Server = @fieldParentPtr("output_layout_change", listener);
        _ = output_layout_arg;

        var box: wlr.Box = undefined;
        self.output_layout.getBox(null, &box);
        self.updateBackgroundLayout(&box);

        self.applyLayout();
        self.requestLayout();
    }

    /// Resolve the copying app's app_id from the focused surface (v0.4): the
    /// FLOW LEAVE (docs/law/flow-leave.md; Barticus 2026-11-29: "nothing warm that
    /// could become hidden — back up to the bar = quit — clean cuts and hard
    /// stops"). Up at an app's DECLARED TOP SPOT is the system's verb, not the
    /// app's: the column CLOSES — never parked, never left warm — and the landing
    /// is the deck's own rule (SlideDeck.removeWindow: a UserHome above takes
    /// focus; a deck keeps back-home.md's neighbour). Returns false when the app
    /// has not declared its top, and then the key belongs to the app.
    pub fn flowClaimUp(self: *Server) bool {
        const win = self.focused_window orelse return false;
        if (!win.at_home) return false;
        win.at_home = false;
        std.log.info("KidulWM: flow leave — Up at the top of {s}", .{self.focusedAppId()});
        win.toplevel.sendClose();
        return true;
    }

    /// The app_id of the focused surface's window. The relay to klipd assumes the
    /// client that just set a selection is ~always the focused window.
    /// zig-wlroots doesn't expose wlr_data_source.resource, so the source's
    /// client isn't reachable from the event — the focused surface is the route.
    fn focusedAppId(self: *Server) []const u8 {
        const surface = self.seat.keyboard_state.focused_surface orelse return "";
        var it = self.windows.iterator(.forward);
        while (it.next()) |window| {
            if (window.toplevel.base.surface == surface) return window.app_id.asSlice();
        }
        return "";
    }

    /// Relay `seat-set <slot> <app_id>` to klipd over klip.sock (fire-and-forget).
    /// Lazily connects; on a write failure (klipd restarted -> stale fd) drops
    /// and retries once so the identity for the triggering copy is not lost.
    fn relaySeatSet(self: *Server, slot: []const u8, app_id: []const u8) void {
        if (app_id.len == 0) return;
        var attempt: u8 = 0;
        while (attempt < 2) : (attempt += 1) {
            if (self.klip_fd < 0) {
                var pbuf: [256]u8 = undefined;
                const path = blk: {
                    if (std.c.getenv("XDG_RUNTIME_DIR")) |d|
                        break :blk std.fmt.bufPrint(&pbuf, "{s}/klip.sock", .{std.mem.span(d)}) catch return;
                    break :blk std.fmt.bufPrint(&pbuf, "/run/user/{d}/klip.sock", .{linux.getuid()}) catch return;
                };
                const fd: linux.fd_t = @intCast(linux.socket(linux.AF.UNIX, linux.SOCK.SEQPACKET | linux.SOCK.CLOEXEC | linux.SOCK.NONBLOCK, 0));
                if (fd < 0) return;
                var addr: linux.sockaddr.un = .{ .family = linux.AF.UNIX, .path = @splat(0) };
                if (path.len >= addr.path.len) {
                    _ = linux.close(fd);
                    return;
                }
                @memcpy(addr.path[0..path.len], path);
                if (linux.connect(fd, @ptrCast(&addr), @sizeOf(linux.sockaddr.un)) != 0) {
                    _ = linux.close(fd);
                    return; // klipd not up yet — retry on the next relay
                }
                self.klip_fd = fd;
            }
            var line: [512]u8 = undefined;
            const msg = std.fmt.bufPrint(&line, "seat-set {s} {s}\n", .{ slot, app_id }) catch return;
            const n = linux.write(self.klip_fd, msg.ptr, msg.len);
            if (@as(isize, @bitCast(n)) > 0) return; // delivered
            // Stale fd (klipd restarted): drop and reconnect on the retry.
            _ = linux.close(self.klip_fd);
            self.klip_fd = -1;
        }
    }

    fn handleRequestSetSelection(listener: *wl.Listener(*wlr.Seat.event.RequestSetSelection), event: *wlr.Seat.event.RequestSetSelection) void {
        const self: *Server = @fieldParentPtr("request_set_selection", listener);
        self.relaySeatSet("standard", self.focusedAppId());
        wlr.Seat.setSelection(self.seat, event.source, event.serial);
    }

    fn handleRequestSetPrimarySelection(listener: *wl.Listener(*wlr.Seat.event.RequestSetPrimarySelection), event: *wlr.Seat.event.RequestSetPrimarySelection) void {
        const self: *Server = @fieldParentPtr("request_set_primary_selection", listener);
        self.relaySeatSet("primary", self.focusedAppId());
        wlr.Seat.setPrimarySelection(self.seat, event.source, event.serial);
    }

    /// Re-place every output from the declared arrangement (outputs.toml).
    /// Live fix for a mirrored session; assumes config already validated.
    pub fn arrangeOutputsLive(self: *Server) void {
        self.output_arrangement = output_layout_config.load(self.allocator);
        var it = self.outputs.iterator(.forward);
        var placed: usize = 0;
        while (it.next()) |output| {
            const name = std.mem.span(output.wlr_output.name);
            self.output_layout.remove(output.wlr_output);
            if (self.output_arrangement.find(name)) |p| {
                _ = self.output_layout.add(output.wlr_output, p.x, p.y) catch {
                    _ = self.output_layout.addAuto(output.wlr_output) catch continue;
                    continue;
                };
            } else {
                _ = self.output_layout.addAuto(output.wlr_output) catch continue;
            }
            placed += 1;
        }
        std.log.info("KidulWM: arrange_outputs re-placed {d} outputs", .{placed});
    }

    /// C3 select — switch a stage's mode (kadence) at runtime. Content-aware
    /// mode select's conductor primitive: the usher decides, this executes.
    /// Prefers an EXISTING EDID mode matching the request (setMode — the
    /// connector's real, tested timing); only when the panel doesn't advertise
    /// one do we generate a synthetic STANDARD-CVT custom mode (reduced
    /// blanking OFF). setCustomMode on a NATIVE/preferred resolution emits a
    /// standard-CVT timing the Kogan can't sync -> black screen (verdict 76).
    /// Scale re-picked by the CFC law unless overridden, committed atomically,
    /// then every window on that output is re-notified of the new scale. A mode
    /// whose standard-CVT clock exceeds the panel's EDID dotclock cap is
    /// rejected by the connector — the commit fails, we report it, and the
    /// output is untouched (a failed commit never leaves a half-mode).
    pub fn setStageKadence(self: *Server, name: []const u8, width: u32, height: u32, refresh_mhz: u32, scale_override: ?f32) ipc.message.Response {
        var oit = self.outputs.iterator(.forward);
        while (oit.next()) |output| {
            if (!std.mem.eql(u8, std.mem.span(output.wlr_output.name), name)) continue;

            var state = wlr.Output.State.init();
            defer state.finish();
            state.setEnabled(true);
            if (findMode(output.wlr_output, width, height, refresh_mhz)) |m| {
                state.setMode(m);
            } else {
                state.setCustomMode(@intCast(width), @intCast(height), @intCast(refresh_mhz));
            }
            const scale = scale_override orelse pickIntegerScaleForWidth(@intCast(width), output.wlr_output.name);
            state.setScale(scale);
            if (!output.wlr_output.commitState(&state)) {
                std.log.err("KidulWM: kadence {s} -> {d}x{d}@{d}mHz commit FAILED (rejected by connector?)", .{ name, width, height, refresh_mhz });
                return .{ .ok = false, .message = "kadence commit failed — mode rejected by connector (dotclock cap?)" };
            }
            self.syncOutputScaleToWindows(output.wlr_output, scale);
            std.log.info("KidulWM: kadence {s} -> {d}x{d}@{d}mHz scale={d:.2}", .{ name, width, height, refresh_mhz, scale });
            return .{ .ok = true, .message = "kadence applied" };
        }
        return .{ .ok = false, .message = "no such output" };
    }

    /// Find an EDID-advertised mode matching a requested width/height/refresh
    /// (mHz). Refresh is matched within ±1 Hz so a 59.94 panel mode satisfies a
    /// "60" request and 23.976 satisfies "24" — we want the connector's exact
    /// timing, not a synthetic CVT re-derivation of the same nominal mode.
    fn findMode(wlr_output: *wlr.Output, width: u32, height: u32, refresh_mhz: u32) ?*wlr.Output.Mode {
        const w: i32 = @intCast(width);
        const h: i32 = @intCast(height);
        const r: i32 = @intCast(refresh_mhz);
        var it = wlr_output.modes.iterator(.forward);
        while (it.next()) |mode| {
            if (mode.width != w) continue;
            if (mode.height != h) continue;
            const diff: i32 = mode.refresh - r;
            if (diff >= -1000 and diff <= 1000) return mode;
        }
        return null;
    }

    fn updateBackgroundLayout(self: *Server, box: *const wlr.Box) void {
        // The global fallback rect covers the whole layout box. Per-output
        // wallpaper buffers are sized in setupWallpaper; nothing to do here.
        if (self.background.rect) |rect| {
            rect.setSize(box.width, box.height);
        }
        if (self.background.node) |node| {
            node.setPosition(box.x, box.y);
        }
    }

    fn loadWallpaper(self: *Server, path: []const u8) !void {
        _ = path;
        // Runtime reloads route through the worker too; a reload mid-boot
        // just replaces the pending result (last write wins on the pipe).
        // Nothing to do synchronously here.
        _ = self;
    }

    /// Spawn the wallpaper worker thread + arm the event-loop fd that
    /// receives its result. The worker decodes the PNG OFF the boot path;
    /// the main thread builds buffers in handleWallpaperEventFd.
    fn spawnWallpaperWorker(self: *Server, event_loop: *wl.EventLoop) !void {
        const fds = blk: {
            var fds: [2]c_int = undefined;
            const rc = linux.pipe(&fds);
            if (rc != 0) return error.PipeCreateFailed;
            break :blk fds;
        };
        self.wallpaper_pipe = fds;
        self.wallpaper_source = try event_loop.addFd(*Server, fds[0], .{ .readable = true }, handleWallpaperEventFd, self);
        self.wallpaper_thread = try std.Thread.spawn(.{}, wallpaperThreadMain, .{self});
    }

    fn wallpaperThreadMain(server: *Server) void {
        const wp_home = std.c.getenv("HOME") orelse "/home/kidul";
        var path_buf: [4096]u8 = undefined;
        const wp_path = std.fmt.bufPrint(&path_buf, "{s}/Pictures/Wallpapers/theWallpaper.png", .{wp_home}) catch unreachable;

        var result: WallpaperResult = .{ .pixels = &[_]u8{}, .width = 0, .height = 0, .stride = 0, .ok = false };
        if (render_image.Image.loadPng(wp_path)) |image| {
            const len: usize = @intCast(image.stride * image.height);
            const copy = std.heap.page_allocator.alloc(u8, len) catch null;
            if (copy) |buf| {
                @memcpy(buf, image.data[0..len]);
                result = .{ .pixels = buf, .width = image.width, .height = image.height, .stride = image.stride, .ok = true };
                std.log.info("KidulWM: wallpaper decoded on worker ({d}x{d})", .{ image.width, image.height });
            }
            image.deinit();
        } else |err| {
            std.log.warn("KidulWM: wallpaper decode failed: {}", .{err});
        }

        // Publish THEN signal; main thread reads result only after the byte.
        server.wallpaper_result = result;
        _ = linux.write(server.wallpaper_pipe[1], &[_]u8{1}, 1);
    }

    fn handleWallpaperEventFd(fd: c_int, mask: wl.EventMask, server: *Server) c_int {
        _ = fd;
        _ = mask;
        var buf: [8]u8 = undefined;
        _ = linux.read(server.wallpaper_pipe[0], &buf, buf.len);
        const result = server.wallpaper_result orelse return 0;
        server.wallpaper_result = null;
        if (server.wallpaper_thread) |t| {
            t.join();
            server.wallpaper_thread = null;
        }
        if (!result.ok) return 0;

        // Tear down any old per-output nodes + master buffer.
        var it = server.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (output.wallpaper_scene_buffer) |sb| {
                sb.node.destroy();
                output.wallpaper_scene_buffer = null;
            }
            output.setupWallpaperReveal(server, null);
        }
        if (server.wallpaper_reveal_wlr_buffer) |b| wlr.Buffer.drop(b);
        server.wallpaper_reveal_wlr_buffer = null;
        server.wallpaper_anim.active = false;
        if (server.background.image_buffer) |buffer| wlr.Buffer.drop(buffer);
        server.background.image_buffer = null;

        // The permanent wallpaper buffer gets MASTER pixels from frame zero
        // and is never touched by the animation again.
        const buffer = DataBuffer.create(result.pixels, result.width, result.height, result.stride) catch return 0;
        // Keep background.rect/node as the permanent bottom anchor: the
        // rect still fills letterbox bars around the wallpaper, and
        // setupWallpaper places the wallpaper node directly above it.
        server.background.image_buffer = buffer;
        server.background.image_scene_buffer = null;

        var it2 = server.outputs.iterator(.forward);
        while (it2.next()) |output| {
            output.setupWallpaper(server);
        }

        // Boot reveal ("butterfly"): build a palette-tinted copy as a
        // transient fullscreen overlay ABOVE the wallpaper, fading 1->0.
        // Fade-only law (2026-09-07): opacity ramps are GPU-free (one float
        // on the scene node); the per-pixel iris/wipe/whirlpool passes were
        // the CPU storm, so they're gone for good.
        const tinted = std.heap.page_allocator.dupe(u8, result.pixels) catch null;
        var reveal_buffer: ?*wlr.Buffer = null;
        if (tinted) |t| {
            const bg = server.background.color;
            const tr: u32 = @intFromFloat(@min(255, @max(0, bg[0] * 255)));
            const tg: u32 = @intFromFloat(@min(255, @max(0, bg[1] * 255)));
            const tb: u32 = @intFromFloat(@min(255, @max(0, bg[2] * 255)));
            var i: usize = 0;
            while (i + 3 < t.len) : (i += 4) {
                // ARGB32 in memory on LE = B,G,R,A bytes.
                t[i] = @intCast((@as(u32, t[i]) + tb) / 2);
                t[i + 1] = @intCast((@as(u32, t[i + 1]) + tg) / 2);
                t[i + 2] = @intCast((@as(u32, t[i + 2]) + tr) / 2);
            }
            if (DataBuffer.create(t, result.width, result.height, result.stride) catch null) |rb| {
                // create() owns a copy of the pixels now — release our dupe.
                std.heap.page_allocator.free(t);
                reveal_buffer = rb;
            } else {
                std.heap.page_allocator.free(t);
            }
        }
        server.wallpaper_reveal_wlr_buffer = reveal_buffer;

        var it3 = server.outputs.iterator(.forward);
        while (it3.next()) |output| output.setupWallpaperReveal(server, reveal_buffer);

        if (reveal_buffer != null) {
            server.wallpaper_anim = .{ .active = true, .start_us = animation.nowUs(), .effect = .fade, .progress = 0 };
            var it4 = server.outputs.iterator(.forward);
            while (it4.next()) |output| {
                server.ft_reveal += 1;
                output.wlr_output.scheduleFrame();
            }
            std.log.info("KidulWM: wallpaper reveal 'fade' started", .{});
        }
        return 0;
    }

    /// Per-frame reveal tick, called from Output.handleFrame while active.
    /// progress 0..1 smoothstepped over 2.2s; blends tinted->master per the
    /// effect's mask, then commits the final master pixels once at the end.
    fn tickWallpaperReveal(self: *Server, now_us: u64) void {
        if (!self.wallpaper_anim.active) return;
        const duration_us: u64 = 2_200_000;
        const elapsed = now_us -| self.wallpaper_anim.start_us;
        var t: f64 = @as(f64, @floatFromInt(elapsed)) / @as(f64, @floatFromInt(duration_us));
        if (t >= 1.0) t = 1.0;
        const p = t * t * (3.0 - 2.0 * t); // smoothstep
        self.wallpaper_anim.progress = p;

        // Fade-only: one opacity float per output overlay. No pixel passes,
        // no mutation of the permanent wallpaper buffer.
        const opacity: f32 = @floatCast(1.0 - p);
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            if (output.wallpaper_reveal_buffer) |sb| sb.setOpacity(opacity);
        }

        if (t >= 1.0) {
            // Curtain law: at rest the overlay is GONE, not parked. Destroy
            // the nodes and drop the tinted buffer; the wallpaper below has
            // held master pixels since boot frame zero.
            var it2 = self.outputs.iterator(.forward);
            while (it2.next()) |output| output.setupWallpaperReveal(self, null);
            if (self.wallpaper_reveal_wlr_buffer) |b| wlr.Buffer.drop(b);
            self.wallpaper_reveal_wlr_buffer = null;
            self.wallpaper_anim.active = false;
            std.log.info("KidulWM: wallpaper reveal complete", .{});
        } else {
            // Re-arm so the reveal advances at the output's refresh rate.
            var it3 = self.outputs.iterator(.forward);
            while (it3.next()) |output| {
                self.ft_reveal += 1;
                output.wlr_output.scheduleFrame();
            }
        }
    }

    fn handleShutdownTimer(server: *@This()) c_int {
        server.wl_server.terminate();
        return 0;
    }

    pub fn requestQuit(self: *Server) void {
        const event_loop = self.wl_server.getEventLoop();
        const source = event_loop.addTimer(*@This(), handleShutdownTimer, self) catch |err| {
            std.log.err("failed to schedule quit timer: {}", .{err});
            return;
        };
        source.timerUpdate(1) catch |err| {
            std.log.err("failed to arm quit timer: {}", .{err});
        };
    }

    /// Notification ingress (stage 2): append to the minimal home-slide
    /// feed store and wake outputs so an open home slide re-renders.
    /// Priority/action/display_mode survive in the signature for IPC
    /// compatibility but the store keeps title/body/source only.
    pub fn notificationAdd(self: *Server, title: []const u8, body: []const u8, source_id: []const u8, priority: ?[]const u8, action_id: ?[]const u8, display_mode: ?[]const u8) void {
        _ = priority;
        _ = action_id;
        _ = display_mode;
        self.notifications.add(title, body, source_id);
        var it = self.outputs.iterator(.forward);
        while (it.next()) |output| {
            self.ft_notify += 1;
            output.wlr_output.scheduleFrame();
        }
    }

    pub fn nextAnimationKind(self: *Server) void {
        self.current_transition_kind = switch (self.current_transition_kind) {
            .snap => .wobble,
            .wobble => .ripple,
            .ripple => .snap,
        };
        std.log.info("KidulWM: animation preset -> {s}", .{@tagName(self.current_transition_kind)});
    }

    /// CUE KUSHD (the usher) with a one-word verb — the door's way out.
    /// A fork would be WRONG here: fork inherits the conductor's uid (990), and
    /// the data that lives behind a cued act is not the face's to read. This is
    /// the doctrine in one function: the face ASKS, the usher SEATS, and the
    /// seat's class decides the identity. Fire-and-forget — kushd seats from its
    /// own bill and logs the result; there is nothing to wait for.
    pub fn cueKushd(self: *Server, verb: []const u8) void {
        _ = self;
        const path: []const u8 = blk: {
            if (std.c.getenv("KUSH_SOCK")) |s| break :blk std.mem.span(s);
            break :blk "/tmp/kushd.sock";
        };
        const fd: linux.fd_t = @intCast(linux.socket(linux.AF.UNIX, linux.SOCK.STREAM | linux.SOCK.CLOEXEC, 0));
        if (fd < 0) {
            std.log.warn("KidulWM: cue {s}: socket() failed", .{verb});
            return;
        }
        var addr: linux.sockaddr.un = .{ .family = linux.AF.UNIX, .path = @splat(0) };
        if (path.len >= addr.path.len) {
            _ = linux.close(fd);
            return;
        }
        @memcpy(addr.path[0..path.len], path);
        if (linux.connect(fd, @ptrCast(&addr), @sizeOf(linux.sockaddr.un)) != 0) {
            _ = linux.close(fd);
            std.log.warn("KidulWM: cue {s}: kushd not reachable at {s}", .{ verb, path });
            return;
        }
        var buf: [64]u8 = undefined;
        if (verb.len + 1 > buf.len) {
            _ = linux.close(fd);
            return;
        }
        @memcpy(buf[0..verb.len], verb);
        buf[verb.len] = '\n';
        const wn = linux.write(fd, &buf, verb.len + 1);
        _ = linux.close(fd);
        if (@as(isize, @bitCast(wn)) <= 0) {
            std.log.warn("KidulWM: cue {s}: write failed", .{verb});
            return;
        }
        std.log.info("KidulWM: cued kushd \"{s}\"", .{verb});
    }

    pub fn spawnCommand(self: *Server, cmd: []const u8) void {
        _ = self;
        const pid = linux.fork();
        if (@as(isize, @bitCast(pid)) < 0) {
            std.log.warn("KidulWM: fork failed for spawn", .{});
            return;
        }
        if (pid != 0) return;

        // stdin from /dev/null; stdout+stderr APPEND to a spawn log so a
        // spawned app's crash reason survives. kboot pre-creates
        // /var/log/kushd-spawn.log world-writable (0666) because the seat is
        // non-root and cannot create files in root-owned /var/log. Without
        // this, ktty's OpenptyFailed etc. vanished into /dev/null — the
        // "insta-crash with no explanation" trap.
        const devnull = linux.open("/dev/null", .{ .ACCMODE = .RDONLY }, 0);
        if (@as(isize, @bitCast(devnull)) >= 0) {
            const fd: i32 = @intCast(devnull);
            _ = linux.dup2(fd, linux.STDIN_FILENO);
            _ = linux.close(fd);
        }
        const spawnlog = linux.open("/var/log/kushd-spawn.log", .{ .ACCMODE = .WRONLY, .APPEND = true }, 0);
        if (@as(isize, @bitCast(spawnlog)) >= 0) {
            const fd: i32 = @intCast(spawnlog);
            _ = linux.dup2(fd, linux.STDOUT_FILENO);
            _ = linux.dup2(fd, linux.STDERR_FILENO);
            _ = linux.close(fd);
        }

        const child_allocator = std.heap.page_allocator;
        var it = std.mem.tokenizeScalar(u8, cmd, ' ');
        var argv: [33:null]?[*:0]const u8 = undefined;
        var argc: usize = 0;
        while (it.next()) |arg| {
            if (argc >= argv.len - 1) break;
            const z = child_allocator.dupeSentinel(u8, arg, 0) catch break;
            argv[argc] = z.ptr;
            argc += 1;
        }
        if (argc == 0) {
            std.log.warn("KidulWM: empty spawn command", .{});
            linux.exit(127);
        }
        argv[argc] = null;

        // I1 (Card 1.5): inherit the compositor's own environment — identity
        // (WAYLAND_DISPLAY, XDG_RUNTIME_DIR) and CSD policy (GTK_CSD) flow
        // from one authority. Tentacle-specific needs live in the per-app
        // wrapper (launch-kidul-terminal.sh), not here.
        const envp: [*:null]const ?[*:0]const u8 = @ptrCast(std.c.environ);
        _ = linux.execve(argv[0].?, &argv, envp);
        linux.exit(127);
    }

    pub fn handlePointerMove(self: *Server, _: f64, _: f64) bool {
        // Params ignored: wlroots owns the cursor; hit-test the clamped truth.
        // The peek has NO hover state (furniture, not a widget) — motion is
        // never claimed here.
        self.syncCursorMirror();
        return false;
    }

    pub fn handlePointerClick(self: *Server, _: f64, _: f64) bool {
        // Params ignored: wlroots owns the cursor; hit-test the clamped truth.
        self.syncCursorMirror();
        const x = self.cursor_x;
        const y = self.cursor_y;
        // Overview slide open: click a tile to focus that slide
        // (unpark if needed), or click empty card space to close.
        const deck = self.currentDeck();
        if (deck.overview_slide_open) {
            const xi: i32 = @intFromFloat(x);
            const yi: i32 = @intFromFloat(y);
            if (self.overviewSlideHitTest(xi, yi)) |idx| {
                _ = deck.unparkIndex(idx);
                var it = self.outputs.iterator(.forward);
                while (it.next()) |output| {
                    if (&output.deck == deck) self.overviewSlideClose(output);
                }
                deck.overview_slide_open = false;
                deck.empty_slot = .none;
                deck.focused_index = idx;
                const win_id = deck.slides.items[idx].window_id;
                self.focused_window_id = win_id;
                if (self.windowById(win_id)) |window| {
                    if (window.toplevel.base.surface.mapped) self.focusWindow(window);
                }
            } else {
                self.overviewToggle(); // empty space = close, back to sender
            }
            self.requestLayout();
            return true;
        }
        // PEEK CLICK ROUTER RETIRED (2026-12-01): clicking the edge used to walk
        // the deck. The dots are gone (Barry's balls replace them), so there is
        // nothing to hit; the balls will own the walk when they land.
        return false;
    }

    pub fn handlePointerAxis(self: *Server, _: f64, _: f64, _: f64) bool {
        self.syncCursorMirror();
        return false;
    }

    pub fn logPointerDiagnostic(self: *Server, tag: []const u8, x: f64, y: f64) void {
        _ = self;
        const now = @import("core/animation.zig").nowUs();
        const S = struct {
            var last: u64 = 0;
        };
        if (now - S.last < 1_000_000) return;
        S.last = now;
        std.log.debug("KidulWM: pointer {s} x={d:.1} y={d:.1}", .{ tag, x, y });
    }

    fn applyTheme(self: *Server, key: []const u8, value: []const u8) void {
        if (std.mem.eql(u8, key, "border_focused")) {
            self.theme.color_border_focused = style.Style.Color.fromString(value) catch |err| {
                std.log.warn("invalid border_focused color '{s}': {}", .{ value, err });
                return;
            };
        } else if (std.mem.eql(u8, key, "border")) {
            self.theme.color_border = style.Style.Color.fromString(value) catch |err| {
                std.log.warn("invalid border color '{s}': {}", .{ value, err });
                return;
            };
            self.theme.peek_glass_border_color = self.theme.color_border;
        } else if (std.mem.eql(u8, key, "background")) {
            self.theme.color_background = style.Style.Color.fromString(value) catch |err| {
                std.log.warn("invalid background color '{s}': {}", .{ value, err });
                return;
            };
        } else if (std.mem.eql(u8, key, "border_width")) {
            const border_width = std.fmt.parseFloat(f32, value) catch |err| {
                std.log.warn("invalid border_width '{s}': {}", .{ value, err });
                return;
            };
            self.theme.border_width = border_width;
            self.chrome_style_generation +%= 1;
            self.requestLayout();
            return;
        } else if (std.mem.eql(u8, key, "gap")) {
            const gap = std.fmt.parseInt(u32, value, 10) catch |err| {
                std.log.warn("invalid gap '{s}': {}", .{ value, err });
                return;
            };
            self.theme.gap = gap;
            self.state.gap = gap;
        } else if (std.mem.eql(u8, key, "corner_style")) {
            if (std.mem.eql(u8, value, "round")) {
                self.theme.corner_style = .round;
            } else if (std.mem.eql(u8, value, "chamfer")) {
                self.theme.corner_style = .chamfer;
            } else if (std.mem.eql(u8, value, "square")) {
                self.theme.corner_style = .square;
            } else {
                std.log.warn("unknown corner_style '{s}', expected round/chamfer/square", .{value});
                return;
            }
            self.chrome_style_generation +%= 1;
            self.requestLayout();
            return;
        } else if (std.mem.eql(u8, key, "show_title_bars")) {
            if (std.mem.eql(u8, value, "true") or std.mem.eql(u8, value, "1")) {
                self.theme.show_title_bars = true;
            } else if (std.mem.eql(u8, value, "false") or std.mem.eql(u8, value, "0")) {
                self.theme.show_title_bars = false;
            } else {
                std.log.warn("unknown show_title_bars '{s}', expected true/false", .{value});
                return;
            }
            self.requestLayout();
            return;
        } else {
            std.log.info("unknown theme key '{s}', ignoring", .{key});
            return;
        }

        self.background.color = self.theme.color_background.toF32();
        if (self.background.image_scene_buffer == null) {
            if (self.background.rect) |rect| {
                rect.setColor(&self.background.color);
            }
        }
        self.requestLayout();
    }
};

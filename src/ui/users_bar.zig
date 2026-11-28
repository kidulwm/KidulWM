// SPDX-License-Identifier: GPL-3.0-or-later
// The usersBar — the apps list: AI / Games / Library / Search /
// Sign In. A compositor-owned TOP BAR (one render per output), the deck slides
// BELOW it. Follows the media_slide / media.zig render patterns.
//
// Law: environment.md ("the usersBar IS the apps list"), naming.md
// (title above = the product name, outline-only), styles (THE PILL spec).

const std = @import("std");
const wlr = @import("wlroots");
const c = @import("dm").c;
const Style = @import("../core/style.zig").Style;
const DataBuffer = @import("../render/buffer.zig").DataBuffer;
const eyes = @import("eyes.zig");

/// The five public apps on the usersBar (naming.md + environment.md). Library is
/// centred (index 2) and is the fresh-boot default focus. The right-most pill
/// is Sign In — the immutable key-entry door (settings.md, kid.md §The entry
/// face): sign in as a resident or a visitor. Nothing else lives on it — no
/// add-user, no roster management (that is the owner's own settings). The
/// signed-in owner sees MORE pills later; the public seat sees these five.
pub const UsersBarApp = enum { ai, games, library, search, signin };

pub fn appLabel(app: UsersBarApp) [:0]const u8 {
    return switch (app) {
        .ai => "AI",
        .games => "Games",
        .library => "Library",
        .search => "Search",
        .signin => "Sign In",
    };
}

pub fn displayIndex(app: UsersBarApp) usize {
    return switch (app) {
        .ai => 0,
        .games => 1,
        .library => 2,
        .search => 3,
        .signin => 4,
    };
}

fn appFromIndex(i: usize) UsersBarApp {
    return switch (i) {
        0 => .ai,
        1 => .games,
        2 => .library,
        3 => .search,
        else => .signin,
    };
}

// ── THE PILL — brand-locked house spec (styles/pill-spec.md) ─────────────
// Geometry per segment matches media.zig: track h=56, inset 5, full stadium
// radius, 280px segments. The usersBar uses FIVE segments, not three.
const PILL_SEG_W: f64 = 280.0;
const PILL_TRACK_H: f64 = 56.0;
const PILL_INSET: f64 = 5.0;
const PILL_COUNT: usize = 5;

/// THE PEEK (ruled 2026-11-28, Barticus: "we want to have a peek of each app
/// under the CFC'd pillsBar" — and, same day, "the peek REPLACES the focused
/// app's name"). One cell under the track, aligned to the FOCUSED segment, so
/// moving along the pills moves the peek with you. AI's peek is Bob's face.
pub const PEEK_H: f64 = 120.0;
pub const PEEK_GAP: f64 = 22.0;
/// The face must fit the cell's width: eyes.PAIR_W is 300 at scale 1.0 and the
/// cell's inner width is 270, so 0.85 (255) is the largest honest fit. Same law
/// as eyes.PAIR_W; if the cell ever narrows, this is the constant that must fall.
pub const EYE_SCALE_MAX: f64 = 0.85;

const PillColor = struct { r: f64, g: f64, b: f64 };

fn pc(hex: u24) PillColor {
    return .{
        .r = @as(f64, @floatFromInt((hex >> 16) & 0xFF)) / 255.0,
        .g = @as(f64, @floatFromInt((hex >> 8) & 0xFF)) / 255.0,
        .b = @as(f64, @floatFromInt(hex & 0xFF)) / 255.0,
    };
}

const PILL_TRACK_FILL = pc(0x0a0a0a);
const PILL_TRACK_BORDER = pc(0x4d4a40);
const PILL_GOLD = pc(0x948e7b);
const PILL_TEXT_ACTIVE = pc(0xe8e6df);
const PILL_TEXT_DIM = pc(0x6a6354);

/// The system title above the usersBar (naming.md) — the PRODUCT name, outline-only,
/// no logo/sig. "Kidul TV" for the TV device; per-device later (Kidul PC,
/// Router, Server). Configurable before long.
const USERS_BAR_TITLE: [:0]const u8 = "Kidul TV";

fn roundedRect(cr: *c.cairo_t, x: f64, y: f64, w: f64, h: f64, r: f64) void {
    const rr = @min(r, w * 0.5, h * 0.5);
    c.cairo_new_path(cr);
    c.cairo_move_to(cr, x + rr, y);
    c.cairo_line_to(cr, x + w - rr, y);
    c.cairo_arc(cr, x + w - rr, y + rr, rr, -std.math.pi * 0.5, 0);
    c.cairo_line_to(cr, x + w, y + h - rr);
    c.cairo_arc(cr, x + w - rr, y + h - rr, rr, 0, std.math.pi * 0.5);
    c.cairo_line_to(cr, x + rr, y + h);
    c.cairo_arc(cr, x + rr, y + h - rr, rr, std.math.pi * 0.5, std.math.pi);
    c.cairo_line_to(cr, x, y + rr);
    c.cairo_arc(cr, x + rr, y + rr, rr, std.math.pi, std.math.pi * 1.5);
    c.cairo_close_path(cr);
}

pub const UsersBar = struct {
    /// Focused app (the highlighted button). Boot focus = Library.
    focused: UsersBarApp = .library,
    /// Bumped on any state change; drives re-render (mirrors media widget).
    state_generation: u32 = 0,

    pub fn bumpGeneration(self: *UsersBar) void {
        self.state_generation +%= 1;
    }

    /// Move focus left/right between the five apps (HARD STOPS — no wrap,
    /// INPUT LAW / styles). Returns true if the focus changed.
    pub fn moveFocus(self: *UsersBar, step: i32) bool {
        const cur = displayIndex(self.focused);
        const target: i64 = @as(i64, @intCast(cur)) + @as(i64, @intCast(step));
        if (target < 0 or target >= PILL_COUNT) return false;
        self.focused = appFromIndex(@intCast(target));
        self.bumpGeneration();
        return true;
    }

    /// Where the peek cell sits, in CARD-LOCAL layout px. The single source of
    /// truth for both the cell frame (renderCard) and the face node
    /// (server.userHomePlaceEyes): two copies of this arithmetic would drift.
    pub const PeekRect = struct { x: f64, y: f64, w: f64, h: f64 };

    pub fn peekRect(self: *UsersBar, w_d: f64, h_d: f64, scale_f: f64) PeekRect {
        // THE ONE PLACE (ruled 2026-11-28, Barticus): every app's peek sits in
        // the SAME centred cell under the pillsBar. Focus does not move the
        // cell — it changes what lives inside it (the glide in the server
        // slides the CONTENT, never the frame). Aligning the cell to the
        // focused segment made the peek read as "under that button"; the bar
        // is one object, so its peek is one place.
        _ = self;
        const pad_x: f64 = 22.0 * scale_f;
        const content_w = w_d - 2.0 * pad_x;
        const pb_seg_w = PILL_SEG_W * scale_f;
        const pb_track_h = PILL_TRACK_H * scale_f;
        const pb_track_w = pb_seg_w * @as(f64, @floatFromInt(PILL_COUNT));
        const pb_track_x = pad_x + @max(0.0, (content_w - pb_track_w) * 0.5);
        const pb_inset = PILL_INSET * scale_f;
        const track_y = (h_d - pb_track_h) * 0.5;
        const pw = pb_seg_w - 2.0 * pb_inset;
        return .{
            .x = pb_track_x + (pb_track_w - pw) * 0.5,
            .y = track_y + pb_track_h + PEEK_GAP * scale_f,
            .w = pw,
            .h = PEEK_H * scale_f,
        };
    }

    pub fn renderCard(self: *UsersBar, cr: *c.cairo_t, w_d: f64, h_d: f64, style_: Style, scale_f: f64) void {
        const pad_x: f64 = 22.0 * scale_f;
        const content_w = w_d - 2.0 * pad_x;

        const pb_seg_w = PILL_SEG_W * scale_f;
        const pb_track_h = PILL_TRACK_H * scale_f;
        const pb_track_w = pb_seg_w * @as(f64, @floatFromInt(PILL_COUNT));
        const pb_track_x = pad_x + @max(0.0, (content_w - pb_track_w) * 0.5);
        const pb_track_r = pb_track_h * 0.5;
        const pb_inset = PILL_INSET * scale_f;
        const pb_pill_h = pb_track_h - 2.0 * pb_inset;
        const pb_pill_r = pb_pill_h * 0.5;
        const pill_w = pb_seg_w - 2.0 * pb_inset;
        const active_display = displayIndex(self.focused);

        // CFC: the interaction (pill track) is DEAD-CENTRE. Title above, the
        // focused app's name below.
        const track_y = (h_d - pb_track_h) * 0.5;
        const title_font: f64 = @as(f64, style_.font_size_l) * 1.5 * scale_f;

        c.cairo_select_font_face(cr, @ptrCast("Fantasque Sans Mono"), c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);

        // ---- System title: outline-only, large, above the track. ----
        {
            var ext: c.cairo_text_extents_t = undefined;
            c.cairo_set_font_size(cr, title_font);
            c.cairo_text_extents(cr, USERS_BAR_TITLE.ptr, &ext);
            const tx = pad_x + (content_w - ext.width) * 0.5;
            const ty = track_y - 26.0 * scale_f - ext.height;
            c.cairo_move_to(cr, tx, ty);
            c.cairo_text_path(cr, USERS_BAR_TITLE.ptr);
            c.cairo_set_line_width(cr, 1.5 * scale_f);
            c.cairo_set_source_rgba(cr, PILL_GOLD.r, PILL_GOLD.g, PILL_GOLD.b, 1.0);
            c.cairo_stroke(cr);
        }

        // ---- The pill track: ONE stadium track, 5 segments. ----
        roundedRect(cr, pb_track_x, track_y, pb_track_w, pb_track_h, pb_track_r);
        c.cairo_set_source_rgba(cr, PILL_TRACK_FILL.r, PILL_TRACK_FILL.g, PILL_TRACK_FILL.b, 1.0);
        c.cairo_fill_preserve(cr);
        c.cairo_set_source_rgba(cr, PILL_TRACK_BORDER.r, PILL_TRACK_BORDER.g, PILL_TRACK_BORDER.b, 1.0);
        c.cairo_set_line_width(cr, 1.5);
        c.cairo_stroke(cr);

        // Segment separators (soft, 10px end margin — browser pattern).
        c.cairo_set_source_rgba(cr, PILL_TRACK_BORDER.r, PILL_TRACK_BORDER.g, PILL_TRACK_BORDER.b, 90.0 / 255.0);
        c.cairo_set_line_width(cr, 1.0);
        var sep_i: usize = 1;
        while (sep_i < PILL_COUNT) : (sep_i += 1) {
            const sx = pb_track_x + @as(f64, @floatFromInt(sep_i)) * pb_seg_w;
            c.cairo_move_to(cr, sx, track_y + 10.0 * scale_f);
            c.cairo_line_to(cr, sx, track_y + pb_track_h - 10.0 * scale_f);
            c.cairo_stroke(cr);
        }

        // Floating inner pill on the focused segment (gold ring; the
        // environment-colour glow arrives in slice B).
        const pill_x = pb_track_x + @as(f64, @floatFromInt(active_display)) * pb_seg_w + pb_inset;
        const pill_y = track_y + pb_inset;
        roundedRect(cr, pill_x, pill_y, pill_w, pb_pill_h, pb_pill_r);
        c.cairo_set_source_rgba(cr, PILL_GOLD.r, PILL_GOLD.g, PILL_GOLD.b, 90.0 / 255.0);
        c.cairo_fill_preserve(cr);
        c.cairo_set_source_rgba(cr, PILL_GOLD.r, PILL_GOLD.g, PILL_GOLD.b, 200.0 / 255.0);
        c.cairo_set_line_width(cr, 1.5);
        c.cairo_stroke(cr);

        // Segment labels.
        const pill_font: f64 = @as(f64, style_.font_size_l) * scale_f;
        c.cairo_set_font_size(cr, pill_font);
        for (0..PILL_COUNT) |i| {
            const app = appFromIndex(i);
            const seg_x = pb_track_x + @as(f64, @floatFromInt(i)) * pb_seg_w;
            const label = appLabel(app);
            var ext: c.cairo_text_extents_t = undefined;
            c.cairo_text_extents(cr, label.ptr, &ext);
            const tcol = if (i == active_display) PILL_TEXT_ACTIVE else PILL_TEXT_DIM;
            c.cairo_set_source_rgba(cr, tcol.r, tcol.g, tcol.b, 1.0);
            c.cairo_move_to(cr, seg_x + (pb_seg_w - ext.width) * 0.5, track_y + pb_track_h * 0.5 + pill_font * 0.30);
            c.cairo_show_text(cr, label.ptr);
        }

        // ---- Below the track: THE PEEK CELL (Q1 ruling — it replaced the name).
        // The cell is ONE centred frame, drawn here and never moved (peekRect
        // is focus-independent). What lives INSIDE is the app's own peek: the
        // face for AI, the app's name for the rest — rendered into its own
        // transparent node by `renderPeekToBuffer`, because the content has to
        // GLIDE between apps and this card re-renders only on state change.
        {
            const peek = self.peekRect(w_d, h_d, scale_f);
            if (peek.y + peek.h <= h_d) {
                roundedRect(cr, peek.x, peek.y, peek.w, peek.h, 10.0 * scale_f);
                c.cairo_set_source_rgba(cr, PILL_TRACK_BORDER.r, PILL_TRACK_BORDER.g, PILL_TRACK_BORDER.b, 90.0 / 255.0);
                c.cairo_set_line_width(cr, 1.5 * scale_f);
                c.cairo_stroke(cr);
            }
        }
    }
};

/// Per-output scene state for the usersBar (mirrors MediaSlide): tree + buffer +
/// the bar widget + repaint guards.
pub const UserHomeSlide = struct {
    tree: ?*wlr.SceneTree = null,
    card_buffer: ?*wlr.SceneBuffer = null,
    bar: UsersBar = .{},
    /// The peek CONTENT — its OWN node so the card above keeps its static
    /// re-render law. The card draws the centred frame; this node draws what
    /// lives inside it (face for AI, name for the rest) and is the only thing
    /// that moves between apps.
    peek_buffer: ?*wlr.SceneBuffer = null,
    /// Last app whose content is on screen; a change starts the glide.
    peek_placed: UsersBarApp = .library,
    /// Non-null while the glide runs: the app sliding OUT.
    peek_glide_from: ?UsersBarApp = null,
    peek_glide_start_ns: u64 = 0,
    /// +1 = content travels right (focus moved right), -1 = left.
    peek_glide_dir: f64 = 0.0,
    card_last_w: i32 = 0,
    card_last_h: i32 = 0,
    card_last_gen: u32 = std.math.maxInt(u32),
    card_dirty: bool = true,

    pub fn isOpen(self: *const UserHomeSlide) bool {
        return self.tree != null;
    }
};

/// Render the usersBar into a wlroots buffer (mirrors media_slide.renderToBuffer).
/// Caller destroys the intermediate cairo surface.
pub fn renderToBuffer(
    bar: *UsersBar,
    style_: Style,
    width: i32,
    height: i32,
    scale: u32,
) ?*wlr.Buffer {
    const w_d: f64 = @floatFromInt(width * @as(i32, @intCast(scale)));
    const h_d: f64 = @floatFromInt(height * @as(i32, @intCast(scale)));
    const stride = c.cairo_format_stride_for_width(c.CAIRO_FORMAT_ARGB32, @intFromFloat(w_d));
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, @intFromFloat(w_d), @intFromFloat(h_d)) orelse return null;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return null;
    }
    const cr = c.cairo_create(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    defer c.cairo_destroy(cr);
    bar.renderCard(cr, w_d, h_d, style_, @floatFromInt(scale));
    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    const buf_size = @as(usize, @intCast(stride)) * @as(usize, @intFromFloat(h_d));
    const buf = DataBuffer.create(data[0..buf_size], @intFromFloat(w_d), @intFromFloat(h_d), stride) catch {
        c.cairo_surface_destroy(surface);
        return null;
    };
    c.cairo_surface_destroy(surface);
    return buf;
}

/// One layer of the peek content. `alpha` and `dx` exist for the GLIDE: when
/// focus moves, the outgoing app slides out while the incoming one slides in
/// (the server drives both from one 16ms tick). At rest there is exactly one
/// layer, alpha 1, dx 0.
pub const PeekLayer = struct {
    app: UsersBarApp,
    alpha: f64 = 1.0,
    /// Layout px, positive = right.
    dx: f64 = 0.0,
};

/// The peek content, drawn onto ANY cairo context — the real node's transparent
/// buffer and the test harness use the same strokes, so a proof of one is a
/// proof of the other.
pub fn drawPeekContent(
    cr: *c.cairo_t,
    layers: []const PeekLayer,
    phase: f64,
    style_: Style,
    w_d: f64,
    h_d: f64,
    scale_f: f64,
) void {
    for (layers) |layer| {
        if (layer.alpha <= 0.004) continue;
        // Group per layer: the alpha is applied to the finished layer, so a
        // half-faded face and a half-faded name never double-darken their own
        // strokes (painting the eyes line-by-line at low alpha loses them).
        c.cairo_push_group(cr);
        c.cairo_translate(cr, layer.dx * scale_f, 0.0);
        if (layer.app == .ai) {
            const cell_w_layout = w_d / scale_f;
            const fit_layout = @min(EYE_SCALE_MAX, @max(0.2, (cell_w_layout - 20.0) / eyes.PAIR_W));
            eyes.drawEyes(c, cr, w_d * 0.5, h_d * 0.5, eyes.GOLD, phase, .attend, 0.0, false, fit_layout * scale_f);
        } else {
            const label = appLabel(layer.app);
            const name_font: f64 = @as(f64, style_.font_size_l) * 0.78 * scale_f;
            c.cairo_select_font_face(cr, @ptrCast("Fantasque Sans Mono"), c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);
            c.cairo_set_font_size(cr, name_font);
            var ext: c.cairo_text_extents_t = undefined;
            c.cairo_text_extents(cr, label.ptr, &ext);
            c.cairo_set_source_rgba(cr, PILL_TEXT_DIM.r, PILL_TEXT_DIM.g, PILL_TEXT_DIM.b, 1.0);
            c.cairo_move_to(cr, (w_d - ext.width) * 0.5, h_d * 0.5 + name_font * 0.30);
            c.cairo_show_text(cr, label.ptr);
        }
        c.cairo_pop_group_to_source(cr);
        c.cairo_paint_with_alpha(cr, layer.alpha);
    }
}

/// Render the peek CONTENT into its own transparent buffer, on top of the
/// card's centred frame. AI draws the face (the same eyes.zig the peek cell
/// showed before); every other app draws its name. The surface starts fully
/// transparent, so the card's frame and background show through untouched.
pub fn renderPeekToBuffer(
    layers: []const PeekLayer,
    phase: f64,
    style_: Style,
    width: i32,
    height: i32,
    scale: u32,
) ?*wlr.Buffer {
    const scale_f: f64 = @floatFromInt(scale);
    const w_d: f64 = @floatFromInt(width * @as(i32, @intCast(scale)));
    const h_d: f64 = @floatFromInt(height * @as(i32, @intCast(scale)));
    if (w_d < 8.0 or h_d < 8.0) return null;
    const stride = c.cairo_format_stride_for_width(c.CAIRO_FORMAT_ARGB32, @intFromFloat(w_d));
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, @intFromFloat(w_d), @intFromFloat(h_d)) orelse return null;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return null;
    }
    const cr = c.cairo_create(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    defer c.cairo_destroy(cr);

    drawPeekContent(cr, layers, phase, style_, w_d, h_d, scale_f);

    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    const buf_size = @as(usize, @intCast(stride)) * @as(usize, @intFromFloat(h_d));
    const buf = DataBuffer.create(data[0..buf_size], @intFromFloat(w_d), @intFromFloat(h_d), stride) catch {
        c.cairo_surface_destroy(surface);
        return null;
    };
    c.cairo_surface_destroy(surface);
    return buf;
}

// Force compile-time analysis of the render path so a typo in renderCard /
// renderToBuffer fails the build, not the first runtime frame. Remove once the
// bar is wired into the render loop (they get called there anyway).
comptime {
    _ = renderToBuffer;
    _ = renderPeekToBuffer;
    _ = renderEyesToBuffer;
    _ = UsersBar.moveFocus;
    _ = UsersBar.peekRect;
}

/// Render the FACE into its own transparent buffer. Sized to the peek cell and
/// re-rendered on a low-rate tick (server.eyeTick), never as part of the card.
/// The surface starts fully transparent: the card underneath is the background,
/// so the face must not paint a box of its own.
pub fn renderEyesToBuffer(
    phase: f64,
    activity: eyes.Activity,
    text_x: f64,
    width: i32,
    height: i32,
    scale: u32,
) ?*wlr.Buffer {
    const scale_f: f64 = @floatFromInt(scale);
    const w_d: f64 = @floatFromInt(width * @as(i32, @intCast(scale)));
    const h_d: f64 = @floatFromInt(height * @as(i32, @intCast(scale)));
    if (w_d < 8.0 or h_d < 8.0) return null;
    const stride = c.cairo_format_stride_for_width(c.CAIRO_FORMAT_ARGB32, @intFromFloat(w_d));
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, @intFromFloat(w_d), @intFromFloat(h_d)) orelse return null;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return null;
    }
    const cr = c.cairo_create(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    defer c.cairo_destroy(cr);

    // Fit the pair to the cell: PAIR_W at scale 1.0 is 300, the cell's inner
    // width is 270 — scale down rather than clip the outer wing of an eye.
    const cell_w_layout = w_d / scale_f;
    const fit_layout = @min(EYE_SCALE_MAX, @max(0.2, (cell_w_layout - 20.0) / eyes.PAIR_W));
    eyes.drawEyes(c, cr, w_d * 0.5, h_d * 0.5, eyes.GOLD, phase, activity, text_x, false, fit_layout * scale_f);

    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    const buf_size = @as(usize, @intCast(stride)) * @as(usize, @intFromFloat(h_d));
    const buf = DataBuffer.create(data[0..buf_size], @intFromFloat(w_d), @intFromFloat(h_d), stride) catch {
        c.cairo_surface_destroy(surface);
        return null;
    };
    c.cairo_surface_destroy(surface);
    return buf;
}

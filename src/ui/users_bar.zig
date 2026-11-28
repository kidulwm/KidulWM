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

fn displayIndex(app: UsersBarApp) usize {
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
        const pad_x: f64 = 22.0 * scale_f;
        const content_w = w_d - 2.0 * pad_x;
        const pb_seg_w = PILL_SEG_W * scale_f;
        const pb_track_h = PILL_TRACK_H * scale_f;
        const pb_track_w = pb_seg_w * @as(f64, @floatFromInt(PILL_COUNT));
        const pb_track_x = pad_x + @max(0.0, (content_w - pb_track_w) * 0.5);
        const pb_inset = PILL_INSET * scale_f;
        const track_y = (h_d - pb_track_h) * 0.5;
        const i = displayIndex(self.focused);
        return .{
            .x = pb_track_x + @as(f64, @floatFromInt(i)) * pb_seg_w + pb_inset,
            .y = track_y + pb_track_h + PEEK_GAP * scale_f,
            .w = pb_seg_w - 2.0 * pb_inset,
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
        // The frame only. What lives inside is the app's own peek: for AI that is
        // the face NODE (server.userHomePlaceEyes), which must animate, and so
        // cannot live in this buffer — this card re-renders only on state change.
        // For every other app the peek is still unwritten (docket: the other
        // pills' peek contents), so the cell carries the app's NAME meanwhile —
        // the name did not vanish with the old label, it MOVED IN HERE, which is
        // what makes "the buttons move what is below" legible while the peeks
        // are still empty. An empty rounded box would read as a bug.
        {
            const peek = self.peekRect(w_d, h_d, scale_f);
            if (peek.y + peek.h <= h_d) {
                roundedRect(cr, peek.x, peek.y, peek.w, peek.h, 10.0 * scale_f);
                c.cairo_set_source_rgba(cr, PILL_TRACK_BORDER.r, PILL_TRACK_BORDER.g, PILL_TRACK_BORDER.b, 90.0 / 255.0);
                c.cairo_set_line_width(cr, 1.5 * scale_f);
                c.cairo_stroke(cr);

                if (self.focused != .ai) {
                    const label = appLabel(self.focused);
                    const name_font: f64 = @as(f64, style_.font_size_l) * 0.78 * scale_f;
                    c.cairo_save(cr);
                    roundedRect(cr, peek.x, peek.y, peek.w, peek.h, 10.0 * scale_f);
                    c.cairo_clip(cr);
                    c.cairo_set_font_size(cr, name_font);
                    var ext2: c.cairo_text_extents_t = undefined;
                    c.cairo_text_extents(cr, label.ptr, &ext2);
                    c.cairo_set_source_rgba(cr, PILL_TEXT_DIM.r, PILL_TEXT_DIM.g, PILL_TEXT_DIM.b, 1.0);
                    c.cairo_move_to(cr, peek.x + (peek.w - ext2.width) * 0.5, peek.y + peek.h * 0.5 + name_font * 0.30);
                    c.cairo_show_text(cr, label.ptr);
                    c.cairo_restore(cr);
                }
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
    /// The face — its OWN node so the card above keeps its static re-render law.
    /// Barticus's destination for it is ABOVE the bar; today it lives in the
    /// peek cell, and moving it later is a change of position, not of structure.
    eyes_buffer: ?*wlr.SceneBuffer = null,
    eyes_last_phase: f64 = 0,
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

// Force compile-time analysis of the render path so a typo in renderCard /
// renderToBuffer fails the build, not the first runtime frame. Remove once the
// bar is wired into the render loop (they get called there anyway).
comptime {
    _ = renderToBuffer;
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

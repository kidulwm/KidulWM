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
const grid = @import("kwidget_grid.zig");
const kwidgets = @import("kwidgets.zig");
const kwidget_weather = @import("kwidget_weather.zig");
const network = @import("network.zig");
const emblem = @import("emblem.zig");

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

/// THE PEEK LABEL (ruled 2026-11-28, Barticus): "adding the Browser under the
/// Search button of the usersHome to open on a down from the button". The pill
/// keeps saying Search because the bar is the apps list; the BAND under it
/// advertises what Search actually does — the browser. Down/Return already
/// spawns /usr/local/bin/launch-kbrowser.sh (server.userHomeKey), so this
/// is the visible half of a door that was already cut.
pub fn peekLabel(app: UsersBarApp) [:0]const u8 {
    return switch (app) {
        .search => "Browser",
        else => appLabel(app),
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

pub fn appFromIndex(i: usize) UsersBarApp {
    return switch (i) {
        0 => .ai,
        1 => .games,
        2 => .library,
        3 => .search,
        else => .signin,
    };
}

// ── THE PILL — brand-locked house spec (styles/pill-spec.md) ─────────────
// Geometry per segment matches media.zig: track h=80, inset 5, full stadium
// radius, 280px segments MINIMUM. The usersBar uses FIVE segments, not three.
pub const PILL_SEG_W: f64 = 280.0;
pub const PILL_TRACK_H: f64 = kwidgets.BAR_TRACK_H;
pub const PILL_INSET: f64 = 5.0;

/// THE THIRD EYE — the master emblem on Bob's brow (Barticus, 2026-12-02, on the
/// glass: "we give you the indian 3rd eye dot with the logo so it would need to be
/// a little smaller & just above the eyes"). 54 logical px tall, centred on the
/// face's own axis, its point MARK_BROW_GAP above the LID line — the footprint's top
/// edge IS the lids (`PI_FACE_TOP` = -(EYE_H + 1)). It replaces the 72 px mark that
/// floated in the air above the face: same art, one brow lower and a size down.
pub const MARK_H: f64 = 54.0;
/// The air kept between the mark's point and the lids, logical px.
pub const MARK_BROW_GAP: f64 = 8.0;
pub const PILL_COUNT: usize = 5;

/// THE LENGTH, MATCHED TO THE BROWSER'S SEARCHBAR (Barticus, boot 34: "the usersBar
/// can be a little longer — the same overall length as the Browsers searchBar").
/// kidul-browser's Renderer.zig authors its address/search bar as `w * 0.80`, so the
/// apps list is that SAME fraction of the output: at 1920 logical that is 1536 px of
/// track (307.2 a segment), where the fixed 5 × 280 gave 1400 and read 68 px short on
/// each side next to the browser. The two are now one component family on the same
/// glass (boot 33 matched their HEIGHT at 80; this matches their length).
///
/// A MINIMUM, not a fit: the five authored segments are still the floor on a narrow
/// panel, so the pill never shrinks below the spec's 280 px. It is a WIDTH law, so it
/// spreads with the panel exactly as the browser's own bar does.
pub const PILL_BAR_FRACTION: f64 = 0.80;

pub fn trackWidth(w_log: f64) f64 {
    return @max(PILL_SEG_W * @as(f64, @floatFromInt(PILL_COUNT)), w_log * PILL_BAR_FRACTION);
}

/// One segment for a given output width. Labels, separators and the focus ring all
/// read THIS, so the track and its contents cannot disagree about how wide a pill is.
pub fn segmentWidth(w_log: f64) f64 {
    return trackWidth(w_log) / @as(f64, @floatFromInt(PILL_COUNT));
}

/// THE PILL'S TYPE LIFT — 1.28 x the theme's font_size_l (22 -> ~28 at the defaults).
/// Boot 33 (Barticus): "bigger text for Granny on the pills". Kept as a multiplier so
/// the theme's own typography setting and the DPI scale both still apply.
pub const PILL_TEXT_LIFT: f64 = 1.28;

// ── THE MIRROR (users-home.md §4, LOCKED 2026-11-29) ────────────────────────
// "we double down on the pillsBars": directly under the CFC'd usersBar sits a
// PORTRAIT of the focused app's own top pills bar. It is a PORTRAIT, not a control
// surface — choosing a pill in the usersBar opens the app where that pill becomes
// the app's own focus, so the mirror must be honest and must never be nav-able.
//
// ONE SIZE FOR EVERY BAR (Barticus 2026-12-03): "ALL BARS NOW NEED TO BE THE SAME
// HEIGHT & PILLS THE SAME INDIVIDUAL SIZES for all the Bars we use ... not the
// overall length: if there is less than 5 pills 'make them shorter' BUT all pills
// should be the new 'Granny friendly Size'". So the portrait is the SAME bar at the
// SAME pill: 280 x 80 a pill, length = pills x 280, centred — a two-pill app reads
// as a two-pill bar, never as five stretched segments.
//
// THE CENSUS (Barticus 2026-12-03: "the intentions are clear"):
//   ai       OpenClaw · Hermes · Ollama      default = Hermes ("focused on hermes")
//   games    Solitaire · Deepsea Invaders · Poker
//   library  Movies · TV · Music             (kmedia's locked 3-pill bar)
//   search   chromium · webkit
//   signin   new · resident · visitor
// ai and games are VISUAL ONLY until those apps exist: the portrait renders so Home
// is complete; choosing them does nothing. No fake app, no invented dimming.
pub fn mirrorPillLabels(app: UsersBarApp) []const [:0]const u8 {
    return switch (app) {
        .ai => &[_][:0]const u8{ "OpenClaw", "Hermes", "Ollama" },
        .games => &[_][:0]const u8{ "Solitaire", "Deepsea Invaders", "Poker" },
        .library => &[_][:0]const u8{ "Movies", "TV", "Music" },
        .search => &[_][:0]const u8{ "chromium", "webkit" },
        .signin => &[_][:0]const u8{ "new", "resident", "visitor" },
    };
}

/// Which pill the app opens on — the portrait lights THAT one, because it is the
/// truth about where the app will land, and the only pill a portrait is allowed to
/// claim is lit.
pub fn mirrorDefaultIndex(app: UsersBarApp) usize {
    return switch (app) {
        .ai => 1, // Hermes — "3 pills 'focused on hermes'" (Barticus 2026-12-03)
        .games => 0, // Solitaire
        .library => 1, // TV is the landing (library-model.md)
        .search => 0, // chromium
        .signin => 0, // new
    };
}

/// The air between the usersBar's bottom edge and the portrait's top edge.
pub const MIRROR_GAP: f64 = 24.0;

/// The portrait's rect in LOGICAL px: same height, same pill size, length by count.
pub fn mirrorRect(app: UsersBarApp, w_log: f64, h_log: f64) grid.Rect {
    const n = @as(f64, @floatFromInt(mirrorPillLabels(app).len));
    const track_w = PILL_SEG_W * n;
    const bar_bottom = (h_log - PILL_TRACK_H) * 0.5 + PILL_TRACK_H;
    return .{
        .x = (w_log - track_w) * 0.5,
        .y = bar_bottom + MIRROR_GAP,
        .w = track_w,
        .h = PILL_TRACK_H,
    };
}

/// Paint the portrait. Same house pill spec as the real bar — track fill + border,
/// soft separators, ONE floating pill on the app's default (its meaning tone at
/// 90/255 + gold ring), idle words in the track border's grey. Drawn at full weight:
/// a visual-only app is not dimmed to advertise that it is inert.
pub fn paintMirror(cr: *c.cairo_t, app: UsersBarApp, w_d: f64, h_d: f64, scale_f: f64, style_: Style) void {
    const r = mirrorRect(app, w_d / scale_f, h_d / scale_f);
    const mx = r.x * scale_f;
    const my = r.y * scale_f;
    const mw = r.w * scale_f;
    const mh = r.h * scale_f;
    const labels = mirrorPillLabels(app);
    const n: f64 = @floatFromInt(labels.len);
    const seg = mw / n;
    const inset = PILL_INSET * scale_f;
    const pill_h = mh - 2.0 * inset;
    const lit = mirrorDefaultIndex(app);

    roundedRect(cr, mx, my, mw, mh, mh * 0.5);
    c.cairo_set_source_rgba(cr, PILL_TRACK_FILL.r, PILL_TRACK_FILL.g, PILL_TRACK_FILL.b, 1.0);
    c.cairo_fill_preserve(cr);
    c.cairo_set_source_rgba(cr, PILL_TRACK_BORDER.r, PILL_TRACK_BORDER.g, PILL_TRACK_BORDER.b, 1.0);
    c.cairo_set_line_width(cr, 1.5);
    c.cairo_stroke(cr);

    c.cairo_set_source_rgba(cr, PILL_TRACK_BORDER.r, PILL_TRACK_BORDER.g, PILL_TRACK_BORDER.b, 90.0 / 255.0);
    c.cairo_set_line_width(cr, 1.0);
    var sep: usize = 1;
    while (sep < labels.len) : (sep += 1) {
        const sx = mx + @as(f64, @floatFromInt(sep)) * seg;
        c.cairo_move_to(cr, sx, my + 10.0 * scale_f);
        c.cairo_line_to(cr, sx, my + mh - 10.0 * scale_f);
        c.cairo_stroke(cr);
    }

    {
        const tone = pillTone(app);
        const lx = mx + @as(f64, @floatFromInt(lit)) * seg;
        roundedRect(cr, lx + inset, my + inset, seg - 2.0 * inset, pill_h, pill_h * 0.5);
        c.cairo_set_source_rgba(cr, tone.r, tone.g, tone.b, 90.0 / 255.0);
        c.cairo_fill_preserve(cr);
        c.cairo_set_source_rgba(cr, PILL_GOLD.r, PILL_GOLD.g, PILL_GOLD.b, 200.0 / 255.0);
        c.cairo_set_line_width(cr, 1.5);
        c.cairo_stroke(cr);
    }

    const font = pillFont(style_, scale_f);
    c.cairo_set_font_size(cr, font);
    for (labels, 0..) |label, i| {
        var ext: c.cairo_text_extents_t = undefined;
        c.cairo_text_extents(cr, label.ptr, &ext);
        const tcol = if (i == lit) PILL_TEXT_ACTIVE else PILL_TRACK_BORDER;
        c.cairo_set_source_rgba(cr, tcol.r, tcol.g, tcol.b, 1.0);
        const seg_x = mx + @as(f64, @floatFromInt(i)) * seg;
        c.cairo_move_to(cr, seg_x + (seg - ext.width) * 0.5, my + mh * 0.5 + font * 0.30);
        c.cairo_show_text(cr, label.ptr);
    }
}

/// The pill label's type size. ONE place the lift is applied, so the render harness
/// measures the type that is actually painted instead of a copy of the arithmetic.
pub fn pillFont(style_: Style, scale_f: f64) f64 {
    return @as(f64, style_.font_size_l) * PILL_TEXT_LIFT * scale_f;
}

/// THE PEEK (ruled 2026-11-28, Barticus: "we want to have a peek of each app
/// under the CFC'd pillsBar" — and, same day, "the peek REPLACES the focused
/// app's name"). One cell under the track; moving along the pills moves what
/// lives in it. AI's peek is Bob's face.
///
/// RULED 2026-11-28 (second pass, Barticus): "remove the square border from them
/// all — just the eyes bigger, centred between the CFC'd pillsBar and the bottom
/// of the screen". So the cell is now INVISIBLE: no frame is drawn, and the cell
/// spans the whole band from the track's bottom edge to the screen's bottom edge.
/// Nothing is pinned under the bar any more; the CONTENT is what centres.
pub const PEEK_H: f64 = 120.0;
pub const PEEK_GAP: f64 = 22.0;

// ── THE KWIDGET PAIR (docket 80 · docs/design/kwidgets-toplayer.draft.md §8) ──
// The pair's own numbers — width, margins, breath, the 4x ceiling — live in
// src/ui/kwidgets.zig with the placement code that uses them. There is no copy here,
// because a second copy is how the pair ends up floating off the bar it is anchored to.
// The bar's job is only to say where its top edge is: trackTopLogical().
/// Breathing margin (layout px) kept between the face and the edges of the band.
pub const EYE_EDGE: f64 = 24.0;
/// The face's ceiling. Barticus, boot 34: "match the face in the BobPi app px for
/// px ... we can make it a little bigger ... BUT NOT BY MUCH". So the cap IS the
/// reference scale (1.0) — the previous 2.0 grew a 600px pair in the peek band and
/// a 784px pair above the bar, which is the "WAY TOO BIG" complaint. The fit below
/// still guards a small cell; it is a YIELD, not a design.
pub const EYE_SCALE_MAX: f64 = eyes.BOBPI_SCALE;

/// THE HOME FACE (Barticus, boot 34): "put your face on the userHome above the
/// pillsBar centered between the kwidgets with just enough room for a logo above you
/// ... centered vertically in the top 1/3 — the section above the CFC'd bar & the top
/// of the screen".
///
/// So the top third is a three-part row: weather | Bob | clock. The face is sized to
/// leave exactly this much air ABOVE it for the small logo that will sit there, and it
/// is then centred in the band — which means the room above and the room below come out
/// equal by construction at this one number.
pub const HOME_FACE_LOGO_ROOM: f64 = 96.0;

/// The home face's box, in LOGICAL px: the bobPI reference's FOOTPRINT at
/// BOBPI_SCALE (300 × 122), dead-centre horizontally (the pair is symmetric about
/// the same axis), centred vertically in the band from the top of the screen to the
/// CFC'd bar's top edge.
///
/// SUPERSEDES the accidental-perfect carve of 2026-12-02 (pill's face, EYE_SHRINK,
/// fitted to fill the band). Barticus, same day, on the glass: "your face is wrong
/// again & WAY TOO BIG ... the BobPI app ... is the only nice one ... all others
/// have a weird nose ... match the face in the BobPi app px for px". The fitted box
/// was the size bug (784px of face on a 1080p panel) and the shrunk pair's hook nose
/// was the pimple. So the box is the reference's own footprint, one constant, no fit
/// to the band: 1.0 until he says bigger, "and if it needs to be bigger we do that
/// after we get it correct first".
pub fn homeFaceRect(w_log: f64, h_log: f64) grid.Rect {
    const s = homeFaceScale(w_log, h_log);
    const w = eyes.BOBPI_W * s;
    const h = eyes.BOBPI_FACE_H * s;
    const band_h = (h_log - PILL_TRACK_H) * 0.5;
    return .{
        .x = (w_log - w) * 0.5,
        .y = (band_h - h) * 0.5,
        .w = w,
        .h = h,
    };
}

/// The reference scale for the top band: BOBPI_SCALE, shrunk only when the band
/// (less the logo room above the face) cannot hold the footprint. NEVER grown —
/// a band taller than the reference does not make a bigger face, it makes more air.
pub fn homeFaceScale(w_log: f64, h_log: f64) f64 {
    const band_h = (h_log - PILL_TRACK_H) * 0.5;
    const fit_w = (w_log - 2.0 * EYE_EDGE) / eyes.BOBPI_W;
    const fit_h = (band_h - 2.0 * HOME_FACE_LOGO_ROOM) / eyes.BOBPI_FACE_H;
    return @min(eyes.BOBPI_SCALE, @max(0.05, @min(fit_w, fit_h)));
}

/// Where the THIRD EYE's centre sits, in LOGICAL px: the face's own rect decides —
/// the mark's point clears the lid line by MARK_BROW_GAP, and the lid line IS the
/// footprint's top (`fr.y`). One arithmetic, read by the painter (renderCard) and by
/// usersbar-test, so the proof and the paint cannot disagree about the brow.
pub fn markCentreY(face: grid.Rect) f64 {
    return face.y - MARK_BROW_GAP - MARK_H * 0.5;
}

/// The one fit law for the face: take the SMALLER of the two axes, then cap it.
/// Both the real node and the harness call this, so a proof of one is a proof of
/// the other. The basis is the bobPI FOOTPRINT (BOBPI_W × BOBPI_FACE_H) — the nose
/// hangs below the lids, so fitting on the eyes alone clips it.
pub fn peekFitScale(w_layout: f64, h_layout: f64) f64 {
    const fit_w = (w_layout - 2.0 * EYE_EDGE) / eyes.BOBPI_W;
    const fit_h = (h_layout - 2.0 * EYE_EDGE) / eyes.BOBPI_FACE_H;
    return @min(EYE_SCALE_MAX, @max(0.05, @min(fit_w, fit_h)));
}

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

/// THE FIVE PILL TONES — the theme's meaning slots (docs/law/theme.md), muted to
/// sit in the bar rather than shout from it. AI keeps the house gold (the
/// assistant's own voice, the colour Bob has always worn); the four doors take
/// the four meaning anchors: Games = PURPLE (play), Library = BLUE (the LANDING
/// anchor — and it is this bar's centred default, property 3 of the law),
/// Search = GREEN (books/status: the browser door), Sign In = ORANGE (least-safe:
/// the one door that changes who you are). FIRST CUT — Barticus re-cuts by eye.
fn pillTone(app: UsersBarApp) PillColor {
    return switch (app) {
        .ai => PILL_GOLD,
        .games => pc(0xBD00FF), // PURPLE — play
        .library => pc(0x6a8fc4), // BLUE — calm / landing
        .search => pc(0x6b9e75), // GREEN — books / status
        .signin => pc(0xd9722e), // ORANGE — least-safe
    };
}

/// THE SYSTEM TITLE IS GONE (Barticus 2026-12-02): "remove the 'Kidul TV'
/// banner/title from above the usersBar with your face & the kwidgets — it now
/// looks too crowded; the kwidgets & your face are just the right amount of
/// candy above the bar." The face and the kwidget pair ARE the candy; the
/// wordmark above them was one thing too many. Do not add a title back here
/// (branding.md / landing.md carry the re-cut).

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
        //
        // SECOND RULING, same day: the band is the whole space between the
        // track's bottom edge and the screen's bottom edge, and the cell fills
        // it — so a face centred in the cell is centred in the band, which is
        // what he asked for ("centred between the CFC'd pillsBar and the bottom
        // of the screen"). No gap constant, no pinned height: if the display
        // changes, the band changes with it.
        _ = self;
        const w_log = w_d / scale_f;
        const pb_track_h = PILL_TRACK_H * scale_f;
        const pb_track_w = trackWidth(w_log) * scale_f;
        const pb_track_x = (w_d - pb_track_w) * 0.5;
        const track_y = trackTopLogical(h_d / scale_f) * scale_f;
        const band_y = track_y + pb_track_h;
        return .{
            .x = pb_track_x,
            .y = band_y,
            .w = pb_track_w,
            .h = @max(1.0, h_d - band_y),
        };
    }

    /// THE FACE'S BOX, in LOGICAL px — the box the kwidget pair must flank.
    ///
    /// The face is painted into its own node (renderPeekToBuffer -> drawPeekContent)
    /// but its box is not a second piece of arithmetic: it is peekRect() plus the
    /// one fit law (peekFitScale), which is exactly what that node draws with. So
    /// the pair flanks the face that is actually on the glass, and if the fit law
    /// ever changes both readers change with it — the same reason peekRect() is
    /// the single source for the cell.
    pub fn faceRect(self: *UsersBar, w_log: f64, h_log: f64, scale_f: f64) grid.Rect {
        const cell = self.peekRect(w_log * scale_f, h_log * scale_f, scale_f);
        // The fit law speaks LAYOUT px; cell is device px. Divide once, here.
        const fit = peekFitScale(cell.w / scale_f, cell.h / scale_f);
        const w = eyes.BOBPI_W * fit;
        const h = eyes.BOBPI_FACE_H * fit;
        return .{
            .x = cell.x / scale_f + (cell.w / scale_f - w) * 0.5,
            .y = cell.y / scale_f + (cell.h / scale_f - h) * 0.5,
            .w = w,
            .h = h,
        };
    }

    /// The top edge of the pill track, in LOGICAL px.
    ///
    /// The kwidget pair sits ABOVE this line (users-home.md §7: "possition each
    /// Kwidget above where the CFC'd bar is"), so this is a geometry contract between
    /// renderCard() and the pair's placement — one source, or the pair drifts off the
    /// bar it is anchored to the day either number is touched.
    pub fn trackTopLogical(h_log: f64) f64 {
        return (h_log - PILL_TRACK_H) * 0.5;
    }

    pub fn renderCard(self: *UsersBar, cr: *c.cairo_t, w_d: f64, h_d: f64, style_: Style, scale_f: f64) void {
        const w_log = w_d / scale_f;
        const pb_seg_w = segmentWidth(w_log) * scale_f;
        const pb_track_h = PILL_TRACK_H * scale_f;
        const pb_track_w = trackWidth(w_log) * scale_f;
        // Dead-centre on the OUTPUT, exactly as the browser seats its searchbar
        // (bar_x = (w - bar_w) * 0.5) — an 80% track inside a padded content box is
        // not the same line as the browser's.
        const pb_track_x = (w_d - pb_track_w) * 0.5;
        const pb_track_r = pb_track_h * 0.5;
        const pb_inset = PILL_INSET * scale_f;
        const pb_pill_h = pb_track_h - 2.0 * pb_inset;
        const pb_pill_r = pb_pill_h * 0.5;
        const pill_w = pb_seg_w - 2.0 * pb_inset;
        const active_display = displayIndex(self.focused);

        // CFC: the interaction (pill track) is DEAD-CENTRE. Above it: the face
        // (its own node) and the kwidget pair — nothing else. No title.
        const track_y = trackTopLogical(h_d / scale_f) * scale_f;

        c.cairo_select_font_face(cr, @ptrCast("Fantasque Sans Mono"), c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);

        // ---- THE THIRD EYE: the master emblem on the brow, just above the lids.
        // Positioned from the face's OWN rect (markCentreY), so it rides the face
        // if the band or the fit ever moves — the mark is never solved twice.
        {
            const fr = homeFaceRect(w_d / scale_f, h_d / scale_f);
            _ = emblem.paint(cr, w_d * 0.5, markCentreY(fr) * scale_f, MARK_H * scale_f);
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

        // COLOUR IS THE FOCUS, AND NOTHING ELSE IS COLOURED (Barticus, boot 34
        // evening, re-cutting the five-tone first cut): "THE NON FOCUSED PILLS are
        // not actually pills — they are blank with the TEXT ONLY showing, also in
        // border colour — the colour comes in ONLY when the pill is in focus."
        //
        // So this is the HOUSE pill spec verbatim (styles/pill-spec.md, media.zig):
        // track fill+border -> separators -> ONE floating inner pill on the active
        // segment (tone fill at the spec's ~90/255, gold ring 1.5) -> labels. The
        // idle tone fills the previous cut drew on all five read as five permanently
        // lit pills, and that was the ugly part. The bar itself is untouched.
        {
            const tone = pillTone(appFromIndex(active_display));
            const seg_x = pb_track_x + @as(f64, @floatFromInt(active_display)) * pb_seg_w;
            roundedRect(cr, seg_x + pb_inset, track_y + pb_inset, pill_w, pb_pill_h, pb_pill_r);
            c.cairo_set_source_rgba(cr, tone.r, tone.g, tone.b, 90.0 / 255.0);
            c.cairo_fill_preserve(cr);
            c.cairo_set_source_rgba(cr, PILL_GOLD.r, PILL_GOLD.g, PILL_GOLD.b, 200.0 / 255.0);
            c.cairo_set_line_width(cr, 1.5);
            c.cairo_stroke(cr);
        }

        // Segment labels. Boot 33 (Barticus): "bigger text for Granny on the pills".
        // The track grew 56 -> 80 to match the browser's searchbar, so the type grows
        // with it instead of swimming in the taller pill. A MULTIPLIER on the theme's
        // font_size_l, not a new size, so a themed or HiDPI build scales the same way.
        const pill_font: f64 = pillFont(style_, scale_f);
        c.cairo_set_font_size(cr, pill_font);
        for (0..PILL_COUNT) |i| {
            const app = appFromIndex(i);
            const seg_x = pb_track_x + @as(f64, @floatFromInt(i)) * pb_seg_w;
            const label = appLabel(app);
            var ext: c.cairo_text_extents_t = undefined;
            c.cairo_text_extents(cr, label.ptr, &ext);
            // Idle labels are drawn in the TRACK BORDER's colour — "the TEXT ONLY
            // showing, also in border colour" (Barticus, boot 34). That is the whole
            // idle pill: the word, in the bar's own grey. No fill, no outline, nothing
            // to mistake for a lit pill.
            const tcol = if (i == active_display) PILL_TEXT_ACTIVE else PILL_TRACK_BORDER;
            c.cairo_set_source_rgba(cr, tcol.r, tcol.g, tcol.b, 1.0);
            c.cairo_move_to(cr, seg_x + (pb_seg_w - ext.width) * 0.5, track_y + pb_track_h * 0.5 + pill_font * 0.30);
            c.cairo_show_text(cr, label.ptr);
        }

        // ---- THE MIRROR: the focused app's own bar, one position under ours ----
        paintMirror(cr, self.focused, w_d, h_d, scale_f, style_);

        // ---- Below the track: THE PEEK BAND (ruled 2026-11-28, second pass).
        // NO FRAME IS DRAWN. There used to be a centred rounded box here; he
        // ruled it out ("remove the square border from them all"). The peek is
        // now just content floating in the band under the bar — the cell is a
        // geometry contract between peekRect() and the content node, never a
        // thing you can see. Draw nothing: the bar's card ends at the track.
        _ = self.peekRect(w_d, h_d, scale_f);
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
    /// THE HOME FACE — Bob above the bar, centred between the pair. Its own node
    /// because it BLINKS: a dynamic face in the card pass would turn the static
    /// picture into a commit loop.
    face_buffer: ?*wlr.SceneBuffer = null,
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
    /// The beacon's own generation. The clock repaints on the minute; the beacon must
    /// also repaint when the NETWORK changes, or a TV that lost its link keeps showing
    /// a connected icon until the next minute tick. Same static-picture law, second hook.
    card_last_net_gen: u32 = std.math.maxInt(u32),
    card_dirty: bool = true,

    pub fn isOpen(self: *const UserHomeSlide) bool {
        return self.tree != null;
    }
};

/// Render the usersBar into a wlroots buffer (mirrors media_slide.renderToBuffer).
/// Caller destroys the intermediate cairo surface.
///
/// `kmodel` is the kwidget pair's content, handed down from the peek's own clock
/// (docs/law/users-home.md §7 · docket 80). It is a parameter, not a field: the
/// card is a PICTURE, so a minute that changed is a re-render, never a hidden
/// poller in this file.
pub fn renderToBuffer(
    bar: *UsersBar,
    style_: Style,
    width: i32,
    height: i32,
    scale: u32,
    net: *const network.NetworkWidget,
    wx: *const kwidget_weather.Column,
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

    // ── THE KWIDGET PAIR — the peek's own painters, ABOVE the CFC'd bar ────────
    // (docs/law/users-home.md §7 · docket 80 · Barticus 2026-12-01: "the same
    //  everything JUST painted on a different layer is all that is needed")
    //
    // There is no layer to birth: the chrome pass is this pass, so the pair is one
    // more paint call in it. No buffer, no surface, no scene node.
    //
    // WHAT paints is not new code: the right column is the clock/beacon painter from
    // src/ui/kwidget_clock.zig — beacon strip, gold 24h clock, 3-line date — the SAME
    // call the right peek makes, so the look cannot drift. It sits above the bar
    // ("possition each Kwidget above where the CFC'd bar is"), right column on the
    // right, with breathing room from the edge and the bar.
    //
    // SIZE is ONE factor on the whole column (type, strip, gaps, glyph), solved from
    // the room above the bar and capped at PAIR_SCALE_MAX — so "maybe 4x bigger" is the
    // ceiling and the panel's own space is the law. Proportions never change.
    {
        const scale_f: f64 = @floatFromInt(scale);
        _ = kwidgets.paintPair(cr, w_d, h_d, scale_f, style_, net, wx);
    }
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
            // THE SAME FACE, ONE IMPLEMENTATION: bobPI's, at the reference scale
            // (shrink-only in a cell too small for it). The pill's shrunk pair and
            // its hook nose are retired from the house — "the BobPI app ... is the
            // only nice one ... all others have a weird nose" (Barticus, boot 34).
            _ = eyes.drawFaceBobPiInBox(c, cr, w_d, h_d, eyes.GOLD, phase, false, false, EYE_SCALE_MAX * scale_f);
        } else {
            const label = peekLabel(layer.app);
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

/// THE HOME FACE — Bob's face in the top third, into its own transparent buffer.
///
/// The box IS the design: whatever rect the caller seats is filled edge to edge by the
/// eyes' own aspect, so the drawn face and the reserved room above it are the same
/// arithmetic (homeFaceRect). No peek fit, no cap — the box was already solved.
pub fn renderHomeFaceToBuffer(
    phase: f64,
    width: i32,
    height: i32,
    scale: u32,
) ?*wlr.Buffer {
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

    // THE BOBPI FACE, PX FOR PX (Barticus, boot 34: "the BobPI app ... that is the
    // only nice one ... match the face in the BobPi app px for px"). The box is the
    // reference's footprint, so at scale 1 this draws the app's own pair and the
    // L-stroke nose that twitches. Not the pill's shrunk face: that one's hook nose
    // is the "pimple" he keeps seeing.
    const scale_f: f64 = @floatFromInt(scale);
    _ = eyes.drawFaceBobPiInBox(c, cr, w_d, h_d, eyes.GOLD, phase, false, false, eyes.BOBPI_SCALE * scale_f);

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
    _ = renderHomeFaceToBuffer;
    _ = homeFaceRect;
    _ = trackWidth;
    _ = UsersBar.moveFocus;
    _ = UsersBar.peekRect;
    _ = UsersBar.faceRect;
    _ = peekLabel;
    // The pair is painted FROM renderToBuffer, but this reference is what makes
    // a typo in the painter fail the build rather than wait for a boot.
    _ = kwidgets.paintPair;
}

/// THE LANDING'S PAINT PASS — what goes on the TRANSPARENT overlay that KidulHome
/// actually is. KidulHome is the EMPTY DECK (kidul-flow.md), so it is not a card: the
/// kwidget pair rides the wallpaper there (kwidgets-toplayer.draft.md §8 — "use the
/// same possitions for both the KidulHome & the UserHome"), and the pair's rects are
/// the UserHome's by construction (same `kwidgets.place()`).
///
/// THE HERO RIDES HERE TOO, AND THIS IS THE FIX (on the glass, 2026-12-02): the hero
/// used to be painted only by `tray_slide.paintCard`, which runs when a `.home` CARD
/// is spawned — the boot landing has no card, so the pair showed and the mark did
/// not. `KidulHome = empty deck` means the landing overlay is the only surface at
/// boot; the keyless hero (landing.md §6: "the mark is the hero, CFC'd dead centre at
/// h/2, honour-sized ~1/4 viewport") belongs on it, in the same pass.
///
/// The harness calls THIS function (never a copy of it): a re-drawn surface cannot
/// fail the way the product does, which is how this bug passed a green `home-test`.
pub fn paintLanding(
    cr: *c.cairo_t,
    w_d: f64,
    h_d: f64,
    s: f64,
    style_: Style,
    net: *const network.NetworkWidget,
    wx: *const kwidget_weather.Column,
) usize {
    // h_d is DEVICE px, so the fraction is taken on the logical height (h_d / s) and
    // given back at the device scale — the same "give it back at the painter's scale"
    // rule the pair's nudge learned on the 4K.
    const hero_h = (h_d / s) * LANDING_HERO_FRACTION * s;
    _ = emblem.paint(cr, w_d * 0.5, h_d * 0.5, hero_h);
    return kwidgets.paintPair(cr, w_d, h_d, s, style_, net, wx);
}

/// THE KEYLESS HERO'S SHARE OF THE VIEWPORT (landing.md §6: "~1/4 viewport").
pub const LANDING_HERO_FRACTION: f64 = 0.25;

/// Render the landing overlay into a wlroots buffer: the hero + the pair on a
/// surface that starts EMPTY, so the wallpaper shows through everywhere else.
pub fn renderLandingToBuffer(
    style_: Style,
    net: *const network.NetworkWidget,
    wx: *const kwidget_weather.Column,
    width: i32,
    height: i32,
    scale: u32,
) ?*wlr.Buffer {
    if (width <= 0 or height <= 0) return null;
    const s: i32 = @max(1, @as(i32, @intCast(scale)));
    const pw: i32 = width * s;
    const ph: i32 = height * s;
    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, pw, ph) orelse return null;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return null;
    }
    const cr = c.cairo_create(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    defer c.cairo_destroy(cr);
    // No clear needed: a fresh cairo image surface is zero-filled, and ARGB32
    // 0x00000000 is fully transparent — the "a kwidget with no live link draws
    // nothing" ruling holds for the surface as well as the painter.
    const w_d: f64 = @floatFromInt(pw);
    const h_d: f64 = @floatFromInt(ph);
    _ = paintLanding(cr, w_d, h_d, @floatFromInt(s), style_, net, wx);

    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse {
        c.cairo_surface_destroy(surface);
        return null;
    };
    const stride = c.cairo_image_surface_get_stride(surface);
    const buf_size = @as(usize, @intCast(stride)) * @as(usize, @intCast(ph));
    const buf = DataBuffer.create(data[0..buf_size], pw, ph, stride) catch {
        c.cairo_surface_destroy(surface);
        return null;
    };
    c.cairo_surface_destroy(surface);
    return buf;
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

    // bobPI's face at the reference scale — the SAME painter the home face and the
    // peek's buffer use, so the house has ONE face. `activity`/`text_x` are kept in
    // the signature for the peek's callers; bobPI's face has no read-gaze, and the
    // only pose input it takes is `thinking`.
    _ = text_x;
    _ = eyes.drawFaceBobPiInBox(c, cr, w_d, h_d, eyes.GOLD, phase, activity == .think, false, EYE_SCALE_MAX * scale_f);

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

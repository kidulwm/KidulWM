// SPDX-License-Identifier: GPL-3.0-or-later
// Harness for the usersBar (the five pills) — pixels, no compositor, no seat.
//
//   zig build usersbar-test
//
// Proves, with the real paint pass (users_bar.UsersBar.renderCard) and no copy of it:
//
//   1. THE TRACK IS THE BROWSER'S HEIGHT. Boot 33 (Barticus): "we need to make the
//      usersBar the same size as the browsers searchBar" — the browser's address bar is
//      authored at 80 logical px, and kwidgets.BAR_TRACK_H is the one constant both the
//      bar and the kwidget pair's seat read. 56 -> 80 is checked here as a number.
//   2. THE LABEL FITS ITS PILL AT THE BIGGER TYPE. "bigger text for Granny on the pills"
//      must not become clipped text: every label is measured with the SAME font and size
//      the bar paints (users_bar.pillFont) and must clear the pill's inside width.
//   3. THE PILL PAIR STILL CLEARS THE TRACK. Inset 5 top and bottom, so the stadium's
//      radius is (80 - 10) / 2 and the label's cap height fits inside it.
//
// Writes /tmp/usersbar_1080.png and /tmp/usersbar_1080_2x.png so a human can look.
const std = @import("std");
const c = @import("dm").c;
const Style = @import("core/style.zig").Style;
const ub = @import("ui/users_bar.zig");
const kw = @import("ui/kwidgets.zig");

const LABEL_MARGIN: f64 = 12.0; // logical px of air each side of a label, minimum

fn render(w: usize, h: usize, s: i32, path: [:0]const u8, style_: Style) !void {
    const sf: f64 = @floatFromInt(s);
    const pw: i32 = @intCast(w * @as(usize, @intCast(s)));
    const ph: i32 = @intCast(h * @as(usize, @intCast(s)));

    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, pw, ph) orelse return error.NoSurface;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) return error.BadSurface;
    const cr = c.cairo_create(surface) orelse return error.NoContext;
    defer c.cairo_destroy(cr);

    // The glass the card sits on.
    c.cairo_set_source_rgb(cr, 0.055, 0.055, 0.065);
    c.cairo_paint(cr);

    var bar = ub.UsersBar{};
    bar.renderCard(cr, @floatFromInt(pw), @floatFromInt(ph), style_, sf);

    // ── 1. the track is the browser's 80, and it is dead-centre ──
    if (kw.BAR_TRACK_H != 80.0) return error.TrackNotBrowserHeight;
    const track_top_logical = ub.UsersBar.trackTopLogical(@floatFromInt(h));
    const want_top = (@as(f64, @floatFromInt(h)) - kw.BAR_TRACK_H) * 0.5;
    if (@abs(track_top_logical - want_top) > 1e-9) return error.TrackNotCentred;

    // ── 2. every label fits its pill at the painted type size ──
    const pill_w_logical = ub.PILL_SEG_W - 2.0 * ub.PILL_INSET;
    const font = ub.pillFont(style_, sf);
    c.cairo_select_font_face(cr, "Fantasque Sans Mono", c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);
    c.cairo_set_font_size(cr, font);

    var widest: f64 = 0.0;
    var widest_label: [:0]const u8 = "";
    var i: usize = 0;
    while (i < ub.PILL_COUNT) : (i += 1) {
        const label = ub.appLabel(ub.appFromIndex(i));
        var ext: c.cairo_text_extents_t = undefined;
        c.cairo_text_extents(cr, label.ptr, &ext);
        if (ext.width > widest) {
            widest = ext.width;
            widest_label = label;
        }
    }
    // extents are in device px at this point (cairo's CTM is 1:1 here), so compare in
    // logical px — the pill width is authored in logical px.
    const widest_logical = widest / sf;
    if (widest_logical + 2.0 * LABEL_MARGIN > pill_w_logical) return error.LabelOverflowsPill;

    // ── 3. the pill is a stadium inside the track, type inside the stadium ──
    const pill_h_logical = kw.BAR_TRACK_H - 2.0 * ub.PILL_INSET;
    var ext2: c.cairo_text_extents_t = undefined;
    c.cairo_text_extents(cr, "Library", &ext2);
    if ((ext2.height / sf) > pill_h_logical - 2.0) return error.TypeTallerThanPill;

    c.cairo_surface_flush(surface);
    _ = c.cairo_surface_write_to_png(surface, path.ptr);
    c.cairo_surface_destroy(surface);

    std.debug.print(
        "wrote {s} — {d}x{d} @{d}x | track {d:.0}px (browser parity), pill {d:.0}px, type {d:.1}px, widest label '{s}' {d:.1}px in {d:.0}px\n",
        .{ path, w, h, s, kw.BAR_TRACK_H, pill_h_logical, font / sf, widest_label, widest_logical, pill_w_logical },
    );
}

pub fn main() !void {
    const style_ = Style{};
    try render(1920, 1080, 1, "/tmp/usersbar_1080.png", style_);
    try render(1920, 1080, 2, "/tmp/usersbar_1080_2x.png", style_);
    std.debug.print("usersBar: same as the browser's searchbar and readable at Granny size\n", .{});
}

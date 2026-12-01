//! kwidgets — the pair that flanks the face, PAINTED onto the grid from kwidget_grid.
//!
//! The grid decides where every cell goes (kwidget_grid.zig); this file only strokes.
//! Two columns, three rows, one row table:
//!
//!        WEATHER                         TIME
//!        moon glyph                      tray / beacon      row 0
//!        temps                           time               row 1
//!        weather icons                   date               row 2
//!
//! Left column is drawn from its LEFT edge, right column from its RIGHT edge, so the
//! pair reads outward from the face and the text never collides with the middle. Both
//! cells of a row are handed the SAME row baseline by the grid, which is what makes
//! "matched down to the px" a property of the code rather than of the eye.
//!
//! Nothing here knows about resolutions: it is handed a Plan (already resolved for the
//! panel) or told there is no plan at all, in which case it draws nothing.

const std = @import("std");
const c = @import("dm").c;
const grid = @import("kwidget_grid.zig");

/// INTERIM FACE, named honestly. Barticus approved "what we have on the widgets now" — and
/// what that actually is, is Noto Sans Mono: the tree asks for "Fantasque Sans Mono", which
/// does not exist on this host, so fontconfig has been substituting Noto all along. Until
/// KSD Text exists (docs/design/font.draft.md), the pair asks for Noto BY NAME, so the look
/// that was approved cannot drift when someone installs a font by the other name.
pub const FONT_FAMILY = "Noto Sans Mono";

/// House greys. No colour blocks, no bold: the pair is furniture, not signage.
pub const INK: [3]f64 = .{ 0.86, 0.86, 0.86 };
pub const INK_DIM: [3]f64 = .{ 0.55, 0.55, 0.55 };

/// What the pair is showing. Every string is caller-formatted — this file does not
/// fetch weather, read the clock, or guess: it draws what it is given, so a missing
/// source shows an empty cell rather than a plausible lie.
pub const Model = struct {
    moon: []const u8 = "",
    temps: []const u8 = "",
    icons: []const u8 = "",
    tray: []const u8 = "",
    time: []const u8 = "",
    date: []const u8 = "",
};

fn setInk(cr: *c.cairo_t, rgb: [3]f64, alpha: f64) void {
    c.cairo_set_source_rgba(cr, rgb[0], rgb[1], rgb[2], alpha);
}

fn textExtents(cr: *c.cairo_t, s: []const u8, size: f64) c.cairo_text_extents_t {
    c.cairo_set_font_size(cr, size);
    var ext: c.cairo_text_extents_t = undefined;
    var buf: [256]u8 = undefined;
    const n = @min(s.len, buf.len - 1);
    @memcpy(buf[0..n], s[0..n]);
    buf[n] = 0;
    c.cairo_text_extents(cr, @ptrCast(&buf), &ext);
    return ext;
}

/// Draw one cell. `align` decides which cell edge the text hangs from, so the left
/// column grows toward the screen edge and the right column toward it too.
fn drawCell(cr: *c.cairo_t, cell: grid.Rect, baseline: f64, s: []const u8, size: f64, rgb: [3]f64, align_right: bool, alpha: f64) void {
    if (s.len == 0 or size <= 0.01) return;
    const ext = textExtents(cr, s, size);
    const x = if (align_right) cell.x + cell.w - ext.x_advance else cell.x - ext.x_bearing;
    c.cairo_set_font_size(cr, size);
    setInk(cr, rgb, alpha);
    c.cairo_move_to(cr, x, cell.y + baseline);
    var buf: [256]u8 = undefined;
    const n = @min(s.len, buf.len - 1);
    @memcpy(buf[0..n], s[0..n]);
    buf[n] = 0;
    c.cairo_show_text(cr, @ptrCast(&buf));
}

/// Paint the pair. Returns the number of cells that actually stroked (0 when the plan
/// is hidden, which the harness uses to prove nothing is drawn on museum panels).
pub fn paint(cr: *c.cairo_t, plan: grid.Plan, model: Model, style_font: f64, alpha: f64) usize {
    const g = plan.grid orelse return 0;
    c.cairo_select_font_face(cr, FONT_FAMILY, c.CAIRO_FONT_SLANT_NORMAL, c.CAIRO_FONT_WEIGHT_NORMAL);
    c.cairo_push_group(cr);
    defer {
        c.cairo_pop_group_to_source(cr);
        c.cairo_paint_with_alpha(cr, alpha);
    }

    // The face size is the authored one (never the compressed one): if a slot squeezes
    // the grid, the type squeezes with it uniformly — that is the only allowed shrink.
    const unit: f64 = style_font * g.compress;

    var drawn: usize = 0;
    for (0..grid.ROWS) |i| {
        const row = g.rows[i];
        const left = g.weather[i];
        const right = g.time[i];

        // Row 0 — glyphs, same box on both sides. Sized to the row, so a moon and a
        // tray mark stand the same height by definition.
        const glyph_size = row.h * 0.74;
        // Rows 1 and 2 — text, one size per row, shared by both columns.
        const text_size = row.h * if (i == 1) @as(f64, 0.62) else @as(f64, 0.55);

        switch (i) {
            0 => {
                if (model.moon.len > 0) {
                    drawCell(cr, left, row.baseline, model.moon, glyph_size, INK, false, 1.0);
                    drawn += 1;
                }
                if (model.tray.len > 0) {
                    drawCell(cr, right, row.baseline, model.tray, glyph_size, INK, true, 1.0);
                    drawn += 1;
                }
            },
            1 => {
                if (model.temps.len > 0) {
                    drawCell(cr, left, row.baseline, model.temps, unit * 0.9, INK, false, 1.0);
                    drawn += 1;
                }
                if (model.time.len > 0) {
                    // The time is the one thing that may be larger — it is the pair's
                    // anchor — but it still sits on the row's shared baseline.
                    drawCell(cr, right, row.baseline, model.time, unit * 1.15, INK, true, 1.0);
                    drawn += 1;
                }
            },
            else => {
                if (model.icons.len > 0) {
                    drawCell(cr, left, row.baseline, model.icons, text_size, INK_DIM, false, 1.0);
                    drawn += 1;
                }
                if (model.date.len > 0) {
                    drawCell(cr, right, row.baseline, model.date, text_size, INK_DIM, true, 1.0);
                    drawn += 1;
                }
            },
        }
    }
    return drawn;
}

// ── tests: the painter must not smuggle layout decisions back in ──

test "a hidden plan paints nothing at all" {
    const Plan = grid.Plan;
    const p = Plan{ .visible = .hidden_no_room, .face_scale = 1.0, .face = .{ .x = 0, .y = 0, .w = 1, .h = 1 }, .grid = null };
    // No cairo context needed: the guard is before any drawing.
    try std.testing.expect(!p.shown());
    try std.testing.expectEqual(@as(?grid.Grid, null), p.grid);
}

test "the model defaults to empty — a missing source cannot invent text" {
    const m = Model{};
    try std.testing.expectEqualStrings("", m.time);
    try std.testing.expectEqualStrings("", m.date);
    try std.testing.expectEqualStrings("", m.temps);
}

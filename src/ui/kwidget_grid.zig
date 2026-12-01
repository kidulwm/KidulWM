//! The kwidget grid — GEOMETRY ONLY, no painting.
//!
//! Law: docs/law/users-home.md §7 (the filter layer) and
//!      docs/design/kwidgets-toplayer.draft.md §8 (the grid, the scale, the stack).
//!
//! Barticus 2026-12-01, on the scale: "1.7 x is what should be seen on the 4K monitor
//! here as to the laptop" ... "base it off the height of the edge of screen in
//! comparison >>>>> i feel that is the key to scaling".
//!
//! So the unit is a function of the panel's SHORT EDGE — the height of the screen in
//! landscape, the width of it in portrait. That is the edge that decides how tall
//! furniture can be, and it is the only measure that survives aspect ratios: an
//! ultrawide 3440x1440 gets the same furniture as a 2560x1440, because both have the
//! same 1440 edge. A width-based law would inflate the furniture on an ultrawide and
//! leave it small on a portrait panel — the same "awfull if not calculated correctly"
//! he warned about.
//!
//! The laptop here is 1920x1080 (edge 1080, unit 1.0) and the 4K is 3840x2160 (edge
//! 2160, ruled 1.7). A proportional law would give 2.0, so the growth is SUBLINEAR:
//! extra panel goes to breathing room, never to proportion. The grid is identical on
//! every host; only the unit moves.
//!
//! THE GRID (his words: "Moon/Temps/icons = Tray/Time/Date ... all level"):
//!
//!        WEATHER (left)        TIME (right)
//!        moon                  tray / beacon     row 0 — same size, level
//!        temps                 time              row 1 — same text size, level
//!        weather icons         date              row 2 — same band, level
//!
//! ONE row table, TWO columns. A row's height and baseline are computed once and
//! handed to both cells, so "matched down to the px" is structural: it cannot drift
//! when one side's string gets longer, the font changes, or the panel scales.

const std = @import("std");

/// The authored reference edge: the laptop panel, 1920x1080, short edge 1080. Unit 1.0.
pub const REF_EDGE: f64 = 1080.0;

/// The design growth exponent. p = ln(1.7) / ln(2160/1080) = ln(1.7)/ln(2), chosen so
/// the 4K panel's short edge shows exactly 1.7x the laptop's — Barticus's ruling —
/// while every other resolution lands on the same curve instead of a lookup table.
pub const GROWTH_EXP: f64 = 0.7655347467095; // ln(1.7)/ln(2)

/// No host may shrink the furniture below this fraction of the reference.
pub const MIN_SCALE: f64 = 0.80;
/// Ceiling: past this the grid stops growing and the panel keeps the extra room.
pub const MAX_SCALE: f64 = 2.20;

pub const ROWS = 3;
pub const COLS = 2;

/// Row heights at scale 1 — moon/tray, temps/time, icons/date. The sum (100) plus the
/// two gaps (12) is 112, deliberately inside the old peek band (PEEK_H 120), so
/// "exactly how you have it" is true at the laptop reference.
pub const ROW_H: [ROWS]f64 = .{ 40.0, 34.0, 26.0 };
pub const ROW_GAP: f64 = 6.0;
/// The horizontal gap between the two cells of a row (never used for level-ness).
pub const COL_GAP: f64 = 24.0;
/// Breathing room floor from any screen edge — the peeks were edge-flush, the
/// kwidgets are PLACED, and this margin is what says so.
pub const EDGE_MARGIN: f64 = 28.0;

/// The panel's short edge, in logical px — the scaling basis.
pub fn panelEdge(w_log: f64, h_log: f64) f64 {
    return @min(w_log, h_log);
}

pub fn gridHeightAt(s: f64) f64 {
    var h: f64 = 0.0;
    for (ROW_H) |r| h += r * s;
    return h + ROW_GAP * s * @as(f64, @floatFromInt(ROWS - 1));
}

/// The design growth for a given short edge. Sublinear, monotonic, clamped.
pub fn unitScaleEdge(edge_logical: f64) f64 {
    if (edge_logical <= 1.0) return MIN_SCALE;
    const raw = std.math.pow(f64, edge_logical / REF_EDGE, GROWTH_EXP);
    return std.math.clamp(raw, MIN_SCALE, MAX_SCALE);
}

/// The design growth for a panel, measured on its short edge.
pub fn unitScale(w_log: f64, h_log: f64) f64 {
    return unitScaleEdge(panelEdge(w_log, h_log));
}

/// The tightest host (bobPI: between the small top logo and the CFC'd pillsBar) caps
/// the unit. Takes the smaller of the design growth and the slot fit, so a cramped
/// host shows the SAME grid, only smaller — never a rearranged one.
pub fn fitToSlot(design_scale: f64, slot_h_logical: f64) f64 {
    if (slot_h_logical <= 1.0) return design_scale;
    const fit = slot_h_logical / gridHeightAt(1.0);
    return @min(design_scale, @max(MIN_SCALE * 0.5, fit));
}

pub const Rect = struct { x: f64, y: f64, w: f64, h: f64 };

/// A row is computed ONCE and given to both columns. `baseline` is the cell's text
/// baseline measured from the row top; both cells of the row share it, which is what
/// makes "same text size, level" true by construction rather than by eye.
pub const Row = struct {
    /// Row top, in logical px, relative to the grid's top-left.
    y: f64,
    /// Row height at this scale.
    h: f64,
    /// Text baseline offset from the row top (rows 1 and 2 draw text; row 0 is a glyph
    /// whose box is `h` tall by definition, so its baseline is unused there).
    baseline: f64,
    /// The shared band height for row 2 (icons vs date) — the same on both sides.
    band: f64,
};

pub const Grid = struct {
    /// Logical px per design unit (unitScale, possibly clamped by a slot).
    scale: f64,
    /// The grid's own box, in the output's logical space.
    x: f64,
    y: f64,
    w: f64,
    h: f64,
    rows: [ROWS]Row,
    /// Left column (weather) and right column (time) cell boxes, one per row.
    weather: [ROWS]Rect,
    time: [ROWS]Rect,

    /// Build the grid over an output of `w_log x h_log` logical px, with the face box
    /// given in the same space. The columns flank the face; nothing overlaps it and
    /// nothing touches an edge by less than EDGE_MARGIN.
    pub fn layout(w_log: f64, h_log: f64, face: Rect, scale_in: f64) Grid {
        const s = scale_in;

        // Column widths: whatever is left either side of the face, minus the gap and
        // the edge margin. Weather and Time get the SAME width — the pair is symmetric
        // and the face is centred.
        const side_w = @max(1.0, (w_log - face.w) * 0.5 - COL_GAP - EDGE_MARGIN);

        var rows: [ROWS]Row = undefined;
        var yy: f64 = 0.0;
        for (ROW_H, 0..) |rh, i| {
            const h = rh * s;
            rows[i] = .{ .y = yy, .h = h, .baseline = h * 0.78, .band = h };
            yy += h + ROW_GAP * s;
        }
        const grid_h = yy - ROW_GAP * s;

        // Vertically centred on the face, but never off the panel: this clamp is the
        // "different monitors" guard — a short panel shrinks nothing, it just places
        // the grid where it can fit.
        const centred = face.y + (face.h - grid_h) * 0.5;
        const max_y = @max(EDGE_MARGIN, h_log - grid_h - EDGE_MARGIN);
        const grid_y = std.math.clamp(centred, EDGE_MARGIN, max_y);

        const left_x = @max(EDGE_MARGIN, face.x - COL_GAP - side_w);
        const right_x = @min(w_log - EDGE_MARGIN - side_w, face.x + face.w + COL_GAP);

        var weather: [ROWS]Rect = undefined;
        var time: [ROWS]Rect = undefined;
        for (rows, 0..) |r, i| {
            weather[i] = .{ .x = left_x, .y = grid_y + r.y, .w = side_w, .h = r.h };
            time[i] = .{ .x = right_x, .y = grid_y + r.y, .w = side_w, .h = r.h };
        }

        return .{
            .scale = s,
            .x = left_x,
            .y = grid_y,
            .w = (right_x + side_w) - left_x,
            .h = grid_h,
            .rows = rows,
            .weather = weather,
            .time = time,
        };
    }
};

// ── tests: the two numbers he gave, plus the invariants the grid must never lose ──

test "laptop reference is 1.0" {
    try std.testing.expectApproxEqAbs(@as(f64, 1.0), unitScale(1920, 1080), 1e-9);
}

test "the 4K panel shows 1.7x the laptop — Barticus's ruling" {
    try std.testing.expectApproxEqAbs(@as(f64, 1.7), unitScale(3840, 2160), 1e-3);
}

test "the basis is the SHORT edge: aspect ratio never inflates the furniture" {
    // Ultrawide 3440x1440 and 16:9 2560x1440 share the 1440 edge -> identical unit.
    try std.testing.expectApproxEqAbs(unitScale(3440, 1440), unitScale(2560, 1440), 1e-12);
    // Portrait 1080x1920 is the laptop's 1080 edge -> identical unit, not a huge one.
    try std.testing.expectApproxEqAbs(unitScale(1080, 1920), unitScale(1920, 1080), 1e-12);
    // 4K portrait is not allowed to blow past the ceiling.
    try std.testing.expect(unitScale(2160, 3840) <= MAX_SCALE);
}

test "growth is sublinear and monotonic" {
    var prev: f64 = 0.0;
    var e: f64 = 600.0;
    while (e <= 4320.0) : (e += 60.0) {
        const s = unitScaleEdge(e);
        try std.testing.expect(s >= prev - 1e-12);
        prev = s;
    }
    // 1440p lands on the curve between the two anchors, not on a table entry.
    const s1440 = unitScaleEdge(1440.0);
    try std.testing.expect(s1440 > 1.0 and s1440 < 1.7);
}

test "same grid on every host: proportions invariant, only the unit moves" {
    const face1080 = Rect{ .x = 760, .y = 700, .w = 400, .h = 300 };
    const face2160 = Rect{ .x = 1520, .y = 1400, .w = 800, .h = 600 };
    const g1 = Grid.layout(1920, 1080, face1080, unitScale(1920, 1080));
    const g2 = Grid.layout(3840, 2160, face2160, unitScale(3840, 2160));

    // Every column keeps its width to the other column of the same grid.
    try std.testing.expectApproxEqAbs(g1.weather[0].w, g1.time[0].w, 1e-9);
    try std.testing.expectApproxEqAbs(g2.weather[0].w, g2.time[0].w, 1e-9);

    // Rows are level: identical y and h on both columns, and rows never overlap.
    for (0..ROWS) |i| {
        try std.testing.expectApproxEqAbs(g1.weather[i].y, g1.time[i].y, 1e-9);
        try std.testing.expectApproxEqAbs(g1.weather[i].h, g1.time[i].h, 1e-9);
    }
    for (1..ROWS) |i| {
        try std.testing.expect(g1.weather[i].y >= g1.weather[i - 1].y + g1.weather[i - 1].h);
    }

    // The 4K grid is the 1080 grid times ONE number: 1.7.
    try std.testing.expectApproxEqAbs(1.7, g2.h / g1.h, 1e-3);
}

test "a cramped host (bobPI slot) shrinks the SAME grid, never rearranges it" {
    const design = unitScale(1920, 1080); // 1.0
    const slot_h = 96.0;
    const s = fitToSlot(design, slot_h);
    try std.testing.expect(s < design);
    try std.testing.expect(gridHeightAt(s) <= slot_h + 1e-9);

    // And it is still the same three rows at the same proportions.
    const face = Rect{ .x = 200, .y = 120, .w = 240, .h = 160 };
    const g = Grid.layout(600, 400, face, s);
    for (0..ROWS) |i| try std.testing.expectApproxEqAbs(g.weather[i].h, g.time[i].h, 1e-9);
}

test "breathing room: nothing touches an edge, on a tall and a short panel" {
    const face = Rect{ .x = 700, .y = 200, .w = 520, .h = 300 };
    const g = Grid.layout(1920, 1080, face, unitScale(1920, 1080));
    try std.testing.expect(g.weather[0].x >= EDGE_MARGIN - 1e-9);
    try std.testing.expect(g.time[0].x + g.time[0].w <= 1920.0 - EDGE_MARGIN + 1e-9);
    try std.testing.expect(g.y >= EDGE_MARGIN - 1e-9);

    // A panel barely taller than the grid: still inside, still level, nothing clipped.
    const tight = Grid.layout(1000, 260, Rect{ .x = 380, .y = 60, .w = 200, .h = 140 }, 1.0);
    try std.testing.expect(tight.y >= EDGE_MARGIN - 1e-9);
    try std.testing.expect(tight.y + tight.h <= 260.0 - EDGE_MARGIN + 1e-6);
}

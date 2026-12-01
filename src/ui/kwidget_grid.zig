//! The kwidget grid — GEOMETRY ONLY, no painting.
//!
//! Law: docs/law/users-home.md §7 (the filter layer) and
//!      docs/design/kwidgets-toplayer.draft.md §8 (the grid, the scale, the stack).
//!
//! Barticus 2026-12-01, on the scale, in three passes that only make sense together:
//!   "1.7 x is what should be seen on the 4K monitor here as to the laptop"
//!   "base it off the height of the edge of screen in comparison — i feel that is the key to scaling"
//!   "as its ok to stretch out width BUT when you change the 'height' in %'s that is when it looks odd"
//!
//! So there are TWO factors and they are not the same factor:
//!
//!   WIDTH  grows with the panel. Basis = the panel's SHORT EDGE (the height in
//!          landscape, the width in portrait) in logical px — the only measure that
//!          survives aspect ratios, so an ultrawide 3440x1440 spreads exactly like a
//!          2560x1440. Laptop edge 1080 = 1.0; the 4K's 2160 = 1.7 by ruling, so the
//!          curve is SUBLINEAR and the extra panel goes into span and breathing room.
//!
//!   HEIGHT DOES NOT GROW. A percentage on the height is what looks odd, so the rows,
//!          the type and the glyph boxes keep the laptop's logical px on every panel.
//!          The only thing that may ever shrink them is a SLOT (bobPI between the small
//!          logo and the CFC'd pillsBar), and that is a fit, not a growth law.
//!
//! DPI is the third thing and is not here: the output's scale turns logical px into
//! physical px, and the render buffer applies it. Conflating DPI with design growth is
//! the "awfull if not calculated correctly" failure mode.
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
//! when one side's string gets longer, the font changes, or the panel spreads.

const std = @import("std");

/// The authored reference edge: the laptop panel, 1920x1080, short edge 1080. Width 1.0.
pub const REF_EDGE: f64 = 1080.0;

/// The width-growth exponent. p = ln(1.7) / ln(2160/1080) = ln(1.7)/ln(2), chosen so
/// the 4K panel's short edge spreads exactly 1.7x the laptop's — Barticus's ruling —
/// while every other resolution lands on the same curve instead of a lookup table.
pub const GROWTH_EXP: f64 = 0.7655347467095; // ln(1.7)/ln(2)

/// No host may spread below this fraction of the reference.
pub const MIN_W: f64 = 0.80;
/// Ceiling: past this the grid stops spreading and the panel keeps the extra room.
pub const MAX_W: f64 = 2.20;

pub const ROWS = 3;
pub const COLS = 2;

/// Row heights — moon/tray, temps/time, icons/date. FIXED logical px at every
/// resolution and every panel: height is never percentage-scaled ("that is when it
/// looks odd"). Sum 100 + two gaps 12 = 112, inside the old peek band (PEEK_H 120),
/// so "exactly how you have it" is true at the laptop reference.
pub const ROW_H: [ROWS]f64 = .{ 40.0, 34.0, 26.0 };
pub const ROW_GAP: f64 = 6.0;

/// Horizontal gap between the two columns at width 1.0 — spread by the width factor.
pub const COL_GAP: f64 = 24.0;
/// Horizontal breathing room at width 1.0 — spread by the width factor. The peeks
/// were edge-flush; the kwidgets are PLACED, and this margin is what says so.
pub const EDGE_MARGIN_X: f64 = 28.0;
/// Vertical breathing room. Never spreads, only the slot may compress it.
pub const EDGE_MARGIN_Y: f64 = 28.0;

/// The panel's short edge, in logical px — the scaling basis.
pub fn panelEdge(w_log: f64, h_log: f64) f64 {
    return @min(w_log, h_log);
}

/// The grid's height. Constant by design — see the header. Never a function of the panel.
pub fn gridHeight() f64 {
    var h: f64 = 0.0;
    for (ROW_H) |r| h += r;
    return h + ROW_GAP * @as(f64, @floatFromInt(ROWS - 1));
}

/// The WIDTH growth for a given short edge. Sublinear, monotonic, clamped.
pub fn widthGrowthEdge(edge_logical: f64) f64 {
    if (edge_logical <= 1.0) return MIN_W;
    const raw = std.math.pow(f64, edge_logical / REF_EDGE, GROWTH_EXP);
    return std.math.clamp(raw, MIN_W, MAX_W);
}

/// The WIDTH growth for a panel, measured on its short edge.
pub fn widthGrowth(w_log: f64, h_log: f64) f64 {
    return widthGrowthEdge(panelEdge(w_log, h_log));
}

/// The tightest host (bobPI: between the small top logo and the CFC'd pillsBar) may
/// COMPRESS the grid to fit. A compression is uniform — the same three rows at the same
/// proportions, only smaller — never a rearrangement and never a percentage on height
/// for a bigger panel.
pub fn fitToSlot(slot_h_logical: f64) f64 {
    if (slot_h_logical <= 1.0) return 1.0;
    const fit = slot_h_logical / gridHeight();
    return @min(1.0, @max(0.40, fit));
}

// ── SUB-1080p: NOT A PRIORITY, A BONUS THAT MUST NEVER LOOK SHOVED IN ──────────────
//
// Barticus 2026-12-01: "very rarely these days is anything under 1080p ... SO in the
// rare case that someone wants it on their old screen where your face could get too
// close to both Kwidgets we drop one or the other — the kwidgets or your face — OR we
// make your face much smaller than they should be, so we dont get the 'shoved in there'
// look ... if it works on an old screen is NOT a priority, BUT a bonus if it works for
// the user."
//
// So there is no SD art and no special small-screen layout. There is a YIELD, in three
// stages, and the last stage is silence:
//
//   1. FULL      the pair flanks the face at its own size (everything from 1080p up).
//   2. SHRINK    the FACE gives way first, down to FACE_MIN, because the kwidgets' type
//                is honest at its authored size and the face is the big element. This is
//                his "make your face much smaller" — applied before anything is cut.
//   3. HIDDEN    if even FACE_MIN cannot buy the columns their legibility floor, the
//                kwidgets simply do not exist on that panel. Nothing is squeezed, no
//                column is half-drawn, no text shrinks into a smudge — "shoved in there"
//                is the one outcome we refuse.

/// Legibility floor for a column, logical px. Below this the numbers cannot be read and
/// drawing them would be the shoved-in look.
pub const MIN_COL_W: f64 = 140.0;
/// How far the face may shrink to make room before we give up and hide the pair.
pub const FACE_MIN: f64 = 0.55;
/// Below this short edge we do not even try: the panel is museum equipment.
pub const MIN_EDGE: f64 = 700.0;

pub const Visible = enum { full, face_shrunk, hidden_below_floor, hidden_no_room, hidden_type_floor };

// ── THE TYPE FLOOR ─────────────────────────────────────────────────────────────────
//
// Barticus 2026-12-01: "when I say all scales I mean Grannys 'size 17-25' as the eyes go as
// you get older, so she will have it large to extra large ... & some kids may want size 10,
// BUT I never want to see a size 10 anywhere. The reason is 4K screens: when you put a 10 on
// a 4K with no upscaling it is stupid, and makes booting a fresh OS a physical nightmare in
// the terminal. SO we ship Granny sized & the 4K issue is gone for good."
//
// So this is not a preference, it is a floor with a hiding rule attached: the pair is never
// drawn with type smaller than MIN_TYPE logical px. If a host slot cannot hold the grid at
// that size, the pair does not appear at all — the same law as "never shoved in there", now
// applied to size instead of to width. Nothing in KSD ships 10 px, so nothing in KSD has to
// solve the tiny-on-4K problem: 4K is handled by SCALE, never by shrinking type.

/// The smallest type anywhere in the pair, logical px. Granny's ladder starts at 17.
pub const MIN_TYPE: f64 = 17.0;
/// Row 1 (the numbers) at unit scale.
pub const TYPE_ROW1_F: f64 = 0.62;
/// Row 2 (the dim line) at unit scale — this is the pair's smallest text.
pub const TYPE_ROW2_F: f64 = 0.55;
/// The time is the anchor and may be a size up, still inside its row.
pub const TYPE_TIME_BUMP: f64 = 1.15;

pub fn rowHeight() f64 {
    return gridHeight() / @as(f64, @floatFromInt(ROWS));
}

/// The compression below which the pair would break the type floor.
pub fn minCompress() f64 {
    return MIN_TYPE / (rowHeight() * TYPE_ROW2_F);
}

/// The pair's own type ladder, from the row heights. The painter reads THIS, so the floor
/// is enforced once and cannot be re-derived (or forgotten) somewhere downstream.
pub const TypeLadder = struct {
    glyph: f64,
    numbers: f64,
    anchor: f64,
    dim: f64,

    pub fn smallest(self: TypeLadder) f64 {
        return @min(@min(self.numbers, self.anchor), @min(self.dim, self.glyph));
    }
};

pub fn typeLadder(rows: [ROWS]Row) TypeLadder {
    const h = rows[0].h;
    return .{
        .glyph = h * 0.74,
        .numbers = h * TYPE_ROW1_F,
        .anchor = h * (TYPE_ROW1_F * TYPE_TIME_BUMP),
        .dim = h * TYPE_ROW2_F,
    };
}

pub const Plan = struct {
    visible: Visible,
    /// The factor the caller applies to the FACE. 1.0 normally, smaller on stage 2.
    face_scale: f64,
    /// Where the face should sit after any shrink (same centre, smaller box).
    face: Rect,
    /// The grid — null when the pair is hidden. Nothing is ever half-drawn.
    grid: ?Grid,

    pub fn shown(self: Plan) bool {
        return self.grid != null;
    }
};

/// Decide whether the pair appears at all on this panel, and where the face goes if it
/// must give way. `slot_h` (optional, 0 = none) is the bobPI-style vertical slot.
pub fn plan(w_log: f64, h_log: f64, face: Rect, slot_h: f64) Plan {
    const edge = panelEdge(w_log, h_log);
    const compress = if (slot_h > 0) fitToSlot(slot_h) else 1.0;

    if (edge < MIN_EDGE) {
        return .{ .visible = .hidden_below_floor, .face_scale = 1.0, .face = face, .grid = null };
    }

    // The type floor outranks everything: a slot that cannot hold the grid at MIN_TYPE
    // gets no pair rather than a shrunken one. Granny sized, or silent.
    if (slot_h > 0 and compress < minCompress()) {
        return .{ .visible = .hidden_type_floor, .face_scale = 1.0, .face = face, .grid = null };
    }

    const sx = widthGrowth(w_log, h_log);
    const gap = COL_GAP * sx;
    const m_x = EDGE_MARGIN_X * sx;

    // Stage 1: does the face keep its own size and still leave both columns legible?
    if (colWidth(w_log, face, gap, m_x) >= MIN_COL_W) {
        return .{
            .visible = .full,
            .face_scale = 1.0,
            .face = face,
            .grid = Grid.layout(w_log, h_log, face, sx, compress),
        };
    }

    // Stage 2: the face gives way. Solve for the face width that buys the floor.
    const room = w_log - 2.0 * (MIN_COL_W + gap + m_x);
    const fs = if (face.w <= 0) 0.0 else room / face.w;
    if (fs >= FACE_MIN) {
        const shrunk = shrinkAboutCentre(face, fs);
        return .{
            .visible = .face_shrunk,
            .face_scale = fs,
            .face = shrunk,
            .grid = Grid.layout(w_log, h_log, shrunk, sx, compress),
        };
    }

    // Stage 3: silence. The face owns the screen alone.
    return .{ .visible = .hidden_no_room, .face_scale = 1.0, .face = face, .grid = null };
}

fn colWidth(w_log: f64, face: Rect, gap: f64, m_x: f64) f64 {
    const avail_l = @max(1.0, face.x - gap - m_x);
    const avail_r = @max(1.0, w_log - face.x - face.w - gap - m_x);
    return @min(avail_l, avail_r);
}

fn shrinkAboutCentre(face: Rect, f: f64) Rect {
    const nw = face.w * f;
    const nh = face.h * f;
    return .{
        .x = face.x + (face.w - nw) * 0.5,
        .y = face.y + (face.h - nh) * 0.5,
        .w = nw,
        .h = nh,
    };
}

pub const Rect = struct { x: f64, y: f64, w: f64, h: f64 };

/// A row is computed ONCE and given to both columns. `baseline` is the cell's text
/// baseline measured from the row top; both cells of the row share it, which is what
/// makes "same text size, level" true by construction rather than by eye.
pub const Row = struct {
    /// Row top, in logical px, relative to the grid's top-left.
    y: f64,
    /// Row height (fixed logical px).
    h: f64,
    /// Text baseline offset from the row top (rows 1 and 2 draw text; row 0 is a glyph
    /// whose box is `h` tall by definition, so its baseline is unused there).
    baseline: f64,
    /// The shared band height for row 2 (icons vs date) — the same on both sides.
    band: f64,
};

pub const Grid = struct {
    /// The width factor used (widthGrowth, possibly with a slot compression applied).
    spread: f64,
    /// The uniform compression applied for a slot (1.0 = none).
    compress: f64,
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
    /// nothing touches an edge by less than the margin.
    ///
    /// `spread` is the WIDTH factor (widthGrowth). `compress` is the optional slot fit
    /// (fitToSlot) and is the ONLY thing that may change a row's height.
    pub fn layout(w_log: f64, h_log: f64, face: Rect, spread_in: f64, compress_in: f64) Grid {
        const sx = spread_in; // horizontal only
        const c = compress_in; // uniform, slot-driven only

        const gap = COL_GAP * sx;
        const m_x = EDGE_MARGIN_X * sx;
        const m_y = EDGE_MARGIN_Y;

        // Column widths: the space between the face and the panel edge, either side,
        // minus the gap and the edge margin. Weather and Time take the SAME width — the
        // pair is symmetric — so the narrower side wins and neither can ever overlap the
        // face (a face that is not centred must not push a column into it).
        const avail_l = @max(1.0, face.x - gap - m_x);
        const avail_r = @max(1.0, w_log - face.x - face.w - gap - m_x);
        const side_w = @min(avail_l, avail_r);

        var rows: [ROWS]Row = undefined;
        var yy: f64 = 0.0;
        for (ROW_H, 0..) |rh, i| {
            const h = rh * c;
            rows[i] = .{ .y = yy, .h = h, .baseline = h * 0.78, .band = h };
            yy += h + ROW_GAP * c;
        }
        const grid_h = gridHeight() * c;

        // Vertically centred on the face, but never off the panel: this clamp is the
        // "different monitors" guard — a short panel relocates the grid, it never clips it.
        const centred = face.y + (face.h - grid_h) * 0.5;
        const max_y = @max(m_y, h_log - grid_h - m_y);
        const grid_y = std.math.clamp(centred, m_y, max_y);

        const left_x = @max(m_x, face.x - gap - side_w);
        const right_x = @min(w_log - m_x - side_w, face.x + face.w + gap);

        var weather: [ROWS]Rect = undefined;
        var time: [ROWS]Rect = undefined;
        for (rows, 0..) |r, i| {
            weather[i] = .{ .x = left_x, .y = grid_y + r.y, .w = side_w, .h = r.h };
            time[i] = .{ .x = right_x, .y = grid_y + r.y, .w = side_w, .h = r.h };
        }

        return .{
            .spread = sx,
            .compress = c,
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

// ── tests: his numbers, and the invariants the grid must never lose ──

test "laptop reference is 1.0" {
    try std.testing.expectApproxEqAbs(@as(f64, 1.0), widthGrowth(1920, 1080), 1e-9);
}

test "the 4K panel spreads 1.7x the laptop — Barticus's ruling" {
    try std.testing.expectApproxEqAbs(@as(f64, 1.7), widthGrowth(3840, 2160), 1e-3);
}

test "HEIGHT NEVER PERCENTAGE-SCALES between panels" {
    const face1080 = Rect{ .x = 760, .y = 640, .w = 400, .h = 300 };
    const face2160 = Rect{ .x = 1520, .y = 1280, .w = 400, .h = 300 };
    const g1 = Grid.layout(1920, 1080, face1080, widthGrowth(1920, 1080), 1.0);
    const g2 = Grid.layout(3840, 2160, face2160, widthGrowth(3840, 2160), 1.0);

    // The exact thing he said looks odd: a taller panel must NOT make the rows taller.
    try std.testing.expectApproxEqAbs(g1.h, g2.h, 1e-9);
    for (0..ROWS) |i| {
        try std.testing.expectApproxEqAbs(g1.weather[i].h, g2.weather[i].h, 1e-9);
        try std.testing.expectApproxEqAbs(g1.rows[i].baseline, g2.rows[i].baseline, 1e-9);
    }
}

test "WIDTH DOES SPREAD: the extra panel goes into the columns and the gap" {
    const face1080 = Rect{ .x = 760, .y = 640, .w = 400, .h = 300 };
    const face2160 = Rect{ .x = 1720, .y = 1280, .w = 400, .h = 300 };
    const g1 = Grid.layout(1920, 1080, face1080, widthGrowth(1920, 1080), 1.0);
    const g2 = Grid.layout(3840, 2160, face2160, widthGrowth(3840, 2160), 1.0);

    // The gap either side of the face spreads by the ruled 1.7.
    const gap1 = face1080.x - (g1.weather[0].x + g1.weather[0].w);
    const gap2 = face2160.x - (g2.weather[0].x + g2.weather[0].w);
    try std.testing.expectApproxEqAbs(1.7, gap2 / gap1, 1e-2);

    // And the columns themselves stretch — that is the part that is allowed to grow.
    try std.testing.expect(g2.weather[0].w > g1.weather[0].w * 1.5);

    // Never into the face, on either side.
    try std.testing.expect(g2.weather[0].x + g2.weather[0].w <= face2160.x + 1e-9);
    try std.testing.expect(g2.time[0].x >= face2160.x + face2160.w - 1e-9);
}

test "the basis is the SHORT edge: aspect ratio never inflates the spread" {
    // Ultrawide 3440x1440 and 16:9 2560x1440 share the 1440 edge -> identical spread.
    try std.testing.expectApproxEqAbs(widthGrowth(3440, 1440), widthGrowth(2560, 1440), 1e-12);
    // Portrait 1080x1920 is the laptop's 1080 edge -> identical spread.
    try std.testing.expectApproxEqAbs(widthGrowth(1080, 1920), widthGrowth(1920, 1080), 1e-12);
    // 4K portrait is not allowed to blow past the ceiling.
    try std.testing.expect(widthGrowth(2160, 3840) <= MAX_W);
}

test "spread is sublinear and monotonic" {
    var prev: f64 = 0.0;
    var e: f64 = 600.0;
    while (e <= 4320.0) : (e += 60.0) {
        const s = widthGrowthEdge(e);
        try std.testing.expect(s >= prev - 1e-12);
        prev = s;
    }
    const s1440 = widthGrowthEdge(1440.0);
    try std.testing.expect(s1440 > 1.0 and s1440 < 1.7);
}

test "rows are level on both columns and never overlap" {
    const face = Rect{ .x = 760, .y = 640, .w = 400, .h = 300 };
    const g = Grid.layout(1920, 1080, face, widthGrowth(1920, 1080), 1.0);
    for (0..ROWS) |i| {
        try std.testing.expectApproxEqAbs(g.weather[i].y, g.time[i].y, 1e-9);
        try std.testing.expectApproxEqAbs(g.weather[i].h, g.time[i].h, 1e-9);
        try std.testing.expectApproxEqAbs(g.weather[i].w, g.time[i].w, 1e-9);
    }
    for (1..ROWS) |i| {
        try std.testing.expect(g.weather[i].y >= g.weather[i - 1].y + g.weather[i - 1].h);
    }
}

test "a cramped host (bobPI slot) compresses uniformly, never rearranges" {
    const slot_h = 96.0;
    const c = fitToSlot(slot_h);
    try std.testing.expect(c < 1.0);
    try std.testing.expect(gridHeight() * c <= slot_h + 1e-9);

    const face = Rect{ .x = 200, .y = 120, .w = 240, .h = 160 };
    const g = Grid.layout(600, 400, face, 1.0, c);
    for (0..ROWS) |i| {
        try std.testing.expectApproxEqAbs(g.weather[i].h, g.time[i].h, 1e-9);
        // The row table itself is the same shape, only scaled.
        try std.testing.expectApproxEqAbs(g.rows[i].h, ROW_H[i] * c, 1e-9);
    }
}

test "breathing room: nothing touches an edge, tall or short panel" {
    const face = Rect{ .x = 700, .y = 200, .w = 520, .h = 300 };
    const g = Grid.layout(1920, 1080, face, widthGrowth(1920, 1080), 1.0);
    try std.testing.expect(g.weather[0].x >= EDGE_MARGIN_X - 1e-9);
    try std.testing.expect(g.time[0].x + g.time[0].w <= 1920.0 - EDGE_MARGIN_X + 1e-9);
    try std.testing.expect(g.y >= EDGE_MARGIN_Y - 1e-9);

    // A panel barely taller than the grid: still inside, still level, nothing clipped.
    const tight = Grid.layout(1000, 260, Rect{ .x = 380, .y = 60, .w = 200, .h = 140 }, 1.0, 1.0);
    try std.testing.expect(tight.y >= EDGE_MARGIN_Y - 1e-9);
    try std.testing.expect(tight.y + tight.h <= 260.0 - EDGE_MARGIN_Y + 1e-6);
}

// ── the yield: full → face shrinks → silence. Never "shoved in there". ──

test "stage 1: from 1080p up the face keeps its own size" {
    const p1080 = plan(1920, 1080, Rect{ .x = 760, .y = 640, .w = 400, .h = 300 }, 0);
    try std.testing.expectEqual(Visible.full, p1080.visible);
    try std.testing.expectApproxEqAbs(@as(f64, 1.0), p1080.face_scale, 1e-9);
    try std.testing.expect(p1080.shown());

    const p4k = plan(3840, 2160, Rect{ .x = 1720, .y = 1280, .w = 400, .h = 300 }, 0);
    try std.testing.expectEqual(Visible.full, p4k.visible);
    try std.testing.expectApproxEqAbs(@as(f64, 0.0), p4k.face_scale - 1.0, 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 1.7), p4k.grid.?.spread, 1e-3);
}

test "stage 2: a big face on a small panel gives way — the FACE shrinks first" {
    // 1280x720 with a 940-wide face cannot leave both columns 140 px.
    const face = Rect{ .x = 170, .y = 220, .w = 940, .h = 300 };
    const p = plan(1280, 720, face, 0);
    try std.testing.expectEqual(Visible.face_shrunk, p.visible);
    try std.testing.expect(p.face_scale < 1.0 and p.face_scale >= FACE_MIN);
    try std.testing.expect(p.shown());
    // The columns still get their legibility floor, and the face kept its centre.
    const g = p.grid.?;
    try std.testing.expect(g.weather[0].w >= MIN_COL_W - 1e-9);
    try std.testing.expectApproxEqAbs(face.x + face.w * 0.5, p.face.x + p.face.w * 0.5, 1e-9);
    // The kwidgets' own type did NOT shrink to buy the room.
    try std.testing.expectApproxEqAbs(@as(f64, 1.0), g.compress, 1e-9);
}

test "stage 3: when the face cannot buy room, the pair does not exist" {
    // Museum equipment: below the short-edge floor, no attempt at all.
    const small = plan(800, 600, Rect{ .x = 200, .y = 150, .w = 400, .h = 300 }, 0);
    try std.testing.expectEqual(Visible.hidden_below_floor, small.visible);
    try std.testing.expect(!small.shown());

    // A face so wide that even FACE_MIN cannot buy the floor: 720x720, face 680.
    const giant = plan(720, 720, Rect{ .x = 20, .y = 200, .w = 680, .h = 300 }, 0);
    try std.testing.expectEqual(Visible.hidden_no_room, giant.visible);
    try std.testing.expect(!giant.shown());
}

test "no half-drawn state: a hidden plan carries no grid at all" {
    inline for ([_]struct { w: f64, h: f64, fw: f64 }{
        .{ .w = 800, .h = 600, .fw = 400 },
        .{ .w = 640, .h = 480, .fw = 300 },
        .{ .w = 1024, .h = 720, .fw = 1000 },
    }) |c| {
        const face = Rect{ .x = (c.w - c.fw) * 0.5, .y = 200, .w = c.fw, .h = 300 };
        const p = plan(c.w, c.h, face, 0);
        if (!p.shown()) try std.testing.expect(p.grid == null);
        // And whenever it IS shown, both columns are legible and level.
        if (p.grid) |g| {
            try std.testing.expect(g.weather[0].w >= MIN_COL_W - 1e-9);
            for (0..ROWS) |i| try std.testing.expectApproxEqAbs(g.weather[i].y, g.time[i].y, 1e-9);
        }
    }
}

// ── the type floor: Granny sized, or silent. No 10 px anywhere, ever. ──

test "no size-10 anywhere: the pair's smallest type is at least MIN_TYPE on every panel" {
    const panels = [_][2]f64{
        .{ 1280, 720 },  .{ 1366, 768 },  .{ 1920, 1080 }, .{ 2560, 1440 },
        .{ 3440, 1440 }, .{ 3840, 2160 }, .{ 1080, 1920 }, .{ 5120, 1440 },
    };
    for (panels) |p| {
        const w = p[0];
        const h = p[1];
        const face = Rect{ .x = (w - h * 0.37) * 0.5, .y = h * 0.42, .w = h * 0.37, .h = h * 0.28 };
        const plan_ = plan(w, h, face, 0);
        if (plan_.grid) |g| {
            const t = typeLadder(g.rows);
            try std.testing.expect(t.smallest() >= MIN_TYPE - 1e-9);
        }
    }
}

test "a host slot too tight for Granny type gets no pair, never a shrunken one" {
    const face = Rect{ .x = 860, .y = 900, .w = 200, .h = 160 };

    // ~93 logical px of slot is the threshold: rowHeight * 0.55 * compress must stay >= 17.
    const need = gridHeight() * minCompress();
    try std.testing.expectApproxEqAbs(@as(f64, 92.7), need, 0.5);

    const ok = plan(1920, 1080, face, need + 2.0);
    try std.testing.expect(ok.shown());
    try std.testing.expect(typeLadder(ok.grid.?.rows).smallest() >= MIN_TYPE - 1e-9);

    const too_tight = plan(1920, 1080, face, need - 12.0);
    try std.testing.expect(!too_tight.shown());
    try std.testing.expectEqual(Visible.hidden_type_floor, too_tight.visible);

    // Sweep: for EVERY slot, the pair is either absent or Granny sized. Never 10 px.
    var slot: f64 = 40.0;
    while (slot <= 140.0) : (slot += 1.0) {
        const p = plan(1920, 1080, face, slot);
        if (p.grid) |g| try std.testing.expect(typeLadder(g.rows).smallest() >= MIN_TYPE - 1e-9);
        if (slot < need - 1.0) try std.testing.expect(!p.shown());
    }
}

test "the ladder: numbers bigger than the dim line, the anchor biggest, all inside their row" {
    const face = Rect{ .x = 760, .y = 640, .w = 400, .h = 300 };
    const g = plan(1920, 1080, face, 0).grid.?;
    const t = typeLadder(g.rows);
    try std.testing.expect(t.anchor > t.numbers);
    try std.testing.expect(t.numbers > t.dim);
    try std.testing.expect(t.glyph < g.rows[0].h);
    try std.testing.expect(t.anchor <= g.rows[1].h);
}

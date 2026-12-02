// SPDX-License-Identifier: GPL-3.0-or-later
// Bob's eyes — vendored from kbrain/src/ui/Renderer.zig:184 (the top of the bobPI
// app, the face Barticus already knows).
//
// Two whispy almond outlines. Blink closes on the butterfly phase — one slow turn
// per 60 seconds, a narrow window at the sine crest. Gaze drifts on slower sines,
// thinking narrows the eyes, typing drops the gaze.
//
// VENDORED, never a shared lib. Same rule as bobs_dot.zig: the caller passes its
// own cairo namespace, so this file has ZERO cross-repo coupling and one copy per
// app. The constants below are NOT ours to improve — they match kbrain to the
// pixel so the two faces agree until docket #55 (overlay Bob) replaces one with
// the other.
//
// FIRST DELIBERATE DIVERGENCE (2026-11-28, Barticus): EYE_SHRINK (the pair 10%
// smaller) and the NOSE. Both are the PILL's face, by his word. kbrain DOES have
// a nose — Renderer.zig:65, the L-stroke this file now carries as
// drawNoseBobPi — so the divergence is the SHAPE of the stroke, not its
// existence: the pill wears a softer curve (rise 4.5, drop 15, alpha 0.62), the
// home face wears bobPI's L (drop 44, foot 24, alpha 0.95). Do not "resync" this
// file to kbrain and quietly delete either one; docket #55 unifies the faces and
// records the hand-off in docs/law/assistant-eyes.md.

const std = @import("std");

/// One frame of the face's expression, derived from the butterfly phase.
/// Everything the eye needs is a pure function of (phase, thinking, typing) —
/// no stored animation state, so the eyes cannot drift, and cannot die across a
/// suspend: the phase is recomputed from the clock every time.
pub const Pose = struct {
    /// Vertical openness: 1.0 open, ~0.15 at the blink crest, 0.55 thinking.
    open: f64,
    /// Pupil offset in unscaled px (gaze drift).
    gaze_x: f64,
    gaze_y: f64,

    pub fn eql(a: Pose, b: Pose, eps: f64) bool {
        return @abs(a.open - b.open) < eps and
            @abs(a.gaze_x - b.gaze_x) < eps and
            @abs(a.gaze_y - b.gaze_y) < eps;
    }
};

/// The blink window. One lid-close per 60s turn, brief, at the crest of the sine.
/// Kept as a named constant because the tick predicate needs to know when a
/// frame is worth re-rendering without recomputing the pose twice.
pub const BLINK_CREST: f64 = 0.985;
pub const THINK_SQUINT: f64 = 0.55;
pub const TYPING_GAZE_DROP: f64 = 3.0;

/// What the eyes are ON. The gaze is never decorative: it always answers the
/// question "what is Bob attending to right now". One enum, five honest answers.
///   attend — you arrived / the AI pill is focused: up and still, on you
///   listen — nothing happening: slow wander (the kbrain idle)
///   read   — text is printing: follow it left to right, sweep back at the wrap
///   think  — retrieving: gaze up and away, eyes narrowed
///   speak  — answering: straight at you, wide open
pub const Activity = enum { attend, listen, read, think, speak };

/// The furthest the pupil may wander from the eye's centre before it touches the
/// lid: eye_w/2 - pupil_r = 45 - 12 = 33; 24 leaves a calm margin so the pupil
/// never looks about to escape.
pub const GAZE_X_MAX: f64 = 24.0;
/// Reading bias: slightly down, the way you look at a line of text.
pub const READ_GAZE_DOWN: f64 = 3.5;

/// Lid geometry, in unscaled px — the numbers the pupil must stay inside.
pub const EYE_W: f64 = 90.0;
pub const EYE_H: f64 = 52.0;
pub const PUPIL_R: f64 = 12.0;

/// THE FACE IS A LITTLE SMALLER (Barticus, 2026-11-28: "make the eyes a little
/// smaller than they are now, ATM they are a little too big"). The pair was
/// drawing into its whole fit box and read as too big in the band. 0.90 draws the
/// same face 10% inside the box — PAIR_W/PAIR_H stay the LAYOUT footprint (the
/// fit's guard), so the reserved space and the clipping bound are unchanged, and
/// the constants above keep their pupil-inside-lid meaning.
pub const EYE_SHRINK: f64 = 0.90;

/// THE NOSE ("where is your nose???" — Barticus, 2026-11-28). One soft stroke
/// under the midline between the eyes, same gold at lower alpha so it reads as
/// secondary: a nose is drawn, not stared with. Unscaled px, multiplied by
/// EYE_SHRINK*scale like everything else. It does not blink.
pub const NOSE_RISE: f64 = 4.5;
pub const NOSE_DROP: f64 = 15.0;
pub const NOSE_HOOK: f64 = 7.0;
pub const NOSE_ALPHA: f64 = 0.62;
/// Where the gaze goes while thinking: up and away, but inside a squinted lid.
pub const THINK_GAZE_X: f64 = -10.0;
pub const THINK_GAZE_Y: f64 = -2.0;

comptime {
    // THE PUPIL MAY NOT ESCAPE THE LID. Both were violated once already (the 2.2x
    // kbrain exaggerator pushed it out sideways; a -9 thinking gaze pushed it out
    // through the top of a squint). Cheaper to refuse the build than to spot it
    // on a television from the couch.
    const lid_x = EYE_W * 0.5 - PUPIL_R; // 33
    const lid_y_think = EYE_H * 0.5 * THINK_SQUINT - PUPIL_R; // 2.3
    if (@abs(GAZE_X_MAX) > lid_x) @compileError("gaze x escapes the lid");
    if (@abs(READ_GAZE_DOWN) > EYE_H * 0.5 - PUPIL_R) @compileError("read gaze escapes the lid");
    if (@abs(THINK_GAZE_X) > lid_x or @abs(THINK_GAZE_Y) > lid_y_think)
        @compileError("think gaze escapes the squinted lid");
}

/// Full width of the pair at scale 1.0: (2 * eye_sep) + eye_w. THE SIZING LAW —
/// a peek cell narrower than this clips the outer wing of each eye, and a peek
/// cell that clips an eye looks broken, not tight. (Until 2026-11-28 this bound
/// the face to a 270px cell; the peek cell is now the whole band under the bar,
/// so this is no longer the tight axis — PAIR_H usually is.)
pub const PAIR_W: f64 = 2.0 * 105.0 + 90.0;
/// Full height of the pair at scale 1.0 (the almond's ±EYE_H, plus the stroke).
/// The vertical twin of PAIR_W: the fit that sizes the face takes the smaller
/// of the two axes, so a wide short band cannot draw an eye taller than it.
pub const PAIR_H: f64 = 2.0 * EYE_H + 2.0;

/// The face's whole expression at one instant. Still a PURE function of its
/// inputs — the only thing added for gaze-following is an input, never stored
/// animation state, so the face cannot drift and cannot die across a suspend.
pub fn poseWith(phase: f64, activity: Activity, text_x: f64, typing: bool) Pose {
    const blink_wave = @sin(phase);
    const openness: f64 = if (blink_wave > BLINK_CREST) 0.15 else 1.0;
    const typing_drop: f64 = if (typing) TYPING_GAZE_DROP else 0.0;

    return switch (activity) {
        .attend => .{
            .open = openness,
            // Up and still, on you. A trace of the idle sine so it is alive, not frozen.
            .gaze_x = @sin(phase * 0.37) * 4.0,
            .gaze_y = -1.0 + typing_drop,
        },
        .listen => .{
            .open = openness,
            .gaze_x = @sin(phase * 0.37) * 8.0,
            .gaze_y = @cos(phase * 0.23) * 3.0 + typing_drop,
        },
        .read => .{
            .open = openness,
            // text_x is 0..1 across the line — the caller measures the printed
            // column and hands it over. Left of the line, left of the eye.
            .gaze_x = (@max(0.0, @min(1.0, text_x)) * 2.0 - 1.0) * GAZE_X_MAX,
            .gaze_y = READ_GAZE_DOWN + typing_drop,
        },
        .think => .{
            .open = openness * THINK_SQUINT,
            // Up and away, but TIGHT: a squinted lid is only 28.6px tall, so a
            // big upward gaze would push the pupil through the lid. -2 keeps the
            // pupil inside a 0.55 squint (2 + 12 <= 14.3).
            .gaze_x = THINK_GAZE_X,
            .gaze_y = THINK_GAZE_Y + typing_drop,
        },
        .speak => .{
            .open = openness,
            .gaze_x = 0.0,
            .gaze_y = typing_drop,
        },
    };
}

pub fn pose(phase: f64, thinking: bool, typing: bool) Pose {
    return poseWith(phase, if (thinking) .think else .listen, 0.0, typing);
}

/// Draw the pair at (cx, cy). `scale` multiplies every geometric constant so the
/// same face serves a 280px pill peek and a full-screen overlay.
pub fn drawEyes(
    comptime c: type,
    cr: *c.cairo_t,
    cx: f64,
    cy: f64,
    gold: [4]f64,
    phase: f64,
    activity: Activity,
    text_x: f64,
    typing: bool,
    scale: f64,
) void {
    const p = poseWith(phase, activity, text_x, typing);
    const open_f = p.open;

    // EYE_SHRINK rides on the DRAW scale, never on the constants: the fit divides
    // by PAIR_W/PAIR_H, so shrinking the constants would draw the face BIGGER.
    const s: f64 = EYE_SHRINK * scale;
    const eye_sep: f64 = 105.0 * s;
    const eye_w: f64 = 90.0 * s;
    const eye_h: f64 = 52.0 * s * open_f;

    var side_i: usize = 0;
    while (side_i < 2) : (side_i += 1) {
        const side: f64 = if (side_i == 0) -1.0 else 1.0;
        const ex = cx + side * eye_sep;

        // Whispy almond outline (two arcs), squashed vertically by openness.
        c.cairo_save(cr);
        c.cairo_translate(cr, ex, cy);
        c.cairo_scale(cr, 1.0, @max(0.08, open_f));
        c.cairo_translate(cr, -ex, -cy);
        c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 0.85);
        c.cairo_set_line_width(cr, 2.0 * s);
        c.cairo_new_path(cr);
        c.cairo_move_to(cr, ex - eye_w * 0.5, cy);
        c.cairo_curve_to(cr, ex - eye_w * 0.25, cy - eye_h, ex + eye_w * 0.25, cy - eye_h, ex + eye_w * 0.5, cy);
        c.cairo_curve_to(cr, ex + eye_w * 0.25, cy + eye_h, ex - eye_w * 0.25, cy + eye_h, ex - eye_w * 0.5, cy);
        c.cairo_stroke(cr);
        c.cairo_restore(cr);

        // Pupil — p.gaze_* is already in final px (the multiplier lives in the
        // POSE, not here): kbrain's 2.2x exaggerator predates gaze-following and
        // would push the pupil 52.8px out of a lid that only allows 33.
        if (open_f > 0.3) {
            c.cairo_new_path(cr);
            c.cairo_arc(cr, ex + p.gaze_x * s, cy + p.gaze_y * s, 12.0 * s, 0, 2.0 * std.math.pi);
            c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 0.85 * open_f);
            c.cairo_fill(cr);
        }
    }

    // THE NOSE — one stroke in the gap between the eyes, under the midline, bowing
    // very slightly right before the hook left. Drawn outside the per-eye squash so
    // a blink cannot flatten it: a nose does not blink. Dimmer than the lids on
    // purpose, so the eyes still lead the face.
    c.cairo_save(cr);
    c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], NOSE_ALPHA);
    c.cairo_set_line_width(cr, 2.0 * s);
    c.cairo_new_path(cr);
    c.cairo_move_to(cr, cx + 1.5 * s, cy + NOSE_RISE * s);
    c.cairo_curve_to(cr, cx + 2.5 * s, cy + 9.0 * s, cx - 2.0 * s, cy + NOSE_DROP * s, cx - NOSE_HOOK * s, cy + NOSE_DROP * s);
    c.cairo_stroke(cr);
    c.cairo_restore(cr);
}

/// House cairo gold — #948e7b, the same value as PILL_GOLD in users_bar.zig and
/// the crumb colour in bobs_dot.zig. One gold, three files, on purpose.
pub const GOLD: [4]f64 = .{
    148.0 / 255.0,
    142.0 / 255.0,
    123.0 / 255.0,
    1.0,
};

/// ── THE BOBPI REFERENCE ───────────────────────────────────────────────────────
/// kbrain's face, VERBATIM: `Renderer.zig:184 drawEyes` for the pair (no
/// EYE_SHRINK — the shape Barticus calls "the only perfect shaped one",
/// 2026-12-02) and `Renderer.zig:65` for the NOSE — the L-stroke under the eye
/// line, same weight as the rings, that twitches rarely on the butterfly clock.
/// The pill's face above stays diverged on purpose (it wears the shrink and its
/// own softer nose, the ones he asked for THERE); anything that must look like
/// bobPI — the HOME face — calls this at BOBPI_W/BOBPI_FACE_H.
///
/// The face's footprint is the EYES plus the nose's overhang, not the eyes
/// alone: the nose starts 44 px under the eye centre and its foot reaches 69,
/// while the lower lid ends at 53. A fit that reserves only PAIR_H clips it.
pub const PI_NOSE_DROP: f64 = 44.0;
pub const PI_NOSE_LEN: f64 = 18.0;
pub const PI_NOSE_CURL_DOWN: f64 = 24.0;
pub const PI_NOSE_CURL_RIGHT: f64 = 9.0;
pub const PI_NOSE_CURL_UP: f64 = 20.0;
pub const PI_NOSE_ALPHA: f64 = 0.95;
pub const PI_NOSE_LW: f64 = 2.2;
/// Ink extents relative to the eye centre, at fit scale 1.0.
pub const PI_FACE_TOP: f64 = -53.0;
pub const PI_FACE_BOTTOM: f64 = 69.0;
pub const BOBPI_W: f64 = PAIR_W;
pub const BOBPI_FACE_H: f64 = PI_FACE_BOTTOM - PI_FACE_TOP;
/// Where the eye centre sits inside the face's footprint.
pub const BOBPI_EYE_FROM_TOP: f64 = -PI_FACE_TOP;

/// THE REFERENCE SCALE — px for px with the bobPI app. Barticus, boot 34:
/// "that is the only nice one ... match the face in the BobPi app px for px ...
/// if it needs to be bigger we do that after we get it correct first". 1.0 draws
/// the pair at the app's own 105 / 90 / 52 with the L-stroke nose at +44.
pub const BOBPI_SCALE: f64 = 1.0;

/// bobPI's face, CENTRED in a box of w × h device px, never larger than
/// `max_scale` and never clipped: in a cell too small for the footprint it
/// YIELDS (the shrink is a guard, the 1.0 is the design). The box every caller
/// seats is the footprint — BOBPI_W × BOBPI_FACE_H at BOBPI_SCALE — so "px for
/// px" is a property of the rect, not of a per-caller fit that drifts. Returns
/// the scale actually used, so a measure and a paint cannot disagree.
pub fn drawFaceBobPiInBox(
    comptime c: type,
    cr: *c.cairo_t,
    w: f64,
    h: f64,
    gold: [4]f64,
    phase: f64,
    thinking: bool,
    typing: bool,
    max_scale: f64,
) f64 {
    const s = @max(0.05, @min(max_scale, @min(w / BOBPI_W, h / BOBPI_FACE_H)));
    const cx = w * 0.5;
    // The eye line sits BOBPI_EYE_FROM_TOP down from the footprint's top edge, and
    // the footprint is centred in the box — the same two axes, once.
    const cy = (h - BOBPI_FACE_H * s) * 0.5 + BOBPI_EYE_FROM_TOP * s;
    drawFaceBobPi(c, cr, cx, cy, gold, phase, thinking, typing, s);
    return s;
}

/// bobPI's nose, verbatim (Renderer.zig:65): down stroke, soft foot curling
/// right, round cap, gold at 0.95. `cy` is the EYE centre. Twitches rarely —
/// a narrow window of a slow sine — and the twitch moves it, never redraws it.
pub fn drawNoseBobPi(comptime c: type, cr: *c.cairo_t, cx: f64, cy: f64, gold: [4]f64, phase: f64, scale: f64) void {
    const nose_y = cy + PI_NOSE_DROP * scale;
    const tw = @sin(phase * 0.31);
    const wig: f64 = (if (tw > 0.97) @sin(phase * 40.0) * 2.5 else 0.0) * scale;
    c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], PI_NOSE_ALPHA);
    c.cairo_set_line_width(cr, PI_NOSE_LW * scale);
    c.cairo_set_line_cap(cr, c.CAIRO_LINE_CAP_ROUND);
    c.cairo_new_path(cr);
    c.cairo_move_to(cr, cx + wig, nose_y);
    c.cairo_line_to(cr, cx - 1.0 * scale + wig, nose_y + PI_NOSE_LEN * scale);
    c.cairo_curve_to(cr, cx - 1.5 * scale + wig, nose_y + PI_NOSE_CURL_DOWN * scale, cx + 5.0 * scale + wig, nose_y + PI_NOSE_CURL_DOWN * scale, cx + PI_NOSE_CURL_RIGHT * scale + wig, nose_y + PI_NOSE_CURL_UP * scale);
    c.cairo_stroke(cr);
}

pub fn drawFaceBobPi(
    comptime c: type,
    cr: *c.cairo_t,
    cx: f64,
    cy: f64,
    gold: [4]f64,
    phase: f64,
    thinking: bool,
    typing: bool,
    scale: f64,
) void {
    // kbrain's derivation, kept VERBATIM: the blink is a narrow window at the sine
    // crest of the 60 s phase; the drift is two slow sines; the 2.2x lives HERE, at
    // the pupil, exactly as bobPI draws it — not in a pose struct.
    const blink_wave = @sin(phase);
    const openness: f64 = if (blink_wave > BLINK_CREST) 0.15 else 1.0;
    const think_squint: f64 = if (thinking) THINK_SQUINT else 1.0;
    const open_f = openness * think_squint;
    const gx = @sin(phase * 0.37) * 4.0;
    const gy: f64 = @cos(phase * 0.23) * 1.5 + (if (typing) @as(f64, 3.0) else @as(f64, 0.0));

    const eye_sep: f64 = 105.0 * scale;
    const eye_w: f64 = 90.0 * scale;
    const eye_h: f64 = 52.0 * scale * open_f;

    var side_i: usize = 0;
    while (side_i < 2) : (side_i += 1) {
        const side: f64 = if (side_i == 0) -1.0 else 1.0;
        const ex = cx + side * eye_sep;

        c.cairo_save(cr);
        c.cairo_translate(cr, ex, cy);
        c.cairo_scale(cr, 1.0, @max(0.08, open_f));
        c.cairo_translate(cr, -ex, -cy);
        c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 0.85);
        c.cairo_set_line_width(cr, 2.0 * scale);
        c.cairo_new_path(cr);
        c.cairo_move_to(cr, ex - eye_w * 0.5, cy);
        c.cairo_curve_to(cr, ex - eye_w * 0.25, cy - eye_h, ex + eye_w * 0.25, cy - eye_h, ex + eye_w * 0.5, cy);
        c.cairo_curve_to(cr, ex + eye_w * 0.25, cy + eye_h, ex - eye_w * 0.25, cy + eye_h, ex - eye_w * 0.5, cy);
        c.cairo_stroke(cr);
        c.cairo_restore(cr);

        if (open_f > 0.3) {
            c.cairo_new_path(cr);
            c.cairo_arc(cr, ex + gx * 2.2 * scale, cy + gy * 2.2 * scale, 12.0 * scale, 0, 2.0 * std.math.pi);
            c.cairo_set_source_rgba(cr, gold[0], gold[1], gold[2], 0.85 * open_f);
            c.cairo_fill(cr);
        }
    }

    // bobPI draws the nose right after the pair, outside the per-eye squash: a
    // nose cannot blink.
    drawNoseBobPi(c, cr, cx, cy, gold, phase, scale);
}

// ── Standalone render harness (house pattern: static PNG beats a VM reboot) ──
// Renders a strip of phases onto one dark surface and counts lit pixels per
// cell, so the geometry is checked by NUMBERS as well as by eye.
pub fn renderTestStrip(comptime c: type, path: [*:0]const u8) !void {
    const cells = 6;
    // Cell must be wider than PAIR_W*scale or the eyes bleed into the neighbour
    // and the strip reads as "one eye, a stray line" — a harness lie, not a
    // drawing fault. 340 = 300 pair + 20 margin each side.
    const cell_w: c_int = 340;
    const cell_h: c_int = 220;
    const w = cell_w * cells;
    const h = cell_h;

    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, w, h) orelse return error.OutOfMemory;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return error.CairoSurface;
    }
    defer c.cairo_surface_destroy(surface);
    const cr = c.cairo_create(surface) orelse return error.CairoContext;
    defer c.cairo_destroy(cr);

    // Backdrop: the house track fill, so the gold reads exactly as it will on the bar.
    c.cairo_set_source_rgb(cr, 10.0 / 255.0, 10.0 / 255.0, 10.0 / 255.0);
    c.cairo_paint(cr);

    // Phases chosen to hit every branch: rest, mid-drift, blink crest, trough,
    // and a thinking frame (squint) so the difference is visible side by side.
    const phases = [cells]f64{ 0.0, 0.9, 1.7, std.math.pi * 0.5, std.math.pi * 1.5, 3.4 };
    const thinking = [cells]bool{ false, false, false, false, false, true };

    var counts = [cells]usize{ 0, 0, 0, 0, 0, 0 };
    var i: usize = 0;
    while (i < cells) : (i += 1) {
        const cx = @as(f64, @floatFromInt(@as(c_int, @intCast(i)) * cell_w)) + @as(f64, cell_w) * 0.5;
        const cy = @as(f64, cell_h) * 0.5;
        drawEyes(c, cr, cx, cy, GOLD, phases[i], if (thinking[i]) .think else .listen, 0.0, false, 1.0);
    }

    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
    const stride = c.cairo_image_surface_get_stride(surface);
    // Count gold-ish pixels per cell (ARGB32 little-endian: B,G,R,A in memory).
    i = 0;
    while (i < cells) : (i += 1) {
        const x0: usize = i * @as(usize, @intCast(cell_w));
        const x1 = x0 + @as(usize, @intCast(cell_w));
        var y: usize = 0;
        while (y < @as(usize, @intCast(h))) : (y += 1) {
            const row = data + y * @as(usize, @intCast(stride));
            var x = x0;
            while (x < x1) : (x += 1) {
                const px = row + x * 4;
                if (px[0] > 40 or px[1] > 40 or px[2] > 40) counts[i] += 1;
            }
        }
    }

    std.debug.print("eyes test strip: {d} cells @ {d}x{d}\n", .{ cells, cell_w, cell_h });
    for (counts, 0..) |n, k| {
        std.debug.print("  cell {d}  phase {d:.2}  thinking={}  lit px {d}\n", .{ k, phases[k], thinking[k], n });
    }
    const blink = counts[3];
    const rest = counts[0];
    const squint = counts[5];
    std.debug.print("  blink crest {d} < rest {d} ? {}\n", .{ blink, rest, blink < rest });
    std.debug.print("  thinking {d} < rest {d} ? {}\n", .{ squint, rest, squint < rest });

    if (c.cairo_surface_write_to_png(surface, path) != c.CAIRO_STATUS_SUCCESS) return error.PngWrite;
    std.debug.print("  wrote {s}\n", .{path});

    if (!(blink < rest)) return error.BlinkNotClosed;
    if (!(squint < rest)) return error.SquintNotVisible;
}

/// Gaze sweep strip — Barticus's idea, made measurable. Six frames of `.read`
/// with the printed column advancing 0 -> 1. The PUPIL CENTROID must march left
/// to right, strictly, or the eyes are not following the text and the whole
/// idea is decoration. Counted from the rendered pixels, not from the maths.
pub fn renderGazeStrip(comptime c: type, path: [*:0]const u8) !void {
    const cells = 6;
    const cell_w: c_int = 340;
    const cell_h: c_int = 200;
    const w = cell_w * cells;
    const h = cell_h;

    const surface = c.cairo_image_surface_create(c.CAIRO_FORMAT_ARGB32, w, h) orelse return error.OutOfMemory;
    if (c.cairo_surface_status(surface) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(surface);
        return error.CairoSurface;
    }
    defer c.cairo_surface_destroy(surface);
    const cr = c.cairo_create(surface) orelse return error.CairoContext;
    defer c.cairo_destroy(cr);

    c.cairo_set_source_rgb(cr, 10.0 / 255.0, 10.0 / 255.0, 10.0 / 255.0);
    c.cairo_paint(cr);

    var i: usize = 0;
    while (i < cells) : (i += 1) {
        const cx = @as(f64, @floatFromInt(@as(c_int, @intCast(i)) * cell_w)) + @as(f64, cell_w) * 0.5;
        const cy = @as(f64, cell_h) * 0.5;
        const text_x = @as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(cells - 1));
        // phase 0.9: well away from the blink window, so every cell is an open
        // frame and the centroid measures gaze alone.
        drawEyes(c, cr, cx, cy, GOLD, 0.9, .read, text_x, false, 1.0);
    }

    c.cairo_surface_flush(surface);
    const data = c.cairo_image_surface_get_data(surface) orelse return error.NoData;
    const stride = c.cairo_image_surface_get_stride(surface);

    std.debug.print("gaze sweep strip: {d} cells, text_x 0 -> 1\n", .{cells});
    var prev: ?f64 = null;
    i = 0;
    while (i < cells) : (i += 1) {
        const x0: usize = i * @as(usize, @intCast(cell_w));
        const x1 = x0 + @as(usize, @intCast(cell_w));
        var sum: f64 = 0;
        var n: usize = 0;
        var y: usize = 0;
        while (y < @as(usize, @intCast(h))) : (y += 1) {
            const row = data + y * @as(usize, @intCast(stride));
            var x = x0;
            while (x < x1) : (x += 1) {
                const px = row + x * 4;
                if (px[0] > 40 or px[1] > 40 or px[2] > 40) {
                    sum += @as(f64, @floatFromInt(x - x0));
                    n += 1;
                }
            }
        }
        if (n == 0) return error.EmptyCell;
        const centroid = sum / @as(f64, @floatFromInt(n));
        if (prev) |pv| {
            if (!(centroid > pv)) {
                std.debug.print("  cell {d} centroid {d:.1} did NOT advance past {d:.1}\n", .{ i, centroid, pv });
                return error.GazeNotFollowing;
            }
        }
        std.debug.print("  cell {d}  text_x {d:.1}  lit px {d}  centroid {d:.1}\n", .{ i, @as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(cells - 1)), n, centroid });
        prev = centroid;
    }

    if (c.cairo_surface_write_to_png(surface, path) != c.CAIRO_STATUS_SUCCESS) return error.PngWrite;
    std.debug.print("  wrote {s}\n", .{path});
}

comptime {
    // Force analysis of the un-wired render path: Zig type-checks a struct's
    // decls lazily, so a typo inside drawEyes would otherwise surface at the
    // first runtime frame instead of at build time.
    _ = pose;
}

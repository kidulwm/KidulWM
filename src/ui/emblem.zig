// SPDX-License-Identifier: GPL-3.0-or-later
//! THE KIDUL MARK — the master emblem, as DATA.
//!
//! landing.md has said since the 2026-11-26 lock: "ART IS DATA, NOT CODE: the mark
//! is a data asset ... the mark's own ART ships as data later — a placeholder
//! symbol carries the slot first." It shipped 2026-12-02: Barticus's master file,
//! `Kidul Master Emblem — True Inverted Kite, Pointed Base.png` (off the MISO_EFI
//! dongle, kidulStuff/), copied into the repo verbatim as `emblem-master.png` and
//! downscaled to the working `emblem.png`.
//!
//! THEME-IMMUNE (landing.md Q.E): the mark is a constant brand asset, painted in
//! its own colours — never re-derived from the theme, never tinted, never outlined
//! in gold "to match". That is why there is no tint parameter here. If a surface
//! wants the mark, it gets the mark.
//!
//! THE PIN (docs/law/mark.md §3): the art is FROZEN — emerald (Kidul's favourite
//! colour), the inverted kite, the keyhole cut, no text. It changes only when THE
//! LOGO changes, which means a new master, a regenerated working copy, and this
//! constant re-pinned in the same commit that says so. The harnesses hash the
//! embedded bytes against PINNED_SHA256 and fail with error.MarkDrifted if they
//! move, so "never change" is enforced by the build rather than by memory.
//!
//! Two placements only (landing.md RE-CUT v3, "the mark is IDENTITY-ONLY"):
//!   KidulHome  — the CFC'd hero, above the status sections (tray_slide.paintCard).
//!   usersBar   — the little one above Bob's face (users_bar.renderCard).
//!
//! Decoded ONCE, through cairo's own PNG stream reader: the bytes are embedded in
//! the binary, so there is no file to copy, no path to drift on the drive, no new
//! dependency, and no per-frame allocation. Painting is one cairo_paint.
const std = @import("std");
const c = @import("dm").c;

/// The working art (1024x1024, RGBA, emerald blade + the keyhole cut as negative
/// space). The 2048 master sits beside it in assets/kidul/ as the source of truth.
const png_bytes = @embedFile("assets/kidul/emblem.png").*;

/// THE PIN — docs/law/mark.md §3. The embedded art's sha256. A change here is a
/// NEW LOGO: new master, regenerated working copy, this constant updated, and the
/// ruling quoted in the commit. The harnesses check the bytes against it.
pub const PINNED_SHA256 = "d7a6cd2b641fa3d20c1c9214859150d49791be919fe818522df9ee8acad3be7a";

/// The embedded bytes, for the pin check (nothing else needs them).
pub const bytes: []const u8 = png_bytes[0..];

var g_surface: ?*c.cairo_surface_t = null;
var g_tried: bool = false;

const Stream = struct {
    data: []const u8,
    off: usize = 0,
};

fn readCb(closure: ?*anyopaque, buf: [*c]u8, len: c_uint) callconv(.c) c.cairo_status_t {
    const s: *Stream = @ptrCast(@alignCast(closure orelse return c.CAIRO_STATUS_READ_ERROR));
    const want: usize = @intCast(len);
    const have = s.data.len - s.off;
    const n = @min(want, have);
    if (n == 0) return c.CAIRO_STATUS_READ_ERROR;
    @memcpy(buf[0..n], s.data[s.off..][0..n]);
    s.off += n;
    return c.CAIRO_STATUS_SUCCESS;
}

/// The decoded mark surface, or null if the art ever fails to decode. Lazy and
/// idempotent — the first paint pays the decode (a few ms, once per process).
pub fn surface() ?*c.cairo_surface_t {
    if (g_surface != null) return g_surface;
    if (g_tried) return null;
    g_tried = true;

    var st = Stream{ .data = png_bytes[0..] };
    const s = c.cairo_image_surface_create_from_png_stream(readCb, &st);
    if (s == null) return null;
    if (c.cairo_surface_status(s) != c.CAIRO_STATUS_SUCCESS) {
        c.cairo_surface_destroy(s);
        return null;
    }
    const w = c.cairo_image_surface_get_width(s);
    const h = c.cairo_image_surface_get_height(s);
    if (w <= 0 or h <= 0) {
        c.cairo_surface_destroy(s);
        return null;
    }
    g_surface = s;
    return g_surface;
}

/// Width of the mark when it is drawn `height` tall. The art is square, so this
/// is the identity — but it exists so a caller never hard-codes the aspect and
/// still reads as "the mark's own proportions".
pub fn widthForHeight(height: f64) f64 {
    return height * aspect();
}

/// The art's width:height. Read from the decoded surface (1.0 for the master).
pub fn aspect() f64 {
    const s = surface() orelse return 1.0;
    const w_f: f64 = @floatFromInt(c.cairo_image_surface_get_width(s));
    const h_f: f64 = @floatFromInt(c.cairo_image_surface_get_height(s));
    return if (h_f > 0) w_f / h_f else 1.0;
}

/// Paint the mark CFC'd: centred on (cx, cy), exactly `height` pixels tall.
/// No tint, no alpha knob — the mark's own ink (landing.md Q.E, theme-immunity).
pub fn paint(cr: *c.cairo_t, cx: f64, cy: f64, height: f64) bool {
    const s = surface() orelse return false;
    const w_f: f64 = @floatFromInt(c.cairo_image_surface_get_width(s));
    const h_f: f64 = @floatFromInt(c.cairo_image_surface_get_height(s));
    if (h_f <= 0) return false;
    const k = height / h_f;
    const dw = w_f * k;

    c.cairo_save(cr);
    c.cairo_translate(cr, cx - dw * 0.5, cy - height * 0.5);
    c.cairo_scale(cr, k, k);
    c.cairo_set_source_surface(cr, s, 0, 0);
    // The art is premultiplied by cairo's own reader, so OVER composites the
    // keyhole cut (alpha 0) as a true hole and the soft edges as soft edges.
    c.cairo_set_operator(cr, c.CAIRO_OPERATOR_OVER);
    c.cairo_paint(cr);
    c.cairo_restore(cr);
    return true;
}

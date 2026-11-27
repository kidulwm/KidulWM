//! STAGE GATE — screen sovereignty, made mechanical (docs/law/app-node.md §1).
//!
//! One question, asked by every door that could touch a playing video:
//! "is the stage the user is acting on the SAME stage that owns the video?"
//! If not, the action must be a complete no-op for that video. Pure on purpose:
//! the truth table is the law, and it is cheaper to test than to argue about.

const std = @import("std");

/// Returns true when a deck-mutating action on `stage` may retire the video.
/// `owner` is the output that owns the fullscreen video (null = nothing playing).
pub fn retireApplies(video_fullscreen: bool, owner: ?usize, stage: ?usize) bool {
    if (!video_fullscreen) return false;
    const o = owner orelse return false;
    const s = stage orelse return false;
    return o == s;
}

test "nothing playing — no retire, ever" {
    try std.testing.expect(!retireApplies(false, null, null));
    try std.testing.expect(!retireApplies(false, 1, 1));
}

test "action on the owner stage retires" {
    try std.testing.expect(retireApplies(true, 1, 1));
    try std.testing.expect(retireApplies(true, 2, 2));
}

test "action on ANOTHER screen never touches the video (the 2026-11-27 bug)" {
    try std.testing.expect(!retireApplies(true, 1, 2));
    try std.testing.expect(!retireApplies(true, 2, 1));
}

test "unknown stage / unknown owner is a no-op, never a guess" {
    try std.testing.expect(!retireApplies(true, null, 1));
    try std.testing.expect(!retireApplies(true, 1, null));
    try std.testing.expect(!retireApplies(true, null, null));
}

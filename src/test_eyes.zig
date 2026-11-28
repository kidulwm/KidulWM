// SPDX-License-Identifier: GPL-3.0-or-later
// Standalone harness for src/ui/eyes.zig — renders the phase strip to a PNG and
// asserts the blink and squint actually change the picture. House pattern.
const c = @import("dm").c;
const eyes = @import("ui/eyes.zig");

pub fn main() !void {
    try eyes.renderTestStrip(c, "/tmp/eyes_test.png");
    try eyes.renderGazeStrip(c, "/tmp/eyes_gaze.png");
}

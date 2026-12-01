# PEEKS — retired 2026-12-01

The per-output edge bands (TASKCARD-3) are gone from the tree. Kept here because
the house rule is archive, never delete: this is the last compiled state, and
`git log --follow` on it is the history of the chrome's edges.

WHY THEY WENT. Barticus, boot 24 (2026-12-01 22:0x), after the pair above the bar
finally drew: "the only thing in the peeks ATM is Time/beacon on the right & the
logo on the bottom left & now the new Time beacon are working fine 'the peeks
could go'". Then, on the EXIT dot-matrix: "exit dot matrix is not needed anymore
'we are going to put you balls instead'" — Barry's balls own slide signage and
the walk.

WHERE THE PIECES WENT:

- clock column (beacon strip, 24h time, 3-line date)  -> src/ui/kwidget_clock.zig
- weather column (moon, temp, min/max, glyph)         -> src/ui/kwidget_weather.zig
                                                         + src/ui/weather.zig
                                                         + src/util/moon.zig
- live network status (the beacon's producer)         -> src/ui/home_widgets.zig
- EXIT dot-matrix, slide counts, click-to-walk router  -> retired with the band;
                                                         NOT re-homed (the balls
                                                         will own them)
- KSD logo surface (assets/ksd_logo_mask.png)          -> retired with the band
- gauge / drives pills                                 -> retired with the band
                                                         (their painters are
                                                         still in
                                                         src/ui/gauge.zig and
                                                         src/ui/drives.zig,
                                                         unrendered)

The teardown ORDER rule they taught us survives in server.deinit: outputs are torn
down BEFORE overlay_tree, because their scene children would otherwise touch freed
wlroots state.

# EDGE FURNITURE — retired 2026-12-01

The per-output edge bands (TASKCARD-3) and the gauge family are gone from the
tree. Kept here because the house rule is archive, never delete: this is the last
compiled state, and `git log --follow` on it is the history of the chrome's edges.

## Why they went

Barticus, boot 24 (2026-12-01 22:0x), after the pair above the bar finally drew:
"the only thing in the peeks ATM is Time/beacon on the right & the logo on the
bottom left & now the new Time beacon are working fine 'the peeks could go'".
Then, on the EXIT dot-matrix: "exit dot matrix is not needed anymore 'we are going
to put you balls instead'" — Barry's balls own slide signage and the walk.

The gauges were already invisible by then (nothing painted them any more) and he
called the find "great news for the minimalist in me ... cut the fat". A painter
with no reader is the same remnant as a band with no reader.

## WHERE THE PIECES WENT

- clock column (beacon strip, 24h time, 3-line date)  -> src/ui/kwidget_clock.zig
- weather column (moon, temp, min/max, glyph)         -> src/ui/kwidget_weather.zig
                                                         + src/ui/weather.zig
                                                         + src/util/moon.zig
- live network status (the beacon's producer)         -> src/ui/home_widgets.zig
- EXIT dot-matrix, slide counts, click-to-walk router  -> retired here; NOT
                                                         re-homed (the balls will
                                                         own them)
- KSD logo surface (assets/ksd_logo_mask.png)          -> retired here
- gauge pill painter                                  -> retired here (gauge.zig)
- drives pill painter                                 -> retired here (drives.zig)
- gauge data / config readers                         -> retired here (core/)
- gauge wave strip assets (PNGs + 30-odd SVGs)         -> retired here
                                                         (gauge-assets/)
- both harnesses                                      -> retired here (test_peek.zig,
                                                         test_gauge.zig)

## THE ONE RESERVED WANT (do not lose this)

Barticus 2026-12-01: the gauges are gone from everything EXCEPT a possible future
"wall hanging 'server' that has a glass front" — one niche box where a live
instrument panel behind glass is the point. That is the ONLY sanctioned home for
them. If it is ever built, resurrect gauge.zig + core/gauge_data.zig +
core/gauge_config.zig from here (they compile against the same cairo/dm modules),
and do not re-introduce them anywhere else: no desktop, no panel, no bar, no peek
band, no HUD.

A future session reading this should treat "bring back the gauges" without the
words "wall panel" or "glass front server" as a misunderstanding, and ask.

## Standing rule they taught us

Teardown ORDER survives in server.deinit: outputs are torn down BEFORE
overlay_tree, because their scene children would otherwise touch freed wlroots
state (first found in the peek era).

# BREATH LAW — one timing for everything that is alive

LOCKED 2026-12-02. Barticus: "the moons timing needs to slow down a bit *a bit quick for Granny*
she may call it flashing color BUT what we want is *Breathing color*" … "the balls are our subtle
indicators … not in your face … on the edges of screen as a subtle indicator that there is
something to go to if you want to".

## The number

    PERIOD   3600 ms  — one full in-and-out. A resting human breath is ~12-17 a minute; this is 17.
                        The old 2400 was 25 a minute, which reads as FLASHING at four metres and as
                        anxiety at one. Within 4 m of a TV, 3.6 s is the slowest that still reads as
                        deliberate rather than dead.
    CURVE    cosine, 0..1: alpha = floor + (1-floor) * (0.5 - 0.5*cos(2*pi*phase))
             The ends linger and the middle moves — a breath, not a fade.
    FLOOR    alpha bottom, PER SURFACE, and never 0. A thing that disappears is a status change,
             and a status change must mean something. Current floors:
                 moon's warning rim (weather, producer late)  0.55  — it is a WARNING; it must be
                                                                      seen from the sofa
                 download ball + its failed ring (browser)     0.35  — it is an INDICATOR; it must be
                                                                      findable, not looked at
    CADENCE  66 ms steps (15 fps) or finer. The step must be ≤ PERIOD/40 or the ramp shows as a
             stutter (150 ms was 16 steps a cycle and Barticus called it "a bit stuttery").
    SOURCE   DERIVED from the MONOTONIC clock every frame, never accumulated. A dropped frame, a
             repaint or a suspend must not desync or speed it up, and a harness must be able to
             render any phase from a timestamp alone.

## Who breathes

  · the moon's warning rim — weather column, only while the producer is late, and it STOPS
    (stands steady) after `loader_max_ms` so a standing warning is a steady rim, not a forever-strobe
  · the download ball — browser, while a transfer runs
  · the download ball's warning ring — browser, transfer failed (identical timing, one number)

ktty's cursor is the ANCESTOR, not a member: its rule is the same ("opacity is faded, not toggled")
but its period is its own, because a cursor is read at 60 cm and these are read at 3-4 m.

## What breathing MEANS

  motion    = alive / not-yet-settled
  stillness = settled, done, or standing-warning

A breathing thing is a SIGNAL, never an alarm. It says "something here if you want it" from the edge
of the screen, and it must never compete with the thing the user is looking at. COLOUR carries
severity; the BREATH only carries "still happening". That division is why the burnt orange can be so
quiet and still say everything.

  Too fast and it is flashing (Granny's word). Too dim and it is missed. The two dials are the
  period and the floor; when they conflict, the PERIOD wins.

## Cross-repo

KidulWM and the browser cannot share a symbol, so they share the NUMBER and this file. Copy 3600,
cite `docs/law/breath.md`, and if it is ever tuned, tune it here FIRST — the moon and the download
ring breathing at different rates would read as two different machines.

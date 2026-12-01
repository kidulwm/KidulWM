# LAW — notifications are a top marquee, not a peek

LOCKED 2026-11-11 (Barticus: "notifications marquee across the top ... just so
granny can see every word cleanly", "gsi").

Amends the peek rework direction (2026-11-11): the peeks were going to carry
notifications on the right side. Wrong container. This law retires that and
moves notifications to a top marquee.

## The sentence

A notification is a message Granny must be able to READ, not an icon to
notice. It renders as a marquee across the TOP of the screen — full-width,
uninterrupted, every word cleanly legible from the lounge. The narrow side
peek is the wrong shape for prose; it turns a sentence into a cramped,
truncated sliver.

## The law

1. NOTIFICATIONS = TOP MARQUEE. A notification scrolls as a marquee across
   the top edge of the screen, full width, at a size Granny can read. It is
   text-first, never an icon-first badge trapped in a peek.

2. THE PEEK DOES NOT CARRY PROSE. The side peeks are for glyphs, gauges and
   one-line status — never a multi-word notification. A notification that
   can't be read in full is a notification that failed.

3. CFC-PENDING IS THE CATCH-UP, NOT THE DEFAULT. When a notification is
   pending/undelivered, it may be CFC'd (centred, focus attention) rather
   than marquee'd — but the marquee is the everyday read path. Both forms
   must be legible from the lounge.

4. CHROME LAW STANDS. The marquee is chrome: it retreats with the rest of
   the chrome during fullscreen/attention (fullscreen.md), and it must not
   steal input from the focused slide (INPUT LAW — arrows/Enter belong to
   the app, not the marquee).

## Open after lock

- Exact marquee motion/behaviour (speed, pause-on-hover, queue-of-many) is a
  later visual cut, not this law. The locked fact is the TOP marquee surface
  and the "every word cleanly legible" bar.
- The PC-top-pill-bar question (whether notifications share it) is still
  unthought — this law covers the TV surface only; PC is a separate ruling
  when Barticus gets there.

## AMENDMENT 2026-12-01 — BOTTOM, AND BROADCAST GRAMMAR (Barticus present)

Supersedes §1 (top) and amends §4 (chrome retreat). The 2026-11-11 top edge
was chosen to get notifications OUT of the side peek, not because the top was
the right edge. Granny's own grammar says bottom: "should be just like a real
TV ... info marquees from right to left across the bottom of the screen ...
like a 'Breaking News' on a broadcast". Three reasons the bottom is better,
beyond the convention:

  - The TOP edge is already taken — pill bar, usersBar, deck title. A top
    marquee fights chrome; a bottom one rides the CURTAIN band (the cinema
    black bar already owns that edge), so the ticker reuses a plane the glass
    already has instead of inventing a second one.
  - A broadcast ticker reads as system/news, not as app content. That is
    exactly the distinction a notification must make.
  - The eye goes to the bottom edge for "the channel is telling me something".

AMENDED §1 — NOTIFICATIONS = BOTTOM MARQUEE. Right to left, full width, at a
size Granny reads from the lounge, on the curtain band, with a hairline accent
border and NO coloured text background (theme.md palette stands).

AMENDED §4 — CHROME RETREAT, BY MEDIUM. The marquee still retreats with chrome
in general, but a SYSTEM notification may cross over LIVE TV (a broadcast
interrupts a broadcast) and NEVER over a FILM (a cinema does not interrupt).
Music leaves the screen free, so it is always allowed there. This is the same
three-medium split as fullscreen.md §3: TV = broadcast, film = cinema,
music = background.

NEW §5 — ANNOUNCE, NEVER ASK. A marquee can only announce; it has no focus and
steals no input (INPUT LAW). Anything that needs a DECISION must also exist as
a stationary item somewhere the user can walk to (CFC-pending already exists
for this). A notice that scrolls past and cannot be acted on is a notice that
failed.

NEW §6 — MOTION IS A SETTING, NOT A FACT. Per class: marquee / static line for
N seconds / off. Speed is a constant px/s (so long text is not a blur), a
short dwell at entry, and a minimum dwell on screen. Not every eye wants
motion.

NEW §7 — ONE BUS, ONE RENDERER. Notifications are chrome and belong to the
compositor; apps PUBLISH events, they do not draw tickers. Every event also
lands in the braille line (and an optional chime) — the marquee is the sighted
face of one bus, never a second channel (blind-usable stands).

NEW §8 — THREE CLASSES, THREE RIGHTS. system (updates, security, power,
errors) / household (messages) / artist (promos, tagged, only for artists the
household owns — docket 86 — and never ahead of a system notice and never over
content). A promiscuous artist feed is an advertisement; this law is why ours
is not.

Geometry, queue discipline and the boot pass are docket 87 — the locked facts
here are: BOTTOM, curtain band, right-to-left, announce-not-ask, motion is a
setting, one bus with braille parity, three classes.

## What stays / what dies

- STAYS: the peek rework direction itself (widgets grow, move to screensaver/
  games/server) — this law only relocates notifications OUT of the peek.
- DIES: "right peek = notifications" — the icon-in-peek idea, retired.

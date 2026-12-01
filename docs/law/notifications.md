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

NEW §9 — THE AUDIENCE IS ENFORCED AT THE GLASS. Every notice carries an
AUDIENCE (house / this user). The renderer refuses a notice whose audience is
not the seat it is drawing — a personal notice can never appear in the public
user's home even if something upstream is broken. This is ENFORCEMENT, not
convention ("defence by architecture"): the public seat is where most TV and
film time is spent, so it must be structurally incapable of showing an email
subject, a phone message or a name. The HOUSE audience (power, network,
updates, and above all life-safety) is visible in every seat.

NEW §10 — LIFE-SAFETY CROSSES EVERYTHING. A critical, house-audience notice
(smoke, fire, intrusion, power) crosses every surface, film included, because
it is not a notification — the alarm is the house talking. Nothing else earns
that right; the crossing rights for the other three priorities are docket 87
(proposed: HIGH crosses live TV and the home but never a film; NORMAL and LOW
stay in the home/ticker lane). Note for the implementer: notifications.zig's
`critical` comment says "pauses the stream" — that is the FILM model and must
never be applied to a live rail, which drops and re-tunes (fullscreen.md §3).

NEW §11 — AN ALARM IS NOT A NOTICE; IT TAKES THE ONE SLOT. ksound is one
thing at a time ("one player, one truth", play-handoff.md): whoever holds the
slot has the sound. A house ALARM (smoke, fire, intrusion) is the only thing
allowed to TAKE that slot, and it does it the way the system already plays
anything else — preempt, speak, then HAND BACK to what was there before. That
hand-back half is the contract this law exists to make explicit: music resumes
where it was; a film resumes from its pause; a live rail is never touched (no
verb, it keeps decoding, the sound simply comes back to it); a video in a
browser resumes like a film. NOTICES NEVER TAKE THE SOUND. A failed update is
not a house alarm; `critical` in the enum is a notice priority, never a siren.
An alarm announces on four channels at once — screen flash, banner, its own
sound, braille line — from one event. Flash is capped at 3 Hz and can be
switched off while the sound and banner stay (a safety feature must not make
anybody ill). While the alarm holds the slot the remote belongs to it: ENTER
dismisses and returns normal viewing — a visible takeover may own a key; a
clock may never.

NEW §12 — ENTER IS THE PANIC BUTTON, AND THE CLAIM IS A TOUCH, NOT A CLOCK.
Barticus: "the middle button — the first thing everyone touches to orientate the
hand with the controller ... grab the remote, tap the button ... even if you
have never touched a remote before". So Enter keeps the job, and there must
never be a moment when Enter is not the way back to normal. The swap is made
flawless by three rules, not by a timer:

  - TAKEOVER (alarm): Enter is UNCONDITIONAL. The compositor consumes it before
    any seat sees it. Never timed, never shadowed, never app-optional.
  - TICKER: Enter claims the notice only while it is the FIRST input event since
    the ticker appeared, and only while the hint ("ENTER = open") is on the
    glass. Any other key or pointer event revokes the claim on the spot — that
    input is proof the person is driving the app, not reading the notice.
  - THE HINT IS THE CONTRACT: the binding is live exactly while the hint is
    visible, so state and behaviour can never disagree, and the hand-over back
    to the app is a thing the user can see.
  - THE WRONG ACTION IS CHEAP: opening a notice is an OVERLAY, and closing it
    restores the exact prior focus. The worst collision costs one Back — never a
    lost place, a lost film or a lost song. Flawless means rare AND reversible.

Selection requires navigation, so a person about to select a card presses an
arrow first, which revokes the claim before they can select — that is why the
claim is safe for the key everyone taps blind.

Geometry, queue discipline and the boot pass are docket 87 — the locked facts
here are: BOTTOM, curtain band, right-to-left, announce-not-ask, motion is a
setting, one bus with braille parity, three classes, the audience enforced at
the glass, life-safety crossing everything, the alarm taking the one slot and
handing it back, and ENTER as the panic button whose claim is a touch, not a
clock.

## What stays / what dies

- STAYS: the peek rework direction itself (widgets grow, move to screensaver/
  games/server) — this law only relocates notifications OUT of the peek.
- DIES: "right peek = notifications" — the icon-in-peek idea, retired.

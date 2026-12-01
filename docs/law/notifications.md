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
An alarm announces on four channels at once — edge-logo flash (§13), banner, its
own sound, braille line — from one event. Flash is capped at 3 Hz and can be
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

  - TAKEOVER (alarm): once ARMED (§13 — the edge logos flash), Enter is
    UNCONDITIONAL. The compositor consumes it before any seat sees it. Never
    timed, never shadowed, never app-optional — except in a seat that holds a
    job reading keys, which keeps its Enter (§14).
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

NEW §13 — ARMING: THE LOGOS FLASH, AND THEN THE TAKEOVER IS ON. Barticus: "it
will take the user a second or 2 to register what is happening ... anything
before the logo flashes gets entered & once the logos flash the takeover is on".
So a takeover has an ARMING moment, and it is visible:

  - ONSET (t=0): the sound starts, the banner is up, the braille line is
    writing. No input is claimed. THE BANNER IS THE FOREWARNING — "something is
    about to happen" — and it is what a person registers first.
  - REGISTRATION (1-2 s): input still passes through untouched. A press made by
    someone who has not yet understood what just happened goes where they aimed
    it.
  - ARMING: the two edge logos begin to pulse — "full takeover in place" — and
    from that frame the input claim of §12 is live, until dismissal and the
    hand-back of §11. Barticus: "the logos indicating the takeover help the user
    know 'if i push enter now' it will be for the takeover & not what they were
    working on". THE LOGOS ARE THE INPUT-TRUTH INDICATOR, not decoration: banner
    = what is happening, logos = who owns your keys now.
  - THE LOGOS MEAN ONE THING: THE KEYS ARE CLAIMED. Barticus: "they could also
    indicate 'if you want to check your email that just notified you' — the same
    semi takeover logo shows & the middle button takes you to your emails &
    that is the 2-3 second part ... the logo still represents a key takeover for
    a couple seconds ONLY while the logos are showing". So the mark is not
    reserved for emergencies; it is reserved for the CLAIM, and its INTENSITY
    carries the severity:
        no marks        the keys are yours. Enter does what the app does.
        QUIET marks     SEMI TAKEOVER — a notice with an action: the marks come
                        up thin and still, the hint reads what Enter will do
                        ("ENTER = open email"), and they drop after the claim
                        window or on any other input. Keys return; nothing else
                        changes.
        BOLD marks      FULL TAKEOVER — pulsing edge marks: the keys are the
                        alarm's until dismissal, and Enter stops it.
    One mark, one grammar, two volumes — which is what makes it teachable: "if
    the marks are up, the button is about the notice; if they are not, it is
    about what I was doing".
  - THE CLAIM IS OVER THE REMOTE, NOT OVER AN APP'S CONTROLS. Barticus: "is it
    a blanket take over 'probably' BUT if it is 'we stop X while XY is playing'
    then we may need to create the proper controls first?". Neither: the claim
    goes over the remote's KEYS, at the compositor, before the seat — so the app
    is never told the key existed, and the compositor never had to know what the
    app's control set was. Blanket over input, and therefore app-agnostic: it
    works on a player with perfect controls, on one with no controls at all, and
    on the ones still on the glass that do not display correctly. Nothing in
    this lane waits on the media controls being re-cut, and the control set must
    never be designed around today's wrong controls or the takeover inherits the
    mess. Scope v1: KEYS only; pointer and touch are untouched (they belong to
    whoever owns the surface).
  - THE MEDIA VERB IS THE OTHER HALF, AND IT IS PER-PLAYER. Pausing a film is not
    a key claim, it is a verb sent to a player, so it needs that player's control
    surface to exist — and that is exactly why the resume token is per-player
    machinery. A player with no working pause verb DEGRADES GRACEFULLY: it is
    treated like a rail that must not be paused — the alarm still takes the
    sound and draws, the picture keeps playing, and nothing breaks because
    nothing was assumed.
  - THE MARKS ARE THE CLOCK. This is why the claim may be time-boxed at all: the
    window is drawn on the glass instead of being implied, so state and binding
    are the same object and the hand-over back to the app is something the person
    watches happen. An invisible timer would still be forbidden.
  - THE MARKS HAVE A BRAILLE TWIN: the braille line carries the same claim state
    in words (a leading "open" / "stop" token), because a claim that can only be
    seen is not parity.
  - QUIET MARKS REQUIRE AN ACTION: they appear only when the notice has an
    `action_id` to go to. A notice with nowhere to go claims no key, shows no
    mark, and simply scrolls.
  - THE LOGOS ARM LAST AND RELEASE FIRST: banner in, then logos; on dismissal the
    logos stop BEFORE the banner clears and input returns, so the person sees
    that their keys are theirs again before the screen settles.
  - THE FLASH IS THE LOGOS, NOT THE SCREEN: two marks at the left and right
    edges pulsing is the arming signal AND the attention stroke in one. A
    whole-screen strobe is the most seizure-provoking thing we could do; edge
    marks are unmistakable and far safer. One flash budget for the entire
    takeover, never above 3 Hz — the logos count against it, so nothing else
    may stroke.
  - ON DISMISS: the logos stop, the banner clears, input returns, the resume
    token of §11 plays.

NEW §14 — A TAKEOVER NEVER TOUCHES A JOB. Barticus: "make sure we dont cut
someone off mid code push as that could corrupt things BUT that would be a
background task & they should NOT be effected by the takeover". The alarm claims
the SOUND, the GLASS and the BRAILLE — never a process. No signal, no stop, no
pause, no interrupt is ever delivered to anything that is not a media player
exercising §11's pause verb; a code push, a build, a backup, an upload, a copy
runs to completion in the background, deaf to the takeover. And ENTER IS NEVER
STOLEN FROM A SEAT IN TEXT ENTRY: where a seat holds a job that reads keys (a
terminal with a foreground command, a password field, a confirmation prompt),
the alarm still sounds and still draws, but Enter keeps going to the work and
the notice key dismisses. The tap-to-stop promise is kept everywhere the person
is watching; it is never paid for by corrupting what they were doing.

NEW §15 — AN ALARM EVENT IS AN ASSERTION, NEVER AN INFERENCE. Barticus: "the
alarm is really some time off ... i dont even know the frequency we need to be
listning on & is it the same signal in all contries? because an alarm that is not
'exact' is just a nightmare waiting to happen ... only if we can do it with 100%
certainty ... it needs to be done with the companies who supply the smoke alarms
to ensure we dont promise something that might fail — that is more dangerous than
not doing anything at all". So KSD does not listen. No acoustic detection, no
pattern matching, no heuristics on the life-safety path — not now and not as a
clever later. A missed alarm kills; a false one teaches a household to ignore the
next; and one decadal false positive discredits the only channel that matters.
There is no accuracy percentage at which this becomes acceptable, because the
failure mode is a death and the cost of waiting is nothing.

  - THE ALARM CLASS ACCEPTS ASSERTIONS ONLY: a paired device reporting the state
    it already decided (smoke detector, siren, an interlinked system), a person
    pressing the alarm key, or a certified partner integration. Something else is
    always the judge; we are the announcer.
  - WHY ACOUSTICS WILL NOT SAVE IT LATER EITHER: the patterns are not universal.
    EN 14604, UL 217, AS 3786 and GB 20517 are different standards; T-3 and T-4
    are different patterns; the dominant band differs (the ~3 kHz class against
    the 520 Hz low-frequency tone required in sleeping areas); and a growing share
    of detectors SPEAK — "Fire! Fire!" — so the "signal" is speech, which would
    put speech recognition on the life-safety path.
  - NO PLACEHOLDER ON THE GLASS: nothing ships that shows detection "coming soon",
    no greyed menu item, no listening indicator. An unwired sensor is a promise
    in the user's eyes.
  - NO ALWAYS-ON MICROPHONE. A microphone hot in the lounge to catch a
    once-a-decade event would be the only always-on sensor in the house and the
    perfect surveillance surface. That defers detection on its own, whatever the
    accuracy.
  - GATES BEFORE ANY DETECTION EXISTS — all four, none negotiable: the standard
    for every country we sell in; the tone and speech patterns written down per
    standard; a supply partnership that owns the claim; and a certification path
    so the promise is auditable. Until then, assertion only.

NEW §16 — THE WIRED ENTRY (decided in principle 2026-12-01; build postponed). Barticus,
future-me: "we hardwire the alarms into the krouter & that sends the signal to the
machines on a hardwired connection when it is activated ... with krouters job as the
Boss of connections & always on ... that can send a wake on lan to all the machines it
is a boss of ... that way no signal crossovers, just a hardwired trigger". This is the
shape 88B takes when it is built, and it is the best one available, because it replaces
inference with a CONTACT: the detector's own certified electronics make the decision, a
dry contact closes, and we READ THE CONTACT. Nothing on the life-safety path is
inferred by us, at any point.

  - READ THE RELAY, NEVER THE SOUNDER. Use the dry-contact / relay output of the detector,
    panel or interlink line. Never tap the sounder wiring: that is galvanic coupling into
    a certified device and voids its approval.
  - THE DETECTOR'S OWN SIREN REMAINS THE PRIMARY ALARM. KSD is an ADDITIONAL, richer
    announcer — a second voice, never the only one. We never claim to replace a certified
    detector, and no household ever depends on our speaker to be warned.
  - ONE TRIGGER, ONE FAN-OUT. The krouter is always on and already holds the roster, so the
    alarm requires no discovery at fire time: it iterates the machines it is boss of. No
    cloud, no internet, no acoustics, no crossovers.
  - A MAGIC PACKET IS A DOORBELL, NOT A LETTER. WoL carries no payload: machines already
    awake take the bus event immediately; a sleeping machine gets the packet, wakes, and
    pulls the event. WoL is best-effort by nature (S3-S5, firmware and NIC enabled, no
    ErP/EuP standby cut), so the alarm must never DEPEND on a wake — which is exactly why
    the detector's own siren is the primary.
  - LOCKED NOW, because it is cheap and prevents a wrong build: the krouter roster carries
    each machine's MAC and WoL capability, and the alarm event accepts a krouter assertion
    as a legitimate source.

Geometry, queue discipline and the boot pass are docket 87 — the locked facts
here are: BOTTOM, curtain band, right-to-left, announce-not-ask, motion is a
setting, one bus with braille parity, three classes, the audience enforced at
the glass, life-safety crossing everything, the alarm taking the one slot and
handing it back, ENTER as the panic button whose claim is a touch and not a
clock, ARMING by the edge logos, a takeover that never touches a job, the claim
going over the remote and never over an app's control set, and an alarm event
that must be an ASSERTION and never an inference — so no detector ships.

## What stays / what dies

- STAYS: the peek rework direction itself (widgets grow, move to screensaver/
  games/server) — this law only relocates notifications OUT of the peek.
- DIES: "right peek = notifications" — the icon-in-peek idea, retired.

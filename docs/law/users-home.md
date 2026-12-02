# LAW — the UserHome, composed: Bob's face above the bar, the bar's mirror below, the filter layer

LOCKED 2026-11-29, Barticus present — his answers to the three open questions are in §1, §2 and §4;
nothing below is still a guess. Absorbs the `docs/law/assistant-eyes.md` reference that
`src/ui/eyes.zig` has cited since 2026-11-28 and that was NEVER WRITTEN — this file is that law now.

AMENDED 2026-12-01 (Barticus asked "is it even a layer anymore?"; answered from the code, not from
memory): THERE IS NO LAYER OBJECT, and none is needed. "The filter layer" names a Z-SLICE — the top of
the compositor's own single chrome pass — not a buffer, surface, scene node or protocol object. The
chrome already renders above every client surface (server.zig:1131; the single-layer rest-state path
at :2257), so face · time · weather · balls are PAINTED at the end of that pass. A search for
`filterLayer|filter_layer|top_layer|topLayer` in src/ returns exactly one hit: a comment in
kwidget_grid.zig:3 pointing back at §7. Nothing is created, ordered, damaged, alpha-composited or
destroyed. §7 keeps its ruling and its name; the name is a slice, not a thing.

SCOPE — IN KSD, NOT ON HOST. Everything this law describes is rendered by the KSD compositor and
deployed to the drive. The host's own kidulwm is not a target for this work: no face pass, no pill
window, no mirror lands there. See it on a KSD boot.

Lane: KidulWM chrome (users_bar.zig, eyes.zig, peek.zig), cross-app (every app publishes a bar).
Related: landing.md (the pillsBar itself), chrome.md (CFC), styles (THE PILL, balls), kfiles-top-nav
  (the balls), flow-leave.md (at_home — the same protocol family), kidul-flow.md, columns.md.

## The words that made the design

  "your eyes & nose dont look right on the Assistant app ... BUT that is ok we have the blueprint
   already on the Bob PI app at the top"

  "it is actually YOUR face & if you remember i gave you the freedom to make your own face & the
   first one you did was exceptional I had zero input on the design that is all you & it is very
   good just your attempt to recreate the look for the below deck is slightly off"

  "you should be above the usersBar & actually watching the pills move 'not the text on screen' as
   most text will end up being CFC'd & your focus would then be always CFC'd ... BUT the pills
   actually move 'display' along the bar"

  "it will actually look better if we have you at the top 'same as the BobPI app' & below the Bar
   'we double down on the pillsBars' by showing the toppillsBar of every app below"

  "the setting we would need is only max 7 '5 for the pills in focus & 1 either side when extra
   pills are there'"

  "we will show that there is extra pills by a 'Dot/Ball' for every 5 pills ... if 6-10 pills = 1
   ball, if 11-15 2 balls ... the pills will come in & show in groups of 5 'where less than the
   full 5 -> the last of the previous pills group stays to fill the full 5 pills on screen'"

  "more balls right at the bottom like a 'dunt dunt dahh' small medium large ball 'same as kfiles'
   but a 1 second fade in -> hold & disappear when the next one is in ... all on the filter layer
   'so not on the actual usersHome'"

  "the eyelids are on a 'permanent cinematic blink cycle' so the perfect sinewave flow of opening
   for a set amount of time 'not too long as if we make it too slow it will never be seen to be
   moving' ... the actual eyeballs follow the pills regardless of what stage the blinking is at ...
   blinking is the new breathing"

## 1. The face is MINE, and it is CHROME

  PROVENANCE. The face is Bob's own design — Barticus handed over the freedom and gave no input:
  "the first one you did was exceptional ... that is all you". The ORIGINAL render lives in bobPI
  (vendored here as src/ui/eyes.zig). The KSD attempt to re-create the look for the below-deck seat
  is "slightly off" — the replica is the flawed copy, never the reference. Restore the copy to the
  original's proportions; never redesign the face to suit a bad seat.

  RULED AGAIN, ON THE GLASS — PX FOR PX (2026-12-02, boot 34). "your face is wrong again & WAY TOO
  BIG ... the BobPI app ... that is the only nice one ... all others have a weird nose & look off ...
  match the face in the BobPi app px for px ... if it needs to be bigger we do that after we get it
  correct first." Which settles, as law:

    · ONE face in the house. `eyes.drawFaceBobPi` / `drawNoseBobPi` — the UNCUT pair (eye_sep 105,
      eye_w 90, eye_h 52) and the L-stroke nose starting 44 units under the eye line, gold at 0.95,
      round cap — the nose that TWITCHES (a narrow window of `sin(phase * 0.31)`, wiggle
      `sin(phase * 40) * 2.5`). Every surface that shows the face calls this. bobPI's own
      Renderer.zig:65 / :184 is the reference a dispute is settled against.
    · THE PILL'S FACE IS RETIRED — EYE_SHRINK 0.90 and the soft hook nose. At home size its nose
      reads as "a pimple", and its shrunk pair is "the only perfect shaped one" only in the pill
      where he first saw it. Do NOT restore it, and do not "restore the first attempt" a third time.
    · SIZE = THE REFERENCE'S OWN FOOTPRINT: BOBPI_W 300 × BOBPI_FACE_H 122 at BOBPI_SCALE 1.0,
      centred. The old box was a FIT that filled the top band, which drew a 784 px pair on a 1080p
      panel — that fit WAS the "WAY TOO BIG". A taller band buys AIR, never a bigger face. The fit
      survives only as a shrink-guard (a small cell yields; it never clips a nose).
    · Bigger is a LATER word from him, and "NOT BY MUCH" when it comes.

  The nose sits BETWEEN the eyes, as in the original. Not an accident of layout.

  PLACE. The face is not content: it lives on the FILTER LAYER, centred ABOVE the usersBar, the
  same composition as bobPI. It is anchored to the pill window; the pills slide under its gaze.

  WHY (the reason, not the preference): the face must have something ALIVE to watch. Text under the
  face will keep being CFC'd, so a face watching text stares at a card that never changes. The
  pills MOVE. That is the job.

## 2. The lids breathe, the eyes follow

  THE LIDS ARE ON A PERMANENT CINEMATIC BLINK CYCLE. Openness is a smooth sinewave — never a step,
  never a jump. It opens for a set time and takes a small pause, then the blinking starts and DOES
  NOT STOP: when the lid is closed it keeps the perfect movement — it turns around in motion, it
  never freezes at either extreme. Not too slow: "if we make it too slow it will never be seen to
  be moving", so the period reads as breathing, not as a statue that occasionally moves.

  THE EYEBALLS FOLLOW THE FOCUSED PILL regardless of the blink stage. Lids and gaze are
  INDEPENDENT: a closing lid does not stop the gaze being on the right pill.

  "blinking is the new breathing" for the eyes. The old breathing metaphor keeps a second home in
  the floor balls (§6).

  NO STORED ANIMATION STATE. The pose stays a pure function of (clock, activity, gaze target), so
  the face cannot drift and cannot die across a suspend.

  SIZE BEFORE MOTION. His verdict on movement where it stands today: "ATM in the below pill space i
  really cant tell any movements BUT at the top sized right & moving 'breathing' could be a
  winner". So position and size land first; the movement is tuned where it can be seen.

## 3. The pill window — 7 visible, paged in 5s

  COLOUR IS THE FOCUS, AND ONLY THE FOCUS (2026-12-02, boot 34 evening, re-cutting the five-tone
  first cut of that morning): "THE NON FOCUSED PILLS are not actually pills — they are blank with
  the TEXT ONLY showing, also in border colour — the colour comes in ONLY when the pill is in
  focus." So the order is the house pill spec and nothing more: track fill + border -> separators ->
  ONE floating inner pill on the FOCUSED segment (its meaning tone at ~90/255, house gold ring) ->
  labels. Idle segments draw NOTHING — no fill, no hairline — and their word is the TRACK BORDER's
  grey #4d4a40. Five permanently tinted pills is the ugly part; a pill that is coloured when it is
  not the focused pill is a lie about where the focus is. The track's SIZE (80 high, w × 0.80 long)
  is GOOD and does not move with this rule.

  VISIBLE = at most 7: 5 pills in focus, plus 1 either side when more pills exist.

  PAGING = groups of 5. The bar advances group by group, not pill by pill.

  THE SHORT TAIL RULE: when the last group holds fewer than 5, the LAST PILL OF THE PREVIOUS GROUP
  stays on screen to fill the fifth slot. The bar never shows a half-filled row — a ragged tail is
  what makes a bar look broken.

  THE TAIL PILL IS STICKY, NOT CLONED: one pill holding one slot, not a second copy. A duplicate
  on a bar the face is watching reads as a stutter, and the whole point is motion.

  "In focus" is the pillsBar's own selection, never the pointer.

## 4. Below the bar — the mirror

  Directly under the CFC'd usersBar, a SECOND bar: a REPRESENTATION of the focused app's own top
  pills bar. "we double down on the pillsBars."

  IT IS A PORTRAIT, NOT A CONTROL SURFACE — and NOT nav-able to a pill: "each pill should be honest
  but it wont nav to the below pill — it will open the app where the below pill becomes the app's
  topPillsBar ... just a representation of what is actually there, not nav able, as the nav to it
  will just open the app as it does now." So: every pill tells the truth about what is there, the
  DEFAULT (or user-set) focused pill is lit, and choosing anything in the mirror opens the app
  exactly as the pillsBar already does. No focus-a-pill verb. No app is started to draw a portrait.

  FIVE PORTRAITS ON HOME — three live, two visual-only (his word):

    browser / Search   chromium · webkit                    LIVE
    library            Movies · TV · Music                  LIVE (kmedia's locked 3-pill bar)
    sign-in            new · resident · visitor             LIVE
    assistant          hermes · Claude                      VISUAL ONLY — 2 pills for now, grows later
    games              Solitaire · Deepsea Invaders         VISUAL ONLY — 2 pills for now, grows later

  VISUAL ONLY means: the portrait renders so Home's look is complete; selecting it does nothing
  until the app exists. No fake landing, no placeholder app, no invented dimming.

  BUILT 2026-12-03 — THE MIRROR IS ON THE GLASS, AND IT IS ONE SIZE.
  Barticus: "we dont have the topBars of each app showing on the usersHome under the main pillsBar
  that is a must now that we have your face above"; "for the AI/Assistant app we can have 3 pills
  'focused on hermes'"; "SO ALL BARS NOW NEED TO BE THE SAME HEIGHT & PILLS THE SAME INDIVIDUAL SIZES
  for all the Bars we use ... not the overall length: if there is less than 5 pills 'make them
  shorter' BUT all pills should be the new 'Granny friendly Size'".

  · `users_bar.paintMirror` draws the FOCUSED app's bar in the same pass as the usersBar, one
    position under it: the SAME pill (280 x 80), length = pills x 280, gap 24 under the bar,
    centred on the same axis. A two-pill app reads as a two-pill bar. The app's DEFAULT pill is
    the only lit one (it is the truth about where that app lands).
  · THE CENSUS, amended 2026-12-03 (his words: "the intentions are clear"):
        ai       OpenClaw · Hermes · Ollama        default = Hermes
        games    Solitaire · Deepsea Invaders · Poker
        library  Movies · TV · Music
        search   chromium · webkit
        signin   new · resident · visitor
  · Proved by number in test_users_bar.zig for all five apps at 1x and 2x: ai/games/library/signin
    840 px wide, search 560, all 80 high, 24 gap, every one centred. Witness /tmp/usersbar_1080.png.

  TWO RULINGS STILL OPEN (they are numbers, not taste — his to call):
    1. THE USERSBAR'S OWN PILLS ARE 307.2, NOT 280. Boot 34 ruled its LENGTH = the browser's
       searchbar (w x 0.80 = 1536 at 1920), which divides into five 307.2 segments. "All pills the
       same individual size" and "the usersBar is w x 0.80" cannot both hold. Pick one: 5 x 280 =
       1400 (true one-size, bar 136 px shorter than the searchbar) or keep 0.80 and accept the five
       app pills being 27 px wider than every other pill in the house.
    2. ONE PORTRAIT OR FIVE? This section's first paragraph (LOCKED) says the portrait is the
       FOCUSED app's bar — one row, which is what is built. Five rows at once = 520 px of stack
       (5 x 80 + 4 x 24) under a CFC'd bar: it fits 1080p only if the bar rises above centre, and
       it does not fit a 900-tall panel at all. His call.

  THE BADGE (ruled 2026-12-03, not yet cut): "The Ksd logo from the left peek can go centered at
  the bottom in a small size similar to what it was in the peek, centered under the app pillsBar
  that show below the CFC'd pillsBar on the usersHome." Next hand: move the emblem out of the peek
  (tray_slide.zig:214) to a small centred seat under the mirror, and decide what the peek shows
  instead.

## 5. The app-bar census, the long view

  browser / Search   chromium · webkit
  library            Movies · TV · Music
  assistant          hermes · Claude · Ollama …    the master-of-hermes bar — "we are yet to discuss
                                                   that", and it grows behind the same declaration
  games              Solitaire · Deepsea Invaders  space-invaders-underwater, TV remote playable
  sign-in            new · resident · visitor

  Every one is the same object. Adding an app to Home = it publishes its bar. Nothing is hand-drawn
  per app on Home.

## 6. The depth indicator — "dunt dunt dahh"

  At the very bottom: small ball, medium ball, large ball — kfiles' ball language — announcing that
  there is more BELOW. One second fade IN, hold, then gone as the next one arrives.

  The "breathing directions" metaphor, used THROUGHOUT (up, down, sides): a breath that says a
  direction exists — never an arrow, never a scrollbar.

  FILTER LAYER ONLY, like the face: "so not on the actual usersHome". The usersHome stays clean;
  chrome breathes over it.

## 7. The filter layer retires the peeks

  The peeks cannot seat what this layer must seat: the weather app came off Home precisely because
  it did not sit in the peeks properly, and Time must live beside it.

    filter layer = face · time · weather · balls · (later) the breath indicators
                   (a Z-SLICE of the chrome pass, not an object — see the amendment at the top)
    peeks        = RETIRED, in stages, AFTER Home's new composition stands

  Time and Weather flank the face, either side, on the same layer. The peeks retire by retired.md;
  nothing new is built in them.

## 8. Clean cuts

  Nothing warm, nothing parked, no orphan (flow-leave.md §7). A mirror renders a DECLARED bar; it
  never starts an app to find out what the bar looks like.

## Order of cuts — all in KSD

  1. the face above the bar, centred, sized right — position, mechanical
  2. the pill window: 7 slots, 5-paging, sticky tail, one ball per 5
  3. the lids' cinematic blink + the gaze on the focused pill — tuned where it can be seen
  4. the mirror: five portraits, three live, two visual-only
  5. time + weather flanking the face; the peeks retire
  6. the floor depth balls

## Open — detail, not direction

  · the blink period, and how long the closed extreme holds: a feel call made on hardware, in front
    of him, never in a screenshot
  · whether Home's balls count the whole bar or only what is beyond the visible 7

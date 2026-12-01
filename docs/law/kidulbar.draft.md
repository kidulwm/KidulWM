# LAW — the KidulBar: ONE atom for every setting, and the grammar that moves it

Status: DRAFT, awaiting freeze — Barticus rulings 2026-12-01.
law it must reconcile to: claim-carve.draft.md (the fill-bar, TV 50% default, "cancel-default, full
extra beat"), portable-homes.draft.md (percent-of-drive ceremony), picture-comfort.draft.md §2 (the
lamp dial — the first KidulBar), input-trust.md (remote + Planck, arrows only), kid.md (the settings
app, "settings / person"), users-home.md §7 (the pillsBar is NOT this: pills are apps, bars are
settings).

## 0. The words that made this design

  Barticus 2026-12-01: "a 'dynamic default' suggested by us 'reset by the user' so a simple 'focused
  pillsBar' where left = softer & right = brighter while on the 'lets call them KidulBars' as we
  have a whole range of them ... the same as we do with the 'drive % for a new setup' we >>> KidulBar
  it & all our settings can be 'just another KidulBar on the settings app' ... so down moves to the
  next subject in the settings & left/right changes the current settings & i think we may be able to
  'do ALL our setting in the same way'".

  Correction, same day, and it is the stronger version: "you forgot the 'hybrid searchBar in our
  Browser' that has the text input already & the switch between 'search & direct https' >>> SO
  include that into the KidulBars & we dont need to be stiff on what a KidulBar is 'its just what we
  come up with' that looks & works like a pillsBar, just some we hybrid if needed".

  And the name, 2026-12-01: "we dont mess with the KidulFlow >>> The bars are a part of it 'a big
  part' >>> & we dont do vertical Bars >>> so the movement between Bars is always up/down & to adjust
  is always left/right >>> & that is the KidulFlow KidulBar Style".

## 1. The atom

  A KidulBar is a row with FOUR facts and one shape:

    label     what it is, in Granny's words ("Screen brightness")
    value     what it is now, with its unit ("55%")
    seed      OUR SUGGESTION — where it starts for someone who has never touched it
    stops     the ladder it moves on (10..100 by 1; or .movies | .tv | .music; or on | off)

  One geometry: a label, a fill reflecting where the value sits between the ends, and the value
  spoken as text beside it. Same shape on every subject, every screen, every input device.

  THE ATOM IS NOT A CLOSED WIDGET. A KidulBar is "just what we come up with that looks & works like
  a pillsBar" — the family is defined by RESEMBLANCE plus the grammar (§2), not by a list we vote on.
  Each atom DECLARES its control, so the renderer knows what it is drawing:

    control  bar | list | action | text | hybrid        (open — a new member declares itself)

  THE ATOM IS NOT AN EXCUSE TO INVENT A SCREEN PER SETTING. A settings page is a TABLE of atoms,
  rendered by one renderer. Adding a control type is a decision with a name; adding bespoke drawing
  code to a page is the thing this law forbids.

## 2. The grammar — and it is four keys, forever

    up / down     move to the previous / next SUBJECT (the focused bar)
    left / right  move the focused bar's VALUE one stop
    enter         the bar's own verb (§3): drill into a list, fire an action, or reset to seed
    escape        back out one level

  That is the whole of it. No per-screen key maps, no modifier chords, no hidden gestures. The same
  four keys are what a clamshell remote has, what the Planck has, and what a braille line can
  report — which is the actual prize here: ONE grammar that works for a keyboard, a TV remote and a
  blind user, with no separate accessibility UI (§6).

## 2b. THE KIDULFLOW KIDULBAR STYLE — named, and horizontal

  This is the name, and it is law: THE KIDULFLOW KIDULBAR STYLE. The bars are not a widget beside the
  flow; they are a big part OF it. settings.md's KidulFlow (KidulHome -> down -> right -> down) is
  the same arrow language at a coarser grain, and the bars are that language at the finest grain.

    NO VERTICAL BARS. EVER. A bar is a horizontal strip: a label, a fill left-to-right, a value. A
    page is a COLUMN OF HORIZONTAL BARS. Up/down moves the column; it never rotates anything. If a
    future layout wants "more room", it gets a longer bar, a thinner row, or a second page — never a
    vertical slider. A vertical bar would need up/down to mean "value", and up/down already means
    "next subject"; the grammar survives because the bar never turns.

    up / down     between bars
    left / right  inside the focused bar — the value

  THE SEAM, RESOLVED (found while writing this, and it would have bitten otherwise): KidulFlow
  already uses left/right to move BETWEEN slides ("right to Sign In, down to enter", settings.md).
  Inside a settings page left/right adjusts. Both cannot be true for the same key at the same time.

  law: THE FOCUSED BAR OWNS LEFT/RIGHT WHILE IT HAS FOCUS. Exactly the claim logic of
       notifications.md §12 (a take-over is scoped to the focused surface, and it ends when focus
       does): on a page of bars, the arrows belong to the bar you are standing on, and you leave the
       page by escape or by walking off its end with up/down. A slide with no bars keeps today's
       behaviour, unchanged. Focus is the whole mechanism — no modes, no keymaps, no chords.

  Also settled here: the settings.md split already names "themes, brightness, presets" as Settings
  subjects (the user's transportable surface, 2026-11-16 LOCKED). The lamp dial of picture-comfort
  is therefore already seated in law — this style is how it is drawn and turned, not a new subject.

## 3. Everything is the atom, three times over — with one honest exception

    TOGGLE    a bar with two stops (on | off). Not a different control; just short.
    ACTION    a bar with one stop that FIRES on enter ("Rescan", "Eject", "Forget"). Pulling a bar
              that does not move is the gesture; no buttons.
    LIST      a PAGE OF BARS — one row per entry, up/down scrolling as usual, enter drills in,
              escape backs out. A list of 40 things is 40 bars, not a special control.
    TEXT      Passwords, SSIDs, a person's name. A bar cannot spell — a field with a keypad or
              keyboard, in the same row and the same pill geometry. No longer an "exception": it is
              a declared control (§1), which is all the exception ever needed to be.

    HYBRID    A bar that carries a second thing inside it — and we have already built one, so this
              is a MEMBER, not a loophole. PRECEDENT: kidul-browser's searchBar — a text field with
              the "search / direct https" switch living in it as end-segment pills, at 3 x 190px pill
              parity with the rest of the chrome (Renderer.zig:613). Text plus a two-state switch,
              one row, and it reads as a pill, not as a form.

              A hybrid must still be a KidulBar:
                - the same face — label, value/state, pill geometry, nothing bespoke;
                - the same spine — up/down still moves SUBJECT, left/right still moves the VALUE.
                  A hybrid may add ONE end-segment control or ONE enter verb. It may not hijack the
                  arrow meanings; that is the whole reason the grammar survives four devices;
                - declared in the table with its control type AND its commit policy (§5);
                - announces label + value to the flow layer like everyone else (§6).

  A page of KidulBars is also the settings app's whole layout (§8): scroll down through subjects,
  turn the one you are on, move on. That is Barticus's sentence, executed literally.

## 4. The seed, the value, and the reset

  THE SEED IS OURS. THE VALUE IS THEIRS. The seed is a suggested default — "a dynamic default
  suggested by us" — and it is not a limit, a mode or a policy.

  law: A USER'S VALUE IS ONLY EVER CHANGED BY THE USER. Our suggestion moves only by an explicit,
       versioned migration (a release note, not a silent drift), and a bar the user has already
       turned KEEPS THEIR NUMBER through it. Nothing is more corrosive than a "smart" default that
       quietly reasserts itself at the next boot.

  RESET: enter on a bar returns it to the seed. (A hybrid with no numeric value — a text field —
         has no seed to return to; it resets to empty, and that is the whole of its semantics.) One press. No dialog, no "are you sure" — the seed
  is always a safe place to stand. This is claim-carve's "cancel-default" made universal.

  Anything that GRANTS or EXTENDS keeps claim-carve's extra consent beat ("full extra beat"): a bar
  that hands out space, seats a person, or raises a limit confirms once more before it lands. The
  bar is not a licence to skip consent.

## 5. Commit: cheap settings are live, expensive ones settle

  A keypress is not a system event. The atom carries a commit policy, and the policy is the
  setting's, not the widget's:

    live      applied per press. Cheap and continuous — the lamp, volume-adjacent display values,
              anything where watching the value change IS the point.
    settle    applied after the keys stop (idle ~400ms). Expensive or disruptive — output mode,
              resolution, anything that tears down and rebuilds a pipeline. Scrubbing must not
              spawn thirty reconfigures.
    confirm   never applied from the bar alone; enter, then the consent beat.

  A setting that cannot say which of the three it is, is not ready to be a bar.

## 6. Blind, and quiet

  law: EVERY CHANGE EMITS label + value + unit TO THE FLOW LAYER (KidulFlow / braille), so the bar
       is usable without eyes. That is a value announcement, not a notification — picture-comfort
       §6's silence still holds: nothing is announced that the user did not just do.

  And because the bars are part of KidulFlow (§2b), this is not an announcement bolted onto a widget:
  THE BAR'S VALUE TEXT IS THE FLOW'S PAYLOAD. One string, drawn on the glass and spoken to the
  braille line, produced once by the same atom. No second description to drift out of sync.

  The bar's own face carries the same three facts, so a sighted remote user needs no toast either.

## 7. Names, kept apart

  KidulBar   a settings atom. Left/right changes a value. Settings app, provisioning ceremonies,
             dialogs that ask for one number.
  pillsBar   the app bar on the UserHome. Pills are APPS; they do not carry values.

  The style   THE KIDULFLOW KIDULBAR STYLE (§2b) — the name for the whole grammar: horizontal bars
              only, up/down between them, left/right inside the focused one.

  law: pills are apps, bars are settings. Never mix the words — the two would otherwise converge on
       "a row of things you move left and right", and the app bar would slowly become a settings
       page.

## 8. The precedent this promotes (do not reinvent it)

  The pattern is already house law, applied once, in the place that matters most:

    claim-carve C   "DEVICE CLASS (fill-bar default) ... TV -> 50% default ... Full stays one tap
                    away (+ the extra consent beat)" — LOCKED 2026-11-23
    portable-homes  "percent-of-drive, cancel-default, full extra beat" — the provision ceremony
    picture-comfort THE LAMP DIAL — 10..100, remembered, seed 55/75. The first KidulBar, already
                    specified before the pattern had a name.

  So this law does not add a second idea to the house. It gives the first one a name and makes it
  universal. "Less is best" is not a slogan here: this ADDS one name and REMOVES the need for every
  future bespoke settings screen.

  TWO HANDS, RECORDED (Barticus 2026-12-01: "it took 2 of us to create it"). Three corrections in
  one day, and each shrank the design: the picture-modes table was killed (passthrough), my "text is
  the one exception" was killed by the browser's own searchBar (controls are declared), and the last
  stiffness was killed by the flow itself (no vertical bars). The mistakes are written down on
  purpose: the reasoning has to outlive the code, or the next hand re-learns it the hard way.

## 9. The test

  A settings page is a DECLARATION, not code:

    a bar with no declared control, no label, no commit policy (and no seed unless its control is
    free text) fails the build
    a HYBRID passes the grammar test: up/down still changes subject, left/right still changes its
    value where it has one, and the renderer draws it with the shared pill geometry
    a value round-trips (set, restart, same number on the same subject)
    reset returns exactly to the seed, and only that bar moves
    a page renders entirely from its table — one drawing path for every subject
    a list of N entries renders as N bars and scrolls with up/down alone
    NO VERTICAL BAR exists anywhere in the tree — the renderer refuses a vertical fill
    the focused-bar claim: with a bar focused, left/right changes its value; with no bar focused,
    left/right moves between slides exactly as settings.md specifies

## 10. Open — detail, not direction

  - Sections and a jump: 30 bars need grouping and a way to leap; grouping is a heading row, not a
    new control.
  - Where the settings app lives (kid.md: "settings / person") and whether the lamp's dial is its
    first screen — likely, since it is already specified.
  - Multi-output subjects (the per-output comfort policy, picture-comfort §4) are lists of bars.
  - Text and hybrid rows must be REUSED, not re-drawn per app: the browser's searchBar is the
    reference implementation, and the settings app should call the same renderer rather than grow a
    second text row.

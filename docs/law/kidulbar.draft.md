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

## 1. The atom

  A KidulBar is a row with FOUR facts and one shape:

    label     what it is, in Granny's words ("Screen brightness")
    value     what it is now, with its unit ("55%")
    seed      OUR SUGGESTION — where it starts for someone who has never touched it
    stops     the ladder it moves on (10..100 by 1; or .movies | .tv | .music; or on | off)

  One geometry: a label, a fill reflecting where the value sits between the ends, and the value
  spoken as text beside it. Same shape on every subject, every screen, every input device.

  THE ATOM IS NOT A WIDGET TO INVENT PER SETTING. A settings page is a TABLE of atoms, rendered by
  one renderer. If a new setting needs new drawing code, the setting is wrong, not the bar.

## 2. The grammar — and it is four keys, forever

    up / down     move to the previous / next SUBJECT (the focused bar)
    left / right  move the focused bar's VALUE one stop
    enter         the bar's own verb (§3): drill into a list, fire an action, or reset to seed
    escape        back out one level

  That is the whole of it. No per-screen key maps, no modifier chords, no hidden gestures. The same
  four keys are what a clamshell remote has, what the Planck has, and what a braille line can
  report — which is the actual prize here: ONE grammar that works for a keyboard, a TV remote and a
  blind user, with no separate accessibility UI (§6).

## 3. Everything is the atom, three times over — with one honest exception

    TOGGLE    a bar with two stops (on | off). Not a different control; just short.
    ACTION    a bar with one stop that FIRES on enter ("Rescan", "Eject", "Forget"). Pulling a bar
              that does not move is the gesture; no buttons.
    LIST      a PAGE OF BARS — one row per entry, up/down scrolling as usual, enter drills in,
              escape backs out. A list of 40 things is 40 bars, not a special control.
    TEXT      THE ONE EXCEPTION. Passwords, SSIDs, names. A bar cannot spell. Text entry is a field
              with a keypad/keyboard, and pretending otherwise produces a bar that cycles 400 time
              zones or a password you cannot type. Flagged, not forced.

  A page of KidulBars is also the settings app's whole layout (§8): scroll down through subjects,
  turn the one you are on, move on. That is Barticus's sentence, executed literally.

## 4. The seed, the value, and the reset

  THE SEED IS OURS. THE VALUE IS THEIRS. The seed is a suggested default — "a dynamic default
  suggested by us" — and it is not a limit, a mode or a policy.

  law: A USER'S VALUE IS ONLY EVER CHANGED BY THE USER. Our suggestion moves only by an explicit,
       versioned migration (a release note, not a silent drift), and a bar the user has already
       turned KEEPS THEIR NUMBER through it. Nothing is more corrosive than a "smart" default that
       quietly reasserts itself at the next boot.

  RESET: enter on a bar returns it to the seed. One press. No dialog, no "are you sure" — the seed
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

  The bar's own face carries the same three facts, so a sighted remote user needs no toast either.

## 7. Names, kept apart

  KidulBar   a settings atom. Left/right changes a value. Settings app, provisioning ceremonies,
             dialogs that ask for one number.
  pillsBar   the app bar on the UserHome. Pills are APPS; they do not carry values.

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

## 9. The test

  A settings page is a DECLARATION, not code:

    a bar with no seed, no label or no commit policy fails the build
    a value round-trips (set, restart, same number on the same subject)
    reset returns exactly to the seed, and only that bar moves
    a page renders entirely from its table — one drawing path for every subject
    a list of N entries renders as N bars and scrolls with up/down alone

## 10. Open — detail, not direction

  - Sections and a jump: 30 bars need grouping and a way to leap; grouping is a heading row, not a
    new control.
  - Where the settings app lives (kid.md: "settings / person") and whether the lamp's dial is its
    first screen — likely, since it is already specified.
  - Multi-output subjects (the per-output comfort policy, picture-comfort §4) are lists of bars.
  - Text entry's exact field: the one place a different control is allowed, and it should be the
    only one.

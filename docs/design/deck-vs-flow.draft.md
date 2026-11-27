# DRAFT — KSD/SD vs KidulFlow: the fork that isn't a fork

Status: DRAFT, for Barticus's thinking. NO code. Nothing here overrides locked law; it
reconciles two locked laws that disagree and proposes which one the code should obey.
2026-11-27, GSI.

## What Barticus sensed

  "we have had to, until now, actually needed the slides to move left when a new one is
  focused & it has been correct BUT the kidulFlow has kinda messed with our whole system &
  the deck itself, because NOW we are designing for the remote & not the keyboard …
  if quit = go back to the userHome … do we stick with the KSD WM/SD or do we go full
  kidulFlow & everything defaults to the usersHome, so a quit or esc lands on the users
  pills bar ready to be moved to the next app?"

## Fact 1 — we already ruled this, 13 days ago

docs/law/kidul-flow.md, LOCKED 2026-11-14, Barticus present:

  "The deck (slides side-by-side) is keyboard/mouse only. The remote never walks the deck
   — it uses the flow (home + dive). navDots show the slide counts to each side, in place
   of the retired peeks."

  Three homes: KidulHome → UserHome → AppHome → content. Verbs: ↑ shallower, ↓ deeper,
  ←→ siblings, TL = HOME (UserHome, "express jump from any depth"), TR = QUIT
  (ctrl+Q, → KidulHome), Esc = cancel. Peeks retired in favour of navDots.

So the model was never in doubt: THE TREE is the model. The deck is one LENS on it, kept
deliberately for keyboard and mouse. KSD/SD was never a competing product — it is the
keyboard's view of one level of the tree.

## Fact 2 — a 13-day-old law lost an argument to a 24-day-old one

docs/law/back-home.md, LOCKED 2026-10-13:

  "QUIT / HOME (back to home) — close the focused slide and reveal the deck (the launcher).
   … QUIT = XF86HomePage … Same verb as Mod4+Q."

kidul-flow.md (LATER, 2026-11-14) splits that into TWO buttons with two destinations:
TL/XF86HomePage-style HOME → UserHome; TR/ctrl+Q → KidulHome.
The later law is the truth, but back-home.md was never amended and its key mapping still reads as law.

  RESOLVED 2026-11-27 (columns.draft.md, D4): THEY ARE NOT IN CONTRADICTION. back-home.md is
  the STRIP'S law and governs WORKBENCH screens; kidul-flow.md is the FLOW'S law and governs
  THE HOME SCREEN (the one output that holds the usersHome). Two screens, two laws, no
  deletion. The amendment is one sentence of scope on each, not a rewrite.

## Fact 3 — the code obeys the OLD law, and that is the confusion

  · Mod4+Q and Ctrl+Q both → close_focused (reveals the deck at a neighbour) — one verb.
  · XF86HomePage is bound to NOTHING in the built-in set — the remote's home button is
    silent.
  · the peeks are still drawn and still slide — kidul-flow retired them.
  · transport keys (XF86AudioPlay/Pause/Stop/Next/Prev) parse but bind to no action.

So Barticus is not feeling a design fork. He is feeling CODE DRIFT: the deck behaves like
the strip of October while the law of November says the tree is the truth and the remote
never sees the deck at all.

## The middle ground (recommended)

ONE MODEL, TWO LENSES — and nothing is thrown away.

  MODEL     the tree (kidul-flow.md). Apps are SIBLINGS under UserHome. Home is a PLACE.
  LENS 1    keyboard/mouse: the deck. ←→ walks siblings, the last app slides away to the
            left, peeks (→ navDots) show the neighbours. The slide-left MOTION stays
            exactly as it is — it is the keyboard's sense of place and it is beautiful.
            It just stops implying parentage: the left peek means "the app I just left",
            not "my parent".
  LENS 2    remote: UserHome pills + dive. Pill → the app takes the stage; the home button
            → back to the pills in ONE press; the deck is never walked, never seen.

  DESTINATIONS OBEY THE TREE:
    the HOME button (TL / remote home)   → UserHome, one press, from any depth
    QUIT (TR / Ctrl+Q)                   → KidulHome, everything closed
    BACK (Esc)                           → cancel / one level up INSIDE the app; hard stop
                                           at the app's root; never closes a slide
    the deck's ←→ (keyboard)             → siblings; the neighbour you left is one press back

  WHY THIS IS THE MIDDLE GROUND: the MOTION is KSD (slides move left, peeks mean
  something), the DESTINATION is KidulFlow (home in one press, apps are siblings, the
  remote never sees a deck). Same model underneath, so there is nothing to be confused
  about — a keyboard user and a remote user are looking at the same tree through
  different glass.

  AND IT GIVES BARTICUS'S SENTENCE WITHOUT BREAKING ESC: "quit lands on the pills" is the
  HOME button's job, not Esc's. On the remote that button is the big obvious one, so the
  remote user gets full KidulFlow. On the keyboard, Esc keeps doing what it is locked to
  do twice over (back-home.md, kidul-flow.md): back/cancel inside the app.

  AND IT GIVES THE MUSIC RULE FOR FREE: starting a song is an EAR request (seat-table.md),
  the library hands the screen back, focus lands on UserHome — the tree's own parent.

## What it costs (small, and none of it in tonight's code)

  1. three real actions where there is one today: go_home (UserHome), quit_all (KidulHome),
     cancel/back. Keybind plumbing only.
  2. XF86HomePage bound to go_home — the remote's home stops being decorative.
  3. peeks → navDots (already law, never done).
  4. transport keys bound to the seat holder (seat-table.md rule 5).
  5. a one-line AMENDMENT on back-home.md retiring "same verb as Mod4+Q" — the only place
     two locked laws contradict each other.

## What it must NOT become

  · no "remote mode" / "keyboard mode" switch. Modes multiply state and that is precisely
    the confusion Barticus is feeling. One model, two lenses, chosen by the input device,
    never by a settings toggle.
  · no throwing the deck away. It is locked as the keyboard's lens and it is our own.
  · no nesting of apps (B's parent = A). That would turn the tree into a stack, make ←
    ambiguous ("parent" or "previous app"?), and buy nothing the deck's ← already gives.

## Open questions for Barticus (thinking time, no code)

  Q1  Lock the two-button model — HOME → UserHome in one press from any depth; QUIT
      (Ctrl+Q) → KidulHome — and amend back-home.md's "same verb" line? [rec: yes]
  Q2  Esc stays in-app back/cancel and NEVER closes a slide; the pills jump is the home
      button's job. [rec: yes — locked twice already]
  Q3  Apps are SIBLINGS under UserHome: exiting B (opened from inside A) lands on UserHome
      with A still in the deck beside you, one ← back to it. [rec: yes — the tree says so,
      and the deck gives the ← for free]
  Q4  Is the deck's left peek renamed in vocabulary to "the way back" (the app you just
      left) while navDots take over the "what's to each side" job? [rec: yes]

Until Q1-Q4 are answered, nothing about the deck changes. The seat table and the app-node
work are independent of this and can proceed.

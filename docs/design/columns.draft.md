# DRAFT — THE COLUMNS: one row, one column per instance, the bar is the index

SUPERSEDED 2026-11-27 by docs/law/columns.md (LOCKED, Barticus present). Kept unchanged as the
record of HOW the decisions were reached — do not build from this file; build from the law.

Status: DRAFT v3, 2026-11-27. D1-D7 DECIDED (D5 corrected by Barticus; D6 refined to ROLES).
D8-D11 open: keyboard verbs on a flow screen, focus on transfer, user-only shuttle, mouse.
NO code. Companion to deck-vs-flow.draft.md. GSI.

## What Barticus proposed

  "how do we deal with new slides? previously the old slide was moved to the left & the new
   one comes in on the focused newSlide, & it was an endless slideDeck hence KSD … BUT when it
   comes to opening multiples of the same app — ktty may have many open, same for the browser
   — how do we deal with that? … the browser could have Browser / Browser+1 / Browser+2,
   where the +1 & +N are temporary buttons that only show when a multiple is created?"

  "still a sideways slide deck … because there are no more rows: it becomes a single row along
   the top marked by the buttons, and all apps fall in their column."

  "a TV I really can't see any want for a second screen — but at a workstation there could be
   10's or more … the user can choose what screen they want to set as the primary, probably
   best as a setting in the eventual settings app … the default is only 1 screen has the
   kidulFlow & the rest are just like this one … 2 totally different systems living in harmony
   … it is kidulFlow (default primary) or KSD (infinite slidedeck), with the KSD the exact way
   we have it now … if someone only wants the slideDeck & no primary that should be ok too."

## The model

  A ROLE PER OUTPUT    .flow (a home screen) or .strip (a workbench). Not a global primary.
  THE ROW              one row of COLUMNS — exists only on a .flow screen.
  A COLUMN             one open app INSTANCE — a browser, a second browser, a terminal.
  THE BAR              the top pills = THAT screen's row index, always the whole row.
  DOWN                 drop into the app (the pill, ↓ / Enter).
  SIDEWAYS             walks columns — today's motion, one axis, no rows.
  UP                   AppHome → UserHome; home in one press.
  A WORKBENCH          an endless, arrival-order strip with no bar and no pills: TODAY'S CODE.

The deck loses its ENDLESSNESS on a flow screen and keeps its one axis. The bar does the deck's
old job — holding more than a screen's worth — out loud, where you can see it. A workbench keeps
the endless deck unchanged, because that is what a desk wants.

## The rules

  R1  NOTHING IS HIDDEN FROM ITS OWN SCREEN. On every screen, every window is reachable from
      that screen's own navigation — the bar on a flow screen, the strip on a workbench. A
      column exists because an instance is open and every column is reachable from the bar, so
      a window that cannot be shown cannot exist ON THAT SCREEN. This retires "minimise" on the
      flow screen: the honest version of the MEGA ROACH fence.
      (Barticus, D5: "all the other screens would actually be considered hidden apps … if that
      is what you mean then yes we need to allow hidden apps." Exactly right — a workbench's
      slides are invisible FROM THE FLOW SCREEN by design, and that is the point: the primary
      must never try to show every app on every screen or it gets messy. Hidden ACROSS screens,
      never hidden WITHIN a screen.)

  R2  ONE COLUMN PER INSTANCE, GROUPED BY APP. A new instance inserts immediately right of its
      app's last instance, so a group is contiguous: Browser · Browser+1 · Media · Files.
      Sideways walks a group, then crosses to the next app. One axis, no nesting.
      THE BAR'S ORDER IS THE GROUPS' ORDER, so "under its button" reads true without pixel
      alignment — literal alignment is impossible once an app has three instances.

  R3  COLD APPS LIVE IN THE BAR, NOT THE ROW. (Barticus, D2: "walk past/skip cold columns so
      no empty slides … 1 tap moves to the next open app".) The row holds ONLY open columns, so
      there is nothing empty to walk past and nothing to skip — that holds by construction, not
      by a rule. An app with nothing open is a COLD PILL: dropping into it starts it, and the
      curtain holds until its first frame, so nobody ever sees a black column. A cold pill is
      never a slide and never a sideways stop.

  R4  MOVING NEVER CLOSES. Sideways is focus-only. State is kept BY CONSTRUCTION: you are back
      on the same page you left because nothing was torn down when you moved. Only QUIT closes
      a column.

  R5  THE BAR IS THE INDEX — ONE PERMANENT PILL PER APP. (Barticus, D1: "only the 1 permanent
      pill & the +N's are removed when quit".) The bar is CFC'd and bounded by the catalogue,
      never by instance count. Multiples carry a small count on the one pill; the +N buttons
      appear on demand from that count and are REMOVED when the instance is quit. Press = that
      app's last-used instance; press again = cycle to the next.

  R6  QUIT closes the focused column. Focus lands on its LEFT SIBLING if the app still has one,
      otherwise on UserHome. (Barticus, D3: "your rec is solid".) The pill never disappears —
      it goes cold, which is honest: the app is not running, and one press brings it back.

  R7  ROWS ARE PER SCREEN. An app opened on a screen lives on that screen's row; the catalogue
      is global; an instance never migrates on its own. Sideways walks that screen's row only —
      no cross-screen traversal, ever. The only crossing is a USER send (R10).

  R8  AN APP DECLARES WHETHER IT ALLOWS INSTANCES (kmedia: no — one player, one seat). A fact in
      the app's namespace, never a guess by the compositor.

  R9  THE REMOTE NEVER SEES COLUMNS. Pills + dive only — exactly as kidul-flow.md locked it.

  R10 THE SHUTTLE — THE ONLY WAY ACROSS. (Barticus: "something will have to be in charge of the
      movements between the two.") The WM owns it, because the WM already owns placement, and
      the transfer is always USER-initiated — never automatic, never on an app's request.
        flow → strip   the column is REMOVED and the app loses its place in the flow (the count
                       decrements, the pill goes cold if it was the group's last) and it becomes
                       the NEWEST slide of that workbench, arrival order.
        strip → flow   the app GAINS a place on its own pill: the base instance if that app is
                       not open on that screen, otherwise the next +N, inserted right of its
                       group's last instance.
        focus          follows the app ONTO THE TARGET screen; the ACTIVE output never changes,
                       so a transfer can never yank the user's attention (app-node.md §1).
        identity       the app carries its identity across, so it re-joins its group rather than
                       arriving as a stranger.

## Roles: the flow screens and the workbenches

  DEFAULT       one output is .flow — the single screen if there is only one (the TV case), else
                the screen the user signed in on. Every other output is .strip.
  MULTIPLE      a second or third flow screen is ALLOWED and costs nothing new: the row and the
                bar were already per screen (R7), the catalogue is global and the user is the
                same. Each flow screen renders the same pills with ITS OWN row. TV never needs
                it; a workstation with 10 screens might.
  NO FLOW       never declared → every output is a workbench → today's KSD, exactly as it is.
                A LEGAL state, not a failure mode (Barticus, D7: "if someone only wants the
                slideDeck & no primary, that should be ok too").
  HOME GONE     the .flow output disappears → the remaining outputs are strips; nothing dies and
                nothing re-declares itself. The user re-declares deliberately.
  THE SETTING   eventually the settings app; until then a latch in config BY OUTPUT NAME (never
                an index — outputs renumber, roles do not).

WHY THIS IS CLEAN AND NOT MESSIER: the difference is ONE role bit per output over the SAME
column list. Flow code is new and lives in one place; strip code is today's and does not move.
Two things are forbidden because they are exactly what would make it messy: flow logic leaking
into the strip path (no cold pills, no bar, no grouping on a workbench), and any screen trying to
inventory another screen.

AND IT DISSOLVES THE CONTRADICTION BETWEEN OUR OWN LAWS:

  back-home.md (2026-10-13) is the STRIP'S law   — quit reveals the deck, lands on a neighbour
  kidul-flow.md (2026-11-14) is the FLOW'S law   — home in one press, apps are siblings

They never disagreed; they govern two kinds of screen. Nothing is deleted, both babies live. The
amendment is one sentence of scope on each.

## Granny contract (must survive every decision above)

  · She sees a row of buttons along the top of her home. Press one — she is in it.
  · One browser, and she never learns anything else exists.
  · Two browsers: the button shows a little 2. Inside a browser, pressing the browser button
    again takes her to her other one. That is the entire lesson.
  · To leave: up, or the home button. She always lands on her pills.
  · Nothing opens behind her back. Nothing disappears on its own. Nothing she cannot see
    exists. Nothing she was doing is ever lost by moving.

  She never hears the words deck, column, flow, instance, workbench or shuttle. She learns:
  along the top, drop in, up to leave, my work is where I left it.

## Code cost — honest read (bobdotrix)

  small          insert / remove a column, grouped order, quit-landing (R2/R6)
  small          sideways movement — today's focusNext/focusPrev, unchanged
  small-medium   the bar showing open / count / cycle (R5)
  small          cold PILLS in the bar — a state, not a widget (R3)
  small          one bit per app: allows instances (R8)
  small          the ROLE bit per output + the config latch (R7)
  small          the shuttle: reuse move_to_output_next, add the place bookkeeping (R10)
  zero           layout, geometry, chrome, fullscreen, seats, the tree — untouched
  zero           the workbench path — today's code, stays exactly as it is

The messiness risk is not volume, it is UNDECIDED RULES. R1 (nothing hidden within a screen) and
R4 (moving never closes) carry almost all the safety. Ten screens is fine — per-output state
already exists. A hundred live windows is a RAM question, not an architecture question.

## Decided

  D1  bar: ONE permanent pill per app; +N removed on quit                        [yes]
  D2  no empty slides: the row is open-only, so skipping is free                 [yes]
  D3  quit lands on the left sibling else UserHome                               [yes]
  D4  flow screens and workbenches are two whole systems in harmony: role per output
      (.flow / .strip), workbenches keep today's code untouched                   [Barticus]
  D5  hidden ACROSS screens is right and expected; hidden WITHIN a screen is forbidden
                                                                                  [Barticus]
  D6  the output holding the usersHome is declared the flow, BY NAME, choosable in settings;
      a second flow screen is allowed and free                                    [Barticus]
  D7  "no primary" = all workbenches = today's KSD, a legal state                 [Barticus]

## Open (the last four)

  D8   KEYBOARD VERBS ON A FLOW SCREEN. Barticus works at a keyboard; the flow is written in
       remote terms. Proposal: ONE verb set, TWO button sets — D-pad arrows = ←→↑↓, Mod4+Q =
       quit (R6), XF86HomePage = home in one press, Enter/↓ = drop in, Esc = back inside the app.
       Confirm, or name the difference.
  D9   FOCUS ON TRANSFER (R10): focus follows the app onto the target screen; the active output
       never changes. Confirm.
  D10  THE SHUTTLE IS USER-ONLY. No app may move itself between screens, ever. Confirm.
  D11  MOUSE ON A FLOW SCREEN: click a column to drop into it, click a bar pill to go there,
       everything else as today. Confirm.

Until D8-D11 are answered nothing moves; the seat table and app-node work are independent.

# DRAFT — THE COLUMNS: one row, one column per instance, the bar is the index

Status: DRAFT v2, 2026-11-27. D1-D3 DECIDED by Barticus; D4 model proposed (the Home Screen
and the Workbenches); D5-D7 open. NO code. Companion to deck-vs-flow.draft.md. GSI.

## What Barticus proposed

  "how do we deal with new slides? previously the old slide was moved to the left & the new
   one comes in on the focused newSlide, & it was an endless slideDeck hence KSD. If we do it
   the new way, when it is just 1 of the app open, we can align it with the buttons on the
   usersHome … so only a slight change. BUT when it comes to opening multiples of the same
   app — ktty may have many open, same for the browser — how do we deal with that? My recent
   thought is to have the first of any app open under the button, but for the second one, do
   we give it its own button — so the browser could have Browser / Browser+1 / Browser+2,
   where the +1 & +N are temporary buttons that only show when a multiple is created?"

  "still a sideways slide deck … because there are no more rows: it becomes a single row
   along the top marked by the buttons, and all apps fall in their column … so if you're down
   in a browser and you moved left you are in the library, not back up in UserHome."

  Browser/Search may also need more than 1 — so assume EVERY app may, and let each app declare
  it (R8). Nothing in the model depends on the answer for a particular app.

## The model

  THE HOME SCREEN  the one output that holds the usersHome — see "Home Screen vs Workbenches"
  THE ROW          one row of COLUMNS (the home screen only)
  A COLUMN         one open app INSTANCE — a browser, a second browser, a terminal
  THE BAR          the top pills = the ROW'S INDEX, always showing the whole row
  DOWN             drop into the app (the pill, ↓ / Enter)
  SIDEWAYS         walks columns — today's motion, one axis, no rows
  UP               AppHome → UserHome; the home button does it in one press

The deck loses its ENDLESSNESS and keeps its one axis. The bar does the deck's old job —
holding more than a screen's worth — out loud, where you can see it.

## The rules

  R1  NO HIDDEN APP ON THE HOME SCREEN. A column exists because an instance is open and every
      column is reachable from the bar. If a column cannot be shown, it cannot exist. This
      retires "minimise" — the honest version of the MEGA ROACH fence. (A workbench strip is
      endless by design; that is its nature, not a hidden app. See below.)

  R2  ONE COLUMN PER INSTANCE, GROUPED BY APP. A new instance inserts immediately right of its
      app's last instance, so a group is contiguous: Browser · Browser+1 · Media · Files.
      Sideways walks the group, then crosses to the next app. One axis, no nesting.
      THE BAR'S ORDER IS THE GROUPS' ORDER, so "under its button" reads true without pixel
      alignment — literal alignment is impossible once an app has three instances.

  R3  COLD APPS LIVE IN THE BAR, NOT THE ROW. (Barticus, D2: "walk past/skip cold columns so
      no empty slides … 1 tap moves to the next open app".) The row contains ONLY open
      columns, so there is nothing empty to walk past and nothing to skip — that property
      holds by construction, not by a rule. An app with nothing open is a COLD PILL: dropping
      into it starts it, and the curtain holds until its first frame, so nobody ever sees a
      black column. A cold pill is never a slide and never a sideways stop.

  R4  MOVING NEVER CLOSES. Sideways is focus-only. State is kept BY CONSTRUCTION: you are back
      on the same page you left because nothing was torn down when you moved. Only QUIT closes
      a column.

  R5  THE BAR IS THE INDEX — ONE PERMANENT PILL PER APP. (Barticus, D1: "only the 1 permanent
      pill & the +N's are removed when quit".) The bar is CFC'd and bounded by the catalogue,
      never by instance count. An app with multiples carries a small count on its one pill;
      the +N buttons appear on demand from that count and are REMOVED when the instance is
      quit. Press = that app's last-used instance; press again = cycle to the next.

  R6  QUIT closes the focused column. Focus lands on its LEFT SIBLING if the app still has one,
      otherwise on UserHome. (Barticus, D3: "your rec is solid".) The pill never disappears —
      it goes cold, which is honest: the app is not running, and one press brings it back.

  R7  COLUMNS ARE PER SCREEN. An app opened on a screen lives on that screen's row; the
      catalogue is global; an instance never migrates on its own. Sideways walks that screen's
      row only — no cross-screen traversal, ever. The only crossing is a USER send.

  R8  AN APP DECLARES WHETHER IT ALLOWS INSTANCES (kmedia: no — one player, one seat). A fact in
      the app's namespace, never a guess by the compositor.

  R9  THE REMOTE NEVER SEES COLUMNS. Pills + dive only — exactly as kidul-flow.md locked it.

## Home Screen vs Workbenches (D4 — the proposal)

Exactly one output holds the usersHome. That output is THE HOME SCREEN and it runs the model
above. Every OTHER output is a WORKBENCH: a strip, endless, arrival order, no bar, no pills,
no cold anything — i.e. it runs exactly the code that is on the drive TODAY, untouched.

  DECLARATION   the primary is the output that HOLDS THE USERSHOME — the screen the user is
                signed in on (landing.md). Never "output 0", never an index: outputs get
                renumbered, roles do not.
  SENDING       any app can be SENT to any other output by the USER (move_to_output_next
                already exists). Send MOVES, never mirrors: an app is in exactly one column on
                exactly one screen. It carries its app identity, so sending it home re-joins
                its group.
  DEFAULT       one output present → it is the home screen (the TV case).
  DEGRADED      if the home screen disappears, there is no primary → every remaining output is
                a workbench strip, which is today's behaviour. Nothing breaks; the flow simply
                is not declared.
  NO PRIMARY    Barticus: "if we give the user an option to have no kidulFlow / full slideDeck
                we just don't declare a primary and they all continue to work as it does now."
                That is a LEGAL state, not a failure mode: a workstation with no TV in it.

WHY IT IS CLEAN AND NOT MESSIER: the difference reduces to ONE policy bit per output
(.flow for the home screen, .strip for a workbench) over the SAME column list. The flow code is
new and lives in one place; the strip code is today's code and does not move. Two things make it
messy and they are forbidden: flow logic leaking into the strip path (no cold pills, no bar, no
grouping on a workbench), and the bar trying to be an inventory of other screens.

AND IT DISSOLVES THE CONTRADICTION I found between our own laws:

  back-home.md (2026-10-13) is the STRIP'S law   — quit reveals the deck, lands on a neighbour
  kidul-flow.md (2026-11-14) is the FLOW'S law   — home in one press, apps are siblings

They never disagreed. They govern two different screens. Nothing is deleted; both babies live.
The amendment needed is one sentence of scope on each, not a rewrite.

## Granny contract (must survive every decision above)

  · She sees a row of buttons along the top of her home. Press one — she is in it.
  · One browser, and she never learns anything else exists.
  · Two browsers: the button shows a little 2. Inside a browser, pressing the browser button
    again takes her to her other one. That is the entire lesson.
  · To leave: up, or the home button. She always lands on her pills.
  · Nothing opens behind her back. Nothing disappears on its own. Nothing she cannot see
    exists. Nothing she was doing is ever lost by moving.

  She never hears the words deck, column, flow, instance, or workbench. She learns: along the
  top, drop in, up to leave, my work is where I left it.

## Code cost — honest read (bobdotrix)

  small          insert / remove a column, grouped order, quit-landing (R2/R6)
  small          sideways movement — today's focusNext/focusPrev, unchanged
  small-medium   the bar showing open / count / cycle (R5)
  small          cold PILLS in the bar — a state, not a widget: the pill already draws from
                 the catalogue; it needs open/cold/count and the curtain on spawn (R3)
  small          one bit per app: allows instances (R8)
  small          the .flow / .strip policy bit per output + the usersHome ownership check (R7)
  zero           layout, geometry, chrome, fullscreen, seats, the tree — untouched
  zero           the workbench path — it is today's code and stays exactly as it is

The messiness risk is not volume, it is UNDECIDED RULES. R1 (nothing hidden on the home screen)
and R4 (moving never closes) carry almost all the safety; with those two locked every other
case falls out mechanically. D4 adds one policy bit and keeps the two behaviours from ever
touching each other — the cheapest way to have both worlds, and the only way the second screen
stays as good as it is today.

## Decided

  D1  bar: ONE permanent pill per app; +N removed on quit                      [Barticus: yes]
  D2  no empty slides: the row is open-only, so skipping is free              [Barticus: yes]
  D3  quit lands on the left sibling else UserHome                            [Barticus: rec]

## Open

  D5  confirm the fence: no hidden app on the home screen, incl. retiring "minimise".
  D6  confirm designation: the primary is the output that holds the usersHome (not an index);
      single output = home screen; home screen gone = no primary.
  D7  confirm "no primary declared" is a legal state (pure workbench workstation), not a
      failure state.

Until D5-D7 are answered nothing moves; the seat table and app-node work are independent.

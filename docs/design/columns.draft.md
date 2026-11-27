# DRAFT — THE COLUMNS: one row, one column per instance, the bar as the index

Status: DRAFT, for Barticus. NO code. Companion to deck-vs-flow.draft.md. 2026-11-27, GSI.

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

## The model (recommended)

THE DECK LOSES ITS ENDLESSNESS. That is the whole change, and it is a simplification.

  THE ROW      one row of COLUMNS, per screen.
  A COLUMN     one open app INSTANCE (a browser, a second browser, a terminal).
  THE BAR      the top pills = the ROW'S INDEX. Always shows the whole row at once.
  DOWN         drop into the focused column's app (↓ / Enter / the pill).
  SIDEWAYS     walks columns — same motion as the deck today, one axis, no rows.
  UP           AppHome → UserHome. The home button = UserHome from any depth.

So the answer to "is it still a slide deck": yes, exactly — the deck became ONE row, and
the bar tells you where you are in it. What dies is the infinite strip where an app opened
ten slides ago lives off-screen in limbo. Nothing hides in this model.

## The rules to lock (proposed)

  R1  NO HIDDEN APP, EVER. A column exists because an app instance is open, and every
      column is reachable from the bar. If a column cannot be shown, it cannot exist. This
      retires "minimise" as a concept — the honest version of the MEGA ROACH fence.
  R2  ONE COLUMN PER INSTANCE, GROUPED BY APP. A new instance inserts immediately right of
      its app's last instance, so a group is contiguous: Browser · Browser+1 · Media · Files.
      Sideways walks the group, then crosses to the next app. One axis, no nesting.
  R3  COLD COLUMNS. A catalogue app with nothing open shows a COLD CARD — the pill and the
      app's plain title, a still picture, NO PROCESS. Walking across it is free and starts
      nothing. Dropping in spawns it, and the cold card stays until the app's first frame
      (the curtain pattern we already have) so nobody ever sees a black column.
  R4  MOVING NEVER CLOSES. Sideways is focus-only. State is kept BY CONSTRUCTION: you are
      back on the same page you left, because nothing was torn down when you moved. Only
      QUIT closes a column.
  R5  THE BAR IS THE INDEX, ONE PILL PER APP. The bar is CFC'd and bounded by the catalogue
      (Files, Browser, Media, Settings …), never by instance count. When an app has more
      than one instance the pill gains a small count; pressing it lands on its last-used
      instance, pressing it again cycles to the next. The count opens the small picker —
      Barticus's Browser+1/+2 buttons, on demand instead of permanent.
  R6  QUIT closes the focused column and lands on its LEFT SIBLING if the app still has one,
      otherwise on UserHome. The pill does not disappear — it goes cold ("put away"), which
      is honest: the app is not running, and one press brings it back.
  R7  COLUMNS ARE PER SCREEN (screens.md). The row belongs to the output the app was opened
      on; the catalogue is global; an instance never migrates screens on its own. Sideways
      walks that screen's row only — no cross-screen traversal, ever.
  R8  AN APP DECLARES WHETHER IT ALLOWS INSTANCES. kmedia does not (one player, one seat).
      That is a fact in the app's namespace, never a guess by the compositor.
  R9  THE REMOTE NEVER SEES COLUMNS. Pills + dive only. The row is the keyboard's and the
      mouse's lens, exactly as kidul-flow.md locked it.

## The three traps, with their answers

  T1  THE PILL PROBLEM. Permanent +N pills grow the bar and break the CFC look at 5-6
      instances, and Granny's "where is my browser" if the bar reshuffles under her.
      ANSWER (R5): bar = apps only; instances live behind a count on the app's own pill and
      walk sideways. The pop-up is Barticus's +N idea, shown on demand.

  T2  THE BLIND ROW. With N columns the screen shows the focus + two slivers; past that you
      are walking blind. This is exactly why the bar must exist: you always know where you
      are (the lit pill) and what is either side (the neighbours' pills). No navDots needed
      for columns; the bar IS the map.

  T3  COLD-CARD LATENCY. Dropping into a cold column spawns a process; a black column would
      look broken. ANSWER (R3): the cold card holds until the first frame, the curtain
      pattern, same as a movie taking the stage. If the app dies, the card comes back cold
      with a "press to start" state — never an empty rectangle.

## Granny contract (the part that must survive every decision above)

  · She sees a row of buttons along the top of her home. Press one — she is in it.
  · One browser and she never learns anything else exists.
  · Two browsers: the button shows a little 2. Inside a browser, pressing the browser button
    again takes her to her other one. That is the entire lesson.
  · To leave: up, or the home button. She always lands on her pills.
  · Nothing opens behind her back. Nothing disappears on its own. Nothing she cannot see
    exists. Nothing she was doing is ever lost by moving.

  Granny never needs to know "slide deck", "column", "kidul flow" or the word "instance".
  She needs: along the top, drop in, up to leave, her work is where she left it.

## Code cost — honest read (bobdotrix)

  NOT MESSY, and it DELETES a class of bug rather than adding one. What is actually there
  today already does most of it: an ordered list of slides per output, a focus index, the
  slide-left animation, the pills drawn from the catalogue. The work is:

  small         insert/remove a column + group ordering + the quit landing rule (R2/R6)
  small         focus movement across columns is today's focusNext/focusPrev
  small-medium  the bar reflecting open/count/cycle (R5) — the pill widget already draws
                from the catalogue; it needs open + count + cycle state
  medium        cold columns (R3): a static card with no client, reused curtain on spawn
  small         the app's "allows instances" bit (R8)
  zero          layout, geometry, chrome, fullscreen, seats, the tree — untouched

  The messiness risk is not volume, it is UNDECIDED RULES — which is exactly what this memo
  and the questions below exist to remove. Two rules carry almost all the safety: R1 (no
  hidden app) and R4 (moving never closes). With those two locked, every other case falls
  out mechanically.

## Open questions for Barticus

  D1  the bar: one pill per app + a count chip, instances walked sideways [rec] — or
      permanent Browser / Browser+1 / Browser+2 pills?
  D2  moving across a cold column: free, spawns nothing; dropping in is what starts an app
      [rec] — or auto-open as you slide onto it?
  D3  quit lands on the left sibling if the app still has one, else UserHome [rec] — or
      always UserHome?
  D4  columns are per screen: an app opened on DP-3 lives on DP-3's row and never migrates
      [rec] — confirm.
  D5  no hidden apps, ever (R1) — confirm this is the fence, including retiring "minimise".

Until D1-D5 are answered nothing moves; the seat table and app-node work are independent.

# LAW — THE COLUMNS: flow screens and decks, one row, one column per instance

LOCKED 2026-11-27, Barticus present, GSI. Amends the SCOPE of two earlier laws (see §8)
without deleting a word of either. Builds on kidul-flow.md (the tree), landing.md (the bar),
screens.md (per-screen truth), app-node.md (§1 sovereignty, §2 no unattended crossing),
seat-table.md (one pipe, one holder).

Barticus's ruling, in his words:

  "instead of 'strip' we use what it is — a SD or just deck, just because a strip seems like
   a single line & the Deck is our KSD Kidul Slide Deck. So as all is Kidul, just 'flow or
   deck' is probably more on point."

  "on the flow a keycombo opens it in its assigned column, so back up is still on the focused
   app's pill on the pillsBar … 99% of usage on the TV side will only be arrows … Granny needs
   a keyboard to type in her socials but she will probably never know the keycombos exist …
   on the deck side, the same as we do now."

  "should the flow side actually Quit to the usersHome & not Quit to the next on the left —
   save that for the deck side if that makes it easier … a quit on the flow lands on the
   pillsBar of the user … Quit, or whatever button on the remote we use for Quit, takes her
   home to the usersHome & all her options CFC'd."

## §1 Vocabulary

  FLOW      a screen that runs the row: columns, the bar, cold pills, grouped instances.
  DECK      a screen that runs the endless arrival-order slide deck — TODAY'S KSD, untouched.
  A COLUMN  one open app INSTANCE — a browser, a second browser, a terminal.
  THE BAR   the pills along the top: THAT screen's row index.
  THE SEND  moving an app from one screen to another. (Plain word; "shuttle" is retired.)
  There is no "strip" and no "primary". A screen HAS A ROLE: .flow or .deck.

## §2 The row

  SIDEWAYS  walks columns — the deck's own motion, one axis, no rows.
  DOWN      drop into the app (its pill, ↓ / Enter).
  UP        AppHome → UserHome; the home button does it in one press, from any depth.
  On a flow screen the deck loses its ENDLESSNESS: the row is finite, and the bar is its map.
  On a deck it keeps the endlessness, because that is what a desk wants.

## §3 The rules

  R1  NOTHING IS HIDDEN FROM ITS OWN SCREEN. On every screen every window is reachable from
      that screen's own navigation — the bar on a flow screen, the strip-of-slides on a deck.
      HIDDEN ACROSS SCREENS IS BY DESIGN: a deck may hold a hundred windows the flow screen
      never sees. Any screen trying to inventory another screen is forbidden — that is the mess.
      Minimise does not exist on a flow screen.

  R2  ONE COLUMN PER INSTANCE, GROUPED BY APP. A new instance inserts immediately right of its
      app's last instance: Browser · Browser+1 · Media · Files. Sideways walks a group, then
      crosses to the next app. One axis, never nesting. The bar's order IS the groups' order,
      so "under its button" reads true without pixel alignment.

  R3  COLD APPS LIVE IN THE BAR, NOT THE ROW. An app with nothing open is a COLD PILL: dropping
      into it starts it and the curtain holds until its first frame. The row contains only open
      columns, so there is never an empty slide and never anything to skip — by construction.

  R4  MOVING NEVER CLOSES. Sideways is focus-only; state is kept BY CONSTRUCTION, because
      nothing is torn down when you move. Only QUIT closes a column.

  R5  THE BAR IS THE INDEX — ONE PERMANENT PILL PER APP. Bounded by the catalogue, never by
      instance count. Multiples carry a small count on the single pill; the +N buttons appear
      on demand and are REMOVED when the instance is quit. Press = the app's last-used
      instance; press again = cycle to the next.
      PAGING: when the catalogue is wider than the screen, an edge button appears on each side
      that has more. That button is pressable by every input — arrow, remote, keyboard, mouse —
      and brings in the next set of pills. The focused pill is ALWAYS visible. The CFC centring
      yields to the page, never to a scroll position.

  R6  QUIT — TWO ROLES, TWO DESTINATIONS.
        on a FLOW    close the focused column, land on USERHOME (the pills bar). Always.
                     "Quit takes you home." One instruction, no exceptions, for everybody.
        on a DECK    exactly as today: close the focused slide, reveal the deck, land on the
                     neighbour (back-home.md stands unchanged for decks).
      The pill never disappears when an instance goes — it goes COLD ("put away"), and one
      press brings the app back.
      (This SUPERSEDES the earlier "left sibling" recommendation for flow screens. There is no
      left-sibling landing on a flow: home is the landing, and the sibling is one press of its
      own pill. Simpler, and it is the only rule Granny has to hear.)

  R7  ROWS ARE PER SCREEN. An app opened on a screen lives on that screen's row; the catalogue
      is global; no instance migrates on its own. Sideways walks that screen's row only. The
      only crossing is a SEND (R10).

  R8  AN APP DECLARES WHETHER IT ALLOWS INSTANCES (kmedia: no — one player, one seat). A fact in
      the app's namespace, never a guess by the compositor.

  R9  THE REMOTE NEVER SEES COLUMNS. Pills + dive only, exactly as kidul-flow.md locked it.

  R10 THE SEND — THE ONLY WAY ACROSS. User-initiated, always; no app may move itself and the
      system never moves one on its own.
        flow → deck   the column is removed and the app LOSES its place (the count decrements,
                      the pill goes cold if it was the group's last) and becomes the NEWEST
                      slide of that deck, arrival order.
        deck → flow   the app GAINS a place on its own pill: the base instance if it is not
                      open on that screen, otherwise the next +N, right of its group.
        focus         FOCUS, THE CURSOR AND THE ACTIVE OUTPUT FOLLOW the app to the target
                      screen — the user is moving, not the system. (The one sanctioned crossing
                      of app-node.md §1: a sovereign screen is never disturbed by anything
                      except the user's own hand.)
        identity      the app carries its identity, so it re-joins its group rather than
                      arriving as a stranger.
        preference    an app MAY have a user-set preferred screen ("movies on the 4K screen,
                      files on that one"). It applies ONLY to where a NEW open lands. It never
                      moves a running app, and it is never a system decision.

  R11 EVERY OPEN ON A FLOW IS A PLACEMENT. A keycombo, a pill, a mouse click, a remote press — if
      an app starts on a flow screen it lands in its assigned column (base pill or next +N). It
      never arrives as an anonymous new slide. UP from it returns focus to its own pill.

  R12 ONE VERB SET, TWO BUTTON SETS. On a flow screen the keyboard and the D-pad drive the same
      verbs: arrows = ←→↑↓, ↓/Enter = drop in, Esc = back INSIDE the app (never closes a
      column), QUIT = home (R6), home button = UserHome from any depth. Granny only ever meets
      the arrows; the chords exist for the person who wants them and change nothing.

## §4 Roles

  DEFAULT    one output is .flow — the single screen if there is only one (the TV case), else
             the screen the user signed in on. Every other output is .deck.
  MULTIPLE   a second or third flow screen is ALLOWED and costs nothing new: rows and bars were
             already per screen (R7), the catalogue is global, the user is the same. Each flow
             screen shows the same pills with ITS OWN row.
  NO FLOW    never declared → every output is a deck → today's KSD, exactly as it is. A LEGAL
             state, not a failure mode.
  FLOW GONE  the flow output disappears → the rest are decks; nothing dies, nothing re-declares
             itself. The user re-declares deliberately.
  THE LATCH  a role is stored BY OUTPUT NAME — never an index. Outputs renumber when things are
             plugged (the nvme lesson); roles must not. Eventually the settings app owns this;
             until then a config latch per output name.

## §5 Granny's instructions (the words, not the engineering)

  1. The buttons along the top are your apps. Press one and you are in it.
  2. To leave, press Quit. It always takes you home to your buttons.
  3. If a button shows a little number, you have more than one of that app open. Press it
     again and you are in the other one.
  4. Nothing is ever lost by moving. Your work is where you left it.
  5. If there is a second screen, it is a desk. You only go there if you deliberately send
     something to it.

  She never hears the words deck, column, flow, instance, role or send. She hears: along the
  top, drop in, Quit takes you home, your work is where you left it.

## §6 Acceptance

  A  Flow screen: open Browser, open a second Browser → one pill, count 2; sideways walks
     Browser → Browser+1 → Media; state kept when walking away and back.
  B  Quit from Browser+1 lands on the pills bar, Browser pill now count 1, the app still running
     in Browser. Quit from Browser lands on the pills bar, Browser pill cold, no window left.
  C  Six apps with one instance each: the bar fits, CFC intact. Twenty apps → an edge button
     appears on each side; the arrow, the remote and the mouse all page it; the focused pill is
     never off-screen.
  D  Deck screen: unchanged behaviour — slides move left, quit reveals the deck at the
     neighbour, no bar, no pills, no cold anything.
  E  Send flow→deck: the app leaves its column, the count drops, it becomes the newest slide on
     the deck, and FOCUS + CURSOR follow it there. Send deck→flow: it returns to its own pill
     (base or next +N), focus and cursor follow it back.
  F  No flow declared: every screen is a deck and behaves exactly as the drive does today.

## §7 What is forbidden (because these are the things that would make it messy)

  · flow logic leaking into a deck path — no cold pills, no bar, no grouping on a deck.
  · any screen inventorying another screen.
  · any automatic cross-screen movement, or an app moving itself.
  · a role stored by index, a pill stored by index, or "primary" as a synonym for "output 0".
  · hiding a window from the screen it lives on (minimise, off-screen placement on a flow).

## §8 Relationship to existing law (the scope split)

  kidul-flow.md (2026-11-14)  the FLOW'S law      — the tree, three homes, home in one press
  back-home.md  (2026-10-13)  the DECK'S law      — quit reveals the deck, lands on a neighbour
  They never contradicted each other; they govern different screens. Each keeps every word and
  gains one sentence of scope. Nothing is deleted — both are ours, both stay.

  landing.md      the bar and the usersBar are the flow's front door
  screens.md      per-screen truth; the send is the single sanctioned crossing
  app-node.md     §1 sovereignty (the send is the user's own hand), §2 no unattended crossing,
                  §3 nothing tears down on a send — a send MOVES, it never kills
  seat-table.md   a send changes a stage, never a pipe: the movie keeps its seat and its
                  position (kplayd) unless a USER press asks for the sound

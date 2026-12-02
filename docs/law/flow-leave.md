# flow-leave — the top spot belongs to the app, the verb belongs to the system

Status: LOCKED 2026-11-29, Barticus present. GSI.
Rests on: kidul-flow.md (the tree; ↑ shallower, TR = QUIT), columns.md §2 (UP = AppHome →
UserHome) and §3 R6 (QUIT on a FLOW lands on USERHOME; on a DECK exactly as today).

## 1. The rule, in his words

  "if userHome above = go >>> if not = don't go"
  "IT HAS TO BE THE SAME 'UP' BUTTON … for each app the very top spot has different command
   set than the rest of the app & it is only the UP that needs to be changed for that
   'command set'"
  "each app must declare its own 'top position' & then our code knows what to do"

The Flow is SYSTEM NAV, not part of any app's workflow. Dropping in and back out without
engaging anything is the flow ("a quick email check"). Once the user engages — a page, a
favourite, nano, a video — the app's own keys are the app's, and Up is not a leave any more.

## 2. Who owns what

  THE APP OWNS THE DEFINITION of its top position (its AppHome). Only the app knows when it
  is at the top of itself: a browser at its engine pills, kfiles at its root, ktty at an empty
  prompt, kmedia at the WALL, a loaded page inside none of them.

  THE SYSTEM OWNS THE VERB at that position. The app declares a STATE — "I am at my top" —
  and never spells "quit". The compositor converts Up at a declared top into the flow leave
  and lands on the UserHome (see §6). The app does not know the pillsBar exists.

Why this way and not a per-app handler: (a) a flow leave is a system verb, so it lives in the
system; (b) one rule in one place can be audited, and N copied handlers cannot — they rot; (c)
the default is safe, so apps are not obliged to participate to keep working.

## 3. The declaration

  Shape: a STATE BIT, not a message-per-press, sent over the existing control socket
  (`kidulwm-control.sock`): `at_home <true|false>` from the app, carrying its pid; the
  compositor maps pid → that client's focused window.

  Default: false. No declaration, an old app, or a crashed app = not at top = Up is the app's.
  The bit may be one keypress stale; the failure is one Up doing the app's thing instead of
  leaving, which self-corrects on the next press.

  Witness: every claim and release is logged (`at_home=<pid> -> window <id>`), so a boot log
  answers "did the app declare, and did the compositor act".

## 4. Each app's top spot (the app's own definition; examples, not law)

  browser    the engine pills sitting above the address bar (CEF default, remembering the
             last engine used) — never a page, however far it is scrolled
  kfiles     its root directory
  kmedia     the WALL
  ktty       an empty prompt — never inside nano, a pager, or a running program
  kbrain-ui  its home face

  BUILT (2026-12-02): browser (`landing_mode && focused == .address`, nothing open) and
  kmedia (`wall_ready && !player_active && !audio_active && !picker.open &&
  !expansion.isExpanded() && on_pills && up_plus_one` — the WALL's landing, which is
  where rebuild() seats you). Both send the same one-JSON-line `{"at_home":{...}}` on
  change, wired with `defer syncFlowTop()` in the per-turn tick AND after every key —
  a key is not the only way to move a top spot, and a film ending must release the bit.
  kfiles / ktty / kbrain-ui do not declare yet: Up there is still theirs.

  ENGAGED means not at top: a page, a full-screen video, nano. There the flow does not apply
  and the app keeps Up (scroll, move, whatever it does).

## 5. Interim, and its expiry

  Until §3 lands, an app may implement the leave itself at its top spot — the browser does
  today (address bar focused and no autocomplete/history card up → the window closes).
  That handler is INTERIM: it is replaced by the declaration, not kept alongside it. Two
  sources of truth for one verb is exactly the drift this law exists to stop.

## 6. Landing (built, d565db0)

  After a window leaves: if the deck holds a UserHome at a lower index than the slide that
  left, focus goes UP to it and the pills bar re-renders (the column goes cold). A deck with
  no UserHome above keeps back-home.md unchanged — the neighbour is revealed.

## 7. Clean cuts and hard stops — no warm leaves

  "nothing warm that could become hidden >>>>> back up to the bar = quit >>> otherwise we will
   creat orphans if i am correct ???  clean cuts and hard stops"  — Barticus, 2026-11-29

  Leaving the flow CLOSES the column. It is never parked, never left warm, never kept "just in
  case": a warm slide that is no longer on screen is an orphan with a hidden cost, and an
  orphan is worse than a cold start. Quit means quit. If a peek should one day stay warm, that
  is a different verb (park), named and designed as such — never a side effect of Up.

## 8. Not in scope

  Scroll position inside a page. WebKit owns that offset and the compositor never sees it; a
  page scrolled to its very top is CONTENT, not a top position. Esc/Back returns to the
  address bar, which is the browser's top spot.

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

## AMENDED 2026-12-03 — HOME HAS A DEPTH (Barticus, on the browser walk)

"the first down brings the searchBar up above BUT there is still room above for your eyes/face BUT the
kwidgets should go 'just for that first 1 down' & the second down 'could still fit your face BUT I
think we remove it on the second down'" — and "the same theory of 'down 1 place' removes the Kwidgets
BUT NOT your face — 'You stay for 1 more down press'".

at_home stays a STATE, but a boolean is too coarse for a walk. It gains a depth:

    at_home { app_id, value: bool, depth: u8 = 0 }

  depth 0     at rest on the landing — both layers: the kwidgets AND the face.
  depth 1     the first down movement — the kwidgets GO, the FACE STAYS. There is still room above
              the searchbar, and that room belongs to her eyes.
  depth >= 2  the face goes too. Content only.

WHY THIS ORDER, NOT A BINARY. The kwidgets are tools — things you act WITH — so they are the first to
get out of the way. The face is presence, not furniture: it is what tells her she is still home, and
it is the one thing she should lose last. Dropping the tools on the first movement and the company on
the second is also the only order that reads as moving THROUGH a place instead of having it switched
off.

WHY IT IS CHEAP. The pair and the kwidgets are painted by the compositor over the app's surface, and
the app already tells us at_home. One more integer in a state message we already send costs nothing:
the painters ask depth == 0 (kwidgets) and depth <= 1 (face) instead of at_home.

WHY IT WILL NOT JUMP. Nothing reflows. The band keeps the height it had at rest and the stack keeps
moving under the finger; a layer simply stops being painted from depth N onwards. The retirement
lands inside a movement SHE made, in the same frame — echo, not surprise; a stop, never a tween.

THE WAY BACK MUST BE SYMMETRIC. Up one restores the face (kwidgets still gone); up to the top
restores both. A walk that eats things is not a walk.

HOUSE-WIDE. The same theory covers the Media/Library landing — down 1 drops the kwidgets and keeps the
face, down 2 retires it — and any landing TBD. The rule is written once here; a landing does not get
to choose its own ladder.

THE LADDER IS ONE NUMBER. Barticus: "if we think you could stay longer OR less in the Flow 'for 1 more
step' it a single value change". So the retirement depth is a single named constant
(`face_until_depth`), not a set of conditions scattered through the painters. Tuning "she stays one
press longer" is that constant moving up by one — no reshuffling of the walk, no second code path. The
three modes exist so the ladder can be tuned by arithmetic instead of by surgery.


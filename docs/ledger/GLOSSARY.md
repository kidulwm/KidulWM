# GLOSSARY — the Kidul Systems vocabulary, defined once, used everywhere

Status: LOCKED 2026-10-14 by Barticus ("yes yes yes gsi"). This is the ONE
place every name is defined. KSD-INDEX maps WHERE things live; this maps WHAT
the words MEAN. Layer-3 SENSE surface (brain.md). When any law, HANDOFF, or
docket uses a name differently, THIS FILE wins and the other is corrected.

The governing idea (frozen): a name is a TYPE we haven't written yet. One name,
one meaning, no metaphors that leak. When a metaphor leaks (the old "brain"
word, the old "app == slide" smear), it gets one plain word and retires.

---

## The brains — one original, one decipherer

  THE BRAIN      Bob Dotrix. The ONE original: the growing knowledge file
                 system + its klinks. Private (Tier 1, documentation.md).
                 Never ships, never the name of anything else, ever.

  kbrain         The brain that DECIPHERS what KEYE (the eye) sees. The
                 curated, shipped export of THE BRAIN — retrieval + rules, the
                 deterministic BobBrain: KNOWN_CMDS, how to seat a cell/brig/
                 plank, the bill, the seating chart. Tier 3 (golden slice).
                 Not a second original — an EXPORT. Its Wayland satellite
                 (kbrain/SPEC.md) is the FACE of the brain, never the brain
                 itself. North star (local-brain.md): stops being a face on
                 someone else's API, becomes the face of our own weights.

  the model      (NOT a brain — the VOICE) the LLM: a tool. LOCAL model = our
                 own weights on the H200 (a server); NETWORKED model = the
                 cloud API. The Brain speaks through whichever model is
                 current; only the local model keeps the knowledge in the box.
                 (Added 2026-11-11, Barticus present.)

  usher (kushd)  The ONE always-on lifecycle process. Seats/unseats, restart-
                 on-death, one log. A READER/EXECUTOR of the bill — never its
                 owner, never a brain. CARRIES the klink graph (theatre.md),
                 does not own it.

  klink          A knowledge edge in the brain's graph — the cup-holder map:
                 what each seat is, what it connects to, what breaks if it
                 empties. Load-bearing (the 12-hour-session win is klink work).

  klink graph    The whole set of klinks. The connective tissue of THE BRAIN.

---

## The system parts (theatre.md — the tier stack)

  KEYE           The eye. Two powers, both the human's alone: SEE (the
                 aggregate of every telemetry stream — the overview, the klink
                 graph, the census) and POWER (the master switch, the escape
                 hatch). Not a seat. (KSEAT is RETIRED.) The eye sees; kbrain
                 deciphers. Two-up above the stage.

  usher          see above.

  conductor      kidulwm, the WM / the Face. Owns the PIXEL map only: geometry,
  (kidulwm)      focus, z-order. PLACES surfaces; never decides what they mean.
                 The brush has no mind.

  kernel         The physics. fork/exec/wait/kill, DRM, input, clock.

  px             A seat. Every running thing sits in one.

  body / limb    theatre.md's tier distinction: always-on shared organs
                 (ksound, knetd) vs app limbs (a player, a browser).

  dom0           The captain's safe (starship.md). The cold vault lives here.

  seat grade     RETIRED 2026-11-14 — subsumed by ENVIRONMENT (what walls a
                 process: host/pen/brig/plank) + PERMISSIONS (what's reachable:
                 grant tree / partitions). The old starship ladder maps:
                 bridge=host, wardroom/quarters=pen, brig=brig.

---

## Apps vs placements (the two-axis fix — LOCKED 2026-10-14)

  APP            WHAT. A process that paints a full-screen SURFACE: browser,
                 kfiles, kmedia, office. Knows nothing about slides, peeks, or
                 fullscreen. Never learns the word "slide."

  SURFACE        The pixel rectangle an app hands over. The seam between WHAT
                 and WHERE.

  PLACEMENT      WHERE. What the system does with a surface: slide, peek,
                 fullscreen, overview-mini. Decided by the system, never by
                 the app.

  SLIDE          A PLACEMENT (a deck slot), NOT an identity. An app is placed
                 in a slide; it is never "a slide." Demoted from the old
                 "app == slide" smear.

  PEEK           A placement: the left/right screen-edge slivers. Widgets live
                 in the peek strips.

  FULLSCREEN     A MODE a placed surface enters (fullscreen.md), not a
                 position.

  OVERVIEW       A placement: the grid-of-minis. Never "sentinel."

  compositor     A WM-painted thing (media card, home/launcher, overview) that
  surface        RIDES a placement. Not an app, not a slide.

---

## App internals (what's inside CONTENT)

  content        Everything INSIDE an app/slide: model + state + presentation.
                 The plain word for "the inside." Never called a brain.

  scanner        The disk-walk that fills model + cache. `find`-in-Zig, not a
                 daemon, not a server.

  model          The derived structure — series/season/episode, collections.
                 The "understands it" part.

  state          The user's data — watch-state, resume positions. Safe to
                 corrupt; rebuilt from the disk.

  cache          The rebuildable view of the disk. Disk is truth, cache is a
                 view (no-server.md + library-model.md).

  presentation   The pixels an app paints: wall, cards, pills, chrome.

---

## Confinement & environment (cells.md + environment.md)

  host (native)  NO wall — our code, signed, nothing foreign. The valuables
                 live here. Lowest attack surface, zero containment.

  pen (kcell)    Namespaces + user-ns remap + cap-drop. Foreign DISTRO, our
                 code. Native speed, no hypervisor.

  brig (KVM)     A whole separate kernel. Foreign CODE, our distrust.

  plank          Cell type 3 — own kernel + own compositor (a full separate
                 desktop). The deepest cell; the wild. Heaviest wall.

  environment    Where an app runs — host/pen/brig/plank — chosen at INSTALL,
                 shown by a glow on the focused pill. Per-app, never a
                 user-switchable profile.

  glow           The containment colour: a soft transparent ring around the
                 focused pill. host=ORANGE (muted), pen=LIME, brig=ELECTRIC
                 BLUE, plank=ELECTRIC PURPLE — muted home, electric cells.

  overboard      The DISCARD verb — process-death-is-the-kill, extended to a
                 whole cell/guest ("cast overboard").

  micro-brig     The lean foreign-code guest: stock kernel + minimal initramfs
                 + one trusted binary.

## Naming (naming.md)

  RatuKidulTech   The COMPANY / owner — "Ratu Kidul", the Queen of the Southern
                  Sea; the wife's mark, the legal entity.
  Kidul Systems   The PRODUCTS — networking / security / OS; what you buy.
  KidulWorks      The CODE — B&B's workshop, the maker-mark, never public.

                  Three names, three jobs: owner / products / code.

  Kidul           The interoperability word — "is it a Kidul?" = "can I plug in
                  my drive + peripherals and use your screen to do my work?"

  Kidul TV        The computer TV — Granny's box, the home device (ORANGE).
  Kidul PC        The desktop / laptop (LIME).
  Kidul Router    The mesh edge / krouter (ELECTRIC PURPLE).
  Kidul Server    The headless workhorse (ELECTRIC BLUE).

                  One OS, differentiated by INSTALL (which role is laid down).
                  The category word is PERMANENT. Device colour = its primary
                  environment colour (orange home -> purple edge).

  Domains         ratukidultech.com (company) · kidulsystems.com (products) ·
                  kidulworks.com (code). app_id root com.kidulworks.* STAYS.

  SlideDeck       The compositor / WM — code-only, never public.
  KSD             Kidul System Distro — internal registry, never public.
  KWEB            The owned mesh.

---

## The resident daemons (-d = resident)

  kushd          usher (lifecycle). See above.
  kplayd         playback — demux, decode, the one clock, the video surface.
  ksound         audio — the loudness ladder, floor table, routing.
  knetd          network — DHCP/netlink, the brig for the network arm.

---

## The pipes (one socket = one authority)

  kplay.sock           kmedia → kplayd (playback verbs).
  kidulwm-control.sock external → WM (seat/focus/scene control).
  ksound.sock          everyone → ksound (loudness/routing).
  kushd.sock           the bill (seat/unseat, backoff).
  k-link bridge        cell → host (the socket bridge, cells.md).

The pipe rule (slide-process.md): adding a NEW thing that talks to another
process means adding a VERB on an existing pipe, not a new pipe. A new pipe
means a new authority — that is the smell.

---

## The one rule that holds it together

ONE JOB PER PROCESS, ONE SEAM PER AUTHORITY, ASK-DON'T-REACH. A process that
reaches into another process's inside (the WM scanning a drive, a slide decoding
a frame, an app managing windows) is the bug. Find it, move the job to the block
that owns it, delete the second owner. Every architectural fix in this codebase
is that one move.

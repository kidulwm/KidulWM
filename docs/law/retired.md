# LAW — Retired: words we do not build on

CUT 2026-11-28, Barticus present:

  "rkt-dashboard was something from WAY BEFORE WE STARTED ON KSD & was to be 100%
   retired from anything we do 'it uses rust for gods sake' the only thing it was kept
   around for was to be a reference if we wanted to revisit the notifications & usb
   ruling >>>>>> & zero to be built on it ever !!!! so that should be nowhere near the
   KSD code >>>>>> or even still in our vocabulary"

## The retired list

  rkt-dashboard      retired. Rust. Pre-KSD. Zero lines, zero patterns, zero vocabulary
                     in KSD code.
  Rust               not a candidate language for KSD, ever. Zig is the language.
  systemd            not a candidate: on KSD it is the beast we replace (kushd/kdevd);
                     on the host it is the plumbing we do not touch (scope.md).
  NetworkManager     replaced by knetd.
  polkit             not in the image, not wanted.
  dbus               not a dependency. libdbus may load; no daemon, no session bus.

## The one exception, named so it cannot grow

rkt-dashboard survives ONLY as a READ-ONLY reference for two rulings:

  1. the notifications ruling   (docs/law/notifications.md)
  2. the USB ruling             (docs/law/device-proof.md)

Read it, quote it in a census line if it settles a question, and nothing else. When
both rulings are settled the repo goes to cold storage and the name leaves the lexicon.

## Census of the leak (2026-11-28, before this law)

  KidulWM: 5 files — README.md, src/server.zig, src/input/keyboard.zig,
           src/dm/render.zig, src/ui/notifications.zig
  Ledgers: CENSUS-NOTES.md + DOCKETS.draft.md — 29 mentions
  Others:  knetd/KNOWN_WATCHER.md, kushd/docs/input-trust-gate.md,
           KidulWM/docs/{log,archive,skills-backup}/…, aig/src/link/Wasm*.zig
  Total:   20 files under the KSD trees.

The purge docket (DOCKETS: "RETIRED-WORDS PURGE") marks each mention RETIRED in place —
archive, never delete — and fixes the live source comments first.

## Enforcement

- Pre-flight, scoped so it can actually be run: grep the PLAN's own proposal prose (the
  "what we will build" lines) and any NEW file or comment, not the law text — live law must
  name a word to forbid it, so `scope.md` and `kdevd.md` are excluded by construction.
  A hit means the plan is proposing work on a retired thing. Reword or stop.
- Pre-action: the same words in a proposed design are a RED FLAG raised to Barticus,
  not a decision to be made quietly.
- Never: a new file, module, comment, variable or slide named after a retired word.

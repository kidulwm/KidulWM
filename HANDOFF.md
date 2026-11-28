# KidulWM HANDOFF — the session bridge

ROLE: handoff. RECYCLED each relog, never appended. The previous bridge is
docs/archive/HANDOFF-diary-2026-11-27b.md (git history = the record; find past
sessions with session_search). Live state lives in the ledger, not here.

## Read order on relog

  1. /home/dad/dev/SYSTEM.md      the constitution — I1-I7 + phase order (arbiter)   [symlink -> docs/ledger/]
  2. /home/dad/dev/KSD-INDEX.md   the map — every doc's role + the STALE list        [symlink -> docs/ledger/]
  3. CENSUS-NOTES.md              the ledger — READ THE "CURRENT STATE" BLOCK FIRST
  4. DOCKETS.draft.md             open work — top non-DONE docket = next action

## Where we are (2026-11-28 12:00, host · KidulWM)

  ALL REPOS CLEAN AND PUSHED. KidulWM @ 72a0532 + this ledger commit. ktty @
  f7bda88..dbecebf (cursor breath, host-deployed, drive carries 3a95719).

  LANDED THIS SESSION (all signed B&B, all pushed):
    81d8eba  THE DOOR — Down on the AI pill in usersHome spawns `ktty -e hermes`.
             Until this the pill was decoration: the only route to Bob was to
             already own a terminal. Keypress UNTESTED (input is not provable
             headlessly).
    1d4cb9f  eyes.zig vendored from kbrain (gold almonds), strip harness added.
    3a21572  THE GAZE — Activity = attend|listen|read|think|speak read as the
             attend/listen split; `read` follows the printed text (text_x 0..1),
             "the gaze IS the progress indicator". poseWith() stays pure.
             Two pupil-escape bugs found and closed by comptime guards.
    72a0532  THE PEEK CELL — replaces the focused app's name under the track,
             follows focus; AI's peek is the face, its own transparent node on a
             100ms self-extinguishing timer with a monotonic-DERIVED phase.

  S0 ON THE DRIVE (earlier today): /usr/bin 10 -> 368 entries ("less is best"
  prune applied). ktty on the drive is the cursor-breath build. S1 (reach Bob:
  python + hermes on /dev/sda1, bind-mounted) is the NEXT DRIVE CUT and is not
  started — the plan is written in the census.

## NEXT — the relog test (Barticus boots, I read)

  KidulWM's eyes work is code-green and runtime-UNPROVEN. One relog settles it:

    rm -rf .zig-cache zig-out && zig build      (the provenance stamp freezes in .zig-cache — a
                                                 binary built today from 72a0532 still reported
                                                 81d8eba until the cache was wiped)
    install the binary                          (he relogs; never restart his WM)

  Then on hardware, in this order:
    1. AI pill focused -> peek cell under that segment, two gold almonds, gaze
       wandering, ONE slow blink a minute (3.3s lid-close).
    2. Library focused -> cell follows the focus, eyes GONE — no orphaned face.
    3. bar closed / other slide -> FRAMETRACE ft_eyes FROZEN, `top` flat. If the
       tick costs anything when idle it is lying and the fix is in eyeTick.
    4. Down on AI -> ktty opens with hermes.

  Then: docs/law/assistant-eyes.md so #55 (overlay Bob) inherits a law, not an
  opinion. Barticus's destination for the face is ABOVE the bar; today it sits in
  the peek cell, and that move is a change of position, not of structure.

## Then — the drive

  HOST-ONLY work is now AHEAD of drive work: ktty cursor breath and the eyes are
  both deployed on the host and neither is on the drive. Deploy both, then S1.
  The ktty hover-fix boot test still stands as an open ask.

## Trip wires

  Deploy trap: build ReleaseSafe (-Doptimize=ReleaseSafe), mv-over swap
    (sudo cp .new + chmod + mv), keep the .bak, and NEVER restart the running
    compositor for Barticus — relog is his call.
  ld.so.cache: `strings /mnt/ksd/etc/ld.so.cache | grep <lib>` before promising
    a library resolves.
  The drive is written by mounting rw, cp, remount ro (labels KSD-ESP / KSD-root,
    never device numbers).
  KNOWN_CMDS.md  host build/deploy/control + slice router.
  AGENTS.md      secrets map + agent strategy + build gotchas.

## Carried, not blocking

  COLUMNS first cut (docs/law/columns.md) — after the eyes are proven.
  SEAT TABLE code — parked on park/resume proof (app-node.md §5).
  CLAIM/CARVE, #59 PARTITIONS [LATER], ksd-kernel (6.1G) and tools/ (461M)
  deliberately not backed up — reproducible.

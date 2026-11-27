# KidulWM HANDOFF — the session bridge

ROLE: handoff. RECYCLED each relog, never appended. The previous bridge is
docs/archive/HANDOFF-diary-2026-11-27.md (git history = the record; find past
sessions with session_search). Live state lives in the ledger, not here.

## Read order on relog

  1. /home/dad/dev/SYSTEM.md      the constitution — I1-I7 + phase order (arbiter)   [symlink -> docs/ledger/]
  2. /home/dad/dev/KSD-INDEX.md   the map — every doc's role + the STALE list        [symlink -> docs/ledger/]
  3. CENSUS-NOTES.md              the ledger — READ THE "CURRENT STATE" BLOCK FIRST
  4. DOCKETS.draft.md             open work — top non-DONE docket = next action

## Where we are (2026-11-27 21:20, close-out session)

  EVERYTHING IS SAFE. All repos clean and pushed to Codeberg; kmedia @ 3161a19
  (player + library + sink caps + plumbing). KidulWM @ this commit. The brain
  itself is versioned now: SYSTEM.md, GLOSSARY.md, CARD-CENSUS.md,
  CLONE-ROAD-BACKUP.md, DOCKETS.draft.md and KSD-INDEX.md live in
  KidulWM/docs/ledger/ with symlinks at ~/dev. Non-git dev trees are tarred to
  /mnt/sda_backup/ksd-dev/2026-11-27/dev-nongit-trees.tar.gz.

  THE OLD HOLD IS LIFTED. "Do not commit the kmedia tree until we have a working
  player" was Barticus's instruction and he lifted it tonight: the tree IS
  committed (minus PII, scanned clean — the only address is the house identity
  B&B <bnb@ratukidultech.com>). Nothing was lost; nothing needs re-finding.

  LOCKED TODAY, code not started (docs/law/):
    columns.md     FLOW vs DECK — one column per open instance, the bar is the
                   index, QUIT on a flow goes HOME, THE SEND is user-only.
    seat-table.md  one pipe, one holder, pause never kill (SEAT/EAR/NOTHING).
    kidul-flow.md and back-home.md are now scoped: the flow screen's law, the
    deck screen's law. Two rooms, two laws, nothing deleted.

  DEPLOYED BUT UNVERIFIED: kplayd 514a7ed5 (sink caps, EDID), kmedia f9d989ed,
  kidulwm 86acfc2a (video fullscreen order), 10-ksd-alsa.conf. Drive is back to
  ro. Every rollback is one rename.

## NEXT ATTACK — THE BOOT TEST (docket #1, Barticus boots, I read)

  ONE boot decides five things. Read in THIS order and write each answer in the
  census before touching code:

  1. FULLSCREEN ORDER — `fullscreen enter` present in kushd-kidulwm.log's
     FRAMETRACE? Present = the video-fullscreen fix holds. kplay climbing with a
     black picture and no `fullscreen enter` = the order is still wrong.
  2. TV SOUND — ksound's stream reaching state 4 (STREAMING) and AUDIBLE with
     the wall still up. Music must never take the screen.
  3. TV HOTPLUG — unplug and replug the USB-C Kogan (DP-3). NOT the HDMI port: that one is wired to
     the dGPU (no MUX) and is not the product path; the USB-C DP-alt lane runs through the iGPU, which
     is what we ship. Same Intel HDA codec, same pins, same ELD — only the DRM connector type differs,
     which does not matter for audio. Verified on the host 2026-11-27: one ELD (eld#2.13, "HDMI") on
     pin node 0x0a -> dev 1 -> converter 0x03 -> PCM hw:0,3 = the exact PCM 10-ksd-alsa.conf calls the
     TV sink. Best read: boot with it UNPLUGGED, then plug it. Sink appears with no restart = hotplug
     proven, kudevd likely unnecessary. Sink never appears = that is the finding. A static drop-in
     CANNOT do this; that is the point of the test.
  4. DP-3 — renders climbing, not frozen (the freeze was rendered=126 while
     eDP-1 climbed).
  5. IF A MOVIE BAILS — `[kplayd] close: reason=...` names it: isDone pos/dur |
     client_close | client_stop | new_open | shell_closed.

  Logs: /mnt/ksd/var/log/{kushd-kidulwm.log, kushd-kplayd.log,
  kushd-wireplumber.log}. Time barometer before reading anything:
    mount | grep /mnt/ksd   -> ro?
    find /mnt/ksd -newermt "YYYY-MM-DD HH:MM"   -> empty = these ARE the last boot.

## THEN — COLUMNS first cut (docket #2, after the boot result is in)

  Build from docs/law/columns.md, never from the draft. Smallest honest slice
  that proves the model:

    the bar        src/ui/users_bar.zig      one pill per app, count, paging edge
                                             buttons, cold vs open state
    the row        src/core/slidedeck.zig    grouping, insert right of the group,
                                             focusNext/focusPrev = sideways
    the verbs      src/server.zig            focusNext/focusPrev (3912/3938),
                                             quit -> UserHome on a flow
                   src/input/keyboard.zig    arrows/Enter/Esc/QUIT mapping
                   src/config/keybinds.zig   XF86HomePage currently UNBOUND — bind it
    the role bit   per OUTPUT NAME, never an index (config latch until settings)

  First test app: ktty multiples (open a second terminal, watch the count, walk
  the group, quit and land on the pills). That one run exercises R2, R5, R6, R11.

## THEN — SEAT TABLE (docket #3)

  Parked deliberately until the boot proves park/resume (app-node.md §5).
  Arbitration built on an unproven pause is a sand castle. When it opens, the
  first slice is: transport keys -> the holder (they parse today, bound to
  nothing), then the table with ksound's existing cork/uncork.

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

  CLAIM/CARVE (subvolume, re-seat, privacy guard, kidulKey lanes) stays parked
  behind the boot. #59 PARTITIONS parked [LATER]. ksd-kernel (6.1G) and tools/
  (461M) deliberately not backed up — reproducible.

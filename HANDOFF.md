# KidulWM HANDOFF — the session bridge

ROLE: handoff. RECYCLED each relog, never appended. The previous bridge is
docs/archive/HANDOFF-diary-2026-11-28-eyes-ktty.md (git history is the record;
past sessions via session_search). Live state lives in the ledger, not here.

## Read order on relog

  1. /home/dad/dev/SYSTEM.md      the constitution — I1-I7 + phase order      [symlink -> docs/ledger/]
  2. /home/dad/dev/KSD-INDEX.md   the map — every doc's role + the STALE list [symlink -> docs/ledger/]
  3. CENSUS-NOTES.md              the ledger — the CARD at the top is the position
  4. DOCKETS.draft.md             open work — top non-DONE docket = next action

## Where we are (2026-11-29 15:55, host · KidulWM)

  ALL REPOS CLEAN AND PUSHED as of this bridge (KidulWM = the ledger commit
  under it; klipd = bbed196, v0.4).

  LANDED THIS SESSION (signed B&B):
    cea7f9a  LAW klipboard.md AMENDMENT A-E — per-owner = per-uid seating, klipd
             is a `user` BODY re-seated at the flip, ZEROIZE, vault OUT of the
             clipboard path, kidulKey = door + cross-app grants, never per-paste.
    ed1a1dd  LAW scope.md THE TWO SURFACES — the host is TEST ONLY (scripts run,
             nothing installed); /mnt/ksd* is FULL ACCESS including installing
             organs, because installing is not executing.
    15ed714  one suite, one copy — the scratch suite is a SYMLINK to the repo.
    bbed196  klipd v0.4 §C — scrub on replace/TTL/exit, RLIMIT_CORE=0 +
             PR_SET_DUMPABLE=0, TTL 600s on .standard, sweep rides the poll loop.
             13/13 in tests/spec-c.py. ON THE DRIVE: sha256 5011af3a… both sides,
             klipd.prev = v0.3, drive remounted ro.
    466e6e6  LAW NOTE UNDER C — the flip is SIGKILL and uncatchable, so a flip is
             covered by the no-core door alone. Never make the flip catchable.

  NOT DEPLOYED, ON PURPOSE: kushd. Tree build 62aab13c (12:48, HEAD b6d9084
  "class: owner-restricted") is NOT on the drive; the drive carries a725d40a and a
  byte-identical .prev taken 15:16 — a prepared deploy that never landed.

## NEXT — one boot, and it answers everything

  THE TOP DOCKET is "THE NEXT KSD BOOT — THE CHECK", items 0-6, in order. It now
  proves §C too: item 2 gains the daemon's own "hardened: … dumpable ? -> 0" line
  and item 3 gains the 10-minute TTL paste. Read it from DOCKETS, not from here.

  BOOT IT WITHOUT TOUCHING THE UEFI MENU (Barticus's ask — default drive untouched):

      sudo efibootmgr --bootnext 0001 && sudo reboot

  Boot0001 = "KSD" (Limine -> vmlinuz-ksd -> kboot). ONE boot only; the next reboot
  returns to Boot0000, the host. Change of mind before rebooting: `sudo efibootmgr -N`.
  Boot0004 "KSD-direct" is the straight-vmlinuz variant. THE AGENT NEVER RUNS THIS —
  host-guard refuses efibootmgr (scope L1, human-supervised), which is correct.

  Read back from the host afterwards: sudo /home/dad/dev/KidulWM/tools/boot-watch.sh

## Trip wires

  Deploy: build ReleaseSafe, keep the .prev, cp the new file, mv-over if the target
    is busy. NEVER restart the running compositor for Barticus — relog is his call.
  Remounts must NAME THE LABEL: `sudo mount -o remount,rw LABEL=KSD-root`, and ro after.
    A path-only remount is refused by the gate, and rightly.
  Writes into /mnt/ksd need sudo (the mount is root-owned) — `cp` without sudo is EACCES,
    which reads like a bad mount and is not. It cost a round trip this session.
  ld.so.cache: `strings /mnt/ksd/etc/ld.so.cache | grep <lib>` before promising a resolve.
  KNOWN_CMDS.md  host build/deploy/control + slice router.
  AGENTS.md      secrets map + agent strategy + build gotchas.

## Carried, not blocking

  pill provenance (R6: land on USERHOME with that pill focused) · version the device
  daemon tree · kmedia ch.name_len OOB · coldplug-flag + SIGTERM · RETIRED-WORDS PURGE
  (20 files) · session.log rotation · COLUMNS first cut (docs/law/columns.md) ·
  SEAT TABLE code (park/resume proof) · CLAIM/CARVE, #59 PARTITIONS [LATER] ·
  ksd-kernel (6.1G) and tools/ (461M) deliberately not backed up — reproducible.

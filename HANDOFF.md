# KidulWM HANDOFF — the session bridge

ROLE: handoff. RECYCLED each relog, never appended. The previous bridge is
docs/archive/HANDOFF-diary-2026-11-29-ktty-klipd.md (git history is the record;
past sessions via session_search). Live state lives in the ledger, not here.

## Read order on relog

  1. /home/dad/dev/SYSTEM.md      the constitution — I1-I7 + phase order      [symlink -> docs/ledger/]
  2. /home/dad/dev/KSD-INDEX.md   the map — every doc's role + the STALE list [symlink -> docs/ledger/]
  3. CENSUS-NOTES.md              the ledger — the CARD at the top is the position
  4. DOCKETS.draft.md             open work — top non-DONE docket = next action

## Where we are (2026-12-02 09:35, host · the weather lane, after boot 30)

  HEAD 0d46a35, DEPLOYED to the drive (sha c6d67b75, 8,704,304 B, ro) and not yet booted.
  The left column's wait is the moon's amber rim — thicker, and BREATHING while the
  producer is late — with no balls anywhere; the balls moved to src/util/load_balls.zig,
  VERTICAL and one-lit, reserved for kbrowser's Downloads indicator. The reader now polls
  on the warning tick (2 s miss gate, monotonic ms, first poll always runs), which is the
  actual answer to "it took ages compared to the beacon": the read used to wait for the
  next MINUTE boundary. The recovery line prints the reading's file age so the next boot
  measures the wait in one line. The line-width ladder (style.lineScale) is house-wide:
  beacon hairlines and every moon rim take it; 2 px at a 3x factor up.

  ONE BOOT OWES THE VERDICT: header 0d46a35, the rim breathing, and "(file Ns old)".
  The full claim list is the CARD in CENSUS-NOTES (2026-12-02 09:30).

## Where we were (2026-11-30 23:35, host · KidulWM, after the boot-21 read)

  NET is the live lane. Boot 21 (23:17:41) carried HEAD 7269757 and the absolute-deadline
  DHCP window RAN — acceptance met on shape, bound 15.304 s, and the 1.8 s over-run is now a
  named code fact rather than a mystery (see below).

  THE FIX IS ON THE DRIVE (23:50, commit 1129910, binary sha e9612121 == tree, old archived at
  /var/archive/usr-local-bin-20261130-2350/, drive ro again): setRecvWindow takes a 100 ms
  SLICE and ONLY the deadline ends the ACK window. A/B on the new rig
  rig/veth-dhcp-deadline.sh, same stimulus: old 15435 ms detect, new 8005 ms. rig/veth-dhcp.sh
  still PASSES. ONE BOOT OWES THE VERDICT, and the boot is Barticus's call.

## Landed this session (2026-11-30, bobdotrix — ledger + law, no code)

  uncommitted here, then committed as one B&B-signed ledger commit:
    CENSUS-NOTES.md      new CARD (boot 21) + the boot-20 block demoted to SUPERSEDED.
                         Numbers, the report's three false lines, the browser clock
                         anomaly, the ALC295 note, and the krouter doctrine.
    docs/law/krouter.md  NEW — DOCTRINE (not locked): the krouter = BOSS OF THE LAN
                         (lease, roster, door, edge, name, witness; cardinal sin =
                         silence), local secure connect = a rendezvous that may
                         INTRODUCE never IMPERSONATE (name not frozen; working word
                         rdv), SYN -> SYN-ACK as the product with the boot-21 budget
                         table as its yardstick. Extends power-states.md; the GATE
                         before any router-stance code.
    docs/ledger/KSD-INDEX.md   krouter.md registered, law count 72 -> 73.
    docs/ledger/DOCKETS.draft.md  DOCKETS 75-79 (the net lane), priority below the
                         `next` ORDER line, fired by cue ksd.
    docs/archive/HANDOFF-diary-2026-11-29-ktty-klipd.md  the bridge this one replaces.

  knetd repo (separate, codeberg): HANDOFF.md gained the boot-21 section; the skill
  reference net/knetd/references/first-connection-budget.md gained the same.

## THE NUMBERS THAT MATTER (boot 21, boot-relative ms, one clock with kernel.log)

    2114 t0 witness open · 2114 usher seats 15 acts · 3306 assoc-psk (2412 MHz, -28 dBm)
    5378 dhcp start (4-way = 2.07 s, the constant) · 5467 REQUEST
    5572 CPE ARP op=1 probing .101 AND our kernel's op=2 answer, same ms
    9631 / 15087 CPE WAN-forwards traffic AT .101 (it holds our MAC) — still no ACK
    15087 win close: 8000ms window, 8 pkts, no ACK · 15091 fresh cycle (+4 ms)
    15296 ACK · 15304 bound .101/24 gw .1 · resolv.conf 23:17:56 = boot + 14.9 s
    desktop seated 2.11 s (logged) · page: submit +33 s, content +44 s, ~3.2 MB

  THE MECHANISM (docket 75): deadline armed 5467 -> 13467, NOTICED 15087, because the check
  sits at the top of a loop blocked in recv() with SO_RCVTIMEO = the whole window. Worst
  case a full window late on EAGAIN.

## NEXT — in order, and none of it needs a relog to start

  1. NET, deployed 23:50: docket 75 is ON THE DRIVE (1129910, sha e9612121). Give it its boot.
     ACCEPTANCE: exactly one close at +8.00-8.20 s after REQUEST, bound ≈ 13.65 s (was 15.30).
  2. Docket 76 rides the same boot: handshake lines become fingerprints (no 64-char hex runs).
  3. Docket 77 first, then 79: the browser cannot date its own launch (header 18 min behind
     the boot), and 18 s sits between network-up and the page's submit.
  4. Docket 78: Barticus reads docs/law/krouter.md back — LOCK (with corrections) or cut, then
     the one-page rdv spec. NO router-stance code before both.

  Boot it without touching the UEFI menu (Barticus's ask — default drive untouched):

      sudo efibootmgr --bootnext 0001 && sudo reboot

  Boot0001 = "KSD" (Limine -> vmlinuz-ksd -> kboot). ONE boot only; the next reboot returns
  to Boot0000, the host. Change of mind before rebooting: `sudo efibootmgr -N`.
  THE AGENT NEVER RUNS THIS — host-guard refuses efibootmgr (scope L1, human-supervised),
  which is correct.

  Read back from the host afterwards: python3 /home/dad/dev/KidulWM/tools/ksd-boot-report.py
  (read it, then VERIFY its red lines against the boot's own block — three of them are false
  in the shapes listed in the CARD).

## Trip wires

  Deploy: build ReleaseSafe, keep the .prev, cp the new file, mv-over if the target
    is busy. NEVER restart the running compositor for Barticus — relog is his call.
  Remounts must NAME THE LABEL: `sudo mount -o remount,rw LABEL=KSD-root`, and ro after.
    A path-only remount is refused by the gate, and rightly.
  Writes into /mnt/ksd need sudo (the mount is root-owned) — `cp` without sudo is EACCES,
    which reads like a bad mount and is not.
  NET: never shorten the 8 s window (it is the price of asking), never restore the 4-rung
    ladder, never ship a fourth answerer for the CPE's ARP probe (H3 is dead with a receipt,
    21 of 21 boots). The beacon reads the LEASE (docket 74), never the link and never the
    offer hook — "up early is not bound", and Granny would be fooled the same way.
  A browser launch cannot be dated from kidul-browser.log's "=== launch" header (docket 77).
  ld.so.cache: `strings /mnt/ksd/etc/ld.so.cache | grep <lib>` before promising a resolve.
  KNOWN_CMDS.md  host build/deploy/control + slice router.
  AGENTS.md      secrets map + agent strategy + build gotchas.

## Carried, not blocking

  pill provenance (R6: land on USERHOME with that pill focused) · version the device
  daemon tree · kmedia ch.name_len OOB · coldplug-flag + SIGTERM · RETIRED-WORDS PURGE
  (20 files) · session.log rotation · COLUMNS first cut (docs/law/columns.md) ·
  SEAT TABLE code (park/resume proof) · CLAIM/CARVE, #59 PARTITIONS [LATER] ·
  ksd-kernel (6.1G) and tools/ (461M) deliberately not backed up — reproducible.

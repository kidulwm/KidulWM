# KidulWM HANDOFF — the session bridge

ROLE: handoff. RECYCLED each relog, never appended. The bridge this one replaced is
docs/archive/HANDOFF-diary-2026-12-02-boot30.md (git history is the record; past
sessions via session_search). Live state lives in the ledger, not here.

## Read order on relog

  1. /home/dad/dev/SYSTEM.md      the constitution — I1-I7 + phase order      [symlink -> docs/ledger/]
  2. /home/dad/dev/KSD-INDEX.md   the map — every doc's role + the STALE list [symlink -> docs/ledger/]
  3. CENSUS-NOTES.md              the ledger — the CARD at the top is the position
  4. DOCKETS.draft.md             open work — top non-DONE docket = next action

## Where we are (2026-12-02 17:40, host · after boot 34, no boot since)

  HEAD 950ebae (B&B-signed, KidulWM) / 8eb03a0 (kmedia), both pushed.
  DEPLOYED 17:40, drive back ro, ONE mount:
    kidulwm  d4120aa282e9327dca2b26755370909299ccfaea7951bb37e14837484d789be1
    kmedia   1f5a5b8d2df11e75ed0c26378d42b8a67accebad51aaedc49fb7012555b54eea
  Rollback: /mnt/ksd/var/archive/usr-local-bin-20261202-1740.tar.gz (both, pre-change).

  THE WALK UP (his ask, and the fix the 15:30 session died holding): KidulHome is
  "the state with nothing focused" — the EMPTY DECK *and* `.before_first` (↑ out of
  the usersBar). `SlideDeck.atKidulHome()` is the one predicate; the overlay used to
  key on `slides.len == 0` alone and the walk up landed on wallpaper. Probed
  headless: ON (deck empty) → OFF → ON (holds slides); boot and ↑ frames differ by
  544 px (the clock). The "Kidul TV" wordmark above the bar is GONE (the face, the
  pair and the mark are the candy); the air between face and track is one flat
  colour in usersbar-test. kmedia — the Library — now DECLARES the WALL as its top
  spot over kidulwm-control.sock, so ↑ at its landing leaves to the usersBar and ↑
  again reaches KidulHome.

  ONE BOOT OWES THE VERDICT: ↑ out of the usersBar = the KidulHome picture (pair +
  hero, no bar), ↓ back = the bar with NO title above it, and Up at the Library
  landing → usersBar → KidulHome. RIDERS on this deploy (census says so plainly):
  kmedia went Debug(19.9 MB, Nov 27) → ReleaseSafe(5.4 MB) and brings the sink-caps
  commit 3161a19 with it.

  PRIOR — kept as history until the next recycle (all of it deployed 14:30, 9336a8b7…):

  THE MARK'S HOME (his report after boot 34: "the logo doesnt show on the KidulHome
  -> the landing" but it DID show above the face): the hero was painted by the
  `.home` CARD painter, and KidulHome is the EMPTY DECK — no card at boot, so no
  hero. It now rides `users_bar.paintLanding` (the landing overlay, with the pair);
  the little one moved onto the brow as the THIRD EYE (54 px, 8 px above the lids).
  home-test's landing case calls the product's pass now — it used to re-draw the
  pair itself, which is why a missing hero shipped green.

  THE CARVE (his three asks after boot 34, all measured in the harnesses):
    - the pair's SIDES: PAIR_INK_SHIFT is given back at the PAINTER's scale
      (scale_f * k, not k) and 9.0 not 6.0 → ink gaps 63/64 at 1080 and 65/63.5
      LOGICAL on the 4K TV (were 63/70 and 65/73 — "the left seems a little closer
      than the right"). kwidget-test now asserts |left-right| <= 2 px and carries a
      3840x2160@2 panel (the real DP-3 glass).
    - the usersBar: track = w * 0.80, the fraction kidul-browser authors its
      search/address bar at (1536 px at 1920; 5 x 280 = 1400 read 68 px short a
      side), dead-centre on the output, segments 307.2. usersbar-test measures the
      drawn edges (191..1729) instead of re-reading the constant.
    - BOB ABOVE THE BAR: eyes.zig in the top third, centred between the two kwidgets
      and centred in the band above the CFC'd bar, with 96 px of logo room left above
      him. Its own transparent node on the eyes tick (10 fps) — never in the card.
      THE FACE IS THE ACCIDENTAL HIT and it is LAW: the PILL's face (drawEyes at
      .attend — EYE_SHRINK 0.90 + its softer nose) in the 872x308 box. Two
      "improvements" to match bobPI lost it; bobPI's face stays in eyes.zig for
      docket #55 and the home must not call it. usersbar-test pins both by pixel.
    - THE FIVE PILLS WEAR FIVE TONES (13:11): AI gold, Games purple, Library blue,
      Search green, Sign In orange — the theme's meaning slots, soft (idle 0.20,
      focused 0.34, one hue two levels). Track border + kwidget borders stay neutral.
      First cut; he re-cuts the mapping by eye.

  ONE BOOT OWES THE VERDICT: header kidulwm=39eb879; the pair's two ink gaps even to
  the eye; the bar's ends level with the browser's searchbar on the SAME output; Bob
  blinking above the bar with clear air above him for the logo.

  THE NET LANE IS UNCHANGED AND STILL OWED: assoc 3.3 s / bound 13.58 s, identical
  across the last seven boots. The 8 s first-DHCP-cycle tax (cycle 1's REQUEST is
  never ACKed; cycle 2 ACKs the same address in 30 ms) is the floor and it is NOT
  docketed yet. The probe witness now prints errno=13 (EACCES) and has never printed
  one ok line — a permission question, not a link question.

## NEXT — in order

  1. DOCKET THE 8 s TAX: read knetd's DHCP window code for why cycle 1's REQUEST is
     never ACKed while cycle 2's identical REQUEST is ACKed in 30 ms. Until it is
     measured, "the network is slow" keeps being true at 13.5 s.
  2. The probe witness: map errno=13 to the missing capability and give it a failure
     line that names the cause, then prove one ok line in a boot block.
  3. The handshake lines in the net log still print derivation inputs — stop printing
     them (the file is already 0600; this is not a mode fix).
  4. Or whatever his next cue names — the cue words are in the situational-awareness
     skill, and the ledger card outranks any note here.

  Boot it without touching the UEFI menu (Barticus's ask — default drive untouched):

      sudo efibootmgr --bootnext 0001 && sudo reboot

  Boot0001 = "KSD" (Limine -> vmlinuz-ksd -> kboot). ONE boot only; the next reboot
  returns to Boot0000, the host. Change of mind before rebooting: `sudo efibootmgr -N`.
  THE AGENT NEVER RUNS THIS — host-guard refuses efibootmgr, which is correct.

  Read back afterwards: sudo python3 /home/dad/dev/KidulWM/tools/ksd-boot-report.py
  (then VERIFY its red lines against the boot's own block — three of them are false
  in the shapes listed in the CARD).

## Trip wires

  Deploy: build ReleaseSafe with -Drev=<sha> -Dkmedia-rev=<sha>, prove the rev in the
    BYTES (strings: new 1, old 0), archive the whole bin dir as a tar (naming an organ
    in a tar command is refused — the DIRECTORY is fine), cp, sha both sides, sync, ro.
  Remounts must NAME THE LABEL: `sudo mount -o remount,rw LABEL=KSD-root`, and ro after.
    A path-only remount is refused by the gate, and rightly.
  Writes into /mnt/ksd need sudo (the mount is root-owned) — `cp` without sudo is EACCES,
    which reads like a bad mount and is not.
  A GEOMETRY NUMBER ASSERTED AGAINST ITS OWN SOURCE PROVES NOTHING. The first cut of the
    bar-width carve anchored track_y to a width-derived height and painted the bar at
    y=920 on a 1080 panel while every numeric assert passed; only the harness's pixel
    scan caught it. Scan the rendered surface for the edge you claim.
  NET: never shorten the 8 s window (it is the price of asking), never restore the 4-rung
    ladder, never ship a fourth answerer for the CPE's ARP probe (H3 is dead with a
    receipt, 21 of 21 boots). The beacon reads the LEASE (docket 74), never the link and
    never the offer hook — "up early is not bound", and Granny would be fooled the same way.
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
  The small logo that goes ABOVE the home face is not drawn yet — HOME_FACE_LOGO_ROOM
  (96 px) is the reserved space, not the artwork.

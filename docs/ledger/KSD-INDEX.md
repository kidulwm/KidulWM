# KSD INDEX — the whole system at a glance

This is the map. Read it before working. If a doc is not listed here it is
either ARCHIVE (retired, git-history only) or UNCLAIMED (flag it — it is
either promoted into the map or archived). SYSTEM.md is the arbiter; this
index says WHERE everything lives and what STATE it is in.

## The anti-staleness rule (why this map is worth keeping)

Every doc has exactly one ROLE. A doc's lifecycle is decided the moment it is
created, and it RETIRES when that role ends — it does not accumulate.

  law       frozen truth; changes only by an explicit lock decision.
  ledger    live running state; the countdown, not the diary.
  handoff   the session bridge; RECYCLED each relog, never appended.
  reference stable knowledge (commands, geometry, secrets map).
  skill     one procedural topic per file (lives in ~/.hermes/.../skills).
  docket    one open work item (cue/why/klink/done); lives in DOCKETS.draft.md,
            priority-ordered; RETIRES (archive) when done.
  archive   retired; git history is the record; never duplicated.

Staleness signal: any doc that is not a `law` and has not been touched in
several sessions is STALE — archive it. The index is re-verified at the start
of each reset session (read SYSTEM.md + this page, reconcile the STALE rows).

## The Brain — layer map (docs/law/brain.md)

Layers are the LOAD ORDER the brain touches them; a doc's ROLE says WHERE it
lives, its LAYER says WHEN it loads.

  Layer 1  INDEX         MEMORY.md (pointers) + doc/skill NAMES   — always on
  Layer 2  ORCHESTRATOR  KSD-INDEX.md + SKILL-INDEX (router maps)
  Layer 3  SENSE         vocabulary-law + design-language + every law's "why"
  Layer 4  LANDSCAPE     SYSTEM.md (all) + per-tentacle HANDOFF/CENSUS (zoom)
  Layer 5  RESOURCE      skills (known-best-way) + web (truth-of-the-time)

## The tier shape

  SYSTEM.md            the constitution (I1-I7, phase order). Arbiter.
  THIS PAGE            the map + lifecycle + STALE list.
  DOCKETS.draft.md     the dockets (open work, priority-ordered).
  CARD-CENSUS.md       the cut-map (card -> word rename; retires after cuts).
  docs/law/*           frozen truth (one law per concern; no duplicates).
  docs/ledger/*        the constitution + ledgers, VERSIONED (SYSTEM.md, GLOSSARY, CARD-CENSUS, DOCKETS, this page, CLONE-ROAD-BACKUP; symlinks at ~/dev keep every cue word working).
  docs/design/*        drafts and reasoning records — never build from a draft, only from a law.
  CENSUS-NOTES.md      the ledger (live position + process laws).
  HANDOFF.md           the bridge (recycled, not a diary).
  skills/*             procedural how-to; only load-bearing references.
  docs/archive/        everything retired.

## INDEX — load-bearing docs by state

  LIVE / ARBITER
    /home/dad/dev/SYSTEM.md               law     I1-I7 + phase order (the one truth)

  LIVE / LAWS (KidulWM/docs/law/)
    godcodemode.md                        law     LOCKED — slide protocol + kslate + scanout-by-default (folded render-path.md)
    screens.md                            law     Boss/slaves/pack + screen geometry
    daily-driver.md                       law     GRUB + sddm kept; niri = escape hatch
    kernel-track.md                       law     CUT 2026-11-30 (Barticus) — releases ride the newest STABLE series; mainline is a SCOUT (VM or a separate disk, never the host, never the daily); a dead series is a hard stop (7.2.15 is EOL, so the bump is mandatory); our whole delta is .config — a carried patch needs a ledger entry or the next bump becomes a week; a series bump is its own one-variable boot. Host stays CachyOS by ruling.
    release-cadence.md                    law     CUT 2026-11-30 (Barticus) — ONE cycle per lunation: the new moon ships, the full moon audits what shipped. Every cycle ends in a published verdict: RELEASE (what she'd notice) or "YOUR GOOD" (nothing worth her time) — silence is neither. No unscheduled releases except the security exception (exploitable CVE in code we ship -> 72h, one named path, told the same day; dead series counts). Stay ahead by reading the stable queue, not the headlines. Calendar: ledger/RELEASE-CALENDAR.md.
    kplay.md                              law     kplayd = the player; clock is Player.zig
    licensing.md                          law     license posture (with licensing-todo.md)
    documentation.md                      law     THE note-taking law (roles + lifecycle) — this index's parent
    power-states.md                       law     LOCKED — boot ladder + power states (foundation: knetd; vault=cold; kboot=the usher's handoff, kboot->kbuggerOff; recovery path lives BELOW the thing it recovers)
    kboot.md                              law     LOCKED 2026-10-04 — kboot is SYSTEM-WIDE: one boot stage, three machine-class branch points; mounts+loads+starts foundation, FORKS kushd (never exec — kboot stays PID 1, kushd is its child; recovery law holds); grub init= is emergency only
    verified-boot.md                      law     LOCKED 2026-10-04 — verified boot + fallback policy: dm-verity(base)+fs-verity/IMA(executables); THREE failures THREE responses (integrity=auto-fallback, authenticity=fail-closed, authorization=fail-closed); warning rides the mouth, below the thing it recovers
    crypto.md                             law     LOCKED — E2E substrate + kidulKey root of trust (one substrate, three consumers)
    cold-storage.md                       law     LOCKED — the vault is cold storage, not a resident daemon
    dom0.md                               law     LOCKED — we ARE dom0; network does NOT live in the trust core (knetd = caged sys-net brig); "colder than Qubes" = the vault
    input-trust.md                        law     LOCKED — the seat admits input devices by proof, not presence; seeds on the devices, vault is cold; auth gate below seatd; keycombo.map pre-settings; remote = fallback getty's hand. KEY-TAP APPROVAL LOCKED 2026-11-29: the account key tap IS the keyboard approval; no second ceremony; a proven board never asks; the tap vouches for the person, never an unproven board; possession tapped never typed; board authority != data authority
    key-only.md                           law     LOCKED 2026-11-29 — key-only accounts: no recovery ever; the box is never keyed (public face works without a key, forever); floor at TWO keys, 1 = loud emergency that still opens, 0 = gone; two blank sealed free kidulKeys, spare first then daily, no attestation; a dead key at initiation = one tap + shop code, never a silent uplink
    naming.md                             law     LOCKED 2026-11-14 · amended 2026-11-29 — one name one meaning (company/products/surfaces) + WE DO NOT NAME THEM: no comparative claims against any rival, ever
    starship.md                           law     LOCKED — StarShipKidul is the ship; the theatre is its UPPER LEVEL (sheltered, not the weather top deck); sea/sky boundaries; trust grades bridge/wardroom/deck/quarters/brig; kushd = first-mate/usher joint
    host-parity.md                        law     CUT 2026-11-27 (Barticus) — the CachyOS host is the REFERENCE IMPLEMENTATION; systemd->kushd is the ONLY intended variable; a divergence is a PORT DEFECT found by DELTA CENSUS, never by re-deriving player theory. Census: versions/compositor/player/env/logs PARITY; session bus + device events MISSING; default sink + mixer restore WORKAROUNDS; hotplug MISSING; network-at-boot UNKNOWN. Withdrew the pacer + P010 theories. Companion rig: docs/ksd-rootfs/kudev-session + deploy-udev-rig.sh. PROFILE LOCKED 2026-12-01 (Barticus): the BUILD MODE is part of parity — the face ships -Doptimize=ReleaseSafe, Debug only as a named diagnostic excursion, because the drive had been running a 38.7 MB Debug build against the host's 8.6 MB ReleaseSafe. The deploy ritual is written there (LABEL=KSD-root remount, install 0755 root:root, sha both sides, archive the outgoing binary, straight back to ro, cold rebuild first).
    columns.md                            law     LOCKED 2026-11-27 — FLOW vs DECK: one column per open instance grouped by app; the bar is the index (one pill per app + count + on-demand +N + PAGING); cold apps are cold pills; moving never closes; QUIT on a flow goes HOME and on a deck as today; THE SEND is user-only and takes focus+cursor; roles per output BY NAME (flow/deck/none all legal). Supersedes the design drafts and scopes kidul-flow.md (flow) + back-home.md (deck).
    seat-table.md                         law     LOCKED 2026-11-27 — one pipe, one holder, pause never kill: SEAT (screen+sound) / EAR (sound only) / NOTHING; latest USER press wins; the seat is a pair; a blink DIPS and a take PAUSES; holders hold only while using; the holder owns the remote transport keys; four-verb fence, no volume and no route ever. Code parked on the boot proof.

  LIVE / LEDGER + HANDOFF (KidulWM/)
    CENSUS-NOTES.md                       ledger  live position (latest: 2026-12-02 09:30 — BOOT 30: the weather wait is the moon's AMBER RIM (2x the reading rim, breathing, expiry 90 s) with no loader ink, and Bob's balls retired from the column into src/util/load_balls.zig (vertical, small-top/big-bottom, one lit) for kbrowser's Downloads; the "took ages" boot was the READER polling only on the MINUTE tick — now it asks on a 150 ms tick with a 2 s miss gate, monotonic ms, and a recovery line that prints the reading file's AGE; style.lineScale is the ONE line-width ladder (1x peek / 1.5x 1080p pair / 2x at 3x+); deployed 0d46a35, sha c6d67b75 both sides, drive ro, boot verdict owed. prior: 2026-11-29 22:53 — KEY-ONLY IS LAW (5 files); the one open code item is kvaultd's key path; prior: 2026-11-28 22:45 — HERMES COMES OFF THE DRIVE (Barticus: hermes-on-KSD was the mistake; Assistant = plain ktty that ssh's back from the TV, hermes lives on the workstation only). REMOVED from the drive: hermes wrapper, launch-kai-assistant.sh, the /home/dad bind target, and kboot's compiled bind of ksd-brain; kboot rebuilt+deployed (string check 0, dep set identical, old binary archived); bill.kush kassistant -> /usr/local/bin/ktty class user; sda1 untouched at his word. EYES: 0.90 draw-shrink + the NOSE (first divergence from kbrain's vendored copy, recorded in the file header). PRIOR: 2026-11-28 01:15 — BOOT TEST READ FROM THE LOGS: hotplug PASS, fullscreen PASS, DP-3 PASS, close reasons PASS, TV sound UNTESTABLE (HDMI drop-in still parity-off). TEARDOWN SEGV CLOSED — it was the scrub build, deleted in 66a35f1, and the newest boot destroys three toplevels with no AUDIT/SCRUB/SEGV. KTTY HOVER BURN FOUND + FIXED — ktty fefa62b, 21% -> ~4% of a core; deployed to the DRIVE 01:10 (sha 0a92c6b4…), HOST pending Barticus's boot verdict. Also logged: kernel.log drain stops at 181s, libinput refuses 9 devices per start. PRIOR: 2026-11-27 21:20 CLOSE-OUT — everything pushed (kmedia 3161a19), the brain moved into docs/ledger and versioned, order locked BOOT TEST -> COLUMNS -> SEAT TABLE, SINK CAPS + DECK-vs-FLOW closed, PII sweep clean, non-git trees tarred to sda1. PRIOR: 19:20 COLUMNS LOCKED (flow vs deck); 17:45 SEAT TABLE LOCKED; 16:20 VIDEO FULLSCREEN MODE LANDED — deck-level video mode in KidulWM, deployed sha 86acfc2a, rollback kidulwm.bak-pre-videofullscreen: a kplay toplevel mapping over the focused kmedia CLIENT IS the play handoff, because the retired media-slide gate meant fullscreen never engaged and placeKplayWindow() DISABLED the real surface (perfect audio, black picture); plus the client card is an .app window so applyLayout re-asserts fullscreenZOrder every pass. Boot decides: `fullscreen enter` present = order fixed; kplay climbing but still black = P010/NV12 sampler. PRIOR: 2026-11-27 SOUND FOUND (no alsa-card-profiles -> the graph had NO sink at all; profile-sets + udev parity landed), music stays background via audio_active, BITE-2 client segfault + cross-uid kplay.sock fixed, VAAPI/libOpenCL gaps; #59 PARTITIONS parked [LATER])
    HANDOFF.md                            handoff the bridge (recycled each relog, never appended)
    KNOWN_CMDS.md                         reference build/deploy/VM commands
    AGENTS.md                             reference agent strategy + secrets map

  LIVE / DOCKETS + CUT-MAP (dev root, born 2026-09-30)
    DOCKETS.draft.md                      docket  priority-ordered open work (cue/why/klink/done)
    CARD-CENSUS.md                        ledger  the card->word rename surgery map (retires after CUT A + B)

  LIVE / DESIGN (KidulWM/docs/design/ — never build from a draft)
    columns.draft.md                      record  SUPERSEDED 2026-11-27 by law/columns.md (kept as the reasoning record)
    deck-vs-flow.draft.md                 record  CLOSED 2026-11-27 — absorbed by law/columns.md (flow vs deck)

  FOLD / ARCHIVE (docs/law/ — reconciled 2026-09-21)
    media-slide-location.md               archived  (self-superseded by media-is-a-slide 2026-09-08)
    render-path.md                        archived  (folded into godcodemode.md)
    TASKCARD-phaseA1-knet-settings.md     archived  (a taskcard misplaced in law/, not a law)

  LIVE LAWS (docs/law/, 73 files at 2026-11-30 23:30 — the DIRECTORY is truth; this list keeps only
  the newest cut. The old "11 files" header was stale by 58 files: fix the dir, not the count.)
    notifications.md                      LOCKED 2026-12-01 (Barticus) — the bottom marquee bus, the
                                                CFC-pending home, three classes; AUDIENCE enforced at the
                                                renderer (a public seat can never draw a personal notice);
                                                life-safety crosses everything; an ALARM takes ksound's ONE
                                                slot and hands it back (resume token); ENTER is the panic
                                                button and the claim is a TOUCH, not a clock (§12); the edge
                                                marks mean only "keys are claimed" — quiet for a notice with
                                                an action, bold for the alarm (§13) — and they ARE the drawn
                                                clock; arming is the logo flash; a takeover never touches a
                                                job and never steals ENTER from a seat in text entry (§14).
                                                OPEN: priority x medium matrix — dockets 87/88.
    krouter.md                            DOCTRINE (draft, NOT locked 2026-11-30) — the krouter = BOSS
                                                OF THE LAN (lease, roster, door, edge, name, witness;
                                                cardinal sin = silence). Local secure connect = a
                                                rendezvous that may INTRODUCE, never IMPERSONATE. SYN ->
                                                SYN-ACK is the product: one clock, a witness per phase,
                                                an empty witness is a failed instrument, a deadline is only
                                                absolute if the loop can see it (boot 21: 1.62 s late),
                                                beacon reads the lease. Extends power-states.md; the gate
                                                before any router-stance code.
    users-home.md                         LOCKED the UserHome composed — face ABOVE the bar on the
                                                FILTER LAYER (bobPI geometry, nose between the eyes),
                                                7-slot pill window paged in 5s, one ball per 5, the
                                                "dunt dunt dahh" depth balls, and the MIRROR bar:
                                                every app's own top bar shown below, portrait only,
                                                choosing a pill opens that app at that pill.
                                                BUILT 2026-12-03 (paintMirror, one size: 280x80,
                                                length = pills x 280); badge move still open.
                                                Absorbs the never-written assistant-eyes.md.
    flow-leave.md                         LAW   THE TOP SPOT — an app declares at_home with a DEPTH
                                                (amended 2026-12-03: kwidgets leave on the first down,
                                                the face survives to depth 1). ↑ there is the system's
                                                leave verb (BUILT 2026-11-29: kidulwm 9d3aa24b /
                                                kidul-browser 9eac7fc0; depth 2026-12-03 d914e28 —
                                                plumbing only, nothing paints by it yet).
    zombie-code.md                        LAW   TRIMMING THE FAT — ZOMBIE (nothing reaches it) /
                                                GHOST (retired but booted) / ROACH (side-stepped);
                                                the cut protocol, "archive never rm", build proof.
                                                Cuts recorded in docs/ZOMBIE-LEDGER.md (never silent);
                                                `zig build zombies` runs tools/zombie-scan.py.
                                                NOTE: the browser landing law is the BROWSER repo's
                                                docs/law/browser-landing.md (geometry in Landing.zig).
    columns.md                            LAW   flow vs deck, the 5 rules, UP = AppHome -> UserHome
    back-home.md                          LAW   where a column lands when it is removed
    landing.md                            LAW   the pillsBar, borrowed flow links
    mark.md                    LOCKED 2026-12-02  THE MARK — emerald (Kidul's favourite
                                                colour), true inverted kite, ONE keyhole cut as
                                                negative space, no text: house BRANDING that
                                                "should never change unless we change the
                                                actual logo" — no tint/theme path exists, and the
                                                embedded bytes are hash-PINNED (emblem.zig
                                                PINNED_SHA256 -> error.MarkDrifted). Art is data
                                                (assets/kidul/, 2048 master + 1024 working);
                                                present master is AI-generated and in service
                                                until a designer's NEW LOGO is ruled. Placements
                                                stay landing.md's (KidulHome hero h x 0.25,
                                                usersBar 72px above the face). §6 parks the ONE
                                                secondary mark: the KSD serif monogram from the old
                                                left peek (assets/ksd_logo_mask.png, KEPT, never
                                                the main logo, no home until Barticus names one).
    kidul-flow.md                         LAW   the flow verbs (↑ shallower, TL = HOME)
    brain.md                              law   THE BRAIN — 5-layer knowledge architecture (Index/Orchestrator/Sense/Landscape/Resource); the spine
    media-is-a-slide.md                   live  slide semantics (media = normal slide, not a sentinel)
    playback.md                           live  audio authority (music survives / video quits) — DISTINCT, do not merge
    slide-geometry.md                     live  geometry reconciliation target (note: wants to retire media-is-a-slide on landing — needs Barticus call, not a merge)
    licensing-todo.md                     open  fold into licensing.md when licensing settles

  ARCHIVE (moved 2026-09-21, spring clean)
    docs/archive/*                        archive 13 TASKCARD-*.md + WARGAME-ARCH + WARGAME-SCOPE-video-render + RECAP + ROADMAP

  OTHER REPOS (each keeps ONE handoff; the rest is git history)
    kmedia/HANDOFF.md                     handoff (1.2K lines — recycle)
    kmedia/KNOWN_CMDS.md                  reference
    kmedia/docs/law/  (18 files: 17 .md + 1 .draft)  law  kmedia's own law set — INCLUDING local-brain.md
    kmedia/docs/law/audio-sink.md         LAW     only reference to "number of channels": mixing law, sum law. LANDED 2026-11-27, not Barticus-locked until the TV reads back.
    kmedia/docs/law/local-brain.md        LAW     the NORTH STAR (cloud LLM = last hole; small local model; docs = corpus). "No Pokémon stats" = the pikachu.
    knetd/HANDOFF.md + KNOWN_WATCHER.md   handoff + reference
    ksound/HANDOFF.md + TASKCARD-*.md     handoff (TASKCARDs -> archive)
    kbrain/SPEC.md + SIGNALS.md           reference
    kidul-browser/HANDOFF.md + ARCHITECTURE.md  handoff + reference
    kfiles/HANDOFF.md                     handoff
    kcell/HANDOFF.md                      handoff

## STALE list (to reconcile next, then archive)

  - docs/DESIGN-INPUTS.md, WIDGET-PROTOCOL.md, REMOTE-DESKTOP.md, DRIVES-AND-DISASTER.md, per-pixel-chrome-architecture.md, kmedia-zig-audio-endgame.md (inception-era, superseded by laws — re-verify before archiving).
  - kidul-browser/WARGAME-SCOPE.md, kidul-files/WARGAME-SCOPE.md (inception).
  - KidulWM/DumpFile.md (symlink to a session dump).
  - Profile skills: kidulwm-development (99KB cap) + 6 overlapping kidulwm-* skills — CONSOLIDATE (one topic per file, prune dead references like multi-gpu-hybrid-intel-nvidia.md now that NVIDIA is compute-only (off the display path; ollama keeps it awake)).
  - ~65 /usr/local/bin/kidulwm.bak-* binaries — prune to 2 (approval-gated).
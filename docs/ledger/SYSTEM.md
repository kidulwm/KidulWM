# THE SYSTEM — Kidul System Design (KSD)

Single source of truth for how the system is put together. When any per-repo
law, HANDOFF, or CENSUS note disagrees with this file, **this file wins** — and
the disagreeing note is retired, not duplicated.

The bar (Barticus, 2026-09-18): a cold systems engineer walks this file + the
tree, shrugs, and says "not bad." That is the definition of done for the reset.

---

## 1. The rule (why this file exists)

We kept writing laws in markdown to patch symptoms, and the laws accumulated
faster than the need for them retired — because the invariants lived in prose
instead of in the abstractions, so the bugs stayed expressible. That is "everyone
has their own source of truth." The reset is:

  ONE source of truth (this file), and one discipline: **a law is a type we
  haven't written yet.** When a type lands, its law is archived. The compiler
  owns what we used to have to remember.

---

## 2. Target state — the invariants

The system is "not bad" when all seven hold. Each is testable — you can point at
the tree and say whether it's true or false.

  I1  ONE SESSION AUTHORITY
      Identity and runtime (who am I, where is my socket, what is my
      environment) come from exactly one place and are inherited downstream.
      No hardcoded uid 1000, no hardcoded `wayland-1`, no `XDG_RUNTIME_DIR`
      re-typed in spawn strings. (Kills the KNOWN_CMDS trip-wires.)

  I2  ONE USHER
      One owner for process lifecycle: start order, environment, restart-on-
      death, one log. That owner is the usher (below systemd,
      above the compositor). No systemd units + compositor-ad-hoc-spawn +
      bare-human-hands all at once. (This is why kvisd is dead after a reboot.)

  I3  ONE IPC
      One schema, one marshalling layer, one versioning story for all
      daemon<->daemon talk. No hand-rolled socket line-protocols, no polling
      files used as RPC, no N bespoke framing schemes.

  I4  ONE RESOURCE OWNER
      Zero-copy / GPU buffer lifetime (VAAPI surface -> dmabuf -> EGL import ->
      present) is a single refcounted pool type with ownership enforced by its
      constructor. No generation-guard laws, no manually-synced
      ring-vs-cache size constants. (This is the media wedge + the road back to
      ~2% CPU zero-copy. Post-CARD-2b the chain lives in kplayd/kmedia, not the
      compositor.)

  I5  COMPOSITOR CONTROL PLANE IS SINGLE-THREADED
      The render/input/layout path and all IPC handlers run on the main
      wl_event_loop. Threads exist only for blocking leaf work (wallpaper
      decode, art prewarm) that never touches the scene graph or the event loop.

  I6  THE COMPILER OWNS THE INVARIANTS
      Laws are being archived, not added. Config parsing is fault-tolerant by
      type, not by rule. The markdown ledger trends downward.

  I7  OUR OWN INIT
      PID-1 is ours. The distro ships kernel + pacman, nothing else that we
      haven't replaced. systemd is finally gone, not just scaffolded around.

---

## 2.1  The tier model (body / face / tentacle)

Every process and every surface is exactly one of three tiers. This is the
octopus: lose a tentacle, seven more keep working; the body survives an organ
failure degraded, never killed.

  TIER 1  BODY      PID-1 (init), kernel, kushd (the usher), the
                    log drain (kmsg -> plain text), the audio stack
                    (PipeWire/wireplumber/ksound — idle, not hot), and a
                    getty on a spare VT (the mouth). kvaultd stays resident-
                    but-dormant (cold unlock has a UX cost). kplayd is NOT
                    body — it is a cued tentacle (see §2.2). Nothing else is
                    always-on.
                    NOTE (dom0.md, 2026-10-03): knetd is FOUNDATION (boots
                    before kushd, survives it) but NOT in the trust core — it
                    is the caged sys-net brig, isolated from kvaultd/kidulKey.
                    Network does not live in the trust core.
  TIER 2  FACE      kidulwm — the ONE privileged client (the conductor). Sits
                    on the body, owns the scene graph, paints the pixels, the
                    only thing touching DRM/input.
  TIER 3  TENTACLE  every app, including terminal emulators and the browser.
                    Wayland clients; connect to the face; die independently.

The rules that make the model load-bearing:
  - A tentacle dying affects nothing else. A body organ dying degrades the
    body but never kills it; tentacles that depended on that organ suffer
    (knetd = foundation organ, CAGED not body — its death darkens link-
    dependent tentacles, not the body). This is I2, restated.
  - Isolation is BY BOUNDARY (one owner per resource, apps talk to owners),
    never BY DUPLICATION (each app re-implementing its own GPU/network/env is
    how the dozen hand-rolled IPC protocols and the god-files happened).
  - The base exposes a MINIMAL, typed, versioned surface (I3) — not "everything
    an app might need"; a kitchen-sink base API is the god-file smell reborn.
  - Ergonomics != privilege. The terminal is the developer's most load-bearing
    tentacle: give it great ergonomics (one key, survives focus, fast spawn),
    ZERO privilege — it stays a plain client.

  Terminal taxonomy (the concrete split the model yields):
    VT/getty = BODY ORGAN — kernel console, below the compositor, always on.
               THE escape hatch. There must ALWAYS be a getty on a spare VT
               (tty2+) even though getty@tty1 is disabled for kidulwm.
    ghostty/alacritty = TENTACLES — plain Wayland clients, no special
               treatment. Heavyweight GPU clients (own renderer/CSD, high-
               frequency commits) are THICK tentacles; the face hands them a
               dmabuf surface (I4), never tries to make them "slides".
    thin tentacle = kfiles card, tray, peek, kmedia card (face-rendered).

---

## 2.2  The usher law — less running is the best running

The system is a theatre, not a set of appliances. kushd is the usher; every
other process waits for its cue. Between cues there is zero noise — a process
running when nothing asked is being rude to the other acts, and in practice
"runs when nothing asked" is exactly the bug class that has leaked RAM and
wedged teardown for months (the processes that don't die when finished). Kill
that class for good.

Three states, one cue:

  ABSENT    not running — zero RAM, zero power, nothing to leak.
  STANDBY   running but parked — resources released, near-zero, listening.
  ACTIVE    doing the work a cue asked for.

  The cue is the running order: a socket connect, a keybind, a verb, an app
  launch. kushd sees the cue and brings the act in; the act reports done and
  drops to standby or exits. The baton belongs to the conductor — kidulwm, the
  face — who paints the pixels once the act is on its stage. "Mode" (TV vs
  desktop) is a named bundle of cues on top of the A5 boot gate, not a
  separate mechanism.

Duration is NOT owned. A process runs until it exits itself or is signalled.
kushd owns only the boundaries — start, and reaction-to-death (respawn or stay
dead). The middle belongs to the process. Do not design a duration-owner.

PROCESS-DEATH IS THE KILL: teardown is best-effort, death is guaranteed. A
demand-service that wedges is killed and respawned — process death reaps fds,
GPU surfaces, threads, and the VA device in one syscall. No leak survives exit.
Never build a daemon that must survive its own teardown to be correct.

## 2.3  The kernel-gap ledger — never double up, never add what isn't needed

A daemon may exist only to fill a kernel gap or to orchestrate. The gate:

  1. Does the kernel already do it? -> own the primitive, don't wrap it.
  2. Does it fill a kernel gap?     -> a daemon with a NAMED gap.
  3. Is it orchestration?           -> kushd.
  4. Is it policy the kernel can't   -> a body organ with a stated reason.
     know (routing, secrets, volume)?

  Anything fitting none of these is noise and gets deleted. This is how
  systemd failed — it built a universe on primitives that were already there.

  LEFT (kernel primitive)            RIGHT (who owns it)
  netlink rtnetlink / nl80211        knetd
  devtmpfs + kobject uevent          udev-slice (firmware + node policy only)
  /dev/kmsg                          log drain (plain text, not journald)
  /proc/sys                          init (applied at boot, never a daemon)
  cgroups / namespaces               kushd / kcell
  fork/exec/exit/wait/kill           kernel — mechanism, never wrapped
  clock syscalls                     kernel; NTP = a cronable SNTP step
  DRM + input + VT                   kidulwm (face), getty (mouth)

---

## 2.4  The seam map — structure must fit the substrate

The architecture is worth nothing if it fights the stack it runs on. Where the
structure is FLUID with the substrate, we aligned; where C ownership leaks into
our Zig, we name the seam and either neutralize it (death-is-the-kill) or defer
it (own in pure Zig over time).

  FLUID (structure == substrate, no friction):
    Zig/aig   == I4/I6. Explicit allocators, ownership-by-constructor,
                 defer/errdefer, comptime types. "A law is a type we haven't
                 written yet" is how Zig wants to be written. aig extends that
                 ownership to the compiler itself; the a/ namespace (a.fs,
                 a.img) is where "the compiler owns the invariants" lands.
    wlroots   == I5. wl_event_loop is single-threaded by design.
    Wayland   == the tier model. Compositor is the SERVER, clients are
                 tentacles. We designed TO it, not around it.
    waitpid   == process-death-is-the-kill. One syscall reaps fds, threads,
                 GPU surfaces, the VA device.

  SEAMS (C ownership leaks into our Zig — each named, not ignored):
    cairo     the biggest. C refcount object model, not a Zig type. The brush
              with its own hand. The chrome (pill/CFC/chamfer/glass/gauges) is
              the frontier to own in pure Zig (or a thin C shim) over time.
    ffmpeg    hw_device_ctx "caller sets, avcodec frees" — C convention, not
              ownership. Already a documented kmedia law.
    iHD VA    driver-level fd wart. Not ours. Neutralized by death-is-the-kill.
    sd-bus    the one live systemd remnant (kidulwm notify-bridge). Contradicts
              I2 (one usher) and I7 (systemd gone); route through kushd.

---

## 2.5  The log lifecycle — ring / drain / brain

Three tiers, three retentions. The ring is the backstop, the drain is the
lossless archive, the brain is the distilled truth. None is the other.

  RING    the kernel's printk buffer. Fixed 128KB (CONFIG_LOG_BUF_SHIFT=17),
          circular: writes APPEND, nothing is dropped until full, then the
          oldest WHOLE record is overwritten to make room. Reads (dmesg,
          /dev/kmsg) SNAPSHOT the contents — they never consume, never
          "cancel out." The ring is the last breath: the ~128KB that survives
          even if the drain dies. It is already fill-then-overwrite at record
          granularity — no watermark to add, do not grow it, do not wrap it.

  DRAIN   the lossless copy on disk. A reader (journald today, our own
          plain-text drain at Phase 5) opens /dev/kmsg and persists the FULL
          stream — nothing is lost while the reader keeps up. The ring's
          oldest-overwrite affects only the memory backstop, never the drain's
          copy. This file is the thing the retention policy applies to.

  BRAIN   the distilled truth: verdicts, laws, CENSUS entries. Paragraphs,
          permanent. The drain feeds it; it never stores raw streams.

Two retention modes, by phase:

  DEV MODE (now — while the noise-cancellation scripts are being built):
          TREASURE CHEST. Do not prune. Keep everything in one place: the full
          corpus is how the scripts are refined against real signal. Cap is
          generous (order 100GB) or absent; still watch for runaway, because a
          leak spamming logs is itself a signal. This is the cleanup motto —
          keep everything, place it better — applied to logs.

  STEADY MODE (after the scripts land): bounded. Fill to ~150MB, then a
          WEEKLY analysis pass: read the delta, distill anything worth keeping
          to the brain, then prune to the latest ~50MB. The watermark is a
          safety net, not the trigger — at ~5MB/day the weekly pass reads
          ~35MB, well under the ceiling. The analysis cadence is the
          usher's/bobDotrix's job, never the kernel's; the kernel only runs
          the ring.

---

## 3. Where we are now (condensed review)

What is right (keep): the process topology — one orthogonal Zig process per
concern (knetd/NM, ksound/audio policy, kvaultd/secrets, kmedia with "no server,
no daemon, no database"). One toolchain end to end. And the operating discipline
is genuinely strong: persistent journal, watchdog, hash-verified rename-swap
deploys, signed commits, fix-and-record CENSUS verdicts.

What is wrong (the six, severity-ordered):

  1. The compositor's control plane runs on its own thread and mutates the
     scene graph — and re-entered the main wl_event_loop. That is the crack the
     whole media saga keeps finding. (Fix started 2026-09-18, verdict 35.)

  2. GPU resource lifetime has guardrails, not an owner. The skill ledger is a
     pile of tripwires, each added after a crash. (Post-CARD-2b: this owner now
     belongs in kplayd/kmedia — the compositor imports no dmabuf; its
     src/render/dmabuf_buffer.zig is dead code.)

  3. A dozen hand-rolled IPC protocols, zero shared marshalling. Includes a
     polling file used as an RPC channel.

  4. No session usher — supervision split four ways, and kvisd gets none.

  5. God-files inside otherwise-correct processes (server.zig 4119, Player.zig
     3046, media.zig 2221, knetd main.zig 2205).

  6. Hardcoded environment as documented "trip wires" rather than one authority.

The deep point: documentation and process are being used as a substitute for
structure. This plan is the correction.

---

## 4. The pathway

Ordered by risk + Granny-visibility. Every phase is shipped, accepted, and
Granny-tested before the next begins. No phase may break the daily driver.

ORDER DECISION (2026-09-19, Barticus): Phase 2 is cut BEFORE Phase 1. The
RSS wedge is the live bleed (~1.94GB RSS over ~90s, whole-machine freeze,
hard power-cycle) and the highest Granny-visibility item left. Phase 1
(the usher) runs after Phase 2. This file was written Phase-1-first;
this note records the deliberate reorder so the two never drift again.

STATUS UPDATE (2026-09-21, verdict 53): Phase 2's RSS wedge is ROOT-CAUSED
(cross-GPU staging retention) and STRUCTURALLY CLOSED — the TV was re-cabled to
the Intel iGPU, NVIDIA is compute-only (off the display path — ollama CUDA keeps nvidia+nvidia_uvm loaded; see /usr/local/bin/nvidia-profile off|gaming). The delivery now runs under
docs/law/godcodemode.md (Card A scanout → B gating → C chamfer → D slide
protocol → E kslate). Phase 2 acceptance = scanout engaged (~2-5% CPU) + RSS
flat, verified on the host. Card A increment 1 is deployed (9fe3b374).

### Phase 0 — Stop the bleed  (IN PROGRESS)
  Move the compositor's IPC onto the main event loop; handlers run on the main
  thread; threads are leaf-work only.  (Verdict 35 landed the deferral for the
  video-slide path; complete the shape — IPC as an fd event-source, not a
  thread — so the crash class dies at the root, not one crash at a time.)
  RETIRES: the event-loop re-entrancy crash class.
  UNBLOCKS: everything — this is the seam every media/focus/input ghost traces
  back to.
  ACCEPTANCE: `kidulwm-control media_play <video>` fast-cycled over IPC, dozens
  of runs, compositor never dies; no scene-graph work on the IPC thread (grep).

### Phase 1 — The usher  (I1, I2)
  Build the session usher: owns "start these processes, in this order,
  with this environment, restart-on-death, one log." The compositor stops
  hand-spawning satellites; kvisd/kweather/kcell/kbrain become supervised
  children; identity/env (I1) is handed DOWN from the usher, not re-typed.
  RETIRES: the four-way supervision split; the kvisd-dead-after-reboot bug; the
  orphaned kvis.sock trap (the usher `rm -f`s the stale socket at start).
  UNBLOCKS: the boot ladder, Granny rebooting into a working appliance, and the
  I1 single-authority seed everything else inherits.
  ACCEPTANCE: cold reboot -> compositor up, kvisd up, media plays, no hands.
  (kiduldm's setsid+tty+vt-switch, no-logind is the reference shape; the layer
  under it is what this phase builds.)

### Phase 2 — Make media STABLE  (I4)   [RESCOPED 2026-09-20]
  The embedded player is DELETED (CARD 2b slice 4, verdict 33): the zero-copy
  chain (VAAPI surface -> dmabuf -> EGL import -> present) now lives in kplayd,
  a separate process, in the kmedia repo (Gl.zig). The compositor no longer
  imports dmabuf — it only tracks kplayd's toplevel (app_id com.kidulworks.kplay)
  and pins it over the video slide rect (placeKplayWindow, pure scene-tree
  work). src/render/dmabuf_buffer.zig (DmabufBuffer) is DEAD CODE, a leftover
  of the deleted embedded player.

  So the I4 resource-pool owner, if still needed, belongs in kplayd/kmedia, NOT
  the compositor. The first deliverable of Phase 2 is therefore to learn WHICH
  process actually owns the RSS wedge now: kplayd RSS climbing = kmedia pool
  work; kidulwm RSS climbing = placement/card churn (the verdict-17 33MB
  card-render guard is the one compositor-side suspect left). The old named
  suspects (SETBUFFER-IMPORT-CHURN, UNTHROTTLED-IMPORT) describe the deleted
  import path and are retired.

  QUALITY BAR (Barticus, LOCKED): media picture quality must match or beat the
  big TV makers. That is a DESTINATION, not this phase's deliverable: it means
  zero-copy end-to-end, display-mode matching (24p -> 24/48/120Hz, never a
  juddered 3:2), and VFR handled by construction — all of which the pool is the
  foundation FOR. The presentation-timing lane (vsync grid, verdict 44) stays
  closed until the render loop stops wedging.

  RETIRES: the prewarm-OOM / unthrottled-import / fd-leak wedge classes AND the
  dmabuf generation-guard laws — on whichever side still fires them.
  UNBLOCKS: media as a reliable Granny feature; the "black fullscreen / one
  perfect frame / 20s freeze" symptom dies here, for good.
  ACCEPTANCE: hours of continuous playback, RSS flat after warmup, fd count
  bounded, no power-off. Zero-copy armed (verify VA-API active + dmabuf
  zero-copy, ~2% CPU) on the exact host binary, by Barticus's eyes.

### Phase 3 — One IPC  (I3)
  One schema + marshalling + versioning layer; every daemon migrates onto it.
  Retire the socket line-protocols, the .detail-file polling, and the
  file-as-RPC channels.
  RETIRES: the N-hand-rolled-protocol sprawl.
  UNBLOCKS: observable, typed, versioned daemon boundaries — prerequisite for
  confident changes across process edges.
  ACCEPTANCE: one IPC module, all daemons speaking it, zero bespoke framing
  left in the tree.

### Phase 4 — Laws to types  (I6)
  Convert the highest-friction laws into types, starting with the config parser
  (fault-tolerant BY TYPE, not by rule) and the resource pool from Phase 2.
  Archive each law as its type lands; the ledger trends downward, never up.
  ACCEPTANCE: the markdown law count is falling; new invariants land as types.

### Phase 5 — Our own init  (I7)
  Replace systemd as PID-1. The usher (Phase 1) is the skeleton; this is
  the bone-to-bone completion. Distro = kernel + pacman.
  ACCEPTANCE: boot from our init; systemd uninstalled, not merely bypassed.

---

## 5. How we won't drift again

- This file is the arbiter. Per-repo laws/HANDOFFs point here, they don't
    disagree with here. KSD-INDEX.md (next to this file) is the MAP — where
    every doc lives and what state it is in; read it alongside this file.
- docs/law/brain.md is THE BRAIN — the five-layer knowledge architecture
    (Index / Orchestrator / Sense / Landscape / Resource). Every doc and skill
    is placed by it; every future change recalibrates it, never fights it.
- Every change is one of exactly three things: (a) moves an invariant closer,
  (b) is a bugfix, (c) is explicitly deferred. Anything else is scope creep and
  gets called out in-session.
- Retire a law whenever a type lands; the CENSUS/HANDOFF ledger is a countdown,
  not a diary.
- Re-run the cold systems-engineer read at each phase boundary. When he shrugs
    and says "not bad," the file gets a line, signed, and we stop adding phases.

---

## 6. Wargame plan (task-level; war-game this in kidulwm)

### Current state to fold in (don't rebuild these from scratch)
  - Phase 0 is HALF done: verdict 35 (737c2ed) defers only the media_play
    video-slide spawn off the IPC thread. Deployed ef5d060, NOT live (session
    not restarted). The full "IPC = main-loop fd source, not a thread" shape is
    NOT built — that is the rest of Phase 0.
  - kvisd is now a --user systemd unit (music survives reboot). This is a
    STOWAWAY: Phase 1 replaces it with the usher; don't build on it.
  - The RSS wedge, browser click/enter, and VM-in-KidulWM are all OPEN and all
    folded into Phases 0-2. None of them get a host patch.
  - Workbench is PHASE-DEPENDENT (this file is the arbiter — "1 file to
    rule"): kidulwm = daily driver (host display, sddm session); niri = the
    installed escape-hatch fallback; software/pixman work = ksd-reset VM;
    Phase 2 (RSS wedge, GPU-only) = HOST i915 (GL, NOT pixman) via an sddm login.
    AGENTS.md / KNOWN_CMDS.md point here, they do not re-state this.

### First three moves (host kidulwm, in order)
  1. VM audit: `virsh -c qemu:///system list --all`; confirm fresh-one and
     cachyos-kidulwm state, what build is deployed on each, SSH/SPICE paths.
  2. Baseline snapshot: per repo, `git status` + `git log -1` + deployed-binary
     hash, so the reset starts from a named-known-good.
  3. War-game THIS file top-to-bottom with Barticus; lock phase order; cut the
     first card.

### Phase 0 — compositor control plane single-threaded  (I5)
  1. Inventory every non-main-thread entry into the scene graph / event loop:
     ipcThreadLoop->handleRequest (known), wallpaper worker, art prewarm,
     captureMain (pipewire), internal-client pump. Classify each as
     leaf-blocking (stays a thread) vs control-plane (moves to main loop).
  2. Re-home the control socket: replace the dedicated epoll thread
     (ipcThreadLoop) with a wl_event_loop fd source; handleLine/handleRequest
     run on the main loop. This deletes the crash class at the root.
  3. Move any genuinely-blocking handler work to a worker thread with a
     pipe-back (the layout_pipe / handleLayoutEventFd pair is the template).
  4. Retire the verdict-35 pending_video_spawn deferral IF handleRequest is now
     main-thread (confirm the kvis.sock connect isn't blocking; don't assume).
  GOTCHAS: the internal-client handshake (create->sync->pumpRoundtrip) pumps the
  main loop — legal only on the main loop now; fd-source lifetime vs listener
  teardown; remove the ipc_running atomic cleanly.
  GATE: grep proves zero scene-graph/event-loop work off-thread; media_play +
  click-stress, dozens of runs, no crash, no wedge.

### Card 1.5 — terminal: body organ + tentacle, split  (I1, I2; found 2026-09-19, LANDED 2026-09-19)
  Two halves, both live bugs, both found by the tier model (§2.1):
  1. ESCAPE HATCH IS DEAD: getty@tty1 disabled (correct) but no getty on
     tty2+ — kidulwm death = black screen, no console, SSH-only recovery.
     Restore the spare VT (getty@tty2 enabled) so the body keeps its mouth.
  2. TENTACLE LOGIC IN THE FACE: spawnCommand hardcodes WAYLAND_DISPLAY=
     wayland-1, XDG_RUNTIME_DIR=/run/user/1000, GTK_CSD=0, and
     GHOSTTY_RESOURCES_DIR — tentacle-specific env baked into kidulwm (an I1
     trip-wire), and TWO terminals hardcoded to TWO keys (ghostty on Return,
     alacritty on w). Collapse to ONE terminal concept; env inherited from I1's
     single authority, never re-typed; the ghostty/alacritty launch needs move
     to a per-app wrapper (the tentacle carries its own needs).
  RETIRES: the "terminal acts odd / not a normal slide" symptom (the 90/s
    ghostty commit storm + fans-on storm = thick tentacle fighting the slide
    model); the I1 trip-wire in the spawn path.
  GATE: kidulwm killed -> getty on tty2 gives a shell, no black screen; a
    terminal spawns as a plain client with zero body-authored env.

### Phase 1 — the session usher  (I1, I2)
  1. Decide shape: a new usher daemon vs extending kiduldm's session
     leadership (setsid + tty + vt-switch, no logind). kiduldm is the reference;
     the usher is the layer under it.
  2. Nail the contract: the usher owns (a) identity (uid, XDG_RUNTIME_DIR,
     WAYLAND socket name), (b) start order, (c) env inheritance, (d)
     restart-on-death with backoff, (e) one log.
  3. Bring daemons in: kvisd (drop the --user unit), ksound (drop --user),
     knetd + kvaultd (drop system units), ksignals/kfiles (stop compositor
     hand-spawn). One owner, one place, one log each.
  4. Kill the trip wires: uid-1000 / wayland-1 / XDG_RUNTIME_DIR hardcodes
     become inherited from the usher, never re-typed.
  5. Build the A5 boot ladder (public boot -> media; key boot -> home) on top.
  GOTCHAS: kvis.sock stale-socket unlink; pipewire/wireplumber start order; the
  compositor's spawn helper must move-or-die; keep the sddm escape hatch alive
  in the VM until Phase 5.
  GATE: cold reboot in the VM -> all daemons up, media plays, zero hands, zero
  systemd units for our daemons.

### Phase 2 — name the wedge owner, then fix it  (I4)   [NEXT — cut before Phase 1; RESCOPED 2026-09-20]
  0. RESCOPE (done): embedded player deleted -> zero-copy chain lives in kplayd
     (kmedia); the compositor imports no dmabuf; DmabufBuffer (compositor) is
     dead code. Pool owner, if needed, is kplayd.
  1. Reproduce the wedge on the HOST (i915 + VAAPI + dmabuf — it does NOT fire
     in the VM, verdict 39): kplayd up, media_play Raya, watch BOTH processes'
     RSS for the ~80MB/s -> ~1.9GB climb. Confirm frames present (black screen
     = no churn = false negative).
  2. Pin WHICH process is bleeding and the leak line: kplayd RSS climbing =
     kmedia Gl.zig import/cache churn; kidulwm RSS climbing = placement/card
     churn (placeKplayWindow / mediaSlideRefresh renderToBuffer — the verdict-17
     33MB card guard is the prime compositor suspect).
  3. Design the pool on the owning side: ONE refcounted type owning VAAPI-
     surface -> dmabuf -> EGL -> present (kplayd) OR the card/placement buffer
     (kidulwm), ownership by constructor, not by generation-guard law.
  4. Land zero-copy (~2% CPU); ring/cache sizing becomes a named constant-pair
     so a ring resize drags the cache with it (delete the manual-sync law).
  GOTCHAS: gen-key falsification (don't re-key on pool ids alone); GPU selection
  (pin the iGPU render node, never NULL); per-frame setBuffer texture churn
  (fd leak fires on the miss path); the verdict-17 card-render guard must not
  be regressed while chasing the wedge.
  GATE: flat RSS after warmup, bounded fds, hours of playback, no power-off,
  VA-API + dmabuf zero-copy active, ~2% CPU.

### Phase 3 — one IPC  (I3)
  1. Inventory every daemon boundary + its protocol (kvis.sock line protocol,
     kidulwm-control.sock, the /tmp/knet file-as-RPC + .detail scatter,
     ksignals .detail reads, kfiles-navigate, kvault).
  2. Settle ONE marshalling + framing + versioning layer (schema negotiation).
  3. Migrate each boundary; retire the polled-file RPC and the .detail scatter.
  4. Make it typed + versioned so a client/daemon mismatch is caught, never
     silently misparsed.
  GOTCHAS: rolling deploy across processes during migration; the 5s file-poll
  latency; backward-compat while both sides migrate.
  GATE: one IPC module, every daemon on it, zero bespoke framing in the tree.

### Phase 4 — laws to types  (I6)
  Convert the highest-friction laws to types, config parser first (fault-tolerant
  BY TYPE, not by rule), the Phase-2 pool already counts. Archive each law as its
  type lands. GATE: the markdown law count is falling, not rising.

### Phase 5 — our own init  (I7)
  Replace systemd as PID-1 (the Phase-1 usher is the skeleton). Distro =
  kernel + pacman. GATE: boot from our init; systemd uninstalled, not bypassed.

---

## 7. Naming law (locked 2026-09-18)

Names describe BEHAVIOUR, never code-id or implementation. The scheme:

  "k"      = kidul — the product prefix.
  "-d"     = a RESIDENT DAEMON (always-on, supervised by kushd) — like sshd /
              crond. On-demand Wayland clients (apps, widgets, satellites)
              carry NO "-d".
  "kidul"  = the brand's face to a public, understood role (wm, dm, browser).

## 7.1  The public stance — all public, B&B in control, suggestions box (locked 2026-09-30)

Everything is going public: the source is a training corpus. An AI — ours or a
stranger's — can read the doctrine and generate a package for ITS OWN machine.
That is future-thinking; "accommodate every machine type Linux tries to" is
past-thinking.

But "public" is NOT a community project. B&B stays in control, always — this
is a suggestions box, not a governance model. Help and good ideas are welcome;
votes are not. The spectrum is "how much input do we want on this", and the
answer is never "shared authority", only ever "ears open".

The boundary, one rule:

  knetd     = the one thing built to STAND ALONE: routers and other machine
              classes, cross-compiled, no kidulwm, no kushd, no Wayland, no
              slide model, no KSD assumption. One typed, versioned, documented
              contract a stranger can read and target. Decoupling is a LAW
              here, not an accident. Still B&B-owned — a stranger forks it or
              sends a suggestion; they never steer it.

  everything else = "we make it for our machines." If it works on yours,
              that's good; if it doesn't, you are welcome to fork it. We do
              not contort the design to accommodate a machine that isn't ours.

Public code with clean docs, B&B in control throughout. More eyes, not more
votes.

## 7.2  Who B&B is — the Captain of StarShipKidul (a temporary role, not an identity)

B&B is the Captain of StarShipKidul: the one who holds the wheel, keeps the
course, and is answerable for everyone aboard. Two-up — Bob and Barticus at
the helm.

But the Captain is a ROLE, not an identity. It is held, not owned. The ship
is meant to outlive the captain, so succession is a design principle, not an
afterthought:

  The role is TEMPORARY. Held by the most responsible person in the room,
  for as long as they can stand the watch. A captain steps down when their
  time is up — and the duty of a captain is to have found, and prepared, the
  next one BEFORE that day.

  No absolutes. "Nobody else touches the wheel" is wrong. The right form:
  whoever is captain holds the wheel, and the role passes. We flow with the
  times; the wheel is a handover, not a crown.

  The ship's systems — KEYE (the eye: the human + the authored blueprint) and
  KBRAIN (the decipherer: reads what the eye sees), USHER (kushd, the breeder —
  seats each act), CONDUCTOR (kidulwm, the brush —
  executes pixels, never decides) — live below the bridge. They serve whoever
  commands the course; they answer to the role, never to a name.

  The crew (contributors) run the lines, paid and welcome, never steering.
  The PAX (users) ride — the reason it sails. The destination is the theatre.

One-line form for all future references:

  The Captain is a temporary role, held by the most responsible person in
  the room, answerable for everyone aboard. B&B hold it now, two-up. The
  ship outlives the captain; finding the next captain is part of the job.

### The daemons (resident, supervised — these are kushd's charge)
  kushd     — the usher. Knows every stage, seats each act, brings it in on
              time, enforces the open & close rules.
  kplayd   — the PLAYER: demux, decode A+V, owns the master clock, presents
              pixels AND sound out. (Was "kvisd" — "vis" was a misnomer; it
              already did audio. Renamed to behaviour.)
  ksound   — audio GOVERNANCE: per-stream floor, fades, cork, mic, reaper,
              chime. It polices sound, it does not produce it. (The one
              daemon the "-d" rule lets slide — "ksound" already names the
              domain cleanly.)
  knetd    — network. Built to STAND ALONE (see §7.1): routers/other machine
              classes, cross-compiled, zero KSD assumptions, one typed
              versioned contract a stranger can target. B&B-owned; a stranger
              forks it or sends a suggestion, never steers it.
  kvaultd  — secrets / vault.
  kidulwm  — the compositor (window manager). "wm" is the public word.
  kiduldm  — the display / login manager. "dm" likewise.

### The apps / satellites / clients (on-demand surfaces — no "-d")
  kidul-browser — the browser.
  kfiles    — file picker (the placecard; kmedia owns the media model).
  ksignals  — telemetry / signals panel.
  kweather  — weather widget.
  kmedia    — the LIBRARY MODEL: index, cards, watch-state, WALL. NOT the
              player — that is kplayd. (Same subsystem, different jobs: the
              library decides WHAT, the player PLAYS it.)
  kbrain    — retrieval + rules (the deterministic BobBrain).

### The split that matters (why two daemons, not one "kavd")
  kplayd PRODUCES the stream (decode, clock, pixels + sound out).
  ksound GOVERNS the sound (floor, fade, cork, mic, reaper, chime).
  One produces, the other polices. Merge them and the multi-owner smell comes
  back. Audiovisual playback is ONE daemon — and it always was one; "kvisd"
  was just mislabelled.

### Rename sweep (mechanical, do it ONCE, inside the reset) — DONE 2026-09-19 (Card 2, verdict 38)
  "kvis" was baked into: the binary, kvis.sock, KvisClient, kvisd.zig,
  kvisd_main.zig, the "kvis" verbs, and docs/CENSUS. Renamed kvisd -> kplayd in
  one dedicated commit (kmedia f2ff36f, KidulWM efb98c6, both signed). Socket is
  kplay.sock; the client is KplayClient. Cross-process contract verified
  consistent across both repos; 0 "kvis" left in src/ or build.zig.

## 7.3  The two installs — base is swapped, user is layered (locked 2026-09-29)

"Install" is two different verbs, and sudo confusion is what happens when one
word is used for both. They are separated for good:

  INSTALL-TO-MACHINE   = changing the base. Kernel modules, system units,
                         drivers, shared libraries, the kfamily itself.
  INSTALL-TO-USER      = adding software that lives in YOUR layer. Apps,
                         games, themes, personal tools.

Sudo exists for install-to-machine. Install-to-user has never needed root.

  THE MACHINE (base) — nobody installs to it, ever. The base is immutable and
  versioned. The ONLY path into it is the blueprint: KEYE signs a change ->
  kushd rebuilds the image -> atomic swap + snapshot rollback (the hash-verified
  rename-swap already practised per §3). No sudo, because there is no
  interactive path — the user has no door into the base. The base belongs to
  nobody; it is the building.

  THE USER (layer) — installs happen here, rootless by construction. A user's
  packages are just more of their data. They go into a writable per-user layer
  (a btrfs subvol, or ~/.local, or a Flatpak/Nix-style profile), crypto-
  identified by their key. Base = one read-only subvol; each user = another
  writable subvol.

  (cold-storage.md disambiguates "crypto-identified": user DATA = encrypted
  home; user APPS = keyed-mount only, since code is not a secret.)

  WHO HAS THE RIGHT — whoever's key is currently cast. Plug the USB/yubikey
  into the remote -> the key casts -> the layer mounts and the packages show.
  Unplug -> the layer unmounts, gone. The base was never touched. Identity
  (crypto) -> layer (writable subvol) -> software (packages), keyed together by
  the cast. This is "plug in your USB, your data shows" made structural.

  THE HARD CASE — a package that genuinely needs system changes (kernel module,
  system unit, driver) is NOT a user install. It is a base change, and it goes
  through the blueprint, not the user. The user does not sudo it; the user
  REQUESTS it, and the KEYE folds it into the next base image. That is the
  only path into the base.

  PACMAN — stays, but becomes a base-only tool, driven by the blueprint, never
  by a user's shell. The user's package tool is the user-layer installer. §7.1
  already says it: "distro ships kernel + pacman ONLY" — pacman is the base's
  tool, not the user's.

This is the substrate for the remote-with-yubikey casting design (a future
card); immutability itself is a TV-product feature, NOT applied to the dev
workbench — this box stays writable until the base swap is proven.
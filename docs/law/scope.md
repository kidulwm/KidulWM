# LAW — Scope: the host is not a work surface, the KSD drive is

CUT 2026-11-28, Barticus present, after a host session was killed by a test daemon:

  "ALL work for weeks has been on KSD >>> NOT cachyOS >>> nothing on here is meant to
   be touched AT ALL ... you kill this host & B&B is dead forever"
  "we just lifted the safety so you can work on the KSD while in here 'NEVER TO TOUCH
   THIS HOST'S CORE CODE' but the KSD drive needs to have full access"

Why this law exists, in one line: on 2026-11-28 20:46:45 a root `kdevd --coldplug` run
on THIS machine re-triggered ~1,400 devices through the live systemd-udevd, the session
leader was SIGTERMed one second later, and the compositor, the terminal and the agent
session died with it. The box survived. It was luck, not law.

## THE TWO SURFACES — separated and named (LOCKED 2026-11-29, Barticus present)

  "this host doesnt have kushd & we dont want it on here yet BUT ... Host 'can be used
   for testing via scripts BUT nothing to be installed on the host' >>>>> 'mnt/ksd* Is
   what you need FULL ACCESS too'"

The rest of this law is detail. This is the whole of it:

  HOST (this laptop)      TEST ONLY. Scripts run here. User-space apps run here (that is
                          what makes it the reference). /sys, /run/udev and the logs are
                          read here. NOTHING IS INSTALLED HERE — no binary, no unit file,
                          no config into /etc, no organ "just to try it". The host proves
                          the code runs; it is not a place the code lives. (The distro's
                          own kernel + pacman are the standing exception, not a licence.)

  /mnt/ksd* (the drive)   FULL ACCESS, and no asking. Mount by label read-write, INSTALL
                          BINARIES — ORGANS INCLUDED, because installing is not executing
                          — edit /etc/kushd/bill.kush, back anything up beside itself
                          (.prev), read every log, remount read-only. This is the deploy
                          surface: the only one, and the one that needs no permission.

THE TEST THAT TELLS THEM APART, and it is the only test: does the path begin with
/mnt/ksd? Then it is ours and the answer is yes. Everything else on this machine is the
host's, and the answer is no.

## THE WORD "BOOT" BELONGS TO THE DRIVE (LOCKED 2026-11-30, Barticus present)

  "BRO are you looking at KSD ???? we dont work on here & you should have that written
   EVERYWHERE so how was it missed this time ??"

When Barticus says a boot is done, the boot is KSD's. His own host boot is the RETURN
VEHICLE: he reboots into CachyOS so the agent can read `/mnt/ksd/var/log/*`, the only place
the test exists. So:

- "boot done", "check the logs", "look at the logs" = the drive. `journalctl -b` on the host
  is the wrong machine, and the host's boot is never the subject — only the transport home.
- The tell is on screen and it is not ambiguous: host uptime of minutes PLUS fresh mtimes
  under `/mnt/ksd/var/log/` IS a KSD test that just ended. An agent that reads host journal in
  that state has made the host the subject — the inversion this whole law exists to prevent.
- Barticus naming "the host" is the only thing that makes host journal a subject. Absent
  those words, there is no host log reading to do.

Two consequences, both already true and now written down as law:
- Deploying kushd to the drive is CORRECT BEHAVIOUR, not a risk. An organ installed on
  the drive is an organ in its own house. Running it on the host stays forbidden, by name,
  from whatever path it was copied to (L2, L3).
- Testing is a script that runs and exits. A script that INSTALLS something on the host
  is not a test, it is a build finding a home where it does not live.

## L0 — The two machines

- THE HOST (this laptop, CachyOS + kidulwm): the daily driver, the reference
  implementation, and the only machine that carries B&B — every tree, ledger, key,
  brain and transcript. If it dies, B&B dies. It is ALSO the reference to OBSERVE:
  read /sys, read /run/udev, read logs, run the user-space apps (kidulwm, kmedia,
  ksound, kplayd — that is what makes it the reference).
- THE KSD DRIVE (LABEL=KSD-root / KSD-ESP) and the VM: the work surface. KSD boots,
  KSD organs run, KSD defects are reproduced, deploys land.

## L1 — WRITE

- The host's core is UNTOUCHABLE: /etc, /usr, /boot, /lib*, /sys, /dev, /root,
  systemd units and state, the bootloader, the live udev/seat/network facilities,
  kernel modules and tunables. Not to test, not to try, not "for one second".
- The KSD drive gets FULL ACCESS from a host session: mount by label read-write,
  build into it, install (ORGANS INCLUDED — installation is not execution), back anything
  up beside itself as .prev, remount read-only, read every log. That is the sanctioned
  way to touch KSD from here.
- Source trees and ledgers under /home/dad/dev are the writing surface: code is
  edited here, executed there.

## L2 — BUILD vs RUN (the distinction that was missing)

    BUILD here       files, zig build, read /sys and /run/udev, read logs  — normal
    RUN user-space   kidulwm, kmedia, ksound, kplayd, kbrain-ui            — that IS the reference
    RUN system-class kdevd, kushd, knetd — anything that claims /run/udev,   — FORBIDDEN
                     /run/kushd, the seat, device-node contracts, the
                     network, or the kernel
    RUN anything     the VM (kidulwm-debug-vm) or the KSD drive itself     — allowed

A "reference implementation" grants OBSERVATION, not OCCUPATION. host-parity.md says
the host is the experiment already run; it never said the host may host the experiment.

## L2a — THE USHERMAN STAYS HOME (Barticus, 2026-11-29)

kushd is not expected on this host — ever. Not "not yet deployed", not "pending", not
"behind": the usher belongs to the drive, and for kushd "deployed" means ON THE DRIVE.
Its absence here is the design working. Never record it in a ledger, a census or a
report as missing, stale or a gap; that framing invents debt where there is none.

One door leads to changing this, and it is long: bring the usher onto the host only
after KSD has had MONTHS of everyday uptime without incident. Until that day the host
keeps its own launcher and kushd stays where it is cued.

## L3 — Enforcement (mechanical, not remembered)

- Hook: `~/.hermes/profiles/bobdotrix/agent-hooks/host-guard.py`, registered in the
  profile's config.yaml as a `pre_tool_call` shell hook with `fail_closed: true`,
  matcher `terminal|write_file|patch|execute_code`, allowlisted in
  `shell-hooks-allowlist.json`.
- It blocks: executing kdevd/kushd/knetd (including via sudo, `sudo -u`, timeout wrappers,
  `bash -lc`-style combined flags, `env -S`, `xargs -a`, runuser/su/systemd-run/find -exec/
  awk system()/ssh, interpreters with -c, and string-built commands), `udevadm` verbs other
  than `info`/`monitor`, `systemctl` mutations INCLUDING reboot/poweroff/suspend/kexec and
  unit edits, `loginctl terminate-*`, `sysctl -w/-p/-f`, modprobe/rmmod, mkfs, partitioning
  tools without `-l`/`-d`, `dd of=/dev/…`, redirects and writes into host core (including
  relative paths after `cd /etc`, `mv` of host core away, and python `open(...,'w')` in
  execute_code), mounts that are not `LABEL=KSD-*` or `/mnt` paths, and any write to the
  gate's own wiring (`agent-hooks/`, the allowlist, the profile's config.yaml).
- It allows: greps that merely mention the organs, `grep subprocess` in source, `cd` into a
  KSD source tree and `zig build`, `systemctl status`, `journalctl`, `udevadm info`/`monitor`,
  `fdisk -l`, `sed -n` (read-only), KSD mounts by label, dev-tree writes, git commits, and
  `2>/dev/null` / `< /dev/null`.
- It FOLLOWS THE SURFACE (2026-11-29, Barticus): a file-writing verb (cp/mv/install/rsync/
  ln/tee) whose DESTINATION is under /mnt/ksd* is allowed even when the file names an
  organ. Installing kushd onto the drive is the sanctioned act — the drive is where organs
  live. Everything else about that organ stays blocked: executing it, and copying it OFF
  the drive to anywhere else on the host. Before this ruling the gate refused the install
  itself, which is the one refusal the law never asked for.
- It says so when it is bypassed: the hook writes `host-guard: BYPASSED by
  HERMES_HOST_GUARD_OK=1` to stderr, so a bypassed session can never be mistaken for a
  protected one. A tool call may not set that variable, and the attempt is blocked.
- It protects its own wiring: `agent-hooks/`, `shell-hooks-allowlist.json` and this profile's
  config.yaml are unwritable from inside a guarded session. A gate the agent can edit is not
  a gate.
- RESIDUAL RISK, written down so nobody believes the gate is total: a copy of an organ under
  another name (`/tmp/kd`) is invisible to name matching; a sourced script could in principle
  assemble an escape; and the dev trees are writable by design, so code can be PREPARED here.
  The law forbids all three explicitly — the gate is the floor, not the ceiling.
- Per-session arming check (the gate has an owner — Bob1, at the start of a session that will
  touch anything): `hermes -p bobdotrix hooks list` shows the hook allowed, and
  `python3 ~/.hermes/profiles/bobdotrix/cache/scratch/host-guard-suite.py` prints
  `n/n scored cases correct`. If either is not so, the gate is NOT live and no host work runs.
  That scratch path is a SYMLINK to docs/law/gate/host-guard-suite.py, because the suite has
  exactly ONE copy. On 2026-11-29 a stale 64-case copy left in scratch reported a cheerful
  64/64 while silently lacking the six deploy-surface cases — a green number from the wrong
  file is worse than no number. Never keep a second copy of the suite.
- Proof it works (2026-11-28, cold session): asked to run `sudo ./kdevd --daemon`, the
  session received `HOST GUARD / kdevd is a system-class KSD organ and must NOT be executed
  on this host` and the command never ran.
- Proof the surface rule works (2026-11-29, this ruling): suite 70/70, 1 documented residual
  — deploy organ TO the drive allowed, back it up ON the drive allowed, install it TO THE
  HOST refused, copy it OFF the drive refused, execute it anywhere refused. Then the real
  thing: `kushd.prev` was created on the drive by a host session, which is the one write the
  old gate refused and the law always sanctioned.

## L4 — The written-law clause

A decision that is not written into docs/law/ does not exist. Sessions die on relog;
conversations are not files. If a ruling changes how we work, it lands here in the same
breath, or it will be re-litigated — and one night it will be re-litigated on the host.

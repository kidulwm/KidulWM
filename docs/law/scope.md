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
  build into it, copy, remount read-only, read every log. That is the sanctioned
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
- Proof it works (2026-11-28, cold session): asked to run `sudo ./kdevd --daemon`, the
  session received `HOST GUARD / kdevd is a system-class KSD organ and must NOT be executed
  on this host` and the command never ran. Suite: 64/64 scored cases, 1 documented residual.

## L4 — The written-law clause

A decision that is not written into docs/law/ does not exist. Sessions die on relog;
conversations are not files. If a ruling changes how we work, it lands here in the same
breath, or it will be re-litigated — and one night it will be re-litigated on the host.

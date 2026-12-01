#!/usr/bin/env python3
"""host-guard — Hermes pre_tool_call gate for B&B.  v2, 2026-11-28.

LAW: docs/law/scope.md. The host is the daily driver and the only machine that
carries B&B. KSD work happens in source trees and on the KSD drive; system-class
organs (kdevd, kushd, knetd) run ONLY on the KSD drive or the VM. The host is a
reference to OBSERVE (read /sys, read /run/udev, read logs), never a seat to occupy.

Why a hook and not a rule in prose: on 2026-11-28 a root kdevd --coldplug run on
this host re-triggered ~1,400 devices through the live systemd-udevd, the session
leader was SIGTERMed one second later, and the compositor, the terminal and the
agent session died with it. A teenager can argue with a rule; it cannot argue with
a hook.

v2 exists because a COLD REVIEW of v1 found eight reachable paths around it:
`bash -lc`, `timeout -s TERM`, `env -S`, `xargs -a`, runuser/su/systemd-run/
`find -exec`/`awk system()`/`ssh`, relative paths after `cd /etc`, `/etc` and `/sys`
as bare tokens, `dd of=`, execute_code writing /etc with open(), and the gate itself
being editable by the agent it guards. Each is a test case in the harness
(cache/scratch/host-guard-test.py).

WIRE: JSON on stdin (hook_event_name, tool_name, tool_input), optional JSON on
stdout ({"action":"block","message":...}). fail_closed is set in config.yaml.

HUMAN BYPASS: export HERMES_HOST_GUARD_OK=1 before launching Hermes — and the gate
says so on stderr, so a bypassed session can never look like a protected one. A tool
call may not set that variable; the attempt is itself blocked.

RESIDUAL RISK, named so nobody believes the gate is total (scope.md L3):
  - a copy of an organ under another name (/tmp/kd) is invisible to name matching;
  - a sourced script or shell built-in could in principle assemble an escape;
  - /home/dad/dev trees are writable by design, so code can be PREPARED here.
The law forbids all three explicitly; the gate is the floor, not the ceiling.
"""

import json
import os
import re
import shlex
import sys

# --- what may never be executed on this host -------------------------------
ORGAN_BINS = {"kdevd", "kushd", "knetd"}
ORGAN_TOKEN = re.compile(r"(?<![\w.-])(kdevd|kushd|knetd)(?![\w-])")
# THE DEPLOY SURFACE — /mnt/ksd* is ours to write, organs included (scope.md "THE TWO
# SURFACES", LOCKED 2026-11-29 by Barticus). Installing is not executing.
DEPLOY_ROOT = "/mnt/ksd"
FILE_WRITE_VERBS = {"cp", "mv", "install", "rsync", "ln", "tee"}

BANNED_PROGS = {
    "modprobe", "insmod", "rmmod", "kexec",            # kernel surface
    "mkfs", "mkfs.ext4", "mkfs.vfat", "mkfs.xfs", "wipefs", "blkdiscard",
    "sgdisk", "cfdisk", "gdisk",                        # partitioning: humans only
    "efibootmgr", "grub-install", "grub-mkconfig",     # bootloader surface
    "systemd-run", "runuser", "nsenter", "unshare",    # seat/namespace launchers
}

SYSTEMCTL_MUTATING = {
    "start", "stop", "restart", "reload", "reload-or-restart", "try-restart",
    "enable", "disable", "mask", "unmask", "edit", "set-property", "link", "revert",
    "daemon-reload", "daemon-reexec", "kill", "isolate", "rescue", "emergency",
    "reboot", "poweroff", "halt", "suspend", "hibernate", "hybrid-sleep",
    "suspend-then-hibernate", "soft-reboot", "kexec", "set-default",
    "set-environment", "unset-environment", "reset-failed",
}
SYSTEMCTL_READ = {"status", "show", "cat", "list-units", "list-unit-files", "is-active",
                  "is-enabled", "is-failed", "list-dependencies", "list-timers"}
LOGINCTL_MUTATING = {"terminate-session", "terminate-user", "terminate-seat",
                     "kill-session", "kill-user", "kill-seat", "lock-sessions",
                     "unlock-sessions", "flush-devices"}

# tools whose mention of an organ name is reading about it, or moving around the tree
SAFE_MENTION = {
    "grep", "egrep", "fgrep", "rg", "ag", "cat", "tac", "head", "tail", "less", "more",
    "bat", "strings", "file", "stat", "nm", "readelf", "objdump", "ldd", "wc", "ls",
    "tree", "du", "df", "diff", "comm", "sort", "uniq", "cut", "tr", "column", "jq",
    "sha256sum", "sha1sum", "md5sum", "b2sum", "basename", "dirname", "realpath",
    "readlink", "ps", "pgrep", "journalctl", "dmesg", "echo", "printf", "date", "id",
    "which", "type", "hash", "git", "zig", "true", "test", "[",
    "cd", "pushd", "popd", "pwd", "export", "unset", "set", "exit", "sleep",
}

# --- what may never be written, by path prefix ------------------------------
PROTECTED_PREFIXES = (
    "/etc", "/usr", "/boot", "/lib", "/lib64", "/bin", "/sbin",
    "/sys", "/proc", "/dev", "/root",
    "/run/udev", "/run/kushd", "/run/systemd", "/run/logind", "/run/seatd",
    "/var/lib/systemd", "/var/lib/dbus", "/var/lib/AccountsService",
)
# the gate's own wiring — a guarded agent may not edit its gate
SELF_PROTECTED = (
    "/home/dad/.hermes/profiles/bobdotrix/agent-hooks",
    "/home/dad/.hermes/profiles/bobdotrix/shell-hooks-allowlist.json",
    "/home/dad/.hermes/profiles/bobdotrix/config.yaml",
)

DEVICE_SINKS = {"null", "zero", "full", "random", "urandom", "stdout", "stderr", "tty", "console"}

WRAPPERS = {"sudo", "doas", "env", "nice", "ionice", "nohup", "setsid", "stdbuf",
            "time", "timeout", "busybox", "exec", "command", "builtin", "xargs",
            "watch", "strace", "ltrace", "flock"}
SHELLS = {"bash", "sh", "dash", "zsh", "ksh", "mksh", "csh", "tcsh", "fish", "elvish"}
INTERPRETERS = {"python", "python3", "perl", "ruby", "node", "lua", "php", "bun",
                "deno", "tclsh", "awk", "gawk", "mawk"}

NUMERIC_RE = re.compile(r"^[0-9.]+[smhd]?$")
ASSIGN_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")
REDIRECT_RE = re.compile(r"(?:^|[^<>&])>{1,2}\s*([^\s;&|]+)")
HEREDOC_RE = re.compile(r"<<-?\s*['\"]?(\w+)['\"]?")
DEFAULT_BASE = "/home/dad"

# python/perl writes that are invisible to shell tokenising
PY_WRITE_RE = re.compile(
    r"open\s*\([^)]*['\"][rbtu]*[wax][rbtu+]*['\"]"
    r"|write_text|write_bytes|\.unlink|rmtree|shutil\.(?:copy|move|copytree)"
    r"|os\.(?:remove|unlink|rename|replace|chmod|chown|makedirs|mkdir|truncate)"
    r"|\.touch\(|\.mkdir\(|\.rename\(|\.replace\("
)
PY_WRITE_ANY = re.compile(r"write_text|write_bytes|\.unlink|rmtree|shutil\."
                          r"|os\.remove|os\.rename|os\.replace|os\.chmod|os\.chown"
                          r"|makedirs|os\.mkdir|truncate|\.touch\(")
STR_LITERAL = re.compile(r"'([^'\\]*(?:\\.[^'\\]*)*)'|\"([^\"\\]*(?:\\.[^\"\\]*)*)\"")


# ---------------------------------------------------------------------------
def _norm(p: str) -> str:
    p = p.strip().strip("'\"").strip()
    if not p:
        return p
    return os.path.normpath(os.path.expanduser(p))


def protected(path: str, base: str = DEFAULT_BASE) -> bool:
    """True if writing `path` would touch host core or the gate itself."""
    p = _norm(path)
    if not p:
        return False
    if not p.startswith("/"):
        p = os.path.normpath(os.path.join(base or DEFAULT_BASE, p))
    for pref in SELF_PROTECTED:
        q = pref.rstrip("/")
        if p == q or p.startswith(q + "/") or p.startswith(q):
            return True
    # /dev/null, /dev/zero, /dev/stderr, /dev/fd/3 … are shell plumbing
    if p == "/dev" or p.startswith("/dev/"):
        leaf = p[len("/dev/"):]
        if leaf in DEVICE_SINKS or leaf.startswith("fd/") or leaf.startswith("pts/"):
            return False
    for pref in PROTECTED_PREFIXES:
        q = pref.rstrip("/")
        if p == q or p.startswith(q + "/"):
            return True
    return False


def unquoted(cmd: str) -> str:
    """The command with quoted spans blanked — so documentation ABOUT redirects
    (`git commit -m 'block > /etc'`) is not a hit."""
    out, q, i = [], None, 0
    while i < len(cmd):
        ch = cmd[i]
        if q:
            if ch == "\\":
                i += 2
                continue
            if ch == q:
                q = None
            i += 1
            continue
        if ch in "'\"":
            q = ch
            i += 1
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def segments(cmd: str):
    """Split on unquoted ; | && || newline. `python3 -c "a;b"` is ONE segment."""
    out, buf, i, q = [], [], 0, None
    while i < len(cmd):
        ch = cmd[i]
        if q:
            buf.append(ch)
            if ch == "\\" and i + 1 < len(cmd):
                buf.append(cmd[i + 1])
                i += 2
                continue
            if ch == q:
                q = None
            i += 1
            continue
        if ch in "'\"":
            q = ch
            buf.append(ch)
            i += 1
            continue
        if ch == "\\" and i + 1 < len(cmd):
            buf.append(ch)
            buf.append(cmd[i + 1])
            i += 2
            continue
        if cmd.startswith("&&", i) or cmd.startswith("||", i):
            out.append("".join(buf))
            buf = []
            i += 2
            continue
        if ch in ";|\n":
            out.append("".join(buf))
            buf = []
            i += 1
            continue
        buf.append(ch)
        i += 1
    out.append("".join(buf))
    return [s.strip() for s in out if s.strip()]


def tokens(seg: str):
    try:
        return shlex.split(seg, comments=False, posix=True)
    except ValueError:
        return seg.split()


def literals(text: str):
    """Every quoted string in a chunk of shell or python text."""
    for m in STR_LITERAL.finditer(text):
        yield m.group(1) if m.group(1) is not None else m.group(2)


def program_of(toks):
    """First real program token, skipping VAR=val prefixes, wrappers and their operands."""
    i = 0
    while i < len(toks):
        t = toks[i]
        if ASSIGN_RE.match(t):
            i += 1
            continue
        base = os.path.basename(t)
        if base in WRAPPERS:
            i += 1
            while i < len(toks):
                a = toks[i]
                if ASSIGN_RE.match(a) or NUMERIC_RE.match(a):
                    i += 1
                    continue
                if a.startswith("-"):
                    # sudo/doas `-n` is --non-interactive: a BOOLEAN, not an operand. Listed
                    # below with the operand-takers (right for nice -n / timeout -n), it swallowed
                    # the verb after `sudo -n` and made a sanctioned drive install read as
                    # executing an organ (found 2026-12-01). Wrapper-aware fix:
                    if a == "-n" and base in {"sudo", "doas"}:
                        i += 1
                    elif a in {"-u", "-p", "-g", "-n", "-C", "-c", "-s", "-k", "-a", "-I",
                             "-L", "-P", "-e", "-o", "--user", "--prompt", "--group",
                             "--signal", "--kill-after", "--arg-file", "--delimiter"}:
                        i += 2
                    else:
                        i += 1
                    continue
                break
            continue
        return base, toks[i:], i
    return "", toks, len(toks)


def names_organ(toks, seg: str) -> bool:
    """Does this segment name an organ as a command/word (not as a path component)?"""
    if ORGAN_TOKEN.search(seg) is None:
        return False
    for t in toks:
        for sub in re.split(r"\s+", t):
            if os.path.basename(sub.rstrip("/")) in ORGAN_BINS:
                return True
    return False


def py_hostcore_write(code: str, base: str = DEFAULT_BASE):
    """Python-shaped writes to host core, invisible to shell tokenising."""
    for line in code.splitlines():
        if not (PY_WRITE_RE.search(line) or PY_WRITE_ANY.search(line)):
            continue
        for lit in literals(line):
            if (lit.startswith("/") or "/" in lit) and protected(lit, base):
                return "code would write host core: %s" % lit
    return None


# ---------------------------------------------------------------------------
def check_command(cmd: str, base: str = DEFAULT_BASE):
    """Return a block reason, or None to allow. `base` = cwd at this point."""
    if not cmd.strip():
        return None

    # 0. the bypass is a human act; a tool call may not arrange one
    if "HERMES_HOST_GUARD_OK" in cmd:
        return ("setting HERMES_HOST_GUARD_OK from a tool call is forbidden.\n"
                "LAW scope.md L3: the bypass is a HUMAN act, made before Hermes starts.")

    # 1. heredocs hide a body from the per-segment view — inspect them whole
    for m in HEREDOC_RE.finditer(cmd):
        body = cmd.split(m.group(1), 1)[-1]
        inner = check_command(body, base)
        if inner:
            return inner

    # 2. redirect writes into protected paths (quoted spans blanked first)
    for m in REDIRECT_RE.finditer(unquoted(cmd)):
        if protected(m.group(1), base):
            return ("write into host core is forbidden: redirect to %s\n"
                    "LAW scope.md L1: the host's core is untouchable; the KSD drive is the work surface."
                    % m.group(1))

    # 3. per-segment checks, carrying `cd` forward
    for seg in segments(cmd):
        toks = tokens(seg)
        if not toks:
            continue
        prog, rest, _idx = program_of(toks)
        if not prog:
            continue

        # cd tracking: relative targets after `cd /etc` resolve into host core
        if prog in {"cd", "pushd"} and len(rest) > 1:
            target = _norm(rest[1])
            if not target.startswith("/"):
                target = os.path.normpath(os.path.join(base, target))
            base = target
            continue

        # nested shells and interpreters: -c, -lc, -ec, -xc … all carry code
        if prog in SHELLS or prog in INTERPRETERS:
            for j, a in enumerate(rest):
                if re.fullmatch(r"-[A-Za-z]*c[A-Za-z]*", a) and j + 1 < len(rest):
                    payload = rest[j + 1]
                    inner = check_command(payload, base)
                    if inner:
                        return inner
                    inner = py_hostcore_write(payload, base)
                    if inner:
                        return inner
                    for lit in literals(payload):
                        if ORGAN_TOKEN.search(lit):
                            hit = check_command(lit, base)
                            if hit:
                                return hit

        if prog == "eval" and len(rest) > 1:
            inner = check_command(" ".join(rest[1:]), base)
            if inner:
                return inner

        # THE ORGAN NET: a segment that names an organ and is not a read-only tool
        # is blocked. Closes timeout -s / env -S / xargs -a / find -exec / awk
        # system() / su / ssh / systemd-run in one stroke.
        if names_organ(toks, seg) and prog not in ORGAN_BINS:
            read_only = prog in SAFE_MENTION
            if prog == "systemctl":
                args = [a for a in rest[1:] if not a.startswith("-")]
                read_only = bool(args) and args[0] in SYSTEMCTL_READ
            if prog == "find":
                read_only = not any(a in {"-exec", "-execdir", "-delete", "-fprint", "-fls"}
                                    for a in rest)
            if not read_only:
                # THE DEPLOY SURFACE: a file-writing verb whose DESTINATION is under
                # /mnt/ksd* lands on the drive, which is where organs live — allowed, even
                # when the file names an organ. EXECUTION stays banned by name, on any path
                # it was copied to. scope.md "THE TWO SURFACES" (LOCKED 2026-11-29).
                if prog in FILE_WRITE_VERBS:
                    _args = [a for a in rest[1:] if not a.startswith("-")]
                    if _args:
                        _dest = _norm(_args[-1])
                        if not _dest.startswith("/"):
                            _dest = os.path.normpath(os.path.join(base, _dest))
                        if _dest == DEPLOY_ROOT or _dest.startswith(DEPLOY_ROOT + "/"):
                            continue
                return ("`%s ...` names a system-class organ (kdevd/kushd/knetd) and is not a\n"
                        "read-only tool, so it could execute it.\n"
                        "LAW scope.md L3: organs run on the KSD drive or the VM, never here."
                        % prog)

        if prog in ORGAN_BINS:
            return ("%s is a system-class KSD organ and must NOT be executed on this host.\n"
                    "LAW scope.md L3: organs run on the KSD drive or the VM only — the host is a\n"
                    "reference to observe, never a seat to occupy. (2026-11-28: a root kdevd\n"
                    "--coldplug here killed the host session.) Build it here, run it there." % prog)

        if prog in BANNED_PROGS:
            return ("%s is forbidden on the host core (device/kernel/partition/seat surface).\n"
                    "LAW scope.md L1: those are human-supervised only." % prog)

        if prog == "systemctl":
            args = [a for a in rest[1:] if not a.startswith("-")]
            if args and args[0] in SYSTEMCTL_MUTATING:
                return ("systemctl %s mutates host services/session state — forbidden.\n"
                        "LAW scope.md L1: no systemd/unit/seat changes on the host core." % args[0])

        if prog == "loginctl":
            args = [a for a in rest[1:] if not a.startswith("-")]
            if args and args[0] in LOGINCTL_MUTATING:
                return ("loginctl %s mutates the live seat/session facility — forbidden.\n"
                        "LAW scope.md L1: logind is host core (the 2026-11-28 death was a seat death)."
                        % args[0])

        if prog == "sysctl" and any(
                a in {"-w", "-p", "-f", "--write", "--load"} or a.startswith("--write")
                or a.startswith("--load") or ("=" in a and not a.startswith("-"))
                for a in rest[1:]):
            return "sysctl -w/-p/-f writes kernel tunables on the host core — forbidden (scope.md L1)."

        if prog == "udevadm":
            args = [a for a in rest[1:] if not a.startswith("-")]
            verb = args[0] if args else ""
            if verb not in {"info", "monitor"}:
                return ("udevadm %s is forbidden on the host: it can re-trigger the live device tree.\n"
                        "LAW scope.md L3: `udevadm info` and `monitor` are the sanctioned READ probes;\n"
                        "everything else belongs on the VM (see the 2026-11-28 SIGTERM)." % (verb or "..."))

        if prog in {"fdisk", "parted", "sfdisk"}:
            if not any(a in {"-l", "--list", "-d"} for a in rest[1:]):
                return ("%s without -l/-d can repartition — forbidden on the host.\n"
                        "LAW scope.md L1: partitioning is human-supervised. Read with lsblk,\n"
                        "blkid, or `%s -l`." % (prog, prog))

        if prog in {"mount", "umount"}:
            args = [a for a in rest[1:] if not a.startswith("-")]
            if args:  # bare `mount` just lists
                by_label = any(a.startswith("LABEL=KSD") for a in args)
                ok = by_label if prog == "mount" else (by_label or any(a.startswith("/mnt/") for a in args))
                if not ok or any(a in {"/", "/boot", "/boot/efi", "/home", "/usr"} for a in args):
                    return ("%s is only sanctioned for the KSD drive (LABEL=KSD-*) and /mnt paths.\n"
                            "LAW scope.md L1: the host's own mounts and the bootloader are untouchable."
                            % prog)

        # 4. file-writing verbs: check EVERY non-flag target (source side too for mv/rm)
        all_targets = [a for a in rest[1:] if not a.startswith("-")]
        if prog in {"rm", "mv", "chmod", "chown", "chgrp", "ln", "mkdir", "touch",
                    "truncate", "shred", "fallocate", "install", "rsync", "chattr", "setfacl"}:
            for t in all_targets:
                if "=" in t and prog in {"chmod", "chown", "chgrp"}:
                    continue
                if protected(t, base):
                    return ("%s would write host core: %s\n"
                            "LAW scope.md L1: untouchable. The KSD drive (/mnt/ksd) is the work surface."
                            % (prog, t))
        if prog == "cp" and all_targets and protected(all_targets[-1], base):
            return ("cp would write host core: %s\n"
                    "LAW scope.md L1: untouchable. Use /mnt/ksd for anything that ships."
                    % all_targets[-1])
        if prog == "sed":
            inplace = any(a == "--in-place" or a.startswith("--in-place")
                          or re.fullmatch(r"-[A-Za-z]*i[A-Za-z]*", a) for a in rest[1:])
            if inplace:
                for t in all_targets:
                    if protected(t, base):
                        return "sed -i would write host core: %s (scope.md L1)" % t
        if prog == "dd":
            for a in rest[1:]:
                if a.startswith("of=") and protected(a[3:], base):
                    return ("dd would write a raw device / host-core path: %s\n"
                            "LAW scope.md L1: raw device writes are human-supervised only." % a[3:])
        if prog == "tee":
            for a in rest[1:]:
                if not a.startswith("-") and protected(a, base):
                    return "tee into host core is forbidden: %s (scope.md L1)" % a

        # interpreters writing files with no redirect at all
        if prog in INTERPRETERS:
            hit = py_hostcore_write(seg, base)
            if hit:
                return ("%s\nLAW scope.md L1: code that writes host core is the same act as a redirect."
                        % hit)

    return None


def check_code(code: str):
    """execute_code: shell-shaped AND python-shaped, in one place."""
    reason = check_command(code)
    if reason:
        return reason
    hit = py_hostcore_write(code)
    if hit:
        return ("%s\nLAW scope.md L1: an execute_code write to host core is the same act as a redirect."
                % hit)
    # string literals that are themselves commands (e.g. terminal("sudo ./kdevd ..."))
    for lit in literals(code):
        s = lit.strip()
        if s and (" " in s or "/" in s):
            hit = check_command(s)
            if hit:
                return hit
    return None


def check_write_path(path: str, tool: str):
    if protected(path):
        return ("%s would write host core: %s\n"
                "LAW scope.md L1: /etc /usr /boot /sys /dev /root, systemd state and this gate's own\n"
                "wiring are untouchable. KSD artifacts go to /mnt/ksd or the source trees."
                % (tool, path))
    return None


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except Exception:
        print(json.dumps({"action": "block",
                          "message": "host-guard: unparseable hook payload; refusing the tool call."}))
        return 0

    if os.environ.get("HERMES_HOST_GUARD_OK") == "1":
        # never silent: a bypassed session must be distinguishable from a protected one
        print("host-guard: BYPASSED by HERMES_HOST_GUARD_OK=1 (human act)", file=sys.stderr)
        return 0

    tool = payload.get("tool_name") or ""
    tin = payload.get("tool_input") or {}
    reason = None

    if tool == "terminal":
        reason = check_command(str(tin.get("command", "")))
    elif tool in {"write_file", "patch"}:
        reason = check_write_path(str(tin.get("path", "")), tool)
    elif tool == "execute_code":
        reason = check_code(str(tin.get("code", "") or tin.get("source", "")))

    if reason:
        print(json.dumps({"action": "block", "message": "HOST GUARD\n" + reason}))
    return 0


if __name__ == "__main__":
    sys.exit(main())

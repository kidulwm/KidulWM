#!/usr/bin/env python3
"""ksd-boot-report — 'boot done' means THIS, every time.

WHY: 2026-11-30, a KSD boot test finished and the agent ran a host-boot triage
instead, then had to be asked "BRO are you looking at KSD ????". The trigger
phrase lived in one session's head. Now it lives in a file.

Runs on the HOST (or anywhere with the drive mounted), reads /mnt/ksd read-only,
and never touches the host journal: the drive is the subject, the host boot is
just the vehicle that let us read it.

    python3 tools/ksd-boot-report.py [--json]

Sections answer, in order: did the deploy land, is audio alive, is the browser's
trust store fixed, what did the network witness say, and what else is broken.
"""
import json
import os
import re
import subprocess
import sys
import time

LOG = os.environ.get("KSD_LOG_DIR", "/mnt/ksd/var/log")
ROOT = "/mnt/ksd"
out = []          # (verdict, text)
raw = {}          # machine-readable facts
BOOT_EPOCH = None # KSD boot instant (kboot.log mtime); anchors the UTC-of-day logs


def say(verdict, text):
    out.append((verdict, text))


def read(name):
    p = os.path.join(LOG, name)
    try:
        b = open(p, "rb").read().replace(b"\x00", b"\n")
    except FileNotFoundError:
        return None
    return [x.decode("utf8", "replace").rstrip() for x in b.split(b"\n") if x.strip()]


def newest_block(lines, ts_re):
    """Lines from the last boot: the block after the final backwards time jump."""
    if not lines:
        return []
    ts = [(i, ts_re.search(l).groups()) for i, l in enumerate(lines) if ts_re.search(l)]
    start = 0
    for k in range(1, len(ts)):
        if ts[k][1][:3] < ts[k - 1][1][:3]:
            start = ts[k][0]
    return lines[start:]


def tod_bounds(boot_epoch, now=None):
    """Valid time-of-day intervals for lines written during the boot at boot_epoch.

    The pipewire-family logs carry UTC time-of-day and no date. Date them the only
    honest way: a line cannot be newer than NOW (a tod later than now's tod belongs to
    an earlier day) and it cannot predate the boot. Anything else lets yesterday's
    06:42 lines be scored as this boot's — which is what a widened window did.
    """
    now = time.time() if now is None else now
    b, n = time.gmtime(boot_epoch), time.gmtime(now)
    lo = b.tm_hour * 3600 + b.tm_min * 60 + b.tm_sec
    hi = n.tm_hour * 3600 + n.tm_min * 60 + n.tm_sec
    return [(lo, hi)] if lo <= hi else [(lo, 86400), (0, hi)]


def boot_window(lines, ts_re, boot_epoch, span=1800):
    """Lines belonging to the boot that started at boot_epoch.

    The pipewire-family logs carry UTC times-of-day and no boot marker, and they
    append in chronological order, so "the last backwards time jump" finds nothing
    on a same-day run and the whole file leaks in. Anchor on the KSD boot instant
    instead: kboot.log's mtime is local, the log's HH:MM:SS is UTC — compare in UTC,
    modulo a day, inside [boot, boot+span]. Untimestamped lines (shell output such
    as the helpers' "Permission denied") are kept while the window is open — they
    belong to whichever boot was running when they were written.
    """
    if not lines:
        return []
    if boot_epoch:
        b = time.gmtime(boot_epoch)
        lo = b.tm_hour * 3600 + b.tm_min * 60 + b.tm_sec
        bounds = tod_bounds(boot_epoch)
        picked, inside = [], False
        for l in lines:
            m = ts_re.search(l)
            if m:
                h, mi, s = (int(x) for x in m.groups()[:3])
                tod = h * 3600 + mi * 60 + s
                inside = ((tod - lo) % 86400 <= span
                          and any(a <= tod <= z for a, z in bounds))
            if inside:
                picked.append(l)
        if picked:
            # A launcher's output (the audio gate's "[audio-gate] ..." line) is
            # printed BEFORE it execs the client, so it sits immediately above
            # the boot's first timestamped line and would be dropped by the
            # window test. Carry back over untimestamped lines (bounded).
            k = lines.index(picked[0]) if picked[0] in lines else 0
            pre = []
            j = k - 1
            while j >= 0 and k - j <= 8:
                if ts_re.search(lines[j]):
                    break
                pre.insert(0, lines[j])
                j -= 1
            return pre + picked
        return []
    return newest_block(lines, ts_re)


def newest_marker_block(lines, re_):
    """Lines from the last occurrence of a marker line (boot markers, launch markers)."""
    if not lines:
        return []
    idx = [i for i, l in enumerate(lines) if re_.search(l)]
    return lines[idx[-1]:] if idx else []


def count(lines, pat, flags=re.I):
    r = re.compile(pat, flags)
    return sum(1 for l in lines if r.search(l))


def first(lines, pat, flags=re.I):
    r = re.compile(pat, flags)
    for l in lines:
        if r.search(l):
            return l.strip()
    return None


def mtime(path):
    try:
        return os.path.getmtime(path)
    except OSError:
        return None


def fmt(ts):
    return time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(ts)) if ts else "?"


# ---------------------------------------------------------------- 0. the drive
def sec_drive():
    if not os.path.ismount(ROOT):
        say("FAIL", "{} is not a mount point — mount the KSD drive by label first "
                    "(sudo mount LABEL=KSD-root /mnt/ksd) and re-run".format(ROOT))
        return None
    try:
        opts = subprocess.run(["findmnt", "-no", "OPTIONS", ROOT], capture_output=True,
                              text=True, timeout=10).stdout.strip()
    except Exception:
        opts = "?"
    boot = mtime(os.path.join(LOG, "kboot.log"))
    raw["ksd_boot"] = fmt(boot)
    global BOOT_EPOCH
    BOOT_EPOCH = boot
    say("INFO", "source {} ({}) · KSD boot {} · host journal NOT read, by law".format(
        LOG, opts or "?", fmt(boot)))
    return boot


# ------------------------------------------------------------ 1. deploy landed
def sec_deploy(ksd_boot):
    k = read("kushd.log")
    if k is None:
        say("FAIL", "kushd.log missing — the usher never wrote a log")
        return
    blk = newest_marker_block(k, re.compile(r"bill: \d+ acts"))
    m = re.search(r"bill: (\d+) acts", blk[0]) if blk else None
    n = m.group(1) if m else "?"
    raw["bill_acts"] = n
    bill = os.path.join(ROOT, "etc/kushd/bill.kush")
    gate = os.path.join(ROOT, "usr/local/bin/ksd-wait-core")
    wit = os.path.join(ROOT, "usr/local/bin/ksd-trust-witness")
    gated = "ksd-wait-core" in open(bill, encoding="utf8", errors="replace").read() if os.path.exists(bill) else False

    if ksd_boot and mtime(bill) and ksd_boot < mtime(bill):
        say("FAIL", "THIS BOOT PREDATES THE DEPLOY: boot {} < bill {} — the run you just did "
                    "cannot show it. Boot again after the deploy.".format(
                        fmt(ksd_boot), fmt(mtime(bill))))
    say("OK" if n == "15" else "WARN",
        "usher seated {} acts from the bill{}".format(n, "" if n == "15" else " (expected 15)"))
    say("OK" if gated else "FAIL",
        "bill routes the audio clients through ksd-wait-core: {}".format(
            "yes" if gated else "NO — stale bill on the drive"))
    for p, tag in ((gate, "ksd-wait-core"), (wit, "ksd-trust-witness")):
        say("OK" if os.path.exists(p) else "WARN",
            "{} {}".format(tag, "installed" if os.path.exists(p) else "MISSING"))


def act_gate(name, ts_re, boot_epoch, lookahead=25):
    """Last "[audio-gate]" line in an act's own log, and whether it belongs to this boot.

    The launcher prints the line BEFORE it execs the client, so the line carries no
    timestamp of its own; the act's first timestamped line follows it. Date the gate by
    that neighbour instead of by a window measured from the boot, because an act may
    legitimately (re)start long after the boot — the 23:33Z boot started its act 86 min
    in, was gated, and a 30-minute window read it as "no gate line".

    Returns (line|None, log_present, same_boot).
    """
    lines = read(name)
    if lines is None:
        return None, False, False
    idx = [i for i, l in enumerate(lines) if "[audio-gate]" in l]
    if not idx:
        return None, True, False
    i = idx[-1]
    t = None
    for rng in (range(i + 1, min(len(lines), i + 1 + lookahead)),
                range(i - 1, max(-1, i - 1 - lookahead), -1)):
        for j in rng:
            m = ts_re.search(lines[j])
            if m:
                h, mi, s = (int(x) for x in m.groups()[:3])
                t = h * 3600 + mi * 60 + s
                break
        if t is not None:
            break
    if not boot_epoch or t is None:
        return lines[i].strip(), True, True      # cannot date it — report, never accuse
    same = any(a <= t <= z for a, z in tod_bounds(boot_epoch))
    if not same:
        # a launcher may run a hair before kboot.log's mtime; allow 60 s of slop
        lo = time.gmtime(boot_epoch)
        lo = lo.tm_hour * 3600 + lo.tm_min * 60 + lo.tm_sec
        same = (lo - t) % 86400 <= 60
    return lines[i].strip(), True, same


# ------------------------------------------------------------------- 2. audio
def sec_audio():
    k = read("kushd.log") or []
    blk = newest_marker_block(k, re.compile(r"bill: \d+ acts"))
    # The gate line is printed by the LAUNCHER, so it lands in the ACT's own log
    # (kushd redirects each act's stdout there), never in the usher's log. Score each
    # gated act SEPARATELY, and date its gate line from the act's own timestamps —
    # "either act has a gate line" cannot tell a gated act from a bypassed one.
    act_logs = (("kushd-pipewire-pulse.log", re.compile(r"\[(\d\d):(\d\d):(\d\d)\.")),
                ("kushd-wireplumber.log",   re.compile(r"\b(\d\d):(\d\d):(\d\d)\.\d{6}\b")))
    gates = [l for l in blk if "[audio-gate]" in l]
    for name, ts_re in act_logs:
        line, present, same_boot = act_gate(name, ts_re, BOOT_EPOCH)
        if not present:
            say("WARN", "{}: no log, so the audio gate cannot be checked for it".format(name))
            continue
        if line is None:
            say("FAIL", "{}: no [audio-gate] line at all — this act never went through "
                        "ksd-wait-core".format(name))
            continue
        if not same_boot:
            say("FAIL", "{}: gate line predates this boot — the act was NOT gated this boot "
                        "(stale bill, or a boot before the fix)".format(name))
            continue
        gates.append("{}  [{}]".format(line, name))
    raw["audio_gate_lines"] = len(gates)
    for l in gates:
        say("OK", l + "  (gated this boot)")

    pulse = read("kushd-pipewire-pulse.log")
    if pulse is not None:
        pb = boot_window(pulse, re.compile(r"\[(\d\d):(\d\d):(\d\d)"), BOOT_EPOCH)
        hd = count(pb, r"Host is down")
        raw["pulse_host_down"] = hd
        say("FAIL" if hd else "OK",
            "pulse log: {} 'Host is down' line(s){}".format(
                hd, " — the sink modules never loaded" if hd else " — fallback/always-sink loaded"))
        for l in pb:
            if "can't connect" in l or "always-sink" in l:
                say("FAIL", "  " + l.strip()[:150])

    died = [l for l in blk if "died wireplumber" in l]
    raw["wireplumber_deaths"] = len(died)
    say("WARN" if died else "OK",
        "wireplumber deaths this boot: {}{}".format(
            len(died), " (gated now, so any death here is a NEW cause)" if died else ""))

    cen = read("kushd-audiocensus.log")
    if cen is None:
        say("WARN", "no audiocensus log — the census helper still cannot write /var/log "
                    "(non-root act opening a root file); sink nodes unproven")
    else:
        cb = newest_block(cen, re.compile(r"\[?(\d\d):(\d\d):(\d\d)"))
        sinks = count(cb, r"node\.name|Audio/Sink|Sink")
        raw["sink_lines"] = sinks
        say("OK" if sinks else "WARN", "census mentions {} sink line(s)".format(sinks))

    snd = read("kushd-ksound.log")
    if snd is not None:
        bad = count(snd, r"pw_context_connect failed")
        say("FAIL" if bad else "OK",
            "ksound: {} pw_context_connect failure(s) across boots".format(bad))


# --------------------------------------------------------------- 3. trust test
def sec_trust():
    b = read("kidul-browser.log")
    if b is None:
        say("WARN", "no browser log — the browser was not launched this boot "
                    "(the trust test needs one launch)")
        return
    split = [i for i, l in enumerate(b) if l.startswith("=== launch ")]
    blocks = [b[i:(split[k + 1] if k + 1 < len(split) else len(b))]
              for k, i in enumerate(split)]
    tried = [x for x in blocks if any("load_state" in l for l in x)]
    blk = (tried or blocks or [[]])[-1]
    if not tried:
        say("WARN", "the last launch never attempted a load (no load_state line) — "
                    "pick the launch that typed a URL before judging trust")
    launch = blk[0].strip() if blk else "?"
    zt = count(blk, r"zero trusted certificates")
    states = re.findall(r"load_state: (\w+)", "\n".join(blk))
    raw["browser_launch"] = launch
    raw["zero_trust"] = zt
    raw["load_states"] = states
    say("FAIL" if zt else "OK",
        "{}: zero-trust warning {}x".format(launch, zt))
    if states:
        say("OK" if states[-1] == "loaded" and "loading" in states else "WARN",
            "load_state sequence: {}".format(" → ".join(states)))
    if states and states[-1] == "loaded" and "err" in states:
        say("WARN", "a 'loaded' AFTER an 'err' is the Safe-mode teaser, not the site — "
                    "do not read it as success")

    w = read("kushd-kidulwm.log")
    if w is not None:
        # The witness is launched by kidulwm-session BEFORE the compositor execs,
        # so its lines sit ABOVE the boot's own "KidulWM boot (" banner. Anchoring
        # on the last banner therefore hides them (it reported "witness did not
        # run" on a boot where it ran and printed TRUST: 0). Take the final
        # segment as everything after the PREVIOUS banner.
        marks = [i for i, l in enumerate(w) if "KidulWM boot (" in l]
        start = marks[-2] if len(marks) >= 2 else 0
        wb = w[start:]
        wl = [l for l in wb if "[trust-witness]" in l]
        raw["witness_lines"] = len(wl)
        trust = [l for l in wl if "TRUST:" in l]
        if not wl:
            say("WARN", "no [trust-witness] lines — the witness did not run "
                        "(was the face launched from the new kidulwm-session?)")
        for l in trust:
            m = re.search(r"TRUST: (\d+) ca-anchor", l)
            n = int(m.group(1)) if m else -1
            raw["ca_anchors"] = n
            say("OK" if n > 0 else "FAIL",
                "loader view: " + l.split("[trust-witness]")[-1].strip())
            if n == 0:
                say("FAIL", "  loader sees ZERO certs → the closure is wrong, not the renderer")
            elif n > 0:
                say("OK", "  loader sees certs → a remaining zero-trust warning is the "
                          "renderer's own GLib/GnuTLS path")
        mods = [l for l in wl if " mod " in l]
        if mods:
            say("INFO", "p11-kit modules seen: {}".format(len(mods)))
            for l in mods[:6]:
                say("INFO", "  " + l.split("[trust-witness]")[-1].strip()[:130])


# -------------------------------------------------------------- 4. net witness
def sec_net():
    n = read("knetd.log")
    if n is None:
        say("FAIL", "no knetd.log — the network witness did not write")
        return
    blk = newest_marker_block(n, re.compile(r"knetd v\d.* up|boot t0"))
    ev = {}
    for l in blk:
        m = re.match(r"^(\d+)\s+knetd(?:/dhcp)?:?\s*(.*)$", l)
        if not m:
            continue
        ms, body = int(m.group(1)), m.group(2)
        if "dhcp start" in body:
            ev.setdefault("dhcp_start", ms)
        elif "ACK <-" in body:
            ev.setdefault("ack", ms)
        elif "dhcp bound" in body:
            ev.setdefault("bound", ms)
    bound = first(blk, r"dhcp bound")
    raw["dhcp"] = ev
    say("OK" if bound else "FAIL",
        "phase split readable (boot-relative ms): {}".format(
            bound.strip() if bound else "NO BIND LINE"))
    if ev.get("bound"):
        say("INFO", "DHCP start {} → bound {} = {:.1f}s{}".format(
            ev.get("dhcp_start", 0), ev["bound"],
            (ev["bound"] - ev.get("dhcp_start", 0)) / 1000.0,
            ", first cycle UN-ACKed and restarted" if "fresh DISCOVER cycle" in "\n".join(blk) else ""))
    restarted = "fresh DISCOVER cycle" in "\n".join(blk)
    sends = count(blk, r"REQUEST ->")
    raw["dhcp_restart"] = restarted
    say("WARN" if restarted else "OK",
        "DHCP: {} REQUEST send(s){}".format(
            sends, " and a SECOND DISCOVER cycle — the first cycle was never ACKed"
            if restarted else ""))
    probes = count(blk, r"probe failed")
    raw["probe_failed"] = probes
    say("WARN" if probes else "OK", "knet-watch probe failures: {}".format(probes))
    leak = count(blk, r"snonce|anonce|[Gg][Tt][Kk]|\bkek\b|m2hex")
    if leak:
        say("ODD", "SECURITY: knetd.log carries {} line(s) of WPA handshake material "
                   "(snonce/anonce/GTK/KEK) in a world-readable log — the key itself is "
                   "not printed, but the derivation inputs are. Docket it.".format(leak))


# ------------------------------------------------------------------ 5. the rest
def sec_rest():
    k = read("kushd.log") or []
    blk = newest_marker_block(k, re.compile(r"bill: \d+ acts"))
    seatd = first(blk, r"seated seatd")
    say("OK" if seatd else "FAIL", seatd or "seatd not seated")
    drm = first(blk, r"drm: claimed \d+ node")
    say("OK" if drm and not drm.strip().startswith("drm: claimed 0") else "WARN", drm or "no drm claim line")

    w = read("kushd-kidulwm.log")
    if w is not None:
        wb = newest_marker_block(w, re.compile(r"KidulWM boot \("))
        libinput = count(wb, r"Failed to add input device")
        say("WARN" if libinput else "OK",
            "libinput device additions refused: {}".format(libinput))

    p = read("kushd-pipewire.log")
    if p is not None:
        pb = boot_window(p, re.compile(r"\[(\d\d):(\d\d):(\d\d)"), BOOT_EPOCH)
        denied = count(pb, r"Permission denied")
        say("WARN" if denied else "OK",
            "helper scripts refused /var/log by permissions: {} line(s)".format(denied))

    pl = read("kushd-kplayd.log")
    if pl is not None:
        pb = newest_block(pl, re.compile(r"\[(\d\d):(\d\d):(\d\d)"))
        say("OK" if pb else "WARN", "kplayd log lines this boot: {}".format(len(pb)))
        for l in pb:
            if "STANDBY" in l or "assertion" in l:
                say("WARN", "  " + l.strip()[:150])


def main():
    as_json = "--json" in sys.argv
    boot = sec_drive()
    if boot is not False and os.path.ismount(ROOT):
        sec_deploy(boot)
        sec_audio()
        sec_trust()
        sec_net()
        sec_rest()

    if as_json:
        print(json.dumps({"facts": raw,
                          "sections": [{"v": v, "t": t} for v, t in out]}, indent=2))
        return

    print("=" * 78)
    print("KSD BOOT REPORT — the drive is the subject; the host boot is the vehicle")
    print("=" * 78)
    width = max([len(v) for v, _ in out] or [4])
    for v, t in out:
        print("[{}] {}".format(v.ljust(width), t))
    bad = [v for v, _ in out if v in ("FAIL", "ODD")]
    print("-" * 78)
    print("verdict: {}".format("BROKEN — see FAIL/ODD above" if bad else "clean"))


if __name__ == "__main__":
    main()

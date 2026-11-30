#!/usr/bin/env python3
"""Regression test for the boot report's audio-gate scoring (docket 72).

The defect: boot_window() only accepted act-log lines inside the first 30 minutes
after boot, so a gated act that (re)started 86 minutes in was reported as "no
[audio-gate] line" — a witness failing a working fix (the 23:33Z boot).

Run: python3 tools/test-boot-report-gate.py
"""

import importlib.util
import os
import re
import sys
import tempfile
import time
from datetime import datetime

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("ksdr", os.path.join(HERE, "ksd-boot-report.py"))
assert spec is not None and spec.loader is not None
ksdr = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ksdr)

TS = re.compile(r"\[(\d\d):(\d\d):(\d\d)\.")

# A boot at 08:07:00 local (AEST, UTC+10) == 22:07:00 UTC the same day.
boot_dt = datetime(2026, 11, 30, 8, 7, 0)
boot_epoch = time.mktime(boot_dt.timetuple())   # local -> matches kboot.log mtime
utc_of_boot = time.gmtime(boot_epoch)
assert (utc_of_boot.tm_hour, utc_of_boot.tm_min) == (22, 7), utc_of_boot

GATE = ("[audio-gate] ksd-wait-core: sock /run/user/1001/pipewire-0 after 50ms, "
        "core answered after 0 probe(s)")

cases = [
    # name, file contents (None = file absent), expected (line_is_none, present, same_boot)
    # Faithful to the 23:33Z boot: this act did not start until 86 min in, so the ONLY
    # gate line in the file sits just above the act's first timestamped line, and above
    # it there is nothing but an earlier boot's lines.
    ("gated act whose only start is 86 min into the boot (the real 23:33Z case)",
     ["[W][20:00:01.000001] previous boot\n",
      "[W][20:00:59.000002] previous boot tail\n",
      GATE + "\n",
      "[W][23:33:27.123456] client started mid-boot\n"],
     (False, True, True)),

    ("gate line is the last line, dated by the line before it",
     ["[W][22:07:02.000001] first\n", GATE + "\n"],
     (False, True, True)),

    ("act never went through the gate at all",
     ["[W][22:07:02.000001] first\n", "[W][22:07:04.000002] second\n"],
     (True, True, False)),

    ("only a gate line from an EARLIER boot (stale, 2 h before this one)",
     ["[audio-gate] ksd-wait-core: sock x after 50ms\n",
      "[W][20:00:01.000001] previous boot\n"],
     (False, True, False)),

    ("no log at all",
     None,
     (True, False, False)),
]

fail = 0
for name, contents, want in cases:
    with tempfile.TemporaryDirectory() as d:
        setattr(ksdr, "LOG", d)
        if contents is not None:
            with open(os.path.join(d, "kushd-pipewire-pulse.log"), "w") as fh:
                fh.writelines(contents)
        line, present, same = ksdr.act_gate("kushd-pipewire-pulse.log", TS, boot_epoch)
        got = (line is None, present, same)
        ok = got == want
        fail += 0 if ok else 1
        print(("PASS" if ok else "FAIL"), "|", name)
        if not ok:
            print("      want", want, "got", got)

# The old instrument must have failed case 1 — prove the regression is the reason.
with tempfile.TemporaryDirectory() as d:
    setattr(ksdr, "LOG", d)
    with open(os.path.join(d, "kushd-pipewire-pulse.log"), "w") as fh:
        fh.writelines(cases[0][1])
    old = [l for l in ksdr.boot_window(cases[0][1], TS, boot_epoch, 1800)
           if "[audio-gate]" in l]
    print(("PASS" if not old else "FAIL"),
          "| old 1800 s window still rejects the restart case (so the case is real):",
          len(old), "line(s)")
    fail += 0 if not old else 1

print("\n%d failure(s)" % fail)
sys.exit(1 if fail else 0)

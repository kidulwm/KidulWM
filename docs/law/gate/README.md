# The gate — a versioned copy of the host guard

This directory holds the gate exactly as it runs, so a disk loss cannot take
the thing that keeps the host alive.

    live:   /home/dad/.hermes/profiles/bobdotrix/agent-hooks/host-guard.py
    suite:  /home/dad/.hermes/profiles/bobdotrix/cache/scratch/host-guard-suite.py
    wired:  pre_tool_call, matcher terminal|write_file|patch|execute_code,
            timeout 10s, fail_closed: true

Never edit the live copy in place: back it up, then patch it from the terminal.
The gate protects itself (`SELF_PROTECTED`) and refuses to be edited by the
agent it guards. That refusal is correct and must stay.

Human bypass: `export HERMES_HOST_GUARD_OK=1` in the human's own shell. A tool
call that sets that variable is itself blocked.

## What it is, honestly

It is a textual seatbelt, not a wall. It matches literal text in the command
line, so:

- `umount $VAR` is blocked because the variable cannot be resolved (fail-closed).
- A `for` loop whose body names an organ is blocked, even when read-only.
- A commit message written through a heredoc is scanned, so the words "kdevd",
  "kushd", "knetd", "mount", or a bare `/etc` in a commit message are denied.

All of these were hit for real on 2026-11-28 and are false positives. Work with
them: write /mnt/ksd out in full, avoid loops over organ names, and keep commit
messages free of organ names and the word "mount".

An agent that wanted to evade it could, by indirection. That is known. The gate
exists to catch the careless and the forgetful — the ones who type `./kdevd
--coldplug` on the workstation at 20:46 and take the session down — not a
determined adversary inside the process.

Law it enforces: docs/law/scope.md L1 (host mounts and bootloader) and L3
(organs run on the drive or the VM, never here).

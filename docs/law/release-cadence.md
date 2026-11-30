# LAW — Release Cadence (one cycle per lunation: the new moon ships, the full moon audits)

CUT 2026-11-30, Barticus present. His words:

  "Granny updates the same day each month" ... "one time per month 'say the first of
   every month or another given day' we declare an update worthy 'if needed' if it has
   no beneifits we tell Granny 'your good' no need this month" ... "that gets us away
   from the windows wednesday morning nightmare" ... "a moon phase release is more on
   point for us 'so a new moon needs new code' ... I suggest new moon as full can make
   things a little crazzy" ... "no weekly updates if we can avoid them 'that is the
   beauty of our stack' we own most of it so 'we update when we want' is the dream but
   reality has linux security issues" ... "we should aim to find & build the fixes
   before anyone else sees them 'ONCE we are free to maintain only, after the system is
   complete'"

## 1. One cycle per lunation

A release cycle opens at the NEW MOON and there is exactly one per lunation. New moon,
new code. The house clock (UTC+10) decides the day; the calendar is published twelve
months ahead in ledger/RELEASE-CALENDAR.md and refreshed every December.

Nothing about the moon is decorative: it gives us a cadence nobody can argue with, no
weekday for a vendor to own, and a rhythm slow enough that maintenance stays a
pleasure instead of a treadmill. Patch Tuesday is the anti-pattern this law exists to
avoid.

## 2. The moon is the GO, not the start of the work

The candidate is built and proven BEFORE the moon, so the cycle day carries no
scramble:

  moon - 7    candidate frozen (code cut, image built, booted on the box)
  moon - 3    verification done, notes written, verdict drafted
  moon day    GO. Publish. Devices pick it up. If the moon falls after 18:00 house
              time, publish within 24 hours and record both dates in the ledger.
  moon + 14   the FULL MOON is the audit of the cycle just shipped — post-release
              review, read the logs, ask what this cycle did. Nothing ships on a full
              moon. Defects found here are fixed in the NEXT cycle unless they are
              security (rule 5), which is exactly the discipline he asked for.

## 3. Every cycle ends in a published verdict. There are two, and silence is neither.

  RELEASE     something changed. Say what, and say what she would NOTICE — not a
              changelog of commits.

  YOUR GOOD   nothing changed that is worth her time. Say it out loud, in those words.

A quiet month is a RESULT, not a failure, and it must be advertised as one: an idle
cycle is the proof that the stack is quiet. "Your good this month" is the most common
message of the year and it is a feature of owning the stack, not an embarrassment. The
worst outcome on the board is a month nobody declared.

## 4. No unscheduled releases

There is no weekly channel, no hotfix habit, and no "we pushed a thing". We own most
of the stack, so "we update when we want" is not marketing, it is the product promise.
Outside the security exception there is no other reason to ship between moons.

## 5. The security exception (the only route out of cadence)

Trigger: an exploitable vulnerability in code we actually ship.

  - Ship the fix as an URGENT cycle, any day, out of phase. Target: image built and
    verified within 72 hours of the upstream fix existing.
  - Tell her the SAME DAY it ships, in one sentence, with ONE named path to take it —
    one button or one command, never a decision tree, never a settings page.
  - Record it in the ledger beside the moon cycles so the year reads true.
  - If the advisory is in code we do not ship (a browser engine we do not carry, a
    distro package manager we do not run, an init we do not use), the answer is
    "nothing for us" and it still gets a line in the ledger. Our surface is a kernel
    and our own stack; most of the world's CVE churn is not ours to patch, and saying
    so plainly is part of the promise.

A dead kernel series counts as security (kernel-track.md rule 2). So does an unpatched
fix we can prove is reachable.

## 6. Stay ahead of the advisories (the duty that makes the cadence safe)

The monthly cadence only stays honest if we are AHEAD, otherwise the security
exception quietly becomes the weekly churn this law forbids. Therefore:

  - Read the QUEUES, not the headlines: the stable queue and the stable release
    candidates, where a fix appears days before its advisory does.
  - Fold fixes into the frozen candidate the day they land upstream, so the monthly
    image usually already contains them by the time anyone announces them. The target
    state is that most advisories are answered with "already shipped last moon".
  - This is the maintain-only phase's standing duty: find it, build it, verify it,
    ship it in cadence — before anyone else sees it.

## 7. The box listens, Granny decides nothing

The device checks the channel on the cycle day and applies a release in one action.
A YOUR GOOD cycle produces at most a quiet line, never a dialog. Nothing in either
path may ask her to choose a kernel, a version, or a day — the moon already chose.

## 8. One variable per boot (inherited)

Every image that goes to a device is one deliberate change with a verdict and a
rollback image behind it (kernel-track.md rule 3). A cycle with two unrelated changes
is two cycles, and the second one waits for the next moon.

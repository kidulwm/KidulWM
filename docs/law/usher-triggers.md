# LAW — THE USHER'S TRIGGERS (one verb, two authorities)

LOCKED 2026-11-29, Barticus present ("i think you just nailed the whole thing",
then "yes fire away all looks good to me", GSI). Sits beside kboot.md (the
fork), the bill grammar in /etc/kushd/bill.kush, and seat-table.md (which is a
DIFFERENT seat — read §0 first).

## §0 Vocabulary — two seats, never blurred

  ACT-SEAT   this file. The usher starting an act. The verb kushd already speaks:
             `cue <name>`. Nothing else may start an act.
  TABLE-SEAT seat-table.md. The SCREEN + SOUND pipe and its single holder. A movie.
             Unrelated. Never meant by this file.

  BODY       tier `body`: always-on, respawn on death (kidulwm, pipewire, klipd).
  CUED ACT   tier `cued`: ABSENT -> ACTIVE -> ABSENT. Runs, does its job, exits,
             stays dead. (kmedia, kweather, kassistant, and every future ping.)

## Barticus's ruling, in his words

  "the kusherMan 'seats' on either a timed schedule OR specific set of circumstances
  that trigger it ... one or the other triggers the action ... something that triggers
  the kusherMan to seat it & quit it when finished 'if it comes & goes'? the klipboard
  wont come & go BUT an email ping will come & go in short bursts on a set frequency
  SO it really only needs to do its thing & then kbuggerOff & the kush can do that"

## 1. ONE MECHANISM, TWO AUTHORITIES — LOCKED

Everything that starts an act produces a CUE. There is no second door into the usher.

  CLOCK        -> the usher itself. kushd already keeps monotonic deadlines for
                  respawn backoff (Pending.respawn_at_ms); a scheduled act rides the
                  same timer wheel. No new daemon, no PID-1 reaping conflict, no
                  fourth scheduler-shaped process.
  CIRCUMSTANCE -> the organ that OWNS the circumstance. knetd owns "network usable".
                  ksound owns "audio device appeared". kvaultd owns "vault unlocked".
                  They send a cue; the usher routes it.

  Corollary — locked: THE USHER NEVER POLLS A FACT IT DOES NOT OWN. A polled fact is
  always slightly false, and the owner already knew. kushd must never read resolv.conf
  on a timer to guess whether the network is up.

So `every=` and `after=` are two spellings of the same word: "now".

## 2. COMING AND GOING IS ALREADY SOLVED

A cued act is ABSENT until cued and stays dead after exit. There is nothing to quit:
the act quits itself and the usher does not respawn it. That is the whole of
"do its thing then bugger off" — no new mechanism, no kill path, no timer.

  always needed (klipd, kplayd)     -> body
  wanted for ninety seconds, once  -> cued
  Same bill, different tier. That is the entire distinction.

  Named gap, not this law: there is no `dismiss` verb, so a BODY cannot be stopped on
  cue (kplayd, a wedged kassistant). Mail does not need it. A tidy machine will.

## 3. BILL GRAMMAR — additive, never breaking

  NAME TIER CLASS EXE [ARGS...]
       [every=<dur>] [at=<hh:mm>] [after=<owner:event>]
       [only-while=<owner:fact>] [overlap=skip|queue] [catchup=no|yes] [retry=<n>]

  every=/at=      clock authority (usher's own timer wheel)
  after=          circumstance authority (a named cue, routed)
  AT MOST ONE TRIGGER PER LINE. A line carrying both `every=` and `after=` is REFUSED,
  like an unknown class. "One or the other", as ruled — a line with two triggers has
  no single answer to "why did this run?".
  only-while=     a guard fact an owner publishes. False at fire time = the cue is
                  DROPPED, never queued. (Mail example: only-while=knetd:usable.)
  absent trigger  = the line behaves exactly as today: cued acts wait for a human or
                  face cue. Nothing about the current bill changes.

## 4. THE POLICIES THAT BITE — LOCKED

1. OVERLAP: skip is the default. A tick that arrives while the previous run is still
   alive is dropped. `queue` is opt-in and only for acts that can prove idempotence.
   This is the rule that stops a ninety-second mail ping from stacking into four
   hundred processes on a slow server.
2. CATCH-UP: no is the default. A missed tick (asleep, powered off, crashed) is never
   replayed. A stale mail check has negative value and a burst of six on wake is a
   confession that the scheduler guessed.
3. RETRY: one retry after 60s, then wait for the next tick. NEVER a respawn loop. An
   outbound client in a respawn loop is a self-inflicted DDoS against someone else's
   server — the failure mode is theirs to absorb, so it must never be ours to cause.
4. ONE LOG LINE PER RUN: name, trigger (clock | after:<token>), start, exit, ms.
5. A cued act exiting is NORMAL, not a failure. Only a nonzero exit is news.

## 5. MAIL — the one thing the class table cannot say yet

Barticus: "a users mail can only be opened by the user that owns it."

Today, class is one-dimensional:

  user        non-root, follows the SEAT (public before sign-in, flips after)
  owner       non-root, FIXED owner uid, never follows the seat
  restricted  non-root + hardened (no_new_privs); the bill already reserves it —
              "the browser — and email when it lands — the two untrusted surfaces"

Mail needs BOTH the owner's identity AND restricted walls. Neither class alone is
correct: `user` lets the guest seat read the owner's mail; `owner` runs it unhardened.

  RULING NEEDED: add a class `owner-restricted` (fixed owner uid + restricted walls),
  or split walls into a second axis. Recommendation: a new class, not an axis — one
  column keeps the bill readable and the class table is already where walls live.

## 6. CREDENTIALS — a decision, not a detail

A mail check needs the owner's credentials. kvaultd is FOUNDATION and COLD.

  (a) vault unlocks at owner sign-in and stays warm for the session; the mail act asks
      it once per run. House shape: one credential authority.
  (b) the mail credential lives in the owner's 0700 store; the vault stays untouched.
      Quieter, but duplicates a store.

  RULING NEEDED before the mail act is written. (a) for one authority; (b) if the
  vault must never be warm while the TV is idle.

## 7. NON-GOALS — frozen so nobody re-litigates

  - No crontab syntax: no five-field spec, no "*/5", no DST arithmetic. A duration
    and an optional time-of-day are the whole vocabulary.
  - No sub-minute timers. The shortest useful period on this machine is a minute;
    anything faster is a loop wearing a schedule's clothes.
  - No standalone kron daemon while the usher can carry it. A scheduler with one
    customer is a hobby. Revisit only when timing outgrows the usher: many acts,
    per-act windows, run history.
  - kboot never learns about 07:00. PID 1 is a foundation and a reaper, not a
    timetable.

## 8. First customers (in order)

  1. klipd            body, already placed by the clipboard law; now safe at any boot
                      order because it retries its seat (commit 5b375e9).
  2. mail ping        cued + owner-restricted, every=<freq>, only-while=knetd:usable,
                      overlap=skip, catchup=no, retry=1. Needs §5 and §6 ruled first.
  3. kweather         cued, every=<freq>, after=knetd:usable — the first real proof
                      that a circumstance cue works end to end.

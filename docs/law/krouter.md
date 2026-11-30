# DOCTRINE (draft, not yet frozen) — the krouter: BOSS OF THE LAN, and the first handshake as the product

Captured 2026-11-30 23:30 AEST from Barticus, verbatim:

  "we will be making krouter soon enough & that will be 'The boss of the LAN' & using rendezvous
   or however we choose to securely connect locally & this will all be a big part of it 'things
   will change/be added' but its all SYN-ACK-SYNACK to us & getting that as sweet as we can given
   the HW restraints will be top priority"

Status: DOCTRINE CAPTURED, NOT LOCKED. It EXTENDS `power-states.md` §"The krouter" (LOCKED
2026-10-05) and does not re-open anything locked there: client stance never grows server code
(the no-overtime pin), the guest network is a cell (`cells.md`), v1 ships only the WAN edge, the
TV never takes the mesh edge. What is NEW here is the boss role, the local secure-connect
(rendezvous) requirement, and handshake latency as a first-class acceptance metric.
Router-stance CODE does not start before this file is frozen — house rule: spec first.

## 1. The boss of the LAN — what the krouter owns

The krouter is not a convenience box at the ISP boundary. It is the box the whole
passwordless/granny-proof system leans on, so it holds authority, not just plumbing:

  the lease   the krouter is the ONLY thing that may say what an address is. The TV is a DHCP
              CLIENT forever; `dhcp.zig` is a DISCOVER/OFFER/REQUEST/ACK machine leasing for its
              own interface. Nothing on a KSD box hands out IPs.
  the roster  who is on the LAN, by IDENTITY, not by MAC (crypto.md / identity.md). MAC spoofing
              is a client privacy feature, never an access-control mechanism.
  the door    the v1 LAN firewall + the guest pen (a CELL, seated by the usher, roster role
              `guest`, QoS owner-over-guest).
  the edge    WAN edge to the ISP now; the KWEB mesh edge later, only on machines that need it.
  the name    the LAN's resolver. "Leaves the house" is a routing question and a name question
              at the same time, and the boss answers both or the box feels dead.
  the witness every phase of every handshake it answers is logged in ms, on ONE clock.

CARDINAL SIN — SILENCE. 21 of 21 instrumented boots prove a CPE will ARP-probe our offered
address, receive our answer, forward WAN traffic to us, and still never ACK the first exchange;
the lease only lands on cycle 2. The boss must never do that to its own children. An unanswered
first request is OUR bug even when it is the ISP's behaviour, because a machine that waits in
silence is indistinguishable from a machine that is broken.

## 2. Local secure connect — the rendezvous (word recorded, mechanism NOT frozen)

Barticus's own hedge — "rendezvous or however we choose to securely connect locally" — is
deliberate, so this section records the REQUIREMENT, not a mechanism:

  two machines on the LAN (or on the KWEB) find each other by identity, verify by the key
  (dom0: the kidulKey is the only key), and open a channel with no CA, no password, no cloud
  and no user decision.

Candidates, in the order the existing law already leans:

  1  KWEB / Reticulum identity routing over BATMAN-adv — the mesh edge (power-states.md,
     identity.md). Identity-addressed + encrypted; BATMAN moves the frames, KWEB decides who
     talks. Only on machines that join the mesh; never the TV unless the kweb becomes the
     only web.
  2  mDNS / DNS-SD for DISCOVERY ONLY, with identity proved by key. A name is a hint, never a
     credential — this is the same rule as the network beacon.
  3  the krouter as the LAN's rendezvous point. It already sees every machine, so it is the
     natural place to INTRODUCE two of them.

THE HARD RULE for any of the three: the rendezvous may INTRODUCE, never IMPERSONATE. The key
does the verifying; the krouter holds no session key and can read nothing it introduced. A
rendezvous that can MITM the pair is disqualified, whatever it costs us in convenience.

OWED BEFORE ANY CODE: a name (working word: `rdv`) and a one-page spec — discovery, offer,
verify, channel, teardown — plus what happens when the rendezvous is DOWN (the LAN must still
work peer-to-peer; do not make the boss a single point of failure for a file transfer).

## 3. SYN → SYN-ACK-SYNACK — the first handshake IS the product

Every granny-proof promise we make ("no password", "no target graph", "it just works") is a
promise about the FIRST handshake of a session. A box that shows a desktop in 2 s and cannot
resolve a name for 15 s is a box that feels broken; and a beacon that reports "connected" at
association makes the wait feel like a lie. Docket 74 stands: the dot reads `lease bound` and
the lease epoch, never the link, never the offer hook.

Measured surfaces (boot 21, 2026-11-30 23:17:41, one monotonic clock, boot-relative ms):

  scan + assoc + 4-way      3.31 + 2.07 = 5.38 s   (the 4-way is a CONSTANT: 2.07-2.09 every boot)
  DHCP cycle 1 (REQUEST)    8.00 s window burned, 0 BOOTP frames, no ACK (21 of 21 boots)
  DHCP cycle 2              0.22 s  -> lease bound at 15.30 s
  lease -> name             resolv.conf written immediately after bind (+14.9 s wall)
  browser: submit           +33 s (history write), first subresource +36 s, ~3.2 MB by +44 s
  boot -> desktop           2.11 s LOGGED; firmware + loader are unlogged (~8 s wall, measured by hand)

Rules that follow, and they bind the krouter exactly as they bind the TV:

  1  ONE CLOCK. Any organ logging a boot stamps CLOCK_MONOTONIC ms (knetd, kushd's [NNNN],
     kernel.log) so phases subtract. Wall clock is for humans; ms is for evidence.
  2  A WITNESS PER PHASE, and an EMPTY witness is a FAILED INSTRUMENT, not a pass. A probe that
     shells out to a binary the image lacks (no ping/ip/curl on KSD) reports a false negative.
  3  A DEADLINE IS ONLY ABSOLUTE IF THE LOOP CAN SEE IT. Boot 21: the deadline was armed at
     13467 ms and noticed at 15087 ms — 1.62 s late — because the loop blocked in recv() with
     SO_RCVTIMEO equal to the whole window. Small slices (100-200 ms) or poll() with the
     remainder; never a per-recv timeout doing a deadline's job.
  4  NO LADDER MYTHS. The 8 s window is the price of asking, not a regression. Never restore the
     4-rung ladder to "fix" it, never answer a silence with more silence.
  5  THE BEACON READS THE LEASE. Association is not connection; the offer hook is not a lease.
     "Up early is not bound."
  6  NEVER LOG THE MATERIAL. m2 snonce/anonce, m3 KEK, unwrapped GTK: log a fingerprint, not the
     derivation inputs. (Owed: docket 76. The 0600 mode is done; the material is not.)
  7  A NON-DHCP FRAME DOES NOT EAT THE ATTEMPT. Already true (`pkts < 256`); the ARP probe, IPv6
     mcast and the WAN knock all share the window with the ACK we are waiting for.
  8  THE BOSS ANSWERS FIRST. Router stance is the same table inverted: our DHCP server, RA, ARP
     and rendezvous answers must land in single-digit ms, because the entire granny story rides
     on the first exchange being honest AND fast.

## 4. Hardware restraints are part of the law, not an excuse

The constrained side is the TV: one radio whose `scan()` returns on the first dump (so a
dual-band SSID lands on 2.4 GHz — band-steer stays dormant until scan() accumulates), no NTP
(the RTC is the only clock source; the kernel sets it at +863 ms), no /dev/fd (bash process
substitution dies silently), no ping/ip/curl/wget on the image, no udev (modules only via kmodd
or built in with =y).

Therefore: budget every millisecond we can NAME; prefer one daemon's own witness over an
external tool; assume no tool exists until you have seen it on the image; and write every
witness so that it can print WHY it is empty rather than printing a zero.

The 5 s goal is reachable and it is ONE phase: with a working first cycle,
bound = assoc 3.3 + 4-way 2.07 + DHCP 0.2 ≈ 5.6 s. Reaching 5.0 needs the 4-way down to ~0.5 s —
which is the next structural question after the first-cycle fork is settled.

## 5. What this document deliberately does NOT decide

  - whether the krouter is a sibling of the TV or a purpose-built mini PC (machine-classes.md);
  - whether the rendezvous runs on the krouter or peer-to-peer;
  - anything about the KWEB mesh edge being v1 (it is not: placeholder only);
  - any code shape for router stance. This file is the gate before that code, not the code.

Captured by bobdotrix on his word. Freeze it, correct it, or cut it — but the handshake budget
in §3 is now the number we hold ourselves to, on the TV and on the boss of the LAN alike.

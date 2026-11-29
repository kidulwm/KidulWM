# LAW — input trust (the seat admits devices by proof, not presence) (LOCKED 2026-10-03, Barticus present)

A TV has no keyboard. The keyboard is a crypto-connected remote — a whole
other device that must act like a keyboard once it is authorized. This law
names how the seat trusts an input device, and it does so without ever
unsealing the vault.

## The correction that makes it work: seeds live on the devices, not the vault

The vault (cold-storage.md) holds secrets that REST. The remotes and mobiles
hold seeds that PROVE. These are different things, and blurring them was the
mistake this law fixes:

  vault   = data at rest, cued, decrypt-on-read, cold. Needed for the E2E
            substrate (crypto.md), NOT for admitting a keyboard.
  seed    = the private identity on the remote itself. It proves "I am the
            real remote" at connect time, and it needs nothing unsealed.

Because authorization rides on the remote's own seed — not on the vault — the
remote is a valid input even in a degraded boot where the vault is cold and
kidulwm is dark. That is what makes it the fallback getty's hand (below).

## Authorization is a GATE below the seat, not a daemon

The crypto to the remote is not "part of seatd" — it is BELOW seatd, as a
check in the input-enumeration path. Three clean layers:

  TRANSPORT   the remote enumerates as HID (USB, or the wireless dongle).
              Dumb. Scancodes only. No trust at this layer.

  AUTH GATE    the thin shim between "device enumerated" and "seatd admits it."
              When a new input device arrives carrying the remote's credential,
              the gate challenges it against the burned-in public key. Pass →
              admitted as a TRUSTED keyboard. Fail → rejected, or admitted
              UNTRUSTED (no keybinds that can hurt). This is the usher checking
              the ticket before the px sits.

  MAPPING      once authorized, the buttons translate (keycombo.map, below).

Less-running law: the gate is a decision point in the device path, not a
resident process. It extends the security-bob USB guard (which already
whitelists Yubico/FIDO) — recognize the remote, challenge it, admit it.

## Pair once over the wire, burn it in (from kidul-remote, now LOCKED)

The carry key on the remote IS its identity. Pairing happens once, at setup:
plug the remote into the TV box over USB, run the key exchange, burn the pair
in. After that, wireless HID only — no NFC, no always-on auth radio. The wire
is the trust anchor; the crypto proof travels with the remote on every connect
(challenge/response against the burned-in public key). No crypto in the boot
order, ever (crypto.md).

## Pairing attests, not just authenticates (LOCKED 2026-11-17, Barticus present)

Pairing proves IDENTITY — the remote holds the on-die key (clone-resistant).
It has not proved INTEGRITY: a remote reflashed with trojan firmware that
still holds the copied key passes the challenge and is trusted as a kidulKey
carrier. So pairing attests TWO things, both structural, never diligence:

  AUTHENTICATION  challenge/response against the burned pubkey — "does it
                  hold the key" (firmware #2, already proven).
  ATTESTATION     the device measures its own firmware, signs the hash with
                  the on-die key, the host verifies it against the ROOT-signed
                  manifest. "Is it the genuine device running the firmware we
                  signed." NEW.

The device runs a secure boot chain (immutable ROM -> signed firmware only) so
tampered firmware cannot boot; the pairing-time attestation makes the verdict
VISIBLE (wall before door, WYSIWYS): "remote verified — genuine" /
"unrecognized device — do not trust as a kidulKey carrier." Remote AND
keyboard — every device that carries a kidulKey tier or handles the key
exchange — one ruling, two surfaces.

Honest limits: attestation proves genuine + signed firmware, NOT "never opened
by a state lab" (decapping/microprobing is the SE050's tamper-responsive job,
closed in production). The bench dongle (signature-less bootloader) cannot do
real measured boot — attestation lands on the SE050 silicon, not the nRF52840.

Blast radius stays bounded by the tier design: the remote carries the PERSONAL
tier, never the ROOT (crypto.md); approval is per-surface (kid.md). Attestation
closes the firmware-tamper path that would let a trojan remote silently sign
or exfiltrate the seed — the last open sec opening.

## Base keys are standard; the chord layer is a pre-settings FILE

up/down/left/right/enter/esc are already standard HID keyboard usage codes. If
the remote's firmware reports those standard codes, getty, fzf, and every
existing input consumer understand the remote with ZERO custom code. The only
thing that needs defining is the chord layer — "this direction means X while
held" — and that is a declarative file, not code:

  /etc/kushd/keycombo.map   (pre-settings, read by getty AND machine)

Same shape as the bill (the usher reads both). BASE keys fall through on
standard usage codes; the CHORD map is the only bespoke part.

## The remote is the floor input for the fallback getty

The fallback getty (silent-boot slice) has an input device because the remote
is authorized at the seat and independent of everything that can break. The
up/down/left/right/enter chord drives the diagnostic; the TV needs no physical
keyboard. The remote is the mouth's hand.

## What this closes in kidul-remote (three open questions, now answered)

  HID single-vs-composite   base keys are standard usage codes (one HID
                            keyboard interface; no descriptor swap needed).
  carry-key protocol        pair once over the wire, burn in, challenge on
                            connect (above).
  seat trust                admit by proof at a gate below seatd, not presence.

## The admission ladder — four tiers (LOCKED 2026-11-10, Barticus present)

Admission is PER-DEVICE, decided at enumeration time — not a single global
verdict. A device lands in exactly one tier:

  TIER 0  INTERNAL (the box) — detected by KERNEL-STANDARD signals, no list of
          ours. bustype (libinput_device_get_id_bustype, linux/input.h) on a
          native bus (I8042/HOST/PCI/INTEL_ISHTP/I2C/SPI), OR a USB device whose
          sysfs removable=fixed (soldered internal — internal webcam/touchscreen).
          Covers the AT keyboard, touchpad, lid/power/sleep buttons, the iGPU,
          and the whole HDA audio stack (headphone jack, speakers, HDMI/DP audio).
          Auto-admitted, TRUSTED, no proof. These never ask; they ARE the box.

  TIER 1  KNOWN EXTERNAL (identity) — USB/BT whose VID:PID(+serial) is in the
          burned allowlist (Planck 03A8:A4F9, kidulKey 2fe3, the remote).
          Admitted as a USABLE keyboard/pointer. Identity is spoofable, so this
          tier grants USABLE, not harmful.

  TIER 2  PROVEN (crypto) — challenge/response against the burned pubkey
          (kidulKey Ed25519). The ONLY tier that grants TRUSTED: harmful binds
          live (spawn/close/reset/browser). Only the remote earns it.

  TIER 3  UNKNOWN — everything else. Benign class (keyboard/pointer) = admitted
          UNTRUSTED (types, navigates, no harmful binds). Dangerous class
          (mass-storage, smartcard, network adapter) = REJECTED (the USB
          guard's block list).

The discriminator is TOPOLOGY + IDENTITY + PROOF — never arrival order. "The
first keyboard plugged in" is not a trust signal (a rubber ducky that arrives
first would win). Default is not deny (a dead keyboard is a dead TV); default
is UNTRUSTED, with the three escalations above. The same ladder is the ONE
admission doctrine for input, storage (the USB guard), and later network and
audio — one pattern, not five bespoke rules.

## Status

Principle LOCKED 2026-10-03; ADMISSION LADDER LOCKED 2026-11-10. The MECHANISM
(open here since October) is now RESOLVED: the gate is a path-based libinput
backend in our own wlroots build — each device is classified into a tier AT
enumeration, before it is admitted to the seat (no resident daemon; a decision
point in the device path, per the less-running law). The old single-line
verdict (/run/kushd/input-trust: TRUSTED/UNTRUSTED/ABSENT) is superseded by
per-device tier assignment at admission time. Patch spec:
docs/design/input-path.draft.md.

AMENDED 2026-11-13 (Barticus present): HOUSE TRUSTED EXTERNAL exception. The
Planck (03A8:A4F9) — Barticus's daily driver ("I use it for everything") — is
escalated to TIER 0 INTERNAL trust by house decree, so it fires harmful binds
(spawn/close/reset/browser) exactly like the box's own keyboard. Deliberate,
named, single-device exception; a NEW external still clears the ladder. The
discriminator (topology + identity + proof, never arrival order) is unchanged —
this is a decree about ONE known identity, not a new admission path. Implemented
as a hardcoded VID:PID check in ksd_classify_device (events.c), before the
allowlist lookup.

## Bluetooth / BLE (kbt) — feeds the ladder, does not replace it (PROPOSED 2026-11-29, NOT LOCKED)

Barticus: "what could a dodgy keyboard actually do? … what are we worried about —
keylogging from one user to the next? … what is the diamond standard for BLE?"

WHAT A DODGY KEYBOARD CAN DO ON KSD, exactly. A Bluetooth keyboard lands TIER 3
UNTRUSTED by construction today: BUS_BLUETOOTH is not an internal bustype and
VID:PID is spoofable, so ksd_classify_device falls to the last return, and
keyboard.zig admits harmful binds only for tier 0 or tier 2. So it can TYPE into
the focused surface, and nothing else:
  - cannot spawn (no terminal, no browser), cannot close, cannot wm_reset,
  - cannot escalate — the drive has no sudo, no su, no pkexec, no doas, no sudoers
    file, and /etc/shadow holds no password hashes at all; stronger still, the drive
    has ZERO setuid binaries (find -perm -4000 over usr, bin, sbin returns nothing), so
    even mount/umount/newgrp are inert to a seat uid,
  - cannot read another seat's files — uid separation holds; kidul 1000, public
    1001, and the opaque 1002 seat are separate homes,
  - CAN type into a surface that is ALREADY OPEN — see the residual hole below.

WHAT WE ARE ACTUALLY WORRIED ABOUT, in order:
  1. INJECTION into an open privileged context. The ladder guards the door, not the
     room: a tier-3 device typing into an existing ktty is arbitrary code as the
     seat uid. This is the real hole, and it is not BLE-specific.
  2. DEVICE-SIDE KEYLOGGING. Unfixable in software, by construction: a device that
     receives every keystroke is a keylogger. No host code can tell a genuine
     keystroke from a crafted one. Therefore: no password is ever typed on KSD
     (true today), identity and signing go through kidulKey physically and never
     through the keyboard, and NOBODY BUILDS KEYSTROKE-INTEGRITY OR "TRUST SCORE"
     FEATURES. They are theatre.
  3. PAIRING-TIME MITM. Just Works has no man-in-the-middle protection. This one is
     actually solvable, and is what the standard below is for.
  4. CROSS-SEAT EXPOSURE. A shared house keyboard sees both seats. Answer is
     transparency and seat-scoped bonds, not prevention.

THE DIAMOND STANDARD EXISTS — copy the spec, not bluez. References: Bluetooth Core
Vol 3 Part H (Security Manager) for the pairing/level semantics, HOGP 1.0 for
HID-over-GATT, NIST SP 800-121r2 for policy. The commercial reference posture is
Logi Bolt, which states Security Mode 1 Level 4 (LE Secure Connections,
authenticated, ECDH P-256, AES-CCM) and — the part most stacks get wrong — REJECTS
UNENCRYPTED HID AT THE PROTOCOL LEVEL. Legacy Logitech Unifying is the counter-
example: CVE-2016-10761 keystroke injection, CVE-2019-13052/13053 documented by NVD
as an INCOMPLETE fix that will not be patched without breaking compatibility.
What nothing upstream has, and is therefore ours: seats, a per-capability HID
allowlist, and this ladder. bluez has one global trust list where "trusted" grants
full input authority, no seats, no capability gate, and a default agent that takes
Just Works for keyboards.

THE FOUR FACTS A BT LINK CARRIES THAT A BUS NUMBER CANNOT (kbt must feed these in):
  LINK SECURITY LEVEL  every link reports its own level (SM §10.2.1): 1 none,
                       2 unauthenticated-encrypted (Just Works), 3 authenticated-
                       encrypted (passkey / numeric comparison), 4 LE SC authenticated.
                       Reports are admitted ONLY at >= 2, never on an unencrypted link.
  BOND                 a bond is a stored key (classic link key; LE LTK+IRK+CSRK). No
                       bond = no link outside a pairing window — enforced by the
                       controller's accept-list + advertising filter policy, not by
                       refusing reports after connecting.
  DESCRIPTOR HASH      the HID report map is hashed at first pair and re-checked on every
                       reconnect; a device that changes its descriptor after bonding is
                       dropped and its bond marked suspect.
  CAPABILITY           top-level collections are allowlisted: keyboard 0x01/0x06, pointer
                       0x01/0x02, consumer 0x0C/0x01. Vendor-defined pages (0xFF00+) are
                       refused unless the identity is burned in.

TIER MAPPING (the only new policy proposed):
  Just Works bond (level 2)        -> TIER 3, as today. Types; no harmful binds; the
                                      pairing UI must SAY "unauthenticated — could not prove
                                      it is genuine".
  authenticated bond (level 3/4)   -> TIER 1 USABLE at best. Never TIER 0.
  crypto-proven (kidulKey, remote) -> TIER 2, unchanged. BLE never grants TIER 2 by itself:
                                      a bond proves a shared secret, not a computed signature
                                      over content.
  no bond                          -> not admitted; invisible outside a pairing window.

ONE SURFACE ONLY. kbt speaks HCI control plus exactly one HID transport (HIDP socket for
classic, ATT on service 0x1812 for BLE). No SDP server, no RFCOMM, no OBEX, no PAN, no GATT
server, no second profile — the device never gets another surface to try. Pairing is a human
act: a window opened from the UI, one device, closed on first success or timeout, and a bond
revoke is a first-class action that wipes keys.

IMPLEMENTATION TRAP — THE DAEMON CHOOSES ITS OWN BUSTYPE. The BLE path creates a /dev/uhid
device, and `struct uhid_create2_req.bus` is set by US. Set it to BUS_BLUETOOTH (0x05) and
nothing else. Writing BUS_PCI / BUS_I2C / BUS_I8042 there would present the remote as an
INTERNAL device and mint TIER 0 — self-escalation to harmful binds, straight past the ladder.
The classifier's whole first rung is "trust the bustype, because only the kernel sets it" —
kbt is the one component that must not lie about it. Same rule for any future virtual input
device (uhid, vhci, a test harness): a synthetic device declares its real transport bus, never
a native one.

THE RESIDUAL HOLE THE LADDER DOES NOT CLOSE (open design question, NOT decided here): tier 3
can type into a surface that is already open, and an open terminal is a loaded gun. Should the
compositor carry the EVENT PROVENANCE TIER to the surface, so ktty and any privileged context
can refuse tier-3 keystrokes? That belongs in docs/design/ first; it is not law yet.

AND THE DONGLE (Barticus's "no code is good code" path): a 2.4GHz receiver enumerates on
BUS_USB, so it is TIER 3 — which is precisely why a MouseJack-style injection is survivable on
KSD: the attacker's keystrokes inherit the dongle's tier-3 authority and cannot spawn a
terminal. So the ladder is what makes a bad dongle a survivable mistake instead of a break.
Still: Bolt, never Unifying.

## THE PICKLE: spawn IS the WM, so usability cannot wait for proof (PROPOSED 2026-11-29, NOT LOCKED)

Barticus: "every keyboard actually needs to be able to spawn apps — it's the whole point of a
WM." Correct, and the ladder as written does not create that problem. Separate three claims
that were tangled in one sentence:

  A. KSD IS NEVER UNUSABLE. TIER 0 (the box's own AT keyboard, trackpad, lid/power) and TIER 2
     (the proven remote / kidulKey) hold full harmful-bind authority from boot. The pickle only
     exists in the STRANGER'S-KEYBOARD case — an external board that nobody has approved yet.
     The product should make that case rare, and fixable in one act. It is not a reason to give
     every arrival full authority.

  B. WHAT IS ACTUALLY WRONG WITH SPAWN FROM AN UNPROVEN DEVICE IS NOT SPAWN — IT IS SILENCE.
     Spawning is not harm. Spawning while NOBODY IS WATCHING is harm: it is unattended
     authority, which is exactly what an attacker wants (keystrokes with no human in the loop).
     So the gate should move from WHO MAY SPAWN to WHEN MAY SPAWN: a harmful bind from a
     non-trusted device needs HUMAN PRESENCE, proven through a channel the attacker cannot
     synthesize. Presence is the missing factor, not permission.

  C. APPROVAL IS PRESENCE, NOT PROOF. This is the load-bearing correction, and the one that
     keeps the ladder from collapsing: "Granny pressed OK" proves a human was in the room. It
     does NOT prove the device is genuine — a spoofed VID:PID and a reflashed board pass
     approval just as easily as an honest one. Approving therefore may raise AUTHORITY FOR THE
     SESSION; it may never grant TIER 2. Proof stays a cryptographic act (challenge/response,
     attestation.md). If approval ever equals trust, the only thing we will have built is a
     prompt an attacker trains the user to dismiss.

## ONE HUMAN ACT, TWO PROOFS — the pairing standard (and the provisioning fallback)

SUPERSEDED AS THE PRIMARY PATH by KEY-TAP APPROVAL below, same day: the key tap does this job
better and costs nothing. Kept because it IS the standard — passkey entry is exactly what the
one-time provisioning fallback does when no key is present.

Barticus's instinct ("the keyboard has to be connected by the user… a user presses a key to
approve") is the diamond standard's root of trust, and it can carry BOTH jobs in one motion:

  1. The TV shows six digits.
  2. The person types those six digits ON THE NEW KEYBOARD.
  3. That is passkey entry — LE Secure Connections with MITM protection (Security Mode 1,
     Level 3/4). The digits must be committed before each side's public key is known, so a
     remote attacker cannot complete the exchange; and only someone physically holding that
     device can type them.

One act. It authenticates the link AND is the human's approval. No dialog, no jargon, no mouse,
nothing for Granny to interpret. That is the answer to "a user presses a key to approve" — make
the press carry a number and it stops being a yes/no box. (The house answer turned out to be
stronger still, below: make the press carry your KEY, and it stops being an approval at all.)

## WHAT GETS WHICH AUTHORITY

  OUR OWN KEYBOARDS  bond burned at provisioning (like the remote's carry key) + firmware
                     attestation (attestation.md) → TIER 2 BY PROOF at every connect, zero
                     prompts, harmful binds live. The sales claim becomes factual, not
                     brand-warm: "the only keyboard that proves itself to the seat, so the only
                     one that never asks." It is also revocable per device (identity, not
                     warranty), which is a product feature: a rolled/returned board can be
                     struck from the seat, and kid/locked modes can REQUIRE a proven board.
  APPROVED THIRD-PARTY  full binds FOR THE SESSION: while it stays connected, and re-approval
                     (same six digits) after disconnect, reboot, or a seat change. Link
                     security is re-checked on every connect, so a device that later drops to
                     Just Works is demoted, not grandfathered. The window where an approved-
                     but-rogue board runs is then one session with a human awake — which is the
                     most any design can honestly promise.
  UNKNOWN            TIER 3 as today: types, no harmful binds, plus a plainly-worded one-step
                     escalation on screen ("this keyboard hasn't been approved — type these
                     six numbers to approve it"). Usability preserved; gate not dropped.
  NO BOND            no link at all. This is the strongest single control and it is the one
                     Barticus named from the UX side: an unpaired device cannot send a single
                     keystroke, so "no random keystrokes from the neighbours" is structural,
                     not a filter.

## WHAT THE GUARANTEE MUST NOT BECOME

Do not sell "trust our brand" — that is the vendor-trust model this house rejects, and Unifying
is the proof that a brand can be wrong for a decade. Sell "it proves itself". The moment the
house guarantee is a sticker instead of a signature, kbt has a back door with our logo on it.

## GRANNY, HONESTLY

Her real exposure is not a rogue keyboard: it is the browser, the network, and being talked into
things. Keyboard security should therefore be INVISIBLE and one-act (above), never a decision she
must understand — every security dialog is a training session for a future phish. The controls
that actually protect her are elsewhere and already exist: no passwords on the drive to steal,
kidulKey physical for anything that signs, and knetd's egress policy limiting what a typed URL
can reach. The keyboard tier's job is narrow and real: make sure the box is never driven by a
device she did not hold, and never ask her a question she cannot answer.

## KEY-TAP APPROVAL — restrict everyone except the user (LOCKED 2026-11-29, Barticus present: YES to a & b)

Barticus: "we LOVE security BUT we DO NOT restrict or control the user — we aim to restrict
EVERYONE except the user… Granny is really not going to pair her keyboard every session."

THE DOCTRINE, which the rest of this section derives from: FRICTION LANDS ON ARRIVALS, NEVER ON
THE AUTHENTICATED HUMAN. Every device, every process, every stranger pays. The person who
proved themselves with a key pays nothing extra. A security step the user must learn is a
security step the user will opt out of — and a user who opts out is worse off than one who was
never offered the feature.

THE CEREMONY: THERE IS EXACTLY ONE, AND IT ALREADY EXISTS. Opening an account is a key tap
(identity.md — the car-key rule; one token, many keys; session keys transient and discarded on
close). That tap is ALSO the keyboard approval. No second ceremony, and no six digits in normal
use.

WHY THE TAP BEATS THE DIGITS:
  - digits prove "someone is holding this board"; the key proves WHO is holding it — identity,
    not presence. Strictly stronger.
  - it costs nothing: the tap already happens to open the account.
  - it is accessible: nothing to read off a screen, no number typed under time pressure.
  - six digits are DEMOTED to a provisioning fallback — a one-time, no-key-present path for
    enrolling a third-party board. Never for a house board, never per session.

WHAT THE TAP BLESSES — scoped (board, seat, session), never any one alone:
  - A board whose identity is PROVEN (ours: factory bond + attestation) is admitted BY PROOF
    and needs NO approval at all — boot, public session, any seat, zero acts. This is the
    product promise delivered literally: only our keyboard never asks.
  - The tap re-affirms the proven board as belonging to that seat's session, and grants SESSION
    authority to a third-party board for as long as the link holds (identity.md's session keys
    are the right analogy: transient, discarded on close).
  - A board that arrives MID-SESSION is TIER 3 until a deliberate act. Never silently blessed.
  - A board present at unlock whose identity is NOT proven is NOT blessed by someone else's tap:
    it is NAMED on the unlock line ("keyboard present, not approved") and stays tier 3.
    BLANKET "APPROVE WHATEVER IS CONNECTED" IS FORBIDDEN — it is the single hole that turns
    Granny's tap into an attacker's free pass. The tap vouches for the person; it must not
    vouch for a board that has proven nothing.
  - An attestation FAILURE outranks any tap: a board claiming to be ours but failing the
    manifest check is tier 3 and is announced, whoever taps.

THE GRANNY PATH (no new concept is introduced — that is the whole point):
  turn the TV on → the house board is already admitted by proof → tap the key to open her
  account → the board present at the tap is the board she is using → harmful binds live.
  She never pairs, never reads a number, never answers a question. The PUBLIC session is the
  same minus the account: house board by proof, no account open, so no path to any user's data.

INPUT RECOVERY ROOT: the box's own internal keyboard (TIER 0, internal bustype) is always
present and always trusted, so INPUT authority is never lost and never depends on a wireless
board or on a key. This is input recovery ONLY. It opens no account and never can: account
recovery is key-only and has no path at all — see docs/law/key-only.md. Do not let these two
sentences ever be merged again; the first is about a keyboard, the second is about data.

POSSESSION IS TAPPED, NEVER TYPED. The key's presence must be a physical tap or button on the
token itself — never a PIN typed on a keyboard. A PIN entered on a board that has not proved
itself is a PIN handed to that board, and the second factor gets captured by the very device it
is meant to outrank. If a PIN must be entered at all, it is entered only on the box's own TIER 0
keyboard.

BOARD AUTHORITY IS NOT DATA AUTHORITY — the split that makes the whole model coherent: the house
board may drive the TV without any human act, because a keyboard only moves focus and launches
apps. It can never read a user's account, because the account is gated by the key, not by the
input tier. The keyboard can drive the TV; only the key can open the account.

WITNESS: every session open logs the key used and the admitted board set ("session open by key
X — boards: house(proven), unknown(not approved)"). Granny never sees it; we always can.

FORBIDDEN, so nobody re-adds them later: approval dialogs; any security question a user must
understand in order to proceed; silent blessing of an unproven board; per-session pairing for a
proven board; and any design where the user pays a cost that an arrival should have paid.

THE PRODUCT LINE, stated exactly: our keyboard needs no approval at all; any other keyboard
needs yours.

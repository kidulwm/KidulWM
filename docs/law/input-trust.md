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

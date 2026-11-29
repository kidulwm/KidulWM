# LAW — kidulKey (the signing root / trust anchor) — the key family

LOCKED 2026-10-31, Barticus present (GSI). v2 — three key tiers + the dual-
computer keyboard + the personal shell.
Resolves crypto.md's trust-ledger open problems (2) WYSIWYS, (3) deniability
vs non-repudiation, (4) revocation propagation. MECHANISM = docket #53; this
file is the rulings the firmware and the device build must obey.

## Three keys, one family (the model)

kidulKey is not one dongle — it is a KEY FAMILY in three tiers. This resolves
the standing tension between "the key stays cold, never on a box" (crypto.md)
and "the key slots into the router/TV" — they are different keys.

  ROOT      cold, on the keyring, human-present ceremonies only. Signs the
            roster and mints the subordinate keys. Never resident, never on a
            box, never dials out. The one thing that is NOT disposable.
  SYSTEM    resident, slots into its HOME device — router, TV, server,
            gamingPC. Proves "this box is a muster member" and does that box's
            daily signing. A subordinate: strike it from the roster, mint
            another. One key per box.
  PERSONAL  the fingerprint key, built INTO the keyboard/remote. Proves "this
            is Granny." Gates the banking / personal-touch taps. Human-bound,
            travels with the person.

This is identity.md's device-bound / human-bound split, one level up, with the
root above both. The root signs the WHO; the box keys prove the BOX; the
personal key proves the PERSON. Three tiers, never blurred.

## The owner / master key + space-allocation hierarchy (OPEN — ponder, not locked)

Pondered 2026-11-01 (Barticus), NOT yet locked. Extends the three tiers with a
per-machine OWNER authority and a space/quota grant path. The think, before the
freeze.

  ROOT      (unchanged) the global trust anchor: mints all keys, signs the
            roster. The "master key" Barticus names is ONE OF the two ROOT keys
            — the 1-of-2 (two-key rule), held by the boss.
  OWNER     the "boss of the machine": the key that OVERRIDES all others on its
            home box. Grants drive space to users (Dad's yay/nay when a kid
            asks for more space). Its override is scoped to the machine, not
            the roster.
  SYSTEM    (unchanged) the box proves itself; daily signing.
  PERSONAL  (unchanged) the person.
  FRIENDLY  a kidul user with their own drive/key/remote. Needs NO approval to
            be present — nothing from them persists (ephemeral). Needs OWNER
            approval to be ALLOCATED drive space. Presence is free; footprint
            is the owner's call.

The hierarchy answer so far: presence is free, footprint (space) is gated by
the owner's key, and the owner's key overrides all others on its machine. The
open question is the grant record's shape — a signed quota per friendly, minted
by the owner (the PERSONAL-tier "policy record" pattern, extended to a space
quota) — to ponder before freezing.

## What the kidulKey SIGNS — by tier

  ROOT        the roster / kpax ({ attested-key -> role }), and each
              subordinate's public key (device identity, SSH host+client keys,
              OMEMO identity keys, the IMA/fs-verity keyring). The keystone:
              every "admit by proof" resolves to the ONE signed roster.
  SYSTEM      the box's own daily material: its sessions, its device keys, its
              cold-storage volume wrap, its signed golden-image (kboot.md —
              the only thing that mutates kboot is a root-signed image). Cold
              volume keys are wrapped by the root, cued on the rare open.
  PERSONAL    a POLICY RECORD on the personal-touch taps (banking, a grant),
              NOT a signing commitment — low stakes, live-revocable. The
              finger is the consent gesture; nothing personal-touch signs
              without it.

## The two-key rule (root redundancy) + the safety rule

The ROOT is two SEPARATE keypairs — key #1 and key #2 — never one key copied.
A copy is the private key hitting a box, which loses the point. Register BOTH
public halves in the muster. Lose key #1: strike its public half (one-line
removal) and register a fresh key. No private-key backup, ever — recovery is
register-new + strike-lost, never restore-a-copy.

SAFETY RULE (Barticus, locked; AMENDED 2026-11-29 by "drop any passwd access"): we are
the guinea pigs, so a bench escape hatch exists until BOTH keys are present AND
confirmed — but it is a COMPILE-TIME FLAG, off in every release build, LOUD and named on
screen while active, and DELETED when the pilot ends. It is a bench exception, never a
product feature: a backdoor that survives by everyone remembering to disable it is not
locked.

## The entry ladder — the levels (LOCKED 2026-11-11, Barticus present)

One ladder for every box. The PUBLIC user is the floor (the appliance boots
straight to a shared face — no key, no password, nothing personal on it). The
PERSONAL layer is key-gated, and how it opens is a LEVEL, not a binary toggle.
Encourage the safest, never force it: the machine hints, the rating shows
where you are, and Granny sees only a colour (granny-silence-law), never a
number or a nag.

  THE FLOOR — PUBLIC USER (nopasswd)
       Boot straight to the shared/public face: a TV anyone in the house can
       watch. No key, no password, no personal layer mounted. This is the
       appliance — not "level zero insecurity": the personal layer lives on a
       SEPARATE, key-gated partition (partitions.md), so the public face holds
       nothing to leak. Granny watching TV is not "unauthenticated" — she is
       simply not in the personal layer.

       open (zero authentication) exists ONLY here, at the public boot-landing.
       The personal layer has no open rung and no password rung: its ladder
       begins at ONE KEY. Zero authentication is for the shared TV face, never
       for the key-gated layer. (On a personal rung "nopasswd" means key +
       FINGERPRINT — authentication with no typed secret. The two senses are
       distinct; see the AMENDMENT note below.)

  THE LEVELS (low -> high) — AMENDED 2026-11-29 (Barticus: "drop any passwd access")
       NO RUNG BELOW TWO KEYS, and no password rung at all — deliberately and
       permanently: no fallback, no lifeline, no downgrade path (key-only.md).

       0 keys             GONE. Nothing left to open. Not a level.
       1 key              EMERGENCY, NOT A RUNG. The account still opens — the person
                          holding the surviving key is never punished for an accident —
                          and it SCREAMS: one accident from gone, and the only exit is a
                          spare enrolled with that key. Never shipped, never accepted as
                          normal, never allowed to look calm.
       2 keys             THE FLOOR — 100%. We ship every box here, with TWO kidulKeys in
                          the box; the spare is included, never an upsell. A child's
                          account sits here too, the parent holding the second key.
       3 keys             110% — beyond the floor (belt-and-braces).

  WE PROMOTE THE TWO-KEY RULE AS THE THING THAT MATTERS (Barticus 2026-11-29): if it hits
       the fan and you were on one key, that is fatal. We do not soften it and we do not fix
       it with a password — we educate it: on the box, at enrolment, and in the shop.

  THE RULE THAT MAKES IT HONEST
       There is no shared secret anywhere in the personal layer, because a shared
       secret is the one thing a human can be talked out of. "nopasswd" ALWAYS
       means key + FINGERPRINT; a bare key (possession only) is not a level — it is
       the identity.md warning (key + laptop in the same bag). This is the hill the
       house stands on (Barticus): the safest thing we can do for Granny and the
       kids is to leave her nothing to type and nothing to remember.

  ENCOURAGE, NEVER FORCE
       A fresh box starts at ONE KEY and is HINTED up one rung at a time —
       never blocked, never nagged. The rating is presented
       subtly at login (colour for Granny, % for the geek). Manufacture-set
       TVs ship at the FLOOR (two keys in the box); Granny never sees below it, because
       nothing leaves the factory below it and no shipped account can start there.

The PIN below is the mechanics that make the ladder hold:

AMENDMENT 2026-11-29 (Barticus: "drop any passwd access") — the PIN is retired from every
account path. What the mechanics become:

  NO TOGGLE      passwdless is not earned, it is the only mode. The machine opens on
                 key + finger from the first key. There is nothing to engage or
                 disengage, so the WYSIWYS toggle retires with it.
  NO REVIVAL     a lost key does NOT auto-detect as "lost" — it detects as STRUCK.
                 Strike it (one line) -> the roster drops to one -> the account is on
                 the EDGE: key-only, still working, with no fallback and no password to
                 revive. Enrol a spare -> back to the bar. The old "drops below two ->
                 passwdless auto-disengages -> the PIN revives" path is DELETED — it
                 was exactly the downgrade to a shared secret this ruling kills.
  PIN SCOPE      the token's own PIN, where the hardware has one, protects the TOKEN
                 (something you know guarding something you have). It never opens an
                 account, is never a login, and is never typed on a board that has not
                 proven itself (input-trust.md). Its home is the box's TIER 0 keyboard.
  VAULT          RULED 2026-11-29 (Barticus: "drop the vault's passwd access"). The vault
                 opens on the token alone: the volume key is unwrapped by key material
                 released by a finger, held in RAM, zeroized on close. Nothing typed is ever
                 part of the chain — no passphrase mode, no Argon2id-over-a-passphrase, and no
                 way for anyone (us included) to re-add one. A password that can open the vault
                 is a password that can be phished, and it would make the public claim false.
                 THE PROVIDER CONTRACT (spec before code): the box asks its key agent for 32
                 bytes over a seat-local socket; the agent releases them only while a finger is
                 on the token; no agent, no open — FAIL CLOSED with a plain message, never a
                 downgrade prompt.
                 LANDED 2026-11-29 (kvaultd 667d471): the password path is GONE from the program,
                 not switched off — no argon2, no derive, no kdf params, no build flag; a release
                 binary carries zero argon2 symbols (measured). A v1 password vault is still
                 RECOGNISED and refused by name, and that is all the program can do with one.
                 Nothing needed migrating: the old password creator was measured to abort in
                 argon2 (double free) and no v1 vault existed on the host or on the drive.
                 THE CLAIM IS TRUE — "no password anywhere" can be said out loud.

The SPARE KEY is the two-key rule's escape hatch, made mechanical: it lies dormant in
another building while the first key holds the door, and it wakes when you reach for it.
Nothing else wakes. There is no PIN behind the door.

## The personal shell — keyboard, remote, HD (Barticus's lock)

The keyboard and remote are dual-computer devices, and together with the key
they form the PERSONAL SHELL — the constant you carry to any screen.

  input half     a lean, always-on radio (ESP32-C6 / nRF52840 class). Lowest
                 power possible: scancodes ride BLE, a direct device->host
                 link attested at pairing. Input NEVER rides WiFi — a keypress
                 is ~100 bytes; BLE is the correct transport, not a waste.
  fast half      a second computer underneath the keyboard, hardware-switched
                 OFF by default. Only powers on when you throw the switch: a
                 full WiFi6/7 radio + an M.2 drive + encryption. APPLICATION-
                 class SoC (RISC-V/ARM), not Pico-class.
  the HD         just an encrypted NETWORKED DRIVE — nothing more special than
                 the NAS. Unlockable by Granny's kidulKey, encrypted at rest,
                 rides the encrypted mesh only when switched on. It is NOT the
                 vault and NOT the identity; the identity lives in the secure
                 element (the fingerprint), separate from the drive.

The keyboard and remote run fine with the fast half OFF — they are simply an
approved input device. Throw the switch and they become a networked drive too.
USB-C docks them for max throughput; WiFi for the no-wire case.

THE SCREEN IS DISPOSABLE. Bring the keyboard + remote + key to home, work, or
a hotel TV, and any screen becomes your system — same identity, same data, a
different window. That is the kweb pitch, and it is what makes the key family
the whole point: the kidulKey is the thing that makes any screen yours.

## The package — remote, mobile, HD (LOCKED 2026-11-17, Barticus present)

The personal shell is a TRAVEL KIT of three same-sized pieces that LOCK
TOGETHER: the remote, the kweb mobile communicator (a no-SIM phone), and the
HD — one chamfered-corner fidget-spinner body on all three, plus a keyboard
where needed. That is the whole kit: no powerbank, no laptop. Each piece
carries its own SE050 (the production secure element): remote = PERSONAL tier,
communicator = its comms identity, HD = its wrap, key = ROOT/PERSONAL. The
package IS the security boundary — one form factor, one secure element per
piece, the shell that makes any screen yours and stays safe wherever it is
used.

## The kidulKey is the GATE — it opens nothing on a dirty host (Barticus 2026-11-16)

The key's boot role is OFFLINE verification (the IMA keyring + the signed golden
image). It is also the GATE: before releasing the user's cryptography (partition
key / LUKS decrypt), it verifies the host is CLEAN — the code hash + the active
log config, attested against the KidulWorks root. Clean -> open. Dirty -> NO:
"not safe here, don't use this system", the user's data stays sealed. The seal
(a visual checkmark) is fakeable; the code is not; the key only trusts the proof
in code. See attestation.md.

## Where the keys and salts reside (Granny stays safest)

  private keys   born on-die in each secure element (root / box / personal),
                 never extractable, never in a file, never in RAM outside their
                 own silicon. Private halves live NOWHERE but silicon.
  public keys    the roster (kpax) — signed by the root, cached per box, source
                 of truth on the krouter. Public = published, no secret.
  salts          NOT secret. They defeat precomputation, not knowledge. They
                 live with the vault entry they protect (cold). The secret in a
                 password-derived key is the password + master key — not salt.
                 [AMENDED 2026-11-29: no typed passphrase may key any account path
                 (key-only.md). RULED — see the VAULT clause in "the entry ladder": the volume
                 key derives from token-released material, never from typing. kvaultd's
                 password path is bench-only legacy until re-keyed.]
  session keys   RAM only, transient (~500 bytes), zeroized on close. The
                 O(time) rule: never grows, never persists.

A stolen box or disk yields only ciphertext + public keys + salts — worthless
without the silicon. Every private key lives in silicon it never leaves; every
secret at rest is wrapped by a key that lives in silicon.

## Clone-resistance (the honest limit — hardware fact)

Software clone (copy bytes off the wire or host): IMPOSSIBLE by design — the
private key is born on-die and never exported; no command emits it, and flash
at rest holds only ciphertext (device-unique-encrypted) plus the public half.

Physical clone (open the chip and extract): the nRF52840's CC310 RAISES the bar
to a chip-level lab attack (decapping, glitching, microprobing) but does NOT
close it. True non-extractability is the SE050's job (tamper-responsive silicon
that destroys the key on probe) — production. So: prototype = clone-proof short
of a lab; production = clone-proof, full stop.

Design backstop: a clone is worthless while its public half is not in the
roster. Strike a compromised key (one line) and the clone dies everywhere at
once.

## Attestation at pairing — firmware integrity, not just identity (LOCKED 2026-11-17, Barticus present)

Clone-resistance (above) proves the KEY is real. It does not prove the FIRMWARE
is ours: a remote reflashed with trojan firmware that still holds the copied key
passes the challenge and is trusted as a kidulKey carrier. Pairing therefore
attests TWO things, both structural (input-trust.md §pairing, LOCKED 2026-11-17):

  AUTHENTICATION  challenge/response against the burned pubkey — "does it hold
                  the key" (firmware #2, already proven).
  ATTESTATION     the device measures its own firmware, signs the hash with the
                  on-die key, the host verifies it against the ROOT-signed
                  manifest. "Is it the genuine device running the firmware we
                  signed." NEW.

The device runs a secure boot chain (immutable ROM -> signed firmware only) so
tampered firmware cannot boot; the pairing-time attestation makes the verdict
VISIBLE (wall before door): "remote verified — genuine" / "unrecognized device
— do not trust as a kidulKey carrier." Remote AND keyboard, one ruling, two
surfaces.

Honest limit: attestation proves genuine + signed firmware, NOT "never opened
by a state lab" — that is the SE050's tamper-responsive silicon (clone-
resistance, above), closed in production. The bench dongle (signature-less
bootloader) cannot do real measured boot; attestation lands on the SE050
silicon, not the nRF52840.

## WYSIWYS — what does the key approve (revised)

  PERSONAL  the trusted SCREEN shows the transaction (a popup: "approve
            $142.00 to ACME?"), and the FINGERPRINT is the consent. What-you-
            see is what-you-sign, with the human bound by something-you-are.
            No on-key display needed for the personal key.
  ROOT      stays ceremony-only: human-present, no always-on auto-sign, no
            display requirement on the prototype. It signs rarely (pairing,
            roster re-sign, golden image) and each signature is deliberate.
  RESIDUAL  a compromised host that also wins a finger/button press during a
            ceremony is the unclosed hole on the prototype hardware. Accepted
            for the prototype's scope (ceremonies + low-stakes taps), never
            extended to high-stakes unattended signing.

## The ceremony — pair for life, then tidy up

  PAIR      plug the device into the host over the WIRE once (input-trust.md,
            locked: "pair once over the wire, burn it in"). Full verification
            at the wire means nothing else is even visible — admit by proof,
            never presence. After that, wireless, paired for life.
  TIDY-UP   a named end-of-session ritual: pull the key / hit the tidy-up
            button -> unmount the attached drives, zeroize host RAM, nothing
            hung over. Extends cold-storage's wipe-on-close and the
            clipboard's purge-now into one act. We NAG for it — a graceful
            pull, never a yank.

## Deniability vs non-repudiation (unchanged)

Root signs the WHO (identity = non-repudiable, and must be); the ratchet signs
the WHAT (session content = deniable). The root never touches the ratchet's
ephemeral material. Certifying an OMEMO identity key does not break message
deniability — that lives in the ephemeral DH session keys the root never sees.

## Revocation propagation (unchanged)

Strike-from-muster is instant locally. The krouter is the single source of
truth; every association re-verifies the signed roster — refresh-on-associate
closes the window at connection time. No CRL daemon, no gossip. Residual
window = bounded by the next association, accepted.

## What the kidulKey is NOT

  - Not a seed (never derives). Not a password (possession + finger, nothing
    recited). Not a daemon / never resident / never dials out.
  - Not in the boot order (no crypto in the boot graph; its boot role is
    OFFLINE verification — the IMA keyring + the signed golden image).
  - Not the ratchet. Not a second authority (the KID is the ONE admission
    authority — no doorman). The KID = the kID (kidul identification — kid.md:
    deny-by-default, one key, one roster, file-by-file).
  - The HD is not the vault; the keyboard is not the root.

## North star — the open-source kidulKey (Barticus, klip grant Q.B)

The kidulKey is OPEN-SOURCE hardware: kids build their own, Granny and
businesses buy an official one. Hardware money, FREE-to-hack in metal. The
same key family is the prototype for the future SYSTEM key.

## Build order (docket #53)

  1. This freeze — key family + what-it-signs + WYSIWYS + ceremony, BEFORE
     firmware.
  2. NCS/Zephyr toolchain (none present, multi-GB).
  3. Firmware #1: USB HID presence + tap (no signing) — the seam.
  4. Firmware #2: Ed25519 device-proof (unforgeable) — the truth.
  5. Wire kushd/seat to admit devices by that proof (input-trust).

## Open (build-time, not blocking)

  - The keyboard/remote DEVICE build (dual-computer, ESP32 + app-SoC + M.2) —
    that design lives in input-trust.md / kidul-remote, not this key law.
  - On-key display for the ROOT (optional; ceremony-only covers the prototype).
  - Post-quantum key agreement (ledger #5) — horizon, not action.
  - The muster binding for klipd (local app_id registry first — klipboard Q.D).

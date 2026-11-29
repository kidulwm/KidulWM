# LAW — key-only accounts (LOCKED 2026-11-29, Barticus present)

THE RULE. An account is opened by possession of a key and by nothing else. No recovery phrase, no
email reset, no security question, no support override, no escrow, no "we can get it back if you
prove it was yours". If every key is lost, destroyed or stolen, that account's data is gone. Not
"difficult to recover" — gone. We say it out loud before enrollment, and we never build the thing
that would make it a lie.

THE BOX IS NEVER KEYED. The public face needs no key and never will. A TV is a TV first: no key,
no account, and no key required to watch. Accounts are keyed; the machine is not. Nothing about a
lost, failed or stolen key can brick the box or strand a household in front of a dead screen.

WHY THIS IS THE PRODUCT AND NOT THE FLAW (Barticus). The price of sovereignty is responsibility.
Anyone offering to hold a copy for you is holding your data — Google turns data into currency
because it holds it. We hold nothing. The corollary is a fact no cloud vendor can state: there is
no backdoor for us to be compelled to open, no server of ours to breach, no reset flow to phish.
"We cannot recover your data" is not a limitation. It is the guarantee.

TWO KEYS IS THE FLOOR; ONE KEY IS AN EMERGENCY (Barticus 2026-11-29). We do not count keys, we
count VERIFIED SPARES, and the floor is one spare — two keys. Every box ships at the floor with TWO
kidulKeys in it; the spare is included, never an upsell. A child's account ships at the floor as
well, the parent holding the second key: a responsible parent can then strike a lost key, and
neither they nor we can restore anything. The health line reads spares, never totals — "1 spare
verified" is the floor, "0 spares" is the emergency.

A single key is NOT a level. It is an emergency you are passing through: the account still opens —
the person holding the surviving key is not punished for an accident — and it says so loudly,
because if it hits the fan on one key that is fatal. The only exit is a spare enrolled with the
surviving key. We do not soften that; we educate it. Zero keys is gone.

ENROLLMENT IS A CLOSED LOOP. A new key is enrolled by tapping an ALREADY-VERIFIED key. We do not
sell access, we do not enroll remotely, and there is no mechanism by which we can add a key to
someone's account. A lost key is struck from the roster (roster-format.md) by a surviving key. A
replacement kidulKey can be bought at any time, but it is inert until a surviving key enrolls it.

PURCHASE CONFERS NOTHING. Buying a kidulKey delivers a blank, sealed token. The order record
grants zero access to zero data. Ownership is established only by the customer's own keys — never
by a receipt, an account with us, or a serial number we could be asked for.

NO SUPPORT SURFACE MAY EVER CONTRADICT THIS. Any tool, script, escrow, hidden recovery path or
"customer service can unlock it" makes the promise a lie and the marketing fraud. This is an
invariant, not a policy: if a feature would let us restore an account, it does not ship. Support
can help someone ENROLL a new key with a surviving one. Support cannot help anyone who has none,
and must say so without softening it.

## OPERATIONAL CONSEQUENCES (PROPOSED 2026-11-29, not yet locked)

  SPARE SEPARATION. Two keys in the same house are one key: fire, flood and burglary remove both.
    Onboarding states it plainly — a spare that lives in the same drawer is not a spare. This is
    the first thing Bitcoin taught the world the hard way; we teach it on day one instead.

  VERIFICATION HAS A TIMESTAMP. A spare verified once is not verified forever; it can be lost,
    damaged or quietly die. Each key carries "last proven <date>", refreshed whenever it is
    tapped, and the health line shows it. "Verified" is a property, not an event. A spare nobody
    has touched in two years is closer to a hope than a backup, and the machine should say so
    before the day it matters.

  THE ACKNOWLEDGMENT IS AN ACT, NOT A CHECKBOX. Enrollment requires a deliberate confirmation of
    one plain sentence: "No keys, no data. If you lose every key, this is gone." Not fine print,
    not a scroll-to-accept — a tap.

  THE LAST KEY MAY STILL ENROLL. With one key left, enrolling a spare must work: that is the
    rescue path. It is logged loudly as "living on the edge" until a spare proves itself, because
    the account is one accident from gone for as long as that is true.

## HOW THIS SITS WITH THE KEY LAWS ALREADY LOCKED

kidulkey.md holds the MECHANISM; this file holds the PROMISE and the COUNT. Already locked there
and unchanged by this file: the root is TWO separate keypairs, never one key copied; the public
halves live in the muster; losing a key is register-new + strike-lost, never restore-a-copy; and
the finger on the token is the consent gesture. That is the same two-key rule this file counts:
a spare is the second keypair, and "1 key = 0 keys" is that rule stated as a rating.

The presentation follows kidulkey.md's entry ladder and granny-silence-law: the spare state is a
LEVEL shown as a COLOUR to Granny and a percentage in the detail view — never a number in her
face, never a nag. Manufacture-set TVs ship already at the bar (two keys + fingerprint), so a
shipped box never starts a household on the edge.

## THE PASSWORD RUNG IS GONE — RULED 2026-11-29 (Barticus: "drop any passwd access")

The tree was behind the decision; it is aligned now. kidulkey.md carries the surgical amendment:
the passwd and key&passwd rungs are struck from the personal layer, the "roster drops below two ->
the PIN revives" downgrade path is DELETED, "passwdless is earned" becomes "passwdless is the only
mode", and a fresh box starts at one key rather than at a password floor. The personal ladder is
now exactly: 1 key = the edge (0 spares), 2 keys = the bar (100%), 3 keys = 110%. Nothing below.

Two things survive and must never be confused with the password we killed:
  - the TOKEN's own PIN, where the hardware has one, which protects the key and never opens an
    account (it is not a login; it is not typed on an unproven board);
  - an OPEN TECHNICAL ITEM flagged in kidulkey.md: if any vault entry's at-rest key derives from a
    typed passphrase, a password still exists in the chain and our public claim would be false.
    The vault key must derive from the token. Not claimed in public until that is true.

The two contradictions named below are kept for the record, resolved as marked:

Naming them rather than quietly leaving a contradiction in the tree:

  1. [RESOLVED 2026-11-29 — struck] kidulkey.md, THE LEVELS: "key & passwd — ONE key + password. The password is the lockout
     lifeline here (lose the key -> REVIVE below)." Under key-only that rung is an ACCOUNT
     BACKDOOR: a typed shared secret that opens the account without a key, which is the exact
     recovery path this file abolishes, and identity.md's bar forbids shared secrets outright.
     PROPOSED: strike the password rungs (passwd, key & passwd) from the PERSONAL layer. The
     personal floor becomes 1 key + fingerprint = living on the edge; the password survives only
     as a pre-key/bench state and as the PUBLIC face's nopasswd landing, which holds nothing.
     The ladder's top rungs (2 keys = 100%, 3 keys = 110%) are untouched.

  2. [RESOLVED 2026-11-29 — compile-time flag] kidulkey.md, SAFETY RULE: "we are the guinea
     pigs. Hold a PASSWORD backup as the escape hatch until BOTH keys are present AND confirmed." Correct for the bench and fatal if it
     ships: it is a working backdoor with a friendly name. PROPOSED: it becomes a COMPILE-TIME
     FLAG that no release build can enable, it is LOUD and named on screen while active, and
     there is a docket to delete it entirely when the guinea-pig phase ends. A locked law that
     survives only by everyone remembering to disable it is not locked.

## HOW A KEY IS BORN — two blank sealed keys, initiated one at a time (RULED 2026-11-29)

Barticus: "we verify none of them, we security-seal the keys, and they are not connected to the TV
in any way until the user initiates them, one by one — that way they will know how to add another
when and if one is lost. No attestation, just two fresh kidulKeys the user gets for free."

  TWO, FREE, IN THE BOX. Two blank kidulKeys ship with every TV. Not an upsell, not
    pre-provisioned: nothing is written to them before the user holds them.
  SEALED, AND INERT. Each arrives security-sealed and blank. A token with no keys on it is worth
    nothing to whoever steals the parcel or the drawer — unenrolled, it is a plastic pebble. This
    is a property worth saying out loud: our keys are worthless to thieves.
  USER-INITIATED, ONE AT A TIME. A key connects to the box only by the person enrolling it, and
    each initiation is its own act. The teaching is the doing: whoever enrols the spare has
    already practised the recovery they will need the day one is lost.
  NO ATTESTATION, NO FACTORY BOND — for keys. The private halves are born on-die in the user's own
    token; we never hold key material. The promise made mechanical: there is nothing of theirs for
    us to hold, because the key never existed before they had it.
  THE BOOTSTRAP CHAIN, written down because a reader will ask how we know a key is genuine:
      key #1 is trusted by the CEREMONY — a human, at the box, unwrapping a sealed blank token and
        creating the account with it. There is no prior key to vouch for it; presence and the seal
        are the evidence, and they are sufficient because an account does not exist yet to be
        impersonated into.
      every later key is trusted by A TAP FROM A VERIFIED KEY. That is the entire chain, and for
        this purpose it is stronger than attestation: a clone cannot enrol, because a clone cannot
        produce the tap.
  KEYS ARE NOT KEYBOARDS. Attestation governs INPUT devices (a cloned keyboard is a real risk,
    input-trust.md). A blank token is a different object with a different threat, and this section
    governs keys only. Do not import the keyboard argument here.

  THE ORDER OF THE CEREMONY — SPARE FIRST (Barticus 2026-11-29). Setup asks for the SPARE before
  it asks for anything else: unwrap key #1, enrol it, and the box sends them away — "put this one
  somewhere that is not this room, then come back for your daily key." Only then does it open key
  #2. A household that enrols the daily key first never gets round to moving the spare, and that
  is not a moral failing to scold — it is a design input. Spare first means the separation has
  already happened before the account is finished, and the person has practised the recovery they
  will need the day the daily key goes missing.

  SETUP ENDS AT TWO. The ceremony does not complete at one key: the floor is two, and the flow
  enforces it by ORDER rather than by a nag. The only way past is a defective spare, which
  completes the account in the loud EMERGENCY state with an order-a-replacement prompt — a dead
  token must never lock a customer out of their own box. A child's account gets the same order,
  with the adult's key leaving with the adult.

  WHEN A KEY FAILS AT INITIATION (RULED 2026-11-29, mechanism corrected). The screen says only
  "that key isn't responding" — never that anything is the user's fault, and never a demand that
  they prove it — and it offers a replacement. What it does NOT do is phone home by itself: a
  silent uplink about a customer's hardware is the exact practice this house exists to oppose,
  one packet capture ends the argument, and it would need an address we keep, which is an account
  wearing a hat. Instead: ONE TAP on the offer, then a one-time code the user redeems in the shop
  (or, with no network at all, the same code written down and typed later). The address lives in
  the order that fulfils it — not in the box, not in anything of ours.
  ABUSE: a blank token is inert, so farming extras buys plastic — but plastic has a price, so a
  claim carries the dead token's serial if it answers at all, and one serial replaces once. A
  token too dead to report a serial ships without argument: that is a rounding error, and the
  alternative is interrogating a customer about a dead key.

## THE POSITION WE PROMOTE (Barticus)

  "Don't trust — verify." The same self-sovereignty Bitcoin gives over money, held over your own
  data: the thing the giants turn into money precisely because they hold it. The price is
  responsibility. Take it or leave it.

  We sell the box to everyone — the public face asks for nothing and works forever. The key-only
  account is the differentiator for the people who want sovereignty over their own data, and it
  will not be softened to win the ones who do not. Copycats can copy the storefront; they cannot
  copy the reasons, and they will not have paid what we paid to learn them. The moment one of
  them adds "recovery for convenience", they have left the category.

  AND WE DO NOT NAME THEM — EVER. House conduct, locked in naming.md ("We do not name them"): no
  comparative claims, no rival described, no mud thrown, even when it is true and provable. We
  write the code, publish the law, and let anyone verify both.

# LAW — cold storage (the vault) (LOCKED 2026-10-02, Barticus present)

Secrets and user data live COLD. The vault is an encrypted FILESYSTEM (the
user's encrypted home), not a resident daemon, not a flat blob.

  what   one per-user encrypted home: LUKS/dm-crypt (per docket #14) or fscrypt
         (per-directory). The volume key is wrapped by the kidulKey (key-mode).
         At rest: ciphertext on disk. A file decrypts only when read — apps
         never know it was encrypted.
  when   cued on demand — unlocked when a secret is needed, wiped on close.
  wipe   zeroize (sodium_memzero) + no-swap (sodium_mlock) + no-dump
         (sodium_madvise MADV_DONTDUMP). Plaintext lifetime is seconds.
  boot   none. No process, no boot presence. Cold storage has no seat.

kvaultd v0.1 is a resident-but-dormant daemon (password-mode) — a systemd-ism,
RETIRED by this law: cold storage is cued, not resident. The cold-unlock cost
(~1s key unwrap) is paid on the rare open, bought back as "nothing resident,
nothing in RAM when closed."

KEY-ONLY (AMENDED 2026-11-29, Barticus: "drop the vault's passwd access"). The volume key is
unwrapped by the kidulKey and by nothing else: key material released by a finger, held in RAM,
zeroized on close. No passphrase mode, no typed secret anywhere in the chain — so
Argon2id-over-a-passphrase is no longer part of the cold path. The cost is the token's own
operation, not the stretching of something a person typed. No token, no open: FAIL CLOSED with a
plain message, never a downgrade prompt. LANDED 2026-11-29 (kvaultd 667d471): the password path is gone from the program — no argon2,
no derive, no build flag — and a v1 vault would be refused by name. No v1 vault exists anywhere
(the old creator aborts in argon2), so there was nothing to migrate. The cold path is the token
or it is nothing (kidulkey.md).

The flat-blob shape (one encrypted file holding everything) is also retired for
bulk data — decrypting a whole home into RAM to read one email is the trap. A
flat blob only fits a TINY secrets store (keys/passwords, KB). For files and
email the shape is an encrypted FILESYSTEM: decrypt-on-read, per page.

## What is cold, what is not

  COLD (the home)       user DATA: emails, documents, photos, keys, secrets,
                        browser data, chat logs — anything private or a secret.
                        Files inside the ONE encrypted home, not separate
                        encrypted files. One volume key for all of it.
  NOT cold (keyed only) user APPS: packages, code, themes, tools. Code is not a
                        secret — encrypting it is wasted cycles. Keyed-access
                        writable subvol, mounts on cast.
  BASE                  the immutable golden image. Not encrypted, read-only,
                        swapped atomically (SYSTEM.md §7.3). Belongs to nobody.

## Who places what

  Linux (kernel)  mount / namespace / btrfs — the physics (theatre.md: KERNEL
                  = the floor).
  init (PID-1)    mounts the base at boot.
  key-cast        the kidulKey cast mounts the user's layers (data vault + app
                  subvol) at the home path. Unplug -> unmount, gone.
  kushd (usher)   seats PROCESSES, not files. Hands a seat the right HOME (the
                  mounted layer); never organises folders.

The fine structure (folders, filenames) is the USER's, done by their own apps
inside the mounted layer. No daemon micro-manages file placement.

## WHICH VAULT — the routing rule (LOCKED 2026-11-29, Barticus present)

Barticus, in his words:

  "ok the browser history should be in the user vault NOT the systems vault"
  "& same for klipboard if it suits"

There is no "system vault" holding user data, and there must never be one. Two
stores exist and they are different in kind:

  THE USER VAULT   the per-user encrypted home (this law, §what). Everything a
                   PERSON generates: browser data, email, documents, photos,
                   chat logs, and app state. Keyed by THAT user's kidulKey. One
                   user's key opens nothing of another's. The guest seat has no
                   vault at all.
  THE MACHINE BLOB kvaultd's tiny flat file (/var/lib/kvault/secrets, 0600
                   root:root, KB not GB). ONLY what must open before any person
                   is present: wifi PSK, wireguard, provisioning keys.

THE RULE, in one line: can the machine boot and reach the network with nobody
signed in? -> machine blob. Does it belong to a person? -> that person's vault.
Never copy personal data into the machine blob "for convenience" — that is how
one root-owned file becomes a privacy trove and one compromised daemon becomes
everyone's browsing history.

  Browser history  -> USER vault (listed COLD above: "browser data"). The
                      encrypted home decrypts on read, so the app never handles
                      crypto and never names a file ".enc".
  Clipboard, live  -> NEITHER. Not a store: RAM, per-owner, dies with the
                      session (klipboard.md amendment §A/§B). At rest is exactly
                      what a clipboard must never become.
  Clipboard history -> USER vault, and only if ever built (opt-in, klipboard.md
                      Q.I). Same ruling as browser history: the person's key.

  Enforced boundary: the user vault is opened by the key-cast at sign-in; the
  machine blob is opened by the trust core at boot. One unlock must never imply
  the other.

## AMENDED 2026-12-03 — THE VAULT IS A BRIG, AND IT IS THE KSD'S PROBLEM

Barticus, the night of the isolation verdict: "the other thing is we put them in brigs when they are
made sO the vault will actually go in there", and, on where I had been looking: "no need to have a
vault on the host when the VM has no access" — followed by "BUT for now it is good practise".

1. THE VAULT IS A BRIG. Isolation is decided at CREATION house-wide: a download nobody asked for is
   brigged the moment the file appears, and the user vault follows the same rule instead of being an
   exception — an encrypted home IS a brig (a boundary, a key, its own contents). So there is no
   separate vault store to invent, and no path where user data is created outside a boundary and
   moved into one later. Same law that killed the browser's mode bar: nothing is re-classified after
   the fact.

2. SCOPE: THE SEAT HOMES ON THE KSD. The host is a development box and the KSD has no access to it
   (one-way boundary), so a host vault defends nothing that matters — the host needs none. Host
   hygiene is still GOOD PRACTICE and stays where it is (the browser's vault was chmodded 0700/0600
   on 2026-12-03), but it is practice, not requirement: do not spend design on it.

3. MEASURED TONIGHT ON THE DRIVE: /home/kidul and /home/public are plain directories on the plain
   ext4 root — no crypttab, no fscrypt policy — and the browser's history.sqlite read straight off
   the mounted partition with sqlite3. The 0600 file and 0700 dir keep one seat out of another on a
   running box; they defend nothing against a hand on the drive.

4. WHAT IS SAFEST LONG-TERM FOR GRANNY'S VAULT (recommendation, in order):
   a. fscrypt, per-user home. Not LUKS-under-the-home, not per-app crypto: kernel-transparent,
      survives power loss without an fsck story, no per-app prompt, and it encrypts FILENAMES too —
      the shape of a home is itself a profile.
   b. Key = the kidulKey (2026-11-29 amendment): her finger unwraps it, nothing typed, fail closed
      with a plain message and no downgrade prompt.
   c. ONE printed recovery key at provisioning, offline, in the box with the machine. A finger is a
      single point of failure; a dead sensor must not also be a dead history. Never a cloud, never a
      second copy on the same drive.
   d. BOUND THE TRAIL. The browser keeps one row per host with no time or count cap at all (History
      .zig collapses duplicates, then never prunes). A vault that grows forever is a leak that
      compounds: cap at ~500 hosts and ~12 months, pruned on open. The decoy corpus (browser landing
      law 0c, ~10 entries) is what keeps it looking alive.
   e. DECOYS ARE NEVER SEEDED FROM REAL DATA. The public vault found on the drive held a copy of real
      visits — that is exactly how a decoy turns into evidence.

5. WHAT NOT TO DO: per-app encryption. It puts a key in an app, a prompt in Granny's face and a
   second schema to keep honest. The vault is a filesystem or it is not a vault.


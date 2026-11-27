# ROAD-BACKUP CLONE — runbook (nvme0n1 -> nvme1n1)

Goal: byte-identical, bootable clone of the running LUKS+btrfs+Limine system onto
the spare 2TB 990 PRO in the free internal M.2 slot, as a theft-recovery drive.

## Facts (captured 2026-10-14, pre-shutdown)

Source /dev/nvme0n1 = Samsung 990 PRO 2TB, size 2000398934016 bytes (3907029168 x 512).
  GPT GUID 90604B7B-8EA5-4D9D-B803-A88A5BAC5509
  p1: sector 4096..8392703 (4.0 GiB) EF00  (ESP, vfat, mounted /boot)
  p2: sector 8392704..3907029095 (1.8 TiB) 8300 root (LUKS)
LUKS p2 = luks-248d082f-47a1-4fa5-a7be-331f70ce0b5b, aes-xts-plain64, argon2id,
  passphrase-only (crypttab password "none" = prompt; no TPM token, no keyfile).
btrfs top-level subvols: @ @home @root @srv @cache @tmp @log (+ .snapshots trees).
439G used / 1.4T free. Boot = Limine 12.9.0. Secure Boot OFF, TPM present but unused.
machine-id file: /boot/5ab97cfcd7aa41b58d7edd7d493be96d (also /etc/machine-id).

## Procedure (after reboot with target installed)

Step 0 — confirm target appears and is the RIGHT drive (MUST be 2TB):
    lsblk -o NAME,SIZE,MODEL,SERIAL /dev/nvme1n1
    sudo blockdev --getsize64 /dev/nvme1n1   # must be == 2000398934016
  If it does not appear: BIOS has the second M.2 slot disabled, or VMD RAID mode
  is not exposing it. Check firmware. Do NOT proceed.

Step 1 — clone (raw dd, whole disk: GPT + ESP + LUKS verbatim, ~30-40 min):
    sudo dd if=/dev/nvme0n1 of=/dev/nvme1n1 bs=4M status=progress conv=fsync
  NOTE: source is LIVE (running root). btrfs is CoW + checksummed + 3 superblock
  copies, so the clone mounts even if a few log/cache files were mid-write at copy
  time. For a THEFT-RECOVERY drive that is acceptable; the OS + repos + config are
  quiescent and copy clean.

Step 2 — structural verify (no passphrase needed):
    sudo sgdisk -p /dev/nvme1n1                 # partition table matches source
    sudo cryptsetup luksDump /dev/nvme1n1p2     # LUKS header intact, same UUID

Step 3 — REMOVE the clone before any reboot. Both drives now carry IDENTICAL
  UUIDs (LUKS, btrfs, GPT, machine-id). With both present, rd.luks.uuid=... matches
  two devices and boot is ambiguous. Power off, pull the clone, stash it. Label it
  physically (source = "LIVE", clone = "ROAD BACKUP 2026-10-14").

## Caveats (be honest with Barticus)

- raw dd of a LIVE root risks a torn filesystem (a few files mid-write at copy
  time). Mitigated by btrfs resilience; NOT byte-perfect. Fine for theft recovery,
  NOT a substitute for snapper/sda1/LaCie backups (which cover file-level restores).
- Cannot deep-verify (mount+scrub) the clone autonomously: that needs his LUKS
  passphrase to open the clone. Structural verify (GPT + luksDump) is what we get.
- same UUID everywhere means the two drives must never be in one machine together
  after the clone. Physical label + "pull it before reboot" is the guard.
- "plug into another Predator" boots clean on the SAME model (initramfs is
  `autodetect` = this machine's drivers). Different model may lack a GPU/NIC driver;
  regenerate a generic initramfs there if needed.
- machine-id is cloned verbatim. Fine for recovery (original is gone). If he ever
  runs clone + original on the SAME network simultaneously, regenerate machine-id.

## Alternative (byte-perfect, if he wants it) — btrfs send/receive

Clean + live-safe, but requires a passphrase I do not have and must not accept in
chat. Path: sgdisk -R + luksFormat target with a keyfile I mint, open target, mkfs
btrfs, send/receive a read-only snapshot of @ @home @root @srv @cache @tmp @log,
copy ESP, then luksAddKey a NEW passphrase and hand it to him to record. Clone
unlocks with the NEW passphrase (arguably better stash security). Slower, more
moving parts. Decide with Barticus only if he wants byte-perfect over drop-in.

## Record

- sda1 change-log: "road-backup clone — nvme0n1 -> nvme1n1 raw dd" (do/undo).
- CENSUS-NOTES.md top: pointer to this file.
- system-administration skill: 2x M.2 slots (1 free), Arion enclosure suspect-dead,
  this clone procedure.

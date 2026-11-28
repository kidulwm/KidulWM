# LAW — kdevd: our device events, zero systemd bytes

CUT 2026-11-28 20:40, Barticus present, verbatim:

  "i honestly dont care if it take weeks to rewrite a service AS LONG AS I NEVER
   SEE SYSTEMD AGAIN on KSD >>>> That is the bloated beast we are running from &
   1 piece here & 1 piece there & we may as well have never started on this
   journey >>>>> for real >>>> YES B"

Trigger: he opened htop on a KSD boot and saw `systemd-udevd` in the process
list — the 2026-11-27 parity rig (`kudev` act, commit 3afafaa) had seated a
SYSTEMD-PROJECT BINARY as a body act. He closed htop on sight. He is right:
the rig was a shortcut through the one wall this whole project exists to hold.

## L0 — THE INVARIANT (overrides speed, parity, and my convenience)

  1. No systemd-project binary may EXECUTE on KSD. Not as init, not as a
     helper, not "just for a test". There is no throwaway window.
  2. No systemd-named file may SHIP in the image. `find` over the mounted root
     returning a systemd/udev artifact is a defect, whatever the ledger says.
  3. Client libraries from the same project (`libudev.so.1`, `libsystemd.so.0`)
     are DEBT, not permitted state. They may remain only while a phase that
     removes them is open and dated (Phases C and D below).
  4. "The parity rig proves it works" is not a defence. A mechanism that only
     works by running the beast is not parity — it is the beast.
  5. Any future daemon that fills a kernel gap must pass the KERNEL-GAP LEDGER
     (kidul-system-daemons skill) before it is written. No exceptions.

State at CUT (Phase A, done same night): `kudev` act deleted from
/etc/kushd/bill.kush and from the kushd repo; /usr/lib/systemd,
/usr/lib/udev, /etc/udev, /usr/bin/udevadm, /usr/local/bin/kudev-session
removed from the image; drive remounted ro. Remaining artifacts: exactly two
client libs (libudev.so.1, libsystemd.so.0).

## L1 — The kernel gap (why a daemon is allowed at all)

The kernel already provides, and kdevd must NOT re-implement:
  - device nodes (devtmpfs), device tree (/sys), sysfs attributes, modalias
  - uevent generation and the NETLINK_KOBJECT_UEVENT multicast (group 1)
  - the device model itself (parents, subsystems, driver binding)

The gap the kernel does not fill, and nothing userspace but udev has filled:
  - translating a raw uevent into the PROPERTY SET consumers rank and filter by
  - the property STORE at /run/udev/data (what libudev enumerate reads)
  - the MONITOR FANOUT at /run/udev/control (what non-root libudev monitors
    connect to; the kernel group is not open to unprivileged clients)
  - per-device node ownership/mode corrections after devtmpfs
  - the "control node as sync point" re-emit (change on the card after its
    children are ready — wireplumber depends on it)

That is one job: the device event organ. It is a service-class act in the bill,
seated first, respawn-on-death by kushd. It is not a supervisor, not an init,
not a config daemon, and it loads no modules.

## L2 — Consumer contracts (what must keep working, in order of proof)

  consumer            needs                                        proves
  ------------------  -------------------------------------------  -------------------------
  wireplumber (user)  ID_PATH, ALSA_CARD, SOUND_*, ID_MODEL/       HDMI/USB audio appears,
                      ID_SERIAL/ID_BUS + monitor messages +        ranks and re-profiles;
                      store entries for subsystem sound            default sink follows
  libinput (via       ID_INPUT* properties, "input" monitor       keyboard/mouse/touchpad
  wlroots/seatd)      messages, tags where read                   hotplug, no crash loop
  Mesa/Vulkan/libgbm  devnode ownership (/dev/dri card*=video,     GL context on the
                      renderD*=render 0666)                        internal iGPU
  ktty / tools        /dev/ptmx tty-owned (kboot devRules owns     terminal opens a pty
                      this today — kdevd must not break it)
  lsblk/findmnt/lib-  /run udev DB presence for block devices,     no tool hangs/regressions
  mount/libgudev      DEVTYPE, ID_FS_* via probe (Phase B2)

Store format is the udev one, byte-compatible: /run/udev/data/<b|char>MAJ:MIN,
lines `S:link`, `L:prio`, `E:KEY=VALUE`, `G:tag`, `I:usec`, mode 0644.
Monitor socket: AF_UNIX SOCK_SEQPACKET at /run/udev/control, 0600 root, each
message = the netlink uevent payload ("add@/devices/...\0KEY=VALUE\0...\0"),
fanout to every connected client; same payload to netlink group 2 for root
monitors. A control-message prefix from a client (udevadm-style) is answered
with the ack byte and otherwise ignored — we expose no control verbs.

## L3 — Property derivation is OURS, not parsed udev text

We do not ship udev .rules and we do not parse them. The derivations that the
consumers above actually read are CODED in kdevd, each with the reference rule
file that defines its semantics (host = reference implementation, per
host-parity.md). Extensions, if ever needed, go in /etc/kdevd/props.kdev — a
line format of our own.

  property                 derivation (reference)
  -----------------------  ---------------------------------------------------------
  DEVPATH/SUBSYSTEM/       from the uevent + /sys
  MAJOR/MINOR/DEVNAME
  DEVTYPE                  /sys/.../uevent (partition, usb_device, disk…)
  ID_PATH, ID_PATH_TAG     60-persistent-*: walk parents to the root bus; pci-0000:00:1f.3,
                           usb-0000:00:14.0-1, platform-…; TAG = ID_PATH with [^a-zA-Z0-9] -> _
  ID_BUS                   nearest leaf bus: i2c, rmi, i8042, spi, usb, pci, acpi, platform
  ID_VENDOR_ID/MODEL_ID    pci: parent attrs vendor/device; usb: idVendor/idProduct
  ID_VENDOR/ID_MODEL       usb: manufacturer/product; pci: vendor/device ids (+hwdb later)
  ID_SERIAL/SHORT          usb: serial, else vendor_model_serial; ID_ID = bus-serial[-iface]
  ID_USB_INTERFACE(S)/NUM  parent usb interface number, interface class string
  SOUND_INITIALIZED,       78-sound-card.rules: card* gets 1; controlC* add re-emits
  SOUND_FORM_FACTOR,       change on the card; platform parent or internal PCI slot ->
  SOUND_CLASS              internal; model string -> speaker/headphone/headset/handset/
                           microphone; usb with 0e???? iface -> webcam; pcm_class modem
  ID_INPUT* (INPUT,KEY,    input_id classifier over /sys capabilities/{ev,key,rel,abs,prop}
  KEYBOARD,MOUSE,TOUCHPAD, + id/bustype: keyboard/mouse/touchpad/tablet/joystick/
  TOUCHSCREEN,JOYSTICK,    touchscreen/accelerometer/switch; 60-input-id.rules
  TABLET,ACCELEROMETER)
  ID_BUS for input         60-persistent-input.rules order (leaf first)
  TAG seat / uaccess       71-seat.rules, 70-uaccess.rules subset: sound/card*, input/input*,
                           drm/card*, hidraw*, leds, backlight, usb class 00/09
  MODE/GROUP              50-udev-default.rules subset: input->input, drm card->video,
                           renderD->render 0666, sound->audio, tty/ptmx->tty
  symlinks (v1.1)          snd/by-path/<ID_PATH>, snd/by-id/<ID_ID>,
                           input/by-path/<ID_PATH>-event[-class]

hwdb is NOT shipped in Phase B: no ID_MODEL_FROM_DATABASE, no modalias name
lookups. Consequence, accepted: PCI cards get ID_VENDOR/ID_MODEL as ids, form
factor falls back to the platform/internal rule and the model-string match.
That is enough for ranking; add a kdevd-owned lookup table later if a real
device ranks wrong.

## L4 — Phases, each with its own proof

  A. STRIP (done 2026-11-28 20:33) — act deleted, artifacts removed, ro remount.
     Proof: find over /mnt/ksd shows only the two client libs; bill has no kudev.
  B1. KDEVD CORE (open) — netlink ingest, /sys read, property engine, store
     writer, control socket, netlink group-2 fanout, coldplug, controlC sync
     re-emit, node ownership. Proof: one KSD boot with zero systemd bytes —
     HDMI unplug/replug re-profiles, USB audio appears and ranks, keyboard and
     touchpad hotplug, `ls /run/udev/data` is populated, wireplumber log shows
     the device with ID_PATH; regression: our derived props match the reference
     dump (docs/ksd-rootfs/reference/ksd-udev-db-2026-11-28.log.gz) for every
     device that was present on 2026-11-28.
  B2. TOOLS TIER — block/filesystem props (ID_FS_*, DEVTYPE) so lsblk/findmnt/
     kmount keep working without probe helpers. Proof: lsblk on KSD lists
     partitions with types; kmount mounts by label.
  C. KJUST (libudev ABI shim, `libkdevu`) — a .so with SONAME libudev.so.1
     implementing the call set our binaries actually import (checked with nm -D
     across the image), talking to kdevd's store and /run/udev/control. Proof:
     ldd-free of the real libudev; wlroots/libinput/wireplumber/seatd/libgudev
     all run; `strings` shows no systemd provenance; the real libudev removed.
  D. LIDS (libsystemd stub) — replace libsystemd.so.0 with a stub exporting only
     the symbols our binaries import (sd_notify, sd_bus where libdbus/libmount
     genuinely use it), or patch those consumers to drop it. Proof: nothing
     links the real libsystemd; find returns zero systemd artifacts.

  Phase B (service) is not "done" while C or D are open — L0.3. The ledger
  carries all four rows until D closes.

## L5 — Anti-goals (the beast's shape, refused)

  - no rules-text parser (no udev rule language, ever)
  - no dbus, no polkit, no logind
  - NO RUNNING ON THE HOST: kdevd is never exercised against the live
    systemd-udevd — not --daemon, not --coldplug, not "just for a test" on the
    dev box. Two udev implementations on a live host mean our coldplug
    re-triggers ~1,400 devices through the REAL one; logind then re-watches every
    input device once a second and the graphical session can be torn down. It was:
    2026-11-28 20:46:45, the host session leader was SIGTERMed one second after a
    root coldplug, taking the compositor and the agent session with it. Test on the
    KSD drive or the VM only (L0.4, same shape).
  - no coldplug on daemon start: it is an explicit flag, never a startup side
    effect (a restart must not storm the machine it lands on).
  - no flag-only SIGTERM handler: a loop that blocks in recv/poll must wake on
    the signal and exit. `timeout N` and `pkill` are otherwise powerless, and
    every "clean" test run leaves an immortal root daemon behind.
  - no control protocol beyond the monitor fanout + ack
  - no worker forks per event; one process, one event loop
  - no config daemon: /etc/kdevd/*.kdev is read at boot and by SIGHUP, nothing watches
  - no module loading, no raw block writes, no network
  - no "just for now" foreign binary. If a facility is missing, it is MISSSING
    in the census until our organ lands — never borrowed from the beast.

## L6 — Where it lives

  source   /home/dad/dev/kdevd  (AGPL-3.0-or-later, B&B signed)
  binary   /mnt/ksd/usr/local/bin/kdevd          (KSD IMAGE path — the host's /usr is
           /usr/local/bin/kdevd                   forbidden by scope.md L1; the same
                                                  binary addressed on the drive it ships to)
  bill     kdevd  body  service  /usr/local/bin/kdevd      (FIRST body act)
           ACCEPTANCE: the act is billed only when `kdevd --verify` on the KSD drive prints OK
           and `kdevd` appears in the boot's kushd log — a bill line without a command is not a bill.
  files    /run/udev/data/**, /run/udev/control, /etc/kdevd/*.kdev   (on the KSD image: /mnt/ksd/etc/kdevd/)
  refs     docs/ksd-rootfs/reference/ksd-udev-db-2026-11-28.log.gz (ground truth)
           docs/ksd-rootfs/kudev-session, deploy-udev-rig.sh (ARCHIVE — the rig,
           kept as the historical specimen, never re-deployed)

# LAW — Host Parity (the change-over is the only intended variable)

CUT 2026-11-27, Barticus present, from his correction:

  "all this playback stuff has been dealt with on this host. why are we playin
   the same games??? it should be copy & paste of what we have here. the only
   thing is the systemd/kushd change over. so why are we guessing the playback
   theories when you are sitting on the blueprint of the perfect player???"

## The ruling

This laptop, running CachyOS, runs the SAME kidulwm, the SAME kmedia tree, the
SAME Player.zig, the SAME pipewire 1:1.6.9-1 and wireplumber 0.5.17-2.1, and it
plays music, films and TV — with picture and with sound. That host is the
REFERENCE IMPLEMENTATION. It is the experiment already run. KSD must reproduce
its behaviour, and the systemd -> kushd change-over is the ONLY intended
variable between them.

Therefore, three rules:

1. A behaviour that differs on KSD is a PORT DEFECT. Locate it by DELTA CENSUS
   (host mechanism -> kushd mechanism -> status), never by re-deriving player,
   graph or shader theory. A theory that contradicts a working host behaviour is
   refuted before it is tested, because the host is the proof of the other side.
2. "Copy & paste" is literal for CODE, CONSTANTS, VERSIONS and CONFIG. It is
   NOT literal for the SUBSTRATE: dbus, udev and logind are not in the image, so
   every facility they hand the host for free needs a NAMED kushd-side
   equivalent. An unlisted facility is a defect waiting to get blamed on the
   player.
3. FREEZE DISCIPLINE: no player constant may be changed to make KSD sound right
   while the same constant plays clean on the host. Change the environment, or
   prove the host wrong first — in that order.

## Read with scope.md (added 2026-11-28, same night the host session died)

"THE EXPERIMENT ALREADY RUN" GRANTS OBSERVATION, NEVER OCCUPATION. This host is the
reference to READ — /sys, /run/udev, logs, and the user-space apps that already work
here. A KSD organ is built on the host and executed on the KSD drive or the VM; seating
one here is forbidden (scope.md L2). Parity is measured by reading this machine, not by
running our daemon on it — that is the exact inch that killed a session at 20:46:45.

## THE TARGET (Barticus, 2026-11-27, later the same afternoon)

  "this kogan is NEVER going to be perfect as the refresh rates are not good.
   its the laptop you should be working towards — it can give us clean playback
   and it is hardwired 'just like our production TV's'. forget the kogan exists."

Hence, and this overrides every earlier note that treated the dev TV as a target:

- THE PLAYBACK TARGET IS eDP-1, the laptop panel. Hardwired, production-TV
  class, and it is where a correct picture is defined.
- The Kogan (EDID KGN, DP-3, 4K, second output, scale 2) is NOT a target and
  NOT a test surface. Nothing — player, compositor chrome, layout, scale law,
  curtain — is to be tuned against it, and a defect measured only on DP-3 is
  not a defect. Do not spend a line of work on it.
- A second output still must not perturb eDP-1 (layout, scale, commit). That
  is the only sense in which DP-3 remains interesting, and it is panel work.

## PROFILE — the build mode is part of parity (Barticus, 2026-12-01)

  "release safe is what we normally use >>> but if you want debug for a particular
   reason thats ok too"

LOCKED: the face ships `-Doptimize=ReleaseSafe`. Debug is permitted ONLY as a NAMED
diagnostic excursion — the reason written down before the build, one variable at a
time — never as a default and never by accident.

What made this a law and not a preference: on 2026-12-01 the host carried
/usr/local/bin/kidulwm at 8,601,920 B (ReleaseSafe family, built 2026-11-30 19:28)
while the KSD drive carried 38,711,669 B carrying .debug_info — a default `zig build`,
4.5x the reference, seated at some point and noticed by nobody. The deployed face had
been running unoptimised against a reference implementation that was optimised, so
TTFP, jank and any timing read off KSD were measured on a different program from the
one the host proves. Parity is the tree AND the profile: same mode, same commit.

The deploy ritual that follows from it (KSD only, never the host):

  sudo mount -o remount,rw LABEL=KSD-root /mnt/ksd        # host-guard sanctions only LABEL=KSD*
  sudo mkdir -p /mnt/ksd/var/archive/usr-local-bin-<stamp>
  sudo cp -a /mnt/ksd/usr/local/bin/<bin> /mnt/ksd/var/archive/usr-local-bin-<stamp>/
  sudo install -m 0755 -o root -g root zig-out/bin/<bin> /mnt/ksd/usr/local/bin/<bin>
  sync && sha256sum zig-out/bin/<bin> && sudo sha256sum /mnt/ksd/usr/local/bin/<bin>
  sudo mount -o remount,ro LABEL=KSD-root /mnt/ksd

  The two shas must match, the outgoing binary must be archived (archive, never
  delete), and the drive goes straight back to ro. A cold rebuild (`rm -rf .zig-cache
  zig-out`) is required before any deploy, or build_stamp bakes in the previous rev.

## The census (2026-11-27, evidence in-line)

  facility            host (reference)                    KSD image                                  status
  ------------------  ----------------------------------  -----------------------------------------  -----------
  binaries/versions   pipewire 1:1.6.9-1, wp 0.5.17-2.1    libpipewire 0.3.so.0.1609.0 (=1.6.9)       PARITY
                                                          libwireplumber 0.5.so.0.517.0 (=0.5.17)
  compositor          /usr/local/bin/kidulwm pid 2224      kushd bill, class conductor                PARITY
  the player          same kmedia tree, same Player.zig    same tree (kidulwm boots kmedia=a5b8add)   PARITY
  supervision         systemd --user units, socket-act.    kushd bill body acts, respawn-on-death     EQUIVALENT
                                                          (ordering = bill order only, no deps graph)
  SESSION BUS         dbus-broker.service                  NOTHING — no dbus-daemon/dbus-broker in    MISSING
                      unix:path=/run/user/1000/bus         the image (libdbus-1.so.3 present, daemon
                                                          absent)
  DEVICE EVENTS       systemd-udevd + /usr/lib/udev        RIG PRESENT, NOT PARITY: systemd-udevd 262   RIG
                      add/change/remove -> wp devices      + libsystemd-shared + udevadm + 149 rules  (systemd binary
                                                          deployed 2026-11-27 13:36 (3afafaa) and      in the image)
                                                          seated as bill act `kudev` (first body act).
                                                          This puts a SYSTEMD-PROJECT BINARY in the
                                                          image and running on KSD — a premise breach,
                                                          not a parity win. Exit = docket 62 (kdevd).
  default sink        wireplumber ranks by udev, moves the 10-ksd-alsa.conf enumerates sinks           WORKAROUND
                      default when a device appears        statically; the default is whatever analog-
                                                          stereo is; the TV's hdmi-stereo node appears
                                                          but is never selected
  hotplug re-profile  udev event -> wp re-applies profile  none — a sink that appears after boot is    MISSING
                                                          never re-profiled
  per-device mixer    udev + alsa-restore.service          ksd-mixer-init (one-shot at boot) — it     WORKAROUND
  restore                                                 WORKS (that is what gave us sound)
  XDG_RUNTIME_DIR     /run/user/1000 (logind, uid-owned)   kushd setenv XDG_RUNTIME_DIR               EQUIVALENT
  session env         systemd user env                     kushd setenv PATH/HOME/WAYLAND_DISPLAY/    PARITY
                                                          KIDULWM_WAYLAND_DISPLAY
  CA trust            ca-certificates pkg -> /etc/ssl      shipped 2026-11-27 185,311B + ca_file       PARITY (new)
  network/DNS         NetworkManager / networkd            knetd, forked by kboot                      UNKNOWN —
                                                          DNS failed at 03:02
  GL / VA-API         mesa+iHD, kernel 7.2.8-cachyos,      image kernel 7.2.14, i915 + tgl_dmc_ver2_12 EQUIVALENT
                      i915 bound                           firmware present                           (unverified)
  outputs             kidulwm drives both outputs fine     DP-3 3840x2160@30 reported enabled, then    PORT DEFECT
                                                          FROZEN at rendered=126 while eDP-1 climbs
  logs                journald                             per-act /var/log/kushd-*.log                EQUIVALENT

## What "copy & paste" means, operationally

1. Versions match on both sides — verify on every deploy (pacman -Q on host vs
   the image's sonames), because a version skew silently invalidates everything
   above.
2. Every KSD drop-in must name the host file it replaces and why it exists. A
   drop-in without that provenance is a guess wearing a config file.
3. Every host facility with no equivalent gets a NAMED substitute BEFORE the
   next playback verdict. Open list: session bus, device events + hotplug
   re-profile, default-sink policy, network-at-boot.
4. When a defect is found, ask which row of the census it belongs to. If the
   row says PARITY, the bug is ours in code. If the row says MISSING, the bug
   is the change-over, and no amount of player work will fix it.

## Reversals

- 2026-11-27: three theories from the same-day boot analysis — "pacer targets
  100ms against a 30ms sink", "the P010 sampler draws black", "DP-3 is a layout
  problem" — are WITHDRAWN as root causes. The host runs the same pacer constant
  and the same P010 import path and shows picture and clean sound; the first two
  are refuted by construction. The third survives only as a port defect in KMS
  bring-up on a second output, which is a census row, not a player question.

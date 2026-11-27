#!/bin/bash
# deploy-udev-rig.sh — PARITY RIG (throwaway): put udevd back in the KSD image.
#
# WHY (docs/law/host-parity.md): the host selects, ranks and re-profiles audio
# devices through udev. The image kept libudev.so.1 and dropped the daemon, the
# rules and the database, so wireplumber has nothing to rank and nothing to
# listen to. This rig restores that one subsystem and nothing else — it is the
# experiment that tells us whether the census row "device events: MISSING" is
# the whole story for TV sound, hotplug and the default sink.
#
# Idempotent. Rollback = delete /usr/bin/udevadm, /usr/lib/systemd/systemd-udevd,
# /usr/lib/udev, /etc/udev, /usr/local/bin/kudev-session and the bill line, then
# restore the pipewire drop-in (see the -parity-off rename in step 6).
#
# Usage: ./deploy-udev-rig.sh [--with-dropin]
#   --with-dropin  leave 10-ksd-alsa.conf ENABLED (double nodes: static + udev).
#                  Default is the real parity test: drop-in OFF, wireplumber
#                  alone must build the graph, exactly like the host.
set -euo pipefail
I=/mnt/ksd
HERE=$(cd "$(dirname "$0")" && pwd)
S="sudo -n"

KEEP_DROPIN=0
[[ "${1:-}" == "--with-dropin" ]] && KEEP_DROPIN=1

echo "== 1. drive rw"
$S mount -o remount,rw $I

echo "== 2. daemon + layout"
$S mkdir -p $I/usr/lib/udev/rules.d $I/etc/udev $I/run/udev $I/usr/lib/systemd
$S install -m755 /usr/bin/udevadm $I/usr/bin/udevadm
# systemd >= 250: systemd-udevd is a symlink to udevadm
$S ln -sfn ../../bin/udevadm $I/usr/lib/systemd/systemd-udevd

echo "== 3. closure, missing-only (never overwrite an image library)"
# ldd field 3 is the resolved path, and udevadm's RUNPATH is /usr/lib/systemd,
# so libsystemd-shared must land at the SAME path it resolves to on the host —
# not in /usr/lib. Three passes is enough for any real dependency depth.
for pass in 1 2 3; do
  roots="/usr/bin/udevadm /usr/lib/systemd/libsystemd-shared-262-1.so"
  for l in $(for b in $roots; do ldd "$b" 2>/dev/null; done | awk '{print $3}' | grep -E '^/' | sort -u); do
    if [ ! -e "$I$l" ]; then
      echo "   + $l"
      $S mkdir -p "$I$(dirname "$l")"
      $S install -m755 "$l" "$I$l"
    fi
  done
done

echo "== 4. rules + conf"
$S cp -a /usr/lib/udev/rules.d/. $I/usr/lib/udev/rules.d/
$S install -m644 /etc/udev/udev.conf $I/etc/udev/udev.conf

echo "== 5. launcher"
$S install -m755 "$HERE/kudev-session" $I/usr/local/bin/kudev-session

echo "== 6. pipewire drop-in (the workaround this rig is meant to retire)"
D=$I/etc/pipewire/pipewire.conf.d/10-ksd-alsa.conf
if [ "$KEEP_DROPIN" = "1" ]; then
  echo "   kept ENABLED by request (double nodes expected)"
else
  if [ -f "$D" ]; then
    $S mv -f "$D" "$D.parity-off"
    echo "   moved to 10-ksd-alsa.conf.parity-off — wireplumber alone builds the graph"
  else
    echo "   already off"
  fi
fi

echo "== 7. drive ro"
$S mount -o remount,ro $I

echo "== verify (loader + NEEDED closure, NOT ldd — the image has no ldd)"
$S chroot $I /usr/bin/udevadm --version || echo "!! udevadm FAILED TO RUN"
miss=0
for l in $(readelf -d $I/usr/bin/udevadm | awk '/NEEDED/{gsub(/\[|\]/,"",$5); print $5}'); do
  if [ ! -e "$I/usr/lib/$l" ] && [ ! -e "$I/lib/$l" ] && [ ! -e "$I/usr/lib/systemd/$l" ]; then echo "   MISSING $l"; miss=1; fi
done
for l in $(readelf -d /usr/lib/systemd/libsystemd-shared-262-1.so | awk '/NEEDED/{gsub(/\[|\]/,"",$5); print $5}'); do
  if [ ! -e "$I/usr/lib/$l" ] && [ ! -e "$I/lib/$l" ] && [ ! -e "$I/usr/lib/systemd/$l" ]; then echo "   MISSING $l"; miss=1; fi
done
echo "   missing=$miss   rules=$(ls $I/usr/lib/udev/rules.d | wc -l)"
echo "== DONE. bill line still owed: kudev body service /usr/local/bin/kudev-session"

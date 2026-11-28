#!/bin/bash
# S0 — KSD terminal toolbox slice.
# Copies host Arch binaries + their full ldd closure + the data files the
# tools need (terminfo, nano, git-core helpers, file magic) into a mounted
# KSD rootfs. glibc is 2.44 on both sides, so host binaries run unmodified —
# that is the whole method, and it is why the slice must be re-cut whenever
# the host glibc moves.
#
# NO VIM ON PURPOSE: Barticus only uses nano, and kfiles opens files with
# micro-or-nano. vim cost 52.5M (6.7M binary x4 duplicated aliases + 46M
# runtime) for something never launched. To add a package, append it to PKGS
# and re-run; the script is idempotent.
#
# PREP:  sudo mount -L KSD-root -o rw /mnt/ksd
# AFTER: sudo mount -L KSD-root -o remount,ro /mnt/ksd
set -uo pipefail

K=/mnt/ksd
PKGS="coreutils diffutils patch grep sed gawk findutils tar gzip xz zstd bzip2
      less file procps-ng util-linux git nano jq curl rsync openssh strace which"

copied_bins=0
missing=0

echo "== collecting binary list =="
mapfile -t BINS < <(
  for p in $PKGS; do
    pacman -Ql "$p" 2>/dev/null | awk '{print $2}' |
      grep -E '^/usr/(s?bin)/[^/]+$'
  done | sort -u
)
echo "candidate binaries: ${#BINS[@]}"

# Symlinks are copied AS symlinks. Dereferencing (readlink -f + install) turns
# every alias of one binary into a full copy — that is how vim became 4 x 6.7M.
for b in "${BINS[@]}"; do
  [ -e "$b" ] || continue
  name=$(basename "$b")
  dest="$K/usr/bin/$name"
  if [ -L "$b" ]; then
    ln -sfn "$(readlink "$b")" "$dest"
  else
    install -Dm755 "$b" "$dest" || { echo "FAIL copy $b"; missing=$((missing+1)); continue; }
  fi
  copied_bins=$((copied_bins+1))
done
echo "binaries installed: $copied_bins"

echo "== resolving libraries (ldd) =="
for b in "${BINS[@]}"; do
  [ -e "$b" ] || continue
  ldd "$b" 2>/dev/null | awk '{for(i=1;i<=NF;i++) if ($i ~ /^\//) print $i}' |
  while read -r lib; do
    [ -e "$lib" ] || { echo "  MISSING LIB $lib (for $b)"; continue; }
    dest="$K/usr/lib/$(basename "$lib")"
    if [ ! -e "$dest" ]; then
      install -Dm755 "$lib" "$dest" && echo "  lib $(basename "$lib")"
    fi
  done
done
echo "libs present in target /usr/lib: $(ls "$K/usr/lib" | wc -l)"

echo "== data files =="
for d in /usr/share/terminfo /usr/share/nano /usr/share/git-core \
         /usr/lib/git-core /usr/share/awk /usr/share/misc; do
  [ -d "$d" ] || continue
  mkdir -p "$K$d"
  cp -a "$d/." "$K$d/" && echo "  + $d ($(du -sh "$d" | cut -f1))"
done

echo "== ldconfig in target =="
chroot "$K" /sbin/ldconfig 2>/dev/null || chroot "$K" /usr/bin/ldconfig 2>/dev/null || \
  echo "  (no ldconfig in rootfs — default search paths still work)"

echo
echo "== verify: run each tool inside the chroot =="
echo "   (ps and ssh only complain outside a boot: no /proc, no /dev/null)"
for t in ls cat cp mv rm mkdir chmod head tail wc sort cut tr tee du df date env id \
         grep sed awk find xargs tar gzip xz zstd diff patch less file free \
         dmesg lsblk git nano jq curl rsync ssh strace; do
  if [ -x "$K/usr/bin/$t" ]; then
    out=$(chroot "$K" "/usr/bin/$t" --version 2>&1 | head -1)
    case "$out" in *"unrecognized"*|*"unknown option"*) out="";; esac
    [ -z "$out" ] && out=$(chroot "$K" "/usr/bin/$t" -V 2>&1 | head -1)
    [ -z "$out" ] && out="(ran, no version flag)"
    printf "  %-8s %s\n" "$t" "${out:0:70}"
  else
    printf "  %-8s ABSENT\n" "$t"
  fi
done

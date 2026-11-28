#!/bin/bash
# S0 — KSD terminal toolbox slice.
# Copies host Arch binaries + their full ldd closure + the data files the
# tools need (terminfo, vim runtime, git-core helpers, file magic).
# KSD glibc 2.44 == host glibc 2.44, so host binaries run as-is.
set -uo pipefail

K=/mnt/ksd
PKGS="coreutils diffutils patch grep sed gawk findutils tar gzip xz zstd bzip2
      less file procps-ng util-linux git vim nano jq curl rsync openssh strace which"

copied_bins=0
copied_libs=0
missing=0

echo "== collecting binary list =="
mapfile -t BINS < <(
  for p in $PKGS; do
    pacman -Ql "$p" 2>/dev/null | awk '{print $2}' |
      grep -E '^/usr/(s?bin|lib)/[^/]+$' |
      grep -vE '\.(so|so\.[0-9].*|a|h|pc|conf|service|sh)$' |
      grep -vE '^/usr/lib/' 
  done | sort -u
)
echo "candidate binaries: ${#BINS[@]}"

for b in "${BINS[@]}"; do
  [ -e "$b" ] || continue
  real=$(readlink -f "$b")
  name=$(basename "$b")
  install -Dm755 "$real" "$K/usr/bin/$name" || { echo "FAIL copy $b"; missing=$((missing+1)); continue; }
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
copied_libs=$(ls "$K/usr/lib" | wc -l)
echo "libs present in target /usr/lib: $copied_libs"

echo "== data files =="
for d in /usr/share/terminfo /usr/share/vim /usr/share/nano /usr/share/git-core \
         /usr/lib/git-core /usr/share/awk /usr/share/misc; do
  [ -d "$d" ] || continue
  mkdir -p "$K$d"
  cp -a "$d/." "$K$d/" && echo "  + $d ($(du -sh "$d" | cut -f1))"
done

echo "== ldconfig in target =="
chroot "$K" /sbin/ldconfig 2>/dev/null || chroot "$K" /usr/bin/ldconfig 2>/dev/null || \
  echo "  (no ldconfig in rootfs — default search paths still work)"
ls -la "$K/etc/ld.so.cache"

echo
echo "== verify: run each tool inside the chroot =="
for t in ls cat cp mv rm mkdir chmod head tail wc sort cut tr tee du df date env id \
         grep sed awk find xargs tar gzip xz zstd diff patch less file ps free \
         dmesg lsblk git vim nano jq curl rsync ssh strace; do
  if [ -x "$K/usr/bin/$t" ]; then
    out=$(chroot "$K" "/usr/bin/$t" --version 2>&1 | head -1)
    [ -z "$out" ] && out=$(chroot "$K" "/usr/bin/$t" -V 2>&1 | head -1)
    [ -z "$out" ] && out="(ran, no --version)"
    printf "  %-8s %s\n" "$t" "${out:0:70}"
  else
    printf "  %-8s ABSENT\n" "$t"
  fi
done

#!/bin/bash
# S0 — KSD terminal toolbox slice. BARE MINIMUM BY LAW.
#
# Rule: absent costs nothing, present is a promise. Anything on this drive that
# never gets typed is something we have signed up to keep working. So the list
# below is what actually gets called, and nothing else. Everything cut is one
# line away when a real need appears.
#
# METHOD: copy host Arch binaries + their full ldd closure. glibc is 2.44 on
# both sides, so host binaries run unmodified — which is also why the slice must
# be re-cut whenever the host glibc moves. We maintain the list, not the code.
#
# NOT SHIPPED, ON PURPOSE:
#   vim       52.5M (4 x 6.7M duplicated aliases + 46M runtime). nano only.
#   file      8M of magic; od/strings answer the same question.
#   jq curl   hermes parses its own JSON, python does its own HTTP.
#   bzip2     nothing of ours is .bz2.
#   which     `command -v` is a shell builtin.
#   sshd gitk git-cvsserver   no server, no Tk GUI, no CVS.
#   ~90 util-linux never-use names (agetty login su sulogin runuser wall write
#   mesg last* utmpdump vipw/vigr setterm script* pivot_root switch_root fsck*
#   mkfs* swap* blk* partx chcpu/chmem/choom setarch i386/linux32 col*/expand/
#   fold/fmt/pr/ptx uuidd mcookie namei look zramctl rtcwake hwclock ...).
#
# HYGIENE (step 0): .bak/.prev copies left in /usr/local/bin are moved to
# $K/var/archive/usr-local-bin-<date>/ — archived, never deleted, and out of
# PATH where they were 427M of launchable-looking dead weight.
#
# PREP:  sudo mount -L KSD-root -o rw /mnt/ksd
# AFTER: sudo mount -L KSD-root -o remount,ro /mnt/ksd
set -uo pipefail

K=/mnt/ksd

# Whole packages whose binaries are all kept.
PKGS="coreutils diffutils patch grep sed gawk findutils tar gzip xz zstd
      less nano git rsync openssh procps-ng strace"

# util-linux is a toolbelt — take only the tools we call.
UTILINUX="blkid chrt dmesg fallocate fdisk findfs findmnt flock getopt hexdump
          lscpu losetup lsblk mount mountpoint prlimit renice setsid taskset
          umount wipefs"

# Names inside kept packages that we never want.
EXCLUDE="sshd gitk git-cvsserver"

copied_bins=0
missing=0

echo "== step 0: archive .bak/.prev out of PATH =="
strays=$(ls "$K"/usr/local/bin/*.bak* "$K"/usr/local/bin/*.prev-* 2>/dev/null | wc -l)
if [ "$strays" -gt 0 ]; then
  arch="$K/var/archive/usr-local-bin-$(date +%Y%m%d)"
  mkdir -p "$arch"
  for f in "$K"/usr/local/bin/*.bak* "$K"/usr/local/bin/*.prev-*; do
    [ -e "$f" ] && mv "$f" "$arch/"
  done
  echo "  archived $strays files -> ${arch#$K}"
  echo "  /usr/local/bin now $(du -sh "$K/usr/local/bin" | cut -f1)"
else
  echo "  none"
fi

echo "== collecting binary list =="
mapfile -t BINS < <(
  for p in $PKGS; do
    pacman -Ql "$p" 2>/dev/null | awk '{print $2}' | grep -E '^/usr/(s?bin)/[^/]+$'
  done | sort -u
)
for b in $UTILINUX; do BINS+=("/usr/bin/$b"); done
mapfile -t BINS < <(printf '%s\n' "${BINS[@]}" | sort -u |
  while read -r p; do
    n=$(basename "$p"); skip=0
    for e in $EXCLUDE; do [ "$n" = "$e" ] && skip=1; done
    [ "$skip" = 0 ] && echo "$p"
  done)
echo "candidate binaries: ${#BINS[@]}"

# Symlinks are copied AS symlinks. Dereferencing turns every alias of one
# binary into a full copy — that is how vim once became 4 x 6.7M.
for b in "${BINS[@]}"; do
  [ -e "$b" ] || { echo "  MISSING $b"; missing=$((missing+1)); continue; }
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
    [ -e "$dest" ] || install -Dm755 "$lib" "$dest"
  done
done
echo "libs in target /usr/lib: $(ls "$K/usr/lib" | wc -l)"

echo "== data files =="
for d in /usr/share/terminfo /usr/share/nano /usr/share/git-core /usr/lib/git-core; do
  [ -d "$d" ] || continue
  mkdir -p "$K$d"
  cp -a "$d/." "$K$d/" && echo "  + $d ($(du -sh "$d" | cut -f1))"
done

echo "== glibc stub libs python needs =="
# librt/libutil were merged into libc, but the .so.1 stubs still exist on Arch
# and dynamic loaders ask for them by name. Without these, ANY python from the
# brain store dies with "libutil.so.1: cannot open shared object file".
for l in /usr/lib/librt.so.1 /usr/lib/libutil.so.1; do
  [ -e "$l" ] && [ ! -e "$K$l" ] && install -Dm755 "$l" "$K$l" && echo "  + $(basename "$l")"
done

echo "== verify: run each tool inside the chroot =="
echo "   (ps/ssh only complain outside a boot: no /proc, no /dev/null)"
fail=0
for t in ls cat cp mv rm mkdir ln chmod chown touch head tail wc sort uniq cut tr tee \
         du df date env id stat readlink realpath basename dirname mktemp seq od printf \
         grep sed awk find xargs diff patch tar gzip xz zstd less nano strace rsync \
         ps kill pgrep pkill free top dmesg lsblk blkid findmnt lscpu hexdump fdisk \
         losetup wipefs mount umount git ssh; do
  if [ -x "$K/usr/bin/$t" ]; then
    out=$(chroot "$K" "/usr/bin/$t" --version 2>&1 | head -1)
    case "$out" in *unrecognized*|*"unknown option"*) out="";; esac
    [ -z "$out" ] && out=$(chroot "$K" "/usr/bin/$t" -V 2>&1 | head -1)
    [ -z "$out" ] && out="(ran, no version flag)"
    printf "  %-9s %s\n" "$t" "${out:0:64}"
  else
    printf "  %-9s ABSENT\n" "$t"; fail=$((fail+1))
  fi
done
echo "== absent/failed: $fail =="
echo "== /usr/bin total: $(ls "$K/usr/bin" | wc -l) binaries, $(du -sh "$K/usr/bin" | cut -f1) =="

#!/bin/sh
# /usr/local/bin/hermes — KSD launcher.
#
# Why this exists: the installer's shim hardcodes /home/dad/.hermes/... absolute
# paths, which are only true where the brain store is mounted at that path. On
# KSD kboot bind-mounts /mnt/sda_backup/ksd-brain there (see kboot.log), so the
# path is right — but the store is mode 0700 owned by uid 1000, so ONLY uid 1000
# can walk into it. On KSD uid 1000 is `kidul`, uid 1001 is `public`, and the
# compositor's own children run as the CONDUCTOR (uid 990, data-blind by law).
#
# That is the failure this file must never hide again: `-d` cannot tell "no such
# path" from "EACCES", so the old message said "not mounted" for a store that was
# mounted the whole time and merely unreadable by the asking uid. Report the uid,
# the candidates, and whether the path exists-but-is-walled-off.
#
# Proven 2026-11-28 from inside KSD's own rootfs, uid 1000 (kidul == 1000 == the
# store owner, which the gateway requires): --version, --help, and a live
# round-trip all worked. The installer shim is bypassed on purpose — it can run
# an update/repair pass against the store, which we never want from a terminal.
set -u

ME_UID=$(id -u 2>/dev/null || echo '?')

# The store is resolved, never assumed: $HOME first (so a seat whose home holds
# the store needs no special case), then the KSD seat home, then the host path.
# NOTE: $HOME may be UNSET — the conductor (uid 990) has no passwd entry, so
# mintSession cannot set it, and `set -u` on "$HOME/..." kills the door before it
# can say why. That is one of the three ways this file used to die silently.
STORE=''
TRIED=''
CANDS="${HERMES_STORE:-}"
if [ -n "${HOME:-}" ]; then CANDS="$CANDS $HOME/.hermes"; fi
CANDS="$CANDS /home/kidul/.hermes /home/dad/.hermes"
for cand in $CANDS; do
  TRIED="$TRIED $cand"
  if [ -d "$cand/hermes-agent" ]; then STORE="$cand"; break; fi
done

if [ -z "$STORE" ]; then
  ME_NAME=$(getent passwd "$ME_UID" 2>/dev/null | cut -d: -f1)
  echo "hermes: no brain store this uid can use" >&2
  if [ -n "$ME_NAME" ]; then
    echo "        running as uid $ME_UID ($ME_NAME)" >&2
  else
    echo "        running as uid $ME_UID (no passwd entry for it)" >&2
  fi
  echo "        tried:$TRIED" >&2
  echo "" >&2
  echo "  A path listed above may EXIST and still be unreadable: the store is" >&2
  echo "  mode 0700 owned by uid 1000 (kidul). Being told \"not mounted\" when it" >&2
  echo "  is mounted reads as a mount bug; it is usually an identity bug." >&2
  echo "" >&2
  echo "  Who is asking matters: the compositor forks the Assistant as the" >&2
  echo "  CONDUCTOR (uid 990, data-blind), and the public seat is uid 1001." >&2
  echo "  Only a door seated as the store's owner can open this." >&2
  echo "" >&2
  echo "  Check: dmesg | grep -i brain   (kboot's bind lines)" >&2
  echo "         ls -ld /home/dad/.hermes" >&2
  exit 1
fi

PY=$(ls -d "$STORE"/tools/python-*/bin/python3 2>/dev/null | head -1)
if [ -z "${PY:-}" ] || [ ! -x "$PY" ]; then
  echo "hermes: store at $STORE has no python in tools/" >&2
  exit 1
fi

export HERMES_HOME="$STORE"
export TERM="${TERM:-xterm-256color}"

# Never let a stray PYTHONHOME/PYTHONPATH from a login shell poison the runtime.
unset PYTHONHOME PYTHONPATH

exec "$PY" -B -c 'import os, sys
sys.path.insert(0, os.environ["HERMES_HOME"] + "/hermes-agent")
from hermes_cli.main import main
sys.exit(main())' "$@"

#!/bin/sh
# /usr/local/bin/hermes — KSD launcher.
#
# Why this exists: the installer's shim hardcodes /home/dad/.hermes/... absolute
# paths, which are only true if the brain store is mounted at the same path on
# both systems. It is: KSD mounts the store at /home/dad/.hermes (a path that
# otherwise does not exist here). This wrapper keeps that one contract in a
# single readable place instead of scattering symlinks through the rootfs.
#
# Proven 2026-11-28 from inside KSD's own rootfs, uid 1000 (kidul == 1000 ==
# profile owner, which the gateway requires): --version, --help, and a live
# round-trip all worked. The shim itself is bypassed on purpose — it can run an
# update/repair pass against the store, which we never want from a terminal
# window.
set -u

STORE=/home/dad/.hermes

if [ ! -d "$STORE/hermes-agent" ]; then
  echo "hermes: brain store not mounted at $STORE" >&2
  echo "        (kboot mounts it from /dev/sda1; check 'dmesg | grep -i brain')" >&2
  exit 1
fi

PY=$(ls -d "$STORE"/tools/python-*/bin/python3 2>/dev/null | head -1)
if [ -z "${PY:-}" ] || [ ! -x "$PY" ]; then
  echo "hermes: no python in $STORE/tools" >&2
  exit 1
fi

export HERMES_HOME="$STORE"
export TERM="${TERM:-xterm-256color}"

# Never let a stray PYTHONHOME/PYTHONPATH from a login shell poison the runtime.
unset PYTHONHOME PYTHONPATH

exec "$PY" -B -c 'import sys
sys.path.insert(0, "/home/dad/.hermes/hermes-agent")
from hermes_cli.main import main
sys.exit(main())' "$@"

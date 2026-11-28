#!/bin/sh
# The Assistant door (usersBar AI pill, ↓/Enter).
#
# Opens ktty running hermes. Resolves the binary in the order that matches how
# this house installs things, because the compositor's child PATH is not a login
# shell's PATH and guessing wrong here means an empty window with no reason.
#
#   KSD (daily driver)   /usr/local/bin/hermes       <- ksd-hermes-wrapper.sh, brain store
#   host (workbench)     ~/.hermes/.../.hermes/bin/hermes
#
# Hard requirement, do not "fix" with a plain `ktty`: the terminal must OPEN even
# when hermes is missing, and say why. A silent empty window reads as "the door
# is broken", and the next hour is spent debugging the key route instead of the
# store mount.
set -u

KTTY=/usr/local/bin/ktty
[ -x "$KTTY" ] || KTTY=$(command -v ktty 2>/dev/null) || true

H=""
for cand in "${HERMES_BIN:-}" /usr/local/bin/hermes \
            /home/dad/.hermes/hermes-agent/.hermes/bin/hermes /home/kidul/.hermes/bin/hermes; do
  [ -n "$cand" ] && [ -x "$cand" ] && { H="$cand"; break; }
done
if [ -z "$H" ]; then
  H=$(command -v hermes 2>/dev/null) || true
fi

if [ -z "${KTTY:-}" ] || [ ! -x "$KTTY" ]; then
  echo "assistant: ktty not found — cannot open the door" >&2
  exit 1
fi

if [ -z "$H" ]; then
  exec "$KTTY" -e /bin/sh -c 'printf "assistant: hermes not found on this system.\n\nchecked: /usr/local/bin/hermes, ~/.hermes path, PATH\n\nOn KSD this means the brain store is not mounted at /home/dad/.hermes\n(see dmesg | grep -i brain). Nothing else is wrong.\n\n"; exec /bin/sh'
fi

# Hold the window open when the Assistant exits NON-ZERO. hermes prints its own
# reason to the tty (the brain-store message is its own), but the pty closes the
# moment it exits and ktty tears the surface down -- so a failed start is a
# window that flashes and vanishes, which reads as "the door is broken" and
# costs an hour hunting the key route. A clean exit (`:q` in hermes) closes like
# any other terminal command.
exec "$KTTY" -e /bin/sh -c '
  "$1"; rc=$?
  if [ "$rc" -ne 0 ]; then
    printf "\n[assistant exited %s - the message above is the whole story]\n" "$rc"
    printf "[press Enter to close]\n"
    read -r _
  fi
' sh "$H"

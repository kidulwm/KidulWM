#!/bin/bash
# kmedia-audio-verify.sh — the ear-substitute for the music path.
# PASS/FAIL per line; exit 1 if anything fails. Non-destructive: it never
# opens, stops or retimes the player — it only reads the live graph.
#
# Run it: after every host session start, after every KSD boot, and after any
# change to the sink, the player or the kernel.
set -u
FAIL=0
say() { printf '%-34s %s\n' "$1" "$2"; }
ok()   { say "$1" "ok   $2"; }
bad()  { say "$1" "FAIL $2"; FAIL=1; }

CARD=$(cat /proc/asound/cards | awk '/^ *0 /{print $1}' | head -1)
[ -z "${CARD:-}" ] && CARD=0
PCM=/proc/asound/card${CARD}/pcm0p/sub0

# 1. codec driver — the vendor parser must be the one bound
if [ -d /sys/module/snd_hda_codec_alc269 ]; then
  ok "codec-driver" "snd_hda_codec_alc269 (vendor)"
else
  bad "codec-driver" "vendor REALTEK codec absent — generic parser = distortion/crackle"
fi

# 2. gain law: one software governor, hardware at unity
MASTER=$(amixer -c "$CARD" sget Master 2>/dev/null | awk -F'[][]' '/Playback/ && /\[/ {print $2; exit}')
[ "${MASTER:-x}" = "100%" ] && ok "alsa-master" "100% unity" || bad "alsa-master" "${MASTER:-unknown} (want 100%)"
SINKVOL=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | head -1 | grep -o '[0-9]*%' | head -1)
MUTED=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
[ "${SINKVOL:-x}" = "100%" ] && ok "sink-volume" "100% (software governs)" || bad "sink-volume" "${SINKVOL:-unknown} (want 100% — decide the level once, in one place)"
[ "$MUTED" = "no" ] && ok "sink-mute" "not muted" || bad "sink-mute" "muted"

# 3. the ALSA ring must be thick, not negotiated thin
if [ -r "$PCM/hw_params" ] && ! grep -q closed "$PCM/hw_params"; then
  PER=$(awk '/period_size/{print $2}' "$PCM/hw_params")
  BUF=$(awk '/buffer_size/{print $2}' "$PCM/hw_params")
  RATE=$(awk '/^rate:/{print $2}' "$PCM/hw_params")
  if [ -n "${PER:-}" ] && [ -n "${BUF:-}" ] && [ $((BUF / PER)) -ge 4 ]; then
    ok "alsa-ring" "period ${PER} buffer ${BUF} ($((BUF / PER)) periods @ ${RATE})"
  else
    bad "alsa-ring" "period ${PER:-?} buffer ${BUF:-?} — fewer than 4 periods is a crackle waiting for a busy frame"
  fi
else
  say "alsa-ring" "idle (no device open) — nothing to check"
fi

# 4. the DAC must never be starved while a stream runs — the loudest silent fault
if pactl list short sink-inputs 2>/dev/null | grep -q .; then
  MIN=999999999; MAX=0; BAD_STATE=0; N=0
  for i in $(seq 1 120); do
    S=$(cat "$PCM/status" 2>/dev/null)
    D=$(printf '%s\n' "$S" | awk -F: '/^delay/{gsub(/ /,"",$2); print $2}')
    ST=$(printf '%s\n' "$S" | awk -F: '/^state/{gsub(/ /,"",$2); print $2}')
    [ "$ST" != "RUNNING" ] && BAD_STATE=$((BAD_STATE + 1))
    if [ -n "${D:-}" ]; then
      N=$((N + 1))
      [ "$D" -lt "$MIN" ] && MIN=$D
      [ "$D" -gt "$MAX" ] && MAX=$D
    fi
    sleep 0.05
  done
  FLOOR=$(( ${PER:-1024} ))
  if [ "$N" -gt 20 ] && [ "$MIN" -ge "$FLOOR" ] && [ "$BAD_STATE" -eq 0 ]; then
    ok "dac-feed" "delay ${MIN}..${MAX} frames over ${N} polls, never below one period, always RUNNING"
  else
    bad "dac-feed" "delay ${MIN}..${MAX}, ${BAD_STATE} polls not RUNNING (starvation = crackle)"
  fi
else
  say "dac-feed" "no stream playing — play something and re-run"
fi

# 5. xruns, straight from pipewire
if command -v pw-top >/dev/null; then
  ERRS=$( { timeout 4 pw-top -b -n 2 2>/dev/null; } | awk '$1 ~ /^[RIS]$/ && NF>10 {s+=$9} END {print s+0}')
  [ "${ERRS:-0}" -eq 0 ] && ok "xruns" "0 across the graph" || bad "xruns" "${ERRS} error(s) reported by pw-top"
fi

# 6. the player's own queue — dry queue is the other face of starvation
TL=/tmp/kmedia-timing.log
if [ -r "$TL" ]; then
  AQ=$(grep -a ' HB ' "$TL" 2>/dev/null | tail -20 | sed -n 's/.*auq=\([0-9]*\).*/\1/p' | sort -n | head -1)
  PK=$(grep -a ' HB ' "$TL" 2>/dev/null | tail -20 | sed -n 's/.*pkq=\([0-9]*\).*/\1/p' | sort -n | head -1)
  if [ -n "${AQ:-}" ] && [ "$AQ" -gt 0 ]; then
    ok "player-queue" "auq min ${AQ}, pkq min ${PK:-?} over the last 20 heartbeats"
  else
    bad "player-queue" "audio queue hit 0 (auq=${AQ:-?}) — the writer is up against the wall"
  fi
else
  say "player-queue" "no timing log (player not started with KMEDIA_TIMING=1)"
fi

# 7. content: 4 s of the sink monitor, sample-domain scan
if pactl list short sink-inputs 2>/dev/null | grep -q .; then
  TMP=$(mktemp /tmp/audiovrfy.XXXXXX.raw)
  timeout 4 parec --device="$(pactl get-default-sink).monitor" --format=float32le \
       --rate=48000 --channels=2 --raw --file-format=raw "$TMP" 2>/dev/null
  if [ -s "$TMP" ]; then
    OUT=$(python3 /home/dad/dev/KidulWM/tools/audio-raw-scan.py "$TMP" --seconds 4 2>/dev/null)
    case "$OUT" in
      *"clean content"*) ok "monitor-samples" "$(printf '%s\n' "$OUT" | head -1 | sed 's/.*raw: //')" ;;
      *) bad "monitor-samples" "$(printf '%s\n' "$OUT" | sed -n 2,3p | tr '\n' ' ')" ;;
    esac
  else
    bad "monitor-samples" "capture failed"
  fi
  rm -f "$TMP"
else
  say "monitor-samples" "no stream playing"
fi

echo
if [ "${1:-}" = "--sweep" ]; then
  # 8. THE GAIN LAW IN FORCE: a software volume change must NOT move the codec amp.
  #    This is the regression gate for the volume-change crackle: as long as
  #    `pactl set-sink-volume` walks the ALC295 amp, every press is a step in gain
  #    at the codec. With api.alsa.soft-mixer the amp never moves.
  if [ -n "${MASTER:-}" ]; then
    pactl set-sink-volume @DEFAULT_SINK@ 70% >/dev/null 2>&1; sleep 0.35
    AFTER=$(amixer -c "$CARD" sget Master 2>/dev/null | awk -F'[][]' '/Playback/ && /\[/ {print $2; exit}')
    pactl set-sink-volume @DEFAULT_SINK@ 100% >/dev/null 2>&1
    if [ "$AFTER" = "100%" ]; then
      ok "gain-stage" "software volume: amp stayed 100% while the sink read 70%"
    else
      bad "gain-stage" "sink 70% moved the codec amp to ${AFTER:-?} — soft-mixer not in force (volume-change crackle)"
    fi
  fi
fi

[ "$FAIL" -eq 0 ] && echo "VERDICT: PASS — the music path is in the state we want." \
                  || echo "VERDICT: FAIL — do not call it fixed."
exit "$FAIL"

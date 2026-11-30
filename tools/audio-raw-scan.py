#!/usr/bin/env python3
"""audio-raw-scan.py — sample-domain check of a raw interleaved f32 stream.

Answers the question the DAC-occupancy trace cannot: is the CONTENT clean?
A click train, a gap or a clip shows here while the pacer looks perfect.

Make the raw file with the player's own settings, e.g.:
  ffmpeg -v error -y -i IN.flac \
    -af "aresample=48000:resampler=soxr:precision=33:cheby=1" \
    -f f32le -acodec pcm_f32le -ac 2 out.raw
  ./audio-raw-scan.py out.raw --rate 48000 --channels 2 --seconds 120

Stdlib only (numpy is not installed on the host python).
"""
import argparse
import array
import sys


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("path")
    ap.add_argument("--rate", type=int, default=48000)
    ap.add_argument("--channels", type=int, default=2)
    ap.add_argument("--seconds", type=float, default=120.0,
                    help="window to scan from the start (0 = whole file)")
    ap.add_argument("--zero-ms", type=float, default=10.0,
                    help="report zero-runs at least this long")
    ap.add_argument("--delta", type=float, default=0.5,
                    help="report sample deltas at least this big")
    a = ap.parse_args()

    nbytes = int(a.rate * a.channels * 4 * a.seconds) if a.seconds else None
    with open(a.path, "rb") as f:
        data = f.read(nbytes) if nbytes else f.read()
    s = array.array("f")
    s.frombytes(data)
    if sys.byteorder == "big":
        s.byteswap()
    ch = s[0::a.channels]  # channel 0 is enough for these checks
    if not len(ch):
        print("empty stream")
        return 1

    # A capture always starts before playback, so the head is silence that is
    # NOT a fault. Trim it before counting gaps and report how much was trimmed.
    first = 0
    while first < len(ch) and ch[first] == 0.0:
        first += 1
    lead_in = ch[:first]
    body = ch[first:] if first < len(ch) else ch

    peak = 0.0
    over = 0
    for v in ch:
        av = -v if v < 0 else v
        if av > peak:
            peak = av
        if av > 1.0:
            over += 1

    min_zero = max(1, int(a.rate * a.zero_ms / 1000.0))
    runs = 0
    longest = 0
    cur = 0
    for v in body:
        if v == 0.0:
            cur += 1
            if cur > longest:
                longest = cur
        else:
            if cur >= min_zero:
                runs += 1
            cur = 0
    if cur >= min_zero:
        runs += 1

    maxd = 0.0
    clicks = 0
    prev = body[0]
    for v in body[1:]:
        d = v - prev
        if d < 0:
            d = -d
        if d > maxd:
            maxd = d
        if d >= a.delta:
            clicks += 1
        prev = v

    print(f"{a.path}: {len(ch)/a.rate:.1f}s  peak={peak:.4f}  samples>1.0={over}"
          f"  lead-in-trimmed={len(lead_in)/a.rate*1000:.0f}ms")
    print(f"  zero-runs>={a.zero_ms:g}ms: {runs} (longest {longest/ a.rate*1000:.1f}ms)")
    print(f"  max|delta|={maxd:.4f}  deltas>={a.delta}: {clicks}")
    print("  verdict: clean content" if not (over or runs or clicks)
          else "  verdict: the SAMPLES carry the fault — do not blame the pacer")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

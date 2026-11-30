#!/usr/bin/env python3
"""ksd-audio-tap-report.py — read the KSD sample capture and say what is IN it.

kushd-ksd-audio-tap records 8 s of the analog sink's monitor as raw INT32LE
(3,072,000 B). This reports the facts an occupancy trace cannot see:

  peak / clipped samples   — is the content above full scale (hard clip at the
                             S32 DAC conversion) or comfortably below it
  gap train                — exact-zero runs >= 10 ms: the pacer starved
  click train              — sample-to-sample jumps >= 0.5: a discontinuity
  DC offset                — a biased stream thumps and eats headroom
  L/R relationship         — identical (mono-folded) or inverted channels are
                             audible as "hollow / inside the head" while every
                             register and every graph counter reads clean

Usage:  ksd-audio-tap-report.py /mnt/ksd/var/log/ksd-audio-tap.f32
        ... --float   (if the tap was ever switched to f32le)
"""
import argparse
import array
import math
import sys

FULL = 2147483648.0


def scale(path, as_float):
    raw = open(path, "rb").read()
    n = len(raw) // 4 * 4
    if as_float:
        a = array.array("f")
        a.frombytes(raw[:n])
        return [float(x) for x in a], n
    a = array.array("i")
    a.frombytes(raw[:n])
    return [x / FULL for x in a], n


def runs(vals, chans, pred):
    """Longest run of frames where pred is true for all channels, in frames."""
    longest = 0
    cur = 0
    for f in range(0, len(vals) // chans):
        base = f * chans
        if all(pred(vals[base + c]) for c in range(chans)):
            cur += 1
            if cur > longest:
                longest = cur
        else:
            cur = 0
    return longest


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("path")
    ap.add_argument("--channels", type=int, default=2)
    ap.add_argument("--rate", type=int, default=48000)
    ap.add_argument("--float", action="store_true", help="capture is f32le, not int32le")
    ap.add_argument("--zero-ms", type=float, default=10.0)
    ap.add_argument("--delta", type=float, default=0.5)
    args = ap.parse_args()

    vals, nbytes = scale(args.path, args.float)
    ch = args.channels
    frames = len(vals) // ch
    if frames == 0:
        print(f"{args.path}: EMPTY or unreadable ({nbytes} B) — the tap never ran")
        return 2

    peak = max(abs(v) for v in vals)
    clipped = sum(1 for v in vals if abs(v) >= 0.999)
    dc = sum(vals) / len(vals)
    dmax = 0.0
    dover = 0
    for i in range(ch, len(vals)):
        d = abs(vals[i] - vals[i - ch])
        if d > dmax:
            dmax = d
        if d >= args.delta:
            dover += 1
    zero_run = runs(vals, ch, lambda v: v == 0.0)

    left = vals[0::ch]
    right = vals[1::ch] if ch > 1 else left
    same = sum(1 for a, b in zip(left, right) if a == b)
    inv = sum(1 for a, b in zip(left, right) if a == -b and a != 0.0)
    num = sum(a * b for a, b in zip(left, right))
    den = math.sqrt(sum(a * a for a in left) * sum(b * b for b in right))
    corr = num / den if den else 0.0

    secs = frames / args.rate
    print(f"{args.path}")
    print(f"  {secs:.3f}s @{args.rate}Hz x{ch}   {nbytes} B   format={'f32le' if args.float else 'int32le'}")
    print(f"  peak            {peak:.6f}  ({20*math.log10(peak) if peak else -999:+.2f} dBFS)")
    print(f"  samples >=0.999 {clipped}" + ("   <-- HARD CLIPPING" if clipped else ""))
    print(f"  DC offset       {dc:+.6f}")
    print(f"  max |delta|     {dmax:.6f}   deltas>={args.delta}: {dover}" +
          ("   <-- CLICK TRAIN" if dover > frames // args.rate else ""))
    print(f"  longest zero run {1000.0*zero_run/args.rate:.2f} ms" +
          ("   <-- GAP (pacer starved)" if 1000.0 * zero_run / args.rate >= args.zero_ms else ""))
    if ch > 1:
        print(f"  L/R correlation {corr:+.6f}   identical={same}/{frames} inverted={inv}")
        if same == frames:
            print("     <-- MONO: one channel's data on both, nothing is stereo")
        elif inv > frames * 0.9:
            print("     <-- CHANNELS INVERTED: cancels in the room, hollow on phones")

    faults = []
    if clipped:
        faults.append("clip")
    if dover > frames // args.rate:
        faults.append("clicks")
    if 1000.0 * zero_run / args.rate >= args.zero_ms:
        faults.append("gap")
    if ch > 1 and (same == frames or inv > frames * 0.9):
        faults.append("channel")
    if abs(dc) > 0.01:
        faults.append("dc")
    print("  verdict: " + ("SAMPLE FAULT — " + ", ".join(faults) if faults
                           else "samples clean (no clip, no click train, no gap, stereo intact)"))
    return 0


if __name__ == "__main__":
    sys.exit(main())

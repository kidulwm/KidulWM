# LAW: audio output — THE PRIVATE LINE

Status: LOCKED 2026-11-30 (Barticus, in the room, at the bench).
Scope: every KSD box — the laptop, the TV, a phone, anything we ship.
Related: `host-parity.md` (mechanism delta), `../ksd-rootfs/README.md` (the drop-in),
`ksound/docs/law/sound.md` (the floor — who is allowed to be heard at all).

## The law

1. **One analog path, two pins.** On the ALC295 the headphone jack (pin 0x21) and the
   internal speakers (pin 0x14) are fed by the SAME DAC (0x02) and the SAME playback PCM
   (`hw:0,0`). There is no separate "headphones sink" and there must never be one — a hw
   PCM opens once, so a second adapter on `hw:0,0` fights the first.
2. **The speakers are the default.** Sound comes out of the laptop with nothing plugged in.
3. **Headphones are a REQUEST FOR PRIVACY, not a second output.** Inserting a jack
   *cuts the speakers*. Unplugging restores them. The two are NEVER live together.
   A user puts headphones in to make a call or music private; if the speakers stay
   live, everyone else in the room hears it while the user believes the sound is
   theirs alone. That is the failure this law exists to prevent.
4. **The TV is the HDMI sink's job.** Never feed a TV from the analog pins and never
   disable the private line to get "both at once" on a bench. If a TV needs sound it
   gets an HDMI sink (`hw:0,3`); the analog path stays a personal-output path.
5. **INTERIM 2026-11-30 10:43 AEST — JACK ONLY.** Until the TV lands and its sound rides
   the HDMI sink (clause 4), the analog path runs the headphone jack ALONE: the speaker
   pin (0x14) is held MUTED and does not come back. Barticus's words, at the bench:
   *"speaker down jack only — because I have no way to turn the laptop sound down"* — the
   volume that reaches KSD reaches the JACK and nothing else, so a second live output is
   one that is stuck at 100%. An output you cannot turn down is not an output, it is a
   nuisance. This clause is **SUPERSEDED, not amended**, on the day the TV's HDMI audio
   is live; it never becomes the permanent design.

6. **INTERIM PROBE — GAIN PARITY (boot-scoped, 2026-11-30 11:43 AEST).** The analog path
   runs at **Master 77 = −7.50 dB** instead of unity until the next boot answers one
   question. Barticus asked the right thing: *did the gain get increased after the
   double-play era that sounded good?* **No — it is unity there and unity here.** Git says
   it plainly: `ksd-mixer-init` at ccf7a12 (2026-11-27) set Master/Speaker/Headphone/PCM
   `100% unmute`; the 12 s jack hold at cb58b54 re-asserted the same four at 100% every
   second and wrote down why ("Hardware stays pinned at unity on purpose: ksound is the
   only loudness governor"); the image's own full-chain proof recorded `wpctl status` →
   analog sink `[vol: 1.00]`; and every audiocensus on the drive reads Master
   `87 [100%] [0.00dB] [on]`. What was never true on KSD is **headroom**: the host
   reference (2026-11-30, `pactl list sinks`) sits at 75% / −7.47 dB, so KSD plays 7.5 dB
   hotter than the box it is compared to, with nothing anywhere to attenuate it — the very
   complaint clause 5 was written around.
   **The probe holds that 7.5 dB back at the codec** (Headphone stays at unity, so clause
   5's mechanism is untouched and the jack is still the only live pin).
   **What it decides:** level-dependent grit — clipping of the transients — disappears at
   −7.5 dB. Contact noise in the jack, a mis-tuned ALSA adapter and a pacer fault do not
   depend on level and survive the probe unchanged. Acceptance is the ear, and the subject is
   the whole recording — the drum skin is only its canary, as below.
   **Rollback:** `amixer -c0 sset Master 100% unmute` in `ksd-mixer-init`, and this clause
   is struck. One boot answers it; do not let it become the permanent design.

## The mechanism (as built, 2026-11-30 — CORRECTED the same day)

`ksd-mixer-init` runs before pipewire, prints the mixer first (that print is the
evidence), then: **Master at the interim PROBE level (clause 6: 77 = −7.50 dB; it was
unity before 2026-11-30 11:43)**, Headphone 100% unmute, **Speaker 0% mute** (clause 5),
and `Auto-Mute Mode` = Disabled last so nothing can hand the speakers back mid-session.
The codec's own scale is 0–87 in exact 0.75 dB steps (87 = 0.00 dB, 0 = −65.25 dB), so 77
is −7.50 dB — the probe value is arithmetic, not a guess, and the boot's own `--- after:`
print carries it.

**CORRECTION (2026-11-30 10:04 boot, read off the drive).** This section previously said
the codec's own `Auto-Mute` was the switch and called it "the one piece of audio policy
that is CORRECT by hardware". On this box that is false, and it is measured:

- `amixer -c0 cget "Headphone Jack"` → `Wrong control identifier`. There is **no jack
  kcontrol**. The generic parser does not build one here.
- With `Auto-Mute Mode` = `Enabled`, the 9.48 s audiocensus still shows pin 0x14
  (Speaker) and pin 0x21 (HP Out) both at `[0x00 0x00]` — unmuted, 0 dB, **together**.
  `Enabled` switches nothing.

So the private line is **UNIMPLEMENTED** on the generic parser, not merely unruly. It
needs a real codec driver (ALC269/295, built in — see the audio docket), and until then
clause 5 is the only honest way to keep one output silent.

Why the codec and not a daemon: `hda_generic` *would* implement Auto-Mute on unsol jack
events, needing no udev, no ACP, no session bus and no process of ours — which is why it
is still the right destination. It just is not what is running today.

**Retired:** the 12-second "jack hold" in `pipewire-session` that force-set
`Auto-Mute Mode` *Disabled* so the jack and the speakers played simultaneously. It
existed to beat ACP re-applying its own route ~40 ms after init — but ACP only owns the
card when a udev-enumerated device exists, which KSD does not have. With the drop-in
declaring the sinks, nothing but `ksd-mixer-init` touches the mixer, so the hold had
become a daily violation of clause 3.

## The sink layer is a PRECONDITION of this law

`/etc/pipewire/pipewire.conf.d/10-ksd-alsa.conf` declares the analog and HDMI sinks
through the adapter factory because this image's only ALSA enumerator is
`api.alsa.enum.udev` and KSD has no udev.

**It must stay ON for as long as udev is absent.** On 2026-11-30 it was found named
`.parity-off`: it had been switched off as a deliberate *experiment* (prove that
wireplumber builds the card from udev), and when the udev rig was stripped out of the
image the experiment's precondition died while the experiment stayed in place. Result:
zero Audio/Sink nodes, every stream parked on `auto_null`, silence at any volume, and
three good mixer controls read as "we muted too many things". The mixer had not been
touched at all.

**Rule:** an experiment that disables a working layer carries its own rollback and the
rollback is triggered by ANY change to its precondition — especially the removal of the
thing it was meant to prove. Leaving it is not neutral; here it was total silence.

## If jack detection ever lies

The generic codec parser was believed to build the jack kcontrol without reporting it to
ACP. It builds **neither the kcontrol nor the Auto-Mute logic on this box** — the control
is simply absent (`Wrong control identifier`), so there is nothing to poll and nothing to
trust. Do not add a polling mixer daemon for it: a killed speaker pin is a pin, and clause
5 holds it down without anyone watching. The witness that answers this at every boot is
`--- after: Headphone Jack (detection)` in `/var/log/kushd-mixer.log`; the day it prints a
real control instead of that error, a codec driver has landed and clauses 3 and 5 get
re-read together.

## Acceptance — the ear is the instrument, and the subject is the RECORDING

A clean log is not a pass. It proves the path; it says nothing about the sound. On
2026-11-30 a boot read healthy by every measurement we own — S32_LE at 48 kHz, pcm
`RUNNING`, delay 3241-3962 frames = 67.5-82.5 ms of DAC occupancy, 46,458 frames/s on a
48 k clock, no xrun — and Barticus called it awful, and was right. Measurement cannot fail
a claim it was never given the resolution to see, so the graph dump is evidence about
plumbing, never a verdict.

**The target, in his words (2026-11-30 11:58 AEST, at the bench):** *"the full spectrum of
what the artist produced"* — the actual recorded sounds, all of them, *"not a
representation of what sound it should be."* Other systems sound like an interpretation;
KSD, when it is right, sounds like the recording. That is the ambition and it is a claim
about FIDELITY, not taste — no voicing, no character, no loudness curve, no dead weight on
the stack, because a stage that adds character is a stage that takes the artist's away.

The drum skin is the **canary, never the goal**. When the chain is honest the first thing he
noticed was that the drums "became real". That scrape is broadband and transient — its
texture lives in the top octaves, roughly 4-16 kHz — and it is the first thing any
arithmetic in the chain eats. Resampling, a lossy source, a 2 ch fold of 6 ch, a lowpass, a
low-bitrate encode, a quiet software volume in the wrong bit depth, or one link converting
float to integer badly will all take it before they take anything you can name. So read it
as an indicator light: a missing scrape says something downstream is doing arithmetic it
should not. A present scrape certifies only that nothing obvious was eaten — it does not
certify that the whole recording came through. The verdict is still the ear, on the whole
record.

**The objective witness, when the ear wants a second opinion** (2026-11-30, kplayd's own
chain measured against the source — octave-band RMS over 20-60 s of "Moving Forward" and
"SacredSignal", the identical `aresample=resampler=soxr:precision=33:cheby=1` the player
uses):

    63 Hz -0.00   125 -0.00   250 -0.00   500 -0.00   1k -0.00
      2k  -0.01    4k -0.03    8k -0.08   12-16k +0.53   10-20k +0.63
    peak: -9.347 dB in, -9.347 dB out      (second track: -3.150 in, -3.152 out)

i.e. decode -> swr -> float is transparent to within a tenth of a dB through 8 kHz and
within about 1 dB across the audible top. **Our code does not interpret the recording.**
When the sound is wrong it is wrong AFTER that point — the sink, the graph, the codec's
analog stage, the jack — and looking upstream of the sink is looking in the wrong place.

Corollary, and it cuts both ways: once an ear has been calibrated by real clarity, every
degradation is magnified. A listener who can now hear the scrape will hear every loss. That
is not a complaint to be managed — it is the finest instrument on the bench, and on
2026-11-30 it was the only one that caught a boot our logs called healthy.

## Granny mode (pending — the polish that retires clause 5)

The box should choose the output nobody has to choose: HDMI if a TV is on it, the jack if
something is plugged in, the internal speakers otherwise. That is what "just work for
Granny" means for audio, and it is the only thing that supersedes clause 5 properly — it
needs jack detection, which needs the codec driver built in (see the audio docket). Until
then clause 5 holds the speakers down and the user plugs into the jack. No menu, no
settings, no "select output device": a box that asks is a box that has already failed.

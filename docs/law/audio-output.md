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
5. **INTERIM 2026-11-30 10:43 AEST — JACK ONLY. SUPERSEDED 15:40 the same day
   (see clause 8).** It ran the analog path with the speaker pin (0x14) held MUTED and
   `Auto-Mute Mode` forced Disabled, because the volume that reaches KSD reaches the JACK
   and nothing could attenuate the speakers independently. The words, at the bench:
   *"speaker down jack only — because I have no way to turn the laptop sound down"*.
   It was the right call on the mechanism we believed in at 10:43 (no jack detection),
   and it was WRONG on the consequence, measured at 15:19: pulling the jack played into a
   dead pin — our own clamp, held for the whole session, with the DAC still clocking.
   Clause 3 has no exemption: unplugging RESTORES the speakers.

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
   **ANSWERED AND STRUCK — 2026-11-30 15:19.** Barticus heard music at −7.50 dB and it was
   still awful, so the grit is **not** clipping and not level-dependent; contact noise in the
   jack, a mis-tuned adapter and a pacer fault were all that was left, and clauses 7 and 8
   with them. Rollback performed in the same session: `Master 100% unmute` is back in
   `ksd-mixer-init`. A probe that has answered is a probe that goes away.

7. **THE RATE IS THE SOURCE'S RATE (CUT 2026-11-30 14:40 AEST, at the bench).**
   Music sounded awful and films sounded clean, and the ONLY difference between them was
   arithmetic we added ourselves: the player opened every stream at a hardcoded 48000
   (`OUTPUT_SAMPLE_RATE`) and swresample converted anything that was not already there,
   while the sink drop-in pinned `audio.rate = 48000`. A film (48k) crossed that as a
   no-op; the one 44.1k thing on the box — music — was converted, every time, and nobody
   declared it. Barticus: *"we just present what is actually there & don't mess with it …
   be friendly to the have-nots that produce a lower quality, & be ready & waiting for the
   pure sound when something has it."* So:
   - The player opens its stream at **the source's own rate** and builds swresample with
     out rate == in rate: format and channel layout only, never the clock.
   - The sink takes the clock of what is playing. **No rate is pinned in the drop-in.**
     The graph's allowed set is the LINKED DAC's own claim — `hw:0,0` advertises exactly
     `RATE: [44100 48000]`, so that is the list (`05-ksd-clock.conf`). When the HDMI sink
     is the driver, the list becomes the panel's EDID LPCM rates.
   - A "have not" (22.05k, 8k, a phone note) is still played — at its own rate, never
     dressed up. If the DAC cannot run that rate, the conversion is the SINK's business
     and happens once, there.
   - A proper source flows through untouched. That is the zero-copy claim: no stage
     between the decoder and the DAC is allowed to have an opinion about the clock.
   - **WITNESS (the one that counts):** `/proc/asound/card0/pcm0p/sub0/hw_params` while a
     file plays — `rate: 44100` for a 44.1k recording, `48000` for a film. Before this
     cut both read 48000; that was the fingerprint of the hop. The player's own open line
     now carries it too: `[player] audio out 2ch (sink 2ch via edid, source 2ch) @44100Hz`.
   - Do NOT "fix" a later glitch by putting a rate back in the player or the drop-in. If
     something needs a different clock, the source already knows it.
   - **ANSWERED AND STRUCK — 2026-11-30 16:05 AEST (one boot after the cut, reverted the same hour).**
     Clause 7 was drafted from the wrong half of a true observation. Films clean + music awful was
     real, but the differing variable was never "arithmetic we added ourselves" — it was the
     RESAMPLER'S PRECISION. The blueprint player had already fixed it (`soxr`, `precision 33`,
     `cheby 1` for the irrational 48/44.1 ratio, with the reason written in the code: 44.1→48 at the
     default 28 aliases on bright material). Clause 7 deleted that fix and moved music onto a
     44100 DAC clock — a path the box NEVER ran in the era Barticus remembers as perfect. Result,
     measured on the 15:43 boot: films great (48k in, 48k out — clause 7 is a no-op for them),
     music still horrible (44.1k, now natively). The cut was also DEPLOYED AS AN UNCOMMITTED PLAYER
     BINARY (kmedia dirty tree, 14:38, backup `kplayd.pre-sourcerate`) while the ledger claimed the
     player was unchanged. **A cut that requires a binary the repo does not contain is not a cut.**
     Reverted: blueprint `kplayd` (sha f4c91840…) + `audio.rate = 48000` pinned back in
     `10-ksd-alsa.conf` (sha 1949f2f0…), `05-ksd-clock.conf` parked.
     What SURVIVES from this clause, and is now the rule: **the DAC's clock is the SINK's decision,
     and a box is only proven at the clock it was proven at.** Do not send a stream class down a
     rate path the reference never ran on the strength of a theory about honesty. Witness stays the
     same (`hw_params`): the next boot must read `rate: 48000` for BOTH a FLAC and a film.

8. **THE CODEC SWITCHES, OURS DOES NOT (2026-11-30 15:40 AEST, at the bench).** The private
   line is the ALC295's own Auto-Mute, `Enabled`, with the speaker held at unity — never a pin
   we hold down. Jack detection is REAL on this image and has been since the vendor driver
   landed (`snd_hda_codec_alc269` + `ALC295: picked fixup for PCI SSID 1025:1534`,
   `hp_outs=1 (0x21)`, `input: HDA Intel PCH Headphone`, and node 0x21
   `Unsolicited: tag=01, enabled=1`). It needs no udev, no ACP, no daemon and no process of
   ours: the driver mutes the speaker pin on insert and restores it on removal, in-kernel,
   while the PCM stays open — so the stream never re-routes and the speakers are live the
   instant the plug leaves. Barticus, this session: *"the laptop should play ASAP after the
   jack is pulled"*. Witness at every boot: `--- after: Headphone Jack (detection)` must print
   `numid=15 … values=off/on`, and `kushd-streamwatch.log` prints a change-only `PIN` line
   whenever the speaker pin moves (`0x80` = cut, `0x00` = restored).

## The mechanism (as built, 2026-11-30 — CORRECTED the same day)

`ksd-mixer-init` runs before pipewire, prints the mixer first (that print is the
evidence), then: **Master / Headphone / PCM / Speaker all `100% unmute`** (hardware at
unity — clause 6 is struck, ksound governs), and `Auto-Mute Mode` = **Enabled** LAST, so
the codec owns the private line (clause 8). The codec's own scale is 0–87 in exact
0.75 dB steps (87 = 0.00 dB, 0 = −65.25 dB) — arithmetic, not a guess, and the boot's own
`--- after:` print carries it. The speaker is unmuted BEFORE automute is enabled: the
driver restores the pin's stored amp on removal, so enabling it while the pin was muted
would have restored a muted speaker.

**CORRECTION (2026-11-30 10:04 boot) — and CORRECTION OF THE CORRECTION (15:19).** The
10:04 note this replaces was built on two measurements, and the FIRST of them was the
instrument, not the box:

- `amixer -c0 cget "Headphone Jack"` → `Wrong control identifier` was read as "there is no
  jack kcontrol". **False, and reproducible on the host:** a bare name defaults to
  `iface=MIXER`, so a CARD jack control is never found that way. The correct form answers on
  the same box — `amixer -c0 cget iface=CARD,name="Headphone Jack"` → `numid=15 … values=on`.
  The control existed the whole time. A law sentence ("the control is simply absent") was
  written on that error; it is struck here.
- With `Auto-Mute Mode` = `Enabled`, the 9.48 s audiocensus showed pins 0x14 and 0x21 both
  at `[0x00 0x00]`. That reading is real but it was taken on the **generic** parser, which
  had no jack to automute on. The vendor driver (`snd_hda_codec_alc269` + the Acer fixup,
  `hp_outs=1 (0x21)`, `Unsolicited: tag=01, enabled=1`, jack input device present) landed
  later the same day, and `Enabled` was never re-tested under it — until clause 8.

Witness rule this cost us: **before declaring a control absent, try both forms** — bare
name and `iface=CARD,name=…` — and try it on a box that is known good. A missing control and
a malformed query print the same sentence.

Why the codec and not a daemon: the codec *does* implement Auto-Mute on unsol jack events,
needing no udev, no ACP, no session bus and no process of ours — which is why it was always
the right destination, and, since the driver landed, what is actually running.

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

The witness that answers this at every boot is `--- after: Headphone Jack (detection)` in
`/var/log/kushd-mixer.log`, and it must be asked with its interface:
`amixer -c0 cget iface=CARD,name="Headphone Jack"` → `numid=15 … values=off` (nothing
plugged) or `values=on`. The bare-name form errors on a box that HAS the control, so a
`Wrong control identifier` from it says nothing about the codec — that mistake cost a law
sentence on 2026-11-30 and is recorded above.

Do not add a polling mixer daemon. The codec already owns this: auto-mute runs on the
kernel's own unsolicited jack events (node 0x21, `Unsolicited: tag=01, enabled=1`) with no
udev, no ACP and no process of ours. If a boot's `PIN` lines show BOTH pins live with
phones in, the driver's automute is not wired for this variant and the fix is a watcher on
the jack input device (`/dev/input/event*`, `SW_HEADPHONE_INSERT`, the device is
`input15` / "HDA Intel PCH Headphone") — one event source, never a poll loop.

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
Granny" means for audio. Jack detection landed with the vendor codec driver (clause 8), so
the analog half — jack cuts speakers, unplugging restores them — is now the codec's job and
needs nothing from us. What is still missing is the HDMI half: choosing between hw:0,0 and
hw:0,3 by what is actually attached, which is the HDMI sink's docket. No menu, no settings,
no "select output device": a box that asks is a box that has already failed.

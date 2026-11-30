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

## The mechanism (as built, 2026-11-30 — CORRECTED the same day)

`ksd-mixer-init` runs before pipewire, prints the mixer first (that print is the
evidence), then: Master 100% unmute, Headphone 100% unmute, **Speaker 0% mute**
(clause 5), and `Auto-Mute Mode` = Disabled last so nothing can hand the speakers back
mid-session.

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

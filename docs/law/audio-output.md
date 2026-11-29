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

## The mechanism (as built, 2026-11-30)

`ksd-mixer-init` runs before pipewire and sets Master / Speaker / Headphone / PCM to
unity, then sets **`Auto-Mute Mode` = Enabled as its LAST act** — after Speaker is
unmuted, so the codec re-evaluates the jack and hands the speakers off if phones are
already inserted.

Why the codec and not a daemon: `hda_generic` implements Auto-Mute itself on the
codec's unsol jack events. It needs no udev, no ACP, no session bus and no process of
ours — so it cannot be raced, cannot be forgotten at boot, and cannot die. The jack
switch is the one piece of audio policy that is CORRECT by hardware.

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

The generic codec parser builds the jack kcontrol and the Auto-Mute logic, but it does
not report jack state to ACP. If a boot shows phones in and Speaker still `[on]`, the
codec's detection is not firing: that is a `kdevd` job (device events are kdevd's
domain, `kdevd.md`), not a reason to add a polling mixer daemon. Evidence lives in
`/var/log/kushd-mixer.log` — `--- after: Headphone Jack (detection)` is the line that
answers it.

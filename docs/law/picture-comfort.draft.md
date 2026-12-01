# LAW — the picture is PASSTHROUGH; the only comfort transform is at the OUTPUT

Status: DRAFT, awaiting freeze — Barticus rulings taken 2026-12-01.
Supersedes: nothing. Kills the "picture modes" idea before it was ever built (see §8).

law it must reconcile to: docs/law/fullscreen.md (curtain + fade, the anti-flash), users-home.md §7
(chrome layer), kplay.md (who asserts playback), ownership.md (kplayd is SHARE HOUSE, we are not it),
law/scope.md (we never grade a master).

## 0. The words that made this design

  Barticus 2026-12-01: "we respect the makers decisions in AV & we present 'as it was intended'
  no BS ... the sound is a perfect example 'any thing you do to it Actually downgrades the quality'
  all we want to do is 'not hurt grannys eyes from a long session'"

  "are we making a mistake trying to copy what would only downgrade what the producer intended?
  & a night mode or 2 is all the is needed to save the eyes"

  "'remove night mode when kplayd is playing a movie BUT TV im not sure if id still want to drop
  the whites down i think is better for sitting on the couch watching TV for a couple hours' ...
  'the default is pure for playback' & night for the rest"

  "i like permanent night mode as i really really hate the flashes of white anywhere ... but i am
  not everyone & if a screen is outside 'then night mode would want to be off full time'"

  "we will need settings the user can change ... we dont need to have a rigid setting, as it is
  just the lamp, we give it a dial ... any % that suits the users eyes becomes the new default ...
  we just need to remember what they set it to & give that to them every time"


  On notices: "no notifs needed" — silence, always (§6).

## 1. The picture path is PASSTHROUGH. There are no picture modes.

  Between kplayd's decode and the composite there is NOTHING. No sharpening, no smoothing, no
  frame-rate conversion, no colour temperature, no contrast curve, no black lift, no ambient-sensor
  re-grade, no "cinema" preset. The decoded pixels are the pixels.

  WHY, in the house's own terms: every picture mode except Filmmaker Mode ADDS something, and the
  industry's answer to "mellow" (Filmmaker Mode) works by SUBTRACTION — no smoothing, correct
  aspect, untouched colour and frame rate, metadata respected. We can take the position the
  manufacturers cannot, because they must sell a demo in a shop and we do not: we subtract
  everything. The master is the product.

  Secondary, and independently decisive: an untouched surface can go straight to a plane; any
  transform costs a composite pass every frame and stands between us and HDR metadata passthrough.
  The honest path is also the cheap path.

## 2. The ONE comfort transform, and where it lives

  law: THERE IS NO COMFORT CODE IN THE PICTURE PATH. The comfort transform belongs to the OUTPUT
        stage — the very last step, on the finished composite, after every surface is drawn:
        chrome, curtain, video, all of it.

  It changes LUMINANCE ONLY, never colour:

    LAMP   a scale on the whole output (backlight where the panel has one, pixel drive where it
           does not). Linear. Every relative relationship in the grade survives untouched — the
           maker decided how a shot sits against its neighbours, and that decision is not ours.
           Cost: zero on a panel with real backlight; a final scale otherwise.
    KNEE   optional highlight roll-off above a threshold, for what the lamp alone cannot fix — a
           stadium floodlight, a white web page, a 2am explosion. IDENTITY BELOW THE THRESHOLD;
           only the top of the range moves, and only downward.

  Numbers are PERCENTAGES OF THE PANEL'S PEAK OUTPUT (Barticus ruling 2026-12-01: percent, not
  nits). Percent transfers badly between panels in theory; in practice KSD's playback target is a
  known panel, so percent is the right call — if we ever straddle wildly different peaks, the
  number needs a per-panel floor, and that is a future amendment, not a today problem.

  THE DIAL, NOT A RIGID SETTING. Barticus 2026-12-01: "we dont need to have a rigid setting" as it
  is just the lamp "we give it a dial" ... "we give it a % & any % that suits the users eyes
  'becomes the new default' ... we just need to remember what they set it to & give that to them
  every time 'until they want to try another setting'".

    ONE CONTROL: the LAMP, a percentage the user turns. Range 10-100. Whatever they leave it on is
    the value they get, every boot, on that output, until they move it again. There is no
    confirmation, no "apply", no notice: it is a dial, not a dialog.

    SEEDS, not modes: NIGHT 55% and LONG SESSION 75% are just where the dial starts for a person
    who has not turned it — Granny-friendly defaults, not a taxonomy. Two words in the settings
    surface that set the dial and then get out of the way.

    THE KNEE IS DERIVED: knee = min(100, lamp + 15). One dial, never two, because two free numbers
    can contradict each other — lamp 90 with a ceiling at 60 is a no-op that looks broken, and the
    user has no way to see why. Deriving the ceiling means every position on the dial is a valid,
    monotonic picture. If experience ever shows the +15 relation is wrong, that is an amendment to
    this paragraph, not a second knob bolted on.

    THE DIAL IS THE DEFAULT. This is the whole point: it is the user's own number, remembered —
    not a preset they are pushed back out of at the next boot.

  The comfort transform dims the WHOLE OUTPUT, chrome included. A dim film under a bright face and
  bright pills is worse for the eyes than no dimming at all, and dimming only the video would make
  the chrome flare against it. One lamp, one ceiling, everything under it.

## 3. Precedence

  safety (anti-flash: curtain + fade, unswitchable)
    > comfort (lamp + knee, per output, user-set)
      > nothing else. There is no third stage.

  No comfort setting may disable the anti-flash fade, and the fade is never presented as an
  "effect". A mode may never push past the safety floor — if a user sets lamp 100% and knee 100%,
  the anti-flash still works exactly as today.

## 4. Per-output policy — the setting (user-changeable, three states)

    ALWAYS_ON         night full time (Granny, and Barticus's own screen)
    ON_EXCEPT_MOVIE   DEFAULT: pure for playback, night for the rest
    ALWAYS_OFF        a screen outside, or wherever the owner wants it pure all the time

  Per output: the policy, and the remembered lamp percentage (the knee follows it, §2).

  law: PERSISTENCE MUST KEY ON A STABLE OUTPUT IDENTITY — connector name plus an EDID identity
       hash, never a hotplug index or an enumeration order. A dim lounge panel must not become the
       bright outdoor one because a cable was moved. If the identity cannot be resolved, fall back
       to the seed, never to a value remembered for a different screen.

  law: A PER-OUTPUT POLICY. An outdoor TV and the lounge laptop are different machines in the same
       sense the law already means it; one global setting would force one of them to be wrong.

## 5. Auto-movie is an ASSERTION, and it is invisible

  kplayd asserts the media class on the kplay IPC — it owns the library and already knows the item
  (the card's categories are the same three: .movies, .tv, .music, server.zig:3878). We never infer
  a class from pixels, tone, title or duration: alarms are assertions, not inference.

    class Movie  -> comfort OFF for the duration (pure playback)      [ON_EXCEPT_MOVIE]
    class TV     -> comfort STAYS ON (couch sessions: he still wants the whites down)
    class Music  -> no video surface; nothing to decide

  WHY IT IS INVISIBLE, and this is why it costs us no new code: the compositor already holds BLACK
  while kplayd's surface maps — deck < chrome < curtain < kplay window, fade in over black
  (fullscreen.md, server.zig:29-37). So the comfort change happens WHILE THE SCREEN IS BLACK: no
  step, no flash, no pop. On exit the curtain goes black again and the lamp comes back the same
  way. The anti-white-flash machinery we built for the audience is exactly the window that makes
  the policy change imperceptible. Nothing to invent; place the switch where the ansi already is.

## 6. Silence

  law: NO NOTIFICATION, NO MARQUEE, NO HINT, EVER, for any part of this feature. Barticus 2026-12-01:
       "no notifs needed". The lamp changing is not news. LONG SESSION is a preset of numbers, not a
       nudge, a reminder, or a wellbeing monitor. If someone later proposes a "you have been
       watching for 2 hours" toast, this section is the answer.

## 7. Never

  Never grade a master. Never touch ksound (the mixer is not ours to move; a loudness profile would
  be a ksound recipe or it does not exist). Never adapt to ambient light mid-scene — a moving
  re-grade is worse than a fixed wrong one. Never dim SPORT via chrome policy (widgets retreat, the
  lamp is separate). Never present comfort as an "effect" or a "mode". Never apply comfort to the
  video plane alone.

## 8. Dead before birth, and worth recording

  The "picture modes" table (FAITHFUL / CINEMA / SPORT / GAME) proposed earlier the same day is
  DEAD, killed by the ruling in §1 — CINEMA was the exact mistake this law exists to prevent. What
  survives from it, and lives in the CHROME layer instead: chrome retreats by medium, sport is
  never buried under widgets, the curtain keeps its masking. None of that is a picture setting.

## 9. The proof (this is what makes it law, not a vibe)

  In the frame harness, same rigour as the type floor:

    comfort off     every emitted pixel equals the decoded frame, bit for bit
    night on        every pixel BELOW the knee equals the decoded frame, bit for bit;
                    pixels above the knee differ only downward, monotonically
    lamp only       the whole output is a linear scale: ratios between all pixels preserved
    colour          R=G=B scaling gains identical within 1/255, at every tested setting
    dial            set an arbitrary percentage, restart, and the same output comes back with
                    exactly that number; a different output does not inherit it
    regression      a grading transform anywhere in the picture path fails the build

  The pixel-identity assertion below the knee is the whole promise of this law in one line: the
  frame you are watching is the frame that was mastered, minus its sting.

## 10. Open — implementation notes, not direction

  - kplayd must assert media class on the kplay IPC; confirm the field exists or add it (klink:
    src/ipc/kplay_client.zig, docs/law/kplay.md). Without the assertion, ON_EXCEPT_MOVIE degrades
    to ALWAYS_ON, which is the safe failure.
  - Output-stage implementation point: the compositor has no brightness machinery today (no
    backlight/gamma path in src/); this is new code in the output stage, not in the renderer.
  - Who owns the lamp on the laptop panel (kernel backlight) vs an HDMI TV (CEC/panel) differs per
    output; the law is the same, the driver is not.

# KSD house font — draft

Status: DRAFT, awaiting freeze (type floor already enforced in code; see docket 89). Owner: Barticus. Written 2026-12-01.

## The ruling this draft comes from

Barticus, 2026-12-01: "we are going to make our own font" — a "Granny readable Arial with a
little 'nerd font' flare maybe only on a handful of letters etc like the 'K' for kidul" ...
"I always lean to the nerd fonts, BUT Granny needs it clean & as easily readable at all
scales" ... "I cant see why we couldn't add some other fonts for the kids to play with like
the nerd & fantasque families — just nothing propriatary, like actual Arial, if I am correct,
and that is why we want our own 'tweaked Arial' so we can open source it & put it where ever
we want" ... "What we have on the widgets now looks pretty good for now until we get around
to our own font, which could take a while to get right" ... "as long as open sourced & free
to publish, add a couple fun fonts for the kids while we work on our Granny friendly font."

Three separate decisions are inside that, and they must not be collapsed:

  1. LONG TERM: KSD ships its OWN text face — Arial-shaped, Granny-readable, nerd flare on a
     handful of letters, open licence, publishable anywhere.
  2. NOW: the widgets keep the face they are drawn with today (see §"what is on glass now").
  3. WHILE WE WORK: bundle permissively-licensed fun faces for the kids.

## What is proprietary, and what is not (checked, not assumed)

  Arial                 Monotype. Proprietary. Cannot ship, cannot modify, cannot bundle.
  Helvetica             Monotype/Linotype. Proprietary. Same.
  MS core fonts         Proprietary EULA. Never.
  Arimo (Steve Matteson) Apache-2.0, METRIC-COMPATIBLE WITH ARIAL. Croscore family.
  Liberation Sans        SIL OFL 1.1, metric-compatible with Arial, Reserved Font Name
                        "Liberation" (a modified Liberation must be RENAMED).
  Fantasque Sans Mono    SIL OFL 1.1 (Jany Belluz, 2013-2016).
  Nerd Fonts patched     OFL 1.1 for the patched family; the icon sets inside carry their
                        own permissive licences (see the project's license audit).

So the plan is legal twice over: the Arial SHAPE METRICS come from a font that is openly
published for exactly that purpose, and the name "Arial" never appears in our product.

## Base choice: Arimo, released as OFL under a reserved name

Two credible bases, differing only in the licence we inherit:

  Arimo               Apache-2.0. Modification unrestricted, notices must be kept, includes
                      a patent grant. Nothing stops us from publishing our derivative under
                      OFL — which is what the font world expects to see.
  Liberation Sans     OFL already, but carries an RFN, which we would inherit and have to
                      obey anyway (rename on modification).

Recommendation: base on ARIMO, publish the derived family as SIL OFL 1.1 with Reserved Font
Name "Kidul". OFL is the norm for fonts, is irrevocable, is GPL-compatible, and permits
bundling in GPL software and in commercial products — which matches "free for kids to hack"
and "never closing code" without making the font itself GPL (a font under GPL is legal but is
a needless trap for downstream users; OFL is the friendly choice).
The Arimo Apache-2.0 notices stay in the repository beside the sources, as the licence
requires.

## Design law: clean by default, flare only as a stylistic set

The failure mode to avoid is designing a "characterful" face that quietly costs legibility.
So the face ships in two layers:

  DEFAULT (all of it Granny's): Arial's silhouettes and metrics, unchanged where they matter.
    The readability work happens in places that do not change the alphabet Granny knows:
      - apertures open on a, e, s, c, g — the letters that blur first at 11 px;
      - no hairline weights anywhere in the UI: the lightest weight we ship is the one that
        still holds a 1 px stem at 11 px;
      - sidebearings opened slightly at text sizes, so a line of small text breathes;
      - tabular figures by default (a clock must not jitter when 1 becomes 8);
      - unambiguous I / l / 1 (the `l` gets a short tail — it reads as help, not as decoration);
      - dotless design decisions for 0 stay OUT of the text face: no slash, no dot, because
        for a reader who learned Arial a marked zero looks like a mistake. Mono gets the dot.
      - metrics stay Arial-compatible, so a web page rendered in KSD Text does not reflow
        when it falls back to Arial on someone else's machine. That is the whole point of
        "tweaked Arial" rather than "a new typeface".

  FLARE (opt-in, per-app, never on by default): stylistic sets.
      ss01  K with the Kidul notch — the house mark, used by the logo and by bobPI only
      ss02  l with a taller tail — the identity letter, for headings and the layer
      ss03  alternate a / g — playful, for the kids' surfaces, never for UI prose
      ss04  the nerd-ish brackets and arrows, for terminal and code surfaces
    A stylistic set is why this works: Granny gets clean Arial with nothing unusual in it,
    and the house identity exists in the same file for whoever turns it on. Nothing is
    "designed down" for her and nothing is lost for us.

## Three families, not one; each built once

  KSD Text      the base: UI at 11-17 px. Two masters (Text, Display) in ONE variable font
                with an optical-size axis, plus a weight axis. Display is for the TV layer,
                the shop and campaigns — the same shapes, drawn for 40 px instead of 13.
  KSD Mono      tabular, for terminal, code and the widget numerals. Dotted zero here.
  KSD Icons     a separate glyph font for the moon, tray, weather marks. Icons must NEVER
                live in the text face's default cmap: a codepoint the face does not have is
                how tofu appears, and a tofu box on the userhome is the one thing worse than
                a plain symbol.

## QA, because "readable" is a measurement, not an opinion

  - Size ladder: render the same corpus at 11, 13, 15, 17, 20, 24, 32, 48 against the KSD
    greys (ink 0.86 / dim 0.55) and check each rung for crowding and minimum stem width.
  - Confusables: I l 1 | , O 0 , rn m , cl d , 5 S , 8 B at 11 and 13 px.
  - The Granny test, at the end, and it overrides every metric above: print a page, read it
    at 50 cm, in the room the TV lives in. If she squints, the font is wrong.
  - The harness already exists in spirit: `zig build kwidget-test` renders real panels and
    asserts on pixels. The font QA gets the same treatment — a renderer, a corpus, a report,
    no compositor.

## THE TYPE FLOOR — "Granny sized, or silent" (Barticus, 2026-12-01)

Barticus, 2026-12-01: "when I say all scales I mean Grannys 'size 17-25' as the eyes go as you
get older, so she will have it large to extra large ... & some kids may want size 10, BUT I
never want to see a size 10 anywhere. The reason is 4K screens: when you put a 10 on a 4K with
no upscaling it is stupid, and makes booting a fresh OS a physical nightmare in the terminal.
SO we ship Granny sized & the 4K issue is gone for good, & the kids can get in there & tweak
till their hearts content."

So "all scales" never meant "every size down to 10". It meant the opposite: the system ships
SIZED FOR OLD EYES, and the 4K problem is designed out instead of solved per-screen.

  MIN_TYPE = 17 logical px, everywhere, always. Granny's ladder is 17-25 and she gets large to
  extra large by default; a kid who wants 10 is welcome to tweak their own machine, but KSD
  never SHIPS a 10 and no KSD surface may render one.
  4K IS A SCALE FACTOR, NEVER A SHRINK. A 4K panel is driven at 2x so it is logically
  1920x1080 and looks exactly like the laptop. That is why the kwidget spread of 1.7x only
  ever appears on an UNSCALED big panel — that configuration is not a KSD default, it is the
  case the spread exists to survive.
  TYPE FLOOR OUTRANKS FIT. When a host slot cannot hold something at 17 px, the thing is not
  drawn. Silence beats a shrunken widget, exactly as silence beats a "shoved in there" pair.
  Consequence already visible in code: the bobPI slot needs ~93 logical px of vertical room
  for the three-row grid, or bobPI shows the face with no pair. Either that slot grows or
  bobPI runs without kwidgets — that is a layout decision for bobPI, not a font compromise.

Enforced in src/ui/kwidget_grid.zig: MIN_TYPE, minCompress(), typeLadder() (the painter reads
the ladder from the grid, so the floor cannot be re-derived or forgotten downstream), and
Visible.hidden_type_floor. Tests sweep every slot from 40-140 logical px and assert the pair is
either absent or Granny sized — never 10 px.

## The name (resolved)

Barticus, 2026-12-01: "KSans, Kmono, Knerd? KidulSans is fine too, BUT NOT just 'Kidul' as we
already use that as the overall system's name."

  KidulSans    the text face (variable: optical size + weight). Reserved Font Name.
  KidulMono    the monospace (dotted zero here, and only here).
  KidulIcons   the glyph font (moon, tray, weather marks) — never inside the text cmap.
  Kidul        the SYSTEM. Never a font name, never an RFN: the reserved name exists precisely
               so that nobody ships a modified font under a name we own, and we must not
               spend our own system name on that job either.

## Staging (this is the part that matters today)

  Phase 0    NOW — the widgets keep what they are drawn with today. No font work blocks the
             kwidget pair landing on glass.
  Phase 0.5  Bundle two permissively-licensed fun families for the kids: Fantasque Sans Mono
             (OFL) and a Nerd-patched mono (OFL). Cheap, legal, immediate — a fonts allowlist
             entry each, no code.
  Phase 1    KSD Text base: Arimo, readability pass, ss01 K, OFL + RFN "Kidul". This is the
             long one; it ships when it is right, not when it is done.
  Phase 2    Display + Mono + Icons, and the theme switches its family name once, centrally.

DONE 2026-12-01 (docket 89): the floor has a guard in the terminal too — ktty's
KSD_MIN_FONT_SIZE 17 / KSD_HOUSE_FONT_SIZE 20, with a test that turns ghostty's upstream 12
red instead of accepting it. The terminal half of this law is live in code; the drive still
waits for its two deploys.

## What is on glass now (do not mistake it for the house face)

The widgets currently ask cairo for "Fantasque Sans Mono" — a family that does not exist on
this host, so fontconfig silently resolves it to NOTO SANS MONO. Nineteen sites in the tree
carry that string. So the look Barticus just approved is Noto Sans Mono, not Fantasque.

That is not a disaster — Noto Sans Mono is a solid interim and it is what he has actually been
looking at — but it must be NAMED as the interim, not left as an accident of a fontconfig
fallback. The kwidget pair therefore asks for "Noto Sans Mono" by name until KSD Text exists,
and the nineteen sites get the same treatment in one pass, with the KSD image checked for
which families it actually ships.

## Open questions for Barticus

  1. ss01 K by default in the LOGO only, or also in bobPI's labels?
  2. Does the TV (kmedia, marketing surfaces) get Display by default, or Text everywhere?
  3. Which two fun families for Phase 0.5 — Fantasque plus a Nerd-patched mono, or two
     Nerd-patched faces with different character?
  4. bobPI: grow its slot to ~93 logical px so the pair fits at Granny size, or let bobPI run
     face-only? (a layout call, not a font one — but it decides whether the pair ever appears
     on the little host)

Resolved already: base font and licence (Arimo / OFL + RFN), the names (KidulSans, KidulMono,
KidulIcons — never bare "Kidul"), the type floor (MIN_TYPE 17, no 10 px anywhere, 4K by scale),
the flare mechanism (stylistic sets, off by default), and the interim face (Noto Sans Mono).

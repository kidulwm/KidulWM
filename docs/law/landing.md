# LAW — the Landing (files/browser/media converge on one look & feel)

LOCKED 2026-10-26, Barticus present. Q.A resolved: the media title is "Library".
AMENDED 2026-11-14 (later): the space above the bar is EMPTY "awaiting design"
for now — the KISS title + Batik corners + Kidul Systems name (props 2/3/4/6) are a
LATER pass, not the current landing. Current clean landing = pill bar CFC'd +
content centred + ZERO crumbs + empty space above.
AMENDED 2026-11-14 (GSI): the brand is KIDUL SYSTEMS (was KidulWorks); the sig
LOGO retires in favour of the plain name (naming.md — no logo, no sig, just the
name). The system title ABOVE UserHome = "Kidul TV" (naming.md).
AMENDED 2026-11-26 (GSI, BITE 1): the mark returns as a first-class LOGO —
REVERSING "the sig retires". One mark, two presentations keyed to seat (see "The
Kidul mark" below), theme-immune, art-is-data. The space above the bar is no
longer empty — the mark fills it. Content below the bar is a transparent depth
ladder, NEVER above the bar.
RE-CUT v2 (same day): the mark is a TEXTLESS SYMBOL, keyhole at centre — no
"Kidul Systems" wordmark (the mark says it all, apple-class). Keyless = CFC'd
dead centre + Time top-right + Weather left; authenticated = top-centre + the
alias under it, weather/time still shown.
RE-CUT v3 (2026-11-26, GSI): the app title becomes an ARC'D OUTLINE BANNER
(§2 re-cut) and the mark is IDENTITY-ONLY — KidulHome + usersBar, nowhere else.
AMENDED 2026-12-02 (GSI): the art has its OWN law now — `mark.md` (LOCKED):
emerald is Kidul's favourite colour, the keyhole is the house statement, the mark
is BRANDING and "should never change unless we change the actual logo" (the
embedded bytes are hash-pinned). This file keeps PLACEMENT; mark.md keeps what
the mark IS.
AMENDED 2026-12-02 (GSI, on the glass): THE SYSTEM TITLE IS GONE. "Remove the
'Kidul TV' banner/title from above the usersBar with your face & the kwidgets —
it now looks too crowded; the kwidgets & your face are just the right amount of
candy above the bar." §6 had already ruled the mark REPLACES the outline system
title; the code had not caught up (USERS_BAR_TITLE was still stroked above the
track). Above the usersBar there is now: the face, the kwidget pair, the mark —
no word. Do not paint a title back there; a per-device title (Kidul PC, Router,
Server) does not resurrect it either.
The logo-in-title idea is PARKED ("subtly later", forbidden for now). Q.A
resolved: "arc'd" = the letter BASELINE laid on a gentle arc (Barticus's read).

Lane: cross-app (kfiles, kidul-browser, kmedia).
Related: styles (CFC law, THE PILL, corner language, whispy icons, Granny test),
  kfiles-top-nav spec, kidul-filler-zones law, chrome law.

## Problem

The three main apps — FILES, BROWSER, MEDIA PLAYER — each reached for the same
landing state independently, in different ways, not knowing they were all after
one thing. Watching the kfiles top bar CFC'd (pills centred + user files centred
below, crumbs gone) is what made it land:

  "we've kept leading towards a cohesive system look & feel without really
  knowing if & how ... files -> browser -> media player ... all searching for
  the same thing & we just found it."

## Concept — the Landing

One landing shape, three apps. When a top pill owns the stage, the surface is a
clean CENTRED stage and nothing else:

  - the pill bar CFC'd dead-centre (w/2 AND h/2 — kmedia slide law #1),
  - the app's content centred below it,
  - ZERO breadcrumbs (crumbs are a while-browsing aid, never a landing element),
  - above the bar: the Batik corners, the centred title, and the Kidul Systems name.

Granny never needs to know she is using "kfiles" or "kidul-browser" — she needs
to know she is in HER FILES, on HER BROWSER, watching HER LIBRARY. The app id
disappears; a KISS title tells her what the app does.

## The law (properties)

1. CLEAN LANDING (CFC + zero crumbs). A top pill focused = the Landing: pill bar
   CFC'd dead-centre, content centred below, ZERO crumbs. This is the GOAL look,
   not an accident. Crumbs show only while actually browsing a folder, and even
   then as display-only context in the left panel (never navable, never on the
   landing).

2. KISS TITLE — never an app id, never the mark: an ARC'D OUTLINE BANNER
   (RE-CUT v3, 2026-11-26). The top filler is a plain-language title of what the
   app DOES, drawn as a BANNER: OUTLINE-ONLY lettering (text-path + stroke, no
   fill — the existing "Kidul TV" technique, src/ui/users_bar.zig:141-152), laid
   on a GENTLE ARC (the letter baseline rides a shallow curve — cinema, not a
   flat caption), at BANNER SCALE (noticeably larger than the current mini
   title), wearing the user's BORDER COLOR. It tracks the focused pill:
       kfiles   FILES -> "Folders & Files"    DRIVES -> "Drives"    SETTINGS -> "Settings"
       browser          -> "Browser"
       kmedia   landing-> "Library"
   One classy style shared across all three. Its single job: tell Granny where
   she is after she drops down into an app. The mark does NOT appear here — the
   mark owns identity (KidulHome + usersBar, §6); the title owns navigation
   (AppHome). A logo may "eventually and very subtly" join the title, but that
   is PARKED, not part of this ruling.

3. BATIK CORNER ART (not a picture). The corners carry the STYLE of Batik
   pattern — the house's own textile language, subtle, cinematic — rendered in
   the USER'S BORDER COLOR (the corner literally wears the user's chosen colour)
   with slightly over-stylised cinematic chamfer-ish corners. NON-navable,
   identity "not shoved in your face". Whispy, house corner language. ART IS
   DATA, NOT CODE (a corner -> mark registry; the pattern evolves without
   touching nav layout). The earlier "goddess picture" idea was dropped in favour
   of Batik — more kidul, more subtle, personalised by the border colour.

4. FULL SPACE ABOVE THE BAR. The entire vertical space above the pill bar is
   usable for the title + corner art — the landing is not cramped into a thin
   strip.

5. ONE LANGUAGE, THREE APPS. The landing shape (centred bar + centred content +
   centred title + Batik corners + Kidul Systems name) is IDENTICAL across
   files/browser/media. Only the title and the content swap. Freeze once, build
   three times to match.

6. THE KIDUL MARK (was the "Kidul Systems name"; AMENDED 2026-11-26, RE-CUT v2).
   The mark is a TEXTLESS SYMBOL with a KEYHOLE at its centre — the mark says it
   all, no word, no "Kidul Systems" lockup. Theme-immune (purple+blue/trident).
   It REPLACES the outline system title AND the old name text: one mark, no
   text. Two placements keyed to seat — see "The Kidul mark" below. Hero,
   dead-centre, when keyless; top-centre with the alias under it when signed in.

## The Kidul mark — the keyhole symbol, two placements (LOCKED 2026-11-26, RE-CUT v2)

The mark is the brand element at the top: a TEXTLESS SYMBOL with a KEYHOLE at
its centre ("apple class" — the mark says it all, the user reads nothing). Two
placements keyed to seat identity (public-seat.md):

  KEYLESS (public seat) — the mark is the hero, CFC'd dead centre at h/2,
  honour-sized (~1/4 viewport). Time top-right, Weather top-left; navDots as the
  nav affordance. NO pill bar (keyless has no apps). Nothing competes with it.

  AUTHENTICATED (signed in, deck in the usersBar) — the SAME symbol MOVES UP from
  the CFC'd centre into the TOP-CENTRE position, smaller, one motion (<200ms, no
  fade), with the user's NAME (the alias — "Mum"/"Granny", the display name,
  never the key-id) displayed under it. Weather + Time still show (left/right).
  The mark and the name stay static while pills are walked.

  DEPTH LADDER — the authenticated UserHome landing (Library = the first
  focused pill). Top-centre down, from focus outward — full opacity to
  transparent; NOTHING above the mark/name:

    mark + name     (top centre)  symbol, full opacity, static; alias under it
    usersBar                      FULL opacity — the CFC'd focus
    category bar    (Movies·TV·Music, the library's internal filter)   TRANSPARENT
    media peeks     (top ~2/3 of the top media tiles, recognisable)    TRANSPARENT,
                                                                       a touch more

  Only the usersBar is full-opacity focus; everything below it is PERCENTAGE
  TRANSPARENT (alpha), just enough to show the next step if you moved down —
  never enough to steal the CFC focus.

  TRANSPARENCY, NOT FADE (locked, Barticus's correction): the diminished
  objects are rendered at reduced ALPHA (see-through), NEVER faded / dimmed /
  blurred. The usersBar is full opacity; the objects below are a % transparent.
  No blur, no dim shader, no "black frost".

  NOTHING ABOVE THE BAR (locked): the media wall's old "top row above the pill
  bar" (the top 5 tiles rendered above the library category bar) is REMOVED.
  Content sits BELOW the bar only — the mark owns everything above it. This
  completes this law's own Q.D ("tiles below the bar, never above").

  ART IS DATA, NOT CODE: the mark is a data asset in the mark registry (with the
  Batik corners, §3); the two placements (dead-centre hero / top-centre) are the
  only layout facts the code knows. SHIPPED 2026-12-02 (the placeholder era ends):
  Barticus's master — the true inverted kite, pointed base, one keyhole cut — came
  off the dongle and lives in `src/ui/assets/kidul/` (2048 master + the 1024 working
  copy), drawn by `src/ui/emblem.zig`: @embedFile'd, decoded once by cairo, painted
  in the art's OWN colours (Q.E theme-immunity — no tint parameter exists). Two
  placements, both realized: KidulHome = the hero (h × 0.25) CFC'd dead centre on
  the LANDING OVERLAY (the boot landing is the EMPTY DECK — no card exists to paint
  it on; a `.home` card, when tray_toggle spawns one, paints the same hero above its
  status sections); usersBar = THE THIRD EYE, 54 logical px on Bob's brow, its point
  8 px above the lid line (Barticus 2026-12-02: "the indian 3rd eye dot with the logo
  ... a little smaller & just above the eyes").

  RENDER SITES (CORRECTED 2026-12-02, on the glass — the old line here cost the mark
  a boot): the mark renders on the LANDING OVERLAY (server.landingPairRefresh →
  users_bar.paintLanding, the same pass that carries the kwidget pair) and on the
  usersBar card (users_bar.renderCard) — NOT on `.home`. `.home` is a status CARD
  summoned by tray_toggle, not the landing: `KidulHome` is the empty deck
  (kidul-flow.md), so a mark painted only by `tray_slide.paintCard` never appears at
  boot — which is exactly what the glass showed (pair visible, hero absent). NOT
  media.zig (its LANDING/THE UP/THE DOWN/STANDARD are the media WALL's movement
  states, a different axis). Full spec:
  docs/design/logo-landing-amendment.draft.md (LOCKED, v2).

## Relationship to existing law

- EXTENDS kidul-filler-zones: the Batik corners + centred title + Kidul Systems name
  ARE the first filler marks (the filler-zones "first marks" open question). The
  "NEEDS FILLER" placeholder retires in favour of them.
- REFINES kfiles-top-nav: the focus model (focused element centres, hard stops)
  is unchanged; this law names the Landing as the resting state and gives the top
  filler its content.
- GROUNDS styles: CFC law (focus centres), THE PILL, corner language (ROUND =
  interactive / CHAMFER = framing), whispy icon strokes, Granny test (what does
  Granny want on landing? — her files, her browser, her library, in plain words).
- CHROME LAW note: the Batik corners + title + sig are SLIDE SELF-FRAME art
  (client side, per-app), not compositor window chrome — they obey full-bleed (no
  art on a full-bleed surface).

## Reversals

- Reverses the interim "crumbs in the top-left void" (kfiles commit d89cbf5):
  crumbs leave the top entirely — they merge into the LEFT panel as display-only
  context (docket #35), and show ZERO crumbs on the Landing.
- Reverses the earlier "goddess picture" framing of the corner art in favour of
  Batik pattern.
- Reverses the "no logo, no sig, just the plain name" ruling (naming.md + this
  file's 2026-11-14 amendment): the mark returns, first-class, AS a logo.
- Reverses "the space above the bar is EMPTY, awaiting design": the mark fills it.
- Realizes naming.md's "logo — later job": now. The mark's own ART stays a later
  data drop (placeholder wordmark first).
- Word fix: the mark says "Kidul Systems", never "KidulWorks".
- RE-CUT v3 (2026-11-26): reverses Q.D of the mark's own v2 ruling ("the mark
  replaces the text title, no word at all") ONLY as far as AppHome goes — the
  mark replaces identity text (KidulHome + usersBar) but the APP title survives
  on AppHome as the arc'd outline banner (§2). The two no longer collide.
- Reverses nothing else against locked law.

## Rulings (this lock)

- Q.A  kmedia landing title: "Library" (Barticus 2026-10-26). Warm, classy, names
  the PLACE not the stuff, parallels "Folders & Files", and is the word the whole
  family already owns from Plex/Jellyfin.
- Q.B  corner art: Batik pattern (Barticus 2026-10-26), not a goddess picture.
- Q.C  placement: title CENTRED, Batik in the corners, Kidul Systems name above the
  focused pill (Barticus 2026-10-26).
- Q.D  LANDING UNIFICATION (2026-11-14, GSI): every app's landing = the title ABOVE
  the CFC'd AppHome bar, content below — identical across apps. The media player's
  tiles-above-the-bar landing is corrected to match (title above, tiles below).
  The media library's movement (down into tiles, back up to the bar) is exactly
  the resting position every app should open on.
- THE KIDUL MARK (2026-11-26, BITE 1, "yes to your recs" + transparency
  correction; RE-CUT v2 same day): mark shape = textless SYMBOL, keyhole at
  centre (v2 supersedes the No.2 wordmark), motion = intro/outro only [Q.A];
  keyless hero at h/2, ~1/4 viewport, Time top-right + Weather left + navDots,
  no pill bar [Q.B]; authenticated = the symbol moves up to top-centre with the
  alias under it, weather/time still shown, one motion <200ms no fade, static
  while app-tops slide [Q.C]; the mark replaces the text title, no word at all
  [Q.D]; theme-immunity = constant brand asset, never re-derived from theme
  [Q.E]; this cut freezes the presentation + brand, and the mark's own ART ships
  as data later [Q.F].
  TRANSPARENCY-NOT-FADE [Barticus's correction]: the ladder below the CFC is
  percentage ALPHA transparency, never fade/dim/blur — usersBar full opacity,
  category bar + media peeks transparent (peeks a touch more). NOTHING above the
  bar. Library = the first focused pill on the authenticated UserHome landing.
- RE-CUT v3 (2026-11-26, "GSI of course"): the mark is IDENTITY-ONLY — it renders
  on KidulHome (keyless hero) + usersBar (top-centre) and nowhere else ("rest
  easy, you're on a Kidul System", never promotion). Forget the logo in titles
  for now — parked. The APP TITLE is the AppHome top-third element: an ARC'D
  OUTLINE BANNER — outline-only (text-path + stroke, no fill), letter baseline on
  a gentle arc (cinema over flat), banner scale (larger than the mini "Kidul TV"
  title), wearing the border colour. One per app: Library / Browser / Folders &
  Files. Q.A resolved: "arc'd" = the letters' baseline laid on a slight arc
  (Barticus: "feel over technicality").

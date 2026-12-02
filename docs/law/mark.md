# LAW — THE MARK (the house emblem: art, colour, keyhole, and when it may change)

LOCKED 2026-12-02, Barticus present. Born when the master emblem came off the
dongle and went live on KidulHome + the UserHome. Absorbs the mark clauses of
`landing.md` (RE-CUT v3); where the two touch, this file carries the ART and
`landing.md` carries the PLACEMENT.

Barticus, verbatim: "keep the law 'this is our branding' & emerald is 'Kiduls
favorite color' so it should never change 'unless we change the actual logo' ...
you are 100% correct to not mess with the color & the keyhole is our statement
'so it has all the makings of the logo we want'".

## 1. THE MARK IS BRANDING, AND BRANDING DOES NOT DRIFT

The mark is the house's brand asset, not a theme element, not a status glyph, not
a button. It is painted in its own colours from its own bytes. There is no tint
knob, no theme derivation, no "match the palette" path — `src/ui/emblem.zig`
offers no colour parameter at all, so the wrong colour cannot be asked for.

Four things are FROZEN together, and they move only as one, together:

  COLOUR   emerald — Kidul's favourite colour. Barticus's colour, not a palette
           swatch: the art's own emerald (#8ce87e at the kite's heart, falling to
           the deep green at its edges). It is never re-derived from the theme,
           never gold, never "the accent of the month".
  SHAPE    the true inverted kite, pointed base — the house silhouette.
  KEYHOLE  one cut, true negative space, just under the shape's middle. "The
           keyhole is our statement." It is the reason the mark is not just a
           diamond; a solid kite is a different mark, not a restyle.
  TEXT     none. The mark says it all; no wordmark rides it, ever.

## 2. WHEN IT MAY CHANGE: ONLY WHEN THE ACTUAL LOGO CHANGES

The bar for touching the art is: a NEW LOGO, ruled by Barticus — not a tweak, not
a "make it fit better", not a redesign of the silhouette, not a colour pass.

Provenance, recorded honestly: the current master is AI-generated (Barticus, boot
34: "this one is AI generated, so i haven't yet contacted my old school friend to
give her take on the logo — but it is a great start ... we'll roll with it 'until
we update'"). So the present art is the HOUSE MARK IN SERVICE, not a placeholder to
be quietly improved: it is what the brand is until a designer's version is locked
by Barticus. A refinement from that friend is a NEW LOGO under this section — it
arrives as a new master + a new pin (§3), never as a silent edit of these bytes.

## 3. THE PIN — "never change" is enforced, not promised

The art is embedded data and its bytes are PINNED. `emblem.zig` carries
`PINNED_SHA256`; the harnesses hash the embedded PNG and fail the build
(`error.MarkDrifted`) when the bytes move. So a drifted mark cannot ship by
accident, and a deliberate one cannot ship without the commit that says so.

  working bytes (embedded)   src/ui/assets/kidul/emblem.png
                             d7a6cd2b641fa3d20c1c9214859150d49791be919fe818522df9ee8acad3be7a
  master (source of truth)   src/ui/assets/kidul/emblem-master.png
                             2048², verbatim from the dongle, never edited
                             c4f100a00cf83cdf3b533568b7d34c253ef952854f9bc39e0a9c4dc981bfad20

CHANGING THE LOGO = a NEW MASTER + a regenerated working copy + this file's
hashes re-pinned + the ruling quoted in the commit. That sequence, and nothing
less, is the definition of "we changed the logo".

## 4. PLACEMENT (owned by landing.md, repeated here only as the pair)

The mark is IDENTITY-ONLY: it appears where the house says who it is, never as
decoration, never as a button, never with a caption.

  KidulHome   the hero — h × 0.25, above the status sections, the pair centred
  UserHome    the little one — 72 logical px, centred in the air above Bob's face
              by the face's own rect (the slot `HOME_FACE_LOGO_ROOM` reserved)

Sizes, positions and the CFC arithmetic are `landing.md`'s; this law forbids
changing what the mark IS, and does not re-cut where it sits.

## 5. OPEN, RECORDED (not yet ruled)

  A. NO DISPLAY MANAGER ON KSD — corrected by Barticus, 2026-12-02: "we dont have a
     dm on KSD ... we kboot straight past it". VERIFIED, he is right: the drive has
     no kiduldm, and kushd's bill.kush seats `kidulwm` -> /usr/local/bin/kidulwm-session
     directly (kboot -> kushd -> the compositor; no login screen in the path). The
     old mask is therefore DEAD ON THE GLASS, ALIVE IN THE TREE: src/dm/render.zig
     still embeds src/ui/assets/bob/emblem_mask.png, but the only binaries carrying
     it are kiduldm (seated nowhere) and the mark-test harness, and two further files
     (src/ui/assets/bob/logo.png, src/ui/assets/ksd_logo_mask.png) are embedded by
     nothing at all.
  B. THE SWEEP ("good call to do a sweep so all apps are on the same libraries",
     2026-12-02). Census run against every app repo (kfiles, kidul-browser, kmedia,
     kbrain, kweather, ksignals, ktty): NO app carries a mark asset of its own. So
     today the compositor is the only surface that draws the mark, and it is already
     correct. What remains is housekeeping, not a visual decision: retire or delete
     the dead masks, and if an app ever wants the mark it calls emblem.zig rather
     than shipping art. Docketed.
  C. The designer's pass (the old school friend) may replace the master. When it
     does, §3's sequence applies and this law's hashes move with it.

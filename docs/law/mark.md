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

  KidulHome   the hero — h × 0.25, CFC'd dead centre on the LANDING OVERLAY (the
              empty deck; there is no card at boot — see landing.md's RENDER SITES
              correction), above the status sections on a `.home` CARD when one is
              spawned
  UserHome    THE THIRD EYE — 54 logical px, centred on the face's axis, its point
              MARK_BROW_GAP (8) above the lid line, by the face's own rect
              (Barticus 2026-12-02: "give you the indian 3rd eye dot with the logo
              so it would need to be a little smaller & just above the eyes")
  browser     THE LEFT PILL of the hybrid bar — the search button in kidul-browser,
              at the old trident's footprint (56 px tall inside the 80 px ring),
              painted at full strength in both states
              (Barticus 2026-12-03: "swap that logo in the left button to our house
              logo as the old one means nothing on here now & the house logo does").
              It replaced a cyan/purple trident that was a genuine third-party mark —
              "it kinda distracts what we have now". THE FALLBACK HE NAMED: if the
              mark still reads as a distraction on the glass, the pill takes TEXT, not
              a dimmed mark — the mark is never faded to behave (theme-immunity, Q.E).

The browser copy is `kidul-browser/src/Emblem.zig`: the same bytes, pinned to the same
sha256, copied verbatim so the two copies cannot drift silently. Its `zig build
bar-preview` writes /tmp/kb_bar_emblem.png — the mark at real size in its ring.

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

## 6. THE OLD MARK — the KSD monogram: PARKED, LIKED, KEPT

Not every old asset is drift. There is exactly ONE sanctioned secondary mark, and
this is it: the KSD monogram — a big serif **K** holding a small **S** and **D** in
its upper-right counter, with a three-line wave flourish beneath. Monochrome, a
mask, `src/ui/assets/ksd_logo_mask.png` (498×512), born at the bottom of the LEFT
peek, click-to-toggle (commit 8d49b45). Kept as-is: sha256
65db3751b1382bd4e6c1693617805678f785ecbb1f3008d5bcfdeb3f373ec4fd — so a later
session can prove it is still the same artefact and not a redrawn one.

Barticus, verbatim, 2026-12-02: "i still really like the Ksd logo from the old left
peek 'so it may comeback somewhere too' but no idea yet if & where 'i just think its
a nice logo BUT not as our main logo' ... SO somewhere in KSD we may use that one
again too 'just not sure where' i did think of a left of pills bar BUT not now & maybe
it wont find a home 'i just still like it !!'".

RULED, as far as it goes:

  - It is NEVER the main logo. Emerald + the keyhole is the house mark, permanently;
    the monogram does not compete with it and never takes its placements (§4).
  - It has NO home today. A spot left of the pillsBar was floated and then parked by
    Barticus himself ("not now"), and it may never find one. No docket is raised for
    a placement: the placement doesn't exist until he says a place.
  - The FILE is therefore KEPT, not swept. It is the one asset the dead-mask sweep
    must NOT delete — it is the artefact behind a decision he has made ("i just still
    like it") rather than a dead mask (§5B).
  - IF it ever returns, it returns AS ITSELF: monochrome, serif, the wave — painted
    in ink/paper, never re-coloured emerald, never fused into the kite, never given
    the keyhole. Two marks with one identity would be neither.


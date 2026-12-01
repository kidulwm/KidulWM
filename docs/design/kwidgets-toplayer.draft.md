# DRAFT — THE TOPLAYER AND THE KWIDGETS
status: DRAFT (never build from it) · opened 2026-12-01 00:08 AEST by bobdotrix, from Barticus's word
law it must reconcile to: docs/law/users-home.md §7 ("The filter layer retires the peeks")

## 1. The decree (verbatim, 2026-12-01)

> "there is no media widget any more" ... "that is why its giving issues" ... "it shouldnt exist" AFAIK ?
> the last media widget was the sacred butterfly that 'stopped flying" a long time ago ... there was a
> "little player notification that we had in the right peek BUT all has been retired" if i am correct &
> the peeks shouldnt be there either "but we may be waiting for the "top layer filter" that we are going to
> put the weather & Time widgets on" & AFAIK we arent using widgets in the true sense "we use connected
> displays" so the 'widget is just a picture that changes if what it is linked to changes" but a simple of
> a form as we can make it ... SO the Time 'widget includes the network tray above it" & the calander
> below it & that is the main one we need "for the clock & beacon mostly" so that will need to be removed
> with the peeks the same day as the new 'topLayer' filter is born to house the 'kwidgets'

## 2. What the code carries tonight (verified, not assumed)

  media card      = the kmedia CLIENT, an .app slide.
                    src/server.zig:3164-3183 (`mediaCardToggle`) focus-or-spawns
                    /usr/local/bin/kmedia; drive carries that binary, 19,960,250 B, 2026-11-27.
  in-process      = MediaWidget, still constructed at boot.
  widget             src/server.zig:523 field · :1128 MediaWidget.init() at startup.
                    Its own comment, src/server.zig:3169-3170:
                      "media.zig + the fullscreen-video machinery stay wired but unreachable
                       from the toggle — they retire in phase 3."
  capture thread  = src/main.zig:52-54, kmedia.start() UNCONDITIONAL at boot.
                    src/core/kmedia.zig:418 prints
                      "kmedia: stream connect failed: pw_stream_connect rc=-112 (Host is down)"
                    and it appears at 0.547 s in ALL 26 compositor boot blocks — the line the
                    2026-11-30 23:51 boot report read as a live media widget.
  its only reader = src/ui/media.zig:1210 (bands() feeding the rungs) — inside the widget that
                    the toggle can no longer reach.

  Therefore: the rc=-112 is the RETIRED widget's boot cost, not a wiring fault and not a
  missing gate. It is the sound of a ghost paying rent.

## 3. The retirement set (one commit family, when the topLayer is born)

  a. the ghost      src/main.zig:52-54 (the start call + the import), then the orphaned set
                    src/core/kmedia.zig (480 lines) · src/ui/media.zig (94 KB) ·
                    src/ui/media_slide.zig · src/test_kmedia.zig · the `.media_player` kind
                    plumbing in server.zig/window.zig/deck. Archive, never delete (retired.md).
  b. the peeks      src/ui/peek.zig (~49 KB) + its server.zig call sites (:1232-33 refresh,
                    :4763-4788 update/hide, the deinit path). Law already rules this:
                    users-home.md §7 "peeks = RETIRED, in stages, AFTER Home's new
                    composition stands", order-of-cuts step 5.
  c. the old Time seat  whatever currently paints clock/date in the peek, removed the SAME DAY
                    the topLayer takes it. No period where two clocks exist.

## 4. The shape (his words → structure)

  kwidget   = a CONNECTED DISPLAY, not a widget: a picture that changes when the thing it is
              linked to changes. Simplest form that carries the link. No interaction model,
              no widget runtime, no per-widget event loop.
  topLayer  = the filter layer: face · time · weather · balls · (later) the breath indicators.
              users-home.md §7 already names this layer; "topLayer" is its build name.
  Time      = a COLUMN on that layer, main one needed (clock + beacon):
                  network tray      ABOVE
                  clock / beacon    middle
                  calendar          BELOW

## 5. Order

  step 0   the ghost (cheap, independent of the swap; removes the false -112 signal from every
           future boot report) — whether it rides the owed boot is Barticus's call, §6.
  step 1   the topLayer is born, empty, on the right layer of the stack.
  step 2   same day: peeks out, old Time seat out, Time column + weather seated on the topLayer.
           The two removals and the birth are ONE landing, per the decree.

## 6. Open — for his verdict, not my guess

  1. Does the ghost cut ride the owed boot (docket 75's boot), or wait and land with the swap?
  2. Is the Time column's top row the EXISTING network surface (src/ui/network.zig /
     tray_slide.zig) re-seated on the topLayer, or a new minimal picture fed by the net
     daemon's detail file (/tmp/kidul-signals/network.detail)?
  3. "beacon" — its own object, or the clock's second line?
  4. Which component owns the date the calendar picture reads? Nothing in the tree today
     paints a calendar; the source is unnamed.

## 7. Done-when

  one boot whose compositor block carries no "stream connect failed" line, and on which the
  peeks are gone while face · time(net tray above, clock, calendar below) · weather render on
  the new top layer — birth and both removals in one commit family.

## 8. The scale and placement decree (2026-12-01, after the topLayer read-out)

verbatim: "the exact look as we have now 'maybe 4x bigger' & the same for the weather 'keep the look
identical as to what they are now 'grouped to gether & proportions as they are' ... It is the beacon &
moon sitting on top that bring the look of both of them together >>> so the same way we matched the
height of the moon & beacon with the peeks, just now they can be 4x the size & not hard up against the
edge of the screen 'they have breathing room now' so same sides compared to each other 'Time on the
right & Weather on the left' & our logo in the middle CFC'd on the KidulHome & the Time & Weather can
stay for the usersHome 'just the logo gets a small possition top center' ... possition each Kwidget
above where the CFC'd bar is in the usersHome & find a nice home 'not pushed up against anything & use
the same possitions for both the KidulHome & the UserHome & 'maybe in the browser too' ... the whole
point ... is so that you can see we may use the same kwidgets in our Browser & maybe even the sign in
BUT the focuse today is to get them possitioned 'nicely' so that they can be carried accross 'our apps
if is suits' & not be jumping around when the rest of the screen changes, they just have their own
place & we stick to it & doing this way 'on a single top layer' makes that very doable"

read:

  - THE LOOK IS FROZEN; only its size changes. Same grouping, same proportions, same relative sides.
  - SCALE IS ONE UNIT, NOT FOUR NUMBERS. The current look was matched to the peek height, so 4x must be
    a factor on the design unit — type, gaps, icons, radii together. Four-times-the-box with one-times
    the type is not the look he asked to keep identical.
  - SIDES: Time RIGHT, Weather LEFT, beacon over the Time column and moon over the Weather column. The
    matched-height top row IS the thing that ties the two kwidgets together — it is the pair's signature
    and it must survive the move.
  - the CFC mark: full and centred on KidulHome, small at top centre on UserHome. It is NOT a kwidget —
    it is the chrome's own mark — so the invariant "kwidgets never move" survives while the logo varies
    by home.
  - PLACEMENT: both columns flank the face above the CFC'd bar, with breathing room from the screen edge
    and from each other, the SAME rects on KidulHome and UserHome. Position is a property of the LAYER,
    not of the app (one geometry table, every host reads it) — that is precisely what makes carrying them
    into the browser, and maybe the sign-in, cheap instead of a re-layout per screen.
  - A KWIDGET WITH NO LIVE LINK DRAWS NOTHING — no empty frame, no placeholder. It is the only way one can
    stand on a sign-in screen without looking half-built.

RESOLVED — THE GRID (Barticus 2026-12-01: "NO the tray above the Time is exactly the same size & shape as
the moon above the Weather ... Moon/Temps/icons = Tray/Time/Date ... so the moons & Tray(beacon) are level ...
the Temps & Time are level & the weather icons & Date are level ... The Tray & moon are level & all sizes should
be the same 'same size beacon & moon' ... Same Text size for the Time & Temps ... & the icons take the same space
& the Date ... we did spend a lot of time once ensuring they are perfectly matched down to the px"):

        WEATHER (left)        TIME (right)
        moon                  tray / beacon     row 1 — same size, level
        temps                 time              row 2 — same text size, baselines level
        weather icons         date              row 3 — same band, same footprint

  - ONE GRID, SIX CELLS. Not two stacks that happen to look level: one row-height table shared by both
    columns makes "matched to the px" a STRUCTURE rather than a careful drawing, so it survives 4x, a font
    change, and being carried into another host.
  - LEVEL MEANS BASELINE, not bounding box — the same text token in both cells of a row, boxes free to differ.
  - the tray IS the beacon, and it is the moon's twin: it is row 1 of the Time column. §4's "network tray
    above" is CORRECTED, and the old fork (a/b/c) is closed — none of the three.
  - this grid is the "perfectly matched down to the px" work, kept intact; it is the pair's identity.

  SCALE — ONE MULTIPLIER PER HOST, PROPORTIONS INVARIANT. "maybe 4x bigger" and "exactly how you have it in
  bobPI" are the SAME rule, not two: the grid scales as a SINGLE unit and never internally. bobPI is the
  TIGHTEST host, so it sets the authored reference — the grid must fit between bobPI's small top logo and the
  CFC'd pillsBar, with breathing room, and whatever unit that slot allows IS the unit. A bigger panel does not
  scale the cells differently; it gives the same grid more empty space around it. The difference between hosts
  is MARGIN, never proportion, never an independent cell.

  THE SCALE LAW (settled 2026-12-01, three rulings that only work together): "1.7 x is what should be seen
  on the 4K monitor here as to the laptop" · "base it off the height of the edge of screen in comparison — i
  feel that is the key to scaling" · "as its ok to stretch out width BUT when you change the 'height' in %'s
  that is when it looks odd".

  TWO FACTORS, NOT ONE:
    WIDTH grows with the panel. Basis = the panel's SHORT EDGE in logical px (height in landscape, width in
    portrait) — the only measure that survives aspect ratios, so an ultrawide 3440x1440 spreads exactly like
    a 2560x1440. Reference edge 1080 (the laptop) = 1.0; the 4K's 2160 = 1.7 by ruling; sublinear, so the
    extra panel becomes column width and gap, not proportion:

        spread = clamp( (edge / 1080) ^ (ln 1.7 / ln 2), 0.80, 2.20 )      ln1.7/ln2 = 0.7655

    HEIGHT DOES NOT GROW. Rows, type and glyph boxes keep the laptop's logical px on every panel — a
    percentage on the height is exactly what looks odd. The only thing that may ever shrink them is a SLOT
    (bobPI between the small logo and the CFC'd pillsBar), and that is a fit, not a growth law.
    DPI is the third and separate thing: the output's scale turns logical px into physical px and the render
    buffer applies it. Conflating DPI with design growth is the "awfull if not calculated correctly" mode.

  BUILT AND TESTED: src/ui/kwidget_grid.zig — 9 tests wired into `zig build test` (all green): laptop 1.0,
  4K 1.7, short-edge basis (ultrawide == 2560x1440, portrait == laptop), sublinear monotonic spread, HEIGHT
  identical across panels, width spread 1.7 in the gap with wider columns, rows level on both columns and
  never overlapping, no column ever reaching into the face, uniform bobPI compression, and edge margins on
  a tall and on a short panel.

  SUB-1080p — NOT A PRIORITY, A BONUS THAT MUST NEVER LOOK SHOVED IN (2026-12-01, Barticus): "very rarely
  these days is anything under 1080p ... SO in the rare case that someone wants it on their old screen where
  your face could get too close to both Kwidgets we drop one or the other — the kwidgets or your face — OR we
  make your face much smaller than they should be, so we dont get the 'shoved in there' look ... if it works
  on an old screen is NOT a priority, BUT a bonus if it works for the user ... they can still access the shop
  & that makes them one of us albeit on an old monitor, but nobody wants SD movies anymore, so they would
  only be good for the music as that doesnt care about px's."
    So: NO SD art, no bespoke small-screen layout, no fragment of a kwidget. There is a YIELD in three stages
    and the last stage is silence (src/ui/kwidget_grid.zig `plan()`):
      1. FULL     pair flanks the face at its own size — everything from 1080p up;
      2. SHRINK   the FACE gives way first, down to FACE_MIN 0.55, because the kwidgets' type is honest at
                  its authored size and the face is the big element — his "make your face much smaller";
      3. HIDDEN   if FACE_MIN cannot buy both columns their legibility floor (MIN_COL_W 140), the pair does
                  not exist on that panel: no column half-drawn, no text smudged. Below a 700 short edge we do
                  not even try. "Shoved in there" is the one outcome we refuse.
    Commercial logic, recorded so nobody builds SD art later: money comes from hardware and the kmedia shop,
    so an old monitor is a user we are glad to have — the shop works, the music works (it does not care about
    px), the movies would be SD and nobody wants those. Bonus, not a target.

  THE VERTICAL STACK (top to bottom): kwidget grid (on the layer) · CFC'd pillsBar · the app's own topPillsBar
  · content. "Above the CFC'd bar" therefore means the grid's row 3 sits in the gap — never overlapping.

  USERHOME: a MUCH smaller logo at top centre — small enough that the whole grid, at bobPI's unit, fits between
  it and the pillsBar. The logo shrinks; the grid does not.

  PROOF IN THE PUDDING: build at the measured unit and look at it before deciding whether it needs "a little
  something else". Until it is on the glass it is a hypothesis, which is why this doc stays DRAFT.

CAPTURED, NOT BUILT — the browser's own re-layout gets its own docket:

  history moves UNDER the browser's home screen, where the pens/brigs/plank pills stand today; those pills
  become 'chromium / webkit' and sit just above the CFC'd search bar; the favs stay where they are;
  'Settings' becomes 'History'; downloads stack above the history; 3 wide in 2/1/3 order — 2nd latest ·
  latest · 3rd latest — which is the same centre-focus grammar as the deck; the current session rides
  above the history ONLY when present; and all of it is CONTENT, called by dropping into it, never chrome.

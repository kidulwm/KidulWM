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

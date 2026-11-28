# LAW — the UserHome, composed: the face above the bar, the bar's mirror below, the filter layer

PROPOSED 2026-11-29, Barticus in the room ("almost a full design spec for a docket or two").
Status: DRAFT for his lock. Not code yet. Absorbs the `docs/law/assistant-eyes.md` reference
that `src/ui/eyes.zig` cites and that was NEVER WRITTEN — this file is that law now.

Lane: KidulWM chrome (users_bar.zig, eyes.zig, peek.zig), cross-app (every app publishes a bar).
Related: landing.md (the pillsBar itself), chrome.md (CFC), styles (THE PILL, balls), kfiles-top-nav
  (the balls), flow-leave.md (at_home — the same protocol family), kidul-flow.md, columns.md.

## The words that made the design

  "your eyes & nose dont look right on the Assistant app ... BUT that is ok we have the blueprint
   already on the Bob PI app at the top"

  "you should be above the usersBar & actually watching the pills move 'not the text on screen' as
   most text will end up being CFC'd & your focus would then be always CFC'd ... BUT the pills
   actually move 'display' along the bar"

  "it will actually look better if we have you at the top 'same as the BobPI app' & below the Bar
   'we double down on the pillsBars' by showing the toppillsBar of every app below"

  "the setting we would need is only max 7 '5 for the pills in focus & 1 either side when extra
   pills are there'"

  "we will show that there is extra pills by a 'Dot/Ball' for every 5 pills ... if 6-10 pills = 1
   ball, if 11-15 2 balls ... the pills will come in & show in groups of 5 'where less than the
   full 5 -> the last of the previous pills group stays to fill the full 5 pills on screen'"

  "more balls right at the bottom like a 'dunt dunt dahh' small medium large ball 'same as kfiles'
   but a 1 second fade in -> hold & disappear when the next one is in ... all on the filter layer
   'so not on the actual usersHome'"

## 1. The face is CHROME, and it sits ABOVE the bar

  The face is not content. It lives on the FILTER LAYER — the top layer — never in the usersHome
  flow. It is centred above the usersBar, the same composition as the bobPI app.

  WHY (the reason, not the preference): the face must have something ALIVE to watch. Text under the
  face will increasingly be CFC'd, so a face that watches text is a face that stares at a card that
  is always the same. The pills MOVE. The face watches the pill window.

  THE GEOMETRY IS BORROWED, NOT RE-INVENTED. bobPI's face is the reference: proportions as they
  are there, and the NOSE SITS BETWEEN THE EYES — "it is the correct placement in the BobPI app".
  The KSD face rendered below the app looks wrong for exactly those two reasons. One face, two
  seats, one set of constants: the compositor copies bobPI's numbers (src/ui/eyes.zig already
  vendors the drawing) and never tunes them by eye a second time.

## 2. The pill window — 7 visible, paged in 5s

  VISIBLE = at most 7: 5 pills in focus, plus 1 either side when more pills exist. The window is
  what the face watches; its centre is the face's anchor.

  PAGING = groups of 5. The bar advances group by group, not pill by pill.

  THE SHORT TAIL RULE: when the last group holds fewer than 5, the LAST PILL OF THE PREVIOUS GROUP
  stays on screen to fill the fifth slot. The bar never shows a half-filled row — a ragged tail is
  what makes a bar look broken.

  What "in focus" means is the pillsBar's own selection (the focused pill), NOT the pointer.

## 3. Extra pills — the balls

  Overflow is shown as balls, kfiles-style: ONE BALL PER GROUP OF 5. 6-10 pills = 1 ball;
  11-15 = 2; a full first page with nothing after it = no balls at all. Balls are a count of what
  exists, never a scrollbar and never a slider.

## 4. Below the bar — the mirror

  Directly under the CFC'd usersBar, a SECOND bar: a REPRESENTATION of the focused app's own top
  pills bar. "we double down on the pillsBars."

  It is a PORTRAIT, not a control surface. The user does not move onto it. Its job is to show the
  app's correct pill set with its correct DEFAULT (or user-set) FOCUSED pill already lit, so the
  eye learns "this app lives here".

  Choosing a pill in the mirror takes you INTO that app, where that bar is at the top. "for
  browser/Search = chromium/webkit pillsBar, for the library the movies/TV ... pillsBar". So the
  mirror is a portal with a target: app_id + pill index. That is the same landing-with-focus the
  flow leave already needs (flow-leave.md: "land with THAT PILL FOCUSED") — one mechanism, two
  uses. Sending a user to a bar they cannot see would be a lie; the mirror shows the truth, and
  then the app shows it for real.

## 5. The app-bar census (the pill lists, as told)

  browser / Search   chromium · webkit
  library            Movies · TV · Music            (the 3-pill law already locked in kmedia)
  assistant          hermes · Claude · Ollama …     (the master-of-hermes bar — later, not yet defined:
                                                     "we are yet to discuss that"; for now the only
                                                     live link is back to Bob)
  games              Solitaire · Deepsea Invaders   (our space-invaders-underwater; TV remote playable)
  sign-in            new · resident · visitor

  Every one of these is the same object. Adding an app to Home = it publishes its bar. Nothing is
  hand-drawn per app on Home.

## 6. The depth indicator — "dunt dunt dahh"

  At the very bottom, the old-movie drumbeat: small ball, medium ball, large ball — kfiles' ball
  language — announcing that there is more BELOW. Timing: one second fade IN, hold, then gone as
  the next one arrives.

  It is the "breathing directions" metaphor and it is used THROUGHOUT (up, down, and both sides):
  a breath that says a direction exists, never an arrow, never a scrollbar.

  It lives on the FILTER LAYER, like the face — "so not on the actual usersHome". The usersHome
  stays clean; chrome breathes over it.

## 7. The filter layer retires the peeks

  The peeks are the old home for chrome. They cannot seat what the layer must seat: the weather app
  came off Home precisely because it did not sit in the peeks properly, and Time must eventually
  live beside it. So:

    filter layer = face · time · weather · balls · (later) the notification/breath indicators
    peeks        = RETIRED, in stages, after Home's new composition stands

  Time and Weather flank the face, either side, on the same layer. The peeks are not deleted from
  git — they retire (retired.md), and nothing new is built in them.

## 8. Clean cuts

  Nothing warm, nothing parked, no orphan slide (flow-leave.md §7). A mirror is a portrait of an
  app that may be cold: it renders the app's DECLARED bar, it never starts the app to find out.

## Open — his word needed

  1. Does the face's GAZE track the focused pill's x-position (eyes move as the bar pages), or does
     the face stay still and only blink? The first is the point of watching; confirm.
  2. The mirror's pills: individually chosen (pick "webkit" and land on the webkit pill) or the
     whole bar is one target? Individual is more work and more honest.
  3. Games order: after Home stands, or parked behind the Assistant bar?

# Play handoff — "play in kfiles = play in kmedia"

The Klinks. When kfiles plays a thing it is the SAME play as kmedia — one
system, not two apps. The seam is the WM's `media_play` door.

## The contract

- kfiles "Play" = `kidulwm-control media_play <path>`. The WM closes any current
  player, then sends `open <path>` to kplayd over kplay.sock. kfiles hands the
  path over and STAYS — it never decodes a frame and never leaves.
- NEVER `system("kmedia <path>")`. That launches the kmedia WALL client, which
  ignores the path. The wall is the browser; playback is kplayd's job. Barticus:
  "NOT kmedia" — the player must not drop you into the wall.

## By kind

- Music (.mp3 .flac .ogg .opus .m4a .aac .wav) -> headless background playback.
  kfiles stays ("goes nowhere"). Granny keeps browsing; the tune plays.
- Video/other -> full playback (fullscreen). kfiles stays underneath; the video
  fades in over it and drops back to kfiles on close/back.
- Image -> NOT media_play. Image "Play" is the kfiles-native slideshow loop (the
  in-app viewer). Stills are kfiles's job, not kplayd's.

## One player, one truth

`media_play` runs `kplayCloseAny()` first — the previous tune/film stops, the new
one starts. No two streams. (ksound owns the floor; kplayd is the pump.)

## Land-on-title (refinement, deferred)

If the title is already in the library, land the player on it (now-playing with
its art); if not, just play. v1 = just play. Land-on-title needs kfiles + kmedia
to share a library identity (a title id), which does not exist yet.

## The video-fullscreen gap — CLOSED 2026-11-27 (deck-level video mode)

The gap used to read: `media_play` fullscreens ONLY while the media slide is
already open (`o.media_slide.isOpen()`), so from kfiles, or from the kmedia
CLIENT card, a video played audio-only.

Root cause of the black picture (not a z-order typo): since C2/R2 the media
card is the kmedia CLIENT (an `.app` slide), the client opens kplayd itself and
hosts it via xdg-foreign, so the WM never receives `media_play` at all →
`video_fullscreen` stays false → `placeKplayWindow()` on map hits
`if (!video_fullscreen) setEnabled(false)` and DISABLES the real surface. The
client's own fullscreen black surface then owns the screen. Perfect audio,
black picture.

The law now: **a kplay toplevel mapping over a focused kmedia client IS the
play handoff.** The WM enters video fullscreen mode on that output, deferred
through the layout pipe (same re-entrancy rule as the media_play door), and:

1. it does NOT spawn its own host surface when `kplay_window` already exists —
   the client already exported and parented its host;
2. it calls `placeKplayWindow()` after the phase is `.fade_to_black`, so the
   already-mapped surface is enabled, positioned and raised, held at opacity 0
   until the deck is black;
3. `applyLayout` re-asserts `fullscreenZOrder()` before `syncScanoutOverlay()`
   on every pass — with a client card the deck loop raises that (black)
   window, so an unguarded layout pass buries a live video;
4. a kplay unmap while fullscreen calls `videoFullscreenExit()` (close-door
   invariant).

One state machine, one curtain, one player. Nothing here is kmedia-side:
the client keeps its fullscreen black surface as the slide BEHIND the video.


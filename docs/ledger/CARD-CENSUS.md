# CARD CENSUS — the surgery map (v2, corrected 2026-09-30, bobdotrix)

Goal: retire the word "card" everywhere it does NOT mean "the .png placeholder
on the mediaPlayer slide." That meaning is LOCKED and stays. Every other meaning
gets its proper destination word. This doc is the cut-map; it RETIRES (moves to
docs/archive) once the cuts are done. Nothing is deleted — meanings move closer
to their destination, deeper into the brain.

Rule (Barticus): don't delete, just move it closer to its destination. The old
word lives in git history and docs/archive; never rewrite history.

## CORRECTIONS (v2, after source read — facts, not theory)

  - The HOME SLIDE is NOT a zombie. The overlay tray was DEMOLISHED (2026-09-16)
    and REBORN as the home slide — a real deck slide, index 0, the launcher,
    kind .home, wired to tray_toggle. It is live and intentional. What is wrong
    is only its NAME: file tray_slide.zig + struct TraySlide hold the HOME slide
    logic. Fix = rename (tray_slide.zig -> home_slide.zig, TraySlide ->
    HomeSlide), NOT delete.
  - GHOSTTY is in source but as a special-cased CLIENT (app_id nickname in
    window.zig, the 90/s commit-storm mitigation, ft_commit_ghostty telemetry),
    not as a card/slide. This is a thick-tentacle-in-the-face smell (§2.1
    violation), a SEPARATE item from the card rename.
  - NETWORK is the right-peek info tray (network icon above the clock, plus
    battery when added). NetworkCard's open/toggle/close is vestigial dead
    card state. Rename to infoTray and delete the dead open/close.

## The meanings (system-wide, measured 2026-09-30)

  #1  MEDIA PLACEHOLDER  -> KEEP "card" (LOCKED)
      The .png placeholder on the media player slide. The wall/library tiles.
      KidulWM media.zig (MediaCard, channel cards, "cards own every pixel"),
      media_slide.zig (card_buffer/card_dirty/card_last_*),
      kmedia Wall.zig (46) + App.zig + Scanner.zig + Expansion.zig,
      kmedia docs/law/ui.md + library-model.md + expansion.md + art-chain.md.

  #2  WORK ITEM  -> "docket" (LOCKED 2026-09-30)
      TASKCARD-*.md, docs/cards/*, KSD-INDEX.md "taskcard" role.

  #3  CARD MAT / FRAME CHROME  -> "frame" (LOCKED 2026-09-30)
      KidulWM card_frame.zig (CardMatStyle, color_card_mat, card_mat_*),
      style.zig, color_card_mat call sites in media/network/files/notifications/
      tray_slide. Barticus: "Frame — if that's what frames our px's." It is.

  #4  OVERVIEW MINI  -> "mini" (LOCKED 2026-09-30)
      KidulWM overview_card.zig (the "place-card grid" tiles), server.zig
      "overview card". Keep + expand for Granny's expected UX (webOS/android
      minis). Matches the existing grid-of-minis law.

  #5  NOTIFICATION CARD  -> "notif" (LOCKED 2026-09-30)
      KidulWM notifications.zig (NotificationCard, action card). Kidul tribute,
      smaller word. Note: this file also has NotificationCard struct + group.

  #6  HOME SLIDE  -> "home slide" (word exists; rename tray_slide -> home_slide)
      KidulWM tray_slide.zig (TraySlide), server.zig home_slide field,
      card_buffer/card_last_*/card_last_notif_gen inside. NOT a removal.

  #7  FILES TILE  -> "card" (LOCKED 2026-09-30)
      KidulWM files_card.zig (FilesCard, toggleCard, card.open). Barticus is
      REDESIGNING kfiles so the file tile IS the same card as the media png
      placeholder: CFC text near-full-length, card on the right (portrait) or
      doubled (landscape), file info as a notif on the left. Same concept as #1,
      so ONE word: "card". No fcard/mcard split.

  #8  NETWORK PANEL  -> "infoTray" (LOCKED 2026-09-30)
      KidulWM network.zig (NetworkCard + NetworkWidget). It is the right-peek
      info tray. Delete vestigial open/toggle/close card state.

  #9  NOT OURS / LITERAL  -> DO NOT TOUCH
      aig/lib/std/** (72: Windows "smart card", "network adapter card").
      kidul-browser Games.zig (52-card deck). Correct uses.

  #10 GHOSTTY CLIENT  -> SEPARATE ITEM (not a card rename)
      window.zig app_id nickname + commit-storm mitigation + ft_commit_ghostty.
      This is §2.1 thick-tentacle-in-face; file as its own docket.

## Cut order (safe -> gated)

  CUT A — docs, skills, comments, prose (no build risk, run first)
    #2 -> docket, #3 -> frame, #4 -> mini, #5 -> notif, #6 -> home slide,
    #8 -> infoTray. (#7 is already "card" — no rename; #1 stays "card".)
    KSD-INDEX.md + documentation.md: "taskcard" role -> "docket".
    CENSUS-NOTES.md / HANDOFF.md: same mapping.

  CUT B — Zig identifiers (build + deploy + relog gated; compositor = daily
    driver, never restarted for Barticus)
    card_frame.zig -> frame.zig; CardMatStyle -> FrameStyle; color_card_mat ->
    color_frame; card_mat_* -> frame_*.
    overview_card.zig -> overview_mini.zig; NotificationCard -> Notif;
    NetworkCard/NetworkWidget -> InfoTray; tray_slide.zig -> home_slide.zig,
    TraySlide -> HomeSlide; card_buffer/card_dirty -> surface-appropriate word
    per file. Requires build ReleaseSafe, VM proof, .bak-swap deploy, RELOG.

## Open items (file as dockets, NOT part of this rename)

  - GHOSTTY thick-tentacle-in-face (window.zig special-casing) — separate docket.
  - kfiles redesign (file tile -> card, CFC layout per Barticus's description) —
    separate docket, not part of the rename.

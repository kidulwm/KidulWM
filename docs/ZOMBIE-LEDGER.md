# ZOMBIE LEDGER

*Every cut recorded, every watch item owned. Law: `docs/law/zombie-code.md`.*
*Scan with `python3 tools/zombie-scan.py .` and cut with `tools/zombie-cut.py`.*

A cut is **revivable**: the code lives in git at the commit named in the entry (`git show
<sha>:<path>` reprints it) and whole files live in `docs/archive/`. Nothing here is gone —
it is just not being compiled.

---

## 2026-12-03 — BATCH 1 (first sweep; 6 declarations + 7 files)

Evidence: identifier count across all 71 Zig files, comments stripped. Every entry below had
**zero references outside its own definition** — not a call, not a mention, not a string.

| where (pre-cut) | kind | name | why it died |
|---|---|---|---|
| `src/core/layout.zig:275-289` | fn | `setHorizontalSplit` | the split model moved to CloneTree/splits; this setter had no caller |
| `src/render/chrome.zig:136-176` | fn | `renderMiniRing` | superseded by the card-local ring in `overview_card.zig` (its own surviving comment says so) |
| `src/server.zig:5343-5352` | fn | `pickIntegerScale` | replaced by `pickIntegerScaleForWidth` (two live callers), which the body now merely wrapped |
| `src/server.zig:5786-5793` | fn | `loadWallpaper` | wallpaper moved into the kwall pipeline; nothing called it |
| `src/server.zig:4577-4588` | fn | `focusFirstMapped` | the ring walk has `focusNext`/`focusPrev`; this helper was never wired |
| `src/server.zig:3499-3511` | fn | `mediaSlideFocusOrSpawn` | the media slide is seated on demand now (MEGA ROACH side-step); the spawn-and-focus path is not used |

Archived whole (orphan files — nothing `@import`s them, no build root names them):

    src/core.zig                      -> docs/archive/zombie-cuts-2026-12-03/core.zig
    src/render/curtain.zig            -> docs/archive/zombie-cuts-2026-12-03/render/curtain.zig
    src/render/dmabuf_buffer.zig      -> docs/archive/zombie-cuts-2026-12-03/render/dmabuf_buffer.zig
    src/ui/app.zig                    -> docs/archive/zombie-cuts-2026-12-03/ui/app.zig
    src/ui/card_frame.zig             -> docs/archive/zombie-cuts-2026-12-03/ui/card_frame.zig
    src/ui/files_card.zig             -> docs/archive/zombie-cuts-2026-12-03/ui/files_card.zig
    src/ui/notifications.zig          -> docs/archive/zombie-cuts-2026-12-03/ui/notifications.zig

Revive point for everything above: commit **11228b8** (the last commit before the cut).
Proof the cuts were clean: `zig build -Doptimize=ReleaseSafe` and `zig build test` both green
afterwards.

### Cascade found by this cut — WATCH

  `src/core/layout.zig` **SplitKind** (line 273) and `orientationFromSplit` (line 289) became
  dead *because* `setHorizontalSplit` went. One cut exposes the next; that is the normal shape
  of this work and the reason the scan runs after a cut, not only before.

### ⚠ Needs Barticus' verdict before it is trusted dead

  `src/render/curtain.zig` is a whole rendering module with **no importer at all**. The cinema
  masking law exists (`kidulwm-curtain-rendering` skill), so one of two things is true: the
  masking moved into `server.zig` and this file is the old renderer, or the curtain feature is
  asleep and this was its only hand. The archive keeps it either way — but the LAW should not
  claim a renderer that nothing imports.

---

## 2026-12-03 — THE TWO LEAKS (data, not code)

Not zombies, but the same discipline: archived, then removed from the live tree.

    /mnt/ksd/home/public/.config/kidul-browser/history.enc.sqlite
        -> /mnt/ksd/var/archive/kidul-browser-vaults-20261203-0744/public-history.enc.sqlite
        held a COPY of the real two hosts (brax.me, duckduckgo.com) — the amnesia-audit leak.
    /mnt/ksd/var/lib/kidulwm/.config/kidul-browser/history.sqlite
        -> .../stray-var-lib-history.sqlite      the harness' own vault, uid 990.

---

## WATCH LIST (not cut — decisions, not scans)

| item | kind | why it is still here | owner |
|---|---|---|---|
| kidul-browser legacy landing stack: `LandingLayout`, `drawFavorites`, `drawPreviews`, `drawSlider`, `drawSettingsLabel` | zombie-to-be | still the SHIPPED paint. Becomes a cut the moment `Landing.zig`'s rows paint (`70398f5`) | bobdotrix |
| kmedia in-process `MediaWidget` + capture | GHOST | retired but still booted (fake `rc=-112`); needs the MEGA ROACH verdict to kill, not to notice | Barticus |
| browser declares `at_home` at depth 0 only | incomplete | `setAtHome` wrapper still sends 0; must send `Item.depth()` once the walk exists | bobdotrix |
| `build_abi_check.zig` (repo root) | orphan | only remaining orphan; a one-off ABI probe, kept because the ABI question is still open | bobdotrix |

---

## INVENTORY (41 declarations, uncut)

The rest of the first sweep's dead list — real candidates, not yet verified one by one:
`core/animation.zig` (setTarget, isClosing, MapAnimation), `core/layout.zig` (getOutput,
columnTarget, SplitKind, orientationFromSplit, borderWidth, borderColor), `core/slidedeck.zig`
(slideCount, setSplit), `ipc/message.zig` (decodeJson), `render/buffer.zig` (createRef),
`notify-bridge/main.zig` (applyRule, g_running, sendNotification) and the remainder that
`tools/zombie-scan.py` prints today.

Rule for this list: it is cut in batches with a build proof each time, never as one sweep.
Next batch takes `core/layout.zig` (5) + `core/animation.zig` (3) — same file family as batch 1.

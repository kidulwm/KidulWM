# LAW — every app is a node, every screen is sovereign

DRAFT for Barticus lock, 2026-11-27 (his ruling, verbatim):
  "if I do ANYTHING on the other screen it shouldn't have ANY impact on the laptop
   screen or any second or third screen either. ALL processes should be per screen,
   NOT generalised into a pool. Totally separate."
  "if it is on the same screen we should move it to the left just like any other
   slide BUT pause it where it was, and when back in focus have the controls showing
   so a single press on the remote starts it from where it was paused, like it never
   happened. I wouldn't auto play when back in focus."
  "the killing/quoting when another app is opened is not as good as pausing."
  "NOTHING should tear down the WM. Nothing. All apps to be treated as their own node
   to quit, taking NOTHING else out with it. Half the MEGA ROACH was the media player
   taking over the WM."
  "the app only has rights to itself and nothing else, and the backend pipes we
   organise to be focused only on what they should be and nothing has a hold over
   the pipes."

Supersedes nothing. Sharpens `screens.md` (Boss/slaves/pack — the Boss still owns ALL
truth), `media-is-a-slide.md` ruling 4/6, `fullscreen.md` ruling 2/3, and
`ownership.md` (MEGA ROACH). One boss process stays (`screens.md` LAW 1): "process"
here means STATE, PIPES and EFFECTS, never a second compositor.

## The sentence

An app may only ever change itself. A screen may only ever change itself. Nothing in
this system has the right to end the compositor.

## 1. SCREEN SOVEREIGNTY

Any input, action, spawn, close, overlay, focus move, navigation or playback change
performed with output N as the stage produces ZERO observable change on any other
output: same focus, same deck position, same z-order, same chrome, same courtesy
animations, same playback state.

Enforced by construction, not by vigilance:
- state that belongs to a screen lives on `Output` (deck, focus, chrome, curtain);
- a session-global flag whose readers include other screens' paths is a BUG. The one
  permitted global is the media STREAM itself (one player, one audio stream —
  `media-is-a-slide.md` ruling 3), and it carries an explicit owner pointer that every
  door must check before acting.
- the test for a new feature: "if the user does this on screen 2, does screen 1 see
  anything?" If yes, the design is wrong — fix it, don't document around it.

## 2. APP-NODE RIGHTS

A client toplevel is a node in the scene graph and a node in the deck. Its rights end
at its own node: create, map, move, resize, title, destroy ITSELF. It may not destroy,
hide, reorder, focus, park, or outlive anything else — not another app, not the deck,
not the compositor.

Its exit is a LEAF event: after a client quits, every other node keeps its state, the
compositor keeps running, and nothing is re-seated. The mechanical form is the
listener-teardown law (wlroots skill, 2026-11-27): detach only listeners YOU added,
never scrub a foreign signal, never let one teardown reach into another component's
list.

## 3. NOTHING TEARS DOWN THE WM

No client action — quit, flood, protocol abuse, fullscreen, a malformed configure, a
server that stops reading — may end the compositor. A compositor death is always OUR
defect, never a client's right. kushd reseating us is an ambulance, not a design: a
reseat is a violation of this law with a fanfare.

Corollary: "fatal for the app" must exist. Every client-visible problem has an
app-fatal answer (the app dies, or its window does) and never a compositor-fatal one.

## 4. PIPES ARE SCOPED, NOT POOLED

Every backend pipe or socket (kplayd, ksound, kbrain, kushd, the WM control socket)
has exactly one owner and one audience, named in `ownership.md`. No app may hold a
session-wide grab over a pipe; the compositor never blocks on a client's pipe; a dead
client's pipe is closed by the compositor without side effects on anyone else.

The organ/share-house split (`ownership.md`) is the same law one level down: ORGANS
(ksound, knetd, kushd) and the SHARE HOUSE (kplayd, kweather, kbrain, kcell) are
shared by grant and must never be owned by a front-end. A front-end that closes takes
its own seat with it and nothing else — the MEGA ROACH fence.

## 5. MEDIA IS A PAUSING SLIDE

Fullscreen video belongs to exactly ONE output (its owner pointer). Within that
output it behaves like a slide, not a seizure:

- navigation or spawn ON THE OWNER OUTPUT retires it to its card: PAUSE at position,
  the card slides left like any other slide, controls showing;
- refocusing the card NEVER autoplays. It sits paused with the controls up; one press
  resumes from the paused position, "like it never happened";
- any action on any OTHER output has no effect on it whatsoever (§1) — a movie on the
  laptop keeps playing while you work on the second screen;
- QUIT is the only action that ends the stream: closing the card, stop, or the player
  surface dying. Retire pauses and parks the session; it does not close it
  (`kplayd` verbs: `pause`/`resume` keep the stream, `close`/`stop` kill it).
- live TV does not pause (no pause on a live rail): retire drops the stream, resume
  re-tunes.

## Acceptance tests (mechanical — a patch is only legal if these pass)

A. two outputs, video fullscreen on 1 — spawn, close, navigate, open the tray on 2:
   owner pointer unchanged, curtain opacity unchanged, no teardown/park log.
B. on the owner output, navigate: log says retire/park (not "torn down"), kplayd is
   still alive, the card is in the deck, position preserved.
C. refocus the card: no autoplay. One press: resumes at the parked position.
D. kill any client (ktty, kmedia, browser, a flooding one): compositor alive, every
   other window keeps its state, no reseat line in kushd.log.
E. 5 open/close cycles in a row: zero AUDIT/SCRUB lines, zero segv, no reseat.
F. unplug/close the output holding the video: every other output keeps its deck; the
   stream is retired, not leaked.

## What dies in code (2026-11-27 audit)

- `src/input/keyboard.zig` retire switch: retires the video for ANY action from ANY
  screen. Dies — it is now gated on the video's owner output.
- `kplayStop` / card close / `mediaSlideClose` stay QUIT (correct); Escape, focusNext,
  focusPrev and overview stay RETIRE (correct intent) — but they now route through one
  gate (`Server.retireVideoOnFocus`) and retire PAUSES instead of closing the stream
  (`videoTeardown` was called on every retire: the player was killed, not paused).
- Any future session-global per-screen bool: refused at review.

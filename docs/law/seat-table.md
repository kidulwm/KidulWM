# LAW — THE SEAT TABLE (one pipe, one holder, pause never kill)

LOCKED 2026-11-27, Barticus present, GSI. Supersedes nothing; extends app-node.md §1/§4/§5
and sits beside sound.md (ksound = sole loudness governor) and kplay.md.

Barticus's ruling, in his words:

  "we still need something to control the access to the pipes — especially the sound &
  vision — because our solution to linux sound issues is to have a single source of truth.
  So the Boss process is the one who holds the truth & hands it out on request, always
  handing it to the latest request, so anything that gets moved/stopped when the latest
  request takes their pipes gets paused, & can take back the pipes when they become the
  latest request again."

  "music needs to play in the background … if only sound/music, when it is activated the
  library should disappear — but in KSD we have the KidulFlow happening, so instead of
  disappearing it should move back to the top/usersHome so it doesn't leave an empty
  screen. It takes you back to your pills to continue working while listening."

## Vocabulary (three nouns, nothing else)

  SEAT      takes the SCREEN and the SOUND. A movie. Exclusive: one at a time.
            Losing the station = pause at position + park (app-node.md §5). Never a kill.
  EAR       takes the SOUND ONLY. The screen stays the user's. Music. Background.
            A second sound request takes the EAR; the loser pauses and may ask again.
  NOTHING   an app that makes no sound and owns no stage holds neither. Opening ktty can
            never touch a movie — it never enters the table.

There is no third seat, no "background seat", no per-app "audio mode".

## The five locked rules

1. LATEST = LATEST USER-INITIATED REQUEST.
   Provenance rides every request. USER = a press (remote, pill, library, or the act of
   opening the app). APP = the app deciding on its own afterwards (autoplay, an ad, a page
   loading, a startup jingle). USER preempts instantly, always. APP may hold only when the
   table is idle or held by another APP. An app's own idea can never steal the sound from
   the user's press.

2. THE SEAT IS A PAIR; THE EAR IS SINGLE.
   A movie holds SEAT = screen + sound. Losing either revokes the pair: a movie with no
   sound is not a movie, and one revocation means one pause instead of two arbiters
   fighting. Music holds EAR only. Never two SEATs. Screens are per-output (screens.md);
   the SOUND pipe is one for the machine — so a USER press on another screen that starts
   sound pauses the holder. That crossing is allowed and only that crossing, only by a
   press, and it PAUSES (never tears down).

3. A SHORT BLINK DIPS, IT NEVER PAUSES.
   Every request carries a duration hint. LONG (a take: music, movie, a live channel)
   → revoke the previous holder: pause at position. SHORT (a blink: chime, Granny's alert,
   a key tick) → ksound DIPS the holder's gain for the blink's length and lifts it back.
   The holder keeps playing. A one-second pause for a chime makes the TV feel broken.
   ksound's own cues are NOT requests: they mix on top of whatever holds the table.

4. A HOLDER HOLDS ONLY WHILE USING IT.
   The moment an app stops using the pipes it releases; otherwise it is preemptible with
   zero grace. No app parks on the seat or the ear "just in case" — that is the MEGA ROACH
   with a nicer name (ownership.md). Idle app = no seat, no ear, no hold.

5. THE HOLDER OWNS THE REMOTE'S TRANSPORT KEYS.
   play/pause, stop, next, previous (XF86AudioPlay/Pause/Stop/Next/Prev and the remote's
   ring) go to whoever holds the table. The remote never needs to know which app is open or
   which slide is focused. That is what keeps "one press resumes it like it never happened"
   true from anywhere in the deck.
   NOTE (2026-11-27): these keys are parsed by keybinds.zig but bound to NO action today.
   Binding them to the holder is this law's first implementation slice.

## Music hands the screen back

Starting a song is an EAR request, not a SEAT request. Therefore:

  press a song → kplayd starts it → the library slides back into the deck where it came
  from (it does not vanish, and the screen is never left empty) → focus lands on UserHome,
  the user's pills → the user keeps working with music behind them.

Same shape as a retiring movie, mirrored: the movie TAKES the screen, the song GIVES IT
BACK. The library stays in the deck so going back to it is one move.

## The three truths, three holders, one protocol

  KidulWM   the TABLE      who holds what, which stage, which surface — policy only
  ksound    the PIPE       cork / uncork / dip / route / level — mechanism only
  kplayd    the POSITION   where the stream is — never copied by anyone

The WM's ENTIRE pipe surface is four messages: request, grant, revoke, release.
A patch that adds a volume, a route, or a level to that protocol is the roach. Refuse it.
The WM never turns a knob; ksound never needs to know what a slide is.

ksound already has the mechanism (verified 2026-11-27): corkNode, corkStream,
setStreamVolume, setStreamMute, plus its enforcer / floor / ladder / chime modules.
Corking IS "the loser's pipe stops delivering" at the organ. Nothing new is built there.

## Failure modes, fenced

  · THE ARBITER DIES. Grants are LEASES carrying the arbiter's epoch id. On start the WM
    rebuilds the table from the scene and ksound corks every stream not in the current
    grant list. A re-seat must never leave a movie holding a corked pipe forever.
  · A FOREIGN APP IGNORES THE REVOKE (not ours, will not pause). The pipe stops delivering:
    ksound corks it, the WM blanks/disables the surface. We never kill the app — app-node.md
    §3 says nothing tears down, and that cuts both ways: we kill nothing either. It wakes
    when it asks again.
  · THRASH. A USER request preempts instantly (a press must never wait). An APP request may
    not preempt a holder inside the first 2s of a grant, so two apps cannot ping-pong.

## Status

  LAW: LOCKED (this file). CODE: PARKED, deliberately.
  The table sits on top of the park/resume path, which is unproven until the boot pass in
  DOCKETS (movie on eDP-1, ktty on DP-3, one nav, resume). Arbitration built on an unproven
  pause is a sand castle. Order: boot-verify app-node §5 → implement this.

## Acceptance (when it is built)

  1. Movie holds SEAT. A page autoplays: nothing happens. A press on another app's play:
     the movie pauses at position, its card stays.
  2. A chime while a movie plays: the movie dips, keeps playing, comes back up.
  3. Music holds EAR, user sits on UserHome, library in the deck, screen never empty.
  4. Remote play/pause hits whoever holds the table, from any slide.
  5. WM killed and restarted mid-play: the table rebuilds, no stream left corked, no zombie.
  6. Nothing in the table's path ever calls a mixer level except ksound.

## Relationship to existing law

  app-node.md §1/§4/§5   the gate + retire/park this law arbitrates over
  sound.md              ksound remains sole loudness governor; the table never sets a level
  ownership.md          organs hold truth; the table is policy, not a seat at the mixer
  kplay.md              kplayd remains the position's owner
  media-is-a-slide.md   music starts → library returns to the deck → UserHome (this law)
  screens.md            one sound pipe, many screens: the press is the only crossing
  fullscreen.md §3      RETIRE ≠ QUIT; the table can only ever ask for RETIRE

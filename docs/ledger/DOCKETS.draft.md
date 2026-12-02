# DOCKETS — the priority list (draft, k'ified 2026-09-30, bobdotrix)

NAME (Barticus, locked): "dockets" = the delivery-driver paperwork he hated.
It stopped him thinking. B&B works because the agent carries the dockets so he
thinks the next thing — that is the agent's job, mastered beyond any human.
The name is the promise: paperwork handled, mind free.

The dockets are the priority list of open work. Each docket carries four fields
so it can be fired by a cue and read by a sysadmin who needs to know WHY it
exists and WHAT it klinks to before touching anything. The ledger (CENSUS-NOTES)
holds the live state; the dockets hold the open work. Not a diary, not the law.

Docket fields:
  cue      which cue-word fires it (gr / ksd / kmedia / next)
  why      the verdict/root-cause that birthed it (traces to CENSUS-NOTES)
  klink    which parts of the brain this docket connects to (its blast radius)
  done     done-when, one testable sentence

KLINK (Barticus, locked): a klink is when two or more parts of the brain connect.
The brain's links.yaml already holds the AUTOMATED klinks (state -> action, fired
on a schedule); a docket's klink field names the STRUCTURAL ones (what it affects).
Same connective tissue, two faces. The correlations view is the full klink graph
— the sysadmin's "what breaks if this goes south" map, derived, never hand-kept.

Cue words (the aliases — Layer 1, kept small):
  gr       GREAT RESET — read order: SYSTEM.md -> KSD-INDEX -> CENSUS-NOTES
  ksd      KidulWM / compositor / system dockets
  kmedia   kmedia / kplayd dockets
  next     the top non-DONE docket, by priority. ORDER (2026-11-27 lock, amended 2026-11-28 by the boot-test read, and 2026-11-28 22:00 by the house-law night — both amendments awaiting Barticus's word): 0. HOUSE LAW: KDEV D VERSIONED — DONE 2026-11-28 (ea11f85, signed B&B, pushed, clean; verified 2026-12-01); then RETIRED-WORDS PURGE — DONE 2026-12-01 (mark compiled in, `zig build mark-test` PASS, vocabulary marked RETIRED, dead path gone). 1. KTTY IDLE BURN — fix landed (ktty fefa62b) and is ON THE DRIVE since 01:10 (sha 0a92c6b4…); HOST DEPLOY waits on Barticus's boot verdict. THE TEARDOWN SEGV IS CLOSED: it was the scrub build, deleted in 66a35f1, and the newest boot proves it (three window closes, no AUDIT/SCRUB/SEGV). THE BOOT TEST IS DONE: hotplug PASS, fullscreen PASS, DP-3 PASS, close reasons PASS, TV sound untestable (HDMI drop-in parity-off). 2. HDMI SINK BACK ON + the sound re-read on a Kogan boot. 3. kernel.log drain (stops at 181s). 4. ktty residual ~17 commits/s at rest. THEN COLUMNS first cut — ktty multiples + bar counts + paging on a flow screen (docs/law/columns.md). LATEST DONE (2026-12-02 18:09): THE WALL GETS ITS PICTURES AND ITS SPEED BACK. Barticus: "the live tv and movie etc section still has the same issue" (sluggish between pills), and the TV wall drew titles where the packs already carried logos. Three faults, one root each. (1) The client never read tvg-logo — every channel card drew a placeholder while 34 logos sat unread on the drive; tvg-logo is now the card's art_path, painted CONTAIN on the matte with 15% pad (host parity media.zig is_logo; COVER would crop a wordmark). No pack needed editing: an earlier pass that added 12 logos to the system pack was reverted byte-for-byte and its logo dir archived to /var/archive/tv-logos-usr-share-20261202/. (2) The wall had TWO channel sources: the stale shipped scrape /usr/share/kidul/tv/au-qld.m3u (26 channels, no logos, TVSN / Sky Racing / Mr Bean Animated) plus the household pack, and upsert dedupes by SLUGGED NAME so "ABC TV" and "ABC TV (QLD)" both survived — ~60 cards, ~8 near-duplicate pairs. His word was "yes clean out the packs please": the system pack is archived at /var/archive/packs/au-qld.system-pack.20261202.m3u and the household pack (34, tvg-logo on every one) is the only source. (3) THE SLOWNESS: cards decoded FULL-RES posters (5.4 MB, 1000x1426) and rebuild() DESTROYED every decoded surface on a category switch, so each pill hop re-decoded 2-3 posters inline on the UI thread. kmedia_img_decode_fit now box-reduces to 560x840 (2.4x card, 2x focused card, 1.4 MB) and art_cache keys surfaces by PATH, surviving rebuild (art.items borrows; 192 MB purge inside prewarm; invalidateArt drops one entry so a picked poster reloads; surfaceOwnedByWall stops a borrowed surface being destroyed twice — the strip cache was also a latent use-after-free for exactly that reason). walltest KMEDIA_WALLBENCH=1, 12 renders per pass, same library both runs: cold 54 ms mean/187 max -> 26/61, warm back-pass 30 -> 9, pill hops 67/128 -> 2/3. AUDIT he asked for, on the record: no network on open, focus or landing (the tree's only fetch is the art picker, user-initiated, media-cards only); no background scan and no fanArt/backdrop polling; 308/308 real art files decode clean, so prewarm has no corrupt-file retry loop; MOVIES DUPES ZERO (118 items, disjoint roots); 57 of 118 movie items have no poster ON DISK and correctly draw the placeholder (content gap, art picker is the cure). Deployed ahead of boot 34: kmedia sha 56b30494…, drive ro, one mount; rollback kmedia.bak-20261202-1753 (pre-session) + -1809 (this build). SLIP RECORDED: the 17:53 logo-only build was replaced without its own .bak — reproducible from kmedia fb943ef. Law: art-chain.md §Warm. Prior: (2026-12-02 17:40) THE WALK UP + THE WORDMARK + THE LIBRARY'S TOP. Barticus: "back up takes you to an empty screen, it should go back up to the KidulHome ... remove the 'Kidul TV' banner/title from above the usersBar ... the library needs to do the same as the browser." KidulHome is now the state with NOTHING FOCUSED — `SlideDeck.atKidulHome()` = empty deck OR `.before_first`, and every landing path keys on it (it keyed on `slides.len == 0` alone, so ↑ out of the usersBar drew wallpaper); the transition is logged, unit-tested, and probed headless (ON → OFF → ON, boot and ↑ frames identical bar the clock). The "Kidul TV" wordmark is gone (landing.md §6 had already ruled the mark replaces it) — above the bar: face, pair, mark. The Library (kmedia) now DECLARES the WALL as its top spot, so ↑ at its landing leaves to the usersBar and ↑ again reaches KidulHome. Deployed 17:40, kidulwm d4120aa2… + kmedia 1f5a5b8d…, drive ro, one mount; rollback usr-local-bin-20261202-1740.tar.gz. Riders: kmedia Debug→ReleaseSafe and the sink-caps commit 3161a19. LATEST DONE (2026-12-02 14:30): THE MARK'S HOME — the hero was painted by the `.home` CARD painter and KidulHome is the empty deck, so a boot showed the pair with no mark; it now rides `users_bar.paintLanding` on the landing overlay (server calls renderLandingToBuffer), home-test's landing case calls the product's pass instead of re-drawing the pair (that copy is why a missing hero shipped green), and the little one became THE THIRD EYE — 54px, its point 8px above the lids, `markCentreY(face)`. Witnesses in home-test + usersbar-test @1x/@2x PASS; deployed 353c253 (sha 9336a8b7…). Docket 93 it creates: KidulHome's own `.home` + the balls at the bottom. Prior: THE MARK SHIPS AS DATA — Barticus's master emblem (true inverted kite, pointed base, one keyhole cut) off the dongle into src/ui/assets/kidul/, drawn by src/ui/emblem.zig (@embedFile + cairo stream decode, theme-immune, no tint). CFC'd hero on KidulHome above the status sections (h x 0.25, pair centred) AND the little one above Bob's face on the usersBar (72 logical px, centred in the air the face's own rect leaves — HOME_FACE_LOGO_ROOM's slot). Witnesses in home-test + usersbar-test @1x/@2x, all PASS; deployed e9113c2. Open docket it creates: the LOGIN screen (kiduldm) still draws the OLD emblem_mask.png — one mark everywhere is the next word. Prior: the TONES RE-CUT THE SAME DAY — HE CALLED THEM UGLY. The five-tone first cut (a tinted pill on all five) is DEAD: an idle segment draws NOTHING and its word wears the track border's #4d4a40; the tone appears ONLY on the focused pill (90/255 fill + gold ring) — "the colour comes in ONLY when the pill is in focus". Track size untouched ("the size of the Bar is good"). Same commit: the HOME FACE is bobPI's, PX FOR PX — uncut pair + the L-stroke nose, box = the reference footprint 300x122 at BOBPI_SCALE 1.0 (the old fit drew 784px: "WAY TOO BIG"); the pill's shrunk face + hook nose RETIRED. Witnesses 4b/5 in usersbar-test PASS @1x and @2x; deployed ed4e999 (sha cf365e68…), proof owed on his boot. Prior: usersBar pill tones (39eb879), lane-correct for one hour. THEN SEAT TABLE code — parked on the same boot proof. Docket 62 KDEVD rides after. Prior legal cut: host-parity.md.

93  KIDULHOME OWNS A .home SLIDE; THE BALLS POINT AT THE USERSHOME  [OPEN — POLISH, PARKED BY HIS WORD]
         cue: next
         WHY. Barticus, 2026-12-02 14:35, after the landing fix: "we decided a while ago to call
         the landing the 'KidulHome' so it probably should have its own .home as we maybe putting
         your balls or just 1 ball to indicate there is somewhere to go at the bottom & that is
         the usersHome BUT that is polish candy fr later". So the LANDING is KidulHome — the
         empty deck (kidul-flow.md) that owns no placement of its own today — and the balls at
         the bottom would say "there is a slide to the right" = usersBar. NOTE for whoever cuts
         it: the hero mark now rides the landing OVERLAY (`users_bar.paintLanding`, 353c253);
         giving KidulHome a real `.home` placement does NOT move the mark back to a card
         painter — mark.md still rules one mark per surface, and the overlay stays the boot
         surface because at boot there is no card to paint on.
         KLINK. server.zig deck/slide list (`.home` registration, tray_toggle spawn), landing.md
         (the empty-deck ruling + the mark's two placements), users-home.md §6 (the balls' size
         law — ONE ball language, do not invent a second), chrome.md CFC, kidul-flow.md, styles
         (THE PILL + the balls). Blast radius: slide order, the boot landing, the mark's surface.
         DONE WHEN. A boot lands on a KidulHome that is its own `.home` placement; the balls at
         the bottom read "one more to the right"; one key/swipe lands the usersBar — with the
         hero still on the boot surface and the pair's rects unchanged (both harnesses green,
         pixel witnesses posted).

92  THE WEATHER HALF — KWEATHER TO THE PAIR, AND THE TRAY THAT IS AN ICON  [OPEN — PROOF DELIVERED 2026-12-02 (boots 28/29): the producer's reading line AND 18.3° with min/max + glyph ON THE GLASS; his verdict, 'it works a treat'. The wait is now drawn as THE RIM — 0d46a35: the moon carries the beacon's amber while there is no reading, at TWICE the reading rim's width and BREATHING (a halo in the same ink); past 90 s it stands steady. Bob's balls retired from here to src/util/load_balls.zig — vertical, small-top/big-bottom, one lit at a time — reserved for kbrowser's Downloads indicator. Reader fixed the same night: the warning tick now POLLS (2 s miss gate, monotonic ms, first poll always runs) — the "ages" boot was a read that waited for the next MINUTE tick, not the producer. REMAINING: condition-icon size ("WAY too small" — polish, his call) and the rim/breath boot verdict]
         cue: ksd
         WHY. The pair was seated and half-lit; since 318fda9 BOTH columns have a painter (clock 34*scale
         beacon strip + gold time + 3-line date on the right, moon + temp + min/max + glyph on the left)
         and the weather column is the left peek's own pill, restored. What is still missing is the
         PRODUCER of the numbers, not the look.
         The pill's poller died with it, so nothing in the compositor writes a reading — /home/dad/dev/kweather
         exists as a daemon and CONSUMES the same cache, it does not produce it. Barticus: the pair is
         "face · time · weather · balls", so a column with a moon and no numbers is a docket, not a
         finished seat.
         OPEN QUESTIONS FOR BARTICUS (UI calls, not mine):
           (1) temps / icons come from kweather over IPC — which shape, and is the moon a phase glyph
               or a drawn shape?  ANSWERED BY THE RESTORE (2026-12-01): the moon is a DRAWN shape
               (src/util/moon.zig, phase computed from the clock — no producer needed), and the
               numbers arrive as the CACHE FILE the pill always read, not over IPC. The only open
               question left is WHO WRITES THAT FILE on KSD (see STATE below).
           (2) the tray/beacon row: ANSWERED (deba73d) — it is not a text cell. The clock
               painter draws the LIVE network widget in its 34*scale strip (the same
               renderPeek the peek calls), and the card repaints when network.generation
               moves, so the beacon is the real icon set with no second drawing of it.
         GATE. Nothing here may invent a number. A blank cell is honest; a plausible 18° is a lie.
         Note also: the network 2s scan still has only the beacon icon as a reader — it dies when this
         docket seats the tray, not before.
         STATE 2026-12-01 22:35 (318fda9, deployed, ro again): THE COLUMN IS SEATED. The painter was
         never lost — 46757df deleted the pill on 2026-09-17 and db3103f is the state immediately
         before it, so src/ui/weather.zig + src/util/moon.zig came back from there and
         src/ui/kwidget_weather.zig hosts them in the pair's LEFT box at the pair's one factor (same
         adapter shape as the clock column). Boot verdict on deba73d also moved the pair: PAIR_TRIM
         0.75, PAIR_MARGIN 28 -> 16. An unavailable reading now paints the MOON ONLY — the old
         fall-through drew a gold 0° from current_temp = 0, the exact lie this GATE forbids, and it is
         dead. WHAT REMAINS IS THE PRODUCER: KSD has no python3, the old fetch timer died with the
         pill, and the reader now tries $KIDULWM_WEATHER_CACHE -> /run/kidulwm/weather/home.json
         (system-owned, root-writable, fixed — never $HOME-derived) -> $HOME/.cache/kidulwm/weather/
         home.json. A fetcher running as a root act and reaching the internet is a krouter-stance
         question (docs/law/krouter.md), so it needs Barticus's word before code: (a) a root body act
         looping every 15 min, (b) the cued app doing the fetch, or (c) the host doing it before every
         deploy (rejected: a stale number on the glass is still a lie).
         STATE 2026-12-02 00:50 — THE PRODUCER IS BUILT AND DEPLOYED (kweather 7715845). He answered the
         krouter-stance question by asking for the temps: one root `service` body act in the usher's bill
         runs kweather-fetch, which GETs Open-Meteo and writes /run/kidulwm/weather/home.json atomically in
         the painter's own shape (config /etc/kidulwm/weather.conf; poll 900s, retry 60s; TLS from the
         image's own CA bundle). PRODUCT DEFAULT = BALI — his own words — and it is a real location rather
         than a fake 0 deg, so the GATE above survives intact; a box overrides the conf (this one says
         Toowoomba). Proven: the deployed bytes with the deployed conf printed "14.7C code 0 min 13.5 max
         24.6" from the live API, and the harness fixture is the same JSON shape ("weather reading true").
         STILL OWED: the boot proof — a reading line in the fetcher's own log and temp/min-max/glyph on
         the glass. HIS DOUBLE ACT (one location answer sets the weather conf AND the system timezone) is
         RIGHT and folds into docket 91, the one atom for every setting; not built yet.
         STATE 2026-12-02 01:45 — BOOT 26 RAN THE PROOF AND IT FAILED ON ONE DIRECTORY, NOW FIXED (kweather
         0249ff1, deployed sha 1c7f93f4…). The fetcher's whole log was 3 lines: conf, NameServerFailure at
         ~2 s (the act is seated at 2.1 s, DHCP writes resolv.conf at 13.5 s), then FileNotFound at ~62 s.
         The second is not network: the GET succeeded; writeAtomically used a single-level mkdirat and /run
         is a fresh tmpfs with no /run/kidulwm, so the reading was dropped. createDirPath + retry 10 s.
         The pair also rides BOTH homes now (KidulWM 5bfa0a3): KidulHome = the empty deck, so a transparent
         per-output overlay paints it over the wallpaper (enabled only while that deck is empty), and the
         `.home` card paints it through the same paintPair call — same w/h/scale into place(), so the rects
         are the UserHome's by construction. Proof without a compositor: `zig build home-test` (asserts the
         rects at 1080 and 4K@2, PNGs in /tmp). PROOF STILL OWED: this boot's reading line and the numbers
         on the landing AND the UserHome. Also open: the `.home` card's WEATHER section still says "no data"
         beside a live reading; the landing gets the logo when the mark art lands.


91  THE KIDULBAR — ONE ATOM FOR EVERY SETTING  [OPEN — 0 of 3: law drafted, nothing built. LAW GAINED A SECOND HEAD 2026-12-02: docs/law/location.md — the location answer is a TRIPLE ACT (weather conf + clock + channel pack); the atom now owns that transaction too]
         STATE 2026-12-02 01:05 — Barticus asked for the triple act and for the channels to come
         from the same answer. Frozen as docs/law/location.md (locked): ONE file, /etc/kidulwm/location.conf
         0600 root, three writers (weather -> kweather-fetch; clock -> /etc/localtime, a 419 B TZif that
         needs no tzdata tree; channels -> /usr/share/kidul/tv/<pack>.m3u), and the DISCLOSURE MAP that
         the security answer lives in: coordinates leave as a 0.05-degree cell, the router/ISP is the
         floor, the browser and email must be brigs (OWED), and inside a brig TZ is UTC with no
         /etc/localtime and no position file mounted. All three writers exist on the drive for this box;
         the ATOM (asking the one question and committing the three writes as one transaction, clock
         failure blocking the rest) is what is not built.
  cue:   ksd
  why:   Barticus 2026-12-01: "a 'dynamic default' suggested by us 'reset by the user' so a simple
         'focused pillsBar' where left = softer & right = brighter while on the 'lets call them
         KidulBars' ... the same as we do with the 'drive % for a new setup' we >>> KidulBar it & all
         our settings can be 'just another KidulBar on the settings app ... down moves to the next
         subject & left/right changes the current settings ... i think we may be able to do ALL our
         setting in the same way'". He is promoting house law, not inventing it: claim-carve's
         fill-bar (TV 50% default, LOCKED 2026-11-23), portable-homes' "percent-of-drive,
         cancel-default, full extra beat", and picture-comfort's lamp dial are the same atom. So the
         law gives it a name and makes it universal: label + value + seed + stops, one geometry,
         up/down = subject, left/right = value, enter = the bar's verb, escape = back — the four
         keys a clamshell remote already has. Everything degrades to the atom (toggle = two stops,
         action = one stop that fires, list = a page of bars); TEXT and HYBRID are declared members,
         not exceptions — the browser's searchBar (text field + search/direct-https switch in
         end-segment pills, Renderer.zig:613) is the reference hybrid, and the family is defined by
         resemblance plus the grammar, not a closed list: "its just what we come up with that looks &
         works like a pillsBar, just some we hybrid if needed". NAMED: THE KIDULFLOW KIDULBAR STYLE
         — horizontal bars only, never vertical, up/down between them, left/right inside the focused
         one; and the focused bar OWNS left/right while focus is on it (the notifications.md §12 claim
         logic), because KidulFlow already uses left/right to move between slides and both cannot be
         true at once.
         The invariant that makes it trustworthy: THE SEED IS OURS, THE VALUE IS THEIRS — a user's
         number is only ever changed by the user, our suggestion moves only by a versioned
         migration, and enter resets to the seed in one press.
  klink: docs/law/kidulbar.draft.md (§1 atom / §2 grammar / §3 degenerate forms / §4 seed+reset /
         §5 commit policy / §6 flow+silence / §7 pills-are-apps / §8 precedent / §9 the test) ·
         docs/design/claim-carve.draft.md:259 (fill-bar, TV 50%, extra consent beat) ·
         docs/design/portable-homes.draft.md:153 (percent-of-drive, cancel-default) ·
         docs/law/picture-comfort.draft.md §2 (the lamp dial, first KidulBar) ·
         docs/law/input-trust.md (remote + Planck, arrows only) · docs/law/kid.md:46 (settings /
         person) · docs/law/users-home.md §7 (pillsBar, different thing).
  done:  1. a settings page renders entirely from a TABLE — one drawing path, and a bar with no
            seed/label/commit-policy fails the build.
         2. the four-key grammar works unchanged from Planck and from the clamshell remote; every
            change emits label+value+unit to the flow layer (blind-usable) and to nothing else.
         3. the lamp dial from docket 90 is re-expressed as the first KidulBar with no special case,
            and reset-to-seed round-trips.

90  PICTURE COMFORT — PASSTHROUGH PICTURE, ONE LAMP AT THE OUTPUT  [OPEN — 0 of 3: law drafted, nothing built]
  cue:   kmedia
  why:   Barticus 2026-12-01 killed the picture-modes idea at the source: "we respect the makers
         decisions in AV & we present 'as it was intended' no BS ... the sound is a perfect example
         'any thing you do to it Actually downgrades the quality' all we want to do is 'not hurt
         grannys eyes from a long session'". Verified industry practice backs him: every TV picture
         mode except Filmmaker Mode ADDS processing, and Filmmaker Mode's method is SUBTRACTION
         (no motion smoothing, correct aspect, untouched colour and frame rate). So KSD subtracts
         everything: the picture path is passthrough, and the only comfort code lives in the OUTPUT
         stage, after the composite — a LAMP (linear whole-output scale) plus an optional KNEE
         (highlight roll-off, identity below the threshold). Percent of panel peak, not nits
         (his ruling). Per-output policy ALWAYS_ON / ON_EXCEPT_MOVIE (default) / ALWAYS_OFF.
         Auto-movie is invisible for free: the compositor already holds black while kplayd's
         surface maps (fullscreen.md, server.zig:29-37), so the lamp changes behind the curtain —
         no step, no flash, no pop. TV keeps the lamp (couch sessions), Movie drops it (pure
         playback). No notifications of any kind: "no notifs needed".
  klink: docs/law/picture-comfort.draft.md (the law, §1 passthrough / §2 lamp+knee / §5 auto-movie /
         §6 silence / §9 the proof) · docs/law/fullscreen.md (curtain+fade, the anti-flash and the
         black window the switch hides behind) · docs/law/kplay.md + src/ipc/kplay_client.zig (the
         class assertion, which does NOT exist yet) · src/server.zig:29-37 (curtain state machine) ·
         src/server.zig:3878 (card categories .movies/.tv/.music — the same three classes) ·
         docs/law/users-home.md §7 (chrome layer, separate) · skill kmedia · OUTPUT stage (no
         brightness machinery exists in src/ today — new code, not a renderer change).
  done:  1. the pixel-identity test: comfort off => every pixel equals the decoded frame, bit for
            bit; night on => identity below the knee, monotonic downward above it, colour gains
            R=G=B equal; a grading transform in the picture path fails the build.
         2. per-output policy with the three states, ON_EXCEPT_MOVIE the default, and THE DIAL:
            one remembered lamp percentage (range 10-100) whose value IS the default from then on,
            seeded at 55 (night) / 75 (long session), knee derived as lamp+15 so one control cannot
            contradict itself. Persistence keyed on connector + EDID hash, never a hotplug index.
            Round-trip test: set an arbitrary %, restart, same number comes back on that output and
            not on another. No UI notice anywhere.
         3. kplayd asserts media class on the kplay IPC; with the assertion missing the policy
            degrades to ALWAYS_ON (safe failure), never to inferring the class.

89  TYPE FLOOR — GRANNY SIZED, AND A TEST THAT KEEPS IT  [DONE 2026-12-01 — ktty 809c358 + 7ab78af; proven red->green]
  cue:   ksd
  why:   Barticus 2026-12-01, naming the real nightmare rather than a preference: "some kids may
         want size 10 BUT I never want to see a size 10 anywhere. The reason is 4K screens: when
         you put a 10 on a 4K with no upscaling it is stupid, and makes booting a fresh OS a
         physical nightmare in the terminal. SO we ship Granny sized & the 4K issue is gone for
         good." The law is now in the compositor: kwidget_grid.MIN_TYPE = 17, minCompress()
         derived from the floor, typeLadder() the single source of sizes, Visible.hidden_type_floor
         — the pair hides rather than shrinking (tests sweep 720p..5K and slots 40..140 logical px,
         b29260b). What is NOT yet true is the terminal half. ktty already ships the right VALUE:
         Config.zig:271 sets font-size = 20 with Barticus's 2026-10-29 comment "we ship big on
         purpose: 20pt terminal text reads from the lounge couch without squinting ... let
         sysadmins take their glasses off". But the value has NO GUARD, and UPSTREAM GHOSTTY'S
         DEFAULT IS 12 — so the next rebase or fork-merge quietly reinstates exactly the 10-px-4K
         nightmare he named, with a green build. Worse, the tree still TEACHES 12: src/cli/help.zig:46
         offers `--font-size=12` as its example, and src/apprt/embedded.zig:474 documents "if 0,
         default font size will be used" — documentation that argues against the law in the same
         voice as the law.
  klink: docs/design/font.draft.md (the written law) · src/ui/kwidget_grid.zig MIN_TYPE ·
         ktty src/config/Config.zig:271 (the value) · ktty src/config/Config.zig "changed" test
         (where the guard goes) · ktty src/cli/help.zig:46 (teaches 12) · ktty
         src/apprt/embedded.zig:474 (inherit path) · docs/law/users-home.md (the pair on glass) ·
         skill ktty · bobPI slot call (open question 4 in the font draft: grow to ~93 logical px or
         run face-only).
  done:  ktty carries a guard test that fails the build if the shipped font-size default drops
         below 17, the CLI help no longer teaches 12, and a forced 12 (simulating an upstream
         rebase) goes red.
  LANDED 2026-12-01: ktty 809c358 — KSD_MIN_FONT_SIZE = 17 + a test asserting the SHIPPED
         default (Config.default); cli/help.zig example 12 -> 18. Proven three ways in one run:
         20 green (77/77 tests), forced 12 red at that exact assertion (76/77, test named),
         20 restored green. ktty 7ab78af — the second owner found while writing the guard: the
         EFFECTIVE size is the kidul apprt override (apprt/kidul/App.zig:51), which was a bare
         20 with no test over it, so the guard could have gone green while the terminal ran
         small. KSD_HOUSE_FONT_SIZE = 20 now sits beside the floor, the apprt pins it from
         there, and the test asserts floor, house-vs-floor and default-vs-house.
         STILL OWED (not part of this docket's done): the TWO DEPLOYS — a rebuilt ktty must go
         to /usr/local/bin AND /mnt/ksd, then a boot to prove it. And bobPI's slot call.


  SEAT LANDED 2026-12-01 — 0204894 (worker, reviewed) + d63fa4c (review fix). NOT DONE: no boot yet.
         - one paint call at the end of users_bar.renderToBuffer(), after renderCard(). Diff adds ZERO
           wlroots objects (grep for wlr_scene_buffer_create | wlr_scene_node | wlr_buffer_create is
           empty), which is docket 80's finding proved rather than argued.
         - faceRect() derives the face box from peekRect() + peekFitScale — the same two things the
           face node draws with — so EYE_W / EYE_H / EYE_SCALE_MAX are untouched. The face is never
           shrunk to make room.
         - only .full paints. On a panel that cannot hold the pair beside a full-size face it goes
           SILENT rather than push a column into the face (draft §8 stage 3).
         - the minute tick now marks the card dirty: the card is a static re-render, so without it the
           pair's clock would freeze on a picture nobody redraws. The timer stays; only the peek's own
           refreshClock calls go.
         - TRAP CAUGHT IN REVIEW, fixed in d63fa4c: the worker put the pair's clock formatter inside
           peek.zig — the file THIS DOCKET deletes. The pair would have lost its clock in the
           retirement commit, silently, green build. Now src/ui/kwidget_text.zig owns Tm / localTm /
           localOffsetSeconds / formatClock / ordinalSuffix / weekdayName / monthName / ModelText;
           peek.zig keeps aliases that vanish with its Time seat; server.zig imports the new module.
         - HALF-LIT, HONESTLY: time + date paint. moon / temps / icons are BLANK — the weather pill
           and its poller were removed 2026-09-17 and nothing replaced them, and the beacon is a cairo
           icon rather than a string. Not invented, not faked. Filed as docket 92.
         - unverified: the glass. Card pixels, the per-minute repaint hitch, and whether the pair reads
           as the house beside the face are all unproven without a boot.

80  WIDGETS — SEAT THE PAIR ON TOP (THERE IS NO LAYER), RETIRE THE PEEKS AND THE GHOST  [OPEN — 2 of 3: seat BOOT-PROVED (deba73d on glass), weather column 318fda9, PEEKS RETIRED AND DEPLOYED (a006da1 — band, EXIT dots, counts, click router and logo out; archived in docs/archive/peek-retired-2026-12-01/). THE GHOST (the in-process MediaWidget) is the last third]
  cue:   ksd
  why:   Barticus 2026-12-01: "there is no media widget any more ... it shouldnt exist" — and the code
         agrees with him against the logs. src/server.zig:3169-3170 already calls src/ui/media.zig plus
         the fullscreen-video machinery "wired but unreachable from the toggle — they retire in phase 3",
         and the media card has been the kmedia CLIENT (an .app slide) since C2/R2. But src/main.zig:52-54
         still starts the in-process audio capture thread at boot, unconditionally, and it prints
         "stream connect failed: pw_stream_connect rc=-112 (Host is down)" at 0.547 s in ALL 26
         compositor boot blocks. The 23:51 boot report read that line as a live widget fault; it is a
         retired widget paying boot-time rent, and its only reader (src/ui/media.zig:1210, bands() into
         the rungs) sits inside the widget the toggle can no longer reach. The peeks still stand in code
         though docs/law/users-home.md §7 already rules them RETIRED in stages after Home's composition
         stands (order of cuts step 5: "time + weather flanking the face; the peeks retire"). He supplies
         the sequencing nobody had written down: the peeks and the old Time seat come out the SAME DAY
         the pair takes the top of the chrome pass, so no day carries two clocks.
  klink: src/main.zig:52-54 · src/core/kmedia.zig · src/ui/media.zig + media_slide.zig + test_kmedia.zig
         (the unreachable set) · src/ui/peek.zig + server.zig peek call sites (:1232-33, :4763-4788) ·
         docs/law/users-home.md §7 · docs/design/kwidgets-toplayer.draft.md · tools/ksd-boot-report.py
         (its kmedia line must stop hunting a component that no longer exists).
  done:  one boot whose compositor block carries NO "stream connect failed" line, and on which the peeks
         are absent while face · time (net tray above, clock/beacon, calendar below) · weather render at
         the TOP OF THE EXISTING CHROME PASS — no new layer, plus both removals in one commit family.
  FINDING 2026-12-01 (Barticus: "is it even a layer anymore ... if so we cut down yet another chunk of
         code"): YES, it is not a layer, and the chunk is real. `grep -rn "filterLayer|filter_layer|
         top_layer|topLayer" src/` returns ONE hit — a comment in kwidget_grid.zig:3 pointing at
         users-home.md §7. The chrome already renders above every client surface (server.zig:1131), and
         the single-layer rest-state path (:2257) is where the pair belongs. So step 1 IS DELETED —
         there is nothing to birth: no buffer, no surface, no scene node, no protocol object, no
         lifetime, no per-layer damage tracking, no alpha compositing of a whole extra surface. What
         remains is one paint call at the end of a pass that already exists, and the model wiring.
         ALSO FOUND, and it would have cost a day on its own: src/ui/app.zig — the file that looks like
         it owns the weather/moon/time painters (MainWindow.draw, Gauge, WaveGauge) — is NOT in
         build.zig and does not parse (`pub fn init(allocator: std.mem.Allocator) App)`). It is a
         tombstone, and the live chrome is in server.zig. Tombstoned in place, archive-not-delete.
  state: 0. the ghost one-liner — LANDED 2026-12-01 (2dd3a4b, signed B&B, pushed). src/main.zig no
            longer calls kmedia.start() and no longer imports the module; the comment there carries the
            whole case. Module + widget stay for phase 3 (two lazily-analysed importers remain, so no
            kmedia capture code is emitted at all).
            DEPLOYED 2026-12-01 08:05 — ReleaseSafe (house law: host-parity.md PROFILE), 8,569,424 B,
            0755 root:root, sha 4ba36c45…, stamp 3db04fd. TWO VARIABLES IN ONE DEPLOY, declared: the
            profile (the drive had been carrying a 38,711,669 B DEBUG build) and the ghost cut.
            Outgoing binary archived: /mnt/ksd/var/archive/usr-local-bin-20261201-0805/kidulwm
            (38,711,669 B, sha feca3cb5…). Drive back to ro.
            PROOF OWED ON THE NEXT BOOT: `rc=-112` GONE from /mnt/ksd/var/log/kushd-kidulwm.log (it was
            in 26 of 26 blocks) and the boot-relative timings re-read, because the profile changed.
            Rollback: remount rw LABEL=KSD-root, install the archived binary 0755 root:root, remount ro.
         1. topLayer born
         2. same-day peeks + old Time seat out, Time column seated (spec: the draft doc)

81  THE SHARE DIR NOBODY SHIPS — /usr/share/kidulwm DOES NOT EXIST ON THE DRIVE  [OPEN — deploy-only, cheap]
  cue:   ksd
  why:   Two system paths are written in code and have never been installed. build.zig:339 installs
         config/keybinds.conf to share/kidulwm/keybinds.conf on every build; src/core/theme.zig:191-193
         searches ~/.config/kidulwm/theme.toml -> /etc/kidulwm/theme.toml -> /usr/share/kidulwm/theme.toml.
         On the drive (checked 2026-12-01): /mnt/ksd/usr/share/kidulwm DOES NOT EXIST, /mnt/ksd/etc/kidulwm
         EXISTS BUT IS EMPTY, and there is no theme.toml anywhere in the tree. So all three candidates miss
         and the compositor runs on compiled defaults; keybinds.conf has never been installed at all.
         Same class as the dead rkt-dashboard path: a path in code with nothing at the end of it, and
         silence when it misses.
  law:   Barticus 2026-12-01, the permission pattern for data every user needs: dir 0755 root:root ·
         files 0644 root:root = owner rw, everyone else ro. NOT 0444 (root could not update without a
         chmod) and NOT 0666 (the six world-writable logs in /var/log are the cautionary tale). The ro
         mount is the second lock. Ownership is applied IN THE DEPLOY, not by a hand chmod, or the next
         cp lands it 0664 dad:dad and the law rots.
  klink: build.zig:339 · src/core/theme.zig:180-195 · the LABEL-mount deploy ritual · the keybinds loader.
  done:  after a deploy, /usr/share/kidulwm exists 0755 root:root carrying keybinds.conf 0644 root:root,
         and a boot LOGS which theme path it loaded (or "compiled defaults") instead of defaulting in
         silence — or the two dead candidates are deleted and the law says defaults are the design.
  state: nothing to build; needs a deploy window + one log line.

NET — THE FIRST-CONNECTION LANE (opened 2026-11-30 23:30 by the boot-21 read)
  Priority: BELOW the boot-test lane named in the `next` ORDER line; fires on cue `ksd` (net lane).
  These are the four facts boot 21 handed us, each with a number, none of them guesses.
  The lane's law file is docs/law/krouter.md (docket 78) — read it before touching router stance.

75  DHCP DEADLINE-DETECT LATENCY — 1.62 s LOST AFTER AN ABSOLUTE DEADLINE  [DONE — PASSED 2026-12-01 on boot 22: detect +53 ms (was +1620), bound 13.76 s (was 15.30)]
  cue:   ksd
  why:   Boot 21 (2026-11-30 23:17:41, drive sha 9462985a == HEAD 7269757) finally carried the absolute
         deadline, and it worked — one close line, 8 pkts, no ACK, fresh cycle in +4 ms. But the deadline
         was armed at 5467 (-> 13467 ms) and NOTICED at 15087: the loop checks it only at the top of an
         iteration and was blocked in recv() with SO_RCVTIMEO set to the whole window (8000), so the
         frame at 15087 is what woke the check. Bound 15304 instead of ~13670. Worst case is a full
         window late (13467 -> 18280 on EAGAIN), i.e. the absolute deadline can still behave like a
         per-recv one whenever the socket goes quiet exactly at the wrong moment.
  klink: src/dhcp.zig setRecvWindow/REQUEST ladder · the 8 s "price of asking" (do NOT shorten it) ·
         every other blocking deadline in the daemon (watch.zig, probe timeouts) · the krouter's own
         answer-side budget in docs/law/krouter.md §3 rule 3.
  land:  FIX = commit 1129910 (binary sha e9612121, on the drive 23:50, old archived at
         /var/archive/usr-local-bin-20261130-2350/knetd.9462985a, drive ro again). setRecvWindow(fd, 100)
         slice; ONLY the deadline ends the window; EAGAIN continues unless the deadline passed; pkts counts
         frames seen. A/B on the new rig rig/veth-dhcp-deadline.sh, same stimulus:
           old 7269757  DETECT 15435 ms after REQUEST · knock->close 13431
           new 1129910  DETECT  8005 ms after REQUEST · knock->close  6001
         rig/veth-dhcp.sh still PASS.
  done:  boot 22: exactly one close at +8.00-8.20 s after REQUEST (not +9.6), fresh DISCOVER, ACK ~200 ms,
         bound ≈ 13.65 s, and the rig PASSES on the same artifact. If the close is still late, sha the drive
         before theorising — the slice is not in the running binary.
  RESULT 2026-12-01 00:20 — boot 22 (2026-11-30 23:51:30; the boot AFTER the 23:49:46 deploy, drive knetd
         mtime 23:49, so the slice WAS in the running binary): REQUEST 5467 -> "win close: 8000ms window,
         7 pkts, no ACK" 13520 = DETECT 8053 ms (armed deadline 13467, so +53 ms; boot 21 was +1620 ms) ·
         fresh DISCOVER 13525 (+5 ms; the 1000 ms sleep stays dead) · OFFER/REQUEST 13658 · ACK 13760
         (+102 ms) · bound 13764 = 13.764 s boot-relative (boot 21: 15.304 s). resolv.conf 23:51:43.
         EVERY clause of the done: line MET. The 1.62 s over-run is recovered in full; what is left is the
         8 s "price of asking" (untouched by design) + this CPE's silent first exchange. DOCKET CLOSED —
         and no third boot is owed for it: the receipt was already on the drive when the report was read.

76  THE WITNESS LOGS THE MATERIAL, NOT A FINGERPRINT  [OPEN — cheap, and a real secret-handling bug]
  cue:   ksd
  why:   The 0600 fchmod landed (58a34f9) and that closed the READ. It did not close the WRITE: boot 21's
         log still prints m2hex with snonce + anonce, m3 KEK and the unwrapped GTK in the clear. The PSK
         is never printed, but the derivation inputs make a guessed PSK checkable offline and hand over
         the group keys. The boot report calls this "world-readable" — that half is FALSE (0600 root:root);
         quote the material half, never that.
  klink: src/main.zig (log open + chmod) · src/eapol/wpa.zig writers · the report tool's SECURITY section ·
         docs/law/krouter.md §3 rule 6.
  done:  each handshake line carries a truncated sha256 fingerprint (e.g. m2 FP=ab12cd34) and no hex blob
         longer than a MAC. grep the next boot's log for a 64-char hex run and find none.

77  THE BROWSER'S LAUNCH HEADER IS STAMPED 18 MINUTES BEFORE THE BOOT  [OPEN — instrument, not UX]
  cue:   ksd
  why:   This boot's browser wrote history.sqlite at 23:18:14 and ~3.2 MB of WebKitCache blobs at 23:18:17-25,
         but the ONLY "=== launch" header in kidul-browser.log is stamped 12:59:38+00:00 — 18 min before
         this boot's t0 (23:17:41) and therefore belonging to the previous boot. Kernel mtimes are the
         authority; so the launch-header clock is the broken instrument, and a browser launch cannot be
         dated from its own log. Consequence tonight: the boot report quoted a ZERO-TRUST line from the
         previous boot as if it were this one's.
  klink: kidul-browser launch path (the wrapper that prints "=== launch ... pid=+00:00") · tools/ksd-boot-report.py
         §browser (it takes the LAST header regardless of boot anchor) · every future "did the page load"
         verdict.
  done:  on the next boot the browser's launch header sits INSIDE this boot's block (t after kboot anchor),
         and the report refuses to read a header older than the boot instead of relaying it.

78  KROUTER LAW — FREEZE docs/law/krouter.md, NAME THE RENDEZVOUS  [OPEN — law, gate before router code]
  cue:   ksd
  why:   Barticus 2026-11-30 23:30: "krouter ... will be 'The boss of the LAN' & using rendezvous or however
         we choose to securely connect locally ... its all SYN-ACK-SYNACK to us & getting that as sweet as
         we can given the HW restraints will be top priority". Captured in docs/law/krouter.md as DOCTRINE
         (not locked): the boss's six authorities + cardinal sin = silence, the rendezvous requirement
         (INTRODUCE, never IMPERSONATE), and the handshake budget as the yardstick.
  klink: power-states.md §The krouter (LOCKED 2026-10-05 — do not re-open) · identity.md · crypto.md ·
         dom0.md (network is not the trust core) · cells.md (guest = a cell) · knetd router stance ·
         the beacon docket 74 ("Granny would be fooled by the beacon the same way I was").
  done:  Barticus reads it back and it is either LOCKED (with his corrections folded in) or cut. Then the
         one-page rdv spec (discovery / offer / verify / channel / teardown / what happens when rdv is down)
         exists and names the mechanism. NO router-stance code before both.

79  THE BROWSER'S FIRST BYTE COSTS ~18 s OF THE SESSION  [OPEN — the SYN-ACK lane's other half]
  cue:   ksd
  why:   Boot 21: network was usable at +15.0 s (resolv.conf) and the address submit did not happen until
         +33 s (history write), with first subresource at +36 s and ~3.2 MB by +44 s. The DHCP lane is
         accounted for; the 18 s between "web is reachable" and "the page starts" is not. Docket 77 has to
         land first, because tonight the launch time cannot be dated at all.
  klink: kidul-browser launch + renderer spawn (webkitgtk) · Safe-mode teaser path ("showing teaser",
         load_state loading -> err -> loaded) · tools/ksd-boot-report.py browser section · the beacon 74.
  done:  one boot where the browser launch and the submit are both stamped in the boot's own block, and
         launch -> submit is measured rather than assumed. If it is renderer spawn, name the stage.

THE MUSIC PATH — BACK ON THE BLUEPRINT (the unrecorded 14:38 player)   [OPEN — deployed 16:01, one boot]
  cue:   kmedia
  why:   Barticus: "movies sound great >>> but the sound by itself is horrible ... ONLY happened after
         the work on the jack ... UNLESS you changed something & didnt record it". He was right. A
         source-rate kplayd was built from a DIRTY kmedia tree and swapped onto the drive at 14:38
         (backup names it: kplayd.pre-sourcerate, mtime 11-27 15:49) with no commit and no census line,
         two minutes before the sink's rate pin was deleted at 14:40. Films are 48k: the change is a
         no-op for them, which is why they came good with the 15:40 jack release and music did not.
         Music (44.1k) was moved onto a 44100 DAC clock the perfect era never ran, and the blueprint's
         own soxr VHQ fix (precision 33 + cheby for the irrational 48/44.1 ratio) was deleted with it.
         Clause 7 struck: the fault was the resampler's PRECISION, never the resample itself.
  land:  boot, play a FLAC then a film.
         1. kushd-kplayd.log "audio out 2ch ... @48000Hz" for BOTH (the blueprint's own print).
         2. hw_params rate: 48000 for BOTH — no 44100 anywhere on the box.
         3. the ear on music. Right = closed. Still awful = pure-pipe exonerated, and the sink-monitor
            sample capture becomes the next instrument (KSD has still never captured one sample).
  done:  one boot with music and film both at 48000 and Barticus rules on the record.
         RULED 2026-11-30 21:00: that boot LANDED 1 and 2 (48000 for both, no 44100) and the ear said
         STILL AWFUL, so pure-pipe is EXONERATED by its own test. The sample capture it named as the next
         instrument was already on the box and had never been read: 6.14 s of music -> peak 0.318 FS, 0
         clipped, L/R 0.920, and SIX zero-runs of exactly 1024 frames (21.3 ms). Host tap, same recorder:
         zero in 7.17 s. Cause measured at the sink: api.alsa.headroom 2048 (drive) vs 0 (host), which is
         exactly the +2048-frame DAC-delay delta (host 1183 vs drive 3100..4127) and parks the player's
         100 ms latency pacer on the over-sleep side. FIX DEPLOYED: analog headroom -> 0 (drive sha
         a2d2d39c, repo bd5b568). NEW ACCEPTANCE: delay 1052..2080 frames, no quantum-length zero-runs,
         then the ear.
  klink: audio-output.md clause 7 (struck) + clause 8 (held) · kplayd sha f4c91840… ·
         10-ksd-alsa.conf sha 1949f2f0… · kmedia Player.zig == HEAD 3161a19 · PARKED
         player-source-rate.diff · linux-audio-management (precision-vs-roundtrip lesson)

THE JACK LINE — CODEC AUTOMUTE, AND THE SAMPLES IF MUSIC IS STILL AWFUL    [OPEN — deployed 15:40]
  cue:   kmedia
  why:   Barticus pulled the jack mid-play and nothing came out of the laptop speakers, and he
         called the cause: the separation we built. It is ours — a pin clamp, not a sink split.
         The 15:18 boot measured it: boot act 10:43 held DAC 0x02 at 0x00 and pin 0x14 at 0x80
         for the session with Auto-Mute forced Disabled, and after the plug left the DAC kept
         clocking (pcm RUNNING, 3162..4127 frames) into a dead pin. Released because the vendor
         codec driver now binds (alc269 + Acer fixup, hp_outs=0x21, jack input device,
         Unsolicited tag=01 enabled=1) — the codec's own automute restores the pin in kernel
         while the PCM stays open. The reason we clamped at all was a bogus `amixer cget` form
         (bare name = iface=MIXER); the control existed all along.
  land:  boot, play music with the jack OUT, then insert and pull.
         1. ksd-mixer.log `--- after: Headphone Jack (detection)` → numid=15 … values=off.
         2. ksd-streamwatch.log PIN lines: speaker[Amp-Out 0x00][Pin-ctls 0x40] while playing;
            on INSERT → 0x80 = speakers cut (the private line); on PULL → 0x00 while the stream
            keeps running = "laptop plays ASAP". Both pins live with phones in = automute is not
            wired for this variant → watcher on /dev/input/event15 (SW_HEADPHONE_INSERT).
         3. the ear on the music at unity. Still awful = the sample domain is the only place
            left, and KSD has never captured one sample (no recorder in the image): ship one
            bounded recorder and scan the sink monitor for zero-runs and rate.
  done:  the private line witnessed in BOTH directions on one boot, and Barticus rules on the
         record at unity.
  klink: audio-output.md clause 8 · ksd-mixer-init (sha 3bbc4493…) · ksd-streamwatch
         (sha 5d58ac95…) · linux-audio-management (jack/automute + the cget trap)

THE CRACKLE — GAIN PARITY PROBE (one boot, one variable)   [DONE 2026-11-30 15:19 — ANSWERED NO]
  cue:   kmedia
  why:   the lane has chased this since 2026-11-27, and the 10:04 + 10:55 boots proved the graph
         CLEAN (pcm RUNNING, 3241–3962 frames = 67.5–82.5 ms of DAC occupancy, no xrun) while the
         ear said awful. The record kills gain as a REGRESSION (unity at ccf7a12, unity now) but
         it also shows KSD has never had the host's 7.5 dB of headroom (host sink 75% / −7.47 dB).
         Everything else has been falsified or measured away: binary drift (no-op for 2ch), swr
         sizing (identical in both builds), resampler overshoot (none on our files), the pacer
         (healthy — the old "3.9 ms delay" was a frames/µs units error), RT (host has none either).
  land:  boot. Read kushd-mixer.log `--- after: Master` → must be `77 [88%] [-7.50dB] [on]`
         (87 = the probe never ran; say so, do not interpret it). Then one music track and the
         REAL acceptance test (audio-output.md): does the whole recording come through — the full
         spectrum, every recorded sound, no interpretation? The drum skin is the canary, not the
         deliverable. (Objective witness if wanted: the chain is measured transparent to -0.08 dB
         through 8 kHz against the source, so a loss can only be downstream of the sink.)
  done:   the mixer line reads 77 AND Barticus rules on the record. −7.5 dB gives back detail
         (transients stop smearing, the scrape returns) = it was LEVEL: strike clause 6, put the
         headroom in BEFORE the amp so unity never has to be abandoned again. −7.5 dB only makes
         the record smaller and duller = the probe is answered NO: restore unity, and the next
         single variable is the SINK — on 2026-11-28 it lost its udev/ACP device profile and
         became a hand-declared adapter (period-size 1024, headroom 2048), the one layer that is
         not the host's. Keep the third reading open: in the double-play era both pins were live
         at unity, so the speakers may have masked a crackling JACK — the ear is asked whether
         the noise is level-independent.
  klink: audio-output.md clause 6 · ksd-mixer-init (sha c334e0f8…) · 10-ksd-alsa.conf ·
         kplayd pacer + KMEDIA_TIMING · host-parity.md

THE NEXT KSD BOOT — THE CHECK (his ask 2026-11-29: "prep the top docket to read as a quick
check of what you are looking for in the next ksd boot & then address anything that needs
attention")   [OPEN — the gate before any building]
  cue:   next
  why:   a heap has accumulated since the 09:49 boot and NONE of it has been seen on
         hardware: the bill gained klipd (per-owner clipboard, law-locked today), the
         browser binary changed (0600 history), the flow-leave LANDING half landed at
         10:51, and the 09:49 logs already show two base defects (see NEEDS ATTENTION).
         One boot answers all of it, which is cheaper than five half-boots.
  land:  run the checks IN THIS ORDER — the order is the order things can break in.
         Each line: the exact evidence, then what to do if it is not there. "Address
         anything" = fix it in the same session and re-read the evidence; a base line
         (passwd, cache dirs) is fixed by Barticus's word and retested on the NEXT boot.
  done:  every numbered line below is PASSED with its evidence quoted, or FAILED with the
         failure quoted and a docket opened. Nothing in here is "probably fine".
  klink: bill.kush · klipboard.md · flow-leave.md · kidul-browser Util.zig ·
         kushd main.zig · input-trust-gate.md · cold-storage.md

  0  BEFORE THE BOOT — the drive is consistent and ro
     mount | grep ksd                        → ro,noatime
     md5 of the new browser                   → 5b54dea4d9a60f40a9789a98efe2ff2a
     (that is the 12:53 deploy; .prev sits beside it, and the same for the bill)
     sha256 of klipd                          → 5011af3a185dcf722f185062e815165c5e9c2fb174eb8b4958c6dc7ed41633ee
     (klipd 0.4 §C, deployed 15:55 today; .prev = v0.3 b1e7aa04…; the tree binary hashes identically)

  1  THE BILL WAS READ — first line of kushd.log
     expect:  "bill: 15 acts from /etc/kushd/bill.kush"
     14      → the drive still carries the old bill; remount rw and look at the tail
     REFUSED → a bad line; restore bill.kush.prev (it is ON the drive, same dir)

  2  klipd SEATED, ONCE, AND QUIET
     expect two lines: "seated klipd pid=N" then "class=user uid=1001 (uid 0 = stays root)"
     then NOTHING from klipd in kushd.log. A respawn every 1000ms means it never reached
     kidulwm and the 60s readiness window expired — quote the reason line, that is the FAIL.
     §C.2, printed by the daemon about itself on every start (evidence, not a promise):
       "hardened: rlimit core 0, dumpable ? -> 0"   → the RIGHT-hand number must be 0.
       A 1 means the process is dumpable and the no-core door is open — FAIL it, do not explain it.

  3  THE CLIPBOARD ON HARDWARE — the whole point of today's amendment
     ps -o uid=,pid=,args= -C klipd        → uid 1001 (the seat: not root, not 990)
     ls -l /run/user/1001/klipd.sock       → srw------- owner 1001
     FUNCTION  copy in the browser, paste in the assistant → LANDS (same uid)
     TTL (§C.3 — never yet seen on hardware)  copy, then paste after 10 minutes → EMPTY.
       (600s default on .standard; still pasting at 11 min = the sweep is not running: FAIL it.)
     SEPARATION if a guest seat exists: copy there, paste in the owner → must NOT land
     If both directions behave the same, the seating is not per-owner. STOP the boot
     check there and say so — that is the one result that invalidates the design.

  4  THE FLOW-LEAVE LANDING HALF — landed 10:51 today, never seen on hardware
     DO: Search pill → browser → Up at the address bar → leaves to the pillsBar.
     browser.log:  "at_home true -> /run/user/990/kidulwm-control.sock"
                   (the 09:49 boot says false — that IS the defect this fixes)
     kidulwm.log:  "at_home com.kidulworks.browser <- true (1 window(s))"
     Enter→page is a SEPARATE defect — and it is NO LONGER OPAQUE. RESULT 2026-11-29
     17:05 (the 16:43 boot). It was never the renderer: the log reads
       submitUrl url='https://brax.me' ready=true renderer=true
       error: [Wayland] key handling failed: DbClosed
     i.e. submitUrl threw on its FIRST statement (`try s.history.write(...)`) before
     engine.loadUrl / sendLoad ever ran. Cause: the shell is spawned BY THE COMPOSITOR,
     so it runs as the conductor uid 990, which has NO /etc/passwd entry → HOME unset →
     configDir null → no db → DbClosed. Drive-only by construction; the host has HOME.
     FIXED 0d30d68 (signed): history write is non-fatal, History.open names the missing
     store. Deployed ReleaseSafe fad4909b (old 4a8dcb74 archived). NEXT BOOT EXPECTS, in
     kidul-browser.log: "history write skipped: DbClosed (navigation continues)" then
     "sending renderer load https://…". That PAIR is the pass. renderer_ready arriving is
     NOT proof the page loaded — it was true all along.

  5  THE BROWSER'S HISTORY BELONGS TO THE OWNER — today's 12:53 fix
     ls -ld /home/public/.config/kidul-browser           → drwx------ owner 1001
     ls -l  /home/public/.config/kidul-browser/history.sqlite → -rw------- owner 1001
     find /home -name 'history*' -perm -o=r              → must print NOTHING

  6  THE INPUT-ADD FAILURES — count them, do not explain them yet
     grep -c 'Failed to add input device' kushd-kidulwm.log
     09:49 boot = 18 (9 devices × 2 passes). Same number = long-standing shape, stays a
     docket. Different number = the base moved and (6) becomes the priority.
     RESULT 2026-11-29 16:43 boot = 27 = 9 devices × 3 passes. PASS (same devices, one
     more pass). The devices named are event6/7/8/9/11/12/13/14 = Acer WMI hotkeys, the
     ELAN trackpad, the HDMI audio jacks and the PC speaker — audio jacks and a beeper
     SHOULD fail input-add. Cosmetic, not a regression: 9 keyboards + 2 pointers attach and
     the Planck is elected.

  7  THE TRACKPAD — fixed tonight (2026-11-29 17:40), never seen on hardware
     WHY IT WAS DEAD: the pc module list shipped i2c-hid + hid-multitouch but NOT
     intel-lpss-pci, the MFD driver that mints the i2c_designware platform device for PCI
     0000:00:15.1 [8086:43e9] — the controller the touchpad hangs off. No LPSS → no i2c
     bus → i2c-hid-acpi loaded and found nothing to probe, with NO error line to read.
     DEPLOYED: intel-lpss.ko + intel-lpss-pci.ko (drivers/mfd), pinctrl-tigerlake.ko
     (drivers/pinctrl/intel) into the drive's 7.2.14 tree, and kmodd f83da757 loading
     pinctrl-tigerlake → intel-lpss → intel-lpss-pci AHEAD of the HID stack. Old kmodd
     f72cb1e8 archived. Host reference: the same three are bound on the running host.
     expect kmodd.log: "loaded …/drivers/mfd/intel-lpss-pci.ko" then the old 8 lines.
     expect kernel.log in THIS boot: "input: ELAN0521:01 04F3:31B1 Touchpad as /devices/…"
     and kidulwm.log's "pointers: N" rises above 2.
     PASS = a finger moves the cursor. FAIL = `ls /sys/bus/i2c/devices` in ktty:
       no i2c-1/i2c-2 at all → intel-lpss did not bind (check the kmodd.log lines);
       buses present but no i2c-ELAN0521:01 → the ACPI side; quote both, do not guess.

NEEDS ATTENTION — FOUND IN THE 09:49 LOGS, BEFORE ANY BOOT (evidence, not theory)
  a  uid 990 HAS NO PASSWD ENTRY. The drive's /etc/passwd carries kidul 1000, public
     1001 and minted guests 1002+ — nothing for 990. Every app the compositor forks logs
     "getpwuid_r(): failed due to unknown user id (990)" (webkit, twice per page). This is
     a BASE defect: the conductor uid is minted but never described to libc. Fix shape: a
     STATIC passwd line for the conductor shipped in the base image (not minted at boot).
  b  "Fontconfig error: No writable cache directories", per app, per launch. Likely the
     same root: no HOME/.cache the seat uid can write, or XDG_CACHE_HOME naming a dir
     that does not exist. Fix shape: mintSession creates HOME/.cache with the right owner,
     or kushd exports XDG_CACHE_HOME=/run/user/<uid>/cache and creates it first.
  c  wireplumber dies once at EVERY boot, exit 69 (status=17664), then the respawn
     survives. A race against pipewire's socket — self-healing, but it costs ~1s of audio
     and it is permanent log noise. Docket unless the next boot shows it gone.
  d  kmedia: "stream connect failed: pw_stream_connect rc=-112 (Host is down)" — pipewire
     not up when kmedia asked. Same family as (c).
  e  gio module libgvfsdbus.so missing on the drive ("Failed to load module") — the
     browser's file dialogs degrade silently. Ship it or accept it, his call.
  f  kushd.log carries a NUL-padded hole between the two boots' blocks. kushd itself
     opens O_APPEND (main.zig:209), so the hole PREDATES the current binary. Harmless to
     grep, poison to a post-mortem. Clear it once (the file is regenerated per boot).
  g  kmodd logs an unterminated buffer: "class (file) = pc\0\0\0…". One-line fix, real
     evidence in kmodd.log; grab if while you are in there.

(a) and (b) are deliberately NOT fixed before this boot: both change the base, and the
point of this boot is to prove the stack as it stands. They are the head of the next
docket the moment this one is PASSED.

KNETD — THE FIVE-SECOND FIRST CONNECTION   [GATE BEFORE PRODUCTION · cue: ksd]
  cue:   ksd (fires by name; needs no hardware, so it is also valid 'gr'-time work)
  why:   Barticus 2026-11-30: "we have had 2 successful 5sec connections but it is flakey
         at best, & one of the latest ones took about 30seconds." That is the requirement:
         a first connection inside 5 s, every boot, or it is not a feature.
         CENSUS (2026-11-30, the 18 boot blocks the daemon's own log now holds):
           bound (lease applied): min 10035 / median 13021 / max 15024 ms
           under 5000 ms: 0 of 18          first-cycle DHCP ACK: 0 of 18
         BOOT 19 (2026-11-30 22:40:16, the instrumented witness): bound 11877 ms. Cycle 1 =
           DISCOVER 5432 -> OFFER 5523 -> REQUEST 5524 -> four windows to 10728 carrying ZERO
           BOOTP frames (only the CPE ARP probe + our answer, 3 IPv6 mcast, one WAN UDP to
           .101). Then fresh cycle (no sleep) -> DISCOVER 11736 -> ACK 11873.
           split: scan+assoc 3.34 · 4-way 2.08 · DHCP 6.46 (5.32 dead ladder + 1.00 sleep +
           0.16 real). Kill-list in CENSUS 2026-11-30 23:05.
         Phase split, deterministic: scan+assoc 2.56-2.65 s or 3.31-3.50 s (BIMODAL, two
         paths 0.7 s apart) · 4-way handshake a flat 2.07-2.09 s EVERY boot · DHCP
         8.0-9.7 s EVERY boot (DISCOVER->OFFER 6-76 ms, then 3-4 unanswered REQUESTs,
         run() restarts from DISCOVER, second cycle ACKs in ~190 ms).
         So the "5 second connections" remembered were association-only: on this image the
         LEASE has never landed inside 10 s.
  STATUS CORRECTIONS (falsified in the field; kept so they are not re-derived):
    - old item (1) "there is NO log on the drive" — CLOSED 2026-11-30 (8f642b3): the
      daemon writes it itself, 0666, 851 lines, 18 boot blocks. The WITNESS IS GREEN.
    - "NODAD on the offer-hook address answers the probe on the FIRST cycle" (cbf3d79) and
      "one ARP answer, not two" (11e16f3) — both DEPLOYED (drive sha c34c9828 carries their
      strings and the boot log prints them) and both FALSIFIED: 0 of 18 first-cycle ACKs.
      The code ran; the premise is wrong. Do not re-apply either as the fix.
    - "non-DHCP frames eat the attempt" — already fixed in code (256-packet window).
    - "the answer to the CPE ARP probe is the conflict that suppresses the ACK" (H3) —
      FALSIFIED BY CROSS-TAB on boot 19: raw-socket answer (blocks 0-2) · NO answer at all
      (blocks 3-6, tentative addAddr) · kernel answer under NODAD (blocks 7-18) -> first-cycle
      ACK 0 of 19 in ALL THREE. Removing the answer never helped, adding it never helped. The
      answer is not the variable. Do not re-apply any probe-answer theory as the fix.
    - "the ACK arrives and is refused" (H2) — DEAD: zero BOOTP frames in any first-cycle window.
    - the 0666 witness log — FIXED (fchmod 0600 every boot, commit 58a34f9). Still owed: the
      4-way lines print snonce/anonce/KEK/GTK hex, which is material, not evidence.
    - old item (2) "no probe" — STILL OPEN: 11 probe-failed lines per boot while link,
      DHCP and ARP were healthy. The probe is blind, not the network.
  land:  (1) INSTRUMENT THE ACK WINDOW — one boot, no new image: log every packet received
             in the REQUEST -> ACK window for BOTH cycles (index, ethertype, src/dst MAC,
             and for BOOTP: op, xid, msg type, yiaddr, server id), plus the field that
             rejected any candidate. That separates the only three live hypotheses:
               nothing in the window      -> the ACK never arrives (CPE, or a unicast ACK
                                             to an address the kernel had not applied yet)
               ACK line then a reject     -> matching/parse bug; name the field
               router ARP frame, no ACK   -> our probe ANSWER is read as the conflict
             No fix ships before this boot. The last two were plausible, both deployed,
             both false.
         (1) is DONE (f8cdf40; it ran on boot 19 and produced the cross-tab above) and the next
             test is DEPLOYED (58a34f9): the ladder is now ONE 8000 ms window, and the 1000 ms
             sleep before a fresh cycle is gone. Next boot either ACKs inside that window (name
             the offset — that IS the answer) or shows exactly one win-close line and a second
             cycle with no gap. On the fail branch bound is ~13.7 s: the window is the price of
             the answer, NOT a regression. Do not "fix" it back to a ladder.
         (2) the two survivors: (a) a delayed ACK that the old 3.75 s ladder closed the socket
             on; (b) the first exchange after association is committed silently and never ACKed
             — cycle 2 offers the SAME address and ACKs in 139 ms with no probe frame in its
             window. If (b): stop paying for the dead exchange — one 250 ms rung, then restart
             (~5.9 s bound) — and say so in the field manual.
         (2b) make the reachability probe able to speak: main.zig:1487 socket(AF_INET,
             SOCK_DGRAM, IPPROTO_ICMP) fails every attempt and logErr prints no errno, so the
             probe is blind while link, DHCP and ARP are healthy. Print the errno, or use
             SOCK_RAW — CAP_NET_RAW is present, AF_PACKET works. A blind witness indicts itself
             first, and it has now cost three sessions of "is the network flaky?".
         (3) 4-way 2.08 s -> under 0.5 s. The association EBUSY nack is 18/18 boots, so it
             is structural, not a flaky race.
         (4) the BIMODAL scan/assoc (2.6 vs 3.3 s): targeted scan for the known BSSID
             instead of a full sweep, and break on a strong 2.4 GHz match.
         (5) status surface readable with `cat`: /run/knet/status (iface, ssid, ip, gateway,
             dns, lease age, wpa state, ms-to-lease). Never make the operator infer state
             from a log.
         (6) ship a probe the image can actually run (rootfs has no ping/ip/curl/wget).
         (7) THE FIELD MANUAL: docs/guides/knetd.md, one page, for an operator who did not
             build it: three most likely failures -> exact log line -> the knob -> what NOT
             to touch. Must state who supervises the daemon (kboot, not the usher, and it
             survives the usher because the network is the recovery path) and that it NEVER
             runs on the host (scope.md L2a).
  done:  ONE KSD boot, and `cat /var/log/knetd.log` shows bound <= 5000 ms on the daemon's
         own t0 clock with every phase named in ms (scan -> assoc -> 4-way -> dhcp start ->
         OFFER -> ACK -> bound); `cat /run/knet/status` shows a live ip/gateway/dns; the
         probe answers; and the manual's first table answers "no network" for all three
         failure shapes without opening a source file. Report the PHASE SPLIT, not the total.
  klink: kboot execChild · dhcp.zig REQUEST/ACK window · wpa2.zig 4-way · nl80211.zig scan ·
         witness law (the browser-log precedent) · ktty · scope.md L2a · kidul-system-daemons ·
         skill knetd references/first-connection-budget.md (census + the separating test)

KEYS — SPARES, THE HEALTH LINE, AND THE BENCH HATCH   [his ask 2026-11-29]
  cue:   ksd
  LAW:   docs/law/key-only.md (LOCKED). Key-only accounts; 1 key = 0 keys; count VERIFIED SPARES,
         not keys; the box is never keyed; purchase confers nothing; no support surface may ever
         restore an account.
  land:  (1) health line = kidulkey.md's entry ladder, colour for Granny / % for the geek, never
             a nag (granny-silence-law); reads spares, not totals.
         (2) each key carries "last proven <date>", refreshed on tap — "verified" is a property,
             not an event.
         (3) strike-lost + enroll-new closed loop, exercised end to end with ONE key left.
         (4) the bench PASSWORD hatch becomes a compile-time flag, loud while active, off in
             every release build, with a docket to delete it when the guinea-pig phase ends.
         (5) RULED 2026-11-29 ("drop any passwd access"): password rungs struck from the
             personal layer; reclaim path deleted; passwdless is the only mode; fresh box starts
             at one key. kidulkey.md amended in place.
         (6) RULED 2026-11-29 — how a key is born: two blank kidulKeys free in the box,
             security-sealed and INERT until enrolled; user initiates each one, one at a time
             (the teaching is the doing); NO attestation, NO factory bond for keys; key #1 is
             trusted by the ceremony, every later key by a tap from a verified key. Keys vs
             keyboards: attestation stays on input devices only.
             ORDER RULED 2026-11-29: SPARE FIRST — unwrap key #1, enrol, send them to put it in
             another room, then come back for the daily key (#2). Setup does not complete at one
             key except in the loud EMERGENCY state (defective spare never locks a customer out).
             HOUSE CONDUCT (naming.md, LOCKED): we never name, describe or criticise a rival — no
             comparative claims, ever. The work talks.
         (7) RULED 2026-11-29 — VAULT IS KEY-ONLY (Barticus, MUST BE DONE BEFORE PRODUCTION).
             *** CODE LANDED 2026-11-29 23:02 — kvaultd 667d471, pushed to codeberg ***
             KVAULT02 = random master key wrapped under 32B from the key agent (seat-local socket,
               finger-gated agent-side); the wrap lives in the header, so a body edit never needs
               the token again. No agent = FAIL CLOSED, no downgrade prompt, no alternate path.
             argon2 REMOVED from the source: no derive, no kdf params, no build flag. A v1
               password vault is recognised and refused by name and nothing more.
             Paths are build options (-Dvault-root/-Drun-root/-Dkey-socket); defaults unchanged.
             PROVEN with a stub agent against a real root daemon: create -> KVAULT02 mode=1 kdf=1;
               put/get round trip; lock + unlock with the token; persistence across a process
               restart; fail-closed with the agent gone; zero argon2 symbols in the release binary.
             THE CLAIM IS TRUE — "no password anywhere" may now be said in public. The vault was
               the last place a password could hide.
             REMAINING (everything but the vault's crypto): (a) build the real kidulkey AGENT —
               root, 0600 socket, finger gate, per seat; (b) kvaultd.service: ReadWritePaths for
               /run/kidulkey and the vault dir, socket connectable under ProtectSystem=strict;
               (c) deploy + first-boot create on the drive; (d) NO v1 VAULT EXISTS ANYWHERE — the
               old password creator was measured to abort in argon2 (double free) and /var/lib/
               kvault is empty on the host. Recorded so nobody goes hunting for one.
         (8) RULED 2026-11-29 — A KEY THAT FAILS AT INITIATION. Screen: "that key isn't
             responding", no fault, no interrogation; ONE TAP accepts a replacement, then a
             one-time code redeemed in the shop (or written down for an offline box). NO silent
             telemetry, ever. Claim carries the dead token's serial so one serial replaces once.
             Needs: failure detection at enrolment + a shop redemption endpoint (none exists).
         (9) PROPOSED 2026-11-29 (his "talking out loud" — NOT locked) — KEY TEST ON THE WEBSITE.
             A failed key offers to open our site so they can order a replacement, and the site
             TESTS the token there: a WebAuthn/CTAP probe proves it RESPONDS, and its AAGUID names
             the model family — which separates "broken" from "not ours" from "user error".
             Honest limits: a fully dead token cannot answer at all, so the test only speaks for a
             token that still enumerates; AAGUID is model-level, never per-unit (there is no
             per-unit attestation — that is the ruling); it runs only because the user opened the
             page, so nothing is reported unless they ask. Build: kidulworks.com/keytest + the
             redemption endpoint in (8).

KBT — THE BLUETOOTH MOUSE (the missing organ)   [NOT URGENT · his ask 2026-11-29]
  cue:   ksd
  SEC:   threat model + BLE tier mapping written as a PROPOSED amendment in
         docs/law/input-trust.md §"Bluetooth / BLE (kbt) — feeds the ladder". It does NOT
         invent a new trust model: a BT device is TIER 3 today by construction (BUS_BLUETOOTH
         is not an internal bustype), i.e. it types but cannot fire harmful binds. kbt's job
         is to carry the four facts a bus number cannot — link security level, bond, descriptor
         hash, capability allowlist — and map them onto the existing four tiers.
         THE TRAP, already frozen there: a uhid device's `bus` field is set by the daemon;
         writing BUS_PCI there would mint TIER 0 and self-escalate. BUS_BLUETOOTH (0x05), only.
         APPROVAL DESIGN (his call, PROPOSED): one human act — six digits on the TV, typed on
         the NEW board — is passkey entry (MITM-proof) AND the approval. Approval = presence,
         never proof: it grants SESSION authority, never tier 2. Our boards ship factory-bonded
         + attested -> tier 2 by proof, zero prompts, revocable per device. Tier 3 is not
         "unusable": it navigates/cards/volume/blanking, it only cannot spawn/close/reset.
  Q:     Barticus 2026-11-29 — "if BLE runs on the same code as standard bluetooth then
         it'll be 1 solution or 2 if it needs different stuff?"
  A:     ONE ORGAN, TWO MOUTHS. One daemon (kbt), one bond store, one ownership answer,
         one policy — because the radio, the transport driver, the firmware and the pairing
         RECORD are the same object either way. The code forks exactly once, at the top,
         because the HID layer is NOT the same:
           classic BR/EDR  the kernel does the work. hidp.ko (already built =m) parses the
                           HID report descriptor and creates the input device itself; kbt
                           only pairs (SSP → link key) and opens a BTPROTO_HIDP socket
                           (proto 6, defined in the kernel's own uapi — no bluez needed).
                           Cheap: this half is a few hundred lines.
           BLE HOG         the kernel has NO HID-over-GATT support. All of it is ours:
                           LE scan + advert filter (svc 0x1812) → SMP / LE Secure
                           Connections (Just Works or passkey, AES-CCM) → ATT client:
                           discover 0x1812, read 0x2A4B report map, subscribe CCCD on 0x2A4D
                           → hand the report map to /dev/uhid (uhid.ko already built =m) and
                           forward each notification as a UHID input report.
                           THE TRICK THAT SAVES HALF THE WORK: UHID means we never write a
                           HID descriptor parser — the kernel's own hid-multitouch /
                           hid-generic decodes the reports, so a BLE touchpad remote lands in
                           the exact same input path the ELAN trackpad uses.
         SHARED (one copy of each): btusb + btintel + firmware → hci0; HCI control socket
         (reset, BD_ADDR, power, rfkill); the bond record (classic link key vs LE
         LTK/IRK/CSRK — same file, different fields); reconnect-on-boot/link-change
         (knetd's auto-connect shape); who-may-pair policy; event → seat routing.
         DIFFERENT (two drivers behind one interface): discovery (inquiry vs LE scan),
         security (SSP vs SMP/SC), transport (HIDP socket vs our ATT client), injection
         (kernel hidp vs our uhid device).
         ORDER: BLE FIRST. His keyboards are BT (most modern BT boards are BLE) and the
         remote is BLE, so BLE is the must-build half; classic then comes along nearly free
         as the second link driver. Budget honestly: classic ≈ a quarter of BLE's work.
  why:   Barticus: the Logitech mouse "has no way to connect via bluetooth yet" on KSD.
         Verified on the drive, and it is THREE missing layers, not one:
         (1) KERNEL — the drive ships no bluetooth modules at all (kernel/drivers/bluetooth
             does not exist). The laptop's radio is an Intel AX201 (USB 8087:0026), so it
             needs bluetooth.ko (core) + btusb.ko + btintel.ko, all already built =m in
             7.2.14's tree.
         (2) FIRMWARE — /usr/lib/firmware/intel/ has NO ibt-*.sfi/.ddc on the drive. Without
             the AX201's firmware btusb binds and loads nothing; this is why "just ship the
             module" is not a fix.
         (3) USERSPACE — HCI sockets alone do not pair or speak HID-over-classic. bluez is
             the usual answer and it is NOT the house answer; this is a kbt daemon:
             controller init → pair (BR/EDR or LE) → HID interrupt+control L2CAP channels →
             input events. Small but real, and it owns device identity (who may pair), which
             is why it belongs in the OWNERSHIP LAW conversation, not just a module list.
         WORKAROUND THAT NEEDS NO CODE TODAY: a Logitech Unifying/Bolt USB receiver is a
         plain USB HID device — hid-generic claims it and the mouse works as soon as it is
         plugged in. If the mouse's dongle is in a drawer, plug it into the TV and the
         docket loses its urgency entirely.
  land:  (1) ship bluetooth.ko + btusb.ko + btintel.ko + hidp.ko + uhid.ko and the AX201
             firmware pair from /usr/lib/firmware/intel/ (ibt-*.sfi + .ddc; the host's set is
             the reference — if the name is wrong btintel ANSWERS IT ITSELF: "Firmware file
             intel/ibt-xxxx-xxxx.sfi not found", so the dmesg line names the exact file;
             unbounded fallback is the whole 122-file / 13MB intel set). Add them to kmodd's
             pc list after the i2c chain.
         (2) kbt as its own binary, BLE FIRST: LE scan → SMP secure connections → ATT client
             for 0x1812 → report map into /dev/uhid → reports forwarded, kernel decodes.
             Then classic as the second link driver (SSP → link key → BTPROTO_HIDP socket,
             hidp.ko builds the input device). ONE bond store for both record shapes, link
             keys in the user vault and never in the rootfs; reconnect-on-boot like knetd's
             auto-connect; the pairing ladder in the same shape as knetd's status file.
         (3) decide with Barticus whether a paired device is OWNER property (seat uid) or
             HOUSE property — the same question klipd answered for the clipboard.
  done:  boot KSD with a BT mouse powered and no dongle: kbt pairs once, the mouse drives
         the pointer, and a reboot reconnects it without a prompt. hci0 exists and the
         pointer appears in kidulwm.log's "pointers: N".
  klink: ownership.md · klipboard.md §A (per-owner seating precedent) · kmodd · knetd's
         ladder+status shape · cold-storage.md (link key at rest)

USERS HOME — THE FACE ABOVE THE BAR + THE 7-SLOT PILL WINDOW (KSD)   [LOCKED 2026-11-29 — his answers, KSD ONLY]
  cue:   next
  law:   docs/law/users-home.md §1-§3, §6-§8 (locked, his words inside). KSD ONLY — no host deploy.
  why:   his read: the KSD face looks wrong BELOW the app (proportions; the nose belongs BETWEEN the
         eyes) and the face is in the wrong PLACE. And the face is BOB's own design — "the first one
         you did was exceptional ... that is all you"; the below-deck attempt is the flawed replica, so
         the cut RESTORES the original's proportions rather than inventing a new look.
  land:  (1) the face moves above the usersBar onto the FILTER LAYER, centred, sized right — proportions
         restored from the original render (src/ui/eyes.zig is the copy; do not re-tune by eye);
         (2) the pill window: max 7 visible = 5 in focus + 1 either side, paging in groups of 5, the
         short tail padded by a STICKY pill (one pill holding one slot, never a clone); (3) kfiles-style
         balls, one per 5 pills (6-10 = 1, 11-15 = 2, a clean first page = none); (4) time + weather
         flank the face on the same layer; (5) peeks retire AFTER this stands; (6) THEN the movement:
         the permanent cinematic blink (smooth sine, small pause, never freezes at either extreme) and
         the gaze on the focused pill — tuned on KSD where it can be seen, because "ATM in the below
         pill space i really cant tell any movements".
  done:  KSD boot: Home shows the face centred above the bar; the bar pages in fives with the tail
         rule; one ball per five; the floor balls breathe downward once per arrival; weather is back
         on Home beside Time; the usersHome underneath is untouched (all chrome above it).
  klink: users-home.md · landing.md · chrome.md · styles · flow-leave.md

USERS HOME — THE MIRROR BAR: every app publishes its top bar (KSD)   [LOCKED 2026-11-29 — his answers, KSD ONLY]
  cue:   next
  why:   "below the Bar we double down on the pillsBars" — show the focused app's own top bar as a
         portrait under the CFC'd usersBar, with its correct default/user-set FOCUSED pill lit, so the
         eye learns where that app lives. Each pill is honest about what is there, but the mirror is
         NOT nav-able to a pill: choosing anything opens the app exactly as the pillsBar does now —
         "the nav to it will just open the app".
  land:  (1) a `topbar` declaration in the at_home protocol family: app_id -> {pills[], focused}
         (a portrait, never a start: a cold app still renders its declared bar); (2) a static fallback
         table per app_id so Home is never blank; (3) the mirror bar renders under the usersBar,
         read-only, the right pill lit, and selecting it opens the app as today — NO focus-a-pill verb;
         (4) FIVE portraits, three live and two visual-only: browser chromium/webkit · library
         Movies/TV/Music · sign-in new/resident/visitor LIVE; assistant hermes/Claude · games
         Solitaire/Deepsea Invaders VISUAL ONLY (2 pills each for now, grows later) — they render for
         the look and select nothing until the app exists.
  done:  Home under the bar shows five portraits, each with the right pill lit; choosing the browser
         portrait opens the browser exactly as the pillsBar does; the assistant and games portraits are
         there and do nothing yet; a never-opened app still shows its portrait.
  klink: users-home.md §4-§5 · landing.md · flow-leave.md · app-id-namespace.md

FLOW LEAVE — THE DECLARATION IS BUILT (2026-11-29)   [LANDED IN PART — hardware verdict open]
  cue:   next
  landed: kidulwm 9d3aa24b + kidul-browser 9eac7fc0, both on the drive (old pair archived to
         /mnt/ksd/var/archive/usr-local-bin-20261129/). The app DECLARES its top spot
         ({"at_home":{app_id,value}} on kidulwm-control.sock, idempotent, per loop turn); the
         compositor matches by app_id and Up at a declared top calls flowClaimUp() -> sendClose
         -> the deck's own landing rule (UserHome above = land there, deck = neighbour). The
         browser's interim Up->quit handler is DELETED (law §5: replaced, not kept). Proven
         headless on the host against the real socket (ok:false "no window with that app_id",
         log "at_home com.kidulworks.browser <- true (0 window(s))"). His ruling is law §7:
         nothing warm that could become hidden — clean cuts and hard stops.
  landed2: 2026-11-29 10:51 — THE MISSING HALF: the app never declared anything, because landing_mode was
         false at birth (only returnToLanding raised it), so syncFlowTop() computed at_top=false for its whole
         first session. Fixed in kidul-browser 4d3a04d, deployed 8147332b (ReleaseSafe — the drive had drifted
         to Debug; corrected in the same deploy), drive back to ro, both outgoing shells archived. THE TEST THAT SETTLES THIS HALF NEEDS NO PAGE: boot KSD,
         Search pill -> browser -> Up at the address bar = leave to the pillsBar. Enter->page is a separate
         defect and stays open.
  open:  (a) landing must land with THAT PILL FOCUSED (provenance/pill memory — not built: the
         deck lands on the UserHome but does not re-focus the pill it was entered from);
         (b) the pill->app provenance list itself; (c) the other apps' two-line declarations
         (kfiles root, ktty empty prompt, kbrain-ui home) — kmedia/WALL is DONE 2026-12-02
         (kmedia 0d159c6, deployed 1f5a5b8d…: FlowIpc + syncFlowTop from tick and after every
         key); (d) hardware verdict.
  done:  boot KSD: Search pill -> browser -> Enter (page loads) -> Esc/Back to the address bar
         -> Up leaves to the pillsBar. A deck browser still reveals the neighbour.
  klink: flow-leave.md · columns.md · kidul-flow.md · back-home.md · kidulwm-layout

DECK ROLE + HOME VERB — the remainder of kidul-flow's verbs   [PROPOSED, awaiting his lock]
  cue:   next
  why:   Barticus 2026-11-29: "when the user is at the top of any app that has been entered from the pillsBar it
         needs to flow back up to the pillsBar … we dont want that on the Deck side as there is no pillsBar to
         return to … ATM we have it entering perfectly BUT all leave the user stuck inside the app & has to quit
         which is the correct behaviour for the SlideDeck BUT NOT for the FlowDeck." The law already says it —
         kidul-flow.md verbs (↑ shallower; TL = HOME = UserHome in one press from any depth) and columns.md §2
         (UP = AppHome -> UserHome) + §3 R6 (QUIT on a FLOW closes the column and lands on USERHOME; on a DECK
         exactly as today). The DECLARATION half is now built (at_home, 9d3aa24b) — what remains is where it
         LANDS: the deck has no pill memory, so it lands on the UserHome without knowing which pill opened the app.
  land:  (1) the pill->app PROVENANCE (a pill-opened app remembers the pill; borrowed flow links
         in landing.md already carry pill-of-origin metadata); (2) landing FOCUSES that pill;
         (3) deck-vs-flow branch in flowClaimUp's landing (a deck keeps the neighbour — the
         derived role, no enum). The protocol half is DONE (at_home, 9d3aa24b): the app no
         longer needs a new key, it declares its top spot.
  done:  on a flow, Up at the browser's address bar leaves and lands on UserHome with the SEARCH
         pill focused; walking the same browser on a deck still reveals the neighbour.

BROWSER — READ THE WITNESS BEFORE TOUCHING THE BROWSER (KSD)   [2026-11-29]
  cue:   next
  why:   his 00:09 boot: typing works, Enter does nothing, no page. The backend is proven on the host (renderer
         probe: ready -> loading -> loaded 0.95s) and the drive's closure resolves clean, so the prime suspect is
         renderer_ready never arriving ON THE DRIVE (submitUrl clears the address and returns, changing nothing).
         The 00:09 witness was lost: the launcher teed to /tmp (tmpfs). Fixed + deployed 07:16 (sha c6649348) —
         the log is now /var/log/kidul-browser.log, append-only, one header per launch.
  land:  boot KSD, Search pill, type, Enter; then read /mnt/ksd/var/log/kidul-browser.log from the host.
  done:  the log names the failure in one of three lines — no raw-key line for Return (input), return_key with
         ready=false (renderer never spoke), or ready=true + a renderer load + a WebKit error (page/rootfs).
  klink: kidul-browser skill (§build & deploy) · CENSUS 2026-11-29 · kidulwm-input

KDEV D — DONE 2026-11-28, verified 2026-12-01 (ea11f85, signed B&B, pushed codeberg, tree clean)
  cue:   next
  why:   CENSUS 2026-11-28 22:00. kdevd Phase B1 is 1,514 lines in 13 files with NO git repo, written in the
         session that then killed the host session. Law (licensing.md) requires AGPL-3.0-or-later and a
         B&B-signed commit. Tonight's law was cut next to an unversioned tree — one `rm` from losing the night.
  land:  /home/dad/dev/kdevd — git init, LICENSE (AGPL-3.0-or-later), provenance README, first commit signed
         B&B <bnb@ratukidultech.com>.
  done:  git -C /home/dad/dev/kdevd log -1 --format='%h %G? %an' shows a good B&B signature; git status -sb clean.
  klink:  licensing.md · scope.md · kdevd.md

RETIRED-WORDS PURGE — rkt-dashboard out of KSD (LAW 2026-11-28, docs/law/retired.md)  [DONE 2026-12-01 — mark compiled in, dead path gone, vocabulary marked]
  cue:   ksd
  why:   Barticus 2026-11-28: "zero to be built on it ever ... nowhere near the KSD code ... or even still in
         our vocabulary". Census: 20 files, incl. LIVE SOURCE — README.md, src/server.zig,
         src/input/keyboard.zig, src/dm/render.zig, src/ui/notifications.zig — plus 29 ledger mentions.
  land:  mark each mention RETIRED in place (archive, never delete); keep the named exception (notifications +
         USB rulings, read-only).
  done:  grep -rn -i rkt over KidulWM/knetd/kushd/aig returns only RETIRED-marked history + the two ruling
         references; zig build -Doptimize=ReleaseSafe green.
  VERIFY 2026-12-01 00:25 — still OPEN, and two facts that change the cut:
         (a) src/dm/render.zig:75 loads the logo from
             "/home/dad/dev/KidulWM/rkt-dashboard/assets/bobHat.png" — that directory NO LONGER EXISTS
             (ls: no such file). drawLogo therefore always falls through to its gold-hexagon fallback, on
             the host and on the drive alike. So the disposal is a VERDICT, not a rename: ship the mark as
             a real asset in a shipped path, or declare the gold hexagon the mark and delete the dead
             path. Today the machine draws the fallback and nobody wrote it down.
         (b) the done: line above is UNSATISFIABLE as written: `grep -rn -i rkt` also matches
             src/server.zig:4137 and src/input/keyboard.zig:510 — parkToggleFocused (pa-rkT-oggle) — two
             live, innocent hits no purge can remove. Scope the criterion to the WORD (rkt-dashboard /
             rkt_dashboard) or the next session chases a phantom.
         Remaining real hits: README.md:10 (prototype reference), src/ui/notifications.zig:37 (comment,
         "borrowed from rkt-dashboard's urgency dial") — both marked RETIRED in place, per the law.
  klink:  retired.md · notifications.md · device-proof.md
  RESULT 2026-12-01 01:20 — CUT, and the live tie was the only live one:
    · src/dm/render.zig:75 read "/home/dad/dev/KidulWM/rkt-dashboard/assets/bobHat.png" — a tree that
      does not exist — so drawLogo fell through to its gold-hexagon fallback on every frame, silently.
      Now the mark is COMPILED IN: build.zig adds an anonymous import of src/ui/assets/bob/emblem_mask.png,
      render.zig @embedFiles it, markSurface() decodes once through a memfd (the peek.zig pattern) and
      keeps the surface for the process lifetime (LOW-POWER LAW). No path, no owner, no mode, no deploy
      entry — the binary every user runs carries the mark. Fallback kept for a decode the local cairo
      rejects, which is now the only way to reach it.
    · PROOF with no GPU and no boot: `zig build mark-test` -> "mark decodes: 1254x1254 px / PASS: the mark
      is embedded, decodable and paintable". New build step + src/dm/test_mark.zig, so a wrong or
      unreadable mark fails a build step instead of a login screen.
    · `zig build -Doptimize=ReleaseSafe` green (kiduldm 4,861,440 B).
    · vocabulary marked RETIRED in place, per the law, nothing deleted: README.md:10 · src/ui/notifications.zig:37
      (the warning orange is ours now) · scripts/system-watcher.py (polls a state dir that no longer
      exists, so every path in it is a dead read) · src/render/chamfer.frag.glsl (LOADED BY NOTHING — no
      embed, no shader path, no linker reference; the live chamfer is cairo, src/render/chrome.zig).
    · done: line corrected: the two `parkToggleFocused` hits are innocent (pa-rkT-oggle) and were never
      purgeable; the criterion is the WORD, not the letter run.
  FOUND WHILE CUTTING — becomes docket 81: kiduldm IS NOT INSTALLED ON THE DRIVE (no
  /mnt/ksd/usr/local/bin/kiduldm, nothing on the drive mentions it). The DM mark is a dev-tree surface
  today; the KSD face is kidulwm. So nothing was deployed for this cut and NO boot is owed for it.
  ANSWERED (Barticus 2026-12-01, "less is best"): WE DO NOT NEED A DM, and never ran one. Evidence from
  the drive, not from intent: bill.kush:54 runs the face as an always-on BODY act
  (`kidulwm body conductor /usr/local/bin/kidulwm-session`), that script is `exec /usr/local/bin/kidulwm`
  and nothing else, kboot has ZERO references to kiduldm, and the bill carries no greeter act at all —
  sign-in is kushd's SEAT minting as public then flipping (bill.kush §68 comment), a state change inside
  the running face, not a process in front of it. One fewer process, one fewer login path. kiduldm stays
  dev-tree-only BY DESIGN (it is where the mark was proven, not where it ships). If the mark should ever
  be VISIBLE on KSD it belongs on the lock surface inside kidulwm (ext-session-lock is already scanned in
  build.zig) — and note the retiring peek carries the same class of embedded art (ksd_logo_mask.png,
  src/ui/peek.zig:840), so that art moves with docket 80, not with a DM.

FLASH DOCTRINE — DONE 2026-11-28, awaiting first use (docs/law/agent-team.md + skill:flash-workflow)
  cue:   gr
  why:   Barticus 2026-11-28: Pro reasoned well but cannot be afforded continuously; Flash is cheap enough to
         run 24/7 and proved it on the KSD player (zero-copy), but it is "basically a chatGPT type memory NONE".
         So depth is manufactured around it: card, five cheap passes, cold eyes, gates.
  land:  docs/law/agent-team.md (the org + five gates), skill:flash-workflow (the loop), the 20-line CARD at
         the top of CENSUS.
  done:  the first real task runs gate by gate: card -> worker brief -> Bob1 verifies with a command -> cold
         review -> Barticus verdict -> deploy-check + commit, with a ledger line naming each gate.
  klink:  agent-team.md · scope.md · retired.md · situational-awareness

HOST GUARD — DONE 2026-11-28 (gate live, proven)
  cue:   gr
  why:   the host session that died at 20:46:45 when a root kdevd --coldplug re-triggered the live device tree.
  land:  ~/.hermes/profiles/bobdotrix/agent-hooks/host-guard.py + config hooks.pre_tool_call (fail_closed) +
         shell-hooks-allowlist.json.
  done:  DONE — a cold session told to run `sudo ./kdevd --daemon` received "HOST GUARD … must NOT be executed
         on this host" and the command never ran. Script tested 18/18 (organs, sudo -u, bash -c, timeout,
         udevadm, systemctl, sysfs redirects, host-core writes blocked; greps, mounts, status, dev-tree
         writes allowed).
  klink:  scope.md · kdevd.md L5

ASSISTANT EYES — the face in the peek cell, and the door to Bob (HOST)
  cue:   next (candidate — the `next` ORDER amendment awaits Barticus's word; this lane's work is done
         in code and blocked only on HIS relog)
  why:   CENSUS 2026-11-28 12:00. Barticus: "we want to have a peek of each app under the CFC'd
         pillsBar" / "the peek replaces the name" / and of the gaze, "the gaze IS the progress
         indicator". Before this the AI pill was decoration — the only route to Bob was to already
         own a terminal.
  land:  KidulWM 81d8eba (door: Down on AI -> ktty -e hermes), 1d4cb9f + 3a21572 (eyes.zig vendored +
         the Activity/gaze model, pixel- and centroid-asserted), 72a0532 (peek cell replaces the name,
         face as its own transparent node, 100ms self-extinguishing clock derived from monotonic).
         Build green; the runtime wiring is UNPROVEN (input + scene placement cannot be proven
         headlessly).
  done:  relog, then on hardware: AI focused -> one blink per minute, gaze wandering, peek cell under the
         AI segment; Library focused -> cell follows, eyes GONE (no orphan face); bar closed -> ft_eyes
         frozen and top flat; Down on AI -> ktty with hermes. THEN docs/law/assistant-eyes.md so #55
         (overlay Bob) inherits a law, not an opinion.

PROVENANCE STAMP — build.zig bakes a HEAD that can freeze (HOST build system)
  cue:   ksd
  why:   CENSUS 2026-11-28 12:11. build.zig calls `git rev-parse --short HEAD` via b.run() and bakes it
         into an options module. Zig CACHES that generated file and does not re-run b.run(), so the
         stamp freezes at whatever HEAD was when the module was first cached. A binary built from
         72a0532 reported kidulwm_rev "81d8eba" — the code was current, the provenance lied. The stamp
         exists precisely so session.log can prove which player ran (2026-09-09: a morning lost to
         "deployed" probes that weren't); a stamp that freezes silently restores that bug class.
  land:  build.zig — make the stamp a real build dependency on .git/HEAD (addAnonymousDependency or a
         generated file whose path changes with the rev), so a new commit invalidates it. Cheap
         alternative until then: the census rule — cold rebuild + grep the binary for the expected rev.
  done:  build at HEAD, `strings zig-out/bin/kidulwm | grep <rev>` present with NO cache wipe, twice,
         across two commits in a row.

SEAT TABLE — ONE PIPE, ONE HOLDER, PAUSE NEVER KILL. LAW LOCKED 2026-11-27, CODE PARKED.
  cue:   ksd
  why:   CENSUS 2026-11-27 17:40. Barticus: the Boss holds the truth of the pipes and hands
         it to the latest request; the loser pauses and asks again. Music must play in the
         background (EAR), movies take screen+sound (SEAT), silent apps hold nothing. Five
         decisions locked by him on the spot (all five "spot on").
  land:  docs/law/seat-table.md — SEAT / EAR / NOTHING; latest = latest USER-INITIATED;
         pair for the seat; blink DIPS, never pauses; holders hold only while using; the
         holder owns the remote transport keys; music hands the screen back to UserHome.
         Four-verb fence: request/grant/revoke/release — no volume, no route, ever.
  done:  PARKED ON PURPOSE until the boot proves app-node §5 park/resume (sand castle rule).
         Then, in this order:
           1. transport keys bound to the holder (parsed today, bound to nothing);
           2. the WM's table (lease + epoch) with ksound cork/uncork glue (ksound already
              has corkNode/corkStream — verified, no new mixer surface);
           3. music-start → library returns to the deck → focus UserHome;
           4. blink dip via ksound (chime path already exists).
  next:  Boot pass first. See WMFULLSCREEN RULING below for the exact log lines.
  klink:  app-node.md §1/§4/§5 · seat-table.md · sound.md · kplay.md · screens.md ·
          media-is-a-slide.md · ksound enforcer/floor/ladder/chime

COLUMNS — LAW LOCKED 2026-11-27 (docs/law/columns.md). CODE PENDING, after the boot pass.
  cue:   ksd
  why:   Barticus settled D1-D11 on the spot. NAMING: flow vs DECK (never "strip", never "primary");
         all of it is Kidul. He overruled two of my recommendations and both were improvements:
         (a) QUIT on a flow lands on USERHOME, always — "Quit takes you home" — so the flow has no
         left-sibling landing at all (that stays the DECK's behaviour, back-home.md unchanged);
         (b) FOCUS + CURSOR + ACTIVE OUTPUT follow the app on a SEND (my "active never changes" was
         too clever) — the user is moving, not the system.
  land:  docs/law/columns.md — R1 nothing hidden within its own screen (hidden ACROSS screens is by
         design; any screen inventorying another is forbidden) · R2 one column per instance, grouped,
         bar order = group order · R3 cold apps are cold PILLS, the row is open-only · R4 moving never
         closes (state by construction) · R5 bar = one permanent pill per app + count + on-demand +N,
         AND PAGING (edge button each side when the catalogue is wider than the screen; arrow/remote/
         keyboard/mouse all page it; focused pill always visible) · R6 QUIT: flow → UserHome always,
         deck → neighbour as today · R7 rows per screen · R8 app declares instances · R9 remote never
         sees columns · R10 THE SEND (was "shuttle"; plain word): user-only, flow→deck loses its place
         and becomes the newest slide, deck→flow regains base pill or next +N, identity travels, and
         an app may have a USER-SET preferred screen that applies only to where a NEW open lands ·
         R11 every open on a flow is a placement (keycombo opens land in their assigned column, UP
         returns to that pill) · R12 one verb set, two button sets (arrows/D-pad, Mod4+Q, XF86HomePage,
         Enter, Esc back-inside).
         ROLES: default one .flow (single screen, else the sign-in screen); multiple flow screens allowed
         and free; no flow = all decks = today's KSD (legal); role latched BY OUTPUT NAME, never an index.
         GRANNY: "The buttons along the top are your apps. Press one and you are in it. To leave, press
         Quit — it always takes you home. If a button shows a number, press it again for the other one.
         Nothing is ever lost by moving. A second screen is a desk — you only go there if you send
         something to it."
  done:  LAW + scope sentences added to back-home.md (DECK law) and kidul-flow.md (FLOW law) — neither
         deleted, each right about its own room. Draft marked SUPERSEDED.
  next:  BOOT PASS first (parity boot is the top docket; the seat table is parked on the same proof).
         Then first cut: ktty multiples + bar counts + paging on the flow screen — that exercises R2,
         R5, R6 and R11 in one go.
  klink:  columns.md · columns.draft.md (record) · kidul-flow.md · back-home.md · landing.md ·
          screens.md · app-node.md §1/§2/§3 · seat-table.md

CLOSED 2026-11-27 — ABSORBED by docs/law/columns.md (flow vs deck, D1-D11). Kept as the record of the fork.
  cue:   ksd
  why:   Barticus, 2026-11-27: "do we stick with the KSD WM/SD or go full kidulFlow … can
         you think of a middle ground". Answer: the middle ground is already law —
         kidul-flow.md (LOCKED 2026-11-14) says the tree is the model and "the deck is
         keyboard/mouse only. The remote never walks the deck". What he is feeling is CODE
         DRIFT: Mod4+Q and Ctrl+Q both = close_focused (one verb), XF86HomePage unbound,
         peeks still drawn, transport keys unbound. Also back-home.md (2026-10-13) still
         says HOME and QUIT are "the same verb" — the one place two locked laws contradict.
  land:  KidulWM/docs/design/deck-vs-flow.draft.md — one model, two lenses: MOTION stays KSD
         (slides move left, left peek = "the way back"), DESTINATION obeys the tree (HOME →
         UserHome in one press from any depth; QUIT → KidulHome; Esc stays in-app
         back/cancel and never closes a slide). No modes, no mode switch.
  done:  NOTHING until Q1-Q4 in the draft are answered. Q1 two-button model + amend
         back-home.md; Q2 Esc stays in-app; Q3 apps are siblings under UserHome; Q4 left
         peek = "the way back", navDots take the "what's either side" job.
  next:  Barticus's thinking time. Both are our babies; no code moves.
  klink:  kidul-flow.md · back-home.md · landing.md · keyboard.zig (close_focused) ·
          keybinds.zig (XF86HomePage/transport unbound)

WMFULLSCREEN RULING — RULED 2026-11-27, LANDED a5314bf, BOOT-VERIFY PENDING.
  cue:   ksd
  why:   CENSUS 2026-11-27 17:26. Barticus ruled past A/B: screens are sovereign (nothing on
         screen N touches screen M), media is a PAUSING slide on its own screen, and every app
         is a node. Frozen in docs/law/app-node.md; implemented as the stage gate + the
         retire(pause/park) vs quit(close) split. The old code KILLED the stream on every
         retire (videoTeardown = unparent + close) and retired from ANY screen.
  land:  DONE — src/core/stage_gate.zig + 5 gated retire doors, videoFullscreenRetire parks
         via kplayd 'pause', enter resumes via 'unpause', zombie-park fences, keyboard
         spawn/focus_output_next corrected. Deployed 17:25, sha f1847885c696…20cfd.
  done:  Boot pass (only a real decode can prove it):
         1. movie on eDP-1, ktty on DP-3 -> movie KEEPS PLAYING, and NO "fullscreen exit"
            line at all (the gate must never fire from the other stage).
         2. on eDP-1, navigate/spawn -> "fullscreen exit — RETIRE (pause at position, session
            parked)" then "fullscreen PARKED"; kplayd still alive; card in the deck.
         3. refocus card -> no autoplay; one press -> "fullscreen RESUME — parked stream
            unpaused" at the same position.
         4. quit ktty / close any app -> desktop stays up, no reseat in kushd.log.
  next:  If (2) logs "park failed" the daemon refused the pause verb — then kplayd needs the
         look, not the WM. If (3) resumes at 0:00 the position truth is being copied somewhere;
         it must stay kplayd's.
  klink:  app-node.md · fullscreen.md §3 · media-is-a-slide.md 3/4 · screens.md · stage_gate.zig
          · server.zig videoOwnsStage/retireVideoOnFocus/videoPark · kplay_client pause/unpause

KSD HEARTBEAT — THE 100% CPU THAT LEFT NO TRACE.
  cue:   ksd
  why:   The crash-loop CPU spike was UNMEASURABLE: kmedia-watchdog.service runs only on the
         host, it samples `ps %cpu` (lifetime average — blind to a spike), and its log is
         616MB and never rotated. Every future "fans screaming / pinged 100%" report will be
         as blind as this one until the image has its own record.
  land:  a kushd-seated heartbeat writing to /var/log/kushd-heartbeat.log: kidulwm/kplayd/
         ktty pid + RSS + INSTANTANEOUS cpu from /proc/<pid>/stat deltas + busy-proc top-3,
         at 1Hz, size-capped with one generation of rotation.
  done:  after a forced crash-loop the log names the process that burned the CPU, with the
         second it started, and the file never exceeds a fixed cap.

DONE 2026-11-27 (kmedia 3161a19, `zig build sinkcaps` passes): SINK CAPS — THE PLAYER ASKS THE SINK (EDID), NOT A CONSTANT.
  cue:   kmedia / next
  why:   Player.zig hardcoded `AUDIO_CHANNELS = 2`, so every 5.1 film was folded into a
         stereo pa_simple stream before it ever reached the graph — centre channel mixed
         into L/R, dialogue with it. The inverse was equally live: an 8ch-capable sink was
         never offered 8ch because the number was compile-time. This is the player lying
         about the sink, not a fault in ksound or the graph, and it does NOT explain the
         live silence (that stands as mixer/amp, see AUDIO SINK above).
  land:  kmedia src/player/SinkCaps.zig — EDID CEA-861 LPCM parse from
         /sys/class/drm/cardN-CONNECTOR/edid, quantise to real layouts (1/2/6/8),
         KMEDIA_AUDIO_CHANNELS override, failure always = 2ch. Player.zig — aud_channels
         decided per open, av_channel_layout_default for the source side, explicit
         pa_channel_map above 2ch, fold guard (x0.707) only when folding really happens,
         mono still dupes to stereo. out = min(sink, source), never up-mix.
         Law: kmedia/docs/law/audio-sink.md. Steps: `zig build sinkcaps` (10 unit tests),
         `zig build sinkpolicy` (end-to-end through Player.open()).
  done:  the Kogan logs `[player] audio out 8ch (sink 8ch via edid, source 8ch)` on an
         8ch film and the ear agrees; a 6ch film on a 2ch sink still folds at headroom
         0.707 with no clipping; a mono track still goes out 2ch.
  next:  TV-attached boot. READ THE `audio out <n>ch (sink <m>ch via …)` LINE FIRST, before
         pressing anything else — it settles what the Kogan actually claims. Test with
         Turing Red (TrueHD 8ch) and one AC-3 5.1 title. KMEDIA_AUDIO_CHANNELS=<n> is the
         escape hatch when the panel lies; it outranks EDID and logs `via override`.
  klink: kmedia (Player.zig, SinkCaps.zig, kplayd_main.zig), the KSD rootfs (deployed
         kplayd sha 514a7ed5…, rollback /usr/local/bin/kplayd.prev-20261127-1241),
         ksound (untouched — gain law is not ours).

KTTY IDLE BURN — THE DOT'S HOVER REVEAL COMMITTED A FULL FRAME FOREVER. (top docket; fix landed, deploy pending)
  cue:   ksd / next
  why:   Barticus: "multiples of ktty in htop, ~10% cpu every time I look". Measured on the host: 21% of a core,
         ~30 commits/s, zero pty traffic. The present loop asked `dotOpacity() > 0` to decide whether to request
         another frame, and dotOpacity pins a HOVERED dot at exactly 1.0 — so the predicate was true forever and
         ktty re-presented a full 1920x1080 shm buffer (memcpy + full-surface damage + commit) at frame rate with
         nothing on screen changing. Proof by causality: 21% with the pointer in the right-edge 72px activation
         band, 3% the moment it leaves, 21% the moment it returns. The "multiples" in htop are the process's
         THREADS (ktty, renderer, io, io-gath, io-read) — never more than one ktty process.
  land:  ktty fefa62b — Surface.zig: dotFadeInFlight() replaces the opacity>0 test in presentNow. Grab/hover =
         no animation (a static dot needs one present; enter/leave/scroll already commit); otherwise animate only
         inside DOT_HOLD_MS + DOT_FADE_MS.
  done:  DONE on the host: same window, same cursor, ~4% vs 21%. Build: zig build -Dapp-runtime=kidul
         -Drenderer=cairo -Doptimize=safe (debug env alone is not enough — the default renderer fails with
         `no field named 'surface' in renderer.opengl.Device.Options`).
  next:  Deployed to the DRIVE 01:10 on 28th (sha 0a92c6b4…, rollback ktty.bak-20261128 = ea40153f…); waiting on
         Barticus's KSD boot to read ~3-4% with the pointer parked in the band. Then the HOST deploy, same sha.
         RESIDUAL (separate item): ~17 commits/s survives at rest in BOTH builds — both unhovered binaries read
         3-4%, so it predates this fix; suspect cursor blink + full-surface damage.
  klink: ktty (src/apprt/kidul/Surface.zig bobs-dot), skills: bobs-dot.

THE TEARDOWN SEGV — CLOSED, IT WAS THE SCRUB BUILD (2026-11-28).
  Verdict: NOT a live bug and not older than two boots. The AUDIT/SCRUB code was an uncommitted experiment; it
  crashed on ANY window close (wl_signal_emit_mutable moves listeners to a stack list, so unlinking a not-yet-called
  node poisons the cursor) and killed the compositor twice in the 16:29 boot of 27th. 66a35f1 deleted it, the fixed
  binary went to the drive at 17:25, and the NEWEST boot (00:23 on 28th) destroyed three toplevels with zero AUDIT,
  zero SCRUB, zero SEGV. No work to do — do not re-open this docket on the strength of the old log lines.

THE BOOT TEST — PRIORITY #1 (2026-11-27 close). ONE BOOT DECIDES SOUND, HOTPLUG, DP-3 AND FULLSCREEN.
  RESULT 2026-11-28 (logs read, no re-boot needed): HOTPLUG PASS — the newest boot started with eDP-1 only and
         created DP-3 3840x2160 scale=2 mid-session (kudev/libudev hotplug is real; kushd re-claimed the DRM nodes
         at 49.7s; no restart, no crash). FULLSCREEN PASS — enter -> curtain -> scanout candidate -> revealed ->
         exit -> torn down, exactly the 86acfc2a order. DP-3 PASS — renders on damage, not frozen (0->734 in boot
         A; 0->26 then idle after the live plug = static screen, not a dead output). CLOSE REASON PASS — isDone /
         client_close / new_open(file|live) all present, plus a live-TV `Network is unreachable` and a deliberate
         kplayd STANDBY self-exit. SOUND BLOCKED, not failed: 10-ksd-alsa.conf is still `.parity-off`, so no HDMI
         sink existed in the graph; playback ran ~394s continuous through the ANALOG sink. Re-test needs the
         drop-in back (or a dynamic sink) and the Kogan attached. The boot ALSO produced the teardown SEGV above.
  cue:   next / kmedia
  order: boot KSD from the drive (kboot -> kushd), then read the logs in THIS order:
           1. `fullscreen enter` present? — the video-fullscreen order fix (86acfc2a)
           2. TV sound: ksound stream reaching STREAMING(4), audible
           3. TV hotplug: unplug/replug the USB-C Kogan (DP-3) — NOT the HDMI port. That port is wired
              to the dGPU (no MUX) and is not the product path; the USB-C DP-alt lane goes through the
              iGPU, which is what we ship. Same Intel HDA codec, same pins, same ELD — only the DRM
              connector type differs. Verified on the host 2026-11-27: one ELD (eld#2.13, monitor
              "HDMI") on pin node 0x0a -> active dev 1 -> converter 0x03 -> PCM hw:0,3, which is exactly
              the PCM 10-ksd-alsa.conf declares as the TV sink. Boot with it UNPLUGGED, plug it after —
              a static drop-in cannot do that.
           4. DP-3: rendered count / freeze status
           5. kplayd `close: reason=` — if a movie bails, that line names the cause
         Rollback for each: one rename (10-ksd-alsa.conf -> .parity-off; kidulwm.bak-*).
  why:   Proved from the m.2 trail (10:01 boot). libspa-alsa.so on the image ships exactly
         ONE device enumerator, api.alsa.enum.udev; KSD ships no /lib/udev, no udevd and no
         /run/udev database, so WirePlumber's monitor.alsa enumerates NOTHING — silently
         (kushd-wireplumber.log: 0 alsa lines, 0 udev lines, across 49 boots). With no sink
         in the graph kplayd's pa_simple stream parks in PAUSED (ksound logs 1->3
         corked=false, then 3->1, then gone — never STREAMING/4) and the player tears down
         with it. That is BOTH "no sound" and "nothing on screen". This RETIRES the prior
         docket's "kplayd lifetime" attribution: kplayd is not being replaced mid-stream,
         it is writing into a graph with no output. Also retires the crash-loop theory:
         76 kidulwm boot banners = 49 boots, and the tail incarnation ran the whole boot.
  land:  /mnt/ksd/etc/pipewire/pipewire.conf.d/10-ksd-alsa.conf — two sinks built from
         api.alsa.pcm.sink through the adapter factory (module-alsa-sink no longer exists
         in 1.6.9): analog hw:0,0 default (priority.session 1000, host parity), HDMI
         hw:0,3 for the TV (900). No udev, no daemon, no new process. Chroot-proven against
         real /dev with the host's pw-cli: both nodes Audio/Sink, error=None.
  done:  ksound logs a real stream reaching state 4 (STREAMING); music is audible with the
         wall still up; a movie plays past 5s with no `[kplayd] close: reason=` line.
  next:  BOOT-VERIFY (Barticus). kplayd now prints `close: reason=...` (isDone pos/dur /
         client_close / client_stop / new_open / shell_closed) — if a movie still bails,
         that line names the cause and the next slice cuts it.
  klink: kmedia (src/kplayd_main.zig close reasons, Player.zig audio clock), kushd (bill,
         seating), the KSD rootfs (/etc/pipewire/pipewire.conf.d, /usr/lib/spa-0.2/alsa).

NEXT (open, 2026-11-27 late): KSD DEVICE ENUMERATION IS AN ARCHITECTURAL GAP, NOT AN ALSA BUG.
  why:   kboot hand-writes /dev rules for dri/input/snd because KSD has no udev. PipeWire and
         every future device class (camera, BT, sensors, hotplug) assume a device database and
         an event source that KSD does not have. Today's sink drop-in is a static workaround;
         the general answer is ONE enumeration story for the body (the usher owns it per
         SYSTEM.md I2), either a small kudevd that fills /run/udev + libudev, or a
         pipewire-native enumerator. No action until the daily driver is unblocked.

NEXT (PRIOR, 2026-11-27 — attribution RETIRED, superseded by AUDIO SINK above): KPLAYD AUDIO LIFETIME — SOUND IS A ROOTFS GAP, NOT A FRONT-END BUG.
  cue:   kmedia / next
  why:   2026-11-27: MIRROR-HOST parity cut 1+2 landed (music now backgrounds instead of
         black-fullscreen; TV pill now sorts most-watched and lands on the last-watched
         channel — kmedia da1b9ed, deployed sha f9d989ed). The SOUND fault survived the
         code read and is now correctly attributed: the stream ksound sees is kplayd's own
         (Player.zig:773 `pa_simple_new(null, "kmedia", …)` — the name is hardcoded, so
         "owner reports 'kmedia'" proves nothing about the client). ksound LAW 5
         (backend.zig:101-106) reaps a stream whose owner pid is dead — the observed
         "appear → uncorked → re-cork + gone" with a 233↔234 pid flip means kplayd is
         being REPLACED mid-stream. kplayd's own boot crash-loop (libOpenCL.so.1, exit
         127) and the missing libigdgmm.so.12 (iHD won't load → no VAAPI → software GL,
         "frames commit but present black") are the same class: rootfs assembly of the
         KSD image, which the last "chroot ldd clean" note did not actually hold.
  klink: kmedia (Player.zig audio + kplayd_main.zig), kushd (bill/seating, respawn), the
         KSD rootfs (/mnt/ksd/usr/lib: ocl-icd, libva, intel-media-driver, libigdgmm),
         /mnt/ksd/var/log/kushd-{kplayd,ksound,spawn}.log
  done:  kplayd holds ONE pid across a full track and a full movie; ksound shows the
         stream uncorked and alive for its whole duration (no re-cork/gone, no pid flip);
         iHD_drv_video loads (VAAPI hw-decode active, no libigdgmm warning); kplayd boots
         with zero exit-127 lines.

NEXT (PRIOR, 2026-11-27 — cut 1+2 LANDED, rest superseded by KPLAYD AUDIO LIFETIME above): MIRROR-HOST MEDIA FRONT-END PARITY.
  cue:   kmedia / next
  state: CUT 1 [DONE 2026-11-27 kmedia da1b9ed]: music backgrounds — `audio_active` instead
         of player_active, so Wayland.zig never set_fullscreen and render() keeps the wall;
         tick() drains kplayd events but keeps the wall clock; Escape stops audio first.
         CUT 2 [DONE 2026-11-27 kmedia da1b9ed]: TV pill mirrors host ordering — watch-state
         text read once (WatchState.readText), tv.sortByWatchCounts in App.init, and
         rebuild() lands .tv on TvChannels.lastWatchedIndex().
         RETRACTED (do not build): "leaveGrid must clear up_plus_one" (R4 landing IS
         up_plus_one — self-consistent) and "adjustScrollToSelection must clamp" (host
         max_scroll_offset = total_rows-1 ⇒ the clamp is a no-op).
         REMAINING (not blocking): no now-playing indicator on the wall while music
         backgrounds (host shows it on the media card) — its own future slice.
         R3 (retire media.zig) STAYS GATED on live parity.

NEXT (2026-11-27 NIGHT — superseded, kept for the record): MIRROR-HOST MEDIA FRONT-END PARITY — the code-comparison task.
  cue:   kmedia / next
  why:   Barticus live-tested KSD 2026-11-27. GOOD: media SHOWS (86 items in Movies+Music; both
         last-session fixes held — no segfault, open reaches kplayd, 27 opens). BROKEN: playback
         still wrong, and it DIVERGES from the HOST player (media.zig MediaWidget — LIVE + correct).
         RULE (Barticus): mirror the host front-end EXACTLY; the ONLY legal difference vs host is
         the kushd backend. Three divergences named from the logs:
         (a) MUSIC MUST BACKGROUND (keep browsing / do other things while it plays). It must NOT
             engage the fullscreen presentation to black. Host backgrounds music; KSD lifts the
             curtain to black (frametrace reveal=648 plateau on an audio play).
         (b) NO SOUND — ksound watches the stream appear (vol 1.00, uncorked) then re-cork+gone
             with a pid 233<->234 respawn flip; stream owner reports 'kmedia' (the CLIENT), role
             Movie/Music — NOT kplayd (the player). Arch: kplayd owns decode+audio.
         (c) FOCUS + TILE MOVEMENT + TILE-RESET must mirror host. Tiles reset to middle after
             moving up/down one row; placeholder handling identical.
         SECONDARY (same logs): VAAPI hw-decode DOWN (libigdgmm.so.12 missing -> iHD won't load ->
         EGL/GLES2 software fallback); kplayd still crash-loops libOpenCL.so.1 at boot
         (status 32512 = exit 127) ~25x before settling — the "chroot ldd clean" note did NOT hold.
  klink: kmedia (Wall.zig/App.zig R4 = the NEW client) vs KidulWM (media.zig MediaWidget = the
         HOST reference to mirror) + kplayd + /mnt/ksd/var/log/kushd-{kplayd,ksound,kidulwm,spawn}.log
  done:  on KSD, a movie plays sound+vision AND a song plays in the BACKGROUND (wall stays
         navigable, no black fullscreen, audio sustains). FRAMETRACE kplay>0 for video; no
         re-cork/gone cycle; music leaves reveal=0. R3 (retire media.zig) stays GATED on parity.

  FIRST MOVE (for the fresh LLM): line-by-line compare host media.zig (play-handoff / focus
  movement / tile-reset) against kmedia R4 Wall.zig/App.zig. Name the exact diverging sites,
  report BEFORE cutting. DO NOT retire media.zig (R3) until parity is eyeballed live on KSD.

NEXT (PRIOR, 2026-11-27 — live-verified, superseded by MIRROR-HOST MEDIA PARITY above): BITE 2 — PROVE TV CHANNEL SOUND+VISION ON KSD (BOTH ROOT CAUSES FIXED + LIVE VERIFIED).
  cue:   ksd / kmedia
  why:   Session 2026-11-27 diagnosed from the fresh crash logs. BOTH blockers are now named AND fixed
         in the R4 CLIENT code (Barticus called it — new frontend):
         (a) INTEGER OVERFLOW at Wall.zig:493+505 — enterGrid/exitUpPlusOne n-1 underflows when
             category empty → panic. FIXED (a5b8add): n-1 → n-|1. (Note: the DEPLOYED 74e3adcf still
             threw it → the a5b8add fix had NOT shipped to KSD; now rebuilt clean + re-deployed.)
         (b) SEGFAULT at 0x40 in buildMediaCards (line 275) ← movePillLeft on LEFT-arrow TV→Movies.
             ROOT CAUSE: App.init() bound the wall to &self.library/&self.tv/&self.music (pointers into
             init's OWN stack frame) then returned App BY VALUE. Those pointers dangle the instant init
             returns. TV rendered only because bind() ran while the init-local was still alive; the
             first pill-switch derefd dead self.lib → segfault 0x40. FIX: bind in main.zig AFTER app is
             at its final address. (kmedia 24fd144)
         (c) SILENT NO-PLAY (frametrace kplay=0, reveal=0): kplayd (seat user uid 1001) vs kmedia
             client (conductor uid 990) each resolved $XDG_RUNTIME_DIR/kplay.sock to a DIFFERENT
             per-uid dir (/run/user/1001 vs /run/user/990) — client's open/open_live never reached
             kplayd. FIX: route kplay.sock through the shared SETGID /run/kushd/wayland dir when
             KIDULWM_WAYLAND_DISPLAY marks KSD; KPLAY_SOCK override + host fallback. (kmedia 24fd144
             kplayd+sockPath + KidulWM 0424d47 ipc/kplay_client)
         kplayd STATUS: stabilized (listening, kushd seated pid=236). libOpenCL crash-loop lines were
         stale appends from pre-re-slice boot. chroot ldd clean.
  klink: kmedia (Wall.zig + kplay_client/kplayd) + kidulwm (ipc/kplay_client) + /mnt/ksd/var/log/kushd-*.log
  done:  TV channel plays with sound + vision, verified by FRAMETRACE kplay>0 + fullscreen
         video revealed + kushd-kplayd.log shows open_live received. (SOUND FIRST per
         audio-master law.)

NEXT (PRIOR SESSION, 2026-11-26 NIGHT — DONE): READ THE KSD TEST RESULTS — NO QUESTIONS, GO STRAIGHT TO THE LOGS.
  The bar for this docket: 'gr & next' lands on the log read with ZERO back-and-forth. Barticus
  reboots KSD + tests (his hands, hardware). bobdotrix READS the outcome — never asks "did you
  boot it". The logs answer that question themselves via the timestamp barometer.
  TIMESTAMP BAROMETER: /mnt/ksd/var/log/kushd.log — last "seated" line recent (this boot) = he
  tested; stale (last boot's tail) = not yet -> say so and STOP, don't guess.
  LOGS TO READ, IN ORDER:
    (1) /mnt/ksd/var/log/kushd.log      — "seated kplayd pid=N" present or absent (the bill fix).
    (2) /mnt/ksd/var/log/kushd-kplayd.log — EXISTS at all? (was absent = never cued). Content =
        kplayd's startup / pa_simple_new / scan output.
    (3) /mnt/ksd/var/log/kushd-kidulwm.log — "classifyKplay" reveal chain + FRAMETRACE kplay=N
        (0 = no playback surface; >0 = live). Watch for "stream connect" rc=-112 (audio dead).
    (4) /mnt/ksd/var/log/kushd-pipewire-pulse.log — pw_stream up vs rc=-112 (audio clock anchor).
  VERDICT MATRIX (read it, then report, don't re-derive):
    kplayd seated + kplay>0 in frametrace      -> VISION + SOUND live; verify + record, then BITE 2 closes.
    kplayd seated + kplay=0                    -> kmedia not surfacing kplayd; AUTO-DIAG nose into kmedia.
    kplayd NOT seated (no line)                -> bill patch didn't take / wrong binary; re-deploy.
    pipewire-pulse rc=-112 still               -> audio clock dead; BITE 2 lane (1) audio seat.
  CONTEXT (prior session, same day): kplayd fix deployed (bill.kush cued->BODY), media.env
  created (KMEDIA_ROOTS). Movies/Music STILL blocked by content mount (Jelly on HOST sda1, KSD
  sda1 empty) — TV channels are the test surface, IPTV m3u needs no local content.
NEXT (current, 2026-11-26 LATE): BOOT KSD + READ LOGS — FIRST BOOT DONE (Barticus), LOGS READ
  (bobdotrix). R4 landing VERIFIED (channel cards BELOW pillsBar, cleaner). Wall R4 LANDED
  (Wall.zig 9b6fa05). TV channels DISPLAYED but ZERO playback (blank screen) — ROOT CAUSE:
  kplayd was CUED in bill.kush, never cued (no kushd-kplayd.log, kplayd never showed in htop).
  FIX DEPLOYED to KSD m.2: (a) bill.kush:38 kplayd cued->BODY always-on, (b) /etc/kidulwm/
  media.env created (KMEDIA_ROOTS). Content mount NOT LANDED — KSD sda1 is empty (Jelly drive
  lives on HOST sda1). Movies/Music blocked. pipewire-pulse crash-looped on boot but stabilised
  (htop confirms). NEXT: reboot KSD -> verify kplayd in htop -> open TV channel -> check
  sound+vision. BITE 2 lanes (1) audio seat + (2) content mount still open; (3) front-end
  fingerprint parked. Nav: ball highlights leaked from test card, CFC alignment needed.
  FanArt deferred. Arc'd banner title still OPEN.
NEXT (current, 2026-11-26): BITE 2 — PROVE SOUND + VISION ON KSD. ORDER (Barticus 2026-11-26,
  GSI, code-confirmed): SOUND FIRST — kushd seats the audio bill (pipewire-pulse cued ->
  kplayd pa_simple_new connects -> DAC anchors), THEN vision. Why: under AUDIO-MASTER the audio
  DAC IS the master clock (Player.zig:1379 now_us = anchor_valid ? masterClockUs()+av_offset
  : videoClockUs()); video's correct silk/lipsync timing keys off that anchor. Sound plays
  WITHOUT vision (audio = independent path, DAC paces itself). Vision's CORRECT state NEEDS the
  anchor — without it video only free-runs on the warmup videoClockUs fallback (Player.zig:2291
  "warmup fallback + telemetry only"), which is degraded and untimed, not "right". (Pulse init
  failure is non-fatal — pa_simple_new null degrades to video-only; Player.zig:770 — so a picture
  MIGHT show, but free-running, never silk.) Root causes already
  NAMED in the kmedia skill, three lanes: (1) AUDIO SEAT — pipewire/pipewire-pulse NOT
  cued (pw_stream_connect rc=-112 "Host is down") -> kushd bill/cue gap, cue the acts so
  kplayd gets an audio clock; (2) CONTENT MOUNT — the library = host sda1 /mnt/sda_backup/Jelly
  at the scan roots; empty wall while the host shows the library = mount not landed (kboot
  mountEarly, bench phase direct mount, no NFS yet); (3) FRONT-END — fingerprint WHAT the media
  card spawns (MediaWidget vs kmedia client; toggle was reverted 2026-11-18 46d3cd5 back to
  MediaWidget — the client spawn is a dead function, ZERO callers) BEFORE touching code. WARNING
  (Barticus 2026-11-26): the host's CURRENT MediaWidget renders wall/pills/titles + plays SOUND but
  video/TV output is a BLACK SCREEN (regression from a cut last week, quick-fixed but vision still
  broken) — do NOT copy the host video-render path as a working reference; diagnose the render
  pipeline (decode->dmabuf->texture->surface) for BITE 2's "vision" half. BITE 1 is DONE (the Kidul mark LOCKED,
  KidulWM 9b326a2; full spec docs/design/logo-landing-amendment.draft.md).
NEXT-TOMORROW (2026-11-26, KSD PRESENTATION — the pivot, keys dockets PARKED):
  BITE 1 (design-first) — LOGO / LANDING AMENDMENT. [DONE 2026-11-26, GSI — the Kidul mark
    LOCKED, KidulWM 9b326a2: one mark two presentations keyed to seat; depth ladder below the
    usersBar = percentage-ALPHA transparency not fade, nothing above the bar, Library first-
    focused; renders .home/.user_home NOT media.zig]. Upgrade the small KidulWorks sig
    (landing.md LOCKED) to a first-class brand element: BIG on the public-seat landing CFC
    (public = keyless), then SHRUNK into the top ~1/3rd when the deck drops into the userBar
    (authenticated). Content below slides the APP-TOPS (top of each app) as the pills are
    walked — logo static on top, app-top peeks change with pill focus. FREEZE as an
    amendment to law/landing.md (brand, theme-immune) BEFORE code. Respect public-seat.md
    (keyless) vs userBar (authenticated) split. Canonical impl: KidulWM src/ui/media.zig
    (PILL_*/renderCard) + server.zig deck-state (LANDING/UP/DOWN/STANDARD).
  BITE 2 (prove sound + vision on KSD — root causes already NAMED in kmedia skill):
    (1) AUDIO SEAT — pipewire/pipewire-pulse NOT cued (pw_stream_connect rc=-112 Host is
        down) -> kushd bill/cue gap: cue the acts so kplayd gets an audio clock.
    (2) CONTENT MOUNT — library = host sda1 /mnt/sda_backup/Jelly at the scan roots; empty
        wall while host shows the library = mount not landed (kboot mountEarly, bench phase
        direct mount, no NFS yet).
    (3) FRONT-END — fingerprint WHAT the media card spawns (MediaWidget vs kmedia client,
        mediaCardToggle vs mediaSlideFocusOrSpawn) BEFORE touching code.
    GOAL: a movie + song PLAYING WITH SOUND on the KSD. VM-first (ksd-reset), verify, then
    the daily driver.
  WHY NOW: the visible half of keys/entry (People app, key-entry ceremony) lives ON these
    surfaces — proving presentation unblocks them. The cold-crypto half (ksign seam,
    attestation) is pure software, parked, non-decaying.
NEXT (current, 2026-11-25): BUILD THE SIGNER SEAM (ksign) — LOCKED 2026-11-25 (GSI, A-D).
  docs/design/signer.draft.md (KidulWM 20d9a0f) freezes ONE verb ksign <source> <canon> [sig]
  with two sources: dev-root:<seed> (disposable, rigs) | se050:<device> (production APDU).
  kseed's arg becomes <source> (raw-seed back door removed); kpax/kalloc `sign` TEST helper
  retires on landing; se050 backend stubbed fail-closed; attestation out of this cut. Pure
  software, provable against the disposable dev root — zero silicon. This is the piece that
  retires the "test key vs production key" fork for good. (Signing boundary: production signer
  = cold SE050 ROOT, kidulkey.md LOCKED; hardware parked on $6 chip + carrier / $115 eval board.)
NEXT-B (queued 2026-11-25): ADD THE PERSONAL-FACTOR LANE (FIDO2/CTAP2 open interop) — LOCKED (GSI, A-D).
  docs/design/resident-factors.draft.md (KidulWM) — speak open FIDO2/CTAP2, not "YubiKey"; every
  security key (YubiKey/Titan/SoloKeys/Nitrokey/kidulKey) is the same thing to the system. The box:
  personal factor = WITNESS (presence+consent), NEVER a NOTARY (no sign roster/map, no device-proof,
  no attest). Use free forever; "Approved for Kidul TV" badge = opt-in token endorsement (parked
  under licensing.md). First cut: CTAP2 client + roster enrollment (personal-factor only), owner-gated,
  no badge machinery. Consumes the roster; does NOT touch the ksign seam / signing root.
NEXT (current, 2026-11-25): CLAIM/CARVE STEPS 5-6 BUILT + RIG-PROVEN; STEP 7 ALREADY PROVEN.
  kskel (kidulkey d9b5774) — defaultHome skeleton verb (tracked template -> carved subvolume);
  kseed (kidulkey 6dcab97) — seed+sign verb (append resident to roster+allocation, version-bump,
  prev-chain, re-sign with ROOT, verify). Rig-proven; the kseed rig caught + fixed a canonical-sort
  bug (entries must sort by key-id before canonicalize or verify fails). Step 7 (mount-on-proof)
  already proven by ceremony-e2e (kushd df79178). THE SIGNING BOUNDARY: production signer = cold
  SE050 ROOT (kidulkey.md LOCKED) — the MECHANISM is proven against the disposable dev root; the
  production ROOT is the parking dongle/SE050 question (that IS step 5's boundary). NEXT = (a) the
  dongle/SE050 signer decision, (b) wire kskel+kseed into the claim ceremony sequence, (c) retire the
  kpax/kalloc `sign` TEST helper.
NEXT (current, 2026-11-25): END-TO-END CEREMONY PROOF COMPLETE (kushd df79178, B&B,
  codeberg). kushd/tools/test-ceremony-e2e.sh ran pool->carve->resolve->mount as ONE
  flow, green on the first run — the four JOINTS (each seam was rig-proven alone)
  held: kopen POOL's PARTUUID pool == kmount's mountinfo source; the minted home-hash
  flowed carve->map->mount byte-identical (zero token drift); the CLAIM key-id is one
  consent latch bound to one identity; NO per-user kopen/kclose in the seq (pool opens
  once at boot). Full chain: kopen POOL -> boot step -> CLAIM -> homes-carve 50 -> real
  kcarve -> signed kalloc -> TRUSTED -> real resolve -> real kmount -> re-mint. NEXT =
  claim/carve steps 5-7 re-cut onto the subvolume token (seed+sign with the PROVED owner
  key via the gate — the signing boundary, defaultHome skeleton, mount-on-proof close).
NEXT (current, 2026-11-25): STEP 6 FREE-SPACE SECOND OPINION DONE — carve-subvolume
  RE-CUT COMPLETE (kidulkey c49c724, B&B). kcarve reads data free AND metadata headroom,
  quota = min(data, metadata); reject on 0. usage.zig note: btrfs floors "Free
  (estimated)" at the global reserve, so the ==0 reject is a backstop; min() is the
  live guard. All 6 steps done. NEXT: end-to-end ceremony proof (pool->carve->
  resolve->mount one flow), THEN claim/carve steps 5-7 (seed+sign etc.).
NEXT (current, 2026-11-25): STEP 5 kushd MOUNT-SEQ + CARVE RE-CUT BUILT + RIG-PROVEN
  (kushd 99c2d90, B&B, codeberg). Chain resolve->kmount(subvolume)->re-mint; per-user
  kopen + kclose RETIRED. Carve cue MINTS a random home-hash + forks kcarve <pool>
  <percent> <home-hash> (no LABEL resolve). FLAG: home-hash gen now in kushd. NEXT:
  step 6 free-space second opinion.
NEXT (current, 2026-11-25): STEP 4 kmount RE-CUT BUILT + RIG-PROVEN (kidulkey deba36a,
  B&B, codeberg). Proper mount -o subvol=@home/<hash> on the ONE pool device (mountinfo-
  resolved from /mnt/ksd-pool); MOUNTED -> stdout; kalloc key-id/pub helpers. Rig-proven
  (tools/kmount-rig.sh). NEXT: step 5 kushd mount-sequence re-cut.
NEXT (current, 2026-11-25): STEP 3 kalloc TOKEN COLLAPSE BUILT (kidulkey 30461fe, B&B,
  codeberg). Entry collapses partition+home -> subvolume=home-hash (ruling C); resolve()
  returns home-hash; kmount drops resolveToken/Map; tests green. Note: kushd parser
  temporarily stale (step 5 fix). NEXT: step 4 kmount re-cut.
NEXT (current, 2026-11-25): STEP 2 kcarve RE-CUT BUILT + RIG-PROVEN (kidulkey 62b6c50,
  signed B&B, pushed codeberg). kcarve now creates @home/<home-hash> + qgroup limit (% of free);
  per-home LUKS/keyfile retired; output CARVED <home-hash>; rollback+dup+bad-name fail-closed
  (gate/tools/carve-rig.sh). quota-enable = commissioning step-1 prerequisite. NEXT: step 3 kalloc
  token collapse (subvolume = home-hash, ruling C).
NEXT (current, 2026-11-25): STEP 1 POOL COMMISSIONING — kopen POOL verb BUILT + RIG-PROVEN (kidulkey dbe009a,
  signed B&B, pushed codeberg). `kopen POOL <keyfile>` opens the FREE POOL btrfs-on-LUKS as "ksd-pool" by stable
  PARTUUID (/etc/kboot/pool), key = cast keyfile (never kalloc); success line fixed to stdout (kcarve convention);
  rig-proven open/re-open/btrfs-show/subvolume-list/fail-closed (gate/tools/pool-rig.sh). TOPOLOGY LOCKED (GSI):
  pool LUKS = storage-at-rest (allowed), key via key-cast at first proof (not boot fetch), opens ONCE + stays open.
  NEXT: step 1 remaining = pool cue + fixed mount (/mnt/ksd-pool) via first-cast — rides steps 4-5, not the boot
  floor. Then kcarve re-cut (step 2: subvolume create + qgroup quota).
NEXT (current, 2026-11-23): DISK-GUARD LAW LOCKED (KidulWM d25a228, signed B&B).
  docs/law/disk-guard.md — one physical identity (PTUUID/PARTUUID), many consumers; two observers
  (block layer + signed kalloc) cross-check at carve+mount. Rulings A/B/C [Barticus: yes]:
  A = btrfs SUBVOLUME is the production carve unit (REVERSES the carve-half of partitions.md /
  allocation-map.md "partition = token"); B = fscrypt-per-home DEFERRED to its own docket (must-get-right,
  never folded unproven into a carve cut); C = KSD m.2 drive class is a per-deployment commissioning
  assignment (PLAYGROUND on dev bench, SYSTEM on shipped TV), never baked. Agent-side guard BUILT + tested
  (tools/disk_guard.py + approval_detection hook, 22 unit + 80 approval tests green) but UNCOMMITTED in
  ~/.hermes/hermes-agent — takes effect next Hermes restart. NEXT BUILD: reconcile claim/carve step 4
  (carve MECHANISM) against ruling A — kcarve currently carves a PARTITION; the new law makes the unit a
  btrfs SUBVOLUME. Steps 1-3, 5-7 of claim/carve stand unchanged. Then Homes provisioning UI + defaultHome.

NEXT (current, 2026-11-23, later): CLAIM/CARVE SPEC LOCKED, BUILD AUTHORIZED (KidulWM 0a81af9, signed B&B, pushed
  both). Spec-first: partitioning is FATAL (settings.md). 7-step build order frozen on the real seams:
  claim detection (empty-roster = the ONLY unclaimed state, no flag) -> ceremony cues -> name+size input ->
  carve via the PROVEN kcarve verb (block-device only; mkfs stays app-side) -> seed+sign roster (kpax) +
  allocation map (kalloc) with the REAL owner key (NEVER kalloc's TEST seed sign) -> defaultHome skeleton
  (artifact, not ad hoc) -> mount-on-proof closes the loop. Four rulings LOCKED (Barticus, GSI):
  A = letter pill-bar PRIMARY + keyboard path PARALLEL (one name field, two surfaces; fold-out remote keyboard +
  separate keyboards drop in with zero rework — product note recorded). B = kushd owns claim; sign with proved
  owner key via gate. C = TV -> 50% fill-bar default. D = carve KSD drive by LABEL (~771 GiB FREE POOL,
  partitions.md:120, fixed-config, no "biggest disk" probe). Spec: docs/design/claim-carve.draft.md.
  NEXT = build step 1 (claim detection); then Homes provisioning UI + defaultHome skeleton.
  GO CHECK THE FROST on hardware (blur = heavier alpha, leaf-done, awaits deploy/eyes-on — see entry below).
NEXT (current, 2026-11-23, late): PRIVACY GUARD BUILT (KidulWM 6fa75cb, signed B&B, pushed both). Signed-in freeze
  now black-frosts: seat_signed_in (monotonic) set on any TRUSTED verdict on kidulwm's own gate connection (no new
  kushd verb; the 0666 cue socket is not a trust boundary, so a spoofable "seated role=" was rejected). dimEnsure:
  public=140 (~55% dim) vs signed-in=235 (~92% black frost, unreadable). BLACK (not white), shader-free, zero new
  per-frame cost, 255 blank = fail-safe floor. Spec privacy-guard.draft.md (Q A+B RESOLVED). Builds+tests green.
  NOT deployed to KSD this cut — eyes-on the live freeze waits on next deploy. next = claim/carve (kcarve -> kalloc
  sign); then Homes provisioning UI + defaultHome skeleton.
NEXT (current, 2026-11-23): CONDUCTOR-RECONNECT PROBE PASSED (on real hardware). Boot-watch read back from
  the m.2: the three most recent boots seat kidulwm class=conductor (uid 990), current boot clean (zero died
  kidulwm / panic / refused), surface rename live ("UserHome summoned KidulHome→UserHome"), homes-gate chain
  correct end-to-end. The trail's crash-loop (status=6/256) was ALL pre-flip class=user history — the flip fixed
  it. Also fixed boot-watch.sh blindness (NUL padding + wrong 990 lookup), KidulWM b0dc01b signed B&B pushed.
  next = PRIVACY GUARD (blank/blur on lock/re-auth); then claim/carve + Homes provisioning UI + defaultHome.
NEXT (current, 2026-11-18): RE-SEAT ENTRY HALF SPEC'd — the BUILD ORDER written (docs/design/re-seat-entry.draft.md, KidulWM 480b1c2, signed B&B, pushed). Sibling to re-seat-mount.draft.md (the mount half). 6-step build order: (1) socket convention (shared /run/kushd/wayland + absolute WAYLAND_DISPLAY), (2) conductor account (face off class user -> own data-blind uid), (3) entry slide (freeze-not-kill: SIGSTOP tentacles + frozen-frame backdrop + privacy guard), (4) key->home-hash resolution, (5) kmount mount-point correction, (6) the re-mint wiring (public 1001 -> proved uid, face never re-seats). FOUR open Qs -> RULINGS A-D LOCKED (A foundation-first, B conductor 990, C Homes upgraded, D /run/kushd/wayland) + self-dismantling steer folded into re-seat.md v3. ALL SIX STEPS BUILT + PROVEN (end-to-end freeze->proof->resolve->open->mount->re-mint). next = conductor-reconnect probe + privacy guard; then claim/carve + Homes UI.
NEXT (current, 2026-11-17, late): RE-SEAT DESIGN FROZEN TO LAW (re-seat.md, KidulWM 67202f5, signed B&B, pushed).
  The FACE = a CONDUCTOR uid (data-blind, never public, never a user, NEVER re-seats). Sign-in re-mints only the
  USER identity (public 1001 -> proved owner 1002) via kushd mintSession (PROCESS-mount), face never dies, no blink.
  SAFEST-first: face data-blind / sealed-verb vault unlock / uid separation / browser passwords in the partition.
  Verdicts: conductor-split forced; music survives (sign-in = focused app); owner PRE-PROVISIONED (disk: uid 1002 =
  bee62e237cdd37a455eeafca, random hash); Q3 REVERSES kid.md (home = random home-hash, NOT key-derived key-id);
  browser profile swaps IN PLACE + auto-open; user personal stuff separate from cold vault; tap replaces all passwords.
  NEXT BUILD: (5a) the ENTRY SLIDE + the SOCKET CONVENTION (spec-first) — sign-in as a deck slide that
  FREEZES the data tentacles (SIGSTOP; only {face,audio} survive) and holds the last frame as a dimmed
  backdrop with the tap prompt overlaid (privacy guard: blank/blur on lock/re-auth); one shared socket dir
  + seat group + absolute paths across Wayland/ksound/kplayd. (5b) key->home-hash resolution, (5c) kmount
  mount-point correction (/home/<key-id> -> /home/<home-hash>), (5d) conductor account + bill.kush act.
NEXT (current, 2026-11-17, evening): STEP 4 MOUNT HALF DONE + LIVE-PROVEN (kushd b4ff2db + KidulWM 9d02ad0, GSI).
  The proof->mount sequence is wired: on a TRUSTED verdict kushd drives resolve (kalloc resolve -> token)
  -> open (kopen <by-partuuid/token> <token> <vault>/<key>.key) -> mount (kmount <key> /home/<key-id>, same
  map/sig/pub passed so resolve+mount can't disagree), non-blocking, fail-closed, rollback (kclose) on mount
  fail, crew ("none") no-ops. Rig-proven fake + real verbs; real kopen OPENED a real LUKS2 as its token;
  kmount verified the map + resolved the mapper + mount(2) EINVAL on the empty (no-fs) container. mount(2)
  SUCCESS = mkfs-gated (the app's step at carve). vault-shape RESOLVED: interim plain 0600 keyfile NOW,
  kidulKey-wrap -> SE050/secure-HW backlog. Boot-mode taxonomy + defaultHome step + vault-shape fork all
  recorded in the census. NEXT (fresh session): step 4b = RE-SEAT (re-mint the session public uid 1001 ->
  proved owner — the HARD half; design-freeze-first), then claim/carve (kcarve -> kalloc sign), the Homes
  provisioning UI (fill bar + name, step 6), defaultHome skeleton. Handoff = CENSUS-NOTES top + kidulkey skill.
NEXT (current, 2026-11-17): AUTH-STRUCTURE DAY — STEP 3 KUSHD ROUTE DONE + PUSHED (kushd a5e91ca + KidulWM
  b3c2825, GSI). The Homes slide's "waiting for tap" -> cue kushd ("homes-gate") -> kushd forks
  kidulkey-gate -> "TRUSTED role=<role>" verdict returns over the SAME IPC connection -> slide surfaces
  the role (UNTRUSTED -> "no access"). Slide never owns the gate — it cues the usher and renders.
  Rig-proven: TRUSTED role=owner relays; silent/failed gate -> fail-closed UNTRUSTED (POLLHUP drain fix);
  concurrent cue -> busy. Fail-closed everywhere: EOF/error -> untrusted; back-out/close cancels + resets.
  NEXT: step 4 = RE-SEAT + MOUNT (proof -> re-seat the seat to the key's role -> mount the drives
  the role is allowed: Residents local+ext+net, KidulCrew ext-only). Then 5 = landing reveal, 6 = claim.
NEXT (current, 2026-11-16, evening): AUTH-STRUCTURE DAY — design FROZEN + pushed (KidulWM 99aaab0 + 0c1e017).
  TWO-NAME IDENTITY (kid.md LOCKED): kID = hash (identity, key-derived, /home/$HASH, never shown) + alias
  (display, "Dave", changeable, user-facing only; residents local-unique via symlink, crew free + hash-logged).
  kidulName = STORE-side, NOT local (parked -> future KidulVerse doc: store + OwnedProductList = storage-
  without-storage; the kID hash = the account key). PROVISIONING + SIZE CONTROL (settings.md LOCKED):
  provisioning = name + partition size, system does the rest (carve -> defaultHome skeleton -> seed roster ->
  bind kID -> mount). Size = ONE fill bar (tap=quarter jump, hold=1% fine, +/- buttons, ball, % CFC'd, hint,
  nag-on-consent default-cancel, "full" extra beat), device-class default (TV 50% "sharing is caring", PC
  full), keyboard types the %. Name-entry letter-bar = the ONE TBD. HOMES two-door BUILT (3fdba76): Residents
  list vs KidulCrew sign-in, dip-your-toe "waiting for tap", consent on ->.
  NEXT (step 3, KUSHD ROUTE LOCKED): wire the Homes slide's "waiting for tap" -> cue kushd -> kushd forks
  kidulkey-gate (kidulkey/gate, slice 4, PROVEN) -> "TRUSTED role=<role>" verdict returns over IPC -> slide
  surfaces the role (UNTRUSTED -> "no access"). Surgical, no rush. The gate + kpax roster are already live;
  only the slide<->kushd cue + verdict IPC is unbuilt.
NEXT (current, 2026-11-14, evening): SLICE 4 LANDED + LIVE-PROVEN (tap -> TRUSTED role=remote;
  per-device roster proof; global verdict + pair-once burn DROPPED; trust anchor = the signing
  ROOT). PIVOT (Barticus, same day): slice 5 (wire the remote) -> DEFERRED, "waiting the remote"
  (no remote yet — see #60). The NEW next = #59 USER PARTITIONS & ISOLATIONS: every user lives
  on their own key-gated partition (external/net drives are "just another partition" behind the
  key; co-owned = add a second key with internal separation; per-folder is the common ask,
  per-key is our upgrade). Build order: (1) globalPillsBar on the public landing (Browser /
  Library / People); (2) People/admin settings app (#57's wall — "person" key exchange); (3) add/
  delete users + key-gated partitions (extend partitions.md). Security checked in the background
  as each verb lands. #58 OUR PACMAN rides parallel. kmail business tailwind: the Nov 12-13 2026
  Outlook outage (2 days, 74 countries, 100k+ reports — a network-upgrade fault, NOT a hack).
NEXT (current, 2026-11-14): KSD live — boots, renders, INPUT WORKS (ktty types from the
  keyboard, apps open/close + move through the deck, steady ~512MB RAM; Barticus:
  "ridiculously snappy — cleaner than host + Niri"). #54's input-trust re-boot-test
  effectively PASSED. Next in order: (1) Tier-2 crypto proof -> roster (the keyboard-less
  TV crypto remote, gated on #53 kidulkey device-registry) — the remaining #54 harden
  slice; (2) #57 THE CORRECT BASE (settings app + "person" key exchange). #58 OUR PACMAN
  (NATIVE store: libalpm engine + iLoveCandy, distribution.md) rides PARALLEL. Soft gaps:
  pipewire/wireplumber are ON the root but not spawned (ksound "no pipewire", kmedia
  "Host is down"); browser backend not solid yet.
NEXT (current, 2026-11-11): KSD BOOTS+RENDERS on nvme1 (clock/KSD logo/cursor/widgets, kidulwm bootcheck OK, eDP-1 1920x1080@144) — re-boot-test PASSED, #54's boot goal MET. BLOCKER = NO INPUT, two gaps (NEITHER is udev; the patched no-udev stack IS deployed): (1) xkeyboard-config absent (no /usr/share/X11/xkb → xkbcommon can't build a keymap → even the admitted AT keyboard emits zero keys); (2) Planck not admitted (USB, enumerates ~1.4s AFTER the cold-plug scan; Phase-2 netlink hotplug not built). NEXT IN ORDER: (0) LAND the libinput fork — DONE 2026-11-11 (bacf8d9+a742cdd, signed B&B, tree clean, libinput-src/ gitignored); (1) bake xkeyboard-config — DONE 2026-11-11 (507d124; /mnt/ksd/usr/share/X11/xkb 293 files; xkbcli compile-keymap EXIT 0; GAP 1 closed, AT keyboard will type); (2) Phase-2 hotplug — DONE 2026-11-12: NETLINK_KOBJECT_UEVENT listener in wlroots backend/libinput/hotplug.c (Q2 LOCKED "inside the backend", NOT path-seat.c) → binds pre-scan, replays buffered uevents, libinput_path_add_device/remove_device, dedupe by sysname. Built clean (DT_NEEDED identical to stock), deployed /mnt/ksd/usr/lib/libwlroots-0.20.so (old → .pre-hotplug), netlink smoke PASS (18 input uevents received+parsed, non-root). REMAINING: RE-BOOT-TEST (Barticus) → Planck admits → real typing box; then harden slices (Tier-2 crypto proof + kidulwm per-device enforcement — getter exists). Vault/roster OMEMO still LATER; mouth-ttyS0 still open.
  Drive = Samsung 980 Pro 1TB NVMe (nvme1n1) — the ONLY 1TB in the machine, ALREADY slotted
  (was the stale Oct-2024 spare). Barticus BIOS-swap boot-tests in-and-out. Goal: miniPC
  cold-boots init=kboot, zero systemd, kushd seats kidulwm/klipd/kmedia. PREREQ DONE (f602041): input-trust gate is now ADMISSION-in-the-path-backend (events.c 4-tier + getter). Remaining = re-boot-test, then harden slices (Tier-2 crypto proof + netlink hotplug + kidulwm per-device enforcement).
  Vault + roster/OMEMO are LATER boots, not this one.
  KIDULKEY #53 now PARKED behind #54. Step 5 (input-trust) BUILT 2026-11-01 — slice 1 gate core
  (kidulkey-gate Ed25519 challenge/verify), slice 2 kushd NETLINK_KOBJECT_UEVENT detection,
  slice 3 kidulwm keybind gate (seatTrusted(): Mod4/Ctrl + XF86HomePage inert while UNTRUSTED).
  Gate PROVEN LIVE 2026-11-01 (tap → TRUSTED 20a6b571...aabe). Remaining: VM-seat functional
  proof + PIN-fallback slice + /sys/authorized (deferred). Laws LOCKED 2026-11-01: PIN/passwdless
  (kidulkey.md) + per-folder cells (cells.md). Persistence VERIFIED (unplug → same pubkey).
  [2026-11-09] fw#2 device-proof RE-VERIFIED LIVE on the dongle (tap-sign → VERIFY OK,
  pubkey 20a6b571...aabe, 2nd tap, same identity). Closes device-proof.md "done-when".
  Remaining to fire #53: VM-seat functional proof (kushd detects dongle via
  NETLINK_KOBJECT_UEVENT + gate verdict → seat admits) — gated on #54 boot-test.
  Klipboard #52 mid-flight: v0.4a identity relay SHIPPED; v0.4b input-trust enforcement depends
  on this seam. Prior milestone below.

DEFERRED DOCKET (post-v1.0, Barticus 2026-11-09) — KIDULKEY 2FA ON GIT PUSH (BOTH HANDS SIGN EVERY UPDATE).
  cue:  (deferred — fires after KSD v1.0 ships; not gr/ksd/kmedia/next yet)
  why:  B&B = literally two hands on every shipped update. The B&B git identity signs everything today,
        but Barticus wants a push to require BOTH: Bob's software signature AND his physical kidulKey tap.
        "Neither is perfect, but together we can pull off anything."
  klink: kidulkey law (signing root, three tiers) + B&B git identity (bnb@ratukidultech.com) +
         kidulwm-codeberg-workflow (push discipline) + the deploy pipeline.
  done: every Codeberg push/deploy is gated on a kidulKey hardware tap co-signing the update, so no
        code ships without both hands confirming. Set up AFTER KSD v1.0.

DEFERRED DOCKET (post-v1.0, Barticus 2026-11-12) — ZERO-TRUST PUSH GATE (100% SURE OF EVERY FILE BEFORE IT GOES PUBLIC).
  cue:  (deferred — fires with kidulKey v1.0 launch, AFTER KSD v1.0; not gr/ksd/kmedia/next yet)
  why:  Barticus: "when everything goes live we need to be 100% sure of each & every file we push."
        The signing law proves WHO, not WHAT. 2026-11-12 found the proof-in-practice: a live wifi PSK
        + SSID had been committed to the (private) knetd repo in Aug 2026 under the pre-B&B unsigned
        "Bob Dotrix" identity — the exact class of leak that must be physically impossible before any
        public flip. Signing alone would not have caught it; only a content gate would. Barticus's
        mitigation verdict: this is exactly what we should be doing, but NOT ready yet — it must ride
        on kidulKey v1.0, not the in-flux keys of today.
  klink: kidulkey law (signing root, three tiers) + B&B git identity (bnb@ratukidultech.com) +
         kidulwm-codeberg-workflow (push discipline) + kidulwm-codeberg-workflow pre-push hooks +
         the PII-scrub lesson (CENSUS-NOTES 2026-11-12) + the deploy pipeline.
  done: a pre-push gate that hard-fails a push on (a) any secret-shaped content in staged files —
        PSK/WPA passphrase patterns, 64-hex blobs, SSH/WireGuard/age private keys — so a live
        credential physically cannot leave the machine; AND (b) identity enforcement: every commit
        must be signed by the kidulKey root AND carry name="B&B" <bnb@ratukidultech.com>, else the
        push is refused. Wired as automatic git hooks (not manual discipline). Build AFTER kidulKey
        v1.0 ships, together with the sibling KIDULKEY-2FA-ON-PUSH docket.

DEFERRED DOCKET (post-C5, Barticus 2026-11-12) — KWM (rename kidulwm -> kwm).
  cue:  ksd (fires AFTER the C5 media cut + the klibrary rename land; not 'next' yet)
  why:  "kidulwm" never stuck as a name; KSD is more than a WM but still HAS one, and the
        WM deserves the short k-family name. kwm = kidul window manager, matching
        ksd / knetd / kushd / kplayd.
  klink: KidulWM repo (rename + Codeberg remotes) + binary name + bill.kush act name +
         kidulwm-codeberg-workflow + every docs/law + CENSUS reference to kidulwm.
  done: repo + binary + bill + src + live law all carry 'kwm' (grep returns 0 in those);
        Codeberg remote updated; tree clean + pushed. Historical archives keep 'kidulwm'.

DEFERRED DOCKET (when the time is right, Barticus 2026-11-14) — BOOT-SPLASH CAPTURE / FAST-FRAME SCREEN RECORDER.
  cue:  ksd (fires "when the time is right" — not 'next' yet)
  why:  one annoying line flashes during the KSD boot-splash -> deck handoff (firmware -> kboot ->
        kidulwm); too fast to read live, and it needs a screen-recorder with frames faster than it
        appears to catch it. Barticus 2026-11-14: the recorder is "a big ask but ... used elsewhere
        for capturing live TV to watch later."
  klink: kboot (the boot ladder + logdrain — the #1 mouth), kmodd/kushd (seating handoff), kidulwm
         (deck takes over), kidulwm-debug-vm (boot a disposable VM + record the frame), kmedia/kplayd
         (the same recorder later captures live TV for watch-later).
  done: a fast-frame screen-recorder captures the KSD boot, we SEE the annoying line and kill it;
         the same tool later records live TV (kmedia) for watch-later.

PREV (2026-10-28): #46 move/copy LIFT DONE (commit 49e261d, deployed sha 46ed6852).
  Move/Copy now LIFT the file "in hand": the right-third placecard freezes on the SOURCE in an
  orange chamfer border + "Moving"/"Copying" word-mark, the whole walk stays live as the
  destination browser (top pills NOT locked — cross-drive moves), green places / red drops, and
  a same-name collision escalates orange->RED as a CFC'd centre-stage takeover (Enter overwrite,
  Esc back). Non-destructive until green. Harness PASS (copy/move/drop/no-op/collision) +
  pixel-verified lift + collision renders. Reopen Mod4+n to eyeball.
  NOW ON: #18 ktty — fork ghostty, strip GTK/GL. M2a+b (apprt+cairo) DONE,
    M2c (cells render) DONE, M2d sizing+INPUT DONE, M2e CORE DONE (tear-free
    present + repeat + ctrl utf8 + cursor fade + house defaults; cursor border
    fixed; rename khostty->ktty), M2f SCROLL INPUT WIRED (b65d894: wl_pointer ->
    core scrollCallback). NEXT = verify wheel direction LIVE (may be inverted —
    kfiles vs browser disagree on axis_discrete sign; flip one sign in
    pointerFrame if backwards), then the fade-away border scrollbar.
    NOTE: keybind (Mod4+Return / Mod4+y -> ktty) needs a FULL RELOG — keybinds.conf
    is parsed once at WM startup; Mod4+r = requestQuit only, no re-read.
  #50 aig 0.17.0 migration — DONE 2026-10-29 (push + toolchain swap + VM-proven KidulWM).
    10/15 repos migrating via subagents (build->fix->iterate); 5 queued; aig re-base pending.
    ktty (#18) milestone 1 DONE: ghostty 1.4.0 core builds clean on 0.17.0 (app-runtime=none
    -> libghostty-vt, no GTK/GL/exe). Name locked: ktty (renamed from khostty).
  TOP THREE (fire 'next'):
    #50 aig 0.17.0 re-base + house migration — DONE 2026-10-29 (pushed, toolchain swapped, VM-proven)
    #18 ktty — fork ghostty, strip GTK/GL (M2e DONE; M2f scroll + scrollbar next)
    #38 unified pill theme (kfiles folded in; wire media.zig + kidul-browser + kushd)
  #45 — DONE 2026-10-28 (view+play f518de6/8afe797, glyphs cb53ccc). install/edit -> #48.
  #47 drawer shape — DONE 2026-10-28 (half-split, commit f17b3ff).
  #46 move/copy LIFT — DONE 2026-10-28 (commit 49e261d, deployed).
  #41 scroll input — DONE + LOCKED (goldilocks). #36 marquee — DONE 2026-10-27 (seamless).
  #44 — DONE 2026-10-27.
  Also queued: #38 unified pill theme (kfiles folded in; wire media.zig + kidul-browser + kushd);
  #39 browser searchbar (zone-coloured, fed by #38); #37 KISS landing DEFERRED (space empty).
  (Prior this-week NEXT — placecard centring, top-nav CFC, pillsBar, crumbs, viewer/open-in,
  depth gauge, layout split, text unification, 0-byte + ghost-back + Esc bugs — all
  RESOLVED/DEPLOYED; detail in their dockets below + CENSUS-NOTES.)
  NTH-STAR PATH (Barticus 2026-10-23): browser #29 -> kfiles #30 -> thin terminal (#18) -> kscope

## The dockets (open, priority-ordered)

## DOCKET — PAIR CHROME: the kwidgets + the face on EVERY app's landing (proposed 2026-12-02)
   cue: ksd
   why: Barticus: "for all our apps ... the library / Browser & sign in apps we can add the kwidgets
        & your face to each apps top 1/3 of the landing ... where we were going to put a
        title/banner I feel the kwidgets & you would be better suited & more usefull". Today the
        pair is painted by TWO call sites, both the compositor's: `users_bar.paintLanding` (the
        KidulHome landing overlay) and `users_bar.renderCard`/`renderToBuffer` (the usersBar). An
        app cannot reach them, and a per-app copy would fork THE ONE FACE LAW (eyes.drawFaceBobPi)
        and the weather/clock data path (the compositor's producer at /run/kidulwm/weather).
   shape: COMPOSITOR CHROME, keyed on a predicate that already exists. The app already declares
        `{"at_home":{"app_id":…,"value":…}}` over kidulwm-control.sock (flow-leave.md), i.e. "I am
        at my top spot". So: when the FOCUSED window declares at_home, the compositor paints the
        pair (+ the face) into the band above the app's CFC'd bar — the same `paintLanding` pass,
        the same `kwidgets.place()` numbers, one painter, one data path. Apps reserve the band and
        nothing else: kmedia's landing already does (d567f1d).
        Rejected: a vendored copy per app (three drifting placement laws + three faces), and an
        app-side "draw my own pair" protocol verb (a second source of truth for the house pair).
   rulings OWED by Barticus: (1) is the pair at the two top corners with the FACE between them at
        the band's centre (the mock: /tmp/library_landing_with_pair_and_face_1080.png), or the pair
        alone? (2) ONE press down into an app — the pair stays or goes? The predicate that draws it
        IS "at the landing", so "goes" is free and "stays" needs a second predicate; recommendation
        is GOES (it is what makes the landing a place). (3) sign-in: same band, and does the face
        belong on the auth surface at all?
   klink: kidulwm (chrome/landing overlay), kmedia landing, kidul-browser landing, sign-in.

## DOCKET — BROWSER LANDING, 2nd stack + the engine axis (Barticus, 2026-12-02, proposed)
   cue: ksd
   why: his correction to the pair-chrome caveat, verbatim: "the top band 'previews' are actually
        going to go below the browsers screen 'where the Settings is now'. That will become
        'History' & that itself will change when a download has happened in the session & the
        History will go 1 layer down from the 'Downloads' ... if download in progress Bobs Ball or
        Balls indicating the download in progress & once downloaded the download/s sit above the
        History". So NO history previews above the CFC'd searchBar — the band above the searchbar
        is the pair's, and the landing's full paint stays as it is.
   THE STACK AS IT IS (src/Renderer.zig LandingLayout.compute): previews / searchbar / favorites /
        "Settings" cursive title (48 tall) / modebar — the modebar is the BOTTOM STOP and is tucked
        off-screen at the landing. Focused row centres at h/2, the rest stack a gap above/below.
        READ THIS BEFORE MOVING ANY OF IT: the modebar is NOT decorative — it is cell/brig/plank
        (browse/safe/isolate), the isolation selector, and the future VmBackend seat.
   THE ENGINE AXIS AS IT IS (build.zig:10-14): the renderer backend is a BUILD switch, not a runtime
        one — `use_cef` → renderer/cef.zig + cef_renderer.cc → kbrowser-cef-renderer; `use_wpe` →
        kbrowser-wpe-renderer; default → kbrowser-webkitgtk-renderer. zig-out ships webkitgtk + text
        ONLY (measured). CEF is a plan doc (CEF-ZERO-COPY-PLAN.md) plus build wiring, so a runtime
        "Chromium | WebKit" bar would have one side that does not exist yet, and shipping both on
        the 259-binary rootfs means CEF's whole closure in the image.
   RECOMMENDATION (not a ruling): (a) keep two backends — it is a portability/fallback axis and it
        costs nothing as a build flag; (b) do NOT put an engine switch above the searchbar — the
        searchbar is the landing's reason to exist (type → Return) and "which engine am I on?"
        would become the first thing at every landing; (c) the trigger that is worth something is
        the FAILURE: a page that will not load in CEF offers "reload in WebKit" at that moment, one
        press, and the engine becomes a setting in the layer where Settings-class things live;
        (d) if the bottom bar is freed, it should become a real settings row (engine + a few house
        settings), not a one-control engine bar — a row that holds one rare switch is a row that
        should not be on the landing at all (empty rows are skipped, never a no-man's-land).
   ANSWERED 2026-12-02 (Barticus, same night): the mode bar RETIRES WHOLE — isolation is decided at
        add time and carried as a glow on the usersHome pills ("we auto brig them ... a glow around
        the pills"), see the ISOLATION docket. THE PILLS BAR ITSELF STAYS AND BECOMES THE ENGINE BAR
        AT THE VERY BOTTOM ("the pills bar in the browser either goes OR it becomes the
        'chromium/webkit' pillsBar ... 'put it at the very bottom' DONE"). The failure prompt is
        still wanted as well: the bar is the discoverable home, the prompt is where the engine earns
        its keep — and the bar must be honest when one engine is not in the image.
   STILL OWED: (3) with Downloads above History, does History keep the previews row and
        the "History" title, or is the previews row the History row itself (no title)?
        (4) ANSWERED — ONE breathing ball at the bottom centre, solid + unseen glow on completion,
        Enter opens kfiles: docket 93 is rewritten with the rule.
   klink: kidul-browser (Renderer.zig LandingLayout + drawSettingsLabel + modebar), build.zig
        renderer switch, docket #38/#39, pair-chrome docket above.

## DOCKET — ISOLATION IS DECIDED AT ADD TIME (Barticus 2026-12-02, RULED — the pen/brig/plank verdict)
   cue: ksd
   why: "the pen/brigs/plank we decided to 'do that when the app is added' so for our browser & email
        clients 'we auto brig them BUT when a user adds an app' they decide then what isolation level
        it needs & we just put a glow around the pills that are in a pen, brig or plank on the same
        usersHome pillsBar".
        So an isolation level is NOT a per-session control and NOT a row on any landing: it is a
        PROPERTY OF THE SEAT, set once. A level is stored per app registration, not per launch, and
        no landing UI ever offers it.
        OUR OWN CLIENTS ARE AUTO-BRIG: kbrowser and the mail client register at brig — network-facing,
        they eat untrusted bytes, and brig is the calm default that Granny never thinks about (the
        browser landing law §3 already called brig "best native performance + the most secure native
        performance; Granny sees nothing").
        USER-ADDED APPS CHOOSE AT ADD TIME: the add flow asks the level once, in the app's own words
        (cell / brig / plank with the one-line consequence), and that answer is what the seat starts
        with. Changing it later = re-adding or an explicit per-app setting, never a pill pressed in
        the middle of use.
        THE WITNESS IS THE GLOW: on the usersHome pillsBar a pill carries a glow when its app's level
        is cell / brig / plank — the three inks are the landing law's own (cell green #6b9e75, brig
        blue #6a8fc4, plank rust #a8604e), so a level is readable from the home bar with no label and
        nothing opened. NO glow = the unclassified default; the add flow must never leave one.
        THIS IS WHY THE BROWSER'S MODE BAR RETIRES: it was the same choice in a worse place (a
        per-session press on a landing). The browser and mail are brig by registration, so their
        landings carry no isolation row at all, and the browser's freed bottom row becomes the engine
        bar (browser landing law §0).
   klink: KidulWM users_bar.zig (pill paint + the glow), the app registration the usersHome reads,
        the seat launch path in the daemons lane (the level rides the seat, not the key), the browser
        landing law §0/§3, the mail client's registration.
   done:  a fresh usersHome shows our own clients' pills glowing brig; adding an app asks the level
        once, stores it, glows it, and the seat starts in it; no landing anywhere offers an isolation
        pill row.

## DOCKET — SNEAKY DOWNLOAD WATCH (Barticus 2026-12-03, PARKED until production; SecurityBob's lane)
   cue: ksd
   why: "thats why we send them to the brigs !!!! & now that will be so elegantly displayed in a
        single ball telling you hey 'did you do this?'" and, past production, "SecurityBob can do deep
        dives on any sneaky downloads, note the sites & detail & even publish the results for everyone
        to see the dodgy operators".
        Two halves, and only the first one is in this build:
          NOW  — the brigs hold a download nobody asked for, and the ball asks the question at the edge
                 of the screen. No accusations, no list, no report: one dot and a burnt-orange ring.
          LATER — a corpus: which host fired an unsolicited file, what it was, what it tried, published
                 for everyone. That is a PUBLIC-FACING product, so it needs its own north star: name
                 sites, never people, and every entry cites the observation, not a suspicion.
   klink: the isolation docket (brig is where a sneaky download lands), docket 93 (the ball), the
        browser's downloads bridge, and whatever becomes the public watch list's store.
   done:  (LATER ONLY) a published, evidence-backed list of hosts that pushed unsolicited downloads,
        sourced from brigged sessions, with no user data in it.

S1 — SECURITY LANE, read first, queue position is Barticus's call: docket 67 at the bottom of
this list. The logs are a second door. A world-writable log carries the WPA group key in clear;
three logs are o+w so any seat uid can forge the net witness; and the browser runs on the
conductor's uid (990) because the FACE forked it instead of the act seating it — hostile web
content on the compositor's identity. Items 1-4 of its sweep answer with no boot at all.

1. [DONE 2026-09-30] RELOG-VERIFY 68/69
   cue: next
   why: verdicts 68 + 69 fixed four createSceneBuffer creator-drop leaks (media
        slide ARGB32 re-render + overview/home card+chrome); all four DEPLOYED
        and now RE-VERIFIED (verdict 70).
   klink: kidulwm (media-slide, overview, home-slide, chrome) — the face
   done: VERDICT 70 — 4 play/close cycles, anon returned to 222MB each close
         (deltas +16/+28/+36 kB noise), no per-cycle stack. CLOSED.

2. [DONE 2026-09-30] CLOSE PHASE 2 GATE (I4 GPU pool)
   cue: ksd
   why: Phase 2 gate re-verified 2026-09-30 (verdict 71/72): LEAK DEAD (anon
        pinned 227504 kB, zero drift, bounded fds/GEM). CPU ~11% pinned to
        compositing (1080p buffer on 4K scale-2.0 output -> per-frame GL
        composite) + kplayd double-commit/render-at-vsync. Not a leak.
   klink: kidulwm (face), kplayd (zero-copy chain), host i915 — daily driver
   done: verdict 75 — compositing cost ACCEPTED as not-a-leak; efficiency fix
         = mode-select = docket #5 (kadence built + deployed, eyeball pending).
         CLOSED.

3. [DONE 2026-10-01] PIN kplayd renderD VA-decode leak
   cue: kmedia
   why: iHD vaTerminate doesn't close the decode fd after vaExportSurfaceHandle
        + EGL import (verdict 63/67); intermittent, ~1-in-3 closes, exit(1) catches.
   klink: kplayd, systemd respawn, GEM (system RAM on iGPU)
   done: MANAGED-NOT-FIXED (locked session 39, Barticus). Process death IS the
         kill: exit(1) -> systemd respawn into provably-clean STANDBY (0 renderD
         fds, asserted). The iHD vaTerminate fd wart is a driver teardown bug we
         stop depending on — never patch in-place (drm_release reaps GEM the
         compositor holds -> black screen). Documented gpu-pool.md §1-§6.
         Optional future polish: av_hwframe_map / COMPOSED_LAYERS / newer iHD
         (parked, non-blocking).

4. [DONE 2026-10-12] BUILD kushd (Phase 1)
   cue: ksd
   why: retires the four-way supervision split + kvisd-dead-after-reboot; spec is
        usher.md (verdict 67 next#2).
   klink: kidulwm (stops hand-spawning satellites), kvisd, kweather, kcell,
          kbrain, identity/env authority (I1), content-aware mode-select (A: the
          usher owns the content-rate->output-mode decision; kplayd reports rate,
          kidulwm switches mode on cue — see docket #5)
   done: cold reboot in VM -> all daemons up, media plays, zero hands, zero
         systemd units for our daemons.
   state: SLICES 5-10 DONE (2026-10-01). kushd proven: kpen seat (5), full bill
          (6), seat grade + root caps (7-8), seeds (9), real seating chart (10).
          Mechanism complete — four classes + uid axis + fail-closed, the whole
          body in one bill. SLICE 11 IN PROGRESS (2026-10-02): full roster now
          deployed to ksd-reset. Cued-tentacle cycle PROVEN with real binaries
          (kweather/kbrain: ABSENT->cue->ACTIVE->exit->ABSENT + re-cue). Body/
          service respawn PROVEN under root kushd (kvaultd SIGTERM->respawn 1s;
          ksound crash-loop -> backoff 1s..30s cap; CapBnd 000001fffffcffff
          verified live = SYS_MODULE/SYS_RAWIO dropped). Bill corrected: stale
          `kvisd body` line dropped (kvisd->kplayd, verdict 38; player is cued).
          CUTOVER PROVEN: knetd flipped off systemd -> kushd (service/body),
          verified stable + CapBnd + network OK, then reverted (manual kushd is
          ephemeral). SLICE 12 DONE (2026-10-02): kushd = PID-1 proven in a
          disposable COW clone (ksd-boot) — boots as init (network gone = zero
          systemd), no panic, VM stable. Serial console DEAD (8250 driver is a
          module = the udev gap; no devtmpfs node, no console=ttyS0).
          FULL FLOOR DONE (commit c976d02): early mounts + shutdown signals +
          power verbs PROVEN (SIGTERM=poweroff, SIGINT=reboot on the ksd-boot
          clone; signal map in the kidul-system-daemons skill).
          MEDIA-PLAYS RUNG (2026-10-05): two session-mint bugs found + fixed
          (commit 686c39d in kushd repo): mintSession never set WAYLAND_DISPLAY
          (cued children born blind — kplayd shell never spawned, kmedia died
          WaylandConnectFailed) and pipewire-pulse never cued (no pulse socket ->
          no audio clock). Deployed to ksd-boot, full tree now seats clean, screen
          live, kplayd maps its surface + commits (kplay=2->4). THEN the software-
          present fallback was BUILT (kmedia 12dada1 + 7bc14de): on a no-virgl VM
          Mesa llvmpipe makes Gl.init() return non-NULL -> old code flipped
          zero_copy_ok -> dead VAAPI decode -> black frames + poll-loop wedge.
          Fix = EglShell rejects softpipe/llvmpipe/swrast via glGetString(GL_RENDERER)
          -> gl==null -> presentSoftware() blits decoded BGRA into the shm
          double-buffer (letterbox, nearest-neighbour). pos_us advances, FRAMETRACE
          kplay climbs. RUNG COMPLETE: media plays on a no-GPU VM, zero systemd.
          Seat grade second arm: the brig (docket #13).
          BRIG SEAM PROVEN (2026-10-06, VERDICT 107): kmodd loads virtio_gpu +
          virtio_dma_buf in-guest; the dma-buf handoff works via qemu -display
          dbus p2p (RegisterListener -> Scanout raw X8R8G8B8 -> brig-shim ->
          brig-present wl_shm -> kidulwm slide, RED on the face, no GTK/VNC).
          Design FROZEN (micro-brig.md §20-21): the brig is a SLIDE PRODUCER — 1:1
          at the slide's logical size, no desktop, host hardware cursor
          (CursorDefine -> kidulwm), no letterbox.
          1:1 SLIDE PROVEN (VERDICT 108, 2026-10-06): drm-fill sets a custom
          virtio-gpu mode (1673x1064) via SETCRTC -> FULL RED SLIDE, no bars, no
          misalignment. USER: "full red slide".
          UNDER/OVER FROZEN (§21): deck slide + fullscreen share ONE shape, 16:9
          (1920x1080 = both outputs). Peeks are HOST chrome (notifications), not
          guest content -> they float as glass OVERLAYS above the full slide, not
          columns that shrink it to 1673x1064 (the split 0.06/0.88/0.06 -> focus
          88% of 1920 = 1673). Guest renders 16:9 forever; fullscreen = show/hide
          chrome. "the wayland remote desktop we only dreamed of at the start."
          UNDER/OVER DONE + DEPLOYED (VERDICT 109, 2026-10-06): style.zig split
          focus 0.88->1.0 + gap 8->0 (full 16:9 1920x1080 == fullscreen); peek
          glass already lives in overlay_tree; guest drm-fill + brig-present ->
          1920x1080; initramfs rebuilt. Commit b4ae652, nested-smoke passed,
          mv-over swap deployed (kidulwm.bak-b4ae652 kept). RELOG DONE
          (2026-10-12): VERDICT 115 — post-relog E2E PASSED. drive14.py guest
          rendered 1920x1080 RED, brig-present letterboxed 1920x1080 into
          1920x1080 at +0+0 = FULL 16:9 1:1. USER: "full red screen". Peek law
          verified per-output (verdict 114: removed on the content-slide
          output, shown on the empty one). Docket #4 relog thread CLOSED.
          CONSOLIDATED COLD-REBOOT E2E (VERDICT 117, 2026-10-12): done-line
          re-proven as ONE clean boot on ksd-boot with TODAY's binaries (kboot
          5368c4a + kmodd 5368c4a + kushd 686c39d, ReleaseSafe, sha256-matched
          into the overlay). kboot PID-1 -> kmodd(tv) -> knetd+getty+kushd ->
          seatd+kidulwm+ksound; /run/systemd ABSENT; DHCP 192.168.122.88;
          face renders (clock+wifi+KSD logo); cued tentacles seat on cue
          (kplayd/pipewire/wireplumber/pipewire-pulse). MEDIA PIPELINE PLAYS:
          open test-media.mp4 -> ok, pos_us 2s->5s real-time (audio clock).
          LADDER DONE. MEDIA-LANE FLAG (NOT kushd): the video SURFACE does not
          map to the face (get_windows=[]) — audio plays, pixels don't reach
          the deck; kplayd software-present on the STALE Sep-19 face. Route to
          media lane (kplayd present-path / kscope seam), separate item.

5. [PARKED — Kogan=hardware ceiling; folds into #21] JUDDER (screen-stats C1 -> C3 mode-select)
   cue: ksd
   why: Kogan 4K panel is DOTCLOCK-CAPPED at 300MHz (EDID "max dotclock 300"),
        so 4K runs 24/25/30Hz ONLY — 4K@60 needs ~594MHz, impossible. 30Hz is
        a hardware ceiling, not a bug. 30/24 = 1.25 = wandering 1-2 judder.
        Verdict 67 #4, confirmed verdict 72 (scanout won't engage on a 1080p
        buffer vs 4K scale-2.0 either). Full rationale: kmedia/docs/design/silk.md.
   klink: kidulwm (screen-stats, output-mode switch verb), kmedia (24p rate
          report), kushd (the COORDINATOR — content rate -> mode decision)
   done: kushd routes kplayd's content-rate report into a kidulwm mode switch;
         24fps film plays at a 24/48/120Hz native mode without judder. NOT a
         kplayd/kidulwm standalone build — it's a usher task (Barticus).
   state: kadence VERB BUILT + DEPLOYED (2026-09-30). It is the C3 conductor
          primitive: `kadence <out> <w> <h> <mhz> [scale]` (refresh in mHz).
          VERDICT 76 — MODE-SELECT DEAD on the Kogan: 1080p@60 not better
          (1080p is NON-native, TV rescales -> same wall as 1440p@48), 1080p@24
          WORST (below panel V-range 40-62Hz), back-to-4K BLACK-SCREENED
          (setCustomMode emitted a non-native 4K timing — FIXED, kadence now
          prefers EDID modes). No clean cadence on this panel: 48Hz needs
          non-native res, 120Hz exceeds the dotclock cap, 24Hz out of V-range.
          Judder = hardware ceiling. C3 stays valid for eDP-1 (144Hz native 6:6)
          + future battery-TV panel; on THIS Kogan the silk lever is the present
          path = docket #12, not mode-select.
          REDIRECT 2026-10-14 (bobdotrix, "follow your lead" gsi): #12
          (commit-rate) is DONE. The silk lever is now the DISPLAY-SYNC
          PRESENT PATH = docket #21 (build spec kmedia/docs/design/
          display-sync.md). On eDP-1 144Hz, 24fps is already native 6:6 —
          no mode switch needed to prove the present path. C3 mode-select
          for 30/60fps content folds into #21's klink. PARKED here,
          tracked under #21.

6. [DONE 2026-10-14] KSCRIPTS (journalctl wrappers)
   cue: ksd
   why: first card of the log-lifecycle work (§2.5) — dev-time helpers against the
        live journal (HANDOFF next#3).
   klink: journald/drain, analysis cadence (usher/bobDotrix)
   done: what-changed / what-crashed / who-ooms / drain-tails named wrappers work.

7. [DONE 2026-10-14 — formally deferred] sd-bus notify-bridge -> kushd routing
   cue: ksd
   why: the one live systemd remnant; contradicts I2 (one usher) + I7 (systemd
        gone). Verdict 127 sharpened: the bridge is a RECEIVER (implements
        org.freedesktop.Notifications on the session bus, forwards Notify ->
        kidulwm-control notification_test -> NotificationStore). The literal
        "sd-bus" seam is the dead Zig scaffold (src/notify-bridge/main.zig
        @cIncludes systemd/sd-bus.h, not built); the live path is Python
        dbus-python. Fix is gated on kushd live (built 686c39d but NOT running).
   klink: kidulwm notify path (NotificationStore/home slide), kushd (lifecycle
          owner), systemd seam (the user unit file)
   done: SEAM FORMALLY DEFERRED (verdict 127). Un-block = kushd live as PID-1;
         then kushd cues the bridge (I1 env from the usher — no hardcoded
         uid 1000 / wayland-1). Do NOT finish the Zig scaffold on libsystemd.

8. BOOT STATE — remember last, TV-first (Barticus 2026-09-30)
   cue: ksd
   why: KSD is a TV. Boot should remember the last known state (TV/PC) and boot
        to it — for Granny that is ALWAYS TV (she may never touch the PC side);
        for the PC user it never silently defaults to TV. One switch, remembered,
        toggleable in settings to override to a fixed TV or PC.
        CLARIFICATION (Barticus 2026-10-19, LOCKED): NOT static-boot-to-TV. Boot-
        to-TV is a STANDARD SETTING we turn ON for our own TVs — flexible, never
        a hardcoded boot behaviour. The boot TARGET is a configurable autostart
        entry (TV / PC / remember-last / ANY app), so a hotel can autostart into
        ITS OWN menu and Granny lands on her channel with zero code cut. Static
        boot-to-TV = a gremlin we'd burn a GREAT RESET killing; the setting,
        not the behaviour, is the law.
   klink: kidulwm boot path (KIDULWM_BOOT_MEDIA gate, server.zig ~3800), kushd
          (A5 boot ladder), settings surface, autostart/boot-target config,
          docs/law/boot-state.md (the law, LOCKED 2026-10-19)
   state: SETTING SLICE DONE (2026-10-19, bobdotrix): boot.toml + boot_config.zig
          (target = pc|tv|remember-last|<app-id>) + `kidulwm-control set-boot-target`.
          `tv` wired to the in-process media ladder; env KIDULWM_BOOT_MEDIA=1 kept
          as a DEPRECATED shim until the TV golden ships its boot.toml. Build+
          test green, setter smoke-tested. remember-last resolver + last-primary
          record + kushd seating = post-#24 (MEGA ROACH C1-C3) far side; the
          settings UI surface rides the same cut.
   done: cold boot -> last-known state restored; settings exposes a boot-target
         entry (TV / PC / remember-last / any autostart app — a hotel menu is
         just another target); Granny's box boots straight into her last channel.

9. BOOT AUTO-PLAY last channel (not just focus)
   cue: kmedia
   why: boot lands focus on the last-watched channel (media.zig loadTvChannels +
        watch.state) but does NOT play it — "channel plays straight away" needs
        the extra enter/play step on TV boot.
   klink: kmedia Player, kidulwm media slide boot-open path, watch.state
   done: on TV boot the last-watched channel plays with zero input (remote arrow
         then just moves channels).

10. DEMOTE launcher — privileged index-0 -> plain fallback slide
    cue: ksd
    why: verdict 64 made the home slide "the ONLY far-left index-0 resident". On a
         TV the boot target is the channel, not the launcher; the launcher should
         be just another slide in the fallback set, not a resident.
    klink: kidulwm deck (homeSlideFocusOrSpawn, addCompositorSlide(.home, 0)),
           kushd A5 key-boot path
    done: home slide is a plain fallback slide (no privileged index-0 residency);
          key-boot still lands on it, TV-boot does not reserve it.

11. STRIP ghostty special-casing from the face
    cue: ksd
    why: window.zig special-cases ghostty by app_id (nickname, 90/s commit-storm
         mitigation, ft_commit_ghostty telemetry) — a thick tentacle leaking into
         the face, violating §2.1. On a TV ghostty is a fallback, not the go-to.
    klink: kidulwm window.zig, render loop, §2.1 tier model
    done: ghostty treated as a plain client (no app_id special-casing in the face);
          the commit-storm fix generalises to any redrawing client or moves out.

12. kplayd commit-rate — double-commit + render-at-vsync
    cue: kmedia
    why: verdict 72 pinned ~62/s commits against a 24fps source: presentDmabuf
         eglSwapBuffers + a second wl_surface_commit at kplayd_shell.zig:346
         (double-commit), and tick() renders at the compositor's 30Hz vsync
         instead of the video fps. Half the ~11% CPU; independent of mode-select.
    klink: kplayd render loop, present path (silk.md zero-copy tiers), kidulwm
           scanout — present-path overhead above docket #5's mode-select
    done: verdict 77 — double-commit REMOVED (single commit, ~30/s at vsync,
          within the 24-30/s target). verdict 79 — CPU re-measure (relog done):
          kplayd ~5.0% + kidulwm ~6.5% = ~11.5%, IDENTICAL to baseline. The
          double-commit was CPU-NEUTRAL (a wl_surface_commit is a cheap
          round-trip; the real cost is render-at-vsync re-blit ~6x/s extra +
          scale-2.0 compositing). Commit-rate cleanup DONE; the CPU lever is
          silk.md §7 (DRM atomic queue), gated behind kushd — tracked there.

13. LOCAL-AI DOWNLOAD AUDIT (known-bad triage, not zero-day)
    cue: ksd
    why: residual risk after browser/email sit in the restricted class: a
         downloaded file, once opened OUTSIDE the pen, runs with user privilege.
         AI audit = run the STANDARD industry known-bad suite (signature +
         reputation + sandbox triage — what the big sec firms do) against
         downloads LOCALLY. Explicitly NOT zero-day hunting. First paying job
         for the go-local brain (H200 idle cycles), not a cash-scheme chatbot.
    klink: kbrain (local AI), kmedia downloads path, kvault (quarantine zone),
           kushd (seats the viewer class on first-open)
    done: a download is triaged by the local brain against the standard
          known-bad suite before first-open; verdict lands in the digest. No
          charge. The walls (inert download, pened first-open, keye'd
          full-trust) stay the PRIMARY defense; this is the backstop net.

14. BOOT ENCRYPTION — accommodate LUKS + youbikey (Barticus 2026-10-01)
    cue: ksd
    why: the dev machine is LUKS-encrypted, so any boot-to-open must default to
         "wait for luks". The TVs won't need whole-disk encryption (immutable
         golden image + the seat-grade design already removes the need). Optional
         path: use LUKS as the youbikey-type encryption for a home folder, not
         the whole disk. Flag for the root-usher test phase so the usher isn't
         painted into a no-luks corner.
    klink: boot ladder (kushd A5), kvault (youbikey), storage/fabric — per-user
           remote decrypt keyed by the uid axis (seat-grade slice 9)
    done: cold boot on a LUKS machine waits for the passphrase; on a TV it boots
          to a clean golden image with zero luks prompt; the uid axis (which
          remote/keye) is the handle that selects what decrypts.

15. PICTURE MODES (gamma -> movie / sports)
    cue: kmedia
    why: gamma control landed (verdict 80) as the substrate for night-light;
         Barticus: movie + sports are the next consumers — a "picture mode"
         layer (gamma temp + contrast) over the gamma LUT, switched per content.
    klink: kidulwm gamma control, kmedia (content type), noctalia nightlight
    done: movie mode (warm, accurate gamma) + sports mode (bright, punchy)
          switchable from the media card, applied via the gamma LUT.

16. LICENSE SWEEP — Apache-2.0 -> GPLv3 / AGPLv3
    cue: ksd
    why: 10 repos carry an untracked Apache-2.0 LICENSE (permissive = anyone
         can close it), contradicting the GPL law. Resolved 2026-10-02:
         appliance code GPLv3, network/server code AGPLv3 (knetd, krouter,
         Brain), trademark for brand/coin. Full rationale + the recovery/mesh/
         hardware notes: docs/design/recovery-and-kweb.md.
    klink: every repo, the licensing law, the coin (trademark)
    done: GPLv3 (or AGPLv3 for knetd/Brain) LICENSE + SPDX headers in every
          repo; no Apache-2.0 remains; Barticus confirms the split.

17. USER INSTRUCTIONS — the "feel local" manual (Barticus 2026-10-04)
    cue: ksd
    why: the cells + usher + knetwork are not a VM GUI (no SPICE, no virt-manager);
         every interaction must feel LOCAL, and the user never learns virt-manager's
         "remote" mental model. Our setup needs its own user instructions — how a
         human actually uses kboot, kushd, the cells, the knetwork — written in the
         house voice, not upstream docs. Not now, but authored alongside the build
         so nothing ships unexplained. Two audiences: (1) the "feel local" manual
         for the user (Granny's TV path needs no manual at all), and (2) the public
         "kidulKode" explainer — the docs people should have access to, so outsiders
         can actually play with it. Same tree, two reads. We keep everything
         anyway, so nothing is lost; the task is only how we EXPLAIN it, made clear
         as we go.
    klink: kboot, kushd, kcell, knetd/knetwork, the face (kidulwm) — every
           user-facing surface
    done: a single "how you use it" manual exists for kboot drop-backs, cell
          launch, knetwork selection — in B&B voice, local-first, no upstream
          jargon; Granny can follow the TV path without reading a manual at all.

18. [UN-PARKED 2026-10-28] STRIP ghostty DOWN — the thin VT terminal (the "smooth operator")
    cue: next
    why: ghostty eats the CPU on the face (Barticus, watching live htop via the
         new mouth, 2026-10-05). TWO causes, one symptom: (1) on the no-GPU
         ksd-boot VM it falls back to llvmpipe software GL — that number is a LIE
         for the real i915 TV; (2) the standing cost is GTK4 + libadwaita + a
         general-purpose VT emulator (~330MB resident, ~8-14 commits/s idle).
         Already a parked card in HANDOFF-diary-2026-09: "fork ghostty, keep only
         the Zig VT/GPU-cell core, target <100MB". NOT a config trim — the trunk
         is GTK4 + feature-parity VT, not leaves.
         2026-10-28 sharpened (Barticus): the FLICKER over both screens is the
         live complaint — GTK4 + the OpenGL per-frame presents under our
         compositor. Direction: fork ghostty (MIT, ~367K zig), keep the VT/font/
         termio/input core, strip GTK4+libadwaita+GL+X11, render SOFTWARE (cairo
         first, pixman+freetype atlas as escalation), present wl_shm, CFC chrome
         from KSD tokens, never a ghostty.conf, target <100MB. Spec PROPOSED at
         docs/law/terminal.md — awaiting lock.
    klink: kidulwm face (window.zig special-casing, docket #11), §2.1 tier model
           (thick tentacle), the one-terminal concept (Card 1.5)
    done: a thin Zig VT terminal (VT parser + grid + pixman/GL cell renderer,
          <100MB, no GTK) replaces ghostty as the one terminal concept; measured
          on REAL i915 hardware (not the llvmpipe VM) to prove the win.
    state: ACTIVE 2026-10-28 — un-parked on Barticus's go ("the last annoying
           thing"). Spec proposed; build starts on lock.
           RENAMED khostty -> ktty 2026-10-29 (Barticus): drop the ghostty echo.
           ktty is ours. app_id com.kidulwm.ktty, binary /usr/local/bin/ktty,
           keybind Mod4+y. No name clash (kitty=Kovid's, kty=K8s dashboard,
           KiTTY=Windows PuTTY fork).
           M2a+b DONE 2026-10-29 (commit 3b111cb): kidul apprt + cairo renderer
           backend land — `zig build -Dapp-runtime=kidul -Drenderer=cairo` emits
           zig-out/bin/ghostty (wayland/cairo/xkbcommon linked, app_id
           com.kidulwm.khostty), clears to #0a0a0b via cairo, commits, runs until
           Escape; `-Demit-lib-vt` still green. Runtime verified live (vision
           read the near-black surface).
           M2c DONE (820809b): Cairo.zig is a REAL CPU renderer — bg fill,
           per-cell bg rects, glyph blits tinted by cell colour, over wl_shm.
           kidul App spawns a real core Surface (terminal+renderer+thread) and
           drives dispatch+tick.
           M2d sizing DONE (3b62755): resizes to the compositor slide (no more
           hardcoded 1280x800), 17pt default.
           M2d INPUT DONE (b999be2): keyboard -> termio LIVE. kidul/Key.zig
           translates xkbcommon -> input.KeyEvent; Window forwards key + focus
           via callbacks; Surface keyCallback/focusCallback -> core encoder ->
           PTY. LIVE-VERIFIED 2026-10-29 by Barticus: typing works, fish talks
           back, lsblk + nano render perfectly.
           M2e CORE DONE (980e310, 2026-10-29) — "the terminal is home":
           (1) type-FLICKER killed — tear-free present: renderer draws a BACK
           buffer, apprt snapshots to a PRESENT buffer and commits only that,
           paced by wl_surface.frame, mutex-guarded against the draw (Cairo
           swap_mutex). (2) key auto-REPEAT (30/s, 500ms) + server-repeat dedup.
           (3) ctrl utf8 (ctrl+o = 'o'+ctrl, not 0x0f). (4) cursor FADE
           (heartbeat: out 1.2s / rest 1s / in 1.2s, floor 0.15). (5) house
           defaults: 20pt, bg #141414 @96%, fg #c8c8c8, padding x14/y20.
           Cursor BORDER fixed (fa29e3e): block cursor is a chamfered-octagon
           OUTLINE (char visible), the .off carve now erases (was src_over
           no-op -> solid), and the 45-degree chamfer is uniform t thick (was
           t/sqrt(2), corners looked missing).
           Cursor CHAMFER DROPPED (e05c51d, 2026-10-29): corners still read
           thin/missing on the face even after the uniform-thickness fix, so
           the chamfered octagon is gone — cursor_rect is now a PLAIN block
           OUTLINE (rectangle border of cursor_thickness, char visible).
           Fade slowed (same commit): FADE_IN 1200->2000ms, FADE_REST
           1000->1600ms (holds the dim beat longer, breathes back in slower).
           SCROLL SIGN FIXED (bc07c39, 2026-10-29): wheel was INVERTED on the
           face. axis_discrete POSITIVE = wheel toward user (down) on this
           hardware (kfiles' proven sign), but core wants positive yoff = up,
           so raw passthrough read backwards. Negate in pointerAxisDiscrete.
           Barticus confirmed live.
           KNOWN / NEXT (M2f): SCROLL INPUT WIRED (b65d894, 2026-10-29) —
           wl_pointer -> core scrollCallback LIVE. kidul apprt now binds
           wl_pointer (was keyboard-only), accumulates axis/axis_discrete per
           wl_pointer.frame, prefers discrete for wheel devices, forwards one
           scrollCallback per gesture. OPEN: wheel direction UNVERIFIED (kfiles
           vs kidul-browser disagree on axis_discrete sign — flip one sign in
           Window.zig pointerFrame if it feels inverted). THEN the fade-away
           border SCROLLBAR (right edge, dot-peek, visible only near cursor or
           while auto-scrolling; reuse house drawSlider), horizontal scroll
           speed matching vertical. Then CFC chrome + KSD tokens + buffer
           margins + two-line fish prompt, then <100MB resident measured on
           REAL i915 TV.

19. KSCOPE — the telescope (thin client over the LAN)
    cue: ksd
    why: Barticus's original dream of "wayland thin clients on the LAN", now
         possible after every prerequisite fell into place (cells, krypto/kpax,
         knetd/krouter, kushd hierarchy). Server kushd runs the game in a brig;
         TV kushd presents it. Server BUILDS, TV PRESENTS. Same seam doubles as
         Wayland remote-desktop. Law frozen: docs/law/kscope.md (LOCKED
         2026-10-05, commit 21d4d43). LOSSless-first (locked "100%"), and the
         signature = video-as-clock (the media player's closed-loop timing, one
         level up). This is the ONE place Barticus is open to going BEYOND what
         is available, not tuning it.
    klink: kcell (the AV bridge IS the seam, locally proven), kmedia/kplayd
           (the clock discipline), knetd/krouter (rendezvous + owned link),
           krypto (machine attestation), kushd (two-machine rendezvous), kidulwm
           (plane/scanout present path)
    done: a server-side brig's game surface pushes a LOSSLESS damage-rect stream
          to a TV that paints it on vblank cue, zero decode on the TV, over a
          krypto-attested knetd-routed direct link, with input riding back down.
          Proved in a VM pair first (no hardware needed — the transport is a
          socket; the seam is the code).
    state: LAW FROZEN only. Mechanism not built. The local kcell AV bridge is the
           proven predecessor. No wire transport, no rendezvous protocol, no
           lossless damage-rect stream yet. Proving order: (1) two-machine
           rendezvous (kushd-to-kushd over a krypto-attested channel), (2) the
           lossless damage-rect present path (reuse silk.md §7 + the kcell AV
           bridge export), (3) input back down, (4) audio as a class (TV's ksound
           stays the sole governor).

20. SYSADMIN PARITY AUDIT — what systemd offered that a troubleshooter needs (NOT NOW, later)
    cue: ksd
    why: Barticus (2026-10-06): before we forget, enumerate what systemd actually
         PROVIDED (journald, udev, tmpfiles, sysctl, coredumps, rescue shell,
         timers, socket activation, cgroups, network/time config, dbus) and
         confirm the KSD stack has an equivalent for EACH — because the
         troubleshooter is going to be US (bobdotrix) when the user hits the BIG
         RED/GREEN button and needs help: "where will you need to look, and what
         do you want to be there." Also: the ENTIRE kidulBoot procedure BEFORE
         the usher handoff is not yet fully mapped — the mountEarly catch (kboot
         fopen before mountEarly) reminded us we don't know it all yet. Back of
         mind, not now.
    klink: kboot (the full boot ladder), kushd, logdrain (the mouth — the #1
           troubleshooter tool), knetd, verified-boot, power-states — every
           recovery/debug lane
    done: a written map of the full kidulBoot ladder (firmware -> kboot ->
          foundation -> usher handoff) + a sysadmin toolset ledger (log, rescue,
          dump, state) naming the KSD equivalent for each systemd facility — no
          blind spot when the red button is hit.

21. DISPLAY-SYNC PRESENT PATH — video is its own timing source (silk §7)
    cue: kmedia
    why: Barticus (2026-10-13): video must present keyed to its OWN PTS on the
         vblank grid, never gated on the audio DAC clock. Today the master clock
         IS the DAC position (Player.zig masterClockUs); every frame is held
         until "audio catches up" — the per-frame cross-clock jitter source and
         the "sound needs to catch up" artifact. Zero-copy is the copy path, not
         the clock; packets never set the pace (bursty decode) — the frame's PTS
         sets WHICH vblank, the vblank sets WHEN. Law frozen in silk.md §7
         (LOCKED 2026-10-13).
    klink: kplayd present path (silk §7 scanout-tier "submit early"), kidulwm
           DRM atomic queue / vblank, kadence mode-select (integer multiple =
           the two grids coincide by construction), ksound (audio stays
           DAC-perfect, NEVER gates video)
    done: on eDP-1 (laptop, 144Hz native): 24fps presents 6:6, 30fps 2:2 (60Hz),
          60fps 1:1 — each frame flips on its own PTS against the vblank grid
          with zero audio involvement in the timing decision; the "sound needs
          to catch up" artifact is gone. One slow A/V drift term, never
          per-frame. Gated behind kushd owning the content-rate -> mode decision
          (C3) — first proof is the laptop, not the Kogan (dotclock-capped,
          docket #5).
    state: M1 (kplayd clock decouple) IMPLEMENTED + PROVEN HEADLESS 2026-10-14
           (bobdotrix). videoClockUs() is now the present-decision clock —
           video's own PTS advanced at wall rate; sound never gates a frame.
           One-time origin snap locks phase to the first graph-paced audio
           anchor + slow drift term (10%/250ms, ±1ms cap). Proven headless:
           displaysync red/green (audio clock frozen -> 78 presents/3s);
           clockprobe clock-alignment vc-mc p50=-11ms, bounded ±32ms. Commits
           6efc7a9 + d06517e. NEXT: laptop eDP-1 144Hz eyeball (fresh 24fps =
           6:6), then #24 MEGA ROACH, then M2 DRM atomic.
           VERDICT 2026-10-14 (Barticus, playback eyeball): "very very close,
           keep playback AS IS until a perfect copy on the perfect screen" —
           remaining imperfection suspected SOURCE-FILE quality (sharing-site
           rips), not our timing. Playback timings FROZEN; no further timing
           tuning until a reference-grade source. Good job on the timings.
           DRIFT BUG FOUND 2026-10-19 (bobdotrix, driftprobe 90s @ 30Hz on
           Raya, KMEDIA_TIMING=1): the M1 slow-drift term has a latent
           UNBOUNDED-RAMP bug. correctVideoDrift (Player.zig ~2241) measures
           `drift = masterClockUs() - raw` where raw = video clock WITHOUT the
           already-banked offset; it integrates THAT, so it over-corrects
           against the wrong reference and the real A/V offset runs away
           monotonically. Telemetry: off (mc-vc) held ~±3ms for the first ~30s
           (why the 10s clockprobe called it healthy), then marched to -57ms by
           t=90s while the banked drift_offset ramped 0->60ms. Zero AUGAP, zero
           AUPTS, zero ANCHOR — a clean ramp, NOT stacked one-offs (the "couple
           of one-offs adding up" hypothesis is RULED OUT). Fix is a one-liner:
           measure against the CORRECTED clock, `drift = masterClockUs() -
           (raw + video_drift_offset_us)`, so the loop converges off->0 instead
           of winding up. NOT applied — clock is magic/off-limits, needs
           Barticus sign-off before touching Player.zig. Harness committed:
           test_driftprobe.zig + build.zig "driftprobe" step (90s @ 30Hz, full
           Timing telemetry -> /tmp/kmedia-timing.log).
           FIX APPLIED + PROVEN 2026-10-19 (bobdotrix, Barticus "gsi"): changed
           correctVideoDrift to measure against the corrected clock
           `drift = masterClockUs() - (raw + video_drift_offset_us)`. Re-ran the
           90s driftprobe: off (mc-vc) now bounded -4.4..+6.4ms, mean -0.01ms
           (was marching to -57ms); banked drift_offset bounded ±4.7ms (was
           ramping to +60ms). Ramp dead. Regression clean: displaysync GREEN
           (75 presents/3s), clockprobe "clocks locked" (vc-mc p50=3.8ms).
           Commit pending next kmedia laundry.
           DEPLOYED LIVE 2026-10-19 09:15 (bobdotrix): /usr/local/bin/kplayd
           sha fbf7b926 (ReleaseSafe, rebuilt 09:14 from fixed source),
           restarted clean (pid fresh, 27MB RSS, 4 fds / 0 renderD). Root cause
           of Barticus's "still out of sync from the start" movie was a STALE
           binary — deployed kplayd was 2026-10-14, predating the fix; he was
           watching Oct-14 code. Lifecycle verified single-slot (see note).

22. MEDIA SLIDE IS "JUST A SLIDE" — kill the self-drawn card frame
    cue: kmedia (also gr — this is the media-is-a-slide law's last holdout)
    why: Barticus (2026-10-13, while eye-testing verdict 122): the media player
         "still shows a border around the edges, not a full slide" — the bipolar
         remnant that kicked off the GREAT RESET. Root cause (mapped this
         session): media.zig renderCard's as_slide path DRAWS ITS OWN FRAME and
         never consults focusedSlideIsFullBleed(). Concrete:
          1. renderCard (media.zig:1589) clips everything to mediaSlidePath with
             corner_depth=16.0 rounded corners and paints transparent OUTSIDE the
             path — so a full-bleed slide shows rounded transparent corners.
          2. renderCard (media.zig:2120-2128) strokes a 1px border ring at the
             buffer edge, unconditionally, when as_slide. This is the "border
             around the edges."
          3. mediaSlideRefresh (server.zig:2095) renders the card at
             deck.targetForSlide(idx) — full-bleed ONLY when focus==1.0 && gap==0
             (under/over default split). Under a split the card is inset. It does
             NOT pass any full-bleed signal into the widget.
         By contrast window.zig updateChrome DOES gate on full-bleed; the media
         card is carved out of that path (chrome.md "what stays") and thus keeps
         drawing its own frame forever. This is the last thing that "thinks it
         runs the place."
         NOTE (resolved 2026-10-13): the "two gap values" below are NOT the cause
         of the border. layout.gap=0 (live deck inset) and Style.gap=8 (dead
         field, no renderer reads it — only the config parser writes theme.gap at
         server.zig:4425) are tracked separately in docket 23.
         IMPLEMENTED 2026-10-13 (build + test green): renderCard gains a
         full_bleed param; frame = as_slide && !full_bleed. Full-bleed skips the
         rounded corner clip + transparent-outside paint + the 1px ring. The
         full_bleed signal is computed in mediaSlideRefresh from the media
         slide's OWN target rect (>= deck w/h), threaded through
         media_slide.renderToBuffer. chrome.md amended: media slide self-frame
         obeys the full-bleed test, no carve-out.
         RELATED FINDING (the real ghost): the "border" was alpha-0 rounded
         corners REVEALING the wallpaper + background-color layers beneath the
         card. The browser uses the SAME rounded-clip + transparent-outside
         pattern — any surface doing that shows the layer under it at the
         corners. Not a single ghost layer, a porous-corner pattern. Also the
         card mat is painted at 0.91 alpha (black-glass-halo, intentional
         translucency) — if a full-card wash of wallpaper is part of the ghost,
         that 0.91 is the lever, but it is DESIGN, not a bug. Do not touch
         without Barticus.
    klink: media.zig renderCard (the self-frame), server.zig mediaSlideRefresh
           (the geometry source), core/slidedeck.zig focusedSlideIsFullBleed (the
           law's gate), chrome.md + media-is-a-slide.md (the laws it violates)
    done: opening the media card as the only slide renders edge-to-edge with
          zero border ring and square (or clipped-to-screen) corners — the same
          full-bleed the window path already respects — and under a split it
          renders the stock frame like every other inset slide. Verified on host
          (i915) and ksd-reset (pixman).

23. DELETE DEAD Style.gap (peek-era remnant)
    cue: ksd
    why: Barticus (2026-10-13) suspected a bipolar gap instruction. Traced this
         session: Style.gap=8 (style.zig:8) has ZERO readers — the config parser
         writes self.theme.gap at server.zig:4425 but no renderer consumes it.
         It is the peek-era leftover from before the layout namespace took the
         job in verdict 108. layout.gap=0 (style.zig:212) is the LIVE deck inset
         (seeds State.gap -> deck.sync -> targetForSlide inset). Ghostty may
         carry the same class of remnant (it predates the reset and has its own
         GTK layer), but ghostty is being forked imminently so NO ghostty work
         now — the boot-order/getty suspicion is logged, not acted on.
    klink: style.zig (the dead field + its header comment), server.zig:4425
           (the redundant theme.gap write in the config parser)
    done: Style.gap removed OR the 4425 write dropped, build + test clean, and
          the Style header comment no longer claims gap as chrome truth.

24. MEGA ROACH — side-step ownership: kmedia is a USER app, not a WM organ (slide-process.md)
    cue: next (also kmedia, gr — this is the mother roach)
    why: Barticus (2026-10-13, "mother roach ... squash it before it breeds").
         The media player is the ONE app that is not a separate process. It is a
         compositor-owned scene tree, and its entire CONTENT (model + state) is
         compiled INTO the WM:
           kidulwm/src/ui/media.zig  scanCategory() = `find -L "*.mkv"` at boot
                                     (prewarmThread); g_music/g_movies/g_tv
                                     library globals; ArtPipeline; watch-state.
         And a SECOND, parallel copy of the model sits RETIRED in kmedia
         (Scanner.zig + Library + WatchState + Wall + Expansion) in a standalone
         App.zig still carrying an embedded Player (Player.init/Player.open).
         Two copies of the model, no owner; the live one is in the WRONG process
         (the conductor doing the app's job — theatre.md forbids it). This is
         WHY the player "doesn't act like a slide" and "has a weird hold over
         other apps": it is not an app being placed, it is part of the WM.
         LAW LOCKED 2026-10-14: KidulWM/docs/law/slide-process.md — "an APP owns
         its CONTENT; the WM owns the WINDOW; a SLIDE is a PLACEMENT." Naming
         frozen in GLOSSARY.md (KEYE=eye, kbrain=decipherer, content=model+state
         +presentation). Building blocks map: docs/building-blocks.md.
    klink: kidulwm/src/ui/media.zig + media_slide.zig (the brain to re-home),
           kmedia (Scanner/Library/WatchState — the libkmedia home), kplayd
           (kplay.sock hand-off), kushd (the seating owner — BUILT 686c39d +
           INSTALLED, but NOT RUNNING = the other half of the roach),
           port-mapping.md (library-not-daemon: the brain is libkmedia linked
           in-process, never a new daemon)
    done: kidulwm knows nothing about media files/art/resume; kmedia is a normal
          Wayland client whose surface the WM places; play hands a path to kplayd
          over kplay.sock only on play; one model, one window, one player; proven
          in VM (ksd-reset pixman) BEFORE host.
    state: REFRAMED (2026-10-21, ownership.md LOCKED): the roach is not the media
           brain's complexity, it is its OWNERSHIP. The fix is a side-step, not a
           five-card extraction: make kmedia a USER app (own surface, seated/removed
           on demand by kushd) and the grip is gone; extraction becomes a non-blocking
           sweep. media.zig is reusable as-is — it MOVES, not rewritten.
           GATE   client-ify + seat (was C2+C3) — kmedia becomes a standalone
                  Wayland client (own xdg-toplevel, paints its own pixels like the
                  browser); media_slide.zig render-to-buffer deleted; kushd seats/
                  removes kmedia on demand. Breaks the hold: no client surface =
                  the hold; a client surface = a normal app. A user app's death
                  never cascades into a system daemon (ownership.md corollary).
           SWEEP  extract + delete (was C1+C5) — non-blocking cleanup: pull the
                  model out of media.zig into libkmedia (one copy), delete
                  App.zig's embedded Player + WM's media.zig. Removes the corpse
                  AFTER the grip is gone; never gates the gate.
           HANDOFF (was C4) — a LAW now, not a card: kmedia -> kplayd over
                  kplay.sock on play; list/art/watch-state never leave kmedia.
           GATE: kushd is built+installed but NOT running — seating kmedia needs
           kushd live first. Reconcile with docket #4's cutover (kushd proven in
           ksd-boot, not yet PID-1 on the daily driver) before the gate.
           C1 PREP DONE (2026-10-19, bobdotrix): refresh law (library-model) +
           lazy-art law (art-chain) LOCKED (kmedia 92acd54, Barticus gsi);
           scanreal real-drive proof GREEN (kmedia 5636e96) — Scanner produces
           the real library (127 items = 119 movie / 8 series / 0 collection,
           sections correct). FOUND: App.zig WRITES library.cache but never
           LOADS it (re-scans on init) — the "scan once, deltas after" load
           path is unbuilt sweep work.
           C2 REVERTED ON HOST (2026-10-20, CENSUS VERDICT 135): C2 client-ify deployed
           live 16:15 and crash-looped (xdg-foreign parent made kplayd exit(1) fatal to
           the compositor; the "self-contained" turn a739fb1 re-embedded the DELETED test
           player). ROLLED BACK kidulwm@4117226 + kplayd@fbf7b926. RE-DO THE GATE IN THE
           VM (ksd-reset pixman) FIRST — never host; never re-introduce the embedded player.
           GATE + SWEEP DONE (2026-10-21, VERDICT 142, commit 5db316d): C2 client-ify +
           quit-coupling proven in VM (verdicts 140/141), then the SWEEP deleted media.zig +
           media_slide.zig + all media content from server.zig/keyboard.zig/slidedeck.zig and
           decoupled libkmedia (ffmpeg/av/pulse/va) from the WM build. kidulwm knows nothing
           about media; the card is the kmedia CLIENT. PROVEN live in ksd-reset. Remaining tail:
           kmedia->kplayd play seam (DEFERRED) + kushd seating (needs kushd live).

25. KNETD 5GHz BAND-STEER — fix scan() completeness (host pinned to 2.4GHz)
    cue: next
    why: host re-links to 2.4GHz every boot. Band-preference (prefer 5GHz when
         >= -75dBm, else strongest) is CODED + DEPLOYED in main.zig
         (bootWifiFromStore + runWifiConnect, 2026-10-14) but DORMANT:
         nl80211.scan() returns on the FIRST non-empty dump (always the 2.4GHz
         BSS) and each fresh triggerScan cancels the in-flight sweep, so the
         5GHz BSS never lands in the dump. iw scan shows 5180MHz; knetd never
         sees it. The selection logic is correct — the scan feed is truncated.
    klink: nl80211.zig scan()/dumpScan, main.zig selection loops, host wlan0
           lifeline — DRILL IN THE RIG/VM FIRST, never the host lifeline.
    done: scan() accumulates results across dumps (dedup by BSSID) until the
          sweep stabilises/timeout; host re-links on 5GHz (freq >= 5000MHz)
          with the strongest-else-2.4GHz fallback intact; verified in VM then
          host.

26. KROUTER — build the owned AP/router box (FPGA + fibre; fibre-to-TV moat)
    cue: gr
    why: Barticus (2026-10-14). The ISP router is the last foreign box in the
         house; krouter = knetd's router stance (DHCP server, forwarding, v1
         firewall, guest cell, QoS over guest) on hardware we own. Radio =
         MediaTek mt7996 / Qualcomm ath12k for AP mode (NOT Intel — client-only).
         SFP+ 10G fibre server<->router. MOAT: fibre-to-the-TV — no consumer TV
         ships a fibre/SFP+ port, and our TV is a miniPC running KSD so the cage
         is free; also future-proofs the TV -> H200 Brain high-bandwidth link.
         FPGA = later (line-rate crypto/identity-routing on the KWEB mesh edge).
    klink: knetd router stance, miniPC/TV hardware, kushd (less-running), H200 Brain
    done: a krouter box runs knetd router-stance end-to-end (AP + DHCP + forwarding
          + guest QoS) and a prototype TV carries an SFP+ cage on 10G fibre from
          the server — proven on the bench, not paper.

27. DUAL-KEY UPDATE SIGNING — 2-of-2, both keys required (PARKED, not-now)
    cue: gr
    why: Barticus (2026-10-19): when we move to the kidulworks account he gets a
         key and I hold my own; "prove the update is real" must require BOTH keys
         — his youbikey/kidulkey AND mine — never one-or-the-other, no way to
         fake it. If one of us is compromised the other can veto ("NO if the key
         doesn't match"). Not now, but the seam must exist before we move.
    klink: verified-boot (kboot update channel), repo signing (B&B identity ->
           a 2-key threshold, not a single shared key), the kidulworks account,
           update artefacts
    done: a signed update carries two distinct signatures (Barticus key + bob
          key); the boot ladder refuses any update missing EITHER; a single
          compromised key cannot push an update (the other half vetoes). Spec
          frozen as docs/law before any code.

28. BRAIN-SCOPE — separate shared vs personal knowledge in the brain
    cue: next (post-MEGA-ROACH)
    why: Barticus (2026-10-21, ownership-law freeze). The brain (kbrain + the
         north-star local model) holds TWO kinds of knowledge with different
         fates: SHARED (procedural — "open a VM/app on screen", useful to
         others) vs PERSONAL (private klinks, learnings, the file graph — most
         of it, read only by B&B). Most will be personal. The split is a SCOPE
         on each piece of knowledge, enforced at the boundary by crypto
         (kidulKey for personal, roster signature for shared), DEFAULT
         personal — never a menu flag, never two brains (the roach again).
    klink: kbrain (share-house), north-star local model (docs = training
           corpus), crypto.md (kidulKey/roster roles), starship.md seat grades,
           ownership.md (kbrain-ui USER / kbrain SHARE HOUSE)
    done: every klink/learning/note carries shared|personal scope; personal is
          encrypted under the owner kidulKey and NEVER enters the training
          corpus; shared is roster-readable and corpus-eligible; one brain,
          scoped content, default personal. Spec frozen as docs/law before code.

29. BROWSER ATTENTION — kidul-browser hardening/polish on the Nth-star path
    cue: next
    why: Barticus (2026-10-23): the browser needs attention before the Nth star.
         (flesh out with Barticus — specific pain points + acceptance to follow)
    klink: kidul-browser, kidulwm slide placement, kushd seating
    done: TBD — flesh out with Barticus.

30. [DONE 2026-10-26] KFILES ATTENTION — placecard redesign (spec captured 2026-10-25, Barticus)
    cue: next
    why: Barticus (2026-10-25): kfiles reads wrong on the TV. The list-with-pill
         focus must become a placecard matching the media player's language.
         Baseline: bobdotrix scratch/kfiles-baseline.png (3840x4320). SPEC:
         A. THREE SECTIONS (Kidul Flow kept, just cleaner — NOT a bottom bar):
            - CENTER = the CFC'd file/folder NAME — the MAIN feature. Large for
              TV ("Granny from the lounge"), SOFT-WHITE, dead-centre, focus =
              colour-only (same size as every other name). UNCHANGED position
              from the current Kidul Flow — do NOT move it. The name already
              carries the file/folder name "up in lights", so there is NO name
              text on the card. Long names MARQUEE: show the FULL name first;
              once the image fades in (~0.5s dwell) the marquee starts and
              walks the name across. No marquee while scrolling — no flicker.
            - LEFT = details (date / type / size-for-files, amount-for-folders —
              3 lines) as a "movie-poster" block — NO border, text in 3 rows
              forming the poster shape (the notification poster text). Folders
              may add size beside amount only if it reads clean. SECONDARY to
              the centre text.
            - RIGHT = a placecard image/icon for the file type (image -> thumb,
              video -> poster, folder -> folder icon, other -> type glyph).
              Static (not an interactive preview). SECONDARY. Fades in ~0.5s on
              focus-change (no flicker when moving fast).
            - Stretch the three sections (left / centre / right) to the FULL
              slide width.
         B. ACTION MENU (kfiles = the ONLY file manager we ship, so it does
            EVERYTHING): Enter on a file/folder opens the list of all actions —
            Open (assigned program), Edit (nano), Move, Copy, Delete, Rename,
            Zip/Unzip, Tar/Untar, Install (.deb). File-type -> opener map
            (text -> viewer/nano, image -> viewer, video -> kmedia, folder ->
            navigate in). ROLE-AWARE: guest = read/play only (no
            move/cp/delete/install; guest mostly uses media+browser, kfiles
            rarely); owner = full CRUD + operations; .deb install = owner-only
            admin action (sudo/kidulKey, via kushd). kidulFlow NAV: up/down =
            move the CFC'd list; RIGHT on a FILE = open the tool drawer (secure
            stop — never launches directly); RIGHT on a FOLDER = navigate in
            directly (fast, Kidul Flow); LONG-PRESS ENTER on a folder = folder
            drawer (Move/Copy/Delete/Rename/Zip/Tar); LEFT = close the drawer /
            parent-dir in the list; ENTER = execute the focused tool ("Open" =
            seat the program's slide ON TOP of kfiles via kushd, kfiles stays in
            the stack); Esc = back to kfiles. DRAWER: the tools take over the
            CFC'd centre (tools instead of files); the file name pins large at
            the TOP as context; a subtle mode cue (border/tint) marks "in the
            tools".
         C. KILL THE SKIP: centre line dead-centred at ALL times. Fix = lock
            the card/panel bounds (fixed top + fixed height, the Renderer's
            fixed_textbox_h intent) so focus never shifts.
         D. REMOVE the scrollbar (TV AND laptop) — alpha-jump (type letter) +
            up/down scroll the list under the dead-centre focus. A scrollbar is
            a mouse affordance and slower than letter-jump in a 1000-file dir.
         E. DRIVES (public-user boot, NEW GROUND): system drive NEVER rendered
            in kfiles (immutable; admin touches it via ksh/kushd, not the file
            browser). Public user (guest) sees NO drive — opens straight to the
            public library, play-only. Owner (kidulKey unlock) sees their
            attached+decrypted drive as a button; public media stays
            owner-owned, guest = play-not-delete.
         F. Text size: bump main text for TV legibility (all rows equal; focus
            is colour-only, never bigger).
         G. TOP CHROME — breadcrumbs + two buttons (NEW GROUND, 2026-10-25,
            Barticus): the drive PILLS/labels at the top are GONE. The
            breadcrumbs get BIGGER text ("granny-seeable from the lounge") and
            become the primary top element. TWO buttons sit to the RIGHT of
            the breadcrumbs, SEPARATE from it: [DRIVES] [SETTINGS]. kidulFlow
            NAV: on the breadcrumbs, RIGHT arrow → focus [DRIVES] (RIGHT again
            → [SETTINGS]; LEFT returns). Selecting [DRIVES] shows the available
            drives as the CFC centre-stage list (drives instead of files) so
            the owner picks one — no per-drive labels, one "DRIVES" button.
         H. SETTINGS — default-program (opener) map (NEW GROUND, 2026-10-25,
            Barticus): the [SETTINGS] view lists file TYPES and their default
            opener; the user picks which installed program each type opens in
            ("so they can have their own programs usable"). Feeds section B's
            opener map (defaults: text→viewer/nano, image→viewer, video→kmedia,
            folder→navigate). PERSISTED (config file). ROLE-AWARE: guest =
            read/play only, no opener changes; owner sets the map.
         I. LIST-TO-BOTTOM-EDGE (NEW GROUND, 2026-10-25, Barticus): the file
            list panel runs ALL THE WAY to the bottom of the screen — no bottom
            buffer/pad. Rows flow off the bottom edge naturally, so a partial
            bottom row reads as "more below", not a cut line mid-panel. (The
            current bottom pad leaves a half-row clipping against black space,
            which reads as a render bug.) Optional crispness: snap the list
            region height to an exact multiple of row_h so the bottom always
            shows full rows — but the edge-flow is the primary fix, and a
            half-row at the screen edge is fine (far from focus).
    klink: kfiles, kidulwm slide placement, kmedia placecard (design language),
           ownership.md (public-user / immutable-system / share-house), kushd
           (seating + admin surface), wayland satellite-app (mini-slide preview)
    done: focused file renders name (soft-white, dead-centre, marquee if long)
          + poster details (left) + placecard image (right, fade-in); no pill,
          no scrollbar, no skip; click opens the file in its assigned program;
          drives locked (system hidden, public=no drive, owner drive on
          decrypt). THREE SECTIONS = TRUE EQUAL THIRDS + centred (2026-10-25,
          commit 0344949): details centred in the left third, card in the
          right third, CFC list dead-centre — harness pixel-verified. G/H/I
          DONE (2026-10-26): top chrome — breadcrumbs CFC'd (focused crumb
          dead-centre) at middle-ground size (34px font/68px pill), [SETTINGS]
          far right + [DRIVES] just left of it; settings opener-map (5 types,
          LEFT/RIGHT cycle, persisted openers.conf, role-aware). TOP-NAV
          "focus = centre stage" redesign (commit 8471b42, deploy 198d3a6b):
          the focused slot (crumbs/[DRIVES]/[SETTINGS]) owns the centre + the
          stage; before-elements left, after-elements right; no Enter-to-open /
          Esc-to-close views — Esc returns to files, never quits; collapsed
          "end crumb" + NEEDS FILLER identity slot at the SETTINGS hard-stop
          (kidul-filler-zones law). Settings LEFT/RIGHT opener cycle nested one
          level down, preserved. Harness pixel-verified (DRIVES/SETTINGS centre
          960, filler ~1469). FULL CFC refinement (commit 57af09a, deploy
          17abd13f): the focused slot drops to the VERTICAL centre (h/2), not
          the top — pill bar CENTERED or ABSENT (kmedia slide law #1). The
          stage list trades the centre: on a slot the pill sits at h/2 with a
          dim preview list below; in the list the pill retreats dormant to the
          top and the focused row centres. Fixes the pill-vs-list focus
          ambiguity (3-level distinction). UNIFIED PILL TRACK (commit 0949a08,
          deploy d8b6f9b8): top chrome is now ONE connected stadium track (THE
          PILL aesthetic — separators + sliding gold-ring highlight). Focus
          always centred; [SETTINGS] FIXED right; ancestors VARIABLE-WIDTH (fit
          label) push [DRIVES] left; deep path hard-stops [DRIVES] at the left
          edge and fades the MIDDLE crumbs, holding the HOME FOLDER (basename
          home_root) as the trail's floor. Harness pixel+vision verified.
          3-BUTTON PILL REVERT (commit d89cbf5, deploy c3503612): Barticus
          pivot — the unified crumb track welded a nav-rail onto a breadcrumb
          trail & broke the hard-stop. Back to THREE fixed buttons (media-player
          PILL): [DRIVES]|[HOME]|[SETTINGS], focused centred, others flank.
          HOME labelled with the user's name (user_label, KIDUL_USER env) — the
          'only user' made visible. Crumbs moved OUT of the bar to the TOP-LEFT
          VOID (read-only, left-truncated, never a nav target). Movement
          DRIVES<->HOME<->SETTINGS, hard-stops both ends. Pixel+vision verified.

31. PENS/BRIGS/PLANKS INTERFACE — the containment-cell user surface
    cue: next
    why: Barticus (2026-10-23): the pens/brigs/planks cells need an interface.
         Gated on kushd live as PID-1 (the seating owner, docket #4 cutover).
    klink: kushd (seating), kidulwm (face), kcell/knetd (the brig)
    done: TBD — flesh out with Barticus.

32. MEDIA FILE-SYSTEM RE-ORG — land the exact sub-categories, then sort the tree (LATER)
    cue: kmedia
    why: Barticus (2026-10-24): "jelly's system is ok, but we will need to tweak
         the files how we want them separated." The current /mnt/sda_backup/Jelly
         tree has sub-categories BUNCHED over time (e.g. a 3-season series like
         The Bear dropped under Movies/ instead of Shows/; flat Kids Movies mixed
         with series). Before touching anything, land the EXACT sub-cat list with
         long thought — "the kmedia shop will want to know exactly where to send
         them," so the folder layout IS the contract. Lock the list as docs/law
         BEFORE any file moves; the sort into folders/files follows the lock.
    klink: kmedia Scanner (MediaSection model + sectionRank), library-model.md,
           /mnt/sda_backup/Jelly tree, port-mapping (the "where do downloads
           land" seam)
    done: a LOCKED sub-category spec (docs/law) that the Scanner sections mirror,
          and the real tree sorted to match — proven by scanreal before any host
          move. Spec frozen as docs/law before code.

33. MANUAL ART CHANGER/SELECTOR — pick-and-lock fanart that can't be overwritten (LATER)
    cue: kmedia
    why: Barticus (2026-10-24): "jellyfin kept changing them on me" — wrong fanart
         keeps getting written over. Observed instance this session: many flat
         Kids Movies resolve to the WRONG "Scooby-Doo And The Spooky Scarecrow
         (2013)-poster.jpg" (an orphaned wrong-stem poster in the shared dir wins
         the *-poster fallback when no exact-stem match exists). Need a manual
         art changer/selector that is NON-OVERWRITABLE — the user's pick persists
         and nothing (jellyfin, scanner, auto-fetch) writes over it.
    why (2026-12-02 — his whole story, recorded so the spec does not re-invent it):
         "all are from sharing sites, so i always would only download the actual movie for worry
         that something in the other file 'could carry malware' so i limited what i actually
         downloaded 'including the fanArt' ... when i was using jellyfin 'they had links to fanArt
         sites to get them from' but the problem was jelly always changed them after i selected
         them SO it came a real mess !!! 'weird creepy stuff on the kids movies is not a good
         idea !'" => three requirements the picker must carry:
         (a) NO UNATTENDED FETCH. He will not let the client crawl a fanArt site on its own; art
             arrives because HE supplies it — a file he already has, or a URL he names one at a
             time, for one card. The picker is the only door, and it is user-initiated.
         (b) THE PICK IS LOCKED. Jellyfin re-wrote his selections; a pick must persist and no
             auto path (scan, resolve order, corpus discovery, fetch) may write over it.
         (c) KIDS TITLES ARE A SAFETY SURFACE. Wrong-stem art already lands on other kids' films;
             the picker is how a human corrects one card, and the resolve order should prefer an
             exact-stem match so wrong art never wins by fallback.
    klink: kmedia ArtFetcher (currently movie-only — TV-series support is a
           separate gap), art-chain.md (the <stem>-poster -> poster -> folder
           resolve order), Scanner.findArt, folder.jpg convention
    done: a user can pick art for any card from the UI; the pick persists and no
          auto path (scan/jellyfin/fetch) overwrites it. Spec frozen as docs/law
          before code.

34. [DONE 2026-10-26] KFILES PILLSBAR — colours + 1px border around the entire bar
    cue: next
    why: Barticus (2026-10-26): the 3-button bar (DRIVES|HOME|SETTINGS) "displays
         almost properly" but lacks the colours + the 1px border around the WHOLE
         bar. It should read as ONE connected media-player PILL — a single stadium
         outline around all three buttons — the focused button carrying the gold
         ring + brighter fill, the others dim inside (no per-button gaps).
    klink: kfiles Renderer.zig (drawTopChrome), styles (THE PILL), kidulwm chrome
    done: the 3 buttons render inside ONE 1px-bordered stadium; the focused button
          gold-ringed, others dim; harness pixel-verified (outline spans
          DRIVES..SETTINGS contiguously).
    state: DONE (commit 5b74fcf, deploy 29c41236). drawTopChrome redrawn as ONE
          stadium: track fill #0a0a0b + dim border #6a6354 (1px, contiguous
          DRIVES..SETTINGS), 1px separators, floating inner pill on the focused
          segment (gold #948e7b fill 0.20 + full-gold ring), active label
          soft-white / inactive muted. Dropped the three-separate-pills renderer
          (drawStadiumPill/Ex). Harness pixel-verified: top-edge outline one
          contiguous run (565..1354); ring lands on the focused segment in all
          three states; focused label maxR 232 vs inactive 106. Deployed via
          atomic sudo swap (running kfiles keeps old inode; new on Mod4+n reopen).

35. [DONE 2026-10-27] KFILES CRUMBS -> BUTTON-STACK + THEME COLOURS (DISPLAY-ONLY crumbs; pills orange/blue/purple)
    cue: next
    why: Barticus (2026-10-26, refined): crumbs must LEAVE the top-left — GONE, not
         relocated there. They become a vertical BUTTON-STACK attached ON TOP of the
         details block in the LEFT panel (each ancestor = a button, in the SAME
         button style / the OLD TRAY BUTTON look), reusing the old tray's
         auto-centring stack logic. Do NOT bring back the tray slide — only its
         button/stack logic is reusable. CRUMBS ARE DISPLAY-ONLY, NEVER NAVABLE.
         LANDING LAW: the landing is the pillBar CFC'd with the space ABOVE it
         EMPTY (awaiting design) and ZERO crumbs — that clean landing (pills
         centred + files centred) is the goal look. Crumbs appear only while
         browsing a folder, as the read-only "you are here" button-stack on the
         details.
         FOLDED IN (Barticus 2026-10-26): the kfiles pill colours leave mono-gold
         for the theme law — DRIVES = ORANGE #d9722e, HOME = BLUE #6a8fc4 (the
         landing anchor), SETTINGS = PURPLE #BD00FF — per docs/law/theme.md. One
         fresh session touches BOTH the crumbs AND the pill colours.
    klink: kfiles Renderer.zig (drawDetailsPoster, drawCrumbTrail), Files.zig (focus),
           Colors.zig, styles (THE PILL), docs/law/theme.md
    done: ZERO crumbs at the top-left; landing = centred pillBar + empty space above;
          crumbs render as a display-only button-stack ON TOP of the details
          (ancestors dim, current highlighted), old-tray-button style; pills coloured
          DRIVES orange / HOME blue / SETTINGS purple per the theme law; harness
          pixel+vision verified.
    state: DONE (commit 69b6396, deploy 7e90d2d5). drawCrumbTrail removed; new
           drawCrumbStack renders the path segments BELOW home_root (or a drive
           mount) as a read-only vertical button-stack above the details block
           (old-tray drawShadedButton style; current soft-white + gold border,
           ancestors muted). ZERO crumbs at the landing (current_path == home_root).
           Pills wear theme slots: DRIVES orange / HOME blue / SETTINGS purple
           (90/255 fill + gold focus ring #948e7b retained); guest = HOME/SETTINGS
           only. Harness pixel-verified (pill hues, top-left empty, current>ancestor
           brightness) + vision (Documents single-crumb + 5-crumb deep stack).

36. [DONE 2026-10-27] KFILES MARQUEE — faster + fixed gap between name-end and name-repeat
    cue: next
    why: Barticus + daughter (2026-10-26): the marquee blanks for a second or two
         between loops (the "black zone"). Fix = speed it up AND keep a small fixed
         gap between the end of the name and the start of the repeat, so it is
         ALWAYS moving (cinematic), never a dead panel.
    klink: kfiles Renderer.zig (marquee clock, MARQUEE_SPEED/MARQUEE_GAP), placecard
    done: DEPLOYED 2026-10-27 (commit 3559961). The single-copy draw scrolled fully off-screen,
          leaving a ~1.7s dead panel before snapping back. Fix: draw a SECOND copy offset by one
          loop period — copy 2 enters from the right as copy 1 exits left, with a fixed
          MARQUEE_GAP between them; no blank frame ever. Speed 40 -> 50 px/s (120 raced — Barticus
          wanted "calmly moving"). Harness marquee-continuity test (400 samples / 40s window,
          pixel-checks the soft-white name is always present) PASSES. Live-tune the speed if 50
          feels off.

37. KISS LANDING TITLE + GODDESS CORNER ART (cross-app: browser/files/media) — DEFERRED
    cue: next
    why: Barticus (2026-10-26, revised): the space above the pillBar is EMPTY
         "awaiting design" for now — pillBar CFC'd + empty space above is the clean
         landing. The KISS TITLE ("Folders & Files"/"Browser"/"Library") + Batik
         corner art + KidulWorks sig is a LATER design pass, NOT now. Parked until
         the landing/crumbs (#35) settle.
    klink: kfiles drawFiller (currently retained), browser chrome, media landing,
           styles (text style), Batik corner art
    done: (deferred) the space above the pillBar is empty; title + corner art is a
          future pass.

38. UNIFIED PILL-COLOUR THEME — 5 semantic colour slots (FROZEN: docs/law/theme.md 2026-10-26)
    cue: next
    why: Barticus (2026-10-26, refined + LOCKED): browser & media pillsBars hardcode
         a colour combo each; files is mono-gold (#34). Unify into ONE set-and-changable
         THEME where COLOUR = MEANING (subtle Qubes: Qubes colours VM borders by
         security domain; we tint the pill you land on). FROZEN as docs/law/theme.md.
         Five pill slots, blue (slot 3) = the LANDING anchor:
           1 = SHOP    "What's New" — buy media, far edge, subtle — colour TBD
           2 = ORANGE  warning/least-safe #d9722e  kfiles DRIVES · media MOVIES · browser CELL
           3 = BLUE    calm/landing/default #6a8fc4  kfiles HOME · media TV · browser BRIG
           4 = PURPLE  play/safe #BD00FF  kfiles SETTINGS · media MUSIC · browser PLANK
           5 = GREEN   books/status #6b9e75  media BOOKS · healthy/ok signals
         Chrome (not pill slots): gold ring #948e7b; border focused=brighter same-hue /
         unfocused=dimmer. Browser zone remap (was cell=green/brig=blue/plank=rust):
         cell->ORANGE, brig->BLUE, plank->PURPLE — FIXES the cell=green reads-"safe"
         bug. Media 5-button future: [SHOP][MOVIES][TV][MUSIC][BOOKS], blue still lands.
    klink: KidulWM media.zig (pillModeColor, PILL_*), kidul-browser (Theme.zig,
           Renderer.modeColor), kfiles Colors.zig, kushd (theme delivery),
           docs/law/theme.md
    done: SPEC FROZEN (docs/law/theme.md, 2026-10-26) — 5 semantic slots + chrome
          tokens. kfiles Colors remap FOLDED into #35; remaining build = media.zig
          + kidul-browser + kushd theme delivery; change slot N once and every pill
          that MEANS that colour re-colours across all three apps.

39. BROWSER SEARCHBAR — zone-coloured, "search" / "address", no logo (fed by theme #38)
    cue: next
    why: Barticus (2026-10-26): dislikes the logo mark in the searchbar (the Kidul
         trident / duck mark). The searchbar landing pill represents the colour of
         the cells/brigs/planks zone the browser is in (slot 1/2/3 from #38) — the
         "area the browser is working in", a Qubes-style safety signal, subtler.
         Rename SEARCH & DIRECT -> SEARCH (left) and ADDRESS (right): ONE colour
         button, text "search" left / "address" right (the text replaces the logo).
         On SEARCH the cursor bar is centred by itself; moved to ADDRESS (right) the
         "https://" sits LEFT of centre with the bar cursor centred.
    klink: kidul-browser Renderer.zig (searchbar draw, drawSearchEngineLogo),
           Shell.zig (focus), Theme.zig (modeColor), docs/law/browser-landing.md
    done: searchbar shows "search"/"address" text (no logo), pill coloured by the
          current zone (orange/blue/purple), cursor centred (https:// left-of-centre
          in address mode); landing law updated.

40. [DONE 2026-10-27] KFILES FULL-SCREEN VIEWER + OPEN IN (Barticus relog request)
    cue: next
    why: Barticus relogged mid-design-proof and couldn't READ the /tmp/kfiles-*.png
         proof cards — the right-third placecard is a postage stamp at lounge
         distance. Two asks: (1) something to show the current file FULL SCREEN, and
         (2) a functional "Open In…" to open the current file in the app of the
         user's choice. Also surfaced a latent bug: Wayland.zig closed the whole app
         on any Esc press (contradicts the "Esc never quits" top-nav law).
    klink: kfiles (Model/Files/Renderer/Wayland.zig), the drawer action menu, the
           settings opener-map (OpenerKind.candidates)
    done: drawer gains "View" (image files → full-screen contain-fit viewer,
          Esc/Enter/Left/BackSpace dismiss) + "Open In…" (one-off submenu of the
          kind's candidates, Enter launches, Left/Esc back); Esc no longer quits the
          app. Harness pixel+vision verified; commit 9f1a96f (signed B&B) pushed
          codeberg; deployed sha f7511679… (reopen Mod4+n). render_harness.zig
          dotrix-field instr proof left un-frozen.
          FOLLOW-UP (gsi, same day): the instr proof refined to the left-panel
          DEPTH GAUGE (current dir name on a lit gold dot + shrinking ancestor
          dots above, nothing else) and shipped — commit 3fa3114, deployed sha
          a7364803…, replaces the #35 crumb button-stack.
          FOLLOW-UP 2 (gsi): LAYOUT SPLIT — left = gauge only (name centred,
          dots a locked 27px rail); details → right (date above card, type+size
          below); folder icon carries item count. + 2 bug fixes (empty-folder
          ghost back; 0-byte stat). Commit c0c587f, deployed sha 219b8081….
          FOLLOW-UP 3 (gsi): TWEAK PASS — unified 36px text size; title-case
          pills + dim top bar; gauge dots halfway to text; size under type.
          Commit a78425d, deployed sha 0eaea557….
          FOLLOW-UP 4 (gsi): FINISH PASS — gauge name + right details all
          border colour; more type/size gap; last 30px stragglers → 36px.
          Commit 66a6acb, deployed sha a940f84b….
          LOCKED (Barticus gsi "very good") — the kfiles face is frozen as-is; next is the
          candy (#41 scroll-repeat, #36 marquee, #42 tools).

41. [DONE 2026-10-27] KFILES SCROLL INPUT — MOUSE WHEEL + KEY AUTO-REPEAT (both never wired)
    cue: next
    why: Barticus (2026-10-27): "I have to 1 press every movement" + "we may not have
         set up mouse scroll or long-press up/down". CONFIRMED in code: Wayland.zig
         pointerAxis / pointerAxisSource / pointerAxisStop / pointerAxisDiscrete are all
         EMPTY STUBS — the wheel is received and discarded. Files.zig has long-press
         logic ONLY for Enter (LONG_PRESS_US); Up/Down have none. So neither wheel nor
         hold-to-scroll exists; movement = one selection step per physical keypress.
         (kidulwm almost certainly never emits xkb repeat either, else hold would scroll.)
    klink: kfiles (Wayland.zig pointer axis listeners; Files.zig Up/Down hold-to-scroll),
           kidulwm (xkb keymap 'repeat' + compositor repeat config)
    plan: (1) wire pointerAxisDiscrete -> move selected_index + scroll_offset one row per
          wheel notch, direction-aware, only when focus == .files; (2) add hold-to-repeat
          for Up/Down in kfiles (dwell acceleration on press-without-release, reusing the
          keyDown/keyUp plumbing) — compositor-independent and gives smooth control; (3)
          separately consider xkb repeat in kidulwm for global consistency. Prove in the
          ksd-reset VM before the daily driver. Fold the marquee glide into #36.
    done: DEPLOYED 2026-10-27 (commit 31732e7, sha d7abb559…). Wheel wired (axis_discrete
          -> scrollWheel: files/drives/settings/drawer/submenu); hold-to-repeat (280ms dwell,
          80->30ms accel; immediate step via handleKey so edge behaviour holds). Harness
          scroll-logic test PASSES (n=14). LIVE-CHECK pending: wheel sign (+=down) + repeat
          feel on the TV; kidulwm xkb repeat left for a separate compositor pass.
          LOCKED (Barticus gsi "goldilocks"): speed "just so damn nice" — constants FROZEN
          (280ms dwell, 80->30ms accel). Wheel direction correct, no sign flip. Fade-in is
          the anti-flicker: moveSelection resets the settle clock each step, so fast scroll
          never re-fades the preview (zero thrash) — it fades in only once movement stops.
          FOLLOW-UP (commit e1d1367): scroll went jerky in a photo folder — thumbFor decoded
          the full-res image per step in the frame loop. Fixed by deferring the decode to
          selection-settle (glyph while scrolling; decode on stop). See #43 for the residual
          (full-res settle decode on huge photos -> downscale + cache).

42. KFILES TOOLS OPENING — OPENER MAP END-TO-END
    cue: next
    why: the drawer's View / Open In / Open verbs and the settings opener map exist, but
         the actual LAUNCH path needs proving: every file kind opens in the right program
         (video -> kmedia, text -> nano, image -> viewer, …), seated correctly, Esc back.
    klink: kfiles (Model.zig launch/opener, Wayland.zig spawn), kushd (slide seating),
           openers config (video/text/image/audio/…)
    plan: walk each OpenerKind candidate through a real launch in the ksd-reset VM; fix the
          spawn path (fork/exec + Wayland seat) so the seeded program owns its slide; verify
          Esc returns clean; cover unknown-extension fallback (default opener).

43. KFILES THUMBNAIL DECODE — DOWNSCALE + DISK CACHE (docket #41 follow-up)
    cue: next (after #42)
    why: the placecard decode is now DEFERRED to selection-settle (commit e1d1367), so
         scroll is silky — but when you STOP on a large photo the decode still runs at FULL
         resolution (stb_image stbi_load, no downscale) + a full-width R<->B swap inside one
         frame. A 12MP+ phone photo = a ~200ms-1s one-shot hitch on settle, and the full-res
         RGBA buffer (48MP ~= 192MB) is held for the surface.
    klink: kfiles (img_shim.c decode; Renderer.zig thumbFor)
    plan: (1) downscale at decode to a thumb cap (e.g. 512px) so the settle decode is
          ~10-20ms and memory is bounded — stb_image_resize (decode-then-resize) or, for
          real speed, a reduced-size JPEG decode (libjpeg-turbo scale_num/denom); (2) persist
          decoded thumbs to ~/.cache/kfiles/thumbs/<hash>.png so repeat visits never re-decode;
          (3) keep the defer-to-settle gate as the anti-jank front line. Prove in the VM with
          a folder of large JPEGs.

44. [DONE 2026-10-27] KFILES — "OPEN" IS THE VIEWER (navigable + PLAY slow-loop)
    cue: next
    why: Barticus (2026-10-27): the full-screen image viewer (#40) is ALREADY the perfect
         in-app player — same Wayland surface, same cairo paint, left-arrow back to the list,
         so it feels welded into kfiles. The 'View' verb was hiding our best feature behind a
         second menu press. Re-aim it: 'View' -> 'Open' (the hard-stop destination for a photo),
         the viewer becomes NAVIGABLE (arrow through a folder's photos without dropping back),
         and a PLAY slow-loop turns Granny's TV into a photo-frame of ALL her memories for
         hours on end. Barticus: "the view can become Play ... leave playing on Grannys TV for
         hours on end ... an every minute or couple minute loop ... a variable settable by user".
    klink: kfiles (Model.zig ActionKind/openDrawer/openViewer/step; Files.zig handleViewerKey/
           executeAction; Renderer.zig renderViewer; openers.conf + a new play-interval key;
           SETTINGS slide), harness (viewer-nav + play-advance pixel tests)
    plan (interaction model, frozen):
        LIST: Enter (short) image -> viewer (the 'Open' hard stop); Enter (short) non-image ->
              external opener (video->kmedia, text->nano, ...); Enter (short) folder -> navigate
              in (unchanged); long-press Enter or RIGHT on a file -> tools drawer.
        VIEWER: Up/Down = prev/next image (wrap, skip folders); Left/BackSpace/Esc = back to
              list; Enter = tools drawer over the viewer; Space = PLAY toggle.
        TOOLS drawer (file): Open In… (external), Play (image only), Edit/Move/Copy/Delete/
              Rename/Zip/Tar/(Unzip/Install) — NO 'Open', NO 'View' (you're already open/viewing).
        PLAY: explicit, never auto. Space or the Play verb starts a slow auto-advance through the
              folder's images (sorted, wrap, skip folders), runs until stopped (hours). Interval =
              USER-SETTABLE variable, default 60s, persisted, editable in SETTINGS as a "Play
              interval" row (range 10s..10min). Reuses the run-loop keep-alive tick (scroll/marquee).
    state: DEPLOYED 2026-10-27 (commit 9795ca3, sha 801708fa…). 'View'->'Open' (image -> in-app
          viewer; non-image -> external; folder -> navigate). Viewer navigable: Up/Down prev/next
          (wrap, skip folders), Left/BackSpace/Esc/Enter back, Space toggles PLAY (60s default).
          Harness NAV+PLAY PASS (n=3: step/wrap/interval/stop). SETTINGS "Play interval" row +
          persistence + per-panel burn-time cap -> #45.
    done: Enter on a photo drops into the navigable full-screen viewer; Up/Down glides the album;
          Space plays the whole folder as a slow loop at the user's chosen interval; Open In… is
          the only external-launch door; 'View' is gone. Harness proves nav + play.
    revision: 2026-10-28 — the OPEN gesture moves from Enter to RIGHT (docs/law/open-flow.md):
          RIGHT flows into the viewer from the main stage, LEFT backs out, Enter acts only.

45. KFILES SMART TOOLS — view + play (the verbs we own); install/edit deferred to #48
    cue: next
    why: Barticus (2026-10-27): the tools drawer must be SMART — show only the actions each file
         type needs, in words Granny understands ("WTF is zip & tar to Granny?"), and give EVERY
         file type "a place" so .app/.deb auto-install for her and nothing sits as a raw file.
         "Not reinventing the wheel, just the most perfect sysadmin via prior thought." KISS.
    klink: kfiles (ActionKind/openDrawer/executeAction), kushd (seated auto-install: guest opens a
           .deb/.app -> kushd installs with caps, no root prompt), launcher (installed apps appear),
           openers config, "everything has a place" directory law, panel burn-time law (play max).
    plan (design, frozen — spec-first):
        PER-TYPE TABLE (Linux/XDG-approved, bobdotrix, LOCKED 2026-10-28):
          IMAGE   jpg/png/gif/webp/svg/heic   RIGHT->viewer (+Play loop)   Granny: Open,Play  Photos
          VIDEO   mp4/mkv/mov/webm/avi        drawer "Play"->kmedia        Granny: Play       Videos
          AUDIO   mp3/wav/flac/ogg/m4a        drawer "Play"->kmedia        Granny: Play       Music
          DOC     pdf/txt/md/odt/rtf/doc      "Open" txt/md->text viewer   Granny: Open       Documents
          PKG     deb/rpm/app/appimage/flatpak drawer "Install" (#48)      Granny: —           Apps+inbox
          ARCHIVE zip/tar/gz/bz2/xz/7z/rar    drawer "Extract" (owner)     Granny: (hidden)   in-place
          FOLDER  directory                   RIGHT->navigate in           Granny: navigate in —
          OTHER   * (unknown extensions)      drawer "Open In…"            Granny: Open In…   Downloads
          owner adds (every class): Move/Copy/Rename/Delete + Archive▾ + Open In… (only where a
            REAL choice exists — never when our app is the sole handler).
          edge cases folded: font ttf/otf->PKG install; iso/img->owner Mount; sh/py->DOC Open
            (editor) + owner Execute; executable binary->owner Launch.
          logos = text type-labels for now (public-logo asset pass later, non-blocking).
        Grannyable verbs: unzip/untar -> "Extract"; zip/tar hidden from guest (owner "Compress");
              "Install" is never a Granny pick — opening a .deb/.app auto-installs.
        Role split: guest (Granny) = Open/Play for media + auto-install for packages, NO CRUD, NO
              zip/tar; owner = primary + CRUD + "Open In…" + advanced behind "More…".
        Everything has a place: canonical home per type (images->Photos, video->Videos,
              audio->Music, docs->Documents, .deb/.app->auto-install + archive to an inbox), so
              files self-organize and Granny only ever consumes.
        Open is a FLOW, not a verb (docs/law/open-flow.md): RIGHT flows in — folder->navigate,
              image->viewer, non-image->the drawer (primary first); LEFT backs out; Enter only ACTS
              (fires the focused tool, confirms a place). Image is the ONLY in-app open (the viewer);
              everything else opens in the drawer with its primary (Play/Open/Install) and Enter fires.
        SPLIT (Barticus 2026-10-28): build the verbs we OWN first — view (image viewer #44 + an
              in-app text viewer on the SAME framework, "like the viewer") + play (video/audio ->
              kmedia). INSTALL and EDIT are PLACEHOLDERS -> #48 (the kernel/brig "Smart File
              System"); the drawer shows the verb but it defers to that system. PDF has no backend
              in plain sight — route to external now, poppler/mupdf flagged as the follow-up.
              Creeds: docs/law/grannyize.md (Grannyize the surface, hide the GeekFeatures).
    done: design LOCKED 2026-10-28 (per-type table + canonical homes + guest/owner split;
          bobdotrix, Linux/XDG-approved — Barticus delegated the standards call). SCOPE (2026-10-28):
          view + play SHIPPED (commits f518de6 + 8afe797): in-app text viewer (txt/md/... open in
          the viewer, monospace, wrapped, Up/Down scrolls) + video/audio primary verb = "Play",
          routed through the WM's media_play door (kplayd over kplay.sock, docs/law/play-handoff.md)
          — music=background (kfiles stays), video=fullscreen, NEVER the kmedia wall. Guest (Granny)
          sees only Open/Play (docs/law/grannyize.md). INSTALL + EDIT remain placeholders -> #48.
          GAP: video fullscreen from kfiles (media slide closed) needs deck-level fullscreen -> #49.

46. [DONE 2026-10-28] KFILES MOVE/COPY — the LIFT (file in hand, orange until it finds a home)
    cue: next
    why: Barticus (2026-10-28): move/copy had no UX — it was a raw verb that would
         fire on Enter with no consent gate. kidulFlow is a single linear walk; a
         dual-pane source/destination is two-CFC (developer-tool energy the placecard
         killed). SPEC (frozen as docs/law/move-copy.md): the LIFT. Move/Copy doesn't
         move — it lifts the file "in hand": the right-third placecard freezes on the
         source in a warning-orange border + one-word mark, the whole kfiles walk stays
         live as the destination browser (top pills NOT locked — you may move across
         drives), green places / red drops, and a same-name collision escalates
         orange->RED as a centre-stage CFC'd takeover.
    klink: kfiles (ActionKind/openDrawer/executeAction, Files.zig lift state, Renderer
           frozen-card + red takeover), theme (RED = critical token, NEW), input law
           (arrows nav / Enter commits), harness (lift/collision/place/drop tests)
    plan (design, frozen — spec-first):
        LIFT: drawer Move/Copy -> file "in hand"; right 1/3 freezes (card + date/type/
              size) in orange chamfer border + "Moving"/"Copying" word-mark; card
              decouples from the list cursor (pins the SOURCE). Drives/Home/Settings
              stay navable; depth-gauge dots = destination path; centre list = dest
              contents. Date shows source mtime (updates only on execute).
        VERBS: green = place into current folder (Enter / remote green / green pill);
               red = drop (Esc / remote red / red pill). During lift Esc = CANCEL
               (up-a-folder is Left/BackSpace, never Esc).
        COLLISION: same-name at dest -> RED takeover (centre stage, red border, CFC'd
              Granny-readable instruction); Enter = overwrite, Esc = back.
    done: DONE 2026-10-28 (commit 49e261d, deployed sha 46ed6852). Lift state + frozen
          orange placecard (chamfer + "Moving"/"Copying" word-mark) + green place / red
          drop pills + same-name RED collision takeover, all non-destructive until green.
          Harness PASS (copy/move/drop/no-op/collision) + pixel-verified lift + collision
          renders. Deployed to /usr/local/bin/kfiles; reopen Mod4+n to eyeball live.

47. KFILES TOOLS DRAWER SHAPE — the far-right hard stop (half-split landing)
    cue: next
    why: Barticus (2026-10-28): the drawer currently "takes over the centre" (docket #30), which
         covers the file. The far-right of kidulFlow should be a HALF-SPLIT landing instead — the
         file stays visible on the LEFT half, the tools sit CFC'd in the RIGHT half (dead-centre
         at 3w/4), so Granny always sees the thing she's about to act on. CFC is scoped to the
         zone: tools centred in their half, exactly like the list is CFC'd at w/2 in its third.
    klink: kfiles (openDrawer/renderDrawer geometry), styles (CFC law, corner law: chamfer=framing
           round=interactive), landing law (Batik corners WIP — blank now, apply later)
    plan (design, frozen — spec-first):
        GEOMETRY: file (image, contain-fit) LEFT half; tools RIGHT half, CFC'd at 3w/4, same 36px
              text. Chamfer border on the tools panel; Batik corners = WIP (reserve the slots, zero
              draw, drop in later).
        NAV (input law): Up/Down focus tools, Left returns to the viewer/list, Right = hard-stop at
              the far edge, Enter fires the focused tool, Esc returns to the list.
        This REPLACES the centre-overlay drawer — the file is never covered.
    done: DEPLOYED 2026-10-28 (commit f17b3ff, sha fb2a9e46). Half-split drawer: file contain-fit
          LEFT half, tools CFC'd at 3w/4 RIGHT half (36px, same as the rest). Harness + PIL
          pixel-verified (tools centroid 1438.8 vs 1440; file 481.7 vs 480). Reopen Mod4+n to see it.

48. KERNEL + BRIGS — ship the latest kernel, no pkg manager, "Smart File System" feel
    cue: placeholder (Barticus "has an idea" — not 'next' yet)
    why: Barticus (2026-10-28): we don't ship an "Arch kernel"; we ship the LATEST Linux kernel —
         our own build, unnamed, "pure as we need it to function". No package manager of our own:
         we just BUILD packages. The user brings their own deb/fedora/arch packages on their drives;
         the brigs let what won't run on the new kernel FALL BACK to an older one (we keep old
         kernels around for the brigs). The whole thing must APPEAR like a Smart File System — files
         self-organize, installs happen behind the scenes, and the user only ever consumes.
    klink: kushd/knetd (the brig, kernel fallback), kfiles (Install verb + auto-place -> hooks here),
           kernel build (our own toolchain, no distro kernel), package build pipeline
    plan (placeholder — to flesh out with Barticus):
        KERNEL: ship the latest upstream Linux, our own minimal config, no distro branding/name.
        PACKAGES: no pkg manager — we build what we ship; user-supplied deb/fedora/arch packages
              install through the brig (seated, caps-managed, verify-first — no auto-install without
              signature verify, docs/law/open-flow security note).
        BRIG FALLBACK: a package that won't run on the new kernel falls back to an older kernel in
              a brig; the user sees ONE consistent Smart File System, not a kernel matrix.
        KFILES HOOK: the drawer's "Install" verb + "everything has a place" (auto-place) are the
              user-facing surface of this system — they stay placeholders in #45 until this lands.
    done: TBD — separate docket because "we'll need to be really smart to make it appear like a
          Smart File System". Placeholder only.

49. VIDEO FULLSCREEN FROM ANY SLIDE — deck-level video mode (the play-handoff gap)
    cue: not 'next' yet (WM slice, VM-proven first)
    why: Barticus (2026-10-28, the Klinks): "for videos it plays & drops back to kfiles 'NOT kmedia'".
         kfiles "Play" now routes through media_play (docs/law/play-handoff.md), but media_play
         fullscreens ONLY while the media slide is open (server.zig: o.media_slide.isOpen()). From
         kfiles (media slide closed) a video would play audio-only. Fullscreen must become a
         DECK-LEVEL video mode (curtain + placeKplayWindow pins kplayd's surface by app_id
         com.kidul.kplay), not anchored to the media slide.
    klink: kfiles (Play verb), KidulWM (deck-level videoFullscreen + host surface), kplayd (surface
           owner, app_id com.kidul.kplay)
    plan:
        - WM: make videoFullscreenEnter work from ANY focused slide (deck-level), not only the media
          slide; spawn the compositor-owned host surface for kplayd's video surface.
        - Land-on-title refinement: when kfiles+kmedia share a library identity, Play on a library
          title lands the player on it (now-playing + art); else just play.
        - VM-prove FIRST (the playback seam has a long crash/wedge history — see kmedia skill), then
          deploy.
    done: gap recorded in docs/law/play-handoff.md; music (background) works NOW, video fullscreen
          from kfiles is the open slice.

50. AIG 0.17.0 RE-BASE + HOUSE MIGRATION — one toolchain, "take over at 17"
    cue: next
    why: Barticus (2026-10-28): ghostty was the last foreign-zig holdout. khostty
         (docket #18) needs Zig 0.17.0 (ghostty 1.4.0 targets it), but aig + the
         whole house build on 0.16.0. Barticus: "0.17.0 is where we take over" —
         fork number 17. One toolchain ends the version sprawl.
         Found: 17 Zig projects; none import the aig a/ namespace yet, so the code
         migration is pure "compile on 0.17.0". First breakages: std.process.EnvMap
         -> Environ, std.Build.args removed, process.args -> process.Args.
         (main() !void still works — no main-signature migration.)
    klink: aig (compiler), khostty (#18), all 15 app repos
    plan:
        - Toolchain: /home/dad/dev/tools/zig-0.17.0 (official, sha-verified) as the
          interim; aig re-based to 0.17.0 as the owned toolchain (separate track).
        - Migrate 15 repos (build -> fix -> iterate) via parallel subagents.
        - khostty milestone 1 DONE: ghostty 1.4.0 core builds clean (app-runtime=none
          -> libghostty-vt, no GTK/GL/exe).
    state: MIGRATION DONE 2026-10-28 — 14/15 repos migrated+committed (signed); kiduldm
           = stale duplicate (skipped — authoritative DM lives in KidulWM/src/dm). 
           AIG RE-BASE DONE 2026-10-28 — aig 0.17.1 builds (LLVM-enabled), reports
           "0.17.1-dev.3+55c57cb4f". a/ namespace re-applied; version bumped 0.17.0→0.17.1
           (fork guard lives in BOTH CMakeLists.txt + build.zig zig_version). 0002 LLD
           .sframe workaround = OBSOLETE (0.17's rewritten linker links glibc 2.44 libc
           clean; verified). aig commits: 8f2bc67f89 (re-base+a/), ad6b7d581e (ver),
           55c57cb4f8 (build.zig ver), b66e8f0cd1 (patches/SERIES+BUILD-AIG.md carried over).
           aig branch: aig-0.17.0 (NOT merged to main). Binary: /home/dad/dev/aig/zig-out/bin/zig
           (0.17.1-dev.3+55c57cb4f). Drop-in VERIFIED: kfiles + libc test build clean under aig.
           COMPLETE 2026-10-29 (bobdotrix, "next >>> gsi"): all three remaining items done.
           PUSH: 14 migration repos pushed to Codeberg (12 existing remotes + kweather +
           kvaultd created via API as private, default main). aig-0.17.0 branch pushed
           (b66e8f0cd1, NOT merged to main — separate track). All 14 ahead=0.
           TOOLCHAIN SWAP: /usr/local/bin/zig -> symlink /home/dad/dev/tools/zig-0.17.0/zig
           (0.17.0 official interim, sha 7c61539a…). Pacman /usr/bin/zig (0.16.0) UNTOUCHED;
           revert = `rm /usr/local/bin/zig`. All 14 repos build clean under 0.17.0.
           VM-PROVE: KidulWM cb643e7 ReleaseSafe built under 0.17.0 (8.3MB), deployed to
           ksd-reset /usr/local/bin/kidulwm, boots clean (NRestarts=0), Virtual-1 1920x1080,
           bootcheck OK, IPC get_layout/get_windows OK, deck renders (sha 777c008a… matched).
           (wallpaper "CairoError" warning = pre-existing since Sep-19, NOT a migration bug.)
           NEXT TRACK (not #50): aig 0.17.1 -> daily toolchain (VM-prove KidulWM under aig,
           drop-in verify all repos, merge aig-0.17.0 to main) — separate follow-on.
           Commits (batch 1): kfiles d2a2116, KidulWM cb643e7, kmedia 6d0a38c,
           kidul-browser 1504cf2, kboot a23b702, kushd 310416d, ksound e2be2b6,
           knetd 1093cc8, kbrain 52847e1, kcell de08fe5.
           (batch 2): kweather cc0d0e1, ksignals bce661d, kvaultd f19425a,
           kslide-template 1911945.

51. KAWUNG ORNAMENT + KFILES SVG THUMBNAILS (LATER — time filler, parked)
    cue: ksd
    why: batik Kawung motif was sketched 2026-10-29 as time filler while the
         khostty M2a+b build ran. Barticus's live spec: 4 petals only (no
         squares, no centre dot), 13 dots per petal (not 8), petals in the
         border colour #696555, dots TRANSPARENT ("NO colour"), one flower per
         corner. Plus a separate kfiles gap noticed in passing: .svg files do
         not render thumbnails in kfiles ("if we can make them show").
    klink: khostty (#18, CFC chrome / corner art), kfiles (#43 thumbnail
           decode — SVG not in the decode set), KSD theme tokens (#38)
    done: the 4-petal/13-dot kawung drawn natively in cairo (two beziers per
          petal + 13 punched dots) for khostty/kfiles chrome; AND kfiles
          renders .svg thumbnails. Neither is a khostty milestone — parked.
    state: SKETCHED ONLY. kawung.svg / kawung-corner.svg on disk under
           design/kawung/ (untracked) hold the OLD 8-dot checkerboard version —
           Barticus's 13-dot correction never landed (write blocked at session
           end). SVG-thumbnail gap untouched.

52. KLIPD — the klipboard organ (permissioned, app-scoped, default-deny)
    cue: next
    why: Wayland has no central clipboard and no PRIMARY. ktty (#18) owns the
         selection + highlight + the middle-click gesture; klipd is the single
         clipboard AUTHORITY — one chokepoint every copy/paste crosses, identity
         from SO_PEERCRED -> /proc/<pid>/exe (kernel truth, never a wire claim),
         policy default-deny. Law: docs/law/klipboard.md (LOCKED). Barticus:
         "best security by default, but don't stop the user being stupid." Money:
         FREE, GPL — never closing it.
    klink: ktty (selection + middle-click + apprt client klip.zig), kushd (cues
           klipd — a SHARE HOUSE organ, same class as kplayd), crypto (identity/
           muster + kidulKey grant approval), knetd/brig (VM bridge), KidulWM
           (wlr-data-control + settings-slide grant surface)
    done: house apps copy/paste with per-app, per-direction grants (read=paste,
          write=copy) managed in a settings slide, kidulKey-tap approved, cross-
          VM only on request; at-rest encrypted; purge-on-demand.
    state: v0.1 DONE 2026-10-31 (klipd c328075: socket + SO_PEERCRED identity +
           in-RAM store + same-app read-back policy; ktty wiring 7665b47).
           v0.2 DONE 2026-10-31 (klipd b4380bc: two slots .standard + .primary;
           ktty 7685719: the middle-click gem — ghostty's core calls it
           `.selection`, the apprt maps it to klipd's "primary" slot;
           copy-on-select=primary + middle-click-action=primary-paste, both
           Linux defaults, NO config override needed). Barticus CONFIRMED LIVE:
           Ctrl+Shift+C/V + drag-select highlight + middle-click all work.
           OPEN QUESTIONS (Barticus, 2026-10-31 — settle before the next cut):
             (a) right-click CONTEXT DROPDOWN for mouse users — "what do they
                 normally have? maybe copy/paste/move? not sure." Decide the menu
                 items, then wire ktty's right-click surface (CFC'd).
             (b) RETENTION — SETTLED 2026-10-31 (Barticus): RAM-only, replace-on-
                 klip, gone on logout; no vault, no history-by-default (law Q.I).
           NEXT BUILD (bobdotrix's order):
             v0.3a COMPOSITOR DONE + PROVEN 2026-10-31 (KidulWM dc480d8 + 3b51e26,
                 both pushed): server.zig exposes ext_data_control_manager_v1 (v1)
                 + zwp_primary_selection_device_manager_v1 AND forwards
                 request_set_selection/request_set_primary_selection to
                 wlr_seat_set_selection/set_primary_selection. Protocol LOCKED in
                 klipboard.md: ext-data-control-v1, NOT the deprecated zwlr
                 (wlroots 0.20 ships both; zwlr is legacy). NOTE: dc480d8 (globals
                 only) was NOT enough — without the request_set_selection handler
                 every clipboard op no-op'd; 3b51e26 is the real fix. GSI.
             v0.3b KLIPD CLIENT DONE + PROVEN 2026-10-31 (klipd f3040a4, on
                 Codeberg kidulwm/klipd): klipd owns the seat's standard+primary
                 selections via ext-data-control-v1 (translate-C + scanner,
                 kslide-template pattern); foreign copy -> device 'selection' ->
                 offer.receive -> slot -> re-own; foreign paste -> source 'send'
                 -> write slot. VM-proven end-to-end on ksd-reset (copy "world" ->
                 paste "world"; house set "hello" -> paste "hello"). Degrades to
                 socket-only with no compositor. Foreign copies tagged owner
                 "foreign" until the grant engine.
             v0.4a IDENTITY RELAY DONE + PROVEN 2026-10-31 (KidulWM 59eaf3c +
                 klipd 0597618, both pushed): compositor resolves the focused
                 surface's app_id at request_set_selection and relays
                 `seat-set <slot> <app_id>` over klip.sock; klipd tags foreign
                 copies with the real app_id (was "foreign"). VM-proven
                 (foreign.test -> "foreign copy -> foreign.test"). Owner-class
                 still "host". NOTE: exposed a PRE-EXISTING KidulWM crash —
                 focused window destroy trips a wlroots request_fullscreen
                 assertion and ABORTS the compositor; needs a separate fix.
             NEXT: v0.4b input-trust enforcement + the automated-path grant
                 table (deny any read with no trusted input driving it) — the
                 primary wall per Barticus's ruling; then the pillsBar surface
                 (its own law), VM bridge + at-rest + muster binding.

53. KIDULKEY — the signing root / trust anchor (BORN 2026-10-31)
    cue: next
    why: the key that certifies everything — muster identity, OMEMO trust
         bootstrap, clipboard grants, the boot ladder, owner drive unlock.
         Hardware ARRIVED + CONFIRMED: Nordic nRF52840 USB dongle (PCA10059,
         1915:522a, serial C5F4C6F86C814ECA, currently the factory Zephyr
         BLE-sniffer at /dev/ttyACM0) — the exact board crypto.md names the
         provisional kidulKey. klipd v0.4b (input-trust wall) and v0.4d (grant
         tap) both need it; it is ALSO the prototype for the future SYSTEM key
         (same key, similar setup — good prep).
    klink: crypto.md (signing root, WYSIWYS ledger #2, two-key rule), klipd
           (input-trust device-proof + grant approval), kushd (seat admits
           devices by proof), vault (cold), muster (identity), kboot (user boot
           ladder), kfiles (owner drive unlock), kbrain (personal scope)
    done: TWO keys present + confirmed working (sign + tap, unforgeable Ed25519
          device-proof), with a PASSWORD BACKUP kept in place until both are
          proven live — we never lock ourselves out of our own tests.
    state: SAFETY RULE (Barticus, LOCKED): we are the guinea pigs — hold a
           PASSWORD backup as the escape hatch until the two-key setup is
           confirmed working. Do NOT brick our own test rig.
           BUILD ORDER (incremental, bobdotrix):
             1. Freeze the kidulKey spec as law (first job: what it signs;
                the two-key + WYSIWYS rulings) BEFORE any firmware. [DONE 2026-10-31]
             2. Install the NCS/Zephyr toolchain (none present yet — multi-GB). [DONE 2026-11-01]
             3. Firmware #1: USB HID presence + tap (no signing) — the seam. [DONE + VERIFIED]
             4. Firmware #2: Ed25519 device-proof (unforgeable) — the truth.
                [DONE + VERIFIED 2026-11-01 — flashed via DFU, tap-signed a host nonce,
                Ed25519 sig verified by host; device pubkey 20a6b571...aabe; repo
                kidulwm/kidulkey]
             5. Wire kushd/seat to admit devices by that proof (input-trust).
           Hardware: nRF52840 = Cortex-M4F + CC310 crypto cell (HW Ed25519/
           ECDH/AES/SHA) + HW RNG (key born on-die) + BUTTON1 (tap) + USB.
           Reflash over the sniffer firmware. Multi-session — no one-shot.
           STEP 1 DONE + LOCKED (2026-10-31, Barticus "lock & load"): law at
           docs/law/kidulkey.md v2 — KEY FAMILY (ROOT cold / SYSTEM resident /
           PERSONAL fingerprint) + what-it-signs by tier + two-key + WYSIWYS +
           pair-for-life + tidy-up/zeroize + key/salt residence + personal
           shell (dual-computer keyboard, HD = encrypted networked drive,
           screen disposable).
           STEP 2 DONE (2026-11-01): NCS/Zephyr toolchain installed + PROVEN
           (hello_world builds for nrf52840dongle/nrf52840; SDK source pulled
           from GitHub via west — Nordic CDN flaky through Mullvad).
           STEP 3 DONE + VERIFIED (2026-11-01): firmware #1 USB HID keyboard +
           tap flashed + verified (BUTTON1 → NUMLOCK; host LED toggles,
           mirrored to dongle RGB).
           STEP 4 DONE + VERIFIED (2026-11-01): firmware #2 Ed25519 device-proof
           — spec LOCKED at docs/law/device-proof.md. Built (114KB flash / 42KB
           RAM, cc3xx + Oberon), DFU-flashed, full chain proven: host-minted
           nonce → BUTTON1 tap (consent) → Ed25519 sig → host VERIFY: OK.
           Persistence proven: unplug → same pubkey 20a6b571...aabe (vault
           round-trip holds — seed minted on-die, AES-CCM-encrypted under a
           FICR-device-id KEK, written to flash, decrypted back on power-cycle).
           Source at repo kidulwm/kidulkey (Codeberg, private). Honest limit:
           FICR-KEK, not HUK/FPROTECT (dongle's top flash is full, nRF5
           bootloader owns it); SE050 closes physical-clone in production.
           NOW ON: step 5 BUILT 2026-11-01 (slices 1-3) + gate PROVEN LIVE
           (tap → TRUSTED); PARKED behind #54 (TV m.2 build). Remaining:
           VM-seat functional proof + PIN-fallback slice + /sys/authorized (deferred).
           OPEN PONDER (Barticus, 2026-11-01): owner/master-key + space-
           allocation hierarchy — captured OPEN in kidulkey.md.
           HARDWARE SOURCING: fast-half app-SoC WiFi6/7+M.2; Nordic nRF for
           kidulKey/BLE; ESP32s in hand for keyboard testing.

54. BUILD TV m.2 — real kboot→kushd→kidulwm boot on the 980 Pro (BORN 2026-11-01)
    cue: next
    why: the input-trust gate is proven live (tap→TRUSTED); the next proof is the
         REAL boot — kboot as PID 1, zero systemd, on the actual TV hardware. The
         bench (ksd-reset) runs systemd, so only a real drive boot proves the
         ladder. Drive = Samsung 980 Pro 1TB NVMe (nvme1n1) — the only 1TB in
         the machine, already slotted (was the stale Oct-2024 spare); Barticus
         BIOS-swap boot-tests in-and-out).
    klink: kboot (init, forks knetd+kushd), kushd (seats kidulwm/klipd/kmedia),
           kidulwm (compositor), klipd, kmedia (front-end), input-trust gate
           (seatTrusted), vault (LATER — not this boot)
    done: the miniPC cold-boots to the kidulwm deck with init=kboot and zero
          systemd, kushd seats klipd+kmedia, klipd answers its socket — BIOS-swap
          proven on the host first, then a miniPC cold-boot.
    state: BUILD ORDER (incremental, bobdotrix):
             1. PREREQ — close the input-trust "missing verdict" gap. [DONE 2026-11-01]
                kushd writes "UNTRUSTED" at startup (verdict never MISSING in the real
                boot; commit 1afd1dc) + kidulwm bench override KIDULWM_INPUT_GATE=off
                (commit 0fd0d16). [slice-3 smoke-test finding]
                FOLLOW-UP: kushd only fires the gate on a netlink "add" event — a dongle
                ALREADY plugged at boot (the normal case) fires no add, so the verdict
                stays UNTRUSTED until a replug. Needs a startup scan for a pre-existing
                dongle + device-node handling in the kboot boot (udev is absent there).
             2. Prep the 980 Pro. [DONE 2026-11-01] Fresh GPT: p1 ESP vfat 1G
                (UUID E7E6-3652) + p2 root ext4 930G (UUID 89bf75b0). Old "Ruby"
                Proxmox install wiped (sgdisk --zap-all + Barticus mkfs).
             3. Lay the ksd-boot image (rootfs assembly + limine). [DONE 2026-11-09]
                BOOT CHAIN (recon 2026-11-01): firmware -> limine(Boot0003) ->
                kernel init=/usr/local/bin/kboot -> kboot (PID 1: mounts proc/sys/
                dev/devpts/shm/run/tmp, remounts /) -> forks kmodd (module loader,
                class "tv"=baked drivers) -> knetd + getty(ttyS0) -> kushd (usher,
                reads bill.kush, seats kidulwm/klipd/kmedia/kplayd).
                Binary paths all /usr/local/bin/{kboot,kmodd,kushd,knetd,kidulwm,
                klipd,kmedia,kplayd} + /bin/bash. NO systemd (kboot is PID 1) —
                assemble the rootfs by hand (copy binaries + ldd deps + minimal
                /etc), no pacstrap. Kernel = host's CachyOS kernel + /lib/modules
                (i915/iwlwifi present).
                [SYSTEM LAID 2026-11-01] rootfs on p2: 15 KSD bins + seatd/pipewire/
                wireplumber/bash + 175 libs + linker + usrmerge + /etc (passwd,
                group, bill, seat, pubkey, hostname). PROVEN: chroot resolves kboot
                + kidulwm deps. REMAINING: build the KSD-tuned kernel (bake i915/
                iwlwifi + devtmpfs + ext4/vfat + DRM/KMS/input, strip the fat), then
                limine install + cfg + UEFI entry, first boot.
                KERNEL DECISION (Barticus 2026-11-01): build our own tuned kernel —
                upstream source + host .config, bake the drivers, drop modules,
                "tiny but powerful", no perf sacrificed. Proves how minimal we can
                go on known Intel before we carry the same approach to prod hw.
                FOLLOW-UPS: bill fixed kidulwm-seat -> kidulwm (bench scaffolding
                dropped). [PRE-BOOT OBSERVABILITY 2026-11-09] kboot/kmodd/kushd
                logs moved /tmp -> /var/log (persistent ext4; /tmp was tmpfs=RAM
                so they died on power-off). kboot now chowns /dev/dri->video,
                /dev/input->input, /dev/snd->audio (0660) right after devtmpfs
                mount — the non-root seat (kidul: groups video/input/audio/
                render) can open DRM/input with zero udev. Binaries rebuilt
                ReleaseSafe (were Debug). Remaining no-udev gap: dynamic devrules
                (this is the static chown only). Kernel log drain added:
                forkLogDrain() streams /dev/kmsg -> /var/log/kernel.log (fsync
                per record so the panic tail survives; /dev/kmsg replays the
                full ring buffer from boot on first read). All four logs now
                persist: kernel.log + kboot.log + kmodd.log + kushd*.log.
                [KERNEL DROPPED 2026-11-09] tuned kernel built (bzImage 7.2.14,
                baked i915/iwlwifi/devtmpfs/ext4/vfat/DRM-KMS/input, modules dropped),
                sha256 86af7eb2… -> ESP/vmlinuz-ksd. Limine 12.9 UEFI: fallback
                EFI/BOOT/BOOTX64.EFI + EFI/limine/limine_x64.efi + /limine.conf.
             4. UEFI boot entry. [DONE 2026-11-09] Boot0001 "KSD" ->
                \EFI\limine\limine_x64.efi on nvme1n1p1 (GPT GUID 618683A9). Boot
                order: 0003 (host limine) first, KSD second — host stays default,
                KSD is a BIOS-swap / boot-menu pick.
                [FIRST BOOT PANIC 2026-11-09] HOST boot-test panicked (blue screen
                = CONFIG_DRM_PANIC blue bg, CONFIG_PANIC_TIMEOUT=0 so it hangs).
                Root cause: CONFIG_VMD=m, but this Tiger Lake host (i7-11800H) has
                Intel RST VMD enabled — BOTH NVMe (incl. 980 Pro nvme1n1) sit
                behind VMD (domain 10000:xx), invisible without CONFIG_VMD=y. No
                initrd + kmodd(tv)=zero modules => vmd never loads => root=UUID
                unmountable => "Unable to mount root fs" panic. FIX: CONFIG_VMD=y,
                rebuilt bzImage sha 8cd5e615 -> ESP/vmlinuz-ksd (old 86af7eb2
                saved vmlinuz-ksd.bak-novmd). Kernel was tuned for miniPC (gen
                9/10, no VMD) — host is 11th gen, a clean hw mismatch.
                NEXT after VMD: firmware TOO LATE — /usr/lib/firmware HAS iwlwifi
                .ucode + i915 DMC, but baked drivers probe BEFORE root mounts (no
                initramfs) so iwlwifi logs 'no suitable firmware found' + i915 DMC
                ENOENT (wifi dead, i915 runtime-PM off). Fix at kernel build:
                CONFIG_EXTRA_FIRMWARE (bake .ucode/.bin into vmlinuz, matching the
                baked-drivers stance), or ship the drivers =m.
             5. BIOS-swap boot-test ON THE HOST first, then move to the miniPC and
                cold-boot there.
                [HOST BOOT-TEST 2026-11-09] ladder RUNS (kboot PID-1 -> kmodd(tv) ->
                knetd+getty+logdrain+kushd -> seatd+kidulwm+ksound, zero systemd,
                logs persist to /var/log) but the deck never renders. TWO MORE
                blockers beyond firmware, both rootfs-level (the rootfs-assembly
                recipe now covers both): (1) kidulwm crash-loops — Mesa userspace
                MISSING (ldd copies only the GLVND stubs; iris_dri.so + libGLX_mesa
                + libEGL_mesa + libvulkan_intel are dlopen'd, not DT_NEEDED) ->
                'EGL_EXT_platform_base not supported' / RendererCreateFailed.
                (2) mouth getty crash-loops on /dev/ttyS0 (no 8250 UART on this
                laptop; console is tty0/fbcon) -> needs a VT fallback. knetd forks
                clean and is NOT the blocker.
                [MESA FIXED 2026-11-09] Mesa runtime closure copied onto KSD-root
                (iris + libgallium + libGLX/EGL_mesa + libvulkan_intel + full
                transitive closure — libLLVM, xcb family, libdrm_intel/amdgpu,
                SPIRV-Tools etc., 14 libs; chroot-ldd verified clean). Ready to
                re-boot-test the deck. Firmware (kernel) + mouth (kboot) still open.
                [KIDULWM SEGFAULT FIXED 2026-11-10] after Mesa closure, kidulwm
                crash-looped on a use-after-free segfault (0x0) in Environ.getPosix
                (main.zig:41). Root cause: Server.init -> applyTitleBarEnvironment ->
                setenv() reallocates libc's environ VECTOR; Init.Minimal.environ is a
                snapshot of that vector, so getPosix() after the realloc reads freed
                heap (NOT a null environ — kushd minted XDG_RUNTIME_DIR fine). FIX:
                read all env ONCE before Server.init; XDG_RUNTIME_DIR now REQUIRED.
                Commits 07cbfc8 (unsetenv WAYLAND_DISPLAY, DRM-not-nested — recovered
                pre-existing dirty) + bafe895 (the read-once fix). Built ReleaseSafe,
                deployed /mnt/ksd/usr/local/bin/kidulwm (stamp bafe895). OLD cb643e7
                not backed up on disk — recoverable from git. REBOOT-TEST PENDING.
                FORK FLAG CLEARED 2026-11-10: the kboot logdrain/devRules/log-path work
                + kushd log-path work are COMMITTED (kboot a7d513f, kushd 68a102d, signed
                B&B). Already built+deployed — the Nov 9 binaries carry it (kernel.log
                persists via forkLogDrain, devRules chowns /dev/dri|input|snd, all logs
                at /var/log). No rebuild needed before flip.
               MILESTONE (Barticus 2026-11-01): when the minimal KSD boot pulls
               off, the "kidulwm" name retires and the system is born "ksd".
           HARDWARE (miniPC = the TV): older Intel i5 (gen 9 or 10 — CONFIRM exact
           model on boot), Intel UHD 630 iGPU (i915+KMS), Intel AX2xx wifi (one gen
           before Killer; CONFIRM model — iwlwifi), 1TB Samsung 980 Pro NVMe (nvme1n1).
           Dev display = Kogan 4K (EDID KGN; panel spec docs/design/panel-spec.draft.md).
           KNOWN GAPS (NOT this boot): vault still v0.1 systemd-wired (kboot must
           fork it as cold foundation — LATER); roster/OMEMO is law+firmware, not
           wired to knetd/krouter yet. This boot proves the LADDER only; vault +
           roster are the next boots after it.

55. [LATER] BOB-OVERLAY — firstMate everywhere (replaces the bobPI app)
    cue: (later — post-v1.0; fires on 'next' after the boot/vault/roster ladder)
    why: the Captain needs his firstMate on every surface, not locked to one
         app. The bobPI app (kbrain-ui — kbrain/src/ui/Renderer.zig) becomes an
         OVERLAY Bob: summoned on ANY slide by the help button, voice-to-text
         from the remote, face + reply over the slide you're on. Drops the app's
         credit/token-usage (left) and the LLM picker (right) — scaffolding, not
         the product. One of the FINAL jobs, deliberately the back of the list.
    klink: kbrain-ui (bobPI, the app it replaces), kbrain (the decipherer),
           KEYE (the eye), kidulwm (overlay/glass tree — the face drops from the
           top edge and parks), grannyize.md + styles.md (CFC text, Granny font),
           granny-silence-law (subtle, never a nag)
    done: on any slide the help button summons Bob: the face drops in from the
          top and parks at the top edge; the reply is CFC'd text on a TRANSPARENT
          background so the slide stays visible behind it (Granny keeps the
          thread of what she was talking about), Granny-sized CFC'd. A settings
          button swaps the LLM (local H200 vs networked) — no token credit, no
          right-side model picker. Same eyes/nose + text as today, but an
          overlay, not an app.

56. [DEFERRED] SLIDEDECK FOLLOWS THE GLOBAL PILL BAR — the deck as a projection
    cue: ksd (fires on 'next' AFTER C5 + the global-bar cut — NOT before)
    why: Barticus 2026-11-11 ("the potential HUGE change, needs real thought").
         If the deck's left/right BECOMES left/right on the global pill bar (at
         the depth of the last entry into that app, per session), the deck stops
         needing its own ordering logic — it inherits order from the bar. That
         deletes an entire category of "arrange windows" and turns a WM-with-
         launcher into a spatial app navigator. OPEN QUESTIONS carried into this
         docket (Barticus, same day):
           Q1 (vertical)  RULED 2026-11-11 (GSI): up/down = instances of the SAME
                          app, stacked DETERMINISTICALLY below the first. Column =
                          app identity; every multiple opens BELOW the primary
                          instance and takes focus — NOT to the right like a new
                          slide. "Smart placement" = explainable logic: position
                          is a function of app identity + instance count, so it is
                          predictable and never free-form history. (Barticus: a
                          free-form vertical axis would lose him; the permanent
                          order is what makes it learnable.) Still a 2D grid —
                          peeks need up/down neighbours. Sub-details for the
                          design doc, NOT blocking: stack order within a column
                          (creation vs last-focused) + what closing the primary
                          does to the column.
           Q2 (restore)   who owns per-app "depth of last entry" (session memory)?
                          Deck? kushd? Needs a home + a law clause, not an
                          assumption. Browser-style tab restore, per app.
           Q3 (order)     derived order (deck = bar order, no free-form) vs
                          user-editable bar order? Different cuts.
           Q4 (non-apps)  dialogs, popups, dm login, fullscreen video — where do
                          they live in the projected model? (fullscreen.md already
                          says fullscreen is a MODE, not a position.)
    klink: slide-process.md (deck ownership), layout.zig (deck order/peeks),
           landing.md (ONE landing becomes a property of the projection), the
           global-pill-bar surface (chrome.md), input law (INPUT LAW ↑↓/←→/Enter),
           styles.md (CFC), fullscreen.md (non-app surfaces)
    done: (DEFERRED — Q1 RULED 2026-11-11; Q2-Q4 still open. First step when
          un-parked: write docs/design/ deck-follows-bar.md carrying the Q1
          ruling + Q2-Q4 as gated decisions, not guessed answers.)

57. THE CORRECT BASE — the settings app IS the wall; the key exchange fires from inside it (BORN 2026-11-13, re-framed same day)
    cue: next
    why: Barticus 2026-11-13: "how does the user access anything to warrant a key
         verification? We need the wall / user settings app for the user to be
         able to do anything at all. The best security in the world 'because it
         can't be found' is not what I'm after." Security-by-invisibility is
         explicitly REJECTED — the surface must be visible. The key exchange is
         activated when the user opens their "person" (access required), from the
         People button on the 3-button landing (Browser / Public Library / People
         — c5-decoupling.md: "People is NOT media, it is the mesh, a separate
         docket"). So the settings app is NOT a distant "later tentacle" — it is
         the wall the key exchange hangs off, and the two build as ONE slice, not
         mechanism-first-surface-last.
         THE KIDULKEY IS "A KEY FOR EVERYTHING" (Barticus 2026-11-13): one key
         verifies the user across EVERY surface — buying media / accessing the
         account (the media shop + anything else we sell), the kweb 5-phones-per-
         TV roster (crypto.md role ∈ {TV, child-1..5, guest, adult, NAS, remote}),
         opening "person" in settings, and using the keyboard. They are the SAME
         verification resolving to the ONE roster (kidulkey.md: "every admit-by-
         proof resolves to the ONE signed roster"; crypto.md §One substrate, three
         consumers). Input-trust is only the FIRST consumer (hardware today); the
         settings app "person" is the first user-VISIBLE one. The "crossing over"
         Barticus saw is the design, not a confusion.
         THE SETTINGS APP IS A NORMAL APP: opened by a keybind now (exactly like
         ktty = Mod4+y today); it rides the global pill bar later, in the SAME
         cut that attaches every other app (CFC top+2 = shared MainPillBar, a
         projection over kushd's seating plan — klip-grant-engine.draft.md). No
         bespoke surface, no special casing.
         THE BASE still stands (three legs, all LAW):
           immutable root  partitions.md (SYSTEM dm-verity / USER key-gated) — not built
           public face     public-seat.md — substantially done (boot lands public uid
                           1001, media in /home/public/Media, keybinds load from user config)
           keyed access    public-seat.md §Owner escalation — NOT built; fires from the
                           settings app's "person" (this docket).
    klink: kidulKey (Tier-2 proof, device-registry.draft.md — roster/kpax as the
           WHO), kid.md (LAW 2026-11-13: kID = the kidul identification —
           deny-by-default, one key, one roster, file-by-file; the umbrella that
           ties crypto/kidulkey/identity/input-trust/verified-boot together),
           kushd (re-seat the session on proof — re-mint, NOT a seatUid()
           tweak), kidulwm (landing reveals full roster; the app keybind), the
           People button (landing 3-button, c5-decoupling.md "separate docket"),
           public-seat.md (owner uid 1002 random-hash name, public uid 1001),
           profiles.md ("the settings app owns profiles" — user-add + profile
           create/edit/delete land here), partitions.md (USER partition = the
           personal layer the owner's key casts), cold-storage.md (vault stays
           cold, keyed by kidulKey, NOT the roster's home), the global pill bar
           (CFC top+2 — the LATER shared cut, not a prerequisite)
    done: a keybind opens the settings app; inside it, opening "person" (access
          required) triggers the kidulKey proof -> kushd re-seats the public
          session as owner -> kidulwm landing reveals the full roster (admin
          access via the key, no sudo binary, no password). The settings app
          later rides the global pill bar in the same cut as every other app.
    state: NOT STARTED. Sequenced AFTER the input-trust re-boot-test (#54's
           remaining) and the Tier-2 crypto proof wiring (device-registry.draft.md
           build order slices 2-4). Order: (1) re-boot-test today's input-trust
           deploy; (2) Tier-2 crypto proof -> roster (device-registry); (3) THIS
           docket — the settings app (keybind) + "person" key exchange as one
           slice (kushd re-seat on proof); (4) the global pill bar cut attaches
           the settings app with every other app — a shared, separate cut.

58. OUR PACMAN — the NATIVE store (libalpm engine + kidulkey-signed repo), with iLoveCandy (first cut = base toolchain + fastfetch)
    cue: ksd
    why: ktty is ALIVE (2026-11-14 — opens/closes clean, steady 512MB) but its shell
         is BARE: the KSD rootfs carries exactly 7 binaries (bash, sh, htop, seatd,
         pipewire, pipewire-pulse, wireplumber). No ls/cat/grep/sed/awk/find/lsblk/
         mount/ps, no busybox, no pacman. "command not found" is MISSING-not-blocked
         (nothing filters exec; the input-trust gate is input devices, not process
         spawn). ktty can't even ls until we can put packages on KSD repeatably.
         Barticus (2026-11-14): "we need our version of pacman & iLoveCandy" — the
         chomping progress treat that walks the download — then install everything
         OUR way through it, fastfetch first as the test run.
         ALIGNS WITH distribution.md (LOCKED 2026-11-10): "our pacman" IS the NATIVE
         store — libalpm engine + kidulkey-signed repo (ruling C: reuse pacman's
         .db + .pkg.tar.zst under our key). iLoveCandy is libalpm's OWN progress
         callback (Arch's ILoveCandy config merely turns it on) — the chomper comes
         free with the engine. It is the ONLY package manager we build, for NATIVE
         KSD apps, shaped as a tentacle (an app, ruling B) and Grannyized (Install
         verb, never a CLI). "Nothing installable touches /" — it installs to the
         WRITABLE layer (fs-verity/IMA, verified-boot.md), never the immutable root.
         FOREIGN distros (Debian/Rocky) are NOT our pacman — they run in a CELL
         (pen/brig) where their OWN apt/dnf works inside the cage (distribution.md).
    klink: distribution.md (NATIVE store = libalpm engine + kidulkey-signed repo,
           ruling C), profiles.md (profile -> cell type -> package manager),
           verified-boot.md (writable layer fs-verity/IMA), kidulkey.md (signing
           root), #48 (kernel+brigs, foreign-in-cell), ktty (#18 — the bare shell
           that needs coreutils), ksd-golden image repo
    done: the NATIVE store is live as a Grannyized tentacle — libalpm engine +
          kidulkey-signed repo — and its FIRST package set (coreutils + util-linux
          + procps + findutils + fastfetch) installs to the WRITABLE layer behind
          the iLoveCandy chomper, after which ls/cat/grep/lsblk/ps/find work in the
          owner's ktty and fastfetch renders a bare "Linux" line (no /etc/os-release
          = pure linux, nobody the wiser). "Nothing installable touches /."
    state: NOT STARTED. fastfetch is a trivial drop-in (2MiB installed / 675KiB
           download, deps glibc[present]+yyjson) = the ideal test run. It rides in
           PARALLEL with #54-remaining + #57 and unblocks ktty as a real terminal
           (coreutils first). Name = Barticus's call (the store, k-named).

59. [LATER] USER PARTITIONS & ISOLATIONS — every user lives on their own key-gated partition (BORN 2026-11-14, parked 2026-11-27 — post-media-parity)
    cue: ksd   (LATER — not 'next'; parked 2026-11-27 until media front-end parity closes)
    why: (security becomes REAL) Tier-2 proof is live (slice 4, 2026-11-14), so the roster
         answers WHO across every surface. Barticus pivots the NEXT work to the platform that
         makes that WHO actually isolate data: EVERY USER = OWN PARTITION.
           - Per-user partition: each user's home is its OWN partition, key-gated behind their
             kidulKey. External & networked drives are NOT a special case — they are "just
             another partition" that hides behind the user's key. Co-owned drive = "add another
             drive to the user's key" with the internal separation the owner wants (Barry's key
             sees LESS than Bob's key on a shared drive). This is where security becomes real —
             the wrong detail must never reach the wrong hands.
           - Access granularity: per-folder is the common business ask, but we have BETTER —
             per-key / per-file (cells.md LOCKED: per-folder cells) and ship per-folder ruling as
             an OPTION. Most will use per-folder; our per-key substrate is the upgrade path.
           - OWNER = ADMIN, SUB-USERS, ATTENUATION (Barticus 2026-11-14): the TV owner IS the
             admin (Granny); in a business, the CEO. EVERY allocation — user, partition,
             permission — descends from the OWNER key. Sub-users: each department (R&D, Sales)
             administers its OWN workers + permissions without seeing the others. Ruling: EVERY
             PERMISSION HAS A CREATOR, and a creator grants a receiver only <= their own
             permission — NEVER MORE (the same monotonic-decrease law as "you can only give
             yourself less"). Johnny in Sales can never see B&B's R&D budget — the grant chain
             attenuates, never amplifies. The roster ROOT is the top creator; sub-users are a
             delegation TREE off it, each node an attenuating grant. This is the bullet-proof
             heart the partition rules must express.
           - KLIP TRANSFER = PER-CLASS AMBIENT + KEY-GATED ESCALATION (Barticus 2026-11-14): a
             cell's class + sub-profile define what it may reach freely. Same class, same
             sub-profile (pen<->pen, brig<->brig) = ambient; cross-class OR cross-sub-profile
             (Private / Progress / Play) = a dongle keypress PER-KLIP (resolved to a roster
             identity), never a broad ruling. Audit: every cross-scope klip is logged — who moved
             what where & when — in an APPEND-ONLY HASH-CHAINED log (the roster's prev-hash
             pattern) the CEO/Granny can replay; the log READ is itself an attenuating permission
             (a sub-user sees only their own scope). Same-class moves append cheaply too, so the
             audit is complete, not just the escalation events. [bobdotrix gap-fills pending gsi:
             hash-chained log, log-read attenuation, same-class append]
           - IMMUTABLE LOGS (Barticus 2026-11-14): ALL system logs — the printk drain (/dev/kmsg ->
             /var/log/kernel.log, already root-owned via kushd redirectStdio), every daemon log,
             and the klip audit — are APPEND-ONLY + HASH-CHAINED (tamper-evident), pairing the
             immutable SYSTEM base (dm-verity) with immutable EVIDENCE. Logs that grow too large
             rotate into an ENCRYPTED VAULT owned by root, decryptable ONLY by the owner
             (Granny/CEO). Read = CEO/root-level (attenuating). The tailwind: immutable base +
             immutable logs = audit-grade appliance Linux -> govs swap windblows -> the mega local
             LLM gets born on gov money.
           - kmail demand: the Nov 12-13 2026 Outlook outage (2 days, 74 countries, 100k+
             Downdetector reports; a network-capacity-upgrade fault, NOT a hack) is the proof
             people are ready for OWNED comms. kmail (our XMPP) + per-key access = the business
             story.
           - Install sizing: KSD is on a 1TB drive — work out the PROPER % split for root /
             public / per-user partitions at install (take only what root + public safely need;
             the rest is user-key-cast).
    klink: #57 THE CORRECT BASE (the settings app IS the wall — the "People" app is its
           surface; the key exchange fires from inside it), #56 (global pill bar), #58 OUR
           PACMAN (installs to the writable layer, rides parallel), kidulKey + device-registry
           .draft.md (roster/kpax = the WHO, slice 4 DONE), kid.md (LAW: one key, one roster,
           file-by-file), cells.md (per-folder cells, LOCKED), partitions.md (SYSTEM dm-verity /
           USER key-gated — the partition law to extend), profiles.md (settings app owns
           profiles: user-add + create/edit/delete), public-seat.md (owner uid 1002 / public
           uid 1001), kushd (re-seat on proof — re-mint, NOT a seatUid() tweak), crypto.md
           (role in {TV, child-1..5, guest, adult, NAS, remote}), kmail/XMPP (the business
           comms tentacle), landing 3-button (Browser / Library / People)
    done: add + delete a user AND create + remove their key-gated home partition, end-to-end
          through the People app — the owner's key casts the partition, the public seat never
          sees it, and a second key on a shared drive sees only the folders its key grants.
    state: STEP (1) DONE 2026-11-14 — partition/delegation/logs law FROZEN (commit 109a059, signed B&B,
           pushed; see CENSUS-NOTES). Cell taxonomy RE-CUT same cut: plank = cell type 3, overboard =
           discard verb; v2 re-cut same day: NO profiles — environment per-app (host/pen/brig/plank),
           glow-coded; GPB = the apps list. Build order (ORDER LOCKED
           2026-11-14, Barticus delegated to bobdotrix — SPEC BEFORE SURFACE):
           (1) [DONE 2026-11-14] FREEZE the partition rules + the DELEGATION law — extend partitions.md (SYSTEM
               dm-verity / USER key-gated -> per-user partition: created, key-gated behind the
               user's kidulKey, mounted on proof, unmounted on lock; co-owned drive = second key
               with internal separation; the install % split for root/public/user resolved HERE)
               AND freeze the owner=admin / sub-user / attenuation ruling (every permission has a
               creator; a creator grants <= their own, never more) as delegation.md, plus the
               immutable-logs ruling (append-only + hash-chained system logs + encrypted vault
               archive, read = CEO/root) as logs.md. A spec, not code — the foundation the People
               verbs and the pillsBar's "People" doorway both need.
           (2) globalPillsBar = a SLIDE in the deck (NOT a global overlay) — the home slide,
               autostarted at boot (focused on Library, fades in after the background); kushd's
               first job = seat the GPB, then rest. public: AI / Browser / Games / Library /
               People (5); owner: every installed app = its own pill, each glowing its
               environment colour (host/pen/brig/plank, environment.md); lazy-open (spawned only
               on first down-move). "up ALWAYS = home" — trees expand DOWNWARD. Peeks RETIRED to
               kgames; the title below the GPB = the focused app's generic name.
           (3) People / admin user settings app (#57's settings app) — keybind-open, "person" fires
               the kidulKey proof -> kushd re-seats public -> owner; the add/delete-user + partition
               verbs live here.
           (4) partition MECHANISM — the owner's key casts the user partition (mount on proof).
               [MOUNT HALF DONE 2026-11-17, kushd b4ff2db]: the proof->mount sequence is wired +
               rig-proven (resolve->kopen->kmount, fail-closed + rollback, crew no-op; real kopen
               OPENED a LUKS2 as its token; mount(2) SUCCESS still mkfs-gated). vault-shape RESOLVED:
               interim plain 0600 keyfile now, kidulKey-wrap -> SE050 backlog (no key-material-read
               verb needed — kushd passes the keyfile path straight to kopen).
           [carve-subvolume RE-CUT COMPLETE, 2026-11-25]: kcarve RE-CUT (62b6c50) + kalloc
           collapse (30461fe) + kmount RE-CUT (deba36a) + kushd RE-CUT (99c2d90) + free-space 2nd
           opinion (c49c724) — subvolume=home-hash, subvol= mount on the pool device, no per-user
           kopen, quota=min(data,metadata-free). DONE. NEXT: claim/carve steps 5-7.
           (5) RE-SEAT — [DESIGN FROZEN 2026-11-17, law re-seat.md 67202f5] the face = CONDUCTOR uid
               (data-blind, never a user); re-seat re-mints the USER identity (public 1001 -> owner 1002),
               face never dies. Owner PRE-PROVISIONED (uid 1002 = bee62e237cdd37a455eeafca, home-hash).
               BUILD next: (5a) the entry slide + the socket convention (spec-first) — sign-in as a deck
               slide that FREEZES the data tentacles (SIGSTOP; only {face,audio} survive) + holds the last
               frame as a dimmed backdrop with the tap prompt overlaid; one shared socket dir + seat group +
               absolute paths. (5b) key->home-hash resolution, (5c) kmount mount-point correction
               (/home/<key-id> -> /home/<home-hash>), (5d) conductor account + bill.kush act. Then
               claim/carve + Homes provisioning UI (step 6) + defaultHome skeleton.
           NOTE (carried 2026-11-17): when a user holds >1 identity/account on a site, the tap
           sign-in lists them all and lets the user pick which to use (kid-unlinkability).
           Then the full platform is real and the SAME proof that admits input now admits DATA.

60. [DEFERRED — waiting the remote] SLICE 5 + THE FLIP REMOTE (the Tier-2 production device + its hardware)
    cue: ksd (fires when the remote hardware arrives — NOT 'next')
    why: device-registry.draft.md slice 5 = "wire the remote (HID + kidulKey seed) as the Tier 2
         production device." Back-burnered 2026-11-14: the remote does not exist yet, and the
         per-device proof (slice 4) is already LIVE, so the CRYPTO is DONE — only the production
         INPUT device is missing. The dongle stays the prototype proof primitive.
         HARDWARE VISION (Barticus 2026-11-14, still designing in his head — captured so it is
         not lost):
           - ksound volume = an old-school RESISTANCE DIAL (non-negotiable — "I just want one"),
             made modern: a clickable button in the CENTRE of the dial with the directional keys
             incorporated into it.
           - centre of the small remote = a FIDGET-SPINNER grab point (no bearing — a shiny,
             metal, finger-sized circle on BOTH sides).
           - either side of the spinner circle = 2 maximised dial/buttons.
           - FLIP design: magnets hold it shut; pushed the right way it opens to a MINI KEYBOARD
             (alphabet + numbers on the INSIDE) — kills the android-TV onscreen-keyboard walk
             every time you type a search. Not for long typing, but perfect for finding a
             song/film.
           - MEMORABLE QUALITY: rebuildable, strong hinge + magnets; built today still works in
             50 years.
           - THE PACKAGE (Barticus 2026-11-17, LOCKED): the remote, the kweb mobile communicator
             (a no-SIM phone) and the HD share ONE chamfered fidget-spinner-sized body and LOCK
             TOGETHER; each carries its own SE050 (remote=PERSONAL, communicator=comms identity,
             HD=wrap, key=ROOT/PERSONAL). The travel kit = 3 pieces + keyboard — no powerbank, no
             laptop. Attestation at pairing (input-trust.md §pairing, LOCKED 2026-11-17): the
             device measures its firmware, signs the hash on-die, the host verifies against the
             ROOT-signed manifest, visible "remote verified" verdict.
    klink: device-registry.draft.md (slice 5), kidulkey firmware (the HID + seed transport — the
           remote carries the kidulKey seed, kidulkey.md "personal shell"), ksound (the volume
           governor the dial drives — sound.md: ksound is the SOLE loudness governor, Granny
           never touches the mixer), kidul-remote (clamshell TV remote + Planck 48), input-trust
           law (Tier-2 admission)
    done: the remote enumerates as a HID input device carrying the kidulKey seed, presents a
          proof identity at enumeration, is challenged against the roster, and on a verified tap
          its seat is admitted Tier-2 (INTERNAL) — closing slice 3's seat-admission and
          device-registry slice 5. It also ATTESTs at pairing: measures its firmware, signs the
          hash with the on-die key, the TV verifies against the ROOT-signed manifest and shows a
          visible "remote verified — genuine" verdict (input-trust.md §pairing, LOCKED 2026-11-17).
    state: DEFERRED — waiting the arrival of a remote. The crypto (slice 4) is DONE + live-proven;
           nothing here blocks #59. LOCKED 2026-11-17 (Barticus): attestation at pairing + the
           PACKAGE (remote + no-SIM communicator + HD, one chamfered body, SE050 per piece) are
           folded into the build order — secure boot + measured boot on the SE050 silicon, built
           WITH the remote from day one, never retrofitted.

61. kgames — the first Kidul game (space invaders, Kidul style)
    cue: kgames (fires when the GPB Games button needs a real app)
    why: the public GPB carries a Games button (AI / Browser / Games / Library / People); it needs a
         first real app. First AI/Cairo game, nothing grand: a SPACE INVADERS clone — Bob's special
         balls as the bullets, an ocean Kidul theme. Strategic face: the GPB openly shows we are
         coming for Steam/Sony/Xbox with kgames (and Netflix/iTunes/Spotify/AmazonBooks with the
         media library; office suite in v2).
    klink: kidulwm-ui (compositor Cairo rendering), environment (kgames = just another app pill),
           landing (CFC + title above bar)
    done: kgames runs as a pill on the GPB — playable space-invaders, Bob's balls as bullets, ocean
          Kidul theme, selectable from the Games button, glow-coded like any app.
    state: NOT STARTED — future slice, no hurry (Barticus 2026-11-14: "nothing grand, just the first
           AI/Cairo game").

62. Bob's balls everywhere — slide indicators, chamfered margins, nav dots (LATER JOB)
    cue: ksd (later — NOT now)
    why: Barticus 2026-11-14 ("THIS IS A LATER JOB"): the kfiles/scrollbar Bob's balls become a house
         indicator everywhere. Captured so it is not lost:
         - SLIDE INDICATORS: how many slides up/down/left-right = a row of Bob's balls around the
           OUTSIDE of the chamfered slides; the focused one is biggest, the rest either side.
         - CHAMFERED SLIDES, not quite fullscreen: just enough gap around the edges to show the balls —
           EXCEPT fullscreen for media playback / a GNOME VM (VM toggleable if the user wants a slide).
         - GPB NAV DOT: a dot at the bottom (Bob's ball shows + fades, as the terminal already does)
           while moving through the GPB, to show there is somewhere to go "down into the app".
         - BROWSER DOWNLOADS: a downward-appearing glow of 3 dots while a download runs.
    klink: kidulwm-chrome (chamfered slide margins), bobs-dot (the ball + scrollbar), kidulwm-layout
           (slide deck), kidul-browser (download dots)
    done: slides carry the ball indicators + chamfered margins; GPB shows the nav dot; browser shows
          the download dots.
    state: NOT STARTED — later job.

63. kID UNLINKABILITY — the ENVELOPE layer (blind signatures + ephemeral addresses) (BORN 2026-11-17)
    cue: ksd (fires AFTER the OMEMO substrate + roster enforcement land — NOT 'next' yet)
    why: the kID is zero-PII by construction (kid.md), but zero-PII is NOT unlinkable — the hash
         is a stable pseudonym, so any surface that sees it repeatedly (the shop, the kweb, a
         foreign network) can correlate "same key, here again." Barticus 2026-11-17 (GSI) locked
         the fix: a THIRD axis — ENVELOPE — between WHO (stable identity) and WHAT (ratchet
         content). Blind signatures YES; the OMEMO double ratchet rides the kWeb ("a tailscale we
         control") — that part PARKED (its own docket later). The law is kid-unlinkability.md
         (LOCKED 2026-11-17).
    klink: kid-unlinkability.md (the law), kid.md (the kID umbrella), crypto.md (WHO/WHAT +
           ratchet), kidulkey.md (ROOT = the blind-signer, never a seed), roster-format.md (kpax
           resolves the WHO), #53 kidulkey (the ROOT hardware), #57 (person key exchange), #59
           (user partitions)
    done: a verifier (shop / kweb / gov) checks a kID's claim (role, product-owner) WITHOUT
          learning which kID presented — and cannot link two visits to the same kID. Verify
          everything everywhere, reveal nothing, correlate nothing.
    state: NOT STARTED — design FROZEN, mechanism not built. Build order (LOCKED 2026-11-17):
           (1) OMEMO substrate — the WHAT (crypto.md, existing).
           (2) roster enforcement — kpax verify/resolve (kid.md, existing).
           (3) ENVELOPE (a) — ephemeral per-session address off the kID (keyed derivation,
               stealth-address style).
           (4) ENVELOPE (b) — blind-signature credential from the ROOT (single-show).
           (5) upgrade — BBS+ / anonymous credentials (multi-show unlinkable + selective
               disclosure). The diamond.
           PARKED: the kWeb double-ratchet mesh ("a tailscale we control").

64. TRACKPAD DEFAULT-ON FOR LAPTOPS (class=pc) — ELAN i2c-hid over the designware controller
    cue: ksd
    why: REAL ROOT CAUSE PINNED (bobdotrix 2026-11-23, hardware + host probe). The laptop
         trackpad is NOT PS/2 (the "i8042 AUX port disabled" line is a red herring — the AUX
         port was never the touchpad). Host /proc/bus/input identifies it: ELAN0521:01 04F3:31B1
         Touchpad, i2c-hid, hanging off the DESIGNWARE i2c controller (PCI 00:15.1,
         i2c_designware.1/i2c-4). KSD emits pointers:0 because kmodd's pc class loads i2c-i801
         (the SMBus controller at 00:1f.4 — the WRONG bus) + i2c-hid but NEVER the designware
         controller, so the touchpad's bus never comes up and hid-multitouch has no ELAN device
         to bind. The designware .ko is not even in the KSD module tree, so this is
         ship-the-module + add-to-kmodd-list — a class=pc (laptops-only) change, exactly the
         "laptops ONLY by default, safely" scope Barticus asked for. TVs (class=tv, baked
         drivers) and brig (fixed virtio set) are untouched.
    klink: kboot/src/kmodd.zig (the pc-class module list), KSD kernel config / module tree
           (designware controller is not shipped — bake or ship it), kidulwm (pointers:0 ->
           no focus-follows-cursor across the dual-screen deck — the "stuck on laptop without a
           wired mouse" half of the NAV jank), ksd-input-claim-law (the now-stale "EC-park"
           theory — superseded by the i2c-hid/designware finding)
    done: on any class=pc boot, the laptop's ELAN i2c-hid touchpad enumerates and seats as a
          pointer with zero USB mouse plugged — laptops get a trackpad by default, TVs/brig
          never ship the designware driver.
    state: NOT STARTED — root cause pinned, build not authorized. Spec-first next: confirm the
           designware controller's exact .ko names (i2c_designware_core + i2c_designware_pci)
           and whether the KSD kernel needs CONFIG_I2C_DESIGNWARE re-baked (=m) vs shipped as a
           module, then add the pair to kmodd.zig's pc list in topological order (designware
           before i2c-hid). Laptop-only by the class=pc gate that already exists.


65. [IN TEST — one boot decides] HEADPHONE PLUG SILENCES THE INTERNAL SPEAKERS — NOW THE PRIVATE
    LINE, urgency raised to STANDARD BEHAVIOUR by Barticus 2026-11-30
    cue: ksd
    why: Auto-Mute Mode ships Disabled on the ALC295, so the headphone jack and the internal
         speakers are driven at the SAME time off DAC 0x02. The 2026-11-27 sink drop-in made
         the jack audible and deliberately did not touch the mixer (a mixer write is not a
         sink). Two consequences Barticus named: (1) sound is never clean — a track heard
         "through headphones" is also blaring out of the laptop speakers; (2) the laptop
         speakers are the WEAR ITEM, continuously driven, so they sour long before any external
         speaker. It was LOW urgency on 2026-11-27 ("if it sounds ok we'll leave it"). His
         ruling 2026-11-30 promotes it to law, and it is not a longevity argument any more:
         a user plugs in headphones to make a call or music PRIVATE, and if the speakers stay
         live the whole room hears it while the user believes the sound is theirs alone.
         Same rule on every laptop, every phone, every KSD box. Law: docs/law/audio-output.md.
    fix: [BUILT 2026-11-30, unproven until a boot] ONE ALSA control write, NO PipeWire change:
         `ksd-mixer-init` sets "Auto-Mute Mode" = Enabled as its LAST act (after Speaker is
         unmuted, so the codec re-evaluates a jack already in). Jack detection is kernel-side
         (HDA unsolicited events, hda_jack) so it needs NO udev — the mechanism is in the
         kernel, only the enable bit was missing. Chosen over option (a) `ksound writes it`:
         amixer already ships on the image at /usr/local/bin, and the seed is a boot-time
         device fact, not loudness policy — the governor act cannot even reach the core today
         (docket 68). The retired alternative was the 12 s jackhold in pipewire-session that
         force-Disabled Auto-Mute for the TV bench (both at once); DELETED, it was the exact
         behaviour this docket now forbids.
    klink: docs/law/audio-output.md, docs/ksd-rootfs/{ksd-mixer-init,pipewire-session},
           ksound/docs/law/sound.md (the floor — unchanged: this is routing below the floor),
           ALC295 codec page for the two pins (0x14 speaker, 0x21 HP)
    done: with headphones in the laptop jack, ONLY the jack sounds; unplugging restores the
          internal speakers on the next jack-detect event, with no daemon restart and no
          user action. class=tv bodies (HDMI only) are unaffected — nothing changes there.
    state: BOOT PROOF PENDING. Read, in this order: /var/log/kushd-mixer.log
           `--- after: Auto-Mute Mode` must read Enabled and `--- after: Headphone Jack
           (detection)` must show the codec's jack value; then a live plug test on the KSD
           screen — Speaker [off] / Headphone [on] with phones in, the reverse on unplug.
           If Speaker stays [on] with phones in, the generic parser's jack detection is not
           firing and this becomes a kdevd job (docket 62), not a polling mixer daemon.

61. [READY — one boot decides] PARITY BOOT — does udev alone give us what the host has?
    cue: next
    why: host-parity.md census. The image kept libudev and dropped the daemon; udev events are
         delivered on the "udev" netlink group BY udevd, and /run/udev (ID_PATH, ALSA_CARD,
         per-device profile — what wireplumber RANKS by) is written by udevd. Rig deployed
         2026-11-27: /usr/bin/udevadm 262 + libsystemd-shared + 149 rules,
         /usr/local/bin/kudev-session (udevd bg -> coldplug -> DB dump -> wait, 10s floor
         between respawns), bill line `kudev body service` FIRST, 10-ksd-alsa.conf ->
         .parity-off so wireplumber alone builds the graph.
    klink: kushd (bill + service class), pipewire/wireplumber graph, kmedia (kplayd stream),
           kidulwm (DP-3 render loop), ksound (default-sink claim), knetd (DNS is a SEPARATE
           row — TV channels need it and it was failing at 03:02)
    done: one boot, read in order: /var/log/kushd-kudev.log, kushd-udevd-db.log (grep
          sound/card/drm), kushd-streamwatch.log, kushd-audio-census.log, kushd-ksound.log,
          kushd-kidulwm.log; then UNPLUG AND REPLUG the TV's HDMI and a node appears and
          disappears with no restart of anything. Silent boot or no hotplug -> mv
          10-ksd-alsa.conf.parity-off back (rollback, one rename) and the census row moves one
          layer deeper (wireplumber's device plumbing, not the daemon).

62. [TODO — after 61 proves the target] KDEVD — our own device events, no systemd
    cue: ksd
    why: if parity holds we walk away from shipping systemd-udevd forever: a Zig netlink
         daemon that reads kernel uevents, runs the small rule subset wireplumber actually
         needs (ID_PATH, ALSA_CARD, DEVPATH, form factor), maintains the property store and
         emits add/change/remove to subscribers (the "udev" multicast equivalent). Law first,
         then code — the rig is the proven target.
    klink: wireplumber ranking/profiles, pipewire graph, ksound default sink, kboot (start
           order), kushd (service act), input-trust (seat device admission also reads udev
           props — 60-persistent-input is a real consumer)
    done: HDMI, USB audio and keyboard hotplug all re-profile with systemd-udevd REMOVED from
          the image; wireplumber's device properties match the rig's dump (diff the two).

63. [IN TEST — one boot decides] VIDEO VISION — is it order (fixed) or the sampler?
    cue: kmedia
    why: 2026-11-27 16:20 the WM learned deck-level video mode (sha 86acfc2a): a kplay toplevel
         mapping over the focused kmedia CLIENT is the play handoff. Before it, since C2/R2 the
         card is the client, the client opens kplayd itself, so the WM never got media_play ->
         fullscreen never engaged -> placeKplayWindow() DISABLED the surface. Audio perfect,
         picture impossible, and the client's own fullscreen black window owned the screen
         (Barticus's read: "the black background is showing over the top" — correct in effect).
         The second half was real too: a client card is an .app window, so applyLayout raises
         that black window over the video on every pass; fullscreenZOrder() is now re-asserted
         at the end of applyLayout (the host never saw this — its card is a COMPOSITOR slide,
         and its binary is still the fossil pre-R2 build).
    klink: kidulwm (server.zig handleMap/applyLayout/videoFullscreenEnter, window.zig handleUnmap),
           kplayd (surface + parent handshake), kmedia client (player_active black body)
    done: boot, play a movie. Log MUST show `fullscreen enter — curtain fading deck to black`
          then `scanout candidate` at reveal, and FRAMETRACE kplay= climbing WITH commit.
          kplay climbing + still black -> order exonerated, the sampler is next: P010 external
          sampler draws black, so play an 8-bit NV12 film and compare. Rollback one cp:
          kidulwm.bak-pre-videofullscreen.

66. [OPEN — 5 skills, one pass each, between boots] REFINE THE KNOWLEDGE — the five skills at
    the ceiling, and the four already over 100,000
    cue: gr
    why: 2026-11-29 — a five-line patch to kidul-system-daemons was REFUSED: SKILL.md was
         100,535 chars against a hard 100,000 cap. That one was split the same hour (100,535 ->
         10,454: two laws + a 21-entry routing table, body verbatim in eleven references, all 25
         old headings verified). Splitting it proved the point Barticus made: the hard part is not
         moving text, it is the TRIGGER. Refining is the truer word — every pass must also dedupe,
         retire stale claims, and rewrite every link as OPEN WHEN / IT HOLDS / NOT FOR
         (docs/law/brain.md THE TRIGGER LAW).
         research-paper-writing is at 103,675 — OVER the cap, so it cannot be patched AT ALL
         today: a frozen skill that can no longer even record where its own knowledge lives.

    THE FIVE, in order (frozen first), each with the refine map that has to be decided:
      1. research-paper-writing  103,675  FROZEN. fast: the writing workflow + venue choice.
                                          depth: per-venue templates (aaai2026, acl), citation
                                          mechanics, review-response, the LaTeX assets.
      2. kidulwm-ui              100,201  fast: the overlay widget law + hit-test rules.
                                          depth: tray, Barry, per-widget notes, focus/z-order.
      3. kidulwm-satellite-apps  100,173  fast: the satellite contract + build shape.
                                          depth: protocol, input claim, per-app case studies.
      4. zig-systems-development 100,163  fast: the Zig house rules (allocators, 0.16 deltas).
                                          depth: build.zig patterns, C/netlink interop, leak
                                          pinning, cross-compile, testing recipe.
      5. ktty                     60,591  approaching, and already the biggest face skill: same
                                          pass while the recipe is warm.
    klink: all five skills; docs/law/brain.md (trigger law); CENSUS 2026-11-29 (first split, with
           its proof); skill:memory-and-brain-architecture (the recipe + the cap census);
           /mnt/sda_backup/skills-backups/bobdotrix-skills.git (the skills repo — push each pass)
    done: all five under 20,000 chars; every routing line carries OPEN WHEN; per skill a printed
          heading-presence check proving nothing was lost, a dedupe pass reported (how many
          duplicate passages merged or retired), and a push to sda1. Nothing archived, nothing
          deleted — a retired claim is rewritten in place, a moved section keeps its heading.
          PLUS the current-only law (brain.md, Barticus 2026-11-29): each fast layer holds ONE
          version of every rule — the most current — and every supersession is moved to the back
          under SUPERSEDED <date> with its own OPEN WHEN (precedent, or the current rule failed).
          Report N laws superseded and N moved back; a pass with a contradiction left standing
          in the fast layer is not done, however small the skill got. AND the scope-on-sight law:
          every law line carries [KSD] / [HOST] / [BOTH]; report the count of untagged law lines
          (target 0) and, for every apparent conflict, state the system each side governs BEFORE
          saying which is older — the first removes the conflict, the second destroys rules.
          AND the program frame (brain.md): a trigger is a predicate, so every OPEN WHEN must
          contain at least one word Barticus (or the symptom as it prints) would actually say —
          report the count of triggers with no spoken word (target 0), because those can never
          fire no matter how good the reference behind them is.
          AND it is measured as LINK WORK, not tidying (brain.md, "smarter means better links"):
          report klinks added or rewired per skill, because a pass that shrinks a file and adds
          no link has made it tidier, not smarter. Census at open: 92 klink lines in this
          ledger, 29 OPEN WHEN predicates across all skills, 1 skill with a full routing table.
          The corpus is not short of material; it is short of links.

67. [OPEN — security lane, fires with `ksd`; items 1-4 answer WITHOUT a boot, item 5 needs one]
    THE LOGS ARE A SECOND DOOR — WPA material in a world-writable log, a witness log anyone
    can forge, and the browser running on the face's own uid
    cue: ksd
    why: 2026-11-30, building the boot report turned up three defects that are permissions,
         not media. All three are proven from the 08:07 boot's own artefacts — no theory.
         (1) DISCLOSURE — knetd.log is 0666 root:root and carries the WPA 4-way handshake:
             snonce + anonce, the full EAPOL M2 in hex (RSN IE + SNonce), the UNWRAPPED GTK
             (48 bytes, clear) and the KEK derivation line. The PSK/PMK is NOT printed, so
             this is not "the wifi password is in a log" — say it precisely or the finding
             gets dismissed. What IS disclosed is the group key: anyone who reads that file
             can decrypt and inject broadcast/multicast on that LAN segment for that session
             (ARP is broadcast). The log is append-across-boots and NEVER rotates, so every
             handshake the box has ever done sits on the image in clear, at 0666.
         (2) INTEGRITY — three logs are 0666 root:root: knetd.log, kidul-browser.log,
             kushd-spawn.log. A world-writable log is not evidence: any seat uid, including
             the sandboxed browser, can append forged lines to the net witness — the very
             record we now use to answer "what did the network do at boot". The usher gets
             this right (kushd.log and every kushd-<act>.log are 0644 root:root), so the
             shape is not "three typos": self-created files are the outliers. Zig's
             createFile defaults to 0666 & ~umask, and anything kboot/kushd starts under
             umask 0 lands world-writable. Root cause is one umask, not one open() call.
         (3) IDENTITY — the browser is not in its act. bill:77 seats
             `kidul-browser cued restricted`, and there is NO "seated kidul-browser" line in
             kushd.log in ANY boot. The browser's own log shows its WebKit renderer at uid
             990 (`getpwuid_r(): failed due to unknown user id (990)`, HOME unset) — it was
             forked by the FACE (compositor, conductor 990), which is the documented pitfall:
             a child forked by the face is the face's uid. So hostile web content runs on the
             conductor's identity, same uid as the compositor: it can ptrace the face, open
             /run/user/990/kidulwm-control.sock, and hold the Wayland socket. The restricted
             class never applied because the act never ran. This is the worst of the three.
    klink: /etc/kushd/bill.kush (act 77), knetd self-log + the net witness, kushd log
           ownership (the witness pattern: kushd owns the fd, the act writes through it),
           kidulwm spawnCommand (face-forked children), the class system + remintTentacles,
           docs/law/ownership.md (which organ may write what), the CENSUS boot-report script
           (the detector for all three), kboot's umask, the trust store we just shipped.

    NOT A FIX — write it down so nobody "helps" in the obvious direction:
      - NEVER chmod /var/log 0777, never add seat uids to a log group, never make the drive's
        /var/log writable by an act. That converts a log-integrity defect into a log
        DISCLOSURE defect and calls it solved.
      - NEVER cure an identity problem by widening a path (the store, the socket, the mode).
        Fix the uid, then the permission follows.
      - NEVER let an act open its own log in /var/log. The witness pattern is the law: the
        supervisor owns the file and passes the fd; the act writes through it. That is also
        why the audio helpers' "Permission denied" (4 lines this boot) must be fixed by
        passing them an fd, not by loosening /var/log.
      - Do not delete knetd.log's WPA lines and call it clean: the same daemon will print
        them again on the next boot. Fix the writer (a compile-time or /etc-gated debug
        level), then rotate what is already there.

    THE SWEEP — his checklist while he is in permissions. Each line is a command and the
    answer that CLOSES it; a "no" is a finding with its own docket, not a note.
      1. umask audit: /proc/<pid>/status "Umask:" for kboot, kushd, kidulwm, knetd, and one
         body act. Closes when none is 0000 (expect 0022, better 0077 for daemons). This is
         the root cause of (2) — find it once instead of per file.
      2. created-file sweep at runtime: `find / -newer /var/log/kboot.log -type f -perm -o+w`
         on the drive. Closes at zero. A root daemon creating a world-writable anything
         (state, socket, claim file, vault temp) is a finding regardless of what it holds.
      3. socket census, with "who may connect and what they may make it DO":
         /tmp/kushd.sock (0666 BY LAW — prove no verb WRITES state, only commands),
         /run/user/990/kidulwm-control.sock (mode? if o+r/w the control plane is open
         across uids), /run/user/<uid>/pipewire-0, seatd's socket. Closes with a table and
         a setpriv connect test per socket from a foreign uid.
      4. mintSession proof: stat /run/user/{990,1001,1002} = 0700 owned by that uid, and a
         foreign uid gets EACCES (setpriv --reuid=... test -x). Closes when all three hold
         and there is no 0755 among them.
      5. the browser at 990 — the threat model in one table: what a browser at 990 can reach
         that one at 1001 cannot (ptrace of kidulwm, the control socket, the Wayland socket,
         the audio group, the 0700 homes). Closes when the table is written and the fix is
         "cue the act; the face never spawns a data tentacle", not "harden the browser".
      6. log integrity: is there ANY rotation (no) — 1 MB pipewire, 401 KB compositor,
         append-forever on an image that ships read-mostly. Decide per-boot file vs size cap
         vs accepted-risk, in writing. A forged line from three boots ago is indistinguishable
         from truth today; that is the whole point of (2).
      7. secret sweep of the IMAGE, not just the logs: private keys, tokens, PSK, api keys in
         /mnt/ksd/etc + /usr/local + /var. Check /etc/kidulwm/media.env for a Jelly token —
         kplayd logs FULL media URLs at 0644, so one api_key query param is a credential in
         world-readable text forever. Closes at zero live credentials on the image (ids and
         public keys are fine; the vault plaintext must never be there).
      8. setuid/setgid sweep: `find / -perm -4000 -o -perm -2000` → short list, each with a
         reason. We just shipped p11-kit + trust as 0755 — confirm no setuid crept in and
         that they work without it (the witness is the proof).
      9. capability census per seated act: CapPrm/CapEff/CapBnd from /proc/<pid>/status,
         especially kassistant (ktty) and the browser. CAP_SYS_PTRACE on a tentacle is root.
         Closes when every act's set matches its class and the DROP is visible in the file.
     10. drm nodes: renderD 0666 root:render (udev parity, by design) and card0 0660
         root:video. Prove the compositor opens card0 through the group (not 0666) and that a
         seat uid CANNOT open card0 — KMS control on a data tentacle is a screen-read attack.
         Two setpriv tests, opposite answers.
     11. the kidulkey gate: the cue socket is 0666 by design and a tentacle CAN fire
         "homes-gate". Prove a forged CLAIM is refused by the gate's crypto and that the
         relayed verdict cannot be injected by a third party. Closes with a forged-claim test
         (the gate is the boundary, so this should already pass — prove it, do not assume it).
     12. the trust store we just touched: /usr/lib/pkcs11 and /usr/share/ca-certificates
         root:root 755/644, no cert file o+w (a world-writable CA bundle is a root CA for
         the browser), and P11_KIT_* / SSL_CERT_* env vars cannot be set by a seat uid in a
         way that changes which module loads. Closes when the module path is pinned and one
         env-poisoning test shows the browser still trusts exactly the shipped anchors.

    done: (a) no log on the image is o+w, and every file a root daemon creates at boot is
          0640-or-tighter with the umask printed in kushd.log; (b) the WPA material is gone
          from the writer AND bounded by rotation, proven by one boot's log after the fix;
          (c) "seated kidul-browser class=restricted uid=<n>" appears in kushd.log and no
          browser/renderer process is at 990; (d) the twelve sweep answers are written into
          CENSUS-NOTES with the command beside each, and every FAILED answer is its own
          docket — a sweep that ends in prose is not done.

68. [DONE 2026-11-30 — bill line deployed, one boot still owes the [audio-gate] proof] THE LOUDNESS GOVERNOR RACES THE AUDIO CORE
    cue: ksd
    why: the usher seats every act within ~2 ms of the others, so bill ORDER is not seating
         order. On 2026-11-30 (and 6/6 boots in the log) the governor act reaches
         /run/user/<uid>/pipewire-0 before the core answers and logs
         "[ksound] watch: pw_context_connect failed (no pipewire?)" — once per boot, then it
         never retries. Net effect: the floor enforcer (sound.md LAW 1-2, the ladder, the
         chimes) is INERT for the whole session, which is why "sound gone" could not have
         been the governor's doing — and also why LAWS 1/2/5 are currently unenforceable on
         hardware. This was already fixed for the other two audio clients by ksd-wait-core
         (docket at the 08:35 deploy); the governor was missed because it is seated earlier in
         the bill.
    fix: gate the act exactly like the others in /etc/kushd/bill.kush:
           <governor> body user /usr/local/bin/ksd-wait-core /usr/local/bin/<governor>
         ksd-wait-core already fails OPEN after the cap with a log line, so a dead core cannot
         leave the act ABSENT. Verify it does not re-order the seat's uid/groups (kushd still
         owns pid/uid/cgroup/respawn — the launcher only execs).
    klink: bill.kush, ksd-wait-core, ksound/docs/law/sound.md (LAW 1/2/5 enforcement),
           the audio boot order in docs/law/host-parity.md
    done: one boot with "[audio-gate] <governor>: ... core answered after N probe(s)" in the
          act's log and NO "pw_context_connect failed" line, then a live chime from the face
          proving the daemon is on the graph and holds the socket.

69. [DONE 2026-11-30 — reproduced, pinned, fixed, verified on the image's own binaries] THE TRUST WITNESS LIES ABOUT ZERO CERTS
    cue: ksd
    why: ksd-trust-witness runs as the conductor with HOME unset and reports "TRUST: 0 ca-anchor
         cert(s)". That is a property of p11-kit's CLI, not of the store: with HOME set to ANY
         non-empty path (readable or not) the same drive, same binaries, same uid report 170
         certs; with HOME unset they report 0 and print nothing at all. Three sessions chased a
         CA closure that was already complete because the one instrument that was supposed to
         answer the question reproduced the bug it was measuring.
    fix: in the witness, export HOME=${XDG_RUNTIME_DIR:-/run/user/$(id -u)} (tmpfs) and
         SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt before the `trust list` calls — the
         same env the browser now gets from its own launcher. Also log `p11-kit list-modules`
         with the matcher the count uses (the current witness's "mod " prefix has never matched
         a line, so the module view is silently empty).
    klink: docs/ksd-rootfs/ksd-trust-witness, kidul-browser-session, docs/law/audio-output.md
           style rule (an instrument that reports zero must prove it can report non-zero)
    done: witness prints a non-zero anchor count on a boot with no changes to the store, and the
          module list appears in the same block; the browser boot test then reads renderer trust
          from the kidul-browser log with no witness ambiguity.
    verdict 2026-11-30: CONDITION PINNED — it is uid 990 + HOME UNSET, and root masks it. In chroot
         on the image's own binaries: as root 170 either way; as uid 990 with HOME unset 0 certs
         and NOTHING on stderr; as uid 990 with HOME=/run/user/990 (or any non-empty path, even
         /nonexistent-xyz) 170. p11-kit's trust module silently bails to an empty listing. That is
         why three sessions chased a CA closure that was complete.
         FIXED + DEPLOYED: the witness defaults HOME to ${XDG_RUNTIME_DIR:-/run/user/$(id -u)} and
         exports SSL_CERT_FILE, logs the module view, and prints a loud ZERO IS SUSPECT block if
         it ever counts zero again (an instrument that reports zero must prove it can report
         non-zero). VERIFIED as uid 990 with HOME genuinely unset, running the deployed copy:
         TRUST: 170 ca-anchor cert(s). sha256 e8b1597a… (repo copy == drive copy).
         Also learned: the image had an EMPTY /dev, so any pre-boot script redirecting to
         /dev/null silently failed — /dev/null is now a baked node (1,3). CLOSED.

70. [IN TEST — DEPLOYED 2026-11-30 12:29, one boot decides] THE ALC295 WAS RUNNING THE GENERIC PARSER, NOT THE REALTEK PATCH
    cue: ksd
    why: the kernel has CONFIG_SND_HDA_CODEC_ALC269=m and the module was built, but the image
         shipped no sound/hda modules at all, so the HDA core's request_module for the codec
         driver found nothing (KSD has no modprobe) and bound snd_hda_codec_generic. No Realtek
         patch = no board fixup = no vendor amp/EAPD/auto-mute init. Host, same codec:
         "snd_hda_codec_alc269 ... ALC295: picked fixup for PCI SSID 1025:1534". KSD this boot:
         "snd_hda_codec_generic ... autoconfig for Generic". That is the distorted/crackling
         analog output and why Auto-Mute Mode could be Enabled while Speaker stayed [on] with
         phones in.
    fix: SHIPPED 2026-11-30 — three .ko at /usr/lib/modules/7.2.14/kernel/sound/hda/codecs/
         {side-codecs,realtek}/ plus kmodd's pc list (scodec-component -> realtek-lib -> alc269,
         init_module does not resolve deps). kmodd runs at pid 220, the controller probes the
         codec at ~6.9 s. No kernel rebuild: the modules are from the same build tree as the
         booting vmlinuz (sha256 c5534680… on /mnt/ksd-esp/vmlinuz-ksd), and every undefined
         symbol resolves against Module.symvers + the three modules (checked before deploy).
    klink: kboot/src/kmodd.zig, ksd-kernel/linux-7.2.14(.config + sound/hda/codecs),
           docs/law/audio-output.md
    done: kmodd.log carries three "loaded …sound/hda/…" lines; kernel.log says
          "snd_hda_codec_alc269 … autoconfig for ALC295" and "picked fixup for PCI SSID
          1025:1534"; PHONES IN then gives Speaker [off] + Headphone [on] with no distortion.

71. [OPEN — Barticus's ruling, do not build without his word] THE FACE HAS NO DOOR INTO THE AUDIO ORG
    cue: ksd
    why: boot 09:33 had NO pipewire stream at all (census sink-inputs=0, every PCM closed) yet
         Barticus heard crackly sound — so something opened hw:0,0 directly. Every face runs as
         the conductor uid 990, whose /run/user/990 has no audio org, so its pulse connect fails
         ("Host is down") and GStreamer's autoaudiosink falls through to alsasink: no pacer, no
         graph, no period discipline — the "FM radio just off-station" crackle. Noise while
         pipewire's sink sits idle for another reason is bandwidth shared with the idling graph.
    why-not-just-fix: ownership law says audio is the data tentacle's job, never the face's.
         Two shapes, and the choice is the user's:
           (a) a shared pulse socket path under /run that a face uid may reach (desktop-normal,
               every local face can play), or
           (b) faces never touch audio: the browser's audio goes through kplayd/ksound by
               protocol (keeps the org the only writer, needs a small client + a rule).
    fix: after the ruling, spec it in docs/law/audio-output.md before code (freeze-then-build).
    klink: bill.kush (conductor comment), docs/law/ownership.md, kmedia/src/player/Player.zig,
           libgstalsa.so on the image
    done: a face plays audio through the graph (visible as a Stream/Output/Audio node in the
          census), and no process other than pipewire holds hw:0,0 open during playback.

72. [DONE 2026-11-30 — fixed, 6/6 offline cases + the live 12:00 boot reads OK] THE BOOT REPORT LOOKS FOR THE AUDIO GATE IN THE WRONG FILE
    cue: ksd
    why: the report prints "[FAIL] no [audio-gate] line in either gated act's log" for a boot
         where kushd-pipewire-pulse.log plainly carries
         "[audio-gate] ksd-wait-core: sock /run/user/1001/pipewire-0 after 50ms, core answered
         after 0 probe(s)" at 23:33:27Z. A witness that fails a working fix is as expensive as
         one that passes a broken one.
    fix: read the gate line from each gated act's OWN log (kushd-<act>.log), and score the
         allows-line/FAIL per act rather than once for "either".
    klink: tools/ksd-boot-report.py
    done: a boot with the gate working reports OK for both gated acts, and a boot with a stale
          bill reports FAIL for exactly the act that bypassed it.
    verdict 2026-11-30: ROOT CAUSE NARROWER THAN THE DOCKET — the gate was looked for in the
         right file all along; boot_window() only accepted lines inside [boot, boot+1800 s], so an
         act that (re)started 86 min into the boot (the 23:33Z case) read as "no gate line", while
         a boot whose act started at boot time read OK. Two lies were found and fixed:
         (a) act_gate() now dates the gate by the act's OWN neighbouring timestamp and scores
             PER ACT — three verdicts: gated this boot / no gate line ever / gate line predates
             the boot (bypassed);
         (b) widened-window testing exposed a second lie: the logs carry UTC time-of-day and no
             date, so a 6 h window swallowed YESTERDAY's 06:42Z lines. tod_bounds() now bounds
             any line by "not after now, not before boot" — a line whose tod is later than now
             must belong to an earlier day.
         tools/test-boot-report-gate.py: 6/6 (restart-mid-boot, gate-is-last-line, never-gated,
         stale-gate-from-previous-boot, no-log, and a control proving the old 1800 s window
         still rejects the real case). Live: the 12:00 boot reads OK for both acts with no
         false 'Host is down'. CLOSED.

73. [OPEN — fires after the codec boot, one variable] THE KERNEL SERIES IS DEAD: 7.2.15 IS EOL
    cue: ksd
    why: releases.json 2026-11-30: stable 7.3.6 (23 Nov); 7.2.15 (1 Nov) is flagged EOL. We build
         7.2.14 — one point release short of a dead branch's end, four weeks with no fixes
         coming. law/kernel-track.md rule 2 makes a live series non-negotiable; rule 3 makes the
         bump its own boot. 7.4 is at rc5 (29 Nov), so if final lands before we cut, go 7.4.x
         directly and skip 7.3 — decide by reading releases.json at the moment of the bump.
    fix: fetch the live series, copy the .config (9,725 lines, zero carried patches — the whole
         delta), olddefconfig, build, deploy bzImage to the ESP with the old one kept as
         .bak-preseries, rename the modules directory, regenerate modules.*, and re-verify the
         input stack by hand: elan_i2c + hid-multitouch + i2c-hid(-acpi) + intel-lpss(+pci) +
         pinctrl-tigerlake + synaptics_i2c (the 11 shipped .ko — everything else is built in).
    klink: ksd-kernel tree, KSD-ESP vmlinuz-ksd, /usr/lib/modules/<rel>, the touchpad path, every
           boot verdict downstream, law/kernel-track.md, ledger/RELEASE-CALENDAR.md cycle 1
    done: one boot on the new series, verdict GOOD, touchpad and wifi and sound and GPU all
          equal-or-better than 7.2.14, rollback image on the ESP, and the modules directory
          carries the new release with a regenerated database.

74. [PARKED — Barticus 2026-11-30 23:15, "not now, a note for later"] THE BEACON MUST READ THE LEASE, NOT THE LINK
    cue: ksd
    why: Boot 20 (22:58:51) produced a false reading that fools a human exactly as it fooled the log read:
          the box looked connected at 5.5 s while it held NO lease, NO default route and had not written
          resolv.conf. Barticus: "Granny would be fooled by the beacon the same way I was." The beacon is
          worse than the address: src/ui/network.zig scan() reads /sys/class/net/<iface>/operstate and sets
          .connected on the first "up" — i.e. the dot claims a connection from ASSOCIATION alone (3.3 s on
          boot 20), before DISCOVER, before OFFER, before any lease. A dot that lights on association teaches
          the user to trust a lie; "up early" is not "connected".
    what:  knetd already knows the truth (its offer hook lands .101 at 5508 ms; the lease arrives only on the
          ACK, and addDefaultRoute/resolv.conf ride that lease). The detail file can express it only
          INDIRECTLY: `current wifi wlan0 ...` is true while unleased, and `ip <addr> <gw> <dns>` degrades to
          `ip <addr> - -` when there is no default route. A missing "-" is not a state a head can read.
    fix:   knetd emits a first-class line — `lease <bound|offered|none> <addr> <gw> <epoch_ms>` — written
          where the lease is applied (main.zig "dhcp bound ...") and cleared in forceWifiReconnect/expiry, so
          the epoch IS the initial-lease instant, not the hook and not the association. The detail file's
          `current` field carries the same state word. The beacon keys only on `lease bound` (+ its epoch for
          any "came up in N s" readout); `offered` gets its own in-progress rendering and never the
          connected colour. Friendless case to cover: association with NO offer at all (wrong PSK path, AP
          with no DHCP) must show unconnected — operstate cannot see that.
    klink: knetd (detail/state writers), src/ui/network.zig (beacon state + beacon_override), ksignals slide,
           the house lit-dot (skill:bobs-dot), granny-silence-law (what the dot may claim), CENSUS boot-20 card
    done:  one boot where the offer hook lands the address and the lease never binds shows the beacon NOT
           connected (state `offered`), and the first flip to connected is stamped with the ACK's own epoch,
           proven against knetd.log on that same boot.

82. [OPEN — born 2026-12-01 09:45 from boot 23] KPLAYD FETCHES THE WHOLE LADDER (five live streams for one screen)
    cue: kmedia
    why: Barticus, boot 23: "the TV was a bit stop & start … i had just played TV on the host prior &
         was surprised just how clean it played". Boot 23's kplayd log answers the question with a
         count: 140 segment fetches in 110 s of live 7plus TWB1 — 28 segment ids, every single one
         opened on ALL FIVE renditions (400/800/1500/2500/4000 kbps), in lockstep round-robin, start
         to finish. ~9.2 Mbps of HLS to present one 1280x720 picture (gl dmabuf import logged
         1280x720) on a 1920x1080 panel; the 2500 and 4000 rungs were fetched and never shown. The
         host played the identical feed clean because mpv fetches one rung. Every other witness on
         that boot was healthy — DAC delay never underran (444 in-stream ticks), the kernel was
         silent 400-800 s (no i915/wifi/thermal), kplay commits ran ~144/s for the whole broadcast
         and kplayd logged no decode error — so the stall is in decode/ingest, and the ladder is the
         one defect the log actually names.
    what:  Find who opens all five: whether kplayd hands ffmpeg the master playlist and lets the hls
         demuxer probe every variant, or whether the player enumerates the ladder itself and keeps a
         reader per rung. Confirm with the timing witness (KMEDIA_TIMING=1, docket-adjacent test
         window) by reading READ/DROP/STARVE/HB during a stop: a network-shaped stop shows READ tail
         growth and STARVE vq=0; a decode-shaped stop shows DROP lag with vq>0.
    fix:   One reader, one rung, chosen explicitly (ABR ceiling or a pinned rendition), with the
         chosen rung logged once at open (variant id + WxH + bitrate) so the next boot's log says
         which picture was on the glass. Verify by counting segment fetches per 4 s window in
         kplayd's log: exactly one per segment, not five.
    klink: kmedia (kplayd open/HLS path, Player.zig openLive), knetd (2.4 GHz link budget — the same
           feed now moves 5x the bits), KidulWM curtain/video lifecycle (no change expected),
           CENSUS boot-23 card, skill video-playback-architecture
    done:  one boot of live TV where kplayd's log shows ONE segment fetch per segment window (5x fewer
           bytes fetched, same picture), the timing witness shows no STARVE/DROP storm, and Barticus
           says the picture is clean — with the host comparison no longer needed to prove it.

83  LIVE TV — THE FLAT QUIT (shipped) AND THE PRESS-TO-FIRST-FRAME CLOCK  [OPEN — fix on the drive,
                                                                         proof owed on one boot;
                                                                         the clock is unmeasured]
  cue:   kmedia (and ksd for the law)
  why:   Barticus 2026-12-01: "when i turned off the TV the sound kept playing" — then, on the why:
         "we thought pause was the right word is all, BUT it is actually quit & restart on return if
         moved through the deck", because "'cant pause live' wasn't thought about", and holding a live
         rail would mean RECORDING it — "not really the ksd way of not wasting unnecessary resources".
         Root cause (named, not guessed): fullscreen.md §3 and playback.md §1 both already said a live
         retire DROPS the stream; the code parked it instead. videoPark() sent the `pause` verb, where
         the space key is dead for live by design (Player.zig handleKey: "live: space is dead"), and
         kplayd_main replied `ok` anyway — so the compositor disabled the kplay surface, the picture
         went, and the channel kept decoding and playing audio to a black screen. The daemon's own
         comment covered it: "if the daemon cannot pause, parking would be a lie — quit instead".
  fix:   LANDED + DEPLOYED 2026-12-01 09:45. kplayd: `pause`/`resume` on a live rail logs "no pause
         on a live rail — dropping it", sets done (poll loop routes through closePlayer → "event done"
         → every owner tears down) and replies `err no_pause_live`; sha ddbf219f, 4,463,152 B,
         ReleaseSafe (matched the drive artifact — the 4,460,320 B had the same mode, diff = the
         patch). KidulWM: `video_is_live` set by kplayOpenLive, cleared by kplayOpen/videoTeardown, and
         videoPark returns through videoTeardown for a live rail — covers the HOST open path; commit
         ac15659, sha c384b4d4, 8,572,288 B. Both sha-verified on the drive, drive back ro.
         Law sharpened the same day: fullscreen.md §3 "LIVE HAS NO MEMORY" + new §10 "FAST START IS
         THE EXPERIENCE".
  klink: kmedia (kplayd_main pause/resume, Player.zig live key grammar), KidulWM (videoPark,
         videoTeardown, video_is_live, fullscreen.md §3/§10), CENSUS boot-23 card, docket 82 (the same
         live lane, next rung), skill video-playback-architecture
  done:  one boot of live TV where leaving the picture kills the sound in the same instant — kidulwm
         log "fullscreen exit — live rail DROPS", kplayd log "pause/resume refused … dropping it" then
         "close: reason=isDone" with no segment fetches after it — AND the press-to-first-frame number
         for a live open and a re-tune is recorded (KMEDIA_TIMING=1) so §10 has a baseline to defend.

84  MUSIC IS THE HUB — RETIRE-AND-KEEP-PLAYING, THE USERSBAR OWNER, AND THE ARTIST BUNDLE  [OPEN — design
                                                                                          gate; law +
                                                                                          format before
                                                                                          any code]
  cue:   kmedia (design gate; ksd for the law)
  why:   Barticus 2026-12-01, the music fork: "the music should play in the background" and the front
         end should not simply vanish — "should we actually OPEN some fanART & info on the artist &
         actually have the artist be able to share 'tour dates' & promos etc ... we are going to sell
         music ... it could be a hub for info about the artist". Then the flow does the rest: "the user
         can check out the Artist info &/or go up to the usersBar & continue working with it in the
         background playing". The three mediums draw three different lines, and one of them already IS
         law: TV = full quit (fullscreen.md §3 as sharpened); MOVIE = pause and resume from position
         (fullscreen.md §3 RETIRE, and playback.md §1's carve-out stands for the card-close case);
         MUSIC = the one that keeps playing, so its front end is the one worth keeping — as a HUB.
         Reads to freeze: music never dies on a view change (playback.md §1, unchanged); the card does
         not quit on song start, it RETIRES to the deck and keeps playing (reverses the client's current
         audio_active carve-out, App.zig:438-453 and the pill-bar Escape at App.zig:313-320); and the
         usersBar carries a now-playing line so a background song always has a visible owner.
  shape: the card gains a THIRD face — wall / grid / NOW (the hub). NOW is the now-playing cover art +
         artist bio + tour dates + a buy/listen link; it is reachable while the song plays, and going up
         to the usersBar leaves it playing. Extends fullscreen.md §4 ("THE CARD IS THE HOME") rather
         than adding a new app.
  hard rules (non-negotiable, or we become what he spent the morning hating):
         - DATA ONLY ON THE GLASS. The artist bundle is data + images, rendered by OUR code. No scripts,
           no embedded runtimes, no third-party code paths in a feed. An artist can never run anything
           on a KSD screen — that is the whole moat against the TCL/Spotify "frail stack fighting the
           app".
         - NO IDS, NO BEACONS. Static, cacheable, signed bundles; no per-user token, no cookies, no
           analytics, no "fetch on every play". Offline-first: a cached bundle renders forever; a miss
           degrades to cover art and nothing else. A hub that phones home per play is their model, not
           ours.
         - ARTIST-OWNED AND FREE TO LIST. No paywall to be seen ("FREE for kids to hack"). Money comes
           from selling the music and the mesh, not from the listing.
         - STATIC BUNDLE FORMAT, versioned: manifest (artist, bio, dates, links, art) + images with
           content hashes; immutable artifacts + a mutable index; the index is signed (B&B) so a
           compromised host cannot push content into a household's glass.
  sides: upload side is a CMS on our server (kidulworks.com), artist-facing — that is a real (small)
         product, not a KSD task; KSD only needs the static reader + cache. Commerce (selling music) is
         a separate rung with rights/royalty work and stays out of v1.
  klink: kmedia (card NOW face, artwork pipeline, cache), KidulWM (usersBar now-playing owner, music
         retire path, fullscreen.md §3/§4), KNET/KWEB (mesh-served static bundles = the "window into the
         owned mesh" made concrete), brand (Indi Artist Hub — artists with no radio time), skills
         video-playback-architecture + kidulwm-ui
  done:  a song starts from the grid, the card retires to the deck with the song still playing and the
         usersBar showing it, reopening the card lands on the hub face with cached artist data, the
         usersBar keeps playing while work continues, and a signed bundle fetched once renders offline
         with no request made on the second play.

85  THE LIBRARY IS A NETWORK DRIVE — MOUNT, CACHE, AND THE TV THAT NEEDS ANOTHER BOX  [OPEN — gate before
                                                                                     any mount code]
  cue:   kmedia (reader side) + the boot/mount owner
  why:   Barticus 2026-12-01: "our music will be on a server 'this machine for my TV' so it will need to
         be a 'network Drive' & permanently attached 'same for the movies'". Today the library is local
         (HOST sda1 /mnt/sda_backup/Jelly). Making it a share changes the failure surface of every
         media verb, so it gets a gate.
  the traps, named before the code:
         - A BOOT-BLOCKING HARD MOUNT IS THE ONE FAILURE THAT CAN WRECK THE EXPERIENCE. KSD runs its own
           init, so the mount owner is ours and it must be an ON-DEMAND automount with a timeout and a
           retry/backoff — never a synchronous mount at boot. A television that will not come up because
           a NAS is asleep is worse than a television with no films tonight.
         - THE LINK IS THE SLOWEST THING IN THE BOOT. The net lane's own numbers (docket 75: 1.62 s
           DHCP detect lost; docket 79: ~18 s first byte) say the network is not ready when the wall is.
           §10 (fast start) means the library must never be on the critical path of a press: the wall,
           the grid and the card render from local database/cache, and only the actual open touches the
           share.
         - A DROPPED LINK MID-FILM. The share must be read through a small local cache/prefetch of the
           current item (and the next), so a flapping link is a hiccup, not a dead film — and so a second
           play of the same thing can be local.
         - A TV THAT NEEDS ANOTHER COMPUTER ON IS A PRODUCT DECISION, NOT A CODE DECISION. At home it is
           a NAS; for a sold TV it means either the box ships with the TV, or purchases live on the
           server (docket 86) and the library share is the household's own. Decide that before the
           mount, because it is the difference between KSD-as-hack and KSD-as-product.
         - LIBRARY UNAVAILABLE IS A STATE, NOT AN ERROR BOX. One face: the wall still works, purchases
           still play from the local copy, and the reason is one line ("library not reachable"), never a
           dialog stack.
  done:  a cold boot with the share OFF comes up to the wall in the same time as with it on; opening a
         film or a track with the share ON starts within the §10 budget; unplugging the link mid-film
         stops playback with a named library-unavailable state and no hang; reconnecting plays the same
         item from cache without a second network read.

86  PURCHASE RECEIPTS, RESTORE, AND THE ARTIST INDEX THAT ASKS EVERYONE THE SAME QUESTION  [OPEN — law
                                                                                            gate]
  cue:   kmedia + identity/brand
  why:   Barticus 2026-12-01: the artists a user bought from are held on our server for two reasons —
         "we can be the user's backup" (unlimited re-download; system blows up, "we got their back") and
         "we can check the users artist list & if any of their artist have new info we download/give
         access to the fanArt & info". With the hard boundary he set: "this is NOT scan their library.
         we should never do that."
  the shape it takes, and it is better than the ask:
         - THE PURCHASE IS A RECEIPT, NOT A DEVICE LOCK. Bound to the kID hash (identity.md/kid.md —
           zero PII by construction, the name is a key-derived hash), so "sign in online and all their
           media is sitting there" is: present the kID, receive the receipt list, receive download
           pointers. No email, no name, no device binding, no DRM. Unlimited re-download is the promise.
           Unlinkability law is untouched: the shop learns "this kID owns these albums", never a person —
           a receipt you can read is the point of a receipt.
         - SCOPE THE BACKUP HONESTLY. The server holds masters + receipts for what was bought FROM US.
           It is not a backup of their own rips and imports unless we ship an upload/export bundle
           (worth having, separate rung). Do not promise more in the brand line than the receipt covers.
         - THE CLIENT NEVER SENDS ITS LIBRARY. Two options, both honour "never scan":
           (a) the client asks nothing about itself — the server computes "your artists" from the receipt
           and returns only the diff; or (b) brighter: ONE GLOBAL INDEX of the whole catalogue (artist →
           bundle version + hash), updated nightly, fetched by everyone. Every household's traffic is
           then IDENTICAL — the server cannot tell who asked — and the client diffs locally against the
           bundles it already holds. Recommend (b); it costs one static file and buys genuine
           indistinguishability.
         - ONE CHECK, AT CARD OPEN, NEVER PER PLAY. Coalesced and rate-limited; silent when offline;
           nothing renders a spinner over the wall; the engine never makes a request (kplayd stays
           network-blind — it plays what it is told).
  klink: identity.md, kid.md, kid-unlinkability.md, licensing.md (commerce split), docket 84 (the hub the
         index feeds), docket 85 (the library share), KWEB/mesh (an artist page that can also be served
         from a household's own box)
  done:  a fresh box with only the kID restores the receipt list and re-downloads a purchase; the artist
         check is one request at card open (or zero, when offline), the request is byte-identical for two
         different households (option b), no library path is ever sent, and a changed bundle downloads
         once and then renders from cache forever.

87  THE TICKER — ONE BOTTOM MARQUEE BUS, ITS QUEUE, AND THE BOOT PASS  [SPEC COMPLETE 2026-12-01 — awaiting build]
  cue:   ksd (chrome) + kmedia (artist class)
  why:   Barticus 2026-12-01: "should be just like a real TV — info marquees from right to left across the
         bottom of the screen ... like a 'Breaking News' on a broadcast", and the same surface carries
         artist promos ("up coming tour dates & anything the artist wants to promote") and system
         notices; "never a permanent bar but whatever the user time frame ... only if new info is
         available"; a switch to turn it off; and for Granny it may cross over live TV. Law amended the
         same day: notifications.md AMENDMENT 2026-12-01 (bottom, curtain band, announce-never-ask,
         motion is a setting, one bus + braille parity, three classes).
  geometry: the marquee lives on the CURTAIN band — the same black plane the cinema masking already
         owns — full width, hairline accent border, no coloured text background (theme.md). It is a
         layer, not a layout change: no slide resizes, no input region moves.
  motion (his sketch, made exact): right to left at a CONSTANT px/s (so long text is not a blur); a
         short dwell at entry (his "pause the marquee for a second or 2"); a minimum dwell before it
         leaves; the whole pass never longer than the user's notification time frame; and the ticker
         YIELDS — it must never gate a keypress, a pointer hit or a focus change (INPUT LAW, fullscreen.md
         §10: nothing in the chrome may sit on the press-to-first-frame path).
  queue discipline: one item per pass by default; coalesce ("3 updates available" beats three
         crossings); dedupe by event id; a repeat window so the same notice cannot loop; system before
         household before artist; and a hard cap — a ticker that becomes a feed is a ticker that failed.
  boot pass: after the system is up AND the checks are done, ONE crossing over the users' home screens
         and the landing — then gone (his words: "we can do it at boot, after full system is up & done
         any checks it needs"). Never an empty ticker, never a permanent bar, never on every boot with
         nothing to say.
  parity: every event is one bus with two faces — the sighted marquee and the braille line (optional
         chime). Same event, same instant, one source; a notification that exists only as pixels breaks
         a locked promise (blind-usable KSD).
  artist class: promos are tagged as such, only for artists the household owns (docket 86's receipt +
         index), never ahead of a system notice, never over content, and off by one switch. The
         anti-Spotify position is the reason: a promo that can be bought into a household's glass is an
         advertisement, and this bus is not an ad rail.
  what it never becomes: a news channel, a world feed, a scrolling badge for app badges, or a permanent
         bar. It announces; it never asks (a decision-capable notice belongs in CFC-pending).
  OPENING A NOTICE — THE FIRST-TOUCH CLAIM (Barticus 2026-12-01: "the middle button ... the first thing
         everyone touches to orientate the hand with the controller ... grab the remote, tap the button ...
         even if you have never touched a remote before". His requirement: Enter keeps the job, and it may
         never be un-true that Enter is the way back to normal). The pointer already exists (`action_id`,
         nullable, src/ui/notifications.zig, with Priority + priorityRank + group_count). The swap works
         because the CLAIM IS NOT A CLOCK, IT IS A FIRST TOUCH:
           1. During a TAKEOVER (alarm) Enter is unconditional and consumed by the compositor before any
              seat sees it. Never timed, never shadowed. "Grab & press" is always true here.
           2. During a mere TICKER, Enter claims the notice ONLY IF (a) Enter is the FIRST input event since
              the ticker appeared, and (b) the ticker is still in its visible entry dwell with the hint up.
              ANY other input — arrow, pointer, another key — revokes the claim instantly, because that is
              proof the person is driving the app and not reading the notice.
           3. Selection requires navigation, so the collision case is genuinely rare: a person selecting a
              card almost always presses an arrow first, which revokes the claim before they can select.
           4. THE WRONG ACTION MUST BE CHEAP: opening a notice is an OVERLAY over the current slide, and
              closing it restores the exact focus that was there before. A collision therefore costs one
              Back, not a lost film, a lost place or a lost song. Flawless = rare AND reversible.
         The hint ("ENTER = open") is only up while the claim is live, so the state and the binding can
         never disagree; when the hint fades, Enter is the app's again — deterministically, at a moment
         the user can see. A dedicated `i`/info key stays available as an alternative, never a
         requirement. AND THE CLAIM IS DRAWN: while it is live, the QUIET edge marks are up (the same
         mark as the alarm's, thin and still rather than bold and pulsing — notifications.md §13), so the
         claim window is a thing on the glass and never an implied timer. Quiet marks only when the notice
         has an action_id; a notice with nowhere to go claims nothing.
  STATIC LEAD, SCROLLING DETAIL (proposal) — his "stop at the point that gives Granny the most info" is
         better solved structurally than by timing: every actionable notice carries a short NON-SCROLLING
         lead ("Update ready — i to install") that fits without moving, and only the detail scrolls. The
         most informative point is then permanently on screen, for every notice, instead of a 2-second
         window the reader has to catch.
  PRIORITY x MEDIUM (proposal awaiting his word; he asked "urgent things should or shouldn't come over a
         movie?"). The enum already exists and already ranks: critical / high / normal / low
         (src/ui/notifications.zig, priorityRank 0-3, plus group_count for burst collapsing). Recommend:
           critical  crosses EVERYTHING, film included — it is house life-safety (notifications.md §10).
                     House audience only; never scoped to a person.
           high      crosses LIVE TV and the home screens, never a film. A film is a cinema; a delay of
                     one film is the price of the promise.
           normal    home / ticker lane only, never over content.
           low       only when nothing higher waits, home only.
         ALSO: the code's critical comment says "pauses the stream" — the FILM model. On a live rail that
         would mean a drop, so a smoke alarm would black the channel. Over live TV a critical notice
         CROSSES and the stream keeps playing; it never pauses or drops it.
  klink: notifications.md (amendment), fullscreen.md §3/§10, chrome.md, theme.md, curtain rendering,
         input-trust.md, docket 86 (artist index), docket 84 (the hub that can also show the same info
         stationary), braille line (kbrain/ktty parity path)
  done:  a system notice crosses the bottom once over the home screens after boot, is read cleanly from
         the lounge at 3 m, never blocks a keypress, and appears in the braille line in the same instant;
         the same notice crosses over LIVE TV but never over a film; a promo for an artist the household
         does not own never crosses at all; the motion setting (marquee / static / off) is honoured per
         class; and with the time frame expired nothing is on the glass.

88  THE ALARM — TAKE THE ONE SLOT, TELL THE STORY, HAND IT BACK  [88A PRESENTATION: SPEC COMPLETE — build LAST; 88B THE EVENT: POSTPONED, assertion-only]
  cue:   ksd (chrome) + ksound (the slot) + kmedia (the verb)
  why:   Barticus 2026-12-01: "ksound only plays 1 thing at a time & we have already [designed] a way for
         ksound to fall back to what it was before — designed for YT videos & music returning after the
         video plays SO we just do the same thing BUT for alarms & movies, TV & music ... we flash the
         screen & take over the sound with an alarm of our own ... we do nothing to the TV, BUT a movie
         can pause ... just let it keep playing in the background but the sound & banner tells the story
         ... if alarm -> press enter to quit the alarm & return to normal viewing". Reusing the existing
         one-slot design is the whole point: no new audio path, no mixer, no second stream.
  THE HALF THAT IS NOT WRITTEN DOWN: play-handoff.md locks the PREEMPT half ("one player, one truth",
         kplayCloseAny first — the previous tune/film stops, the new one starts), and ksound owns the
         floor. The HAND-BACK half — what was playing returns, and where — is not in any law doc today;
         it exists as intent ("music returning after the video plays"). An alarm needs it, so it gets
         written here and then into play-handoff.md: a preemption records a RESUME TOKEN (what, where,
         and whether it may resume) and the slot release replays it.
  the recipe, by medium (his lines, made exact):
           music   the slot is taken; the file keeps its position; on dismiss it RESUMES where it was.
           film    the ONE verb we may send is pause (a film can pause); on dismiss: resume + the sound
                   comes back to it.
           LIVE TV NO VERB AT ALL. The rail keeps decoding and the picture keeps playing; only the sink
                   changes hands. On dismiss the sound returns to it — still live, nothing lost. This is
                   "we do nothing to the TV" and it is why an alarm cannot break fullscreen.md §3.
           browser video  like a film (pause/resume) — the case the restore was originally thought for.
  four channels, one event: screen flash + bottom banner + the alarm's own sound + the braille line. The
         banner is where the words go ("Kitchen smoke alarm"); the sound and flash are the attention, the
         banner is the story, the braille is the parity.
  choreography (three stages, never two): BANNER IN (forewarning, "something is about to happen", input
         untouched) -> LOGOS ARMED (the two edge marks pulse = input is the takeover's now; this is the
         moment "if I push enter now it is for the takeover") -> DISMISS (logos stop FIRST, then the banner
         clears, then input returns and the resume token plays). The logos arm last and release first, and
         they are reserved for takeovers — a ticker never shows them, so the signal stays honest.
  bounds (so it is an alarm and not a terror device):
           - flash capped at 3 Hz (WCAG 2.3.1) and switchable off with sound + banner kept.
           - volume: the alarm may raise to a safety FLOOR even when the set is muted (an alarm that obeys
             mute is not an alarm), it never goes to maximum, and it restores the EXACT prior level. ksound
             is the sole loudness governor, so this is a ksound class — never an app's choice.
           - time: an undismissed alarm STEPS DOWN (re-announce at intervals, then a quieter reminder) —
             a permanent siren trains a household to ignore sirens.
           - coalescing: a second alarm of the same source joins the first (group_count already exists);
             sirens never stack.
           - ENTER dismisses because the takeover is VISIBLE — the marks are pulsing, the banner is up,
             the sound is ours. A visible mode may own a key; a clock may never (notifications.md §12: that
             distinction is the rule).
  not a notice: `critical` is a notice priority and never takes the sound; only the ALARM class (house,
         life-safety) takes the slot. Otherwise a failed update screams.
  scope of the claim (Barticus 2026-12-01: "do we need the controls done right first & then we know what
         it is we are taking over, or is it just 'whatever the controls are we just pause the input'?"):
         BLANKET OVER THE REMOTE, NEVER PER APP'S CONTROL SET. The compositor consumes the key before the
         seat and the app is never told it existed, so the claim is app-agnostic and does not wait on the
         media controls being re-cut. Today's controls are wrong and do not display properly — that is its
         own docket, and it must not shape this one (designing the takeover around today's wrong controls
         would inherit them). v1 scope: keys only; pointer and touch untouched.
  per-player half: the PAUSE VERB and the RESUME TOKEN are per-player machinery — that is why the token is
         the first build item. A player with no working pause verb degrades gracefully: treat it like a rail
         that must not be paused — the sound is still taken, the picture keeps playing, nothing breaks,
         because nothing was assumed.
  the job rule: the takeover claims sound, glass and braille — never a process. No signal, no stop, no
         interrupt to anything that is not a player taking the pause verb; a push, build, backup, upload or
         copy runs to completion, deaf to it. And ENTER is never stolen from a seat in text entry (a
         terminal with a foreground command, a password field, a confirm prompt): there the alarm still
         sounds and still draws, the notice key dismisses, and Enter keeps going to the work.
  SPLIT 2026-12-01 (Barticus: "the alarm is really some time off ... i dont even know the frequency we need to
         be listning on & is it the same signal in all contries ... it is actually the LAST thing that needs
         to be built in all of the notifications, & only if we can do it with 100% certainty ... with a
         placeholder for when we get time & connections to the standards of each country"):
         88A PRESENTATION — buildable now and worth building: the takeover, the arming, the marks, the
             banner, the one slot, the resume token, the step-down. It needs an EVENT, not a detector.
         88B THE EVENT — POSTPONED INDEFINITELY. Code-level placeholder plus a docket; NOTHING on the glass.
             Entry is ASSERTION-ONLY, three legitimate sources: a paired certified device reporting a state
             it already decided, a person pressing the alarm key, a partner integration. Never acoustics.
             THE SHAPE IT WILL TAKE (notifications.md §16, Barticus' future-me): hardwire the alarm's
             dry-contact relay into the KROUTER, which is always on and already holds the roster — one
             trigger, one fan-out to every machine it is boss of, WoL as a doorbell (magic packet carries
             nothing; the machine wakes and PULLS the event). No cloud, no acoustics, no crossovers. Read
             the relay, never the sounder line (galvanic coupling voids the device's certification), and
             the detector's own siren stays the PRIMARY alarm — KSD is a second voice, never the only one.
             LOCKED NOW because it is cheap and prevents a wrong build: the krouter roster carries each
             machine's MAC and WoL capability, and the alarm event accepts a krouter assertion.
             GATES (all four): the standard for every country we sell in; the tone and speech patterns
             written down per standard; a supplier partnership that owns the claim; a certification path.
             notifications.md §15. Not the same signal anywhere: EN 14604 / UL 217 / AS 3786 / GB 20517,
             T-3 vs T-4, ~3 kHz vs 520 Hz low-frequency, and many modern detectors SPEAK.
         So the v1 trigger is honest and small: an IPC/dbus assertion ksd.alarm.raise(source, kind, text).
         The lane is not vapourware — a person can raise it today, and the presentation is what ANY future
         detector would need anyway.
  the tone lives in the image: an alarm may never depend on the library being reachable (docket 85: the
         share can be asleep, the network can be down — that is exactly when a fire happens). The alarm
         sound ships in the OS image and is playable with no library, no network and no session.
  klink: notifications.md §10/§11, play-handoff.md (hand-back clause to be added), ksound law/sound.md,
         kmedia Player pause/resume, fullscreen.md §3, braille line
  done:  an alarm during a film pauses it, takes the sound, flashes within the cap, shows the banner and
         the braille line, and ENTER returns the film resumed at its frame with the sound back at the exact
         prior volume; the same alarm during live TV leaves the picture untouched and hands the sound back
         to the still-live rail; the same alarm during music resumes the track where it was; muted set,
         alarm still heard; second alarm of the same source does not stack; undismissed alarm steps down.

89  A READER MAY NOT CHARGE A MISS THE PRODUCER'S INTERVAL — the boot-race audit  [OPEN — rule proven on
    one pair, sweep not done]
  cue:  ksd
  why:  boot 27 (CENSUS 02:00). The weather column polled once at ~kernel+5 s, missed its file by ~17 s, and the
        ten-minute gate it charged that MISS outlived an 84 s session: moon only, no numbers, and not one log
        line — which reads on the glass as "the widget was never wired". The rule is general: any KSD reader
        that rate-limits itself AND starts at boot runs BEFORE its producer, and a silent miss path turns a
        timing bug into a wiring hunt.
  klink: the weather column (fixed aeea9b9: 10 min after a reading, 15 s after nothing), the network widget's
         own scan, the stream watcher, the audio census, the .home and UserHome card passes, and every `body`
         act in the bill that writes a file another act reads
  done:  every reader on KSD either retries a MISS on a short gate (<=30 s) while keeping its success cadence,
         or is proven not to gate on a miss; each prints ONE line for absent and ONE for recovery, so a boot
         block can be read without opening the source. Audited in a census table when swept.
  also:  the .home card's SIGNALS section still prints the v1 "no data" stub beside the beacon (the WEATHER
         half was wired in dd95d75). Retire it or wire it when the beacon has a feed — do not wire it to a lie.

93  THE DOWNLOADS BALL MARK — VERTICAL, ONE LIT, THE BROWSER'S TURN  [PARKED — kbrowser has no downloads surface yet]
  cue:  ksd
  why:  Barticus retired the balls from the weather column (2026-12-02: "the balls are too much for there
        … the moon border color in the warning color is more our style, simple & obvious") but kept the
        mark FOR DOWNLOADS: "for downloads they should start small at the top & big at the bottom virtically
        … 1,2,3 displays ONLY the one in focus". The reference implementation was MOVED, not deleted:
        KidulWM/src/util/load_balls.zig — VERTICAL, small at the top and big at the bottom, exactly ONE
        lit at a time, the other two not painted at all. Proven headless in KidulWM (`zig build
        kwidget-test`: 6.4 / 9.9 / 14.1 px small->large, exactly one lit, pan phase walks on a 420 ms step).
  klink: kbrowser's downloads surface (its OWN repo — copy the four numbers, not the module), Bob's Dot
         (the sibling lit-crumb primitive, skill bobs-dot), the archive drawer's roster, and GRANNY: a
         download must read as downloading / done / failed with no number and no text.
  RULED 2026-12-02 (his word, the same evening): "i am liking the idea of a 'breathing ball' ...
        a slowly breathing single large ball 'so it fades in & out like our ktty cursor timing' & when
        finished it stays solid & maybe a little glow around until the user looks at it 'as an
        indicator that you havent looked at it yet' that goes when the user looks at the download".
        So the THREE-BALL mark above is SUPERSEDED as the indicator: ONE ball, centred at the VERY
        BOTTOM of the landing ("so nowhere near your face or 3rd eye"), breathing while a transfer
        runs. load_balls.zig stays (his 1,2,3 idea, proven headless) — do not delete it; it is the
        multi-download surface if that ever exists, not the default mark.
        THREE STATES, ONE DOT, NO NUMBER, NO TEXT:
          RUNNING — breathing: opacity faded in and out, never toggled. The rule is ktty's, verbatim
                    (src/renderer/cursor.zig:83 "A blinking cursor is still rendered (opacity is
                    faded, not toggled)"). READ ktty's blink timing before picking the period; do
                    not invent a number. Motion is the word "alive".
        RULED AGAIN (second pass, same night) — THE BALL TAKES THE WORD'S POSITION: "the download
        ball is centered at the bottom 'takes over the word History position & when finished it says
        Downloads' ... 'the warning color that Granny already knows the burnt orange from the beacon
        & moon for a failed download ... a border around the ball goes warning orange if failed &
        simply states Downloads if it was successful'". So the mark is the SECTION HEADER of the
        Downloads row, in the slot where "History" would sit, bottom centre — not a corner badge.
          RUNNING — breathing ball in the title slot (opacity faded, never toggled, clock-derived).
          DONE    — the ball RESOLVES INTO THE WORD "Downloads": calm, labelled, nothing moving. This
                    is why the stillness rule survives: the ball is REPLACED, never frozen, so a ball
                    still on the glass always means running, failed or unseen — never "finished".
          UNSEEN  — the neutral house glow around whatever is in the slot (ball or word) until the
                    Downloads row gains FOCUS, not when the file merely exists.
          FAILED  — the ball STAYS, wearing a RING in the warning burnt orange (the beacon/moon ink).
                    No red, no text, no flash.
          TWO DECORATIONS, TWO MEANINGS, NEVER SWAPPED: glow (neutral house ink) = not looked at;
          ring (burnt orange) = failed. His own words on the ink: "we must be addicted to that burnt
          orange? but it says so much with so little & that is what we like." One ink, one meaning is
          the entire reason it works — the day burnt orange means a second thing it means nothing.
        RULED THIRD PASS (same night) — THE RING BREATHES, and the mark is an EDGE INDICATOR:
          "the ring can breath 'same as the moons ring' >>>> the balls are our subtle indicators >>>> not
          in your face ... 'literally not in YOUR face but on the edges of screen as a subtle indicator
          that there is something to go to if you want to' ... 'we could do the same with the word
          Download have it breathing & warning color BUT the ball is so much more US & just an
          indicator'".
          So: the failed ring breathes on the SAME timing as the moon's warning rim — 3600 ms, cosine,
          clock-derived, floor 0.35 (docs/law/breath.md, and the moon itself was slowed from 2400 for
          exactly this reason: "a bit quick for Granny, she may call it flashing color BUT what we want
          is breathing color"). Breathing colour, NEVER flashing. And the alarm is NEVER a word: a word
          can breathe and still be furniture; a ball at the edge says "something here if you want it"
          without asking to be read.
        ALSO RULED: the Downloads-above-History layering costs nothing, because the user CAUSED the
        download — "if the user downloads something they will be looking for it, so coming in on top of
        the history becomes moot in my thoughts as the user did it"; and it lands three presses from the
        landing, not six. Muscle memory is not broken by an event the user performed.
        Enter on a FOCUSED download opens it in kfiles — the browser shows the transfer, kfiles owns
        the file (this docket's klink already names kfiles as the one Downloads surface).
  done:  a download running draws ONE breathing ball in the Downloads title slot at the bottom centre;
         on completion the ball resolves into the word "Downloads" carrying the neutral unseen glow
         until that row is focused; failure keeps the ball with a burnt-orange ring; Enter on a
         focused download opens kfiles ON that file with the options on the right half; the state
         reads at 4 m with no number and no text; and a headless harness renders any phase from the
         CLOCK (derived, never accumulated).

## DOCKET — NET LEASE TAX: cycle 1 never gets its ACK (8 s on every boot)
  cue:   ksd
  why:   boot 32 (CENSUS 10:26): OFFER 5439, REQUEST 5439, 12 pkts / 8000 ms window / no ACK,
         fresh DISCOVER 13495, ACK 13559, bound 13563 — and the same shape on the six boots before
         it (bound 13543-13629). Cycle 2 ACKs the SAME address in 30 ms, so the wait is not the AP
         and not the radio; it is something in cycle 1's request or in the lens that reads the ACK.
         Everything above the link (weather, browser, page loads) inherits the 8 s.
  klink: knetd's dhcp state machine and its pkt window, /mnt/ksd/etc/resolv.conf as the lease
         witness, the weather producer's retry gate (it misses the lease by 1.5 s because of this).
  done:  two consecutive boots where "dhcp bound" lands at ~5.5 s (cycle 1 ACKed), and the packet
         window shows the ACK that cycle 1 currently misses.

## DOCKET — WEATHER GATE: a 10 s retry on an attempt that missed the lease by 1.5 s
  cue:   ksd
  why:   boot 32: kweather-fetch per boot = conf -> NameServerFailure (retry 10 s) ->
         NetworkUnreachable (retry 10 s) -> success, so the numbers land ~20-25 s after the act
         seats. The middle attempt fires ~12 s, the lease binds at 13.56, and the 10 s gate is
         charged to a miss. The compositor's own reader already learned this (2 s on a miss, long
         gate on a good reading — boot 27's fix); the producer has not.
  klink: the weather column's loader (kwidget_weather), the amber breathing moon (the wait's own
         signal), knetd's lease instant, ksound's "SOUND=magic" patience rule (same class: never
         make the user wait on a clock that knows better).
  done:  a boot where the reading is on disk within ~3 s of the lease, with the producer's log
         showing a short gate on a miss and the long one only after a success.

## DOCKET — BREATH: 66 ms step, 117 ms worst gap (the cadence does not hold)
  cue:   ksd
  why:   boot 32's one loader line: 259 frame(s), worst gap 117 ms, worst paint 25 ms. The paint is
         cheap; the tick/schedule path is losing ~1.8 steps, which is exactly the "a bit stuttery"
         he reported on boot 31. Do not shorten the step and do not buy a cheaper surface until
         the gap is understood.
  klink: server.zig's weatherLoadTimer/netTimer re-arm path, pairRepaintAll's scheduleFrame, the
         breath witness line itself (it must keep reporting both halves, frames and gaps).
  done:  a boot whose loader line reads worst gap <= 70 ms with the same 66 ms step, on the 4K.

## DOCKET — THE MARK SWEEP: dead masks in the tree, no DM on the glass
  cue:   ksd (housekeeping — fires AFTER the boot verdict on e9113c2)
  why:   docs/law/mark.md §5A-B, corrected by Barticus: "we dont have a dm on KSD ... we kboot
         straight past it". VERIFIED: the drive has no kiduldm, and the seating plan's bill files
         seat the face (`kidulwm`) -> /usr/local/bin/kidulwm-session directly, so kboot -> seatd ->
         the compositor is the whole path — there is no login screen in it. That makes
         src/dm/render.zig's embedded emblem_mask.png dead on the glass and alive in the tree
         (kiduldm is seated nowhere; only the mark-test harness runs its renderer), and
         src/ui/assets/bob/logo.png + src/ui/assets/ksd_logo_mask.png are embedded by NOTHING.
         Three more generations of the house symbol for a later session to trip over. Census of
         every app repo (kfiles, kidul-browser, kmedia, kbrain, kweather, ksignals, ktty): NO app
         ships a mark asset of its own — the compositor is the only surface that draws the mark,
         and it is already correct. So this is housekeeping, not a visual call.
  klink: mark.md (the law), emblem.zig (the only painter), src/dm/render.zig + src/dm/test_mark.zig,
         build.zig's addAnonymousImport("emblem_mask.png"), the three dead PNGs, and the ARCHIVE-
         NEVER-DELETE rule (retire to docs/archive or the drive's archive, do not rm).
  done:  a grep of src/ returns exactly ONE embedded emblem raster and ONE painter — the DM's
         renderer either switched to emblem.zig (only if a DM is ever seated) or retired with its
         mask. NOT A TARGET: src/ui/assets/ksd_logo_mask.png is KEPT — mark.md §6 parks it as the
         one sanctioned secondary mark (the KSD monogram he still likes); it is never deleted, and
         no placement docket exists until Barticus names a place.

94  THE COLD CARD — DECODE OFF THE RENDER THREAD  [OPEN — small; the residual of §Warm]
         STATE 2026-12-02 20:35 — THE WINDOW HALF IS DONE (kmedia f3e0f5b): prewarm no longer
         warms focus ±1; it warms the range the frame PAINTS plus a row each side plus the
         focused row, one decode a frame, so every drawn tile has art by frame 5 (landing) /
         frame 9 (grid) and a focus move no longer lands on a blank card. The decode is still
         ON the UI thread — it just happens ahead of the draw instead of at it, and the
         residual is one ~86 ms frame while a fresh window fills. So what is left here is the
         WORKER: zero inline decodes outside the focused card would drop that hitch to nothing.
         Prior STATE 18:09 — the FIRST pass over a fresh category still
         paid one decode per new card: 26 ms mean / 61 ms max per render across 12 renders on
         the bench library. The cache makes every later look free (9 ms back-pass, 2 ms pill hop). Fix shape, not yet ruled:
         prewarm already knows which slots it wants — decode them on a worker and wake the
         compositor when a surface lands (one `needs_redraw`, no polling), with the sync path kept
         for focus so the centre card is never late. Music is the same shape (folder.jpg per album).
         why:   Barticus's own test is the TV, not the bench — "snappy" has to hold on the glass.
  cue:   kmedia
  klink: art-chain.md §Warm (the numbers), Wall.zig prewarm/decodeCached/art_cache, the client's
         event loop (Wayland.zig, event-driven by design — a worker may only SET a flag, never
         poll), and kplayd's rule that the UI thread never blocks on media I/O.
  done:  the first look at a fresh category renders every card it draws with no inline decode
         (instrumented: decode calls on the render thread = 0 outside focus), and the bench's cold
         pass mean drops to the warm back-pass's. No behaviour change when a decode fails.

95  THE OTHER TWO `$HOME` PATHS UNDER KSD — LIBRARY CACHE AND WATCH STATE  [OPEN — small; the same root cause as the bare TV pill]
         STATE 2026-12-02 18:33 — the TV-pack fix proved what the client's $HOME really is on KSD:
         the CONDUCTOR's dir (/var/lib/kidulwm, uid 990 mode 0770), which the uid-1001 client
         cannot even traverse, and kplayd gets an EMPTY env. TvChannels now carries a candidate
         list; the other two HOME-derived paths in the same process still do not:
           src/App.zig  cache_path  $HOME/.local/share/kmedia/library.cache  -> CORRECTED 2026-12-02
                                    22:18: the shelled mkdir DID fail, but for a different reason than
                                    $HOME (system() dies under the compositor's inherited SIGCHLD
                                    ignore — see the 22:18 census card), and the cache DOES persist:
                                    fopen("w") overwrites the existing file in place, which is why
                                    library.cache carries this boot's own mtime. It now uses the same
                                    mkdirp helper (kmedia 0fd3e21) and needs nothing more here. The
                                    $HOME ownership exposure below still stands for a CUED uid-1001
                                    client.
           WatchState.path          $HOME/.local/state/kmedia/watch.state    -> read fails (no
                                    usage ordering) AND writes fail, so "usage IS the vote"
                                    (live-tv.md §Ordering) does not persist on the drive — the
                                    18:09 commit that mirrored host TV ordering is therefore
                                    unproven there by construction, not by luck.
         Do NOT "fix" it by pointing writes at /home/kidul: that home is uid 1000 mode 755 and the
         client is uid 1001 — reads work, writes cannot. Either name a writable uid-1001 state dir
         in media.env, or stop deriving media paths from $HOME at all (the honest endgame).
  cue:   kmedia
  klink: docs/law/live-tv.md §Ordering; App.init; WatchState; the `export HOME=/var/lib/kidulwm`
         line in /usr/local/bin/kidulwm-session; and TvChannels.packCandidates (the pattern to copy).
  done:   on a KSD boot, watching a channel twice leaves a watch.state line on the drive and the TV
         pill lands on the most-watched channel after a restart; library.cache exists under the
         drive's media store and a restart does not rescan.

96. PLAYBACK CONTROLS — what the body can do while a film is running  [OPEN — SPEC FIRST, no code]
         cue:   kmedia
         why:   Barticus, 2026-12-02, straight after the wall's fan art landed: "after we get this
                loading properly we should actually start on the 'controls of the playback'".
                This is the next build after the wall, by his word, and it is a DESIGN docket
                first: what a viewer can do mid-play (pause, seek, skip, subtitle/audio track,
                next episode, back out to the wall) and what each one does when the source is a
                live rail rather than a file. The ledger already knows two sharp edges: the live
                rail REFUSES pause/resume and logs "live rail DROPS" (2026-12-01 09:45 cut), and
                nothing currently paints a control surface on the glass at all — the keys are the
                only grammar.
         note:  Do not invent the key map here. His standing rule: "Freeze as docs/law spec BEFORE
                code." The first deliverable is a law page (docs/law/controls.md) with the control
                set, the live-vs-file behaviour table, and the pixels it costs — then the code.
         klink: kmedia/docs/law/live-tv.md (live rail semantics), Player.zig (the current key
                grammar), docs/law/ui.md (the playing surface), the 2026-12-01 pause/resume refusal.
         done:  the control set is frozen in docs/law/controls.md, and on a KSD boot every control
                in it works on both a film and a live rail — proven on the TV, not the bench.

97  THE COMPOSITOR HANDS ITS SPAWNED APPS AN IGNORED SIGCHLD — reset it in the child  [OPEN — small; his call, it is a compositor build]
         state: KidulWM/src/main.zig sets SIGCHLD to SIG_IGN so spawned children auto-reap, and an
                IGNORED disposition survives fork+exec — so every app the compositor launches
                inherits it. glibc's system() then cannot wait for its own /bin/sh (waitpid ECHILD)
                and returns -1 for EVERY command. Proven 2026-12-02: it silently disabled the whole
                thumb cache in the kmedia client (the 22:18 census card), and ktty's io_exec already
                logs "error killing process group pgid=N err=.SRCH" from the same auto-reap.
                kmedia no longer depends on system() (src/mkdirp.zig, 0fd3e21), so nothing is
                broken by this; the docket exists so the NEXT app that shells out is not sabotaged.
         fix:   in spawnCommand's child, after fork and BEFORE execve, restore SIGCHLD to SIG_DFL
                (and consider SIGPIPE with it). Parent keeps its auto-reap; children get a sane
                environment. Requires a kidulwm ReleaseSafe build + deploy + one boot.
         klink: KidulWM/src/main.zig (the sigaction), src/server.zig spawnCommand, kmedia/src/mkdirp.zig
                (the reason this exists), ktty io_exec's killpg ESRCH, scope/law: nothing here touches
                KSD's organs.
         done:  a spawned app can `system("true")` and get 0 on the drive, while the compositor still
                reaps its own children with no zombies (check: no increasing defunct count over a
                session), and ktty's killpg lines stop reporting ESRCH.

## DOCKET — HOME GAINS A DEPTH (Barticus 2026-12-03, docs/law/flow-leave.md amendment)

NOW (small, and it unblocks every landing): `at_home` gains `depth: u8 = 0` on the existing state
message (src/ipc/message.zig), carried into `Window.at_home` (src/window.zig:71) alongside the bool.
Painters key on depth: kwidgets when `depth == 0`, the face when `depth <= 1`. Walk up restores in
reverse. Draw it in the browser landing and the media/library landing in the same pass.

WHY NOW: the browser walk is being built; if the chrome keeps keying on a boolean it will be switched
off wholesale on the first movement and the face goes with the furniture — the exact thing Barticus
ruled against. Depth first, then the landings.


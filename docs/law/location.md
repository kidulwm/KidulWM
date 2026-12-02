# LOCATION — ONE ANSWER, THREE WRITERS, ONE CELL

STATUS: LOCKED 2026-12-02 01:05. Barticus: "make the double act a triple act" and
"if the channels can come from the same 'enter location' that would be great".
Owner of the write side: docket 91 (the one atom for every setting). This file is
the law the atom obeys; it is not a settings screen.

## A1. THE ATOM

One question, one answer, one file:

    /etc/kidulwm/location.conf     0600 root   the ONLY place the position lives

        [location]
        location_name = Toowoomba
        lat = -27.5598
        lon = 151.9507

        [tv]
        pack = au-qld

Three writers read it, and nothing else does:

    1. WEATHER   kweather-fetch reads [location], asks the forecast API, writes
                 /run/kidulwm/weather/home.json (0644). The column's numbers.
    2. CLOCK     the same answer installs /etc/localtime (a 419 B TZif copy;
                 glibc reads it directly, so the box needs no tzdata tree).
                 This timezone is the CLOCK COLUMN's own setting — a box whose
                 clock says UTC is a bug wearing a feature's clothes (see A4).
    3. CHANNELS  [tv] pack names the regional channel list already installed at
                 /usr/share/kidul/tv/<pack>.m3u; kmedia's wall loads every .m3u
                 there and a household override still wins. The atom's job is to
                 place the right pack, never to invent its contents.

STATE 2026-12-02 (where writer 3 writes on THIS box): the drive's
/usr/share/kidul/tv/ is EMPTY — the shipped au-qld pack is archived to
/mnt/ksd/var/archive/packs/ and kmedia's wall reads only the household
~/.local/share/kmedia/tv.m3u (34 channels, every one with tvg-logo). So the atom
must move the household list OUT of the way in the same transaction as it places
a regional pack, or place nothing: two packs for one region do not merge (dedupe
is by slugged channel name, "ABC TV" != "ABC TV (QLD)") and the wall fills with
near-duplicate cards. Placement is docket 91's call at build time; the law's
intent (one region, one list) is unchanged.

Derived for free, never stored: is_day and sunrise/sunset (the forecast API
answers them from the same cell), "seven days" (same request), and the guide's
times (they are the local clock, i.e. writer 2). Units by region belong here too
when [display] is added.

## A2. WHAT MAY LEAVE THE BOX

The rule is not "nothing leaves". It is: the box never hands anyone a position it
did not have to, and never a precise one.

    COORDINATES   Only the CENTRE of a 0.05-degree cell (~5.5 km, 0.05*111 km).
                  The exact lat/lon never leaves: not in a URL, not in a header,
                  not in a log line. kweather-fetch rounds before it asks and
                  logs the cell, never the house — and the request is the same
                  cell for every household in a 5 km square, which is the whole
                  point (a cell is not a person).
    THE ROUTER    The household's CPE, and therefore the ISP, sees every DNS name
                  and every destination IP. That is the FLOOR of what any home
                  box can promise. Accept it, or tunnel it (A3). No amount of
                  application design removes it.
    STREAMS/CDNs  Every IP-delivered channel learns the household IP (city-level
                  geolocation, and one stream host learns "this house watches
                  Racing 1"). Unavoidable for IPTV; it is a tunnel question, not
                  an app question. No x-tvg-url in our packs, on purpose: an EPG
                  pointer is one more beacon that learns where the box is.
    THE BROWSER   Sees the public IP and everything JavaScript can ask the device:
                  timezone, locale, screen, fonts, WebGL. NOT acceptable outside
                  a brig (A3) — full stop.
    EMAIL         Nothing about a mailbox is baked into this box. When mail is
                  used, it is the sender's IP in Received headers that carries
                  the position; strip and tunnel, or do not send.
    NOTHING ELSE  No NTP client (no beacon; drift is a known accepted cost), no
                  telemetry, no analytics, no location permission API, and no
                  place name in the hostname (ksd-tv says what the box IS, not
                  where it is).

## A3. THE BRIG RULE FOR LOCATION

A brig isolates a process; for LOCATION specifically it must do three things,
because a network namespace does not hide a timezone:

    1. egress shape     that is the netns' job, and it is what makes "which IP do
                        I look like" not a position question.
    2. UTC inside       the sandbox is handed TZ=UTC and must NOT see the box's
                        /etc/localtime — a local offset is a region, and a region
                        plus an IP is a household.
    3. no position file no mount of /etc/kidulwm anywhere in the brig, ever. The
                        chrome and the assistant door already prove a brig's
                        mounts are an explicit list; keep it that way.

This is why A2's browser and email rows are OWED rather than DONE: identity-
bearing traffic (a page that runs someone's code, a mailbox) must be the traffic
that is tunneled, and today it is not. The cell TYPES themselves are docs/law/
cells.md (pen / brig / plank, auto-seated by the usher); this section is the
location wall those cells must add, and cells.md carries the same three rules so
a cell builder meets them where the cells are built.

## A4. WHAT IS TRUE TODAY (audited 2026-12-02 01:00 on the drive)

    location.conf            0600 root; joe cannot read it; the fetcher runs root   DONE
    fetcher egress           cell only, TLS, API name visible to the router       DONE
    fetcher log line         cell, never the house (it printed four decimals      DONE
                             before tonight — that was the one leak in our code)
    drive clock              WAS UTC: no /etc/localtime and no tzdata on the      FIXED
                             drive, so the clock column rendered 15:00 while the
                             room said 01:00 AEST. One 419 B TZif fixed it; the
                             chroot now prints AEST, matching the host to the sec.
    drive browser            WebKit's sandbox is OFF in the drive launcher        OWED
                             (WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1) and no
                             netns: the door is bounded uid, NOT a brig. Pages
                             therefore read the public IP and the local timezone.
    workstation browser      WebKit sandbox on                                        OK
    email                    host-side, no brig, Received headers carry the IP    OWED
    DNS                      resolv.conf says the router; every name goes to the   FLOOR
                             CPE. Household choice: tunnel or move to DoH.
    NTP                      no client at all                                        OK
    channel pack             au-qld.m3u, 26 channels, no EPG pointer, every URL    DONE
                             probed live before install
    broadcast TV             no tuner (no /dev/dvb on the drive): an aerial would
                             make the box its own location oracle with zero      HARDWARE
                             disclosure, which is the strongest answer there is.
    logs                     NOT secure yet. Known, securityBob's docket, before   KNOWN
                             production. Until then nothing in this lane writes a
                             coordinate to any log.

## A5. ORDER OF WRITES, AND WHAT IS STILL MISSING

    1. weather conf  (exists, root:root 0600)
    2. clock         (exists for this box: Australia/Brisbane TZif)
    3. channel pack  (exists for this box: au-qld)

Owed: a shipped tzdata SUBSET (a dozen zones is a few kilobytes) so a product box
picks its zone without the host's tzdata; [display] units; and the settings atom
that asks the one question and performs these three writes as one transaction —
if the clock write fails, the weather conf must not claim a new place.

## A6. NON-GOALS

No geofencing. No "nearby". No per-app location permission API. One box, one
answer, one file. An app that needs a position asks the atom to make a write; no
app is ever handed coordinates.

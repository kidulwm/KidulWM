# LEDGER — Release Calendar (lunations, house time UTC+10)

Populated 2026-11-30 by bobdotrix. Computed with Meeus, Astronomical Algorithms ch. 49
(new moon, including the A1..A14 planetary terms), TT->UT by 69 s, then to house time.
Cross-checked against timeanddate/Sydney on six cycles — every one matched to the
minute — and against the two 2026 eclipses (17 Feb annular, 13 Aug total), which must
fall on a new moon and do.

Rule (law/release-cadence.md): the new moon is the GO. The candidate is frozen at
moon-7 and verified by moon-3. A moon after 18:00 house time publishes the next day;
both dates are recorded below so the year reads true.

Recompute, never copy: the table is regenerated each December for the following year.

| # | new moon (house, UTC+10) | time | UTC | publish |
|---|---|---|---|---|
|  1 | Wed 09 Dec 2026 | 10:51 | 09 Dec 00:51 | 09 Dec |
|  2 | Fri 08 Jan 2027 | 06:24 | 07 Jan 20:24 | 08 Jan |
|  3 | Sun 07 Feb 2027 | 01:56 | 06 Feb 15:56 | 07 Feb |
|  4 | Mon 08 Mar 2027 | 19:29 | 08 Mar 09:29 | 09 Mar |
|  5 | Wed 07 Apr 2027 | 09:51 | 06 Apr 23:51 | 07 Apr |
|  6 | Thu 06 May 2027 | 20:58 | 06 May 10:58 | 07 May |
|  7 | Sat 05 Jun 2027 | 05:40 | 04 Jun 19:40 | 05 Jun |
|  8 | Sun 04 Jul 2027 | 13:02 | 04 Jul 03:02 | 04 Jul |
|  9 | Mon 02 Aug 2027 | 20:05 | 02 Aug 10:05 | 03 Aug |
| 10 | Wed 01 Sep 2027 | 03:41 | 31 Aug 17:41 | 01 Sep |
| 11 | Thu 30 Sep 2027 | 12:36 | 30 Sep 02:36 | 30 Sep |
| 12 | Fri 29 Oct 2027 | 23:36 | 29 Oct 13:36 | 30 Oct |
| 13 | Sun 28 Nov 2027 | 13:24 | 28 Nov 03:24 | 28 Nov |
| 14 | Tue 28 Dec 2027 | 06:12 | 27 Dec 20:12 | 28 Dec |

Notes on the shape of this year:

- 2027 carries THIRTEEN cycles (2026 carries twelve). September 2027 holds two new
  moons (1 Sep and 30 Sep) — a black-moon month, two cycles in one calendar month,
  which is the calendar being honest, not a defect.
- A calendar month with NO new moon (it happens when a lunation straddles the month
  end) has no cycle. Say so in that cycle's line; do not invent one.
- The date drifts roughly a day earlier per month through 31-day months and later
  through February, which is why the whole year is published in advance and why
  Granny is told the day each cycle instead of being given a fixed number.

## Cycle log

| cycle | verdict | what changed | boot verdict | rollback image |
|---|---|---|---|---|
| 1 — 09 Dec 2026 | pending | codec fix (=y, realtek) + series bump to a live series | awaiting 7.2.14 codec boot | /vmlinuz-ksd.bak-precodec |

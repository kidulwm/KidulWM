# LAW — Kernel Track (release rides stable, mainline is a scout)

CUT 2026-11-30, Barticus present, from his ruling:

  "we should be releasing the latest stable while working in Mainline" ... "i was
   treating Mainline as testing 'not what we run on this box' this stays Cachy for
   some time yet 'it has been good to us' & in no hurry to move it off here ATM"

## 1. Two tracks, two standards

  RELEASE TRACK   The newest STABLE series. This is what a KSD image is built from
                  and the only thing that ever ships to Granny, the kids, or a TV.

  SCOUT TRACK     Mainline. Lives on a VM (the debug VM) or a separate disk on the
                  workbench — never on the host, never as the daily driver, never
                  in a release image. Its job is SILICON: a new laptop, TV or AI
                  box gets its quirks worked out here, months before a stable
                  series has the fix.

The host stays on CachyOS. That is a standing ruling, not an oversight: "it has been
good to us" and there is no hurry to move it. A future session that proposes moving
the host to our kernel is contradicting this law, not improving it.

## 2. The series we ship must be a live series

Hard rule, the only non-negotiable one: never ship a series that is no longer
receiving fixes. Checked at every cycle against kernel.org releases.json.

  2026-11-30: stable 7.3.6 (2026-11-23); 7.2.15 (2026-11-01) is flagged EOL.
              We build 7.2.14 — one point release short of a dead branch's end.
              That is the condition this law exists to prevent, and the bump to a
              live series is therefore mandatory, not optional polish.

Longterm series (6.18.x and older) are legal ONLY as a per-image pin for a box whose
silicon is old enough that the newest stable is a risk. That pin is written into the
machine class, never made the house default: we sell recent hardware, and LTS would
strand it.

## 3. Point releases are routine, series bumps are a test

  Point release inside the chosen series   rebuild, re-verify, ship in the cycle.
                                           Not an event. Same config, same series.

  Series bump (7.2 -> 7.3 -> 7.4)          its own boot, its own verdict, its own
                                           rollback image, ONE VARIABLE — nothing
                                           else may change in that image. Never
                                           stack a series bump with an unrelated
                                           fix; if the boot goes wrong we must know
                                           which change did it.

If the next series is imminent, skip the short one: at the moment of the bump, read
releases.json and go to the series that will still be alive next month. Two weeks from
7.4 final, land on 7.4.x directly rather than burning a boot on 7.3.

## 4. Our delta is CONFIG plus a ledgered patch list — nothing else

The whole point, and the reason a bump costs half an hour rather than a week:

  - The tree is vanilla. No .git, no localversion, no patches directory.
  - The carried delta is .config (9,725 lines as of 2026-11-30) and it rides forward
    through olddefconfig.
  - The out-of-kernel surface is tiny and named: 11 modules, all input (elan_i2c,
    hid-multitouch, i2c-hid, i2c-hid-acpi, i2c-i801, i2c-mux, i2c-smbus,
    intel-lpss, intel-lpss-pci, pinctrl-tigerlake, synaptics_i2c). Everything else —
    wifi, sound, GPU, storage, net — is built in.
  - Nothing in the image hardcodes the release string.

A patch may only be carried WITH a ledger entry: the upstream commit, the series it
will land in, why we cannot wait, and the condition for dropping it. An unledgered
patch is a defect, because it is the thing that turns the next bump into a week.

## 5. What a bump costs, measured

  fetch tree -> copy .config -> olddefconfig -> build -> re-verify the input stack
  -> rename the modules directory -> regenerate modules.* -> one boot test -> keep the
  previous image as the rollback.

Nothing else in the image moves. If a bump ever needs more than this, something
entered the tree without a ledger entry.

## 6. Cadence

Series bumps follow the release cadence (release-cadence.md): a bump is a cycle, and
a cycle ships on the new moon like any other. A bump is never a reason to break the
cadence, and the cadence is never a reason to sit on a dead series — a dead series is
the security exception.

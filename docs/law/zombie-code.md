# ZOMBIE CODE — the trimming law

*Law. Cuts are recorded in `docs/ZOMBIE-LEDGER.md`, never silently taken.*

Barticus, 2026-12-03: *"there might be a heap of code hanging around from all my decision
changes over time — any time you see one let me know, and we should start to make sure as we
go we are checking for zombie code as every change. 'add/remove the peeks' is a good example.
If you see any, cut it but record the cut as it may still link to something we forgot. This is
a forever task of trimming the fat as long as we keep adding stuff."*

## 1. The three kinds

  ZOMBIE   code nothing reaches. Its only mention is its own definition. Compiles, ships,
           never runs. Cuts are safe and reversible.
  GHOST    retired code still being BOOTED — a module the system starts, that no longer has
           a job (the in-process media card is the house example). Dangerous: it costs CPU,
           memory and attention, and it lies about what the system does.
  ROACH    code side-stepped rather than removed — a second path kept alive "just in case"
           next to the one that works. Cuts need a decision, not a scan.

A zombie is a fact the compiler will never tell you about. That is why it needs a tool:
`/home/dad/dev/tools/zombie-scan.py` (in this repo: `tools/zombie-scan.py`).

## 2. The rule at every change

Every change that removes or replaces a decision asks one question: **what did this decision
leave behind?** Removing the peeks orphans the peek gauge, the peek keybinds, the peek art and
the hit-test. Changing an integer-scale helper orphans the old one. Rewriting the landing
orphans the landing stack it replaced. Naming the orphan is part of the change, not a follow-up.

The mechanical half of the rule (run it before a commit that touches structure):

    python3 tools/zombie-scan.py .            # orphan files + dead declarations

## 3. The cut protocol

  1. PROVE it is dead: zero references outside its own definition, and no string-keyed
     dispatch (`@field`, an IPC command table, a build root named as a string). The scanner
     counts identifiers; string-keyed dispatch is the human's job.
  2. ASK what it links to: does a doc, a plan, a keybind table or a docket still speak its
     name? If yes, the CODE goes and the NAME stays as a note in the ledger.
  3. CUT with `tools/zombie-cut.py FILE NAME --apply` (brace-aware, takes the doc comment
     with it), or `git mv` the whole file to `docs/archive/zombie-cuts-<date>/`.
     Archive, never `rm`: an orphan file moved is free to walk back.
  4. BUILD PROOF: `zig build` and `zig build test` green after the cut. A cut that breaks the
     build was not a zombie — revert it and find the string that named it.
  5. RECORD in `docs/ZOMBIE-LEDGER.md`: what, where (file:line at the time), why it was
     thought dead, the commit that still has it (`git show <sha>:<path>` to revive), and what
     it linked to that we might have forgotten.

## 4. Never

  · never delete knowledge to delete code — the ledger keeps the name, the archive keeps the
    file, git keeps the history;
  · never cut a GHOST or a ROACH on scan evidence alone — those need Barticus' verdict;
  · never let the ledger grow a "someday" column. An entry is cut, or it is a watch item with
    a reason and an owner.

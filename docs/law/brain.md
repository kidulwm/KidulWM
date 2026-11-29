# LAW — THE BRAIN (five layers, forever recalibrating)

Status: LOCKED v1 (Barticus 2026-09-21). This is the knowledge architecture —
the shape every file and skill is placed into. It is a DYNAMIC OBJECT, not a
frozen spec: layers recalibrate as the system grows. The motto that governs
every change under it: "keep everything, place it better" — never delete lived
knowledge, move it to its correct layer.

## The five layers (load order = the order a working brain touches them)

  LAYER 1 — INDEX          (fast memory, ALWAYS ON)
    Memory + the list of every doc and skill NAME. Pointers only, never bulk.
    Deliberately small: the index routes the brain; it does not hold the work.
    (Hermes: MEMORY.md + USER.md + skill names injected every turn.)

  LAYER 2 — ORCHESTRATOR   (the router = Bob)
    Reads the index, names the tentacle, decides what 3-5 to load. The reason
    the index must be CLEAN — a cluttered index makes the oracle scan instead
    of route. (Hermes: skill routing + KSD-INDEX + the SKILL-INDEX.)

  LAYER 3 — SENSE          (why & what — decode the word)
    Turns a name into its meaning and purpose so nothing is built against the
    wrong shape. vocabulary-law, design-language, and the "why" at the top of
    every law. Answers "WTF is Bart talking about" before work starts.

  LAYER 4 — LANDSCAPE      (big picture + tentacle micro)
    SYSTEM.md = the whole system. The tentacle's HANDOFF/CENSUS/references =
    the zoom. Loaded together on entry to a tentacle: the map of everything,
    then the map of this one thing.

  LAYER 5 — RESOURCE       (known-best-way + truth-of-the-time)
    Skills' bodies + references = "we already know the best way." web search =
    the live truth that changes. Docs retire by role (lifecycle); FACTS refresh
    by lookup — the internet is the clock that keeps the brain from fossilizing.

## The rule that keeps it fast

The whole art is pushing content DOWN the stack: fast memory stays a clean
index; knowledge lives in 3-5 and is pulled only when its tentacle is active.
Do NOT grow Layer 1. A full index is a slow brain.

## THE TRIGGER LAW (Barticus 2026-11-29) — what makes a reference reachable

"Gathered knowledge that cannot be re-found is lost knowledge." A reference is
worth exactly what its trigger is worth: get the trigger right and nothing is
ever lost; get it wrong and the file may as well not exist, because nothing can
reach it and it sits gathering dust. So every reference link states THREE things,
never a topic list:

    OPEN WHEN   the signal that will be in front of you when you need it — the
                symptom, the output you just saw, the word Barticus said, the
                file in your hand.
    IT HOLDS    one line of what you will find, so a false alarm costs a sentence.
    NOT FOR     what it deliberately does not answer, so nobody reads the wrong
                depth and concludes we never learned it.

A "reference" that cannot state its OPEN WHEN is not a reference: it is a Layer 3
or 4 doc (law, map, ledger) and belongs there. Splitting a god-skill is therefore
not filing — it is choosing triggers, and the triggers are the whole job. Nothing
is deleted in a split: content moves into references/ with its heading intact and
the fast layer keeps the pointer that leads back to it.

## THE CURRENT-ONLY LAW (Barticus 2026-11-29) — the fast layer holds NOW, the back holds THEN

"The fast also needs to carry the MOST CURRENT — that will need forever updating and
moving the old to the back, but still findable/linkable from the fast brain, called upon
only when the old is pertinent to the task at hand."

So the fast layer is a live document: the law as it stands TODAY, one version, no
archaeology. It is maintained by REPLACING, never by appending. Two versions of the same
rule in the fast layer is worse than no rule at all — an agent reading it takes one at
random and calls it law, and nobody notices until it fails in the field.

A supersede is therefore always TWO edits, in one pass:

  1. FAST LAYER — the new line, dated, with the one-line reason it changed. If the old
     line is gone from the front, that is correct, not a loss.
  2. BACK — the old line verbatim under `SUPERSEDED <date> — replaced by <what>`, and
     give it its own OPEN WHEN: "you need the precedent for why it changed, or the
     current rule just failed and the old way is a candidate fix."

The back is not a graveyard, it is PRECEDENT: it is the only thing that tells you whether
a current rule is load-bearing or lint. A skill holding only the current line cannot
explain itself; a skill holding every version cannot be read. The census already works
this way (newest block on top, older blocks kept and compressed below) — skills now work
the same way, by law.

## The skill shape (one worker per job — locked 2026-09-30)

A skill is a fully-qualified worker for a JOB, named by the job — not a filing
cabinet topic. The crew-roster rule: one worker per part of the stack, owning
its job end to end.

Three layers, mirroring this law's own load order:

  SKILL.md      = the worker's routing table — its sub-jobs and where each
                  reference lives. Loaded on summon; routes, never bulks.
  references/   = the depth. Each sub-job is a reference, lazy-loaded only
                  when that sub-task is reached. Jobs-within-jobs live HERE,
                  not as sibling skills — that is what kills the 1-job-into-4
                  split.
  priority/docket = the OUTER sequence across workers (Layer 2 routing), never
                  encoded inside a single skill.

The graduation rule — the single guard against both failure modes at once: a
sub-job becomes its own skill only when it has its own independent caller (you
summon it directly, not reach it through the parent). "Balance a tyre" stays a
reference inside the tyre fitter; "weld the chassis" is another crew member.
Cut too fine and one job fragments into many; cut too coarse and a god-skill
swallows everything and never loads clean.

## The north star (why — kmedia/docs/law/local-brain.md)

This law is the STRUCTURE of the brain. Its WHY lives in local-brain.md
(locked 2026-08-29): the cloud LLM is the last hole in full-stack ownership;
the end state is a purpose-built, as-small-as-feasible LOCAL model trained
ONLY on the KSD corpus — "no Pokémon stats, no Kardashian birthdays," the
groomed weight cut. That is "the LLM without the pikachu."

THE CORPUS LAW: docs-first is not hygiene, it is corpus curation. Every law,
HANDOFF, and decision log is a training example of how decisions get made
here. The whole spring clean — keep everything, place it better — is building
the training set for the brain that eventually comes home.

## The future (LATER EDITION, not now)

Barticus's read: we can eventually do BETTER than an LLM at Layers 2 and 5.
Deterministic scripts — tentacle-like, flying over FPGAs — land a more accurate
result every time than a probabilistic model can. That is a second/third-edition
product; local-brain.md holds the full north star, this law holds the loading
shape. Today the LLM is the prototyping BOB; the FPGA is the eventual home; the
five-layer Brain is the cortex built now in software, to be the same shape on
the appliance later. godCodemode (present-path) is the body's reflex; this
Brain is what sits above it.

## Parenting

This law is the spine. documentation.md (file ROLES + lifecycle) is its
mechanics — a doc's role says WHEN it retires; this law says WHERE it lives
and in what order it loads. KSD-INDEX.md is Layer 2's surface; the SKILL-INDEX
is the same surface for the skills side. local-brain.md (kmedia) is the north
star this law serves — structure here, destination there.
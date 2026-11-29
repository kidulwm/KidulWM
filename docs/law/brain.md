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

## THE SCOPE-ON-SIGHT LAW (Barticus 2026-11-29) — the same sentence can be true and false at once

"Always-on body is correct on KSD, but it is not even on the host." The difference between
KSD and the host makes the same thing SOUND like a contradiction. It is only one if you
conflate two totally different systems into one — and that conflation is invisible when the
sentence never says which system it governs.

So every law states its machine ON SIGHT, in the line itself, not in the reader's head:

    [KSD]    the ship — the drive boots it, it is the product
    [HOST]   this workstation — never the product, never touched (scope.md)
    [BOTH]   genuinely one rule on both, and it must then say WHY it survives the difference

A law without a tag is not "probably fine": it is the defect. The next reader (agent or
human) will silently attach the wrong machine, and a correct rule will look wrong — or a
wrong rule will look correct, which is worse.

And the ORDER OF QUESTIONS ON ANY APPARENT DISAGREEMENT is law too:

    1. WHICH SYSTEM does each line govern?   <- almost always the answer
    2. Is one of them simply older?          <- only after (1) is settled

Ask (2) first and you "resolve" a conflict that never existed by retiring a good rule. That
is the expensive mistake. This house is a permanent WIP, by nature and on purpose — scope
tags are how a WIP stays readable without anyone having to hold the whole model in their
head. Nothing needs to be remembered if the line says who it is talking about.

## THE PROGRAM FRAME [BOTH] (Barticus 2026-11-29) — if-then is the trigger, the library is the back brain

"Every language I have half-studied is if-statements and what to do IF a set of circumstances
presents — then loop, or if-else. With libraries, our back brain gets called upon when those
circumstances arise. The brain and a computer program are more similar than one would expect."

He is right, and the mapping is not decoration — it is the implementation:

    the condition   OPEN WHEN                      the guard, evaluated first
    the body        the reference FILE              entered only if the guard passes
    the library     the back of the brain           import-on-demand, never linked in up front
    the signature   OPEN WHEN + IT HOLDS            a library with no API is dead code
    the call        skill_view(name, file)          the import happens at the call, not before
    dead branches   references nothing triggers     already-lost knowledge, sitting on disk

A routing table IS a switch on the situation. Two sharpenings, because the frame is stronger
when it is exact:

1. SMARTER MEANS BETTER LINKS ON THE SAME KNOWLEDGE — a refine pass is a training step.
   (This replaces this section's first version, written an hour earlier, which denied that
   fine-tuning adds smartness at all. SUPERSEDED 2026-11-29, Barticus: "as you get older you
   actually don't need to add so much as to finding better links between what you already have
   in your brain — that does make you smarter, better decisions, with the same knowledge base.
   Fine-tuned klinks will make B&B smarter.")

   A phone book with no order is not less knowledgeable — it is dumber. The index IS the links.
   In a neural net, fine-tuning moves the WEIGHTS and leaves the corpus untouched; that is
   precisely "the more we fine-tune the program the smarter it becomes". In this house the
   weights are the KLINKS: the klink lines in a docket, the OPEN WHEN in a routing table, the
   cross-references between laws. So a refine pass is a training step, not an edit, and its
   metric is not how small the file got — it is whether the right branch fires on the right
   situation, sooner, with less wrong loading.

   Width is the other axis, and it is real: a new fact with no links is inert, and a large
   corpus with bad links decays into a filing cabinet. Refining a skill cannot teach it
   something it never learned — that needs new work. Grow both; never confuse which one you
   are doing.

2. THE PREDICATE MUST CONTAIN THE WORD THE WORLD WILL PRESENT. A program matches exactly; a
   brain matches by association. Our system is a hybrid — a fixed predicate, read by a fuzzy
   reader — so a trigger can only fire on words that actually appear. The symptom as it prints,
   the phrase as Barticus says it. A trigger written as an identifier ("ku_scanout_seq") will
   never fire on "the screen tears". This is why the naming law (plain words, behaviour not
   code id) is load-bearing here rather than cosmetic: it is not style, it is the predicate.

Where the frame breaks, usefully: a program has no memory unless you give it one, and will run
the same wrong branch forever. A brain forgets. Ours deliberately does the program's half in
the fast layer — exact predicates, fixed law, always resident — and the brain's half in the
references — recall on context. Its "forgetting" is the memory budget, and that ceiling is a
feature: it forces the index to stay small enough to be read every single time.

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

## THE PROVENANCE LAW (Barticus 2026-11-30) — "I heard" is not a fact

Every fact the brain holds carries WHERE IT CAME FROM, as a field, not as a
tone of voice. Three grades, and the brain never dresses one as another:

  MEASURED .... we ran it and read the output. A binary, a log line, a header
                byte, a hash, a scale reading. This is the only grade that gets
                to be stated plainly, and the only grade our code may depend on.
  DOCUMENTED .. a named source says so, and we can point at the page. True
                until it is superseded; never a substitute for MEASURED.
  HEARD ....... someone said it, or a model generated it. Held, retrievable,
                labelled. NEVER repeated as fact, never used to make a
                decision, never promoted to DOCUMENTED without a page, never
                promoted to MEASURED without a run.

Why this is law and not academic: we live downstream of an information supply
we do not control, and the top end of town is not a reliable narrator. The
countermeasure is not a better rumour filter, it is that the answer always
arrives with its grade attached. A brain that cannot say "I heard that" is a
brain that will one day state a fabrication with perfect confidence — ours
must be structurally unable to.

THE KLINK RULE: a claim stored without its source is not knowledge, it is
damage. Facts enter the brain WITH their klink (file, page, run, timestamp) or
they enter as HEARD and stay HEARD.

Barticus: "our Brain needs to focus on facts and proper klinks between files,
because what we have proven ourselves in code is all we can trust — the rest is
'I heard' and nothing more."
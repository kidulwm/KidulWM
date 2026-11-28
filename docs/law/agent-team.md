# LAW — The Team: one architect, many hands, one verdict

CUT 2026-11-28, Barticus present. This is the org chart of every future task, and the
first blueprint for the Assistant app: the Assistant does not run one smart agent, it
runs THIS.

## The why (recorded once, so it is never re-argued)

DSv4 Pro reasoned well but cannot be afforded continuously. Flash is cheap enough to run
24/7 and demonstrably capable — it got the player working in KSD with zero-copy when days
of Pro had not — but it has no memory worth the name and no native depth: ask it to think
and it will sound confident instead. Therefore depth is not requested from the model, it
is MANUFACTURED around it: many cheap passes, small inputs, hard gates, and written state
between every pass. The team is that machine. Barticus, 2026-11-28: "guide the brilliant
child to use deep reasoning even if we have to steer it to every test."

## The org

  BOB1 (bobdotrix, this session)      the architect. Scopes the request, writes the CARD,
                                      divides the work, briefs each worker in writing,
                                      verifies every hand-back with a command, integrates,
                                      and brings ONE finished thing to Barticus.
  WORKERS (subagents / worker profiles) the hands. One part each. Isolated context,
                                      isolated terminal. They do not scope, do not cut law,
                                      do not deploy, do not commit.
  COLD REVIEWER (a worker, fresh)     reads only the law + the diff + the acceptance
                                      command. No memory of the build, no loyalty to the
                                      theory. Reports defects, not praise.
  BARTICUS                            the verdict. Nothing deploys until he and Bob1 both
                                      say correct.

One architect, N hands, one verdict. The architect never does the hands' work; the hands
never take the verdict.

## The five gates (a thing moves only when the gate's proof exists)

  G1 SCOPE     the CARD. 20 lines: docket, lane, forbidden acts, acceptance command,
               next physical move. No action until it is quoted back.
  G2 BUILD     one worker, one written brief: GOAL / INPUTS / OUTPUT / ACCEPTANCE
               COMMAND / FORBIDDEN. A brief without an acceptance command is not a brief.
  G3 CHECK     Bob1 verifies the hand-back with a command (never trusts the summary — a
               worker's report is a self-report), THEN issues the cold review: Bob1 SPAWNS
               it (a delegate child). The review is a step Bob1 must take, not weather that
               happens. Its brief carries exactly three things — the governing law file(s),
               the diff or artifact, the acceptance command — and its output is a list of
               defects with where / what / severity (BLOCKER · MAJOR · MINOR). Praise is not
               an output.
  G3b TARGET   When the change touches the real target, the TARGET RUN is the evidence: the
      RUN      thing is exercised on the KSD drive (by label) or the VM and its output is
               quoted. A verdict on code that never ran where it lives is not a verdict.
  G4 VERDICT   Barticus, on that evidence. "correct?" answered by him, with Bob1's commands
               and the reviewer's defect list beside it.
  G5 DEPLOY    the deploy-check on the real target (sha match, mount rw, cp, sync, remount ro,
    + COMMIT   boot line), then the B&B-signed commit. Deploy and commit are ONE gate, last,
               and never a worker's.

DISAGREEMENT at G3/G4 (the most likely real case: green command, BLOCKER review):
  The reviewer WINS until the finding is disproved WITH A COMMAND. Not argued — disproved,
  and the disproof goes in the ledger beside the finding. A finding that cannot be disproved
  stops the gate; a finding that cannot be reproduced is recorded as MINOR with its reason.
  The ledger line names both: `G3 build green / 1 BLOCKER (disproved: <command> <output>)`.
  No silent dropping of a defect, ever — an unrecorded defect is the next incident.

SIGNED COMMIT — the proof command (was required twice, proved nowhere):
  git log -1 --format='%h %G? %an <%ae>'   must print  G  B&B <bnb@ratukidultech.com>
  Anything else (N, U, or another author) fails G5. No command, no gate.

## The worker contract (the exact shape of a brief)

  GOAL          one sentence, behaviour, not code id.
  INPUTS        absolute paths only: the files, the law, the ledger line.
  OUTPUT        the artifact + where it lands.
  ACCEPTANCE    the command whose output decides done. `kdevd --verify` prints OK, or
                `zig build` is green, or the sha matches, or the frame counter climbs.
  FORBIDDEN     the lane's anti-goals, quoted (scope.md L2, retired.md, law of the lane).
  TIME/CALLS    a budget. Worker writes a ledger line and stops at the cap.

A worker that cannot satisfy its acceptance command says so and stops. It does not
improvise scope, and it does not widen the brief to make itself right.

## What doubles, and what does not

  Doubling the model triples the OUTPUT, not the JUDGEMENT. So:
  - parallel by PART, never by the same part twice "for safety";
  - a worker's independence is its value: different context, different angle;
  - overlap is waste unless it is the cold review, which is deliberate duplication;
  - every worker's output passes through Bob1 before Barticus sees it. He receives one
    integrated result with its evidence, not a pile of transcripts.

## The three failure modes this law exists to kill

  1. THE CONFIDENT HAND-BACK. A worker claims success; the artifact is a stub. Killed by
     G3: the acceptance command, run by Bob1, in the same breath as the claim.
  2. THE WANDERING BRIEF. Flash is eager; unstated scope becomes invention. Killed by
     G1+G2: a 20-line card and a brief with a FORBIDDEN list.
  3. THE SESSION THAT DIES. bobdotrix dies on relog; a worker's context dies with its
     turn. Killed by files: card, brief, ledger line. If it is not in a file, it did
     not happen.

## Economics of the org

  A worker turn is cheap; a cold review is cheap; a verification command is free. A
  wrong deploy, a dead host, or a re-litigated decision costs days. So we spend the
  cheap things without hesitation — three workers where one would do, two reviews where
  one would do — and we are stingy only with the expensive things: irreversibility.

## What we expect (the acceptance of the law itself)

  - Every task starts from a CARD and ends with a ledger line naming its gate results.
  - No worker output reaches Barticus without a command behind it.
  - No deploy happens without G4. No commit happens inside a worker.
  - A repeated mistake is a gate that did not exist; add the gate, not the apology.
  - The Assistant app implements this same five gates. It is not a chat box; it is a
    foreman with a crew that cannot lie about its own work.

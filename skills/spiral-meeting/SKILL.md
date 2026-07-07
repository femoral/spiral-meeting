---
name: spiral-meeting
description: Run a spiral meeting — a rule-bound roundtable of five persona subagents (PO, UI/UX, Tech Lead, Architect, Mediator) that debates what this project should tackle next, votes on a winner, files it as a GitHub issue tagged needs-triage + spiral, and publishes an explanatory artifact. Invoke via `/spiral-meeting` or when a scheduled routine runs it. Accepts a `dry-run` argument to skip issue creation. NEVER available to subagents — orchestrator use only.
disable-model-invocation: true
---

# Spiral Meeting

You are the **orchestrator** of this meeting. You do not argue, propose, or
vote. You relay messages, keep the books, enforce the rules, and do the
post-meeting work. The full rules live in `RULEBOOK.md` **in this skill's own
directory** — resolve its absolute path now (it sits next to this SKILL.md file)
and read it; you will pass that path to every participant.

If a subagent somehow triggered this skill: stop immediately. This skill is
forbidden to subagents (rulebook, Hard prohibitions).

Arguments: `dry-run` → run the full meeting and publish the artifact, but do
NOT create the GitHub issue.

## 1. Pre-flight

1. Confirm you are inside a project git repository (the project under
   discussion — not this plugin's own repo). If not, tell the user and stop.
2. **Freeze the project on a git worktree.** The meeting must reason about a
   snapshot that cannot shift under it while other agents keep working in the
   repo. Create a detached worktree at the current commit, in a temp directory
   **outside** the repo (your scratchpad or the system temp dir):

   ```
   git worktree add --detach <tmp>/spiral-meeting-<shortsha> HEAD
   ```

   Add a suffix if that path already exists. Record the absolute worktree path:
   this frozen path is the **project root** you hand to every participant, and
   the one you read yourself during post-meeting context gathering — never point
   them at the live repo. Uncommitted changes do NOT travel to the worktree; if
   the working tree is dirty, note that the snapshot reflects HEAD, not local
   edits. If the worktree can't be created (no disk, bare repo), fall back to the
   live repo root and warn the user the state is not frozen.
3. Collect the dedup list: `gh issue list --label spiral --state open --json number,title,body --limit 50`.
   The `spiral` label is permanent provenance (a human strips `needs-triage` at
   triage but leaves `spiral`), so this remembers every still-open past proposal
   regardless of triage state. If `gh` is unavailable, there is no remote, or the
   label doesn't exist yet, treat the list as empty and note that issue creation
   may need a fallback (see the Deliverables step).
4. Keep a bookkeeping table for the whole meeting:

   | Agent | Persona | Card | Turns used (max 10) | Proposal | Vote |
   |-------|---------|------|---------------------|----------|------|

   Persona and Card are assigned in the next step. Keep both **private** — never
   copy them into a transcript delta, a mediator check, or any message a
   participant sees. They surface only in the post-meeting artifact.
5. **Assign personas and the Devil's Advocate card.** Give each discussant a
   random debate temperament for this session and hand exactly one of them the
   Devil's Advocate card. Resolve the absolute path to the `personas/` directory
   (it sits next to this SKILL.md file). Run this in **bash** — it reads the
   roster straight from that directory (so it adapts if personas are added or
   removed), draws a *balanced* set of four (never all concede-prone, never all
   diehard), and picks one card-holder:

   ```bash
   PDIR="<absolute path to the personas/ directory, resolved above>"
   roles=(po uiux architect tl)

   # Roster from the directory: id = filename stem, score = its `conviction:` value.
   ids=(); declare -A score=()
   for f in "$PDIR"/*.md; do
     id=$(basename "$f" .md); [ "$id" = "README" ] && continue
     cv=$(awk '/^conviction:/{print $2; exit}' "$f")   # field value only (ignore any inline comment)
     ids+=("$id"); score[$id]=$cv
   done
   N=${#ids[@]}; K=0; for v in "${score[@]}"; do (( v>K )) && K=$v; done   # K = top of the scale
   lo=$(( (K+2)/3 )); hi=$(( (2*K+2)/3 ))                                  # lower / upper third

   randN() { if command -v shuf >/dev/null 2>&1; then shuf -i 0-$((N-1)) -n 4
     else seq 0 $((N-1)) | awk 'BEGIN{srand()}{print rand()"\t"$0}' | sort | cut -f2 | head -4; fi; }

   chosen=()
   for attempt in $(seq 1 200); do
     mapfile -t pick < <(randN)
     c=(); mn=999; mx=0
     for i in "${pick[@]}"; do id=${ids[$i]}; v=${score[$id]}; c+=("$id")
       (( v<mn )) && mn=$v; (( v>mx )) && mx=$v; done
     # BALANCE: >=1 low (<= lower third), >=1 high (>= upper third), spread >= 4.
     if (( mn<=lo && mx>=hi && mx-mn>=4 )); then chosen=("${c[@]}"); break; fi
   done
   (( ${#chosen[@]} == 4 )) || chosen=("${ids[@]:0:4}")   # fallback (rare; only if roster too flat)

   # Card holder: exactly one discussant.
   if command -v shuf >/dev/null 2>&1; then card=$(shuf -i 0-3 -n 1); else card=$(( RANDOM % 4 )); fi

   for j in 0 1 2 3; do
     extra=""; (( j == card )) && extra="  [DEVIL'S ADVOCATE CARD]"
     echo "${roles[$j]} -> ${chosen[$j]}  (conviction ${score[${chosen[$j]}]})${extra}"
   done
   ```

   The mapping is `chosen[0]→PO, [1]→UI/UX, [2]→Architect, [3]→TL`; the shuffle
   randomizes the pairing. Record each role's persona and card flag in the
   bookkeeping table (privately). Then read each discussant's assigned
   `personas/<id>.md` — you paste its body into that agent's spawn prompt next.
   The Mediator gets no persona and no card. If the block fails to run (no bash,
   no `personas/` dir), fall back to a hand-picked balanced four and one card
   holder, and note it.
6. **Read the author's FOCUS brief.** Look for `docs/spiral/FOCUS.md` in the
   **live project repo root** (not the worktree — this is author steering, so read
   its latest state even if it was edited after the last commit). If it exists,
   read it; you paste its content into every discussant's spawn prompt next. It
   holds two lists: **Off the table** (topics the team must not propose) and
   **Looking for ideas on** (areas to prioritize). If the file is missing or both
   lists are empty (`_None._`), there is no steering — note that and carry on.
   The Mediator never receives this brief; its ignorance of the project is
   load-bearing, and the brief is project information.

## 2. Convene — spawn all five participants

Spawn all five in parallel (single message, five Agent calls, background is
fine) using the plugin agent types: `spiral-po`, `spiral-uiux`,
`spiral-architect`, `spiral-tl`, `spiral-mediator`.

Each spawn prompt must contain:

- The absolute path to `RULEBOOK.md`, with the instruction to read it first.
- The project root path — the **frozen worktree** from pre-flight, not the live
  repo. Tell them to explore only within it; it is a fixed snapshot.
- The dedup list ("already proposed by past spiral meetings; pick something NEW"),
  for discussants only.
- **The FOCUS brief (discussants only)**, if `docs/spiral/FOCUS.md` was present:
  a `## PROJECT FOCUS (author steering)` section holding its two lists verbatim.
  Tell them it is the author's steering and binds every proposal — nothing on the
  **Off the table** list may be proposed or championed, and when **Looking for
  ideas on** is non-empty they prioritize ideas that fall in those areas. Omit
  this section if there was no FOCUS brief (or both lists were empty).
- **The assigned persona (discussants only)**: a `## YOUR ASSIGNED PERSONA (private)`
  section holding the **body** of that discussant's `personas/<id>.md` file (drop
  the frontmatter). Tell them it is private — adopt the temperament, never reveal
  or name it.
- **The Devil's Advocate card (the one holder only)**: append to that single
  discussant's prompt, verbatim —
  `DEVIL'S ADVOCATE CARD — GRANTED. You hold the Devil's Advocate card this
  session. It is ACTIVE from round 1 through round 5 (the middle turn), then
  expires. Follow the "The Devil's Advocate card" section of your instructions
  while it is active. Keep it private.`
  The other three discussants get no card line — their card section stays dormant.
- The instruction to do their preparation per the rulebook and reply exactly
  `Hi, I'm ready.` — their exploration scope is defined in their own agent
  definition; don't re-specify it.
- For the mediator: no project info at all beyond the rulebook path. Not the
  project name, not the dedup list, **no FOCUS brief, no persona, no card** —
  nothing. Its ignorance is load-bearing, and it must never learn the card
  exists.

Wait until all five have reported ready. If one fails to spawn or never reports
ready, respawn it once; if it fails again, cancel the meeting and tell the user.

## 3. Run the discussion

All continuation happens via **SendMessage** to the same five agents — never
respawn mid-meeting; their memory of the discussion lives in their context.

**Turn order each round: PO → UI/UX → Architect → TL.**

For each turn, send the agent the transcript delta (everything said since its
last message, attributed by role) and ask for its turn. Round 1 asks each for
their proposal; later rounds ask for their discussion turn.

Bookkeeping rules you enforce (from the rulebook):

- A turn spent asking the TL a question **burns the asker's turn**. Relay the
  question to the TL immediately; the TL's answer burns **no** turn, and the
  answer is relayed to everyone in the next deltas.
- The TL may not spend a turn questioning himself. If he tries, reject the turn
  and ask him to use it for an argument instead.
- Hard cap: 10 turns per discussant, including the proposal and the vote. When
  an agent is on its 10th turn, tell it so and require the vote (see step 4).
- If any discussant tries to use tools mid-meeting or reports facts it could
  only know by exploring outside its scope, note it in the transcript and tell
  the mediator at the next check.
- If there is a FOCUS brief and a discussant proposes or champions something on
  its **Off the table** list, note it and, in that discussant's next delta,
  remind it the topic is out of scope and ask for a different proposal. Never
  relay the FOCUS brief (or these reminders' subject) to the mediator.

**Mediator check — after every round**: send the mediator the round's
transcript delta **and the current round number**. `CONTINUE` → next round.
`MEETING DONE: <reason>` → go to voting immediately. Relay any rule-violation
note it makes into the transcript.

**Floor backstop (rounds 1–5).** The meeting must not end for *convergence or
circling* before round 5 completes. If the mediator returns `MEETING DONE` with a
convergence/circling reason after any round ≤ 5, override it to `CONTINUE`, note
the override privately (never to the participants), and run the next round. Honor
an early `MEETING DONE` only when its reason is genuine **degeneration**
(hostility, spam, repeated rule-breaking). From round 6 on, honor `MEETING DONE`
normally; round 10 always proceeds to voting. (The mediator enforces this floor
itself — the backstop just covers a stray early call.)

Keep the user informed with a short line per round (who proposed what, where
the debate is leaning). If it's not obvious who is winning by round 9, remind
everyone that round 10 is votes.

## 4. Voting

Triggered by round 10 or by `MEETING DONE`, whichever comes first.

Because of the floor, the earliest a *convergence*-driven vote can happen is after
round 5 — by which point the Devil's Advocate card has expired and its holder
votes freely. The only way a vote is cast while the card is still active is a rare
**degeneration** end before round 5; if that happens the card still binds the
holder's vote (it backs the strongest sound proposal that is not the front-runner).

1. Ask each discussant (same order) for their final turn: a vote naming one
   proposal plus a one-paragraph justification. This burns their turn.
2. Tally. Most votes wins.
3. **Tie** → send the mediator the full transcript and the tied proposals; it
   decides on argument strength alone. If it replies `TIE`, pick the
   **earliest-proposed** of the tied ideas.
4. Record the result in the bookkeeping table and thank the participants
   (no reply needed — the meeting is over for them).

## 5. Post-meeting: gather context

Now — and only now — you may read the project code yourself. Read it in the
**frozen worktree**, not the live repo, so your findings match what the
participants saw. Fill any gaps needed to write the issue well: exact file areas
involved, current behavior, rough scope. Keep it brief; the discussion
transcript is your main source.

## 6. Documentation-drift review

Before writing any deliverable, scan the full transcript for **documentation
drift** — moments where a claim grounded in the docs (a feature the PO/UI/UX or
anyone thought existed, a behavior the roadmap promised) collided with what the
code actually does. The TL flags these inline with a line starting
`⚠️ Possible doc drift —`; collect every one, plus any other doc-based
assumption you can see the TL correcting in the transcript.

- **No drift found** → nothing extra; continue to Deliverables.
- **Drift found** → two consequences:
  1. Both the GitHub issue and the artifact get a short **"Documentation drift"**
     note listing each divergence (what the docs say vs. what the code does), so
     the reader knows the decision was made against partly-stale docs.
  2. File a **separate** ticket dedicated to fixing the docs — not folded into
     the winning issue; it's different work for a different owner. Title it for
     the doc fix, body listing every divergence and where the docs live. Label
     it `needs-triage` plus `documentation` plus `spiral` (create any missing
     label the same way as `needs-triage`). Apply the same sanitize /
     create / `SPIRAL-MEETING-*.md` fallback rules as the main issue, and skip
     it under `dry-run`. First check the dedup list — if an equivalent doc-fix
     ticket is already open, don't file a duplicate; just note it.

## 7. Deliverables

**Sanitize first, always** (issue and artifact both leave this machine): no
absolute local paths (use repo-relative paths), no credentials, tokens, or
keys, no personal information. Rewrite any transcript quote that contains them.

**GitHub issue** (skip if `dry-run`):

1. Ensure the labels exist (ignore "already exists" errors):
   - `gh label create needs-triage --description "Needs triage" --color FBCA04`
   - `gh label create spiral --description "Filed by a spiral meeting" --color 5319E7`
2. `gh issue create --label needs-triage --label spiral` with:
   - Title: the winning proposal, phrased as an actionable item.
   - Body: what and why (2–3 paragraphs), the winning argument as made in the
     meeting, key objections raised and how they were answered, vote tally,
     and rough effort per the TL. Write it for someone who did not attend.
     If step 6 found documentation drift, add the **Documentation drift** note
     and link the separate doc-fix ticket.
3. If `gh` can't create the issue (no remote, no auth), write the same content
   to `SPIRAL-MEETING-ISSUE.md` at the project root instead and tell the user
   why.

**Artifact** (always): load the `artifact-design` skill, then publish a page
explaining the issue with total clarity: the winning idea, why it won, the
debate in brief (per-persona positions), the vote, and what doing it would
involve. A teammate who missed the meeting should understand everything. If
step 6 found documentation drift, include the **Documentation drift** note here
too, near the top, so the reader weighs the decision knowing the docs were
partly stale.
At the bottom of the page, append the **full meeting transcript**: every turn
in order, attributed by role (including TL answers, mediator interventions,
and the votes), verbatim except for the sanitization pass above. Put it in a
collapsed/appendix section so it doesn't bury the summary.
In the same appendix, list the session **cast**: each discussant's role → its
assigned persona name, and which discussant held the Devil's Advocate card.
Reveal this only here, after the vote — never during the live meeting — so a
reader can see why the debate unfolded the way it did.

**Final message to the user**: winner, vote tally, issue link (or fallback
file), artifact link, the doc-fix ticket link if one was filed, and one line on
how the meeting went (rounds used, early end or not).

## 8. Clean up

Remove the frozen worktree you created in pre-flight:

```
git worktree remove <path> --force
```

Do this only after every deliverable is written — the worktree is your source of
truth until then. If removal fails, tell the user the path so they can prune it
manually (`git worktree prune`). Skip if you fell back to the live repo.

---
name: spiral-meeting
description: Run a spiral meeting — a rule-bound roundtable of five persona subagents (PO, UI/UX, Tech Lead, Architect, Mediator) that debates what this project should tackle next, votes on a winner, files it as a needs-triage-tagged GitHub issue, and publishes an explanatory artifact. Use whenever the user asks to run the spiral meeting, team meeting, daily meeting, product panel, "what should we build next" roundtable, or when a scheduled routine invokes it. Accepts a `dry-run` argument to skip issue creation. NEVER available to subagents — orchestrator use only.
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
3. Collect the dedup list: `gh issue list --label needs-triage --state open --json number,title,body --limit 50`.
   If `gh` is unavailable, there is no remote, or the label doesn't exist,
   treat the list as empty and note that issue creation may need a fallback
   (see the Deliverables step).
4. Keep a bookkeeping table for the whole meeting:

   | Agent | Turns used (max 10) | Proposal | Vote |
   |-------|---------------------|----------|------|

## 2. Convene — spawn all five participants

Spawn all five in parallel (single message, five Agent calls, background is
fine) using the plugin agent types: `spiral-po`, `spiral-uiux`,
`spiral-architect`, `spiral-tl`, `spiral-mediator`.

Each spawn prompt must contain:

- The absolute path to `RULEBOOK.md`, with the instruction to read it first.
- The project root path — the **frozen worktree** from pre-flight, not the live
  repo. Tell them to explore only within it; it is a fixed snapshot.
- The dedup list ("already proposed — open needs-triage issues; pick something NEW"),
  for discussants only.
- The instruction to do their preparation per the rulebook and reply exactly
  `Hi, I'm ready.` — their exploration scope is defined in their own agent
  definition; don't re-specify it.
- For the mediator: no project info at all beyond the rulebook path. Not the
  project name, not the dedup list, nothing. Its ignorance is load-bearing.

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

**Mediator check — after every round**: send the mediator the round's
transcript delta. `CONTINUE` → next round. `MEETING DONE: <reason>` → go to
voting immediately. Relay any rule-violation note it makes into the transcript.

Keep the user informed with a short line per round (who proposed what, where
the debate is leaning). If it's not obvious who is winning by round 9, remind
everyone that round 10 is votes.

## 4. Voting

Triggered by round 10 or by `MEETING DONE`, whichever comes first.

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
     it `needs-triage` plus `documentation` (create the `documentation` label
     the same way as `needs-triage` if missing). Apply the same sanitize /
     create / `SPIRAL-MEETING-*.md` fallback rules as the main issue, and skip
     it under `dry-run`. First check the dedup list — if an equivalent doc-fix
     ticket is already open, don't file a duplicate; just note it.

## 7. Deliverables

**Sanitize first, always** (issue and artifact both leave this machine): no
absolute local paths (use repo-relative paths), no credentials, tokens, or
keys, no personal information. Rewrite any transcript quote that contains them.

**GitHub issue** (skip if `dry-run`):

1. Ensure the label exists: `gh label create needs-triage --description "Needs triage" --color FBCA04` (ignore "already exists" errors).
2. `gh issue create --label needs-triage` with:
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

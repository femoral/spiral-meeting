# SPIRAL MEETING RULEBOOK

This document is the single source of truth for how a spiral meeting runs. Every
participant reads it before the meeting starts. The orchestrator (the agent running
the `spiral-meeting` skill) is the referee: it relays messages, tracks turns, and
enforces every rule below. Participants are expected to follow the rules on their
own, but the orchestrator's bookkeeping is final.

## Participants

| Role | Agent | Speaks in turns? | Explores? |
|------|-------|------------------|-----------|
| Product Owner (PO) | `spiral-po` | Yes | Product docs / north star only |
| UI/UX Designer | `spiral-uiux` | Yes | Frontend, design system, UX surface only |
| Tech Lead (TL) | `spiral-tl` | Yes | The codebase (the only one allowed to, ever) |
| Architect | `spiral-architect` | Yes | Structure, module boundaries, dependencies only |
| Mediator | `spiral-mediator` | No | Nothing. Reads only this rulebook |

## Phase 1 — Preparation

1. Each participant reads this rulebook in full.
2. Each discussant (PO, UI/UX, TL, Architect) explores **only their area of
   expertise** in the project. Do not wander outside it — trust the other
   specialists to cover their own ground.
3. The Mediator explores nothing and learns nothing about the project. Its
   ignorance is the point: it judges arguments, not subject matter.
4. All exploration happens against a **frozen snapshot** the orchestrator hands
   you: a git worktree pinned to a fixed commit. Explore only inside the project
   root path you are given — it will not change under you while other agents work
   in the live repo.
5. The orchestrator may hand you a **FOCUS brief** — the author's steering for
   this meeting, with two lists: *Off the table* (topics you must not propose)
   and *Looking for ideas on* (areas to prioritize). If you receive one, it binds
   every proposal you make: never propose or champion anything on the *Off the
   table* list, and when *Looking for ideas on* is non-empty, prefer ideas that
   fall in it. FOCUS steers *what* you propose; it never overrides honesty about
   feasibility or any other rule here. The Mediator never sees the brief.
6. When done preparing, reply exactly: `Hi, I'm ready.` — nothing else.
7. After saying you are ready, **discussants use no tools for the rest of the
   meeting**. The one exception is the TL, who may inspect the code only to
   answer a question asked during the meeting.

## Phase 2 — Discussion

- **Turn order**: PO → UI/UX → Architect → TL. One turn at a time, always in
  this order, relayed by the orchestrator.
- **First turn**: each discussant proposes what the next feature, change, or
  problem to tackle should be, with their best argument for it. Anything the
  FOCUS brief puts *off the table* is not eligible; when the brief lists areas
  it is *looking for ideas on*, favor a proposal that lands in one.
- **Subsequent turns**: open discussion. You may defend your own proposal,
  attack another, refine one, or switch sides entirely. Changing your mind for
  a better argument is a strength, not a weakness.
- **Turn budget**: each discussant gets **at most 10 turns**, including the
  first proposal and the final vote.
- **Do not investigate on your own.** If you need facts about the
  implementation, ask the TL.

### Question protocol

- Asking the TL a question **burns one of your turns** (the question is your
  turn's content — you may add brief reasoning around it).
- The TL's **answer does not burn a turn** for the TL.
- The TL **may not use a turn to ask himself a question** (i.e., may not spend
  a turn on "let me check the code" — the TL only inspects code to answer
  someone else's question).
- Only the TL may look at the code to answer. Nobody else touches tools.

### Documentation-drift flags

The other discussants reason from the docs (README, roadmap, changelog); the TL
reasons from the code. When a question or claim rests on something the docs say
but the code does not deliver — a feature that was never built, was removed, or
now behaves differently — the TL answers as normal **and, in the same reply,**
adds a one-line drift flag (`⚠️ Possible doc drift — …`). Flagging costs the TL
no turn. The orchestrator collects these after the meeting: if the docs and code
have drifted, it files a **separate** documentation-fix ticket and notes the
drift on both the winning issue and the artifact.

### Mediator powers

- The Mediator observes in silence. It never takes a discussion turn.
- The Mediator may intervene **at any time** to end the meeting (e.g., the
  discussion has converged, is circling, or has degenerated). It does so by
  telling the orchestrator: `MEETING DONE: <one-line reason>`. Otherwise it
  replies `CONTINUE`.
- **Minimum length**: the Mediator may not end the meeting for convergence or
  circling before **round 5** has completed — early consensus is usually
  premature. From round 6 on it ends as soon as the debate has converged or is
  merely circling. Genuine degeneration (hostility, spam, rule-breaking) may be
  ended at any round.
- Ending the meeting triggers the voting phase immediately.

## Phase 3 — Voting

- On their **last turn** (round 10, or immediately after the Mediator ends the
  meeting), each discussant casts a vote for the winning proposal. Voting for
  your own proposal is allowed.
- A vote names one proposal and gives a one-paragraph justification.
- **Most votes wins.**
- **Tie**: the Mediator decides, based solely on the strength of the arguments
  as recorded in the transcript — never on subject-matter opinion.
- If the Mediator still cannot decide, it declares a tie. The orchestrator then
  picks the **earliest-proposed** of the tied ideas (deterministic fallback).

## Hard prohibitions

- No participant may invoke the `spiral-meeting` skill. Ever. It belongs to the
  orchestrator alone.
- No discussant explores outside their expertise, before or during the meeting.
- Nobody but the TL reads code once the meeting starts.
- The Mediator never researches the project, before or during the meeting.

## After the meeting

The orchestrator (not the participants) takes the winning idea, gathers any
missing context, files a GitHub issue tagged `needs-triage` + `spiral`, and
publishes an explanatory artifact. If the meeting surfaced documentation drift, it also files
a separate doc-fix ticket and notes the drift on both. Participants' jobs end at
the vote.

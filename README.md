# Team Spiral Meeting

A Claude Code plugin that runs a **spiral meeting**: a rule-bound roundtable of
five persona subagents that debates what your project should tackle next, votes
on a winner, files it as a GitHub issue tagged `needs-triage` + `spiral`, and
publishes an artifact explaining the decision. Designed to run as a daily routine in Claude
Code web, or on demand with `/spiral-meeting`.

## The team

| Persona | Cares about | Explores |
|---------|-------------|----------|
| **PO** | Delivering user value; the product's north star (its docs) | README, docs, roadmap |
| **UI/UX** | Usability, design-system fidelity, no nonsense in the UI | Frontend, design files |
| **Tech Lead** | What the code actually does; feasibility and effort | The codebase |
| **Architect** | Fan-in/fan-out, extensibility, maintainability | Structure and boundaries |
| **Mediator** | Only the rules. Knows nothing about the project, on purpose | Nothing |

Each persona's **role** above is fixed. Their **debate temperament** — how hard
they defend an idea versus how readily they concede — is not: one of a balanced
set of [personas](skills/spiral-meeting/personas/) is dealt to each discussant at
random every session, so no two meetings play out the same way.

## How a meeting runs

1. The orchestrator freezes the project on a throwaway git worktree pinned to
   the current commit, so the state can't shift mid-meeting while other agents
   work in the repo. Everyone reads the shared
   [RULEBOOK](skills/spiral-meeting/RULEBOOK.md) (mandatory), does their
   domain-scoped prep against that frozen snapshot, and reports `Hi, I'm ready.`
   Each discussant is also privately dealt a random, balanced debate persona for
   the session, and — if the author has written one — the meeting's
   [FOCUS brief](#steer-the-meeting-spiral-init) that says what's off the table
   and what to prioritize.
2. Turns run PO → UI/UX → Architect → TL, up to 10 turns each. First turn is
   each persona's proposal for what to tackle next; after that, open debate. One
   discussant secretly holds a **Devil's Advocate card**: through round 5 (the
   middle turn) it won't back the front-runner and keeps the strongest
   alternative alive, so the debate can't collapse into instant unanimity.
3. Need implementation facts mid-meeting? Ask the TL — that burns your turn;
   the TL's answer is free. Only the TL may look at code once the meeting starts.
4. The Mediator observes in silence and can end the meeting once the debate
   converges — but not before round 5 — or immediately if it degenerates.
5. Last turn = vote. Ties go to the Mediator, judged on argument strength alone.
6. The orchestrator files the winner as a GitHub issue tagged `needs-triage` +
   `spiral` and publishes an artifact explaining it. Open `spiral`-labelled issues
   from previous meetings are fed back in so the team never re-proposes the same
   idea — the `spiral` tag is permanent provenance, so a proposal is remembered
   even after a human triages it. If the
   debate surfaced **documentation drift** — the docs claiming a feature the code
   doesn't have (or no longer has), caught by the TL — that's flagged on the
   issue and the artifact and filed as a separate `documentation` fix ticket.

`/spiral-meeting dry-run` does everything except create the issue.

## Steer the meeting (`/spiral-init`)

By default the team proposes anything it finds interesting. To point it — or fence
it off — run `/spiral-init`. It creates or updates `docs/spiral/FOCUS.md`, a short
brief the meeting reads live and hands to every discussant:

- **Off the table** — topics the team must not propose right now (a subsystem
  you're mid-rewrite on, an idea you already rejected). The team skips these.
- **Looking for ideas on** — areas where you want novel proposals. When set, the
  team prioritizes ideas there above everything else.

`/spiral-init` is user-invoked only and never runs a meeting or touches code — it
just maintains the focus brief. You can also hand-edit `docs/spiral/FOCUS.md`
directly; the next meeting picks up whichever is latest. Leave the file absent
(or its lists empty) for no steering.

## Install

### As a plugin (recommended)

```
/plugin marketplace add <path-or-git-url-of-this-repo>
/plugin install team-spiral-meeting
```

### Copy into a project

```
scripts/install.sh /path/to/your/project
```

Copies both skills — `spiral-meeting` (with rulebook and personas) and
`spiral-init` — into `.claude/skills/` and the five agents into `.claude/agents/`
of the target project.

## Run it daily (Claude Code web)

Create a scheduled routine in the target project whose prompt is:

```
/spiral-meeting
```

Easiest way: open the project in Claude Code and say
"schedule a daily routine that runs /spiral-meeting every morning" — the
`/schedule` skill sets up the cloud cron for you. Each run ends with a new
`needs-triage` + `spiral` issue and an artifact link waiting for you.

## Requirements

- `gh` CLI authenticated against the project's repository (for issue creation;
  without it the issue text is written to `SPIRAL-MEETING-ISSUE.md` instead).
- The project should have at least a README — the PO needs a north star.

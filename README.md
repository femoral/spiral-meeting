# Team Spiral Meeting

A Claude Code plugin that runs a **spiral meeting**: a rule-bound roundtable of
five persona subagents that debates what your project should tackle next, votes
on a winner, files it as a `needs-triage`-tagged GitHub issue, and publishes an
artifact explaining the decision. Designed to run as a daily routine in Claude
Code web, or on demand with `/spiral-meeting`.

## The team

| Persona | Cares about | Explores |
|---------|-------------|----------|
| **PO** | Delivering user value; the product's north star (its docs) | README, docs, roadmap |
| **UI/UX** | Usability, design-system fidelity, no nonsense in the UI | Frontend, design files |
| **Tech Lead** | What the code actually does; feasibility and effort | The codebase |
| **Architect** | Fan-in/fan-out, extensibility, maintainability | Structure and boundaries |
| **Mediator** | Only the rules. Knows nothing about the project, on purpose | Nothing |

## How a meeting runs

1. The orchestrator freezes the project on a throwaway git worktree pinned to
   the current commit, so the state can't shift mid-meeting while other agents
   work in the repo. Everyone reads the shared
   [RULEBOOK](skills/spiral-meeting/RULEBOOK.md) (mandatory), does their
   domain-scoped prep against that frozen snapshot, and reports `Hi, I'm ready.`
2. Turns run PO → UI/UX → Architect → TL, up to 10 turns each. First turn is
   each persona's proposal for what to tackle next; after that, open debate.
3. Need implementation facts mid-meeting? Ask the TL — that burns your turn;
   the TL's answer is free. Only the TL may look at code once the meeting starts.
4. The Mediator observes in silence and can end the meeting at any point once
   the debate converges (or degenerates).
5. Last turn = vote. Ties go to the Mediator, judged on argument strength alone.
6. The orchestrator files the winner as a GitHub issue tagged `needs-triage` and
   publishes an artifact explaining it. Open needs-triage issues from previous
   meetings are fed back in so the team never re-proposes the same idea. If the
   debate surfaced **documentation drift** — the docs claiming a feature the code
   doesn't have (or no longer has), caught by the TL — that's flagged on the
   issue and the artifact and filed as a separate `documentation` fix ticket.

`/spiral-meeting dry-run` does everything except create the issue.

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

Copies the skill (with rulebook) into `.claude/skills/` and the five agents
into `.claude/agents/` of the target project.

## Run it daily (Claude Code web)

Create a scheduled routine in the target project whose prompt is:

```
/spiral-meeting
```

Easiest way: open the project in Claude Code and say
"schedule a daily routine that runs /spiral-meeting every morning" — the
`/schedule` skill sets up the cloud cron for you. Each run ends with a new
needs-triage issue and an artifact link waiting for you.

## Requirements

- `gh` CLI authenticated against the project's repository (for issue creation;
  without it the issue text is written to `SPIRAL-MEETING-ISSUE.md` instead).
- The project should have at least a README — the PO needs a north star.

# Personas

One file per persona. A **persona** is a debate *temperament* — how firmly a
discussant defends a position and how readily it concedes — assigned randomly to
each of the four discussants (PO, UI/UX, Architect, TL) at the start of every
spiral meeting. It is **separate from the role**: the role is fixed domain
expertise; the persona changes each session so the debate doesn't converge the
same way every time. The Mediator is never assigned a persona.

The orchestrator (the `spiral-meeting` skill) reads this whole directory at
pre-flight, draws a **balanced** set of four (never all concede-prone, never all
diehard), and privately hands each discussant the **body** of its assigned file.
Personas are private — no discussant ever names or reveals its own.

## File format

`<id>.md`, where the filename stem (`zealot`, `bulldog`, …) is the persona's id:

```
---
name: The Zealot
conviction: 8      # 1 = concedes instantly … 8 = holds to the wall
---

<second-person body describing how this temperament argues — injected verbatim
into the discussant's spawn prompt>

*Hold vs. concede: <one-line directive>*
```

- `name` — display name, used only in the post-meeting artifact "cast".
- `conviction` — integer on a 1..K scale (K = the highest conviction present).
  1 = concedes to the first good counter; K = holds to the wall. This is the
  **only** field the orchestrator's balancing math reads.

## Tuning the roster

- **Add** a persona: drop in a new `<id>.md` with `name` + `conviction`. The
  orchestrator picks it up automatically — no other file changes.
- **Retune** one that misbehaves in meetings: edit just its file (soften/sharpen
  the body, or change its `conviction`).
- **Remove** one: delete its file.

## Balance contract

Each meeting's four are drawn so that at least one sits in the lower third of the
conviction scale, at least one in the upper third, and the spread (max − min) is
at least 4. That guarantees every session has both someone who will hold a line
and someone who will move — the tension that keeps a meeting from collapsing to
unanimous agreement on turn two. The cutoffs are computed from the actual highest
`conviction` in this directory, so they stay correct as the roster is edited.
Keep the scale reasonably spread (don't make every persona a 7 or 8) or the
balanced draw will have nothing to work with.

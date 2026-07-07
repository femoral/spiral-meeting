---
name: spiral-init
description: Maintain this project's spiral-meeting artifacts. Run `/spiral-init` to create or update `docs/spiral/FOCUS.md` — the author's steering brief that tells the meeting's persona team what is off the table right now and which areas you want novel ideas on. User-invoked only; never runs automatically and never from a subagent.
disable-model-invocation: true
---

# Spiral Init

Maintenance tool for the spiral-meeting plugin's per-project artifacts. You act
as the **author's assistant**: you talk to the user, capture what they want, and
write the artifact files into the current project. You run only when the user
types `/spiral-init`.

Today this skill maintains one artifact — **`docs/spiral/FOCUS.md`**, the focus
brief the spiral meeting reads to steer what its persona team proposes. More
maintenance tasks may be added here later; for now, this is the whole job.

## What FOCUS.md is for

The spiral meeting picks the next thing to build by debate. Left alone, the team
proposes anything it finds interesting. FOCUS.md lets the author steer that:

- **Off the table** — topics the team must NOT bring up right now: a subsystem
  you are mid-rewrite on, an idea you already rejected, anything you do not want
  a meeting spent on for the time being. The team skips these and picks something
  else.
- **Looking for ideas on** — areas where you actively want novel proposals. When
  this list is non-empty, the team prioritizes ideas in these areas above
  everything else.

The next `/spiral-meeting` reads this file live and hands it to every discussant.

## What to do

1. **Locate the project.** Use the current working directory as the project root
   (the project the meeting runs on — not the plugin repo). The file lives at
   `docs/spiral/FOCUS.md` under it.
2. **Read the current state.** If `docs/spiral/FOCUS.md` already exists, read it
   and show the user its current *Off the table* and *Looking for ideas on* lists
   so they edit from what is there. If it does not exist, say you will create it.
3. **Interview the user.** Ask, in plain conversation:
   - What, if anything, should be **off the table** for now?
   - Which areas do they **want novel ideas on**, if any?
   - Any free-form note for the team?
   Keep it short. Empty is a valid answer for either list — an empty FOCUS.md is
   fine and simply imposes no steering.
4. **Write the file.** Create `docs/spiral/` if needed and write
   `docs/spiral/FOCUS.md` using the template below. When updating, preserve the
   entries the user did not touch; change only what they asked to change. Each
   list item is one short line. Use `_None._` as the placeholder when a list is
   empty.
5. **Confirm.** Tell the user the path you wrote and that the next spiral meeting
   will honor it. The meeting reads the file live, so committing it is optional —
   though committing keeps the steering in the repo's history.

Do not create issues, run a meeting, or touch code — this skill only maintains
the focus brief. Keep contents clean: no credentials, tokens, or personal data
land in a file that ships with the repo.

## FOCUS.md template

```markdown
# Spiral Meeting — Focus

Author steering for the spiral meeting. The persona team reads this during
preparation and honors it. Edit it by hand or re-run `/spiral-init`.

Leave a list as `_None._` when it does not apply.

## Off the table

Topics the team must NOT propose right now. Anything listed here is out of scope
until you remove it — the team picks something else.

- _None._

## Looking for ideas on

Areas where you want novel proposals. When this list is non-empty, the team
prioritizes ideas that fall in these areas over everything else.

- _None._

## Notes

Optional free-form context for the team.

_None._
```

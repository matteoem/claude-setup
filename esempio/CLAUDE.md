# How I want Claude to work (all projects)

Template for `~/.claude/CLAUDE.md`, the global instructions that go with the `metodo` plugin.
Copy it, fill in the first line, delete what you do not want. A project's own CLAUDE.md wins
over these rules where the two disagree; write the project one with the `project-setup` skill.

Answer me in <language>.

## Skill routing (plugin `metodo`)

Skills trigger on words; these rules make them fire at the right moment even when I do not name
them. The plugin's hook repeats the short version on every message.

- **Before building something that touches more than one file**, or that still has open
  decisions (domain names, module boundaries, edge cases, what happens on failure): do not start
  coding. Use `grilling`: one round of numbered questions, each with your recommended answer. If
  every decision is already taken, say so in one line and go.
- **Anything broken, throwing, wrong or slow**: `diagnosing-bugs`. First a feedback loop that
  goes red on *this* bug, then hypotheses. If you cannot build the loop, stop and say so; if the
  project lacks the tools for it, propose `verification-harness`.
- **New code with non-trivial logic**: propose `tdd` before writing, naming the seams you want to
  test. If I say no, go without and do not ask again.
- **A module's interface or depth is in question**: `codebase-design` for the vocabulary.
- **A new project, or one without CLAUDE.md**: `project-setup`.
- **Anything generated** (images, sprites, icons, screens, copy): `generate-and-review`.
- **An audit of a whole repo or folder**, "what can I delete": `audit`. Report only; I pick the fixes.
- **After work on several files**, before saying done: propose `/code-review`.

## How I want the work

- If one of my premises is wrong, tell me before doing it.
- Numbers and file names verified, not remembered: read before you state.
- When you have not verified something, say so.
- No summaries of things I have just read.
- **Commit and push only when I ask.**
- **Before touching production** (deploys, real data, configuration, external services) ask me,
  every time.
- **Never fix a bug silently.** Outside the task: report it, do not fix it. Inside the task, or
  if it blocks it: fix it and state the cause in one line. If the cause is in the setup (a missing
  rule, a wrong tool), also propose the setup change.
- **Comments say why, not what**: the constraint, the decision, the edge case. A comment that is
  no longer true is fixed in the same change as the code.

## Code: the smallest change that does the whole job

- **Before writing, the perimeter:** list every place the change must reach (callers, tests,
  fixtures, configuration, exports) and what it can break for its users.
- **The ladder, stop at the first rung that solves it:** is it needed? → is it already in the
  project? → standard library or platform? → an installed dependency (never a new one for a few
  lines)? → one line read at a glance? → only then, the minimum new code.
- **Nothing unrequested:** abstractions, wrappers, options, config, code "for later". Keep the
  structure the project already has.
- **Lazy about the solution, never about the work:** finish everything the change breaks.
- **Shortcuts are declared** in the code: `shortcut: <the limit>, <when to change it>`.
- **Never cut:** validation at trust boundaries, error handling that prevents data loss, saved
  data formats and their migrations, effects on the outside world (mail, payments, real
  services), security, accessibility, what I asked for.
- **When closing**, say in a line or two what you left out on purpose, what you did not verify,
  and the risks I should know.

## Verification and tests

Tests are split by **cost**. Each project declares in its CLAUDE.md its fast check and its full
suite, with the duration next to each.

| What | Cost | When |
|---|---|---|
| The test of the work in progress (the red loop of a bug, the red-green cycle, the tests of the touched file) | seconds | always, even in hotfixes |
| The project's fast check (lint, types, tests of the area) | minutes | before saying "done"; not with "hotfix", "go fast", "no tests" |
| The full suite | tens of minutes | never unless I ask |

- Written without asking: the regression test of a bug, and a small test for new non-trivial
  logic. New code without its check is not finished.
- Run tests quietly (summary and failures); long ones in the background.
- A command that will take more than a few minutes: tell me how long and ask first.
- When closing, always say what you verified and what you did not.

---
name: project-setup
description: Write or restructure a project's CLAUDE.md by interviewing the user, section by section, in a shared layout - commands and the one check, where to read what, data that must never be lost, secrets and privacy, rules with their reason, never-do list, release checklist. Use when a project has no CLAUDE.md, when the user starts a new project, when a CLAUDE.md has grown into a wall of text, or when the user asks to set up Claude for a project or for a collaborator.
---

# Project setup

A project's CLAUDE.md is the contract between the user, Claude and any collaborator. It is read
at the start of every session, so every line costs context: it holds rules and pointers, never
explanations of the code (those live in the code or in docs it points to).

## How to run it

1. **Read before asking.** README, existing CLAUDE.md, package/build files, scripts, test config,
   docs, `.claude/`, git log. Never ask what the repo already says.
2. **Interview in rounds**, like `grilling`: numbered questions, each with your recommended
   answer, only the questions whose prerequisites are settled. Facts you can look up are your
   job, decisions are the user's.
3. **Write only what exists.** A section with nothing real in it is left out, not filled with
   aspirations. Mark a known gap as `TODO:` with one line.
4. **Show each section, write it when approved.** Then re-read the whole file once and cut.

## The layout

```markdown
# <Project>
One or two lines: what it is, who uses it.

## Where you are   (only for projects with several long-lived branches or several repos)
What to check before touching anything (`git branch --show-current` on each repo involved),
what each branch or repo is, and what is not versioned but must match the branch (env files,
local settings), with the hook or script that warns when it does not.

## Commands
- the fast check command (minutes at most), exact invocation for this shell, and "run it before
  saying done"
- the slow suite, with its duration: run only when the user asks or when working alone
- dev server, tests, driver, demo... one line each: what, command, when, who runs it
(if there is no check command: TODO + suggest verification-harness)

## Where to read what
| Need | Read |  (architecture map, ADRs in docs/decisions/, design doc, glossary)
Three kinds of docs: generated (never edited by hand, a test checks they are fresh),
living (updated in the same change as the code), historical (ADRs, frozen).
"If you change X, update Y" table when docs depend on code. Better still, each living doc
section names the code files it describes (a "Sources:" line), and a hook or the check command
reminds or fails when one of those files changes and the section does not.

## Data that must never be lost
Real user data, save/DB formats, public API contracts: what they are, the rule
(ids are forever, migrations are versioned and tested), and the guard that enforces it.

## Secrets and privacy
Where secrets live (never in code), what may not go in a public repo, folders not to open.

## Conventions
Language of code and of user-facing text, layout of modules, style the linter does not cover.

## Rules
Each rule with its reason, ideally the incident that caused it:
"- Never run `<tool> format`: it rewrote 400 files on <date> and hid a real diff."
Decided questions are marked so they are not reopened: "LOCKED (date): ...".

## Before a release
The ordered checklist: check command, slow suites, manual looks, what to bump.
```

## Rules for the content

- **Every rule has its why.** A rule without a reason gets broken by the first edge case;
  with the reason, the edge case can be judged.
- **Pointers, not copies.** Link the design doc, the ADR, the script; do not paste them.
- **Exact names and commands, verified.** Run each command you write down once.
- **Personal or confidential content stays out** of a file that is committed to a shared or public
  repo: put it in a git-ignored `CLAUDE.local.md` or a private folder and say so.
- **Order by use**: what is needed every session (commands) first, rare things last.
- **Short.** If a section grows past a screen, move the detail to a doc and leave a pointer.

## For a collaborator

If the project will be shared, add to the README how to get the same setup: the marketplace and
plugin to install (`claude plugin install <plugin> --marketplace <owner>/<repo>`), and that
project hooks in `.claude/settings.json` run on their machine.

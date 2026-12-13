---
name: verification-harness
description: Build or complete the tools that let Claude verify a project on its own - one check command, a driver that reaches any state and asserts on a log, a structured event log, regression checks born from real bugs, guards on real data, a ratchet for lint counts. Use when a project has no way to tell green from red, when diagnosing-bugs cannot build a feedback loop, when starting on an existing project, or when the user asks how to test or verify something end to end.
---

# Verification harness

`diagnosing-bugs` and `tdd` are only as good as the loop they run in. This skill builds that
loop once per project, so every later bug and feature starts from "run this, it goes red".

The patterns below come from real projects (a web game, a Python web product, a headless game
engine, an LLM voice agent). Take the shape, not the code.

## 1. Inventory first, build second

Read the project's CLAUDE.md, its scripts folder, its test config, and how it is launched. Fill
this table with what exists (file path) or "missing":

| Piece | What it is |
|---|---|
| **One check command** | a single fast command (`check.bat`, `make check`, `scripts/check.py`) that runs lint, typecheck, fast tests and build in a few minutes at most, keeps going past a failure, prints a summary, exits non-zero if anything is red |
| **Slow suite** | the long tests (full regression, end to end, real-sized data), with their duration written next to the command; never part of the fast check |
| **Driver** | a script that starts the program, puts it in an exact state and asserts on the outcome |
| **State shortcuts** | dev-only flags, seeds, fixtures or scenario files that reach any state in seconds |
| **Event log** | structured lines (`event=name key=value`, ids, a correlation id), never personal data or secrets |
| **Regression checks** | one script or test per past incident, named after it |
| **Real-data guards** | tests can never touch the user's real data or paid services |
| **Ratchet** | counts of lint/type findings that may only go down |
| **Test inventory** | every test is either in the automated list or excluded with a written reason |

Show the table to the user. Build the missing pieces **one at a time, smallest first**: almost
always the one check command, because every later piece plugs into it.

## 2. The rules every piece follows

- **Claude runs it, not the user.** Write the exact invocation that works in this shell into
  CLAUDE.md (e.g. "from PowerShell `& .\check.bat`, `cmd /c` fails"), and when to run it.
- **Assert on events, not on screenshots.** Screenshots are for judging visuals; correctness is
  checked on the log or on saved state. A check that can only be judged by eye is not a check.
- **Exit codes mean something.** Red = non-zero, always. A check that prints a warning and exits
  0 will be ignored.
- **Deterministic and fast.** Pin time, seed randomness, isolate the filesystem, cut the network.
  A slow suite gets a marker and is excluded by default, run explicitly by its own command.
- **Three costs, and who runs which.** The test of the work in progress (the red loop of a bug,
  the red-green cycle, the tests of the touched file) runs always, in seconds; a hotfix keeps at
  least the test of its bug. The fast check runs before saying done when working with the user,
  and not when they say "hotfix", "go fast" or "no tests". The slow suite never runs unasked;
  when the user leaves Claude working alone, it runs at each milestone and at the end, in the
  background. A command that will take more than a few minutes: say how long and ask first.
  Either way, the closing message says what was verified and what was not ("fast check green;
  full regression not run, it takes 35 minutes").
- **Quiet output.** Tokens are spent by output, not by duration: a check prints a summary and
  the failures, not every passing line, and a long one runs in the background with only its
  outcome read.
- **Throwaway scripts are named `_something` and deleted after use**; anything worth keeping
  becomes a named regression check.
- **The test bench and production share one implementation.** If the harness re-implements a
  piece of logic, it can pass on code production never runs. Extract the shared part, and state
  explicitly anything that cannot be shared.

## 3. Templates by kind of project

**Web app / browser game.** Playwright (or headless Chromium) driver with commands like
`walk`, `tap <selector>`, `until <event>`, `expect <event> [text]`, `shot <name>`. Dev-only URL
params to reach states (`?date=`, `?unlock`, `?scenario=`). A small debug object on `window`
in dev (`window.__app.log()`, `.state`, `.why()` = what is keeping the app busy). The event
log lives in memory/localStorage and the driver reads it. Speed mode for tests (shorter
animations) that the driver always turns on.
To look around and debug by hand during the work (console, network, DOM, a screenshot), a
browser MCP such as Chrome DevTools MCP (plugin `strumenti`); anything checked twice becomes a
driver script, because the MCP session leaves nothing that runs again.

**Backend / CLI / data product.** Fixtures and a temp database per test; autouse fixtures that
point paid APIs at a dead port and clear secret env vars. Golden-output diffs: run on a copy of
real data before and after a change and diff the results. A demo run that saves numbered
screenshots and a step log to a dated, git-ignored folder (keep the last N).

**Headless engine / simulation.** One small entry point per scenario: set up an exact state,
run the real components, tag every log line with the scenario name and a run id. The check is a
grep on the structured log (`errors=0`, `result=completed`). Run past the decision under test
until it really resolves.

**LLM / agent behaviour.** A golden bench: cases with deterministic checks plus quality
criteria, a stand-in tool layer, a saved baseline, a blind comparison of two versions. Cases
come from real use, not invented ones; each runs 3-5 times, since one run of a non-deterministic
model proves nothing; and the bench includes a case where the model breaks the expected format, so
the failure path of whatever parses its output is tested too. A text-only REPL to talk to it
without audio/UI. A boot smoke test that runs the real entry point
with the heavy parts stubbed. Fix order for a behaviour bug: code, then tool, then an existing
instruction, and only last a new prompt rule; turn the live bug into a failing case first.

## 4. Guards on what must never be lost

- **Real data:** hash the user's data folders before and after the test run and stop if anything
  changed. Tests read real saves/fixtures (copies), never write them.
- **Effects outside the program:** in tests and in development, emails, notifications, payments
  and calls to third-party services reach only a safe list (the team, a sandbox account). Make
  real recipients unreachable by configuration, not by remembering to be careful.
- **Formats that live in users' data** (save files, DB rows, API payloads): a test opens real,
  recent samples on every run; changing the meaning of a field needs a versioned migration with
  its own test.
- **Ratchet:** a baseline file with counts per rule; the check fails if any count goes up and
  lowers the baseline when one goes down (commit it). Pin the tool version: a new version changes
  the counts by itself.
- **Test inventory:** a meta-test fails if a test file is in neither the automated list nor the
  excluded list (with its reason: needs hardware, network, real accounts).

## 5. Write it down

Every piece built gets one line in the project's CLAUDE.md "Commands" section: what it does,
the exact command, when to run it, and what red means. A regression check gets one line too,
with the incident it guards. If the project has no CLAUDE.md yet, use `project-setup`.

Done when the user can say "it's broken" and you can answer with one command that goes red.

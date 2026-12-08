---
name: audit
description: Quality audit of a whole repo or of a folder - bugs, security holes and data loss, what breaks under the real load, risky code without a test, slow paths, and code to delete, reuse, merge or split - plus the ledger of declared shortcuts. Ranked, numbered, every finding backed by a concrete case. A one-shot report that changes no code. Use when the user asks to audit or review a whole codebase, find bloat or over-engineering, "what can I delete", or when inheriting or returning to a project.
---

# Audit

Adapted from Ponytail's `ponytail-audit` and `ponytail-debt` (MIT, see `THIRD_PARTY.md`).

Audit the repo like the developer who just inherited it and will be called when it breaks.
Order of importance: **correct, safe, holds under the real load, tested, fast, lean.** Lean
still counts: every extra line has to be read, tested and fixed later.

This is a report. It changes no code: fixes come after, the ones the user picks.

## 1. Map first

- Audit what the user names (a folder, a package); nothing named means the whole repo.
- Read the project's CLAUDE.md and docs first, then README, build and deploy config, the
  dependency list, the entry points (main, routes, handlers, jobs, CLI commands) and the tests.
- **State the expected load**: one person running a script, one player on a phone, or many
  users and processes at once. Judge scale against that, and say which load you assumed.
- Trace the main flows end to end: where data comes in, what is stored, what goes out. Read
  those paths fully: user input, money, auth, writes to saved data, background jobs, anything
  shared between processes.
- Big repo: go deep where a mistake costs most, not file by file. Say what you did not read.

## 2. Look for

1. **Bug:** a wrong result, a crash, a missed edge case (empty, zero, last item, rounding,
   time zones), callers that disagree with what a function returns, the same rule applied
   differently in two places.
2. **Risk:** security holes (injection, weak randomness, secrets in code, unchecked user
   input), data loss (swallowed errors, writes in the wrong order, no transaction, a saved
   format changed without a migration), effects that can reach real people or services from a
   test or dev run.
3. **Scale:** fine for one, wrong for the expected load: check-then-write races, the same
   work done by every process, lists or memory that only grow, a query per item, O(n^2) on
   big input, per-process state that must be shared.
4. **Missing test:** risky logic (a branch, a parser, money, security, data writes) with no
   test that fails when it breaks. One good test, not coverage.
5. **Speed:** big slowdowns are problems; small wins (repeated work in a hot loop) are
   suggestions.
6. **Lean** (the vocabulary is `codebase-design`'s):
   - delete: dead code, unused options, flags and config, speculative features;
   - reuse: two helpers doing the same thing (keep one, name its path);
   - stdlib or platform: it already does it; a dependency doing what a few lines can do;
   - one adapter: an interface with one implementation, a factory with one product, a wrapper
     that only passes calls through;
   - merge: near-copies that must change together;
   - split: a module doing several unrelated jobs, split by job, never by line count.

## 3. Check before you report

- **Every finding needs a concrete case**: "this input or this situation leads to this wrong
  result". No case, no finding.
- Before calling code unused, grep the whole tree for it: tests, fixtures, config, string and
  dynamic references, save files and content data.
- A `shortcut:` comment that names its limit is a decision, not a finding, unless the expected
  load already crosses that limit.
- Propose the smallest fix that works, preferring fixes that delete code. Never propose
  layers, frameworks or config the problem does not need.
- No style taste, no "consider", no vague worries.

## 4. Output

In the user's language, short sentences, everyday words; explain a technical term the first
time. The reader may never have seen this code.

Start with **What this repo does**: two or three sentences, and the load you assumed.

Then the findings in three groups, most important first; skip empty groups:

- **Must fix:** bug, security, data loss, breaks at the expected load.
- **Should fix:** risky code without a test, real slowness, duplication, a module mixing
  jobs, code that should not exist.
- **Nice to have:** small speed-ups, shorter forms.

Number the findings across all groups, so the user can say "fix 2 and 5". At most 20; if
smaller ones were left out, say how many. Each finding has four parts, one or two sentences
each, and its location as `path:line`:

```
2. **Orders land on the wrong day** (`billing/close_day.py:40-52`)
   - What this is: at midnight this job closes the day and bills its orders.
   - Problem: it takes "today" from the server clock in UTC; an order at 00:30 in Rome is
     billed on the day before.
   - Fix: compute the day once in the shop's time zone. One line, nothing else changes.
   - If we skip it: late orders get the wrong date and accounting fixes them by hand.
```

Then **Declared shortcuts**: every `shortcut:` comment as `path:line | limit | when to
upgrade`, flagging the ones whose limit the expected load already crosses. Skip the section
if there are none.

End with:

- **Verdict:** one line, healthy or what to fix first.
- **Lean:** `-N lines, -M dependencies possible`, when lean findings exist.
- **Not checked:** the parts you did not read or could not run.

Nothing found: what the repo does, "Healthy, nothing to fix", and one line on what you checked.

## 5. After the report

The user picks the findings to fix. Each fix is a normal task: its own diff, and the bug ones
go through `diagnosing-bugs` (a loop that goes red first).

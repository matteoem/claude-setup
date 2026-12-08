---
name: generate-and-review
description: The loop for anything generated rather than written by hand - images and sprites from an image generator, icons, UI screens, illustrations, marketing copy, sample data. Spec with measurable acceptance checks, a ready package for the user to run in an external generator, measure and look at the result in context, critique, keep or redo, at most 3 tries. Use whenever an artifact comes from a generator (AI image tools, LLM copy, design tools) or when a generated result "looks off".
---

# Generate and review

Generated artifacts fail in ways code review does not catch: the wrong size, a style drift, a
constraint silently ignored. This loop makes each attempt cheap to judge and stops it from
going round forever.

## 1. Spec with checks you can measure

Before generating, write what "accepted" means, as checks a script or a look can decide:
size and grid (e.g. "16x23 px, each pixel a crisp block"), palette or outline colour,
transparency, text length, tone, what must NOT appear. Tie each check to the project's style
guide or design doc when one exists; if a check has no rule behind it, propose adding the rule.

## 2. A package the user can run in one go

When generation happens in a tool Claude cannot drive (an image generator in a browser, a
design tool), prepare **one folder per artifact**:

```
<theme>/<NN - name>/
  PROMPT.txt        only the text to paste
  attachment-1-*.png  every reference copied in, numbered in the order to attach
  README.txt        the steps, and where the result goes
  RESULT.png        <- the user saves the output here
```

Build the folder with a script (copy, crop and compose references; never "attach X from that
other folder"). Compose references instead of pointing at old sheets: the current sprites in the
target order, a screenshot of where it will live, the target grid enlarged. Open the folder
for the user at the end.

## 3. Measure, then look in context

When the result arrives:

1. **Measure** every check from step 1 with a script (dimensions, block grid, palette, outline
   colour, holes in the outline, text length). Report numbers.
2. **Put it where it will live** (cut it, wire it in, take a screenshot of the real screen) and
   judge it there, next to its neighbours. An asset that looks good alone and wrong in context is
   wrong.
3. **Critique against the spec** in one short list: what passes, what fails, why.

## 4. Keep, redo or change strategy

- **Keep** when the checks pass and it reads well in context.
- **Redo** with a corrected prompt that names the failed check explicitly.
- **At most 3 tries, then ask the user.**
- **A constraint ignored twice will be ignored a third time.** Change strategy instead: do that
  part in code, post-process, split the job into smaller artifacts, relax the constraint with the
  user, or retouch by hand. Say which.
- **Never silently "fix" by degrading.** Shrinking a too-detailed image, stretching, re-colouring:
  if the style guide forbids it, say so and ask; if it is the chosen fallback, say what it costs.

## 5. Keep what you learned

Generated outputs that are not approved go to a git-ignored scratch folder. When a prompt
trick works (or a generator reliably fails at something), write one line in the project's
docs or memory so the next package starts from it.

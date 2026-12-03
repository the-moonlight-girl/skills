---
name: code-quality
description: Reference catalog of code smells and the refactorings that remove them. Use when writing, modifying, or reviewing source code — before implementing a change to shape it well, while implementing when a unit starts to grow, and before reporting the task done to self-review the diff. Load the catalog first, then only the one to three smell files that match the code in front of you.
---

# Code quality

A working reference for producing code that stays readable and changeable. It is organised so the
catalog is paid for once and only what the current code needs is read after that.

## Loading rules

1. Always start at [references/smells/README.md](references/smells/README.md). It holds the category
   index, a one-line definition per smell, and a triage table from observation to smell.
2. Open a smell file only when the code in front of you shows its symptoms. One to three files per
   change is normal; reading all twenty-three is not.
3. Do not read ahead of the code. This is a lookup table, not a checklist to run top to bottom.
4. Follow a "Related" link only when the current code shows that sibling too.

## When to use

- **Before implementing** — choose names, boundaries and signatures with the smells in mind, so the
  shape is right the first time.
- **While implementing** — when a function, type, parameter list or module starts to grow, check the
  matching entry instead of pushing through.
- **After implementing, before reporting done** — review the diff against the catalog and fix what it
  finds. This pass is part of the task, not a follow-up ticket.

## The self-review pass

Walk the diff once, file by file, and ask:

1. Is any unit much longer than the rest of its file? → [Long Method](references/smells/bloaters/long-method.md), [Large Class](references/smells/bloaters/large-class.md)
2. Does the same fragment appear twice with small variations? → [Duplicate Code](references/smells/dispensables/duplicate-code.md)
3. Do several call sites repeat the same group of values? → [Data Clumps](references/smells/bloaters/data-clumps.md), [Long Parameter List](references/smells/bloaters/long-parameter-list.md)
4. Does a method read mostly someone else's data? → [Feature Envy](references/smells/couplers/feature-envy.md)
5. Would one small conceptual change require touching several unrelated files? → [Shotgun Surgery](references/smells/change-preventers/shotgun-surgery.md)
6. Does one file change for unrelated reasons? → [Divergent Change](references/smells/change-preventers/divergent-change.md)
7. Is anything unused, unreachable, or written for a future that has not arrived? → [Dead Code](references/smells/dispensables/dead-code.md), [Speculative Generality](references/smells/dispensables/speculative-generality.md)
8. Does a comment explain *what* the code does instead of *why*? → [Comments](references/smells/dispensables/comments.md)

## Rules of engagement

- **Fix what you touched, or what blocks the change.** A smell elsewhere in the file is a note to
  report, not a licence to rewrite it.
- **Tests before refactoring.** If the behaviour is not covered, add the test first. Refactoring
  without a safety net is rewriting with extra steps.
- **Smallest refactoring that removes the smell.** State the smell, the evidence (file and line), why
  it hurts *in this code*, and the move.
- **Never trade one smell for another.** Splitting a long method into nine one-line helpers creates
  [Lazy Class](references/smells/dispensables/lazy-class.md) and
  [Middle Man](references/smells/couplers/middle-man.md); a parameter object nobody asked for is
  [Speculative Generality](references/smells/dispensables/speculative-generality.md).
- **Project conventions and explicit instructions win.** When the codebase disagrees with this catalog
  — layering, generics, error style, naming — follow the codebase and say why.
- **Duplication is not always a smell.** Two fragments that merely look alike today and change for
  different reasons are cheaper apart. Extract at the third copy, or when a shared reason to change
  appears.
- **Not every shape is a defect.** Data-only types at an IO boundary, thin adapters over third-party
  APIs, a switch that translates an external code once, and an interface with a single implementation
  used as a test seam are all legitimate. The smell is the *reason* a shape exists, not the shape.

## How to report

For each finding: the smell, its location, the concrete cost in this code, and the smallest move that
removes it. No smell name without evidence; no rewrite without a test.

## Adding references

The catalog is meant to grow (principles, refactorings, test design). Add a folder under
`references/`, a `README.md` that indexes it the same way, and a line in the loading rules above. Keep
each leaf file about one idea and short enough to read in one sitting.

Source for the smell taxonomy: <https://refactoring.guru/refactoring/smells>.
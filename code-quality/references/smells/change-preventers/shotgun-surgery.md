# Shotgun Surgery

Change Preventers · <https://refactoring.guru/smells/shotgun-surgery>

## What it is

One conceptual change requires many small edits spread across unrelated files — and forgetting any one
of them leaves the system subtly wrong.

## Symptoms

- Adding a field means editing the migration, the row struct, the domain type, the DTO, the mapper, the
  validator, and two test fixtures.
- A rename is a multi-file diff dominated by mechanical edits.
- Reviewers ask "did you also update X?" in pull requests — the codebase does not.
- The knowledge of one rule is scattered: each file holds a fragment, and no file states the whole.
- Tests break in several packages for a single feature change.

## Why it hurts

- Easy to miss a site: the compiler catches some, tests catch fewer, production catches the rest.
- Review cost is high and the diff hides the actual intention among mechanical edits.
- New contributors cannot find all the places to touch.

## Fixes

| Move | When it applies |
| --- | --- |
| **Move Method / Move Field** | Gather the scattered fragments into one owner. |
| **Inline Class** | The fragments only exist because a concept was split too finely. |
| **Extract Class** | The rule lives in a place that cannot express it; give it a home. |
| **Consolidate conversion** | One mapper/serialiser owns the shape, instead of one per call site. |

## Example

```pseudo
// a new "nickname" field requires edits in:
migrations/0042_add_nickname.sql
models/user.go            // row struct + domain struct
api/dto.go                // request + response
api/mapper.go             // toDto + fromDto
validation/user.go        // rules
fixtures/user_fixture.go
```

```pseudo
// one descriptor drives the mechanical parts:
type UserField = { dbColumn, apiName, validate }
fields = [ ..., nickname ]
// row/domain/dto/validation generated or derived from `fields`;
// genuinely bespoke logic stays hand-written in one place.
```

## Guardrails

- Map the change before fixing it: list every site, then decide which belong together. Some spread is
  inherent (migrations, wire schemas) — aim for *one obvious place per concern*, not zero places.
- Write a test that fails when a site is missed (e.g. round-trip through the mapper) so the next
  change is caught.
- Do not centralise by creating a god type: gathering everything into `UserService` trades this smell
  for [Divergent Change](divergent-change.md).
- Code generation is a legitimate fix for mechanical spread; hiding rules in generic metadata for
  bespoke logic is not.

## Related

- [Divergent Change](divergent-change.md) — the mirror image: one file, many reasons.
- [Duplicate Code](../dispensables/duplicate-code.md) — scattered copies of one rule.
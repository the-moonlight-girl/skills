# Long Parameter List

Bloaters · <https://refactoring.guru/smells/long-parameter-list>

## What it is

A signature with more parameters than a caller can pass correctly without consulting the definition.

## Symptoms

- Four or more parameters, especially consecutive ones of the same type.
- Call sites pass `nil`/`null`/`0`/`false` for arguments the caller does not care about.
- Callers compute values only to hand them over, right before the call.
- Two arguments are always derived from each other (a `user` and its `userId`).
- Adding a feature means touching every call site of the function to append an argument.
- Boolean flag parameters that switch the function between two behaviours.

## Why it hurts

- **Misuse is easy and silent**: swapped arguments of the same type compile and run.
- **Evolution is expensive**: one new parameter is an edit in every caller.
- **The signature hides coupling**: passing `a.b.c.d` tells the callee nothing about where it came
  from, yet it now depends on all of it.
- Default values pile up to keep old callers compiling, so behaviour depends on call history.

## Fixes

| Move | When it applies |
| --- | --- |
| **Replace Parameter with Method Call** | The callee could obtain the value itself from something it already has. |
| **Preserve Whole Object** | Several parameters come from one object the caller already holds. |
| **Introduce Parameter Object** | The parameters form a concept that will be passed around again. |
| **Remove Flag Argument** | A boolean selects between two behaviours — make two named functions. |
| **Builder / named arguments** | The caller genuinely needs many optional settings (config, queries). |

## Example

```pseudo
function createReport(userId, startDate, endDate, includeDrafts, locale, timezone, format)
```

```pseudo
function createReport(user, range: DateRange, options: ReportOptions)
```

## Guardrails

- Three parameters is not a rule; a well-named pair is better than a parameter object nobody needed
  (see [Speculative Generality](../dispensables/speculative-generality.md)).
- Do not "fix" the list by stuffing unrelated values into a generic map or options bag — that hides the
  contract instead of simplifying it.
- A parameter object that holds only fields and no rules is a
  [Data Class](../dispensables/data-class.md); give it the validation the parameters needed anyway.
- Constructor injection with several collaborators is a different case: those are dependencies, not
  data, and grouping them rarely helps.

## Related

- [Data Clumps](data-clumps.md) — the same group appears across several signatures.
- [Primitive Obsession](primitive-obsession.md) — the list is often many primitives in a row.
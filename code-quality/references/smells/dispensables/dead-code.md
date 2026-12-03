# Dead Code

Dispensables · <https://refactoring.guru/smells/dead-code>

## What it is

Code nothing can reach: unused functions, unreachable branches, stale feature flags, exports nobody
imports, and commented-out blocks kept "just in case".

## Symptoms

- A variable, parameter, field or function with no reader, or only referenced by itself.
- A branch behind a constant condition (`if (false)`, `if (DEBUG && false)`).
- A feature flag that has been on in every environment for months, with both paths still written.
- Commented-out code, often with a date.
- An interface method no caller uses, or a parameter every caller passes the same value for.
- Code that only a deleted test referenced.

## Why it hurts

- Readers must decide whether the code is load-bearing; that decision is repeated at every visit.
- Dead branches carry tests and maintenance cost and hide the live path.
- It rots: APIs it calls get removed and nobody notices until the branch is "revived".
- It inflates review diffs and coverage numbers, creating false confidence.

## Fixes

| Move | When it applies |
| --- | --- |
| **Delete it** | Version control keeps the history. The default move. |
| **Remove Parameter** | The parameter is unused or always the same value. |
| **Collapse Hierarchy** | A subclass is no longer distinct. |
| **Inline Method / Class** | The wrapper has one caller and adds nothing. |
| **Finish the flag** | Remove the flag and keep only the winning branch. |

## Example

```pseudo
function renderUser(user, legacy = false):
    if legacy:                 // flag off in every environment since 2024
        return renderLegacyUser(user)
    return renderUserCard(user)

// function renderLegacyUser(user) { ... }
```

```pseudo
function renderUser(user):
    return renderUserCard(user)
```

## Guardrails

- **Check before deleting.** Public API of a library, serialisation fields, reflection/DI-discovered
  members, migration scripts, and handlers registered by name are not dead just because a local grep
  finds no caller. Look for the dynamic path first.
- Delete in a separate commit from behaviour changes so a revert is clean.
- Do not keep a flag "in case we roll back" once the rollout is complete; if rollback is needed, it is
  a deploy concern, not a code path.
- Commented-out code is not documentation; if the reason matters, write the reason, not the code.

## Related

- [Comments](comments.md) — commented-out blocks.
- [Speculative Generality](speculative-generality.md) — unused hooks and parameters created on purpose.
- [Lazy Class](lazy-class.md) — a type kept alive by one vestigial caller.
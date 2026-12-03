# Divergent Change

Change Preventers · <https://refactoring.guru/smells/divergent-change>

## What it is

One type or file that has to be modified for several unrelated reasons: one change for the storage
format, another for the API contract, another for validation, all landing in the same place.

## Symptoms

- The file appears in unrelated pull requests: a database column, a report layout, and an auth rule all
  touch it.
- Commit messages for the same file have nothing to do with each other.
- The type's name is broad enough to host anything (`UserManager`, `OrderService`, `Api`).
- Sections of the file are edited by different people and conflict on merge.
- Tests for the type are grouped by feature rather than by unit, because the unit mixes features.

## Why it hurts

- Merge conflicts and a wide blast radius for every small change.
- Mixed concerns make it impossible to test one axis in isolation (the HTTP layer needs a database to
  exercise validation).
- Reviewers must hold the whole file in mind to judge one hunk.

## Fixes

| Move | When it applies |
| --- | --- |
| **Extract Class** | Each reason to change becomes its own type. |
| **Move Method / Move Field** | The responsibility already exists elsewhere; the member is in the wrong home. |
| **Extract Interface** | Different callers only need slices of the type. |
| **Split by layer at the boundary** | Persistence, transport and domain logic separated explicitly. |

## Example

```pseudo
class UserService:
    function validateSignup(dto) ...
    function toRow(user) ...        // storage shape
    function fromRow(row) ...       // storage shape
    function toJson(user) ...       // API shape
    function sendWelcomeEmail(user) ...
```

```pseudo
class UserService      { function signup(dto); function user(id) }
class UserRepository   { function save(user); function byId(id) }   // storage reasons
class UserPresenter    { function json(user) }                       // API reasons
class WelcomeMailer    { function send(user) }                       // messaging reasons
```

## Guardrails

- Measure by **reasons to change**, not by size. A large but cohesive type (one axis) is fine.
- Splitting must follow the axes you can name from the commit history — do not split on hunches.
- Do not create an interface per method to "reduce coupling"; see
  [Speculative Generality](../dispensables/speculative-generality.md).
- A boundary type (handler, controller) legitimately changes when the transport changes; the question
  is whether it *also* changes for storage and domain reasons.

## Related

- [Shotgun Surgery](../change-preventers/shotgun-surgery.md) — the mirror image: one reason, many files.
- [Large Class](../bloaters/large-class.md) — the size symptom of the same problem.
# Long Method

Bloaters · <https://refactoring.guru/smells/long-method>

## What it is

One function that performs several distinct jobs, so it can only be summarised with a conjunction:
"validate the request **and** load the user **and** build the response".

## Symptoms

- Comments that split the body into sections — the comments are naming the functions that should
  exist.
- Local variables numbered or suffixed (`result`, `result2`, `tmp`), because each section needs its
  own working state.
- Deep nesting: the reader has to keep four conditions in mind to reach the line that matters.
- The name needs "and", "handle", "process" or "manage" to cover what it does.
- It is only testable through its longest path, because the interesting branch is buried inside.

## Why it hurts

- Each extra responsibility adds a reason to touch the function, so unrelated changes collide in the
  same diff.
- A reader must reconstruct all of it to change any of it.
- Bugs cluster in the branches nobody re-reads.

## Fixes

| Move | When it applies |
| --- | --- |
| **Extract Method** | A block can be named by *intent* rather than by lines. The default move. |
| **Replace Temp with Query** | Locals exist only to feed a later step; compute them where needed instead of threading them through. |
| **Decompose Conditional** | The length is really a nested condition; extract the condition and each branch. |
| **Replace Method with Method Object** | Locals are so entangled that nothing extracts cleanly — turn the function into an object whose methods share the state. |
| **Split Loop** | One loop does several unrelated aggregations. |
| **Preserve Whole Object / Introduce Parameter Object** | The function is long partly because it unpacks many arguments. |

## Example

```pseudo
function registerUser(payload):
    if payload.email is empty or not payload.email.contains("@"):   // validate
        return error("bad email")
    if payload.age < 18:
        return error("too young")

    existing = db.findUserByEmail(payload.email)                    // check duplicates
    if existing != null:
        return error("already registered")

    hash = hashPassword(payload.password)                            // persist
    user = new User(payload.email, hash, payload.age)
    db.save(user)

    mailer.sendWelcome(user.email)                                   // notify
    return ok(user)
```

```pseudo
function registerUser(payload):
    validateRegistration(payload)
    ensureEmailIsFree(payload.email)

    user = createUser(payload)
    mailer.sendWelcome(user.email)
    return ok(user)
```

## Guardrails

- Extract by **why**, not by line count. A 40-line function that reads as one continuous story is
  fine; a 15-line function with three responsibilities is not.
- If the extracted piece needs five parameters and mutates shared state, extraction is the wrong move
  — the state wants to be an object (see [Long Parameter List](long-parameter-list.md),
  [Data Clumps](data-clumps.md)).
- Do not extract one-line wrappers; that produces [Middle Man](../couplers/middle-man.md).

## Related

- [Large Class](large-class.md) — usually grows with its methods.
- [Duplicate Code](../dispensables/duplicate-code.md) — long methods hide repeated fragments.
# Comments

Dispensables · <https://refactoring.guru/smells/comments>

## What it is

Commentary used in place of clear code: restating what a line does, labelling sections of a long
function, keeping a previous implementation alive, or apologising for a bad name.

## Symptoms

- `// increment counter` above `counter++`.
- Section banners inside one function: `// validate`, `// save`, `// notify`.
- Commented-out code, sometimes with a date and an author.
- A comment that contradicts the code it sits on — nobody updated it.
- A comment explaining *what* a variable holds, because its name says nothing.
- A TODO without an owner, an issue link, or a date.
- A long comment justifying why a workaround is fine, which is the only place the constraint is
  written down.

## Why it hurts

- Comments are not compiled or tested: they rot silently and become misinformation.
- Commented-out code makes the reader diff versions mentally to find the live path.
- A what-comment hides the missing extraction — the function should be named instead
  (see [Long Method](../bloaters/long-method.md)).
- Noise trains readers to skip comments, including the ones that matter.

## Fixes

| Move | When it applies |
| --- | --- |
| **Rename** | The comment names a variable, function or type badly. |
| **Extract Method** | The comment labels a block; the new name replaces it. |
| **Delete** | Commented-out code — version control already keeps it. |
| **Keep and sharpen** | The comment states a *why*: a constraint, a workaround, an external bug, a decision. |

## Example

```pseudo
// check if user can access the document
// if the user is the owner, or is an admin, or has a share
if user.id == doc.ownerId or user.isAdmin or shares.contains(user): ...
```

```pseudo
if canAccess(user, doc): ...

// Uploads must be sequential: the storage layer dedupes by content hash
// and races when two writes of the same file are in flight. See INC-412.
function uploadSequentially(files) ...
```

## Guardrails

- This smell is about comments **standing in for code**, not about comments in general. A comment that
  carries information the code cannot (why, constraint, history, link to a bug, external quirk) is
  required — removing it makes the code worse.
- Do not answer a confused reader by adding a comment when a rename fixes it. Ask what the author
  would have named the value.
- Keep doc comments that state a contract (parameters, invariants, side effects) on public API; those
  are specification, not narration.
- If a comment explains a workaround, make it actionable: link the issue and say when it can go.

## Related

- [Long Method](../bloaters/long-method.md) — section comments are its tell.
- [Dead Code](dead-code.md) — commented-out blocks are dead code that still costs attention.
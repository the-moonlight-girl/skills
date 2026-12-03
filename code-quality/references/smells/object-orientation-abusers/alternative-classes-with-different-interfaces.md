# Alternative Classes with Different Interfaces

Object-Orientation Abusers · <https://refactoring.guru/smells/alternative-classes-with-different-interfaces>

## What it is

Two or more types perform the same role but expose it under different names and shapes, so callers
cannot treat them uniformly and duplicated client code grows around each.

## Symptoms

- `S3Uploader.putObject` and `LocalUploader.writeFile` do the same job; callers branch on the type.
- The same logic exists in two services with renamed variables.
- Call sites convert one type into the other before use, or wrap one in an adapter full of
  pass-through methods.
- New code must be written twice: once per backend, once per variant.
- Tests only cover one of the alternatives, because covering the other means rewriting the setup.

## Why it hurts

- Variation cannot be introduced by substitution — it needs a conditional at every call site.
- The two implementations drift: a fix in one is forgotten in the other (see
  [Duplicate Code](../dispensables/duplicate-code.md)).
- Tests and fakes must be built twice.

## Fixes

| Move | When it applies |
| --- | --- |
| **Rename Method** | The difference is only vocabulary. |
| **Move Method / Move Field** | The shared behaviour sits in the wrong place in one of them. |
| **Extract Superclass / Extract Interface** | The role is genuinely shared; make it explicit and let callers depend on it. |
| **Adapter at the boundary** | One side is third-party and its interface cannot change. |

## Example

```pseudo
class S3Store      { function put(key, bytes); function get(key) }
class LocalStore   { function write(path, data);  function read(path)  }

function saveAvatar(store, key, bytes):
    if store is S3Store: store.put(key, bytes)
    else:                store.write(key, bytes)
```

```pseudo
interface BlobStore { function put(key, bytes); function get(key): bytes }
class S3Store    implements BlobStore { ... }
class LocalStore implements BlobStore { function put(key, bytes) { write(key, bytes) } ... }

function saveAvatar(store: BlobStore, key, bytes) { store.put(key, bytes) }
```

## Guardrails

- Do not force a common interface on types with genuinely different semantics (a read-only cache and a
  transactional store are not the same role) — the interface will be padded with methods one side
  refuses (see [Refused Bequest](refused-bequest.md)).
- When one side is a third-party type, adapt it at the boundary rather than renaming through the
  library; keep the adapter thin.
- If the two implementations differ in behaviour, not just in name, the interface must state which
  guarantees it promises; otherwise callers will assume the strongest one.

## Related

- [Refused Bequest](refused-bequest.md) — the failure mode of a forced common base.
- [Middle Man](../couplers/middle-man.md) — adapters that only forward.
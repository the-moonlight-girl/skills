# Incomplete Library Class

Couplers · <https://refactoring.guru/smells/incomplete-library-class>

## What it is

A third-party or built-in type is missing an operation you need, so the same workaround is written at
every call site and the library's gaps become local folklore.

## Symptoms

- The same helper function takes a library type and converts or extends it, used from several modules.
- Conversion code (`toString`, `parse`, retry, pagination) repeated around one library's API.
- Callers know library internals: field offsets, error shapes, undocumented ordering.
- Comments explaining "the library does not support X" in three different files.
- A fork or a patched copy of the dependency growing in the repository.

## Why it hurts

- Every call site must remember the gap and the workaround; one forgets and behaves differently.
- Upgrading the library means revisiting all the workarounds, with no list of where they are.
- The workaround is untested if it lives inline in each caller.

## Fixes

| Move | When it applies |
| --- | --- |
| **Introduce Foreign Method** | One small operation, used in one or two places — a local function on the library type. |
| **Introduce Local Extension** | Several missing operations: a wrapper or adapter type that owns them. |
| **Consolidate the workaround** | The behaviour exists in many places already; gather it first. |
| **Upstream** | The library is yours or accepting patches — the real fix. |

## Example

```pseudo
// scattered in three files
if !uri.hasScheme(url): url = "https://" + url
if !uri.hasScheme(url): url = "https://" + url
if !uri.hasScheme(url): url = "https://" + url
```

```pseudo
// one extension type owns the gap
class Url:
    function parse(raw): return new Url(prependSchemeIfMissing(raw))
    function withQuery(params): ...
```

## Guardrails

- **Wrap to add, not to change.** Do not use a wrapper to alter library semantics (silently swallowing
  its errors, changing its ordering); that turns a known library into an unknown one.
- Keep the extension thin and colocated. A wrapper that re-implements half the library is a fork.
- Foreign methods/extension functions are best kept in one file named after the library, so the gap
  list is discoverable and the upgrade review has a target.
- If the library is abandoned, prefer a maintained alternative over growing the workaround layer.

## Related

- [Middle Man](middle-man.md) — a wrapper that only forwards.
- [Alternative Classes with Different Interfaces](../object-orientation-abusers/alternative-classes-with-different-interfaces.md)
  — when two libraries need the same adaptation.
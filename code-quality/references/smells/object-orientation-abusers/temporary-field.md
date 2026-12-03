# Temporary Field

Object-Orientation Abusers · <https://refactoring.guru/smells/temporary-field>

## What it is

A field that only holds a value during some operation or phase, so the object is complete only at some
moments and every method has to defend against the moments when it is not.

## Symptoms

- A field is set at the start of one method and read by helpers called only from there.
- Methods begin with `if (this.tmp == null) throw` or `return`.
- The constructor leaves fields empty; they are filled later by a separate `init`/`prepare` call.
- The type has implicit phases (draft, prepared, sent) with no type or state machine expressing them.
- Two fields are mutually exclusive: one is meaningful only when the other is set.

## Why it hurts

- The type's invariants depend on call history rather than construction.
- Every method needs defensive checks, which hide real bugs among the noise.
- Tests must reach into private state or reproduce the whole sequence to exercise one branch.
- Concurrency and reuse become unsafe: two operations on one instance interfere.

## Fixes

| Move | When it applies |
| --- | --- |
| **Extract Class** | The temporary fields plus the methods using them form a short-lived collaborator — a calculation, a request context, a builder. |
| **Replace Method with Method Object** | The fields exist only to let a long method share state with its helpers. |
| **Introduce Null Object** | The "absent" case has meaningful behaviour. |
| **Pass the value as a parameter** | The field is only needed by one call chain. |
| **Introduce an explicit state or phase type** | The object legitimately has phases — make them visible and checked. |

## Example

```pseudo
class OrderImporter:
    file, parser, currentRow, errors      // only valid inside run()

    function run(path):
        this.file = open(path)
        this.parser = new Parser(this.file)
        while this.parser.hasNext():
            this.currentRow = this.parser.next()
            this.importRow()
        report(this.errors)

    function importRow():
        if this.currentRow == null: return
        ...
```

```pseudo
class OrderImporter:
    function run(path):
        ImportRun(open(path)).execute()

class ImportRun:                          // lifetime = one import
    parser, currentRow, errors
    function execute() { while ... importRow() }
    function importRow() { ... }
```

## Guardrails

- Lazy caches, memoised fields, and dependency-injection fields set once at construction are not
  temporary fields — they are valid after creation.
- Extracting the class is worthwhile only if the lifetime is coherent: "one import run", "one request".
  Otherwise pass a parameter.
- Do not introduce an enum-only state field that nothing enforces; the state must gate the transitions
  or it is documentation pretending to be code.

## Related

- [Primitive Obsession](../bloaters/primitive-obsession.md) — phases encoded as a loose string/int.
- [Large Class](../bloaters/large-class.md) — temporary fields are often the seeds of one.
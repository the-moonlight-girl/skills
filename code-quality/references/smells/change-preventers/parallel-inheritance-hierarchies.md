# Parallel Inheritance Hierarchies

Change Preventers · <https://refactoring.guru/smells/parallel-inheritance-hierarchies>

## What it is

Two class hierarchies that must grow together: every new subtype in one forces a new subtype in the
other, and the pairs mirror each other by name.

## Symptoms

- Adding `SquareShape` requires adding `SquareRenderer` next to `CircleRenderer`.
- Names pair up mechanically: `XxxView`/`XxxModel`, `XxxCommand`/`XxxHandler`.
- Each class in one hierarchy holds a reference to its counterpart, or a factory maps them one to one.
- The number of classes grows as the product of the two axes.
- One hierarchy exists only to hold behaviour that varies per element of the other.

## Why it hurts

- Two edits per feature, always, and one is easy to forget.
- Class count multiplies for no conceptual gain; navigation costs grow.
- The pairing is implicit — nothing in the type system enforces that the counterparts exist.

## Fixes

| Move | When it applies |
| --- | --- |
| **Move Method / Move Field** | Collapse one hierarchy by moving its members into the other. |
| **Replace Inheritance with Delegation** | One axis becomes a field, so it can vary independently. |
| **Replace the second hierarchy with data** | Its members differ only by configuration. |
| **Strategy registered in a map** | The pairing is a lookup, not a type. |

## Example

```pseudo
class Shape { }         class Renderer { }
class Circle extends Shape      class CircleRenderer extends Renderer
class Square extends Shape      class SquareRenderer extends Renderer
```

```pseudo
class Shape {
    geometry                     // the first axis
    renderer: Renderer           // the second axis, held as a value
}
renderers = { circle: CircleRenderer, square: SquareRenderer }
```

## Guardrails

- This smell is rare; confirm it by asking whether the second hierarchy varies *independently*. If the
  pairs are fixed forever, a lookup table is enough and the hierarchy is [Speculative
  Generality](../dispensables/speculative-generality.md).
- Both axes do exist sometimes (serialisation formats per entity): keep the hierarchies only if each
  can gain a member alone — and then the factory must not assume a total pairing.
- Collapsing the wrong hierarchy loses the axis you will need next; pick the one whose variation is
  data-like.

## Related

- [Refused Bequest](../object-orientation-abusers/refused-bequest.md) — hierarchies kept for reuse
  rather than substitution.
- [Speculative Generality](../dispensables/speculative-generality.md) — the cost of building a second
  hierarchy for a single pair.
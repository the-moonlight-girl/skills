---
name: design-doc
description: Create a design doc for a requested problem using the project's DESIGN_DOC template, with Mermaid diagrams instead of ASCII art, saved under .docs/design. Use when the user invokes /design-doc, asks for a design doc or architecture proposal, or wants a decision documented before implementation.
---

# Design Doc

Write a design doc that lets a reviewer approve or reject a direction without reading the whole
codebase. The document is the deliverable; the conversation is not.

## Usage

- `/design-doc <problema>` — write a design doc for the described problem.
- `/design-doc` with no argument — explain the usage above and stop; do not create a file.

## Before writing

1. **Fix the problem.** Restate what is being decided in one sentence, then list what is already
   true today (stack, constraints, existing code) versus what the document proposes. If the problem
   is too vague to name a decision, ask one or two blocking questions before writing — never invent
   the chosen approach. Prefer `ask_user_question` when a choice changes the architecture.
2. **Read the source of truth.** Read the project template and any existing design doc it extends
   (for example `.docs/engineering/DESIGN_DOC.md`), then only the code and docs the problem touches.
   Use real route names, table names, limits and file paths from the repository; when something is
   undecided, say it is undecided in the document instead of making it up.
3. **Check for duplicates.** Look in `.docs/design/` and `.docs/engineering/` for a document that
   already covers the problem. Extend it or say why a new one is needed.
4. **Pick the alternative.** The document must compare at least the current option, the proposed one
   and one discarded alternative, with real costs — not a straw man.

## Scaffold

Create the file from the project template (or the bundled copy when the project has none), never by
hand:

```bash
bash scripts/new-design-doc.sh "<título da decisão>"
```

The helper resolves the repository root, slugifies the title (`Voices API` → `voices-api`), creates
`.docs/design/` if needed, refuses to overwrite an existing file, and prints the created path. Pass
`--template <arquivo>` only to use a different template. Then fill that file; the result must stay in
`.docs/design/<slug>.md`.

## Document shape

Fill every section of the template, deleting the italic instructions and the examples:

1. **Contexto e Problema** — how the system is today, the three or four concrete pains, and the
   proposal in one sentence.
2. **Objetivos** — verifiable outcomes, plus an explicit **Fora de escopo**.
3. **Arquitetura Proposta** — components and responsibilities, synchronous vs asynchronous
   communication and why, data ownership and consistency, then diagrams.
4. **Alternativas Consideradas e Trade-offs** — benefits and costs per option, and the decision.
5. **Impacto Esperado e Riscos** — organizational, operational, financial and product impact; a risk
   table with mitigation and detection.
6. **Plano de Implementação** — incremental phases, each with a success criterion.
7. **Referências** — issues, ADRs, prototypes and external benchmarks.

Write in the project's language (pt-BR for MIA documents) and keep the template's heading order and
table columns. Set **Status** to `Rascunho`, use today's date, and leave an unknown author or reviewer
as `<a definir>` rather than guessing.

## Diagrams

Every diagram is Mermaid — replace any ASCII drawing from the template or from the conversation:

- `flowchart TB|LR` for components and data flow, `sequenceDiagram` for an ordered exchange between
  parties, `erDiagram` for data models.
- Quote labels that contain spaces, parentheses, `/`, `:`, `|` or `<br/>`:
  `API["POST /v1/messages"]`, `PG[("PostgreSQL 19")]`.
- Keep component names identical to the table and the prose, and keep each diagram small enough to
  read without zooming.
- Never leave a fenced `text` block that draws boxes, arrows or trees. A file tree may stay as
  `text`; a flow may not.

## Verify before reporting

- Open the written file and confirm sections 1–7 are present, complete and free of
  `<instrução>` placeholders and leftover italic guidance.
- Search the file for fences tagged `text` and convert any ASCII flow that remains.
- Check that every Mermaid block has a language tag, balanced fences and no unquoted label with
  special characters.
- Confirm the path is `.docs/design/<slug>.md` and that no other file was created or overwritten.

Report the path, the decision in one line, and the phases in one line each. Do not paste the whole
document back into the chat.

## Failure handling

- Project template missing: use the bundled `references/DESIGN_DOC.template.md`; say which one was
  used.
- Target file already exists: do not overwrite it. Ask whether to extend it or pick another title.
- Problem still ambiguous after reading the code: stop and ask; a design doc with invented constraints
  is worse than none.
- No `.docs/design/` and no write permission: report the exact path that failed; do not fall back to
  `.docs/engineering/` or to a file outside the repository.
---
name: task
description: Create GitHub issues for engineering work from the current conversation or a design doc, add them to the repository's Project v2 board, and put them in Backlog. Use when the user invokes /task new, asks to turn a decision or a design-doc section into one or more tasks, or asks to open engineering tasks on GitHub.
---

# Task

Turn what was decided in a conversation into GitHub issues that another agent can pick up without the
transcript. The issue is the task: its GitHub number is the identity, so titles and bodies carry no
local numbering.

## Usage

- `/task new` — create one or more issues from the current conversation.
- `/task new <escopo>` — same, restricted to the named scope.
- `/task` with no argument — explain the usage above and stop; do not create anything.

## Before writing

1. **Fix the scope.** Re-read the conversation and list the deliverables that are actually agreed. One
   issue per coherent deliverable that can be implemented and verified on its own. A phase split into
   four subsystems is four issues, not one. Do not create an issue for an idea nobody committed to.
2. **Read the source of truth.** If the conversation points at a design doc (for example
   `.docs/engineering/DESIGN_DOC.md`), read the cited sections before writing. Never invent contracts,
   route names, table names or limits: use what the document says, and when something is undecided,
   say it is undecided in **Notas técnicas** instead of making it up.
3. **Resolve the repository.** `gh repo view --json nameWithOwner,owner`.
4. **Resolve the project board.** Prefer an explicit argument (`TASK_PROJECT_NUMBER=<n>`), then
   `.github/project.json` in the repository root (`{"number": 2, "owner": "the-moonlight-girl"}`,
   `owner` optional), then a single open project owned by the repository owner. If more than one
   project exists and none is configured, list them with `gh project list --owner <owner>` and ask
   which one; never guess.
5. **Order by dependency.** Create blockers first so later bodies can cite the real `#number` of the
   issue they depend on.

## Issue shape

- **Title** — short and specific, in the project's language, no number and no "Tarefa" prefix:
  `Voice design: identidade das vozes e arquivos de clonagem`.
- **Body** — the sections of [references/TASK.template.md](references/TASK.template.md), without the
  `h1` and without the `NNNN` placeholder:
  - `## Contexto` — where it comes from (phase and section of the design doc), the problem, what
    already exists today, dependencies by issue number, and what is explicitly out of scope.
  - `## Todo` — executable checklist items: files, routes, migrations, tests, docs.
  - `## Critério de aceite` — verifiable outcomes: observable behaviour, commands that must pass,
    migration up/down. If it cannot be checked, rewrite it.
  - `## Notas técnicas` — optional; contracts, schema, decisions, risks, open product questions.
    Delete the section when empty.
- **No local task number** anywhere in the title or body. A task file copied from an old folder keeps
  its content, drops its `# Tarefa NNNN —` heading, and its references to sibling tasks become issue
  references (`#12`) once those exist.
- **Status** — new issues go to `Backlog`. Do not mark `Ready` unless the user says the scope is
  closed and unblocked.
- **Labels** — only labels that exist in the repository. Do not invent labels and do not add one by
  default.

## Create

Write the body to a temporary file (never build it with shell quoting), then run the helper:

```bash
body=$(mktemp)
# write the Markdown body into "$body"
bash scripts/new-task.sh "<title>" "$body"
```

The helper creates the issue, adds it to the configured board and sets the status to `Backlog`,
printing the issue URL. It reads `TASK_PROJECT_NUMBER` and `.github/project.json` the same way this
skill does; `new-task.sh <title> <body-file> <project-number>` overrides the project.

Report back one line per issue with its `#number`, title and status. Verify the result with
`gh issue view <number> --json number,title,url,projectItems` for at least the first issue, and check
that the board lists all created items.

## Failure handling

- Missing `project` scope: `gh auth refresh -s project` is interactive. Ask the user to run it and stop
  instead of creating issues outside the board.
- No project configured and more than one candidate: ask, do not pick.
- `gh issue create` fails because of auth or network: report the exact error; do not retry in a loop
  and do not fall back to local task files.
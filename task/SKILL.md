---
name: task
description: Create GitHub issues on the repository's Project v2 board from the current conversation, or execute one issue end to end — tests first, own worktree and branch, pull request, card moved to In review. Use when the user invokes /task new, asks to turn a decision into engineering tasks, or invokes /task <number> to implement an existing task.
---

# Task

Two modes over one board:

- **Create** — turn what a conversation decided into issues on the Project v2 board.
- **Execute** — take one issue from the board and implement it: tests first, worktree and branch of
  its own, green checks, pull request, card in **In review**.

The issue is the task: its GitHub number is the identity. Nothing is copied into local task files.

## Usage

- `/task new` — create one or more issues from the current conversation.
- `/task new <escopo>` — same, restricted to the named scope.
- `/task <número>` — execute that issue (`/task 21`, `/task #21`, `/task execute 21`).
- `/task` with no argument — print the usage above and stop; do not act.

## Shared setup

- **Repository** — `gh repo view --json nameWithOwner,owner`.
- **Board** — `TASK_PROJECT_NUMBER=<n>` first, then `.github/project.json` in the repository root
  (`{"number": 2, "owner": "the-moonlight-girl"}`, `owner` optional), then the single open project
  owned by the repository owner. With more than one candidate, list with
  `gh project list --owner <owner>` and ask; never guess.
- **Statuses** — `Backlog`, `Ready`, `In progress`, `In review`, `Done`. New issues land in
  `Backlog`; only the execution flow moves a card forward.

## Create mode

1. **Fix the scope.** Re-read the conversation and list the deliverables actually agreed. One issue
   per coherent deliverable that can be implemented and verified on its own. A phase split into four
   subsystems is four issues, not one. Do not create an issue for an idea nobody committed to.
2. **Read the source of truth.** If the conversation points at a design doc (for example
   `.docs/engineering/DESIGN_DOC.md`), read the cited sections before writing. Never invent contracts,
   route names, table names or limits: use what the document says, and when something is undecided,
   say it is undecided in **Notas técnicas** instead of making it up.
3. **Order by dependency.** Create blockers first so later bodies can cite the real `#number` of the
   issue they depend on.
4. **Write the issue.**
   - **Title** — short and specific, in the project's language, no number and no "Tarefa" prefix:
     `Voice design: identidade das vozes e arquivos de clonagem`.
   - **Body** — the sections of [references/TASK.template.md](references/TASK.template.md), without the
     `h1` and without the `NNNN` placeholder:
     - `## Contexto` — where it comes from (phase and section of the design doc), the problem, what
       already exists today, dependencies by issue number, and what is explicitly out of scope.
     - `## Todo` — executable checklist items: files, routes, migrations, tests, docs.
     - `## Critério de aceite` — verifiable outcomes: observable behaviour, commands that must pass,
       migration up/down. If it cannot be checked, rewrite it.
     - `## Notas técnicas` — optional; contracts, schema, decisions, risks, open questions. Delete
       the section when empty.
   - **No local task number** anywhere. Sibling references become issue references (`#15`).
   - **Labels** — only labels that exist in the repository; none by default.
5. **Create** — write the body to a temporary file (never build it with shell quoting), then:
   ```bash
   body=$(mktemp)
   # write the Markdown body into "$body"
   bash scripts/new-task.sh "<title>" "$body"
   ```
   The helper creates the issue, adds it to the board and sets `Backlog`, printing the URL.
6. **Report** one line per issue with `#number`, title and status; confirm with
   `gh issue view <number> --json number,title,url,projectItems`.

## Execute mode

Read [references/EXECUTE.md](references/EXECUTE.md) before the first edit: it holds the full loop, the
backend checks and the pull-request body.

1. **Load the issue.** `gh issue view <n> --json number,title,body,url,state,projectItems`. A closed
   issue, or one whose branch/PR already exists, means stop and report. Without **Critério de aceite**,
   ask for the contract instead of inventing one; a **Notas técnicas** question left open gets the same
   treatment.
2. **Read the contract.** Issue body, the design-doc section it cites, and the code it touches. The
   `## Contexto` scope is the boundary: anything outside it is out of scope, however tempting.
3. **Isolate the work.** From a clean, up-to-date `main` in the main checkout:
   ```bash
   bash scripts/start-task.sh <n> "<slug>"
   ```
   It asserts clean tracked files and a free branch name, fetches `origin`, creates the worktree
   `../mia-task-<n>` on `feat/<n>-<slug>` from `origin/main`, and moves the card to **In progress**.
   From here, every edit and every command runs inside that worktree.
4. **RED — the test defines the contract.** Write the test first and run it. The failure must prove the
   missing behaviour: an assertion failure, or a compile error when the test introduces a new symbol
   (then add the minimal stub until the test compiles and fails on the assertion). Never claim a RED
   that is only a typo or a bad import.
5. **GREEN — the smallest code that passes.** No extra features, no speculative abstraction, no
   widened scope. Tests are the spec now: **never edit a test to make the code pass**. If a test turns
   out to contradict the issue or the design doc, stop and say which one is wrong.
6. **Refactor under the gate.** `make complexity` must pass — gocognit below 15, gocyclo below 10.
   Extract helpers or rename; do not add `//nolint` and do not raise the thresholds. Tests stay green
   after every step.
7. **Verify.** All of `make test`, `make lint`, `make complexity`, `go test -race ./...` and
   `go build ./...` inside `backend/`. Start Postgres with `make compose-up` when the task touches
   store, migrations or queue integration, and shut down only what this session started
   (`make compose-down` when it was not already running).
8. **Ship.** Commit with a Conventional Commits message, push the branch and open the PR against
   `main` with `Closes #<n>` and the body of EXECUTE.md §5. Then move the card:
   ```bash
   bash scripts/task-status.sh <n> "In review"
   ```
9. **Report** the branch, the PR URL, the checks with their real results, the commit shas and anything
   left undone.

Rules that do not bend:

- Work only inside the task worktree; never the main checkout.
- Never merge, never push to `main`, never move the card to `Done`. Merging happens only when the user
  asks for it, and that request also closes the issue and sets `Done`.
- Never print or commit secrets. `.env` stays local and gitignored.
- Do not edit `.docs/` task material as a side effect, and do not touch unrelated changes in the tree.
- No background process is left running when the pass ends.

## Failure handling

- Missing `project` scope: `gh auth refresh -s project` is interactive. Ask the user to run it and
  stop instead of working outside the board.
- No project configured and more than one candidate: ask, do not pick.
- `gh issue create`, `gh pr create` or `gh project item-edit` fails on auth or network: report the
  exact error; do not retry in a loop and do not fall back to local files.
- A dirty main checkout at execute time: report the modified files and stop; do not stash or commit
  someone else's work.
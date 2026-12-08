# Executing a task

The issue is the contract. This file is the loop the create mode's issue feeds into: one issue, one
worktree, one branch, one pull request, one card moved from **In progress** to **In review**.

## 1. Read before writing

In order, and stop at the first contradiction:

1. `gh issue view <n> --json number,title,body,url,state,projectItems,comments` — the body's
   **Contexto**, **Todo** and **Critério de aceite**. Comments can hold decisions made after the issue
   was opened; read them before treating the body as final.
2. The design-doc section the **Contexto** cites (`.docs/engineering/DESIGN_DOC.md`, §x.y). The doc
   wins over a stale todo item; when the two disagree, say so on the PR and follow the doc.
3. The code the task touches: the package, its tests, its store interface, the router entry, the
   migration folder. Contracts come from this reading, not from memory.
4. The `**Depende de:**` line, to fix the base. `main` when every dependency is closed or **Done**; the
   dependency's head branch when exactly one of them still has an open PR. With two open dependency
   PRs, stop and report the ordering question instead of inventing a chain.

Then state the plan in one short paragraph: the public surface (route, function, struct, table), the
tests that prove it, the base branch, and the files expected to change. If that paragraph needs a
product decision the issue does not make, ask before coding.

## 2. Backend loop (Go)

Run everything from `backend/` inside the worktree.

### RED

- Put the test in the package that owns the behaviour, following the neighbours' style
  (`package foo_test` for public surface, fakes over mocks, `httptest` for handlers).
- One test per acceptance criterion, named for the behaviour, not for the implementation step.
- Run it narrow first: `go test ./internal/<pkg>/... -run 'TestName'`.
- A compile error is a legitimate RED only while the symbol does not exist yet: add the minimal
  declaration, rerun, and get an assertion failure. RED ends as a failing assertion, not as
  `undefined: X`.
- Paste the failing output in the final report; it is the evidence the test was watched failing.

### GREEN

- Write the least code that makes the assertion pass. No flag nobody asked for, no interface with one
  implementation, no handler nobody routes to.
- Rerun the same narrow test, then the package: `go test ./internal/<pkg>/...`.
- **Never edit the test to make it pass.** If the test contradicts the issue, the design doc or an
  existing contract, stop and name the conflict; a wrong test is fixed in a separate, explained step,
  never silently.

### Refactor

- `make complexity` — gocognit below 15, gocyclo below 10, `_test.go` excluded.
- Fix a hit by extracting a named helper or collapsing a branch; never with `//nolint` and never by
  editing `.golangci.complexity.yml`.
- `make fmt` before the final run so gofumpt/goimports do not surface later as lint noise.
- Rerun the package tests after each extraction; refactoring must not move behaviour.

## 3. Other stacks

Issues outside `backend/` (the iOS app in `ios/`, docs, protótipo) follow the same shell — issue,
worktree, branch, PR, card — but not the Go commands:

- The **Critério de aceite** names the check. Use exactly that, plus whatever the repository already
  wires (`swift test`, `xtool build`, `make`, a script under `scripts/`). Do not invent a test harness.
- A task that touches the app also runs the **device validation** in
  [DEVICE-VALIDATION.md](DEVICE-VALIDATION.md): install the IPA on the virtual iPhone, reach every state
  the criterion names by tapping and swiping, and attach a screenshot of each to the PR. A build and a
  green `swift test` are not a render; the visual and interaction contract only exists on the screen.
- A behaviour the device cannot exercise (audio output, camera, library, share sheet, real frame time
  on the guest) is declared **not verified** with the reason and the physical-iPhone steps — never
  implied to work.
- The design doc cited in **Contexto** is the contract for visuals and interaction, as the API spec is
  for endpoints.

## 4. Verification gate

Run from `backend/` for a backend task, in this order, and keep the real output:

| command | what it proves |
| --- | --- |
| `make test` | unit and integration tests pass |
| `make lint` | golangci-lint plus the OpenAPI contract tests |
| `make complexity` | cognitive below 15, cyclomatic below 10 |
| `go test -race ./...` | no data race in the suite |
| `go build ./...` | the binaries still build |

- `make test` skips database-backed tests when `DATABASE_URL` is unset. If the task touches store,
  migrations, queue or SSE, bring Postgres up first with `make compose-up`, export
  `DATABASE_URL=postgres://mia:mia@localhost:5432/mia?sslmode=disable`, and only then run the gate.
- Do not leave the database or any server running if this session started it: `make compose-down`,
  and no stray `go run`/tunnel process at the end.
- A red gate is not shipped. Fix it, or stop and report the failing command with its output instead
  of opening a PR.

## 5. Commit, push, pull request

- Commit in logical steps while working (`test:` then `feat:`/`fix:` is fine), Conventional Commits,
  no `Co-authored-by` trailers and no secrets.
- Push once the gate is green: `git push -u origin feat/<n>-<slug>`.
- Open the PR against `main`:

```bash
body=$(mktemp)
cat >"$body" <<'EOF'
## Contexto

<o que a issue pedia e o problema por trás — duas ou três linhas>

## Mudanças

- <mudança de contrato, rota, tabela, componente>
- <teste que prova o comportamento>

## Verificação

- `make test` — <resultado>
- `make lint` — <resultado>
- `make complexity` — <resultado>
- `go test -race ./...` — <resultado>
- `xtool dev build --ipa` — <resultado>                    (app tasks)
- telas no vphone — <n> prints em validation/<issue>/, <quais estados>   (app tasks)

Closes #<n>
EOF

gh pr create --base "$base" --title "<type>(<scope>): <resumo>" --body-file "$body"
```

The title follows the repository's commit style (`feat(api): …`, `fix(voices): …`). Do not add the
issue title verbatim when the change is narrower than it.

### Stacked PR

When the base is a dependency's branch, the PR is stacked and the body says so, right before the
`Closes` trailer:

```text
Base: #<dep> (`feat/<dep>-<slug>`). Retarget to main when #<dep> merges.
Closes #<n>
```

- The worktree was cut from `origin/<dep-branch>`, so the gate already runs on the dependency's code.
- One unmerged dependency per stack; with two open dependency PRs, stop and ask which order to follow.
- After the dependency merges, retarget: `gh pr edit <pr> --base main`. With merge commits the diff
  stays limited to this task's changes; after a squash merge, rebase onto `main` first.
- The PRs merge in stack order — dependency first.

## 6. Close the loop

- Move the card only after the PR exists: `bash scripts/task-status.sh <n> "In review"`.
- Report: issue and PR numbers, branch, commit shas, the gate results, the RED evidence, and anything
  left undone or out of scope.
- Leave the worktree in place so the review can be addressed there; remove it (`git worktree remove`)
  only when the user asks. Merge, deletion of the branch, closing the issue and setting `Done` belong
  to the explicit merge request, never to this flow.

## 7. When to stop

Stop and ask, rather than improvising:

- the acceptance criteria are missing, contradictory, or need a product decision;
- the issue is closed or already has a branch or open PR;
- two dependencies have open PRs at the same time, so the stack order is a decision;
- the design doc and the issue disagree on a contract;
- a test must change to proceed (and it is not obviously a typo);
- the gate needs a decision outside the task — a new dependency, a migration that rewrites data, a
  threshold change;
- the main checkout is dirty or diverged in a way a worktree cannot sidestep.
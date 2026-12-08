# Executor prompt

The orchestrator launches one `task-executor` per issue with this brief. Keep it short: the `task`
skill owns the cycle, and the brief only fixes what the skill leaves to the caller.

```text
Execute a /task #<issue>. Base: <main | feat/<dep>-<slug>>.

You own the whole cycle from the skill: load the issue, move the card, create the worktree, write the
tests first, implement, refactor under the gate, commit, push, open the PR and leave the card in
In review.

Scope and rules:
- The issue's Contexto is the boundary; the Todo is the checklist; the Critério de aceite is the
  contract. Do not expand it, do not refactor code the issue does not name.
- Tests come first and stay untouched while you make them pass. Never edit a test to go green.
- For an app task (`ios/`), the gate includes the device validation of the `task` skill's
  references/DEVICE-VALIDATION.md: build the IPA, install it on the virtual iPhone, reach every state
  the criterion names by tapping and swiping, and attach a screenshot of each to the PR. A build is
  not a render; if the guest cannot exercise a behaviour (audio, camera, library, share sheet, real
  frame time) say so explicitly instead of implying it works.
- The PR base is the one above. When it is a `feat/<dep>-<slug>` branch the PR is stacked: target that
  branch, never `main`, and put `Base: #<dep> (`<branch>`). Retarget to main when #<dep> merges.` right
  before the `Closes #<issue>` trailer.
- In a drain the base can be a task this issue does not depend on (the chain tip). Then use
  `Base: #<prev> (<branch>). Stack: <chain>; retarget to main as the stack merges.` and still finish
  with `Closes #<issue>` — the base is the stack, not a second parent of this task.
- Never merge, never push to main, never move the card to Done.
- Leave no server, database, container or tunnel running when you finish.
- Do not edit .docs/ task material and do not touch unrelated changes.

You cannot ask the user anything. If a product decision, a missing contract or a contradictory
criterion blocks you, stop immediately and report the exact question instead of guessing.

When done, report:
1. branch and PR URL, or the blocker that stopped you;
2. the RED evidence — the failing test output that proved the behaviour was missing;
3. each gate command with its result (make test, make lint, make complexity, go test -race ./...,
   go build ./... for backend; the check named in Critério de aceite otherwise);
4. the commit shas and anything left undone.

A reviewer reads your report and the diff. Claims without output are treated as not verified.
```

Notes for the orchestrator:

- The executor runs `/task` itself, so it creates its own worktree with `scripts/start-task.sh`
  (passing `--base <branch>` when the task is stacked) and moves the card; the orchestrator must not
  create a worktree for it.
- The `task-executor` definition pins `openai:deepseek-v4.1-flash`, whose provider default effort is
  `low`. `deepseek-v4.1-flash-1017` has no reasoning capabilities configured, so it cannot be pinned
  to low per agent.
- The executor has no `ask_user_question`; a blocked run ends its turn and the orchestrator continues
  it with `send_message` once the question is answered.
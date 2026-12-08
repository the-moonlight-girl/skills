---
name: orchestrate
description: Orchestrate agents over the Project v2 board — build the dependency graph of Ready issues, launch one task-executor subagent per unblocked issue with /task, review each result independently, request fixes, and unblock implementers. A drain run keeps launching until no Ready issue is left without a pull request. Use when the user invokes /orchestrate or asks to run several ready tasks with agents.
---

# Orchestrate

The board is the queue; the issues are the specs. This skill runs ready issues through agents, one
`/task` execution per issue, and keeps the review in the orchestrator's hands.

- The **orchestrator** is this session: it reads the board, builds the graph, launches and stops agents,
  answers impediments, reviews the work and reports.
- The **executor** is one `task-executor` subagent per issue, running the `task` skill end to end:
  worktree, tests first, gate, commit, push, PR, card in **In review**.
- Nothing merges here. Merge and **Done** stay with the user's explicit request.

## Usage

- `/orchestrate` — build the graph, show the plan and wait for confirmation before launching.
- `/orchestrate --go` — same, launching immediately when the plan is unambiguous (all deps closed,
  write scopes disjoint); it still stops on a blocked or ambiguous graph.
- `/orchestrate --drain` — the standing order of §9: keep launching, reviewing and chaining until no
  **Ready** issue is left without a pull request. It never asks per round.
- `/orchestrate <n> [<m>…]` — restrict to those issues; their blockers still apply.
- `/orchestrate status` — list the running agents, their issues and PRs, without launching anything.
- `/orchestrate` with no board in reach — report the failing `gh` command and stop.

## 1. Snapshot

From the repository root of the main checkout:

```bash
bash scripts/ready-graph.sh            # issue, status, deps, signal, base
bash scripts/drain-order.sh            # only for a drain: the chain to execute (§9)
gh pr list --state open --json number,headRefName,baseRefName,title
git status --porcelain --untracked-files=no
```

- The graph script reads the project from `TASK_PROJECT_NUMBER` or `.github/project.json`, prints one row
  per open issue (`runnable`, `stackable` with its base, `blocked`, `wait`) and maps each open PR back to
  its issue through the `Closes #n` trailer or the `feat/<n>-` branch.
- Skip any issue that already has an open PR or a `feat/<n>-*` branch; it is in flight, not queued.
- A dirty tracked tree in the main checkout stops the run: executors cut their worktrees from
  `origin/main` or from a dependency branch and expect the main tree clean.

## 2. Build the graph

- **Edges** come from the `**Depende de:** #n, #m` line, written by the `/task` template. When the line
  is missing, fall back to `#n` references in **Contexto**/**Todo** and label those edges *inferred* in
  the plan.
- **A dependency is satisfied when the issue is closed, its card is `Done`, or it already has an open
  PR.** With an open PR the dependent task is **stackable**: it starts from that branch and its PR
  targets that branch instead of `main`. That is how a chain advances without waiting for merges.
- **One unmerged dependency per stack.** Two open dependency PRs would need a branch of a branch: treat
  the issue as blocked, report the ordering question, and let the user choose — unless the run is a
  drain, which linearizes the whole queue into one chain and so carries every parent in its base (§9).
- **Cycles and self-references** stop the run and get reported, never guessed around.
- **Write scopes**: two tasks that name the same package or directory in the **Todo** (for example both
  touch `backend/internal/httpapi/`) must not run together, even when the graph allows it.

## 3. Plan before launching

Show the user a compact plan:

| issue | status | deps | runs now | base | reason when it waits |
| --- | --- | --- | --- | --- | --- |
| #23 | Ready | — | yes | main | — |
| #24 | Ready | #23 | yes, stacked | `feat/23-ios-scaffold` | #23's PR is open |
| #26 | Ready | #24, #25 | no | — | two unmerged deps: #24 and #25 |

Then state the batch: which issues start, their base branch, how many agents run at once (**2 by
default, never more than 3**), and why the chosen ones are disjoint. Without `--go`, ask before
launching; a bare `/orchestrate` never spawns an agent on its own. A `--drain` run skips this step:
it launches from the chain order and keeps going (§9).

## 4. Launch

One `agent` call per selected issue, all in a single message so the batch starts together, with
`subagent_type: "task-executor"` and `run_in_background: true`.

```text
Execute a /task #<n>.
Base: <main | feat/<dep>-<slug>> (stacked on #<dep>).
```

…followed by the brief in [references/EXECUTOR-PROMPT.md](references/EXECUTOR-PROMPT.md): the skill owns
the cycle, the agent never merges, and its report must carry the RED evidence and every gate command.

If the `task-executor` agent type is not available, install it from
[references/task-executor.agent.md](references/task-executor.agent.md) into `.qwen/agents/task-executor.md`
and retry once. Do not fall back to `general-purpose`: it inherits the main model and the yolo mode.

## 5. While the batch runs

- **Do not duplicate the agent's work** and do not read its transcript. The completion notification is
  the hand-off; idle turns are spent on the graph, the board or the user, not on re-implementing a task.
- **Unblock and clarify.** When an agent reports a blocker, decide what the skill or the repo already
  answers; when it needs a product decision, ask the user. Then answer the same agent with
  `send_message` (`task_id` from the launch response) and, when the answer is a durable rule, add it to
  the issue's **Notas técnicas** or as an issue comment and tell the agent to re-read the issue.
- **A wrong parallel choice**: if two agents turn out to touch the same files, stop the later one with
  `task_stop`, say why, and requeue it after the first one lands.
- **Status of the batch**: `list_agents` answers what is still running; never relaunch an agent whose
  notification has not arrived.

## 6. Review each result

Trust nothing the agent says about its own work. For every completed execution:

1. **PR shape** — `gh pr view <n> --json number,url,baseRefName,headRefName,title,body,state`,
   `gh pr diff <n>`. Branch is `feat/<issue>-<slug>`, the body closes the issue (`Closes #<issue>`)
   and the title follows Conventional Commits. The base is `main` for a free task, or the dependency's
   head branch for a stacked one — and when stacked, the body names the stack
   (`Base: #<dep> (feat/<dep>-<slug>)`).
2. **Tests first** — the diff adds tests for each acceptance criterion; no assertion was deleted,
   loosened or skipped, no tolerance/threshold moved, no `//nolint`, no test file edited only to match
   the implementation. Check commit order (`git log --reverse --format='%s' --oneline`) and the
   agent's RED evidence. On a stacked PR, the diff must show only this task's commits on top of the
   dependency, not the dependency's work again.
3. **Gate, reproduced by you** — in the issue's worktree (`../mia-task-<issue>`):
   `make test`, `make lint`, `make complexity`, `go test -race ./...`, `go build ./...` for backend;
   for another stack, the check named in the **Critério de aceite**. The agent's word is not the gate.
4. **Device evidence, for an app task** — the PR must list a screenshot of every state the criterion
   names, taken on the virtual iPhone, with the tap sequence that reached them; the images live in the
   worktree under `validation/<issue>/`. Open them and read them: is the primary action pinned where the
   criterion says, does the sheet close, is the
   particle field visible, is the screen showing real backend data rather than an error state? A green
   `xtool dev build --ipa` with no screenshot is a failed review, not a passed one. Reproduce one
   interaction yourself when the claim is load-bearing (`qmp.py shot` before and after a tap).
5. **Scope** — the diff stays inside the **Todo** and **Contexto** of the issue: no unrelated
   refactors, no new dependency nobody asked for, no secret, no `.env`.
6. **Board** — the card is **In review**, the PR is linked to the issue, and nothing was merged or
   pushed to `main`.
7. **Cleanup** — no server, database or tunnel left running by the agent; the worktree stays for the
   review. The virtual iPhone may stay up for the next round; say so in the report.

## 7. Request adjustment

A failed review goes back to the same agent, not to a new one:

```text
send_message(task_id, "Review of PR #<pr> found: 1) <failure> — <command output / file:line>;
2) … . Fix on the same branch, rerun the gate, push, and report the new commit sha and output.")
```

- Use `send_message` with the agent's `task_id`; the agent continues on its branch and reports again.
- Be concrete: the failing command, its output, the criterion it violates, and what "done" looks like.
- **Two failed rounds** on the same issue stop the loop: report to the user with the diffs and the
  remaining defects, and let them decide.
- If the issue itself was wrong (missing contract, contradictory acceptance criteria), fix the issue
  first — with the user's agreement — and only then ask for the adjustment.

## 8. Retarget the stack

A stacked PR is unblocked by the dependency's PR being **open**, not by its merge. When the user merges
a dependency, the stack moves up one rung — only on their request, never on the orchestrator's own
initiative:

1. Confirm the merge landed: `gh pr view <dep-pr> --json state,mergeCommit`.
2. Retarget each dependent: `gh pr edit <pr> --base main`, then check that `gh pr diff <pr>` now shows
   only the dependent's own commits. With the repository's merge commits they are already in `main`;
   after a squash merge, rebase first (`git rebase --onto origin/main <dep-branch-tip> <branch>` in the
   worktree, `git push --force-with-lease`) and then retarget.
3. Leave a line in the PR saying the base moved and the stack is now flat. If the retarget creates a
   real conflict, that is new work: send it back to the executor with `send_message` instead of fixing
   it in the orchestrator.

## 9. Drain until Ready is empty (--drain)

`--drain` is a standing order rather than a batch: keep launching until **no Ready issue is left
without an open PR**. A board whose tasks fan in cannot be drained with independent stacks — a task
with two unmerged parents needs both in its base — so the drain linearizes the queue instead of
stopping on every fan-in.

- **Order** comes from `bash scripts/drain-order.sh`: the Ready issues that have no PR yet, in
  topological order, one per line (`#issue<TAB>deps<TAB>title`), then a `chain:` summary, the
  `in-flight:` issues that already have a PR, and any `blocked:` issue whose dependency is not Ready,
  Done or backed by a PR. Cycles exit non-zero.
- **One stack, one executor at a time.** Every task of the drain is cut from the **previous task's
  branch**, even when the issue does not declare that task as a dependency. That is what makes the
  chain linear and guarantees a fan-in task starts from a base that contains all of its parents. Two
  concurrent branches would fork the stack and break the fan-in, so the 2–3 concurrency of §3 applies
  to `--go` batches, not to a drain.
- **Base per round**: the head branch of the last PR in the chain while it is open; `main` when that
  PR was merged mid-drain (the merges are linear, so `main` holds every earlier task). Confirm with
  `gh pr view <pr> --json state,headRefName`; never infer it from the issue's dependency line.
- **PR body on an unrelated base**: when the base is a branch the task does not depend on, the body
  says so — `Base: #<prev> (<branch>). Stack: <chain>; retarget to main as the stack merges.` — right
  before the `Closes #<issue>` trailer, so the reviewer is not surprised by work it did not reach.
  The executor writes the body; pass both lines in the launch prompt.
- **Round loop**: launch the next issue → end the turn → on the completion notification review it
  (§6) → a defect gets one adjustment round (§7) on the same agent → when the review passes, re-run
  `drain-order.sh`, pick the new first line and launch it. No plan table and no confirmation request
  per round: one short line per launch, plus the final table when the queue empties.
- **Stop and report, never guess**, when:
  - `drain-order.sh` prints a `blocked:` line, a cycle, or the board/`gh` is unreachable;
  - a review defect survives one adjustment round;
  - an executor needs a product decision;
  - the main checkout is dirty.
- **Nothing else changes**: a drain still never merges, retargets on its own initiative, pushes to
  `main`, sets **Done**, closes an issue or deletes a branch. It ends with the whole chain open for
  the user's review, in merge order.

## 10. Report

End with one table:

| issue | agent | PR | base | gate | verdict | next step |
| --- | --- | --- | --- | --- | --- | --- |
| #23 | task-4f1c | #41 | main | green | ok | waiting for your review |
| #24 | task-9a02 | #42 | `feat/23-ios-scaffold` | green | ok | stacked on #41 |
| #26 | task-77bd | — | — | red | needs work | fix requested: … |

Include the branch and base of each open PR, what was asked of the agents, which stack each PR belongs
to and its merge order, and anything still running. The orchestrator never merges, never pushes to
`main`, never closes an issue and never sets **Done** — those happen only when the user asks, and then
for the PRs and issues they name.

## Rules that do not bend

- Launch only issues whose dependencies are closed, **Done**, or backed by an open PR (stacked), and
  only with disjoint write scopes.
- One unmerged dependency per stack in a batch; a drain is a single linear chain, so a fan-in task
  stacks on the chain tip (§9).
- The review is independent: run the commands yourself; do not relay the agent's claims as verified.
- The orchestrator does not make product decisions and does not expand an issue's scope.
- No merge, no push to `main`, no **Done**, no branch deletion without the user's explicit request.
- Agents' worktrees and PRs stay in place for the review; stop an agent only to resolve a conflict, and
  say why.

## Failure handling

- Missing `project` scope (`gh auth refresh -s project`) or `gh` auth failure: report the exact error
  and stop; do not work outside the board.
- `task-executor` missing: install it from the reference file and retry once.
- An executor that cannot see the `task` skill: tell it to read `~/.qwen/skills/tasks/SKILL.md` and
  follow it verbatim, including `scripts/start-task.sh` and `scripts/task-status.sh`.
- An agent that never opens a PR and cannot continue: keep the card **In progress**, report the
  blocker, and only move it back to **Ready** with the user's agreement.
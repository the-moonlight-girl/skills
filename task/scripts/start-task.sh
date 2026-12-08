#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: start-task.sh <issue-number> <slug> [project-number] [--base <branch>]" >&2
  echo "example: start-task.sh 21 voices-sample-audio-url" >&2
  echo "example: start-task.sh 24 sessao-keychain 2 --base feat/23-ios-scaffold" >&2
  exit 2
}

[[ $# -ge 2 ]] || usage

issue=$1
slug=$2
shift 2

project=${TASK_PROJECT_NUMBER:-}
base=main

while [[ $# -gt 0 ]]; do
  case $1 in
    --base)
      [[ $# -ge 2 ]] || usage
      base=$2
      shift 2
      ;;
    --project)
      [[ $# -ge 2 ]] || usage
      project=$2
      shift 2
      ;;
    [0-9]*)
      project=$1
      shift
      ;;
    *)
      usage
      ;;
  esac
done

[[ $issue =~ ^[0-9]+$ ]] || { echo "issue number expected, got: $issue" >&2; exit 2; }
[[ $slug =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "slug must be kebab-case, got: $slug" >&2; exit 2; }

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
branch="feat/${issue}-${slug}"

repo_root=$(git rev-parse --show-toplevel)
worktree="$(dirname -- "$repo_root")/mia-task-${issue}"
cd "$repo_root"

if [[ -n $(git status --porcelain --untracked-files=no) ]]; then
  echo "main checkout has uncommitted changes; commit or stash them first:" >&2
  git status --short --untracked-files=no >&2
  exit 1
fi

git fetch origin --prune --quiet

if ! git rev-parse --verify --quiet "refs/remotes/origin/$base" >/dev/null; then
  echo "base branch origin/$base does not exist; push it before stacking a task on it" >&2
  exit 1
fi

if git rev-parse --verify --quiet "refs/heads/$branch" >/dev/null; then
  echo "branch $branch already exists locally" >&2
  exit 1
fi

if git ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; then
  echo "branch $branch already exists on origin" >&2
  exit 1
fi

if [[ -e $worktree ]]; then
  echo "worktree path $worktree already exists" >&2
  exit 1
fi

git worktree add --quiet "$worktree" -b "$branch" "origin/$base"

if ! bash "$script_dir/task-status.sh" "$issue" "In progress" ${project:+"$project"}; then
  echo "worktree created at $worktree, but moving the card failed" >&2
  exit 1
fi

echo "worktree: $worktree"
echo "branch:   $branch"
echo "base:     $base"
echo "next:     cd $worktree"
#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: task-status.sh <issue-number> <status> [project-number]" >&2
  echo "status: Backlog | Ready | In progress | In review | Done" >&2
  exit 2
}

[[ $# -ge 2 ]] || usage

issue=$1
status=$2
project=${3:-${TASK_PROJECT_NUMBER:-}}

[[ $issue =~ ^[0-9]+$ ]] || { echo "issue number expected, got: $issue" >&2; exit 2; }

repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
owner=${repo%%/*}

if [[ -z $project && -f .github/project.json ]]; then
  project=$(jq -r '.number // empty' .github/project.json)
  config_owner=$(jq -r '.owner // empty' .github/project.json)
  [[ -n $config_owner ]] && owner=$config_owner
fi

if [[ -z $project ]]; then
  echo "no project configured: pass a number, set TASK_PROJECT_NUMBER, or create .github/project.json" >&2
  exit 1
fi

fields=$(gh project field-list "$project" --owner "$owner" --format json)
status_field=$(jq -r '.fields[] | select(.name == "Status") | .id' <<<"$fields")
option=$(jq -r --arg name "$status" \
  '.fields[] | select(.name == "Status") | .options[] | select(.name == $name) | .id' <<<"$fields")

if [[ -z $status_field || -z $option ]]; then
  echo "status \"$status\" not found on project $project" >&2
  echo "available: $(jq -r '.fields[] | select(.name == "Status") | [.options[].name] | join(", ")' <<<"$fields")" >&2
  exit 1
fi

project_id=$(gh project view "$project" --owner "$owner" --format json --jq .id)

item=$(gh project item-list "$project" --owner "$owner" --format json --limit 200 \
  | jq -r --argjson n "$issue" '.items[] | select(.content.number == $n) | .id' | head -n1)

if [[ -z $item ]]; then
  url=$(gh issue view "$issue" --repo "$repo" --json url --jq .url)
  item=$(gh project item-add "$project" --owner "$owner" --url "$url" --format json --jq .id)
fi

gh project item-edit \
  --project-id "$project_id" \
  --id "$item" \
  --field-id "$status_field" \
  --single-select-option-id "$option" >/dev/null

echo "#$issue -> $status"
#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: new-task.sh <title> <body-file> [project-number]" >&2
  exit 2
}

[[ $# -ge 2 ]] || usage

title=$1
body_file=$2
project=${3:-${TASK_PROJECT_NUMBER:-}}

[[ -f $body_file ]] || { echo "body file not found: $body_file" >&2; exit 1; }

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

issue_url=$(gh issue create --repo "$repo" --title "$title" --body-file "$body_file")

project_id=$(gh project view "$project" --owner "$owner" --format json --jq .id)

item_id=$(gh project item-add "$project" --owner "$owner" --url "$issue_url" --format json --jq .id)

fields=$(gh project field-list "$project" --owner "$owner" --format json)
status_field=$(jq -r '.fields[] | select(.name == "Status") | .id' <<<"$fields")
backlog=$(jq -r '.fields[] | select(.name == "Status") | .options[] | select(.name == "Backlog") | .id' <<<"$fields")

if [[ -n $status_field && -n $backlog ]]; then
  gh project item-edit \
    --project-id "$project_id" \
    --id "$item_id" \
    --field-id "$status_field" \
    --single-select-option-id "$backlog" >/dev/null
fi

echo "$issue_url"
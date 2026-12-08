#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: ready-graph.sh [project-number]" >&2
  exit 2
}

[[ $# -le 1 ]] || usage

project=${1:-${TASK_PROJECT_NUMBER:-}}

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

issues=$(gh issue list --repo "$repo" --state all --limit 500 --json number,title,body,state)
items=$(gh project item-list "$project" --owner "$owner" --format json --limit 200)

rows=$(jq -r --argjson items "$items" '
  ($items.items
    | map(select(.content.number != null)
          | {key: (.content.number | tostring), value: (.status // "Backlog")})
    | from_entries) as $board

  | [ .[]
      | . + {status: ($board[(.number | tostring)]
                      // (if .state == "CLOSED" then "Done" else "—" end))}
    ] as $issues

  | ($issues | map({key: (.number | tostring), value: .status}) | from_entries) as $status

  | $issues[]
  | . + {deps: ([ (.body // "")
                  | split("\n")[]
                  | select(test("^\\*\\*Depende de:\\*\\*"; "i"))
                  | [scan("#[0-9]+")] ]
                | flatten
                | map(ltrimstr("#") | tonumber))}
  | . + {blocked: [ .deps[] | select(($status[. | tostring] // "—") != "Done") ]}
  | select(.state == "OPEN")
  | [ "#" + (.number | tostring),
      .status,
      (if (.deps | length) == 0 then "-" else (.deps | map("#" + tostring) | join(", ")) end),
      (if (.blocked | length) > 0 then "blocked" elif .status == "Ready" then "runnable" else "wait" end),
      (.title | gsub("\t"; " "))
    ]
  | @tsv
' <<<"$issues")

printf 'ISSUE\tSTATUS\tDEPS\tSIGNAL\tTITLE\n'
[[ -n $rows ]] && printf '%s\n' "$rows"

printf '\n'
printf 'runnable: %s\n' "$(awk -F'\t' '$4 == "runnable" { printf "%s ", $1 }' <<<"$rows" | sed 's/ $//')"
printf 'blocked:  %s\n' "$(awk -F'\t' '$4 == "blocked" { printf "%s(%s) ", $1, $3 }' <<<"$rows" | sed 's/ $//')"
printf 'waiting:  %s\n' "$(awk -F'\t' '$4 == "wait" { printf "%s ", $1 }' <<<"$rows" | sed 's/ $//')"
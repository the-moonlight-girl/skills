#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: ready-graph.sh [--json] [project-number]" >&2
  exit 2
}

json_mode=0
project=
for arg in "$@"; do
  case $arg in
    --json) json_mode=1 ;;
    -*) usage ;;
    *)
      [[ -z $project ]] || usage
      project=$arg
      ;;
  esac
done

project=${project:-${TASK_PROJECT_NUMBER:-}}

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
prs=$(gh pr list --repo "$repo" --state open --limit 200 --json number,headRefName,baseRefName,body)

enriched=$(jq -c --argjson items "$items" --argjson prs "$prs" '
  ($items.items
    | map(select(.content.number != null)
          | {key: (.content.number | tostring), value: (.status // "Backlog")})
    | from_entries) as $board

  | ($prs
     | map(. as $p
           | ([ ($p.body // "") | scan("(?i)closes #([0-9]+)") ] | flatten | .[0]) as $fromBody
           | ([ $p.headRefName | scan("^feat/([0-9]+)-") ] | flatten | .[0]) as $fromBranch
           | $p + {issue: ($fromBody // $fromBranch // null)})
     | map(select(.issue != null)
           | {key: .issue, value: {pr: .number, branch: .headRefName, base: .baseRefName}})
     | from_entries) as $prmap

  | [ .[]
      | . + {status: ($board[(.number | tostring)]
                      // (if .state == "CLOSED" then "Done" else "—" end))}
    ] as $issues

  | ($issues | map({key: (.number | tostring), value: .status}) | from_entries) as $status

  | [ $issues[]
      | . + {deps: ([ (.body // "")
                      | split("\n")[]
                      | select(test("^\\*\\*Depende de:\\*\\*"; "i"))
                      | [scan("#[0-9]+")] ]
                    | flatten
                    | map(ltrimstr("#") | tonumber))}
      | . + {depinfo: [ .deps[] as $d
                        | {n: $d,
                           status: ($status[$d | tostring] // "—"),
                           pr: ($prmap[$d | tostring] // null)} ]}
      | . + {missing:  [ .depinfo[] | select(.status != "Done" and .pr == null) ],
             unmerged: [ .depinfo[] | select(.status != "Done" and .pr != null) ]}
      | . + {signal: (if .status != "Ready" then "wait"
                      elif (.missing | length) > 0 then "blocked"
                      elif (.unmerged | length) > 1 then "blocked"
                      elif (.unmerged | length) == 1 then "stackable"
                      else "runnable" end)}
      | . + {base: (if .signal == "runnable" then "main"
                    elif .signal == "stackable" then .unmerged[0].pr.branch
                    else "-" end)}
      | . + {why: (if .signal != "blocked" then "-"
                   elif (.missing | length) > 0 then "missing " + (.missing | map("#" + (.n | tostring)) | join(", "))
                   else "two unmerged deps" end)}
      | . + {pr: ($prmap[(.number | tostring)] // null)}
      | select(.state == "OPEN")
    ]
' <<<"$issues")

if ((json_mode)); then
  printf '%s\n' "$enriched"
  exit 0
fi

rows=$(jq -r '.[]
  | [ "#" + (.number | tostring),
      .status,
      (if (.deps | length) == 0 then "-" else (.deps | map("#" + tostring) | join(", ")) end),
      .signal,
      .base,
      .why,
      (.title | gsub("\t"; " "))
    ]
  | @tsv' <<<"$enriched")

printf 'ISSUE\tSTATUS\tDEPS\tSIGNAL\tBASE\tWHY\tTITLE\n'
[[ -n $rows ]] && printf '%s\n' "$rows"

printf '\n'
printf 'runnable:  %s\n' "$(awk -F'\t' '$4 == "runnable"  { printf "%s ", $1 }' <<<"$rows" | sed 's/ $//')"
printf 'stackable: %s\n' "$(awk -F'\t' '$4 == "stackable" { printf "%s(base %s) ", $1, $5 }' <<<"$rows" | sed 's/ $//')"
printf 'blocked:   %s\n' "$(awk -F'\t' '$4 == "blocked"   { printf "%s(%s) ", $1, $6 }' <<<"$rows" | sed 's/ $//')"
printf 'waiting:   %s\n' "$(awk -F'\t' '$4 == "wait"      { printf "%s ", $1 }' <<<"$rows" | sed 's/ $//')"
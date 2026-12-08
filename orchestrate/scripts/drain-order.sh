#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: drain-order.sh [project-number]" >&2
  exit 2
}

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

case ${1:-} in
  "") ;;
  -*) usage ;;
  *) ;;
esac

graph=$(bash "$here/ready-graph.sh" --json ${1:+"$1"})

python3 - "$graph" <<'PY'
import json
import sys

issues = {i["number"]: i for i in json.loads(sys.argv[1])}
queued = {n: i for n, i in issues.items() if i["status"] == "Ready" and not i["pr"]}


def satisfied(dep):
    node = issues.get(dep)
    if node is None:
        return False
    return node["status"] == "Done" or node["pr"] is not None


outside = {
    n: [d for d in i["deps"] if d not in queued and not satisfied(d)]
    for n, i in queued.items()
}
outside = {n: deps for n, deps in outside.items() if deps}
reachable = {n: i for n, i in queued.items() if n not in outside}

order = []
remaining = dict(reachable)
while remaining:
    pick = sorted(
        n for n, i in remaining.items()
        if all(d in order for d in i["deps"] if d in reachable)
    )
    if not pick:
        print("cycle: " + " ".join("#%d" % n for n in sorted(remaining)), file=sys.stderr)
        sys.exit(3)
    order.append(pick[0])
    remaining.pop(pick[0])

for n in order:
    i = issues[n]
    deps = " ".join("#%d" % d for d in i["deps"]) or "-"
    print("#%d\t%s\t%s" % (n, deps, i["title"]))

if order:
    print("chain: " + " -> ".join("#%d" % n for n in order))

for n in sorted(issues):
    i = issues[n]
    if i["status"] == "Ready" and i["pr"]:
        print("in-flight: #%d PR #%d %s" % (n, i["pr"]["pr"], i["pr"]["branch"]))

for n in sorted(outside):
    blocked = " ".join("#%d" % d for d in outside[n])
    print("blocked: #%d by %s (outside Ready, Done or PR)" % (n, blocked))
PY
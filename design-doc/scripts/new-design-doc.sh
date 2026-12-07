#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: new-design-doc.sh <título> [--template <arquivo>]" >&2
  echo "creates .docs/design/<slug>.md from the project template (or the bundled one)" >&2
  exit 2
}

[ $# -ge 1 ] || usage
title="$1"
shift

template_override=""
while [ $# -gt 0 ]; do
  case "$1" in
    --template)
      [ $# -ge 2 ] || usage
      template_override="$2"
      shift 2
      ;;
    *)
      usage
      ;;
  esac
done

skill_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

if [ -n "$template_override" ]; then
  template="$template_override"
elif [ -n "${DESIGN_DOC_TEMPLATE:-}" ]; then
  template="$DESIGN_DOC_TEMPLATE"
elif [ -f "$root/.docs/engineering/DESIGN_DOC.template.md" ]; then
  template="$root/.docs/engineering/DESIGN_DOC.template.md"
else
  template="$skill_dir/references/DESIGN_DOC.template.md"
fi

[ -f "$template" ] || { echo "error: template not found: $template" >&2; exit 1; }

slug="$title"
if command -v iconv >/dev/null 2>&1; then
  slug="$(printf '%s' "$slug" | iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null || printf '%s' "$slug")"
fi
slug="$(printf '%s' "$slug" \
  | tr '[:upper:]' '[:lower:]' \
  | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
[ -n "$slug" ] || slug="design-doc"

dir="$root/.docs/design"
target="$dir/$slug.md"

mkdir -p "$dir"
if [ -e "$target" ]; then
  echo "error: $target already exists" >&2
  exit 1
fi

cp "$template" "$target"
printf '%s\n' "$target"
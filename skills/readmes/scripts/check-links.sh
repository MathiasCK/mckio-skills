#!/usr/bin/env bash
# Resolve every relative markdown link in every README of a repo and report the
# dead ones. External links (http, mailto) and pure anchors are left alone.
set -uo pipefail

root="${1:-.}"

if [ ! -d "$root" ]; then
	printf 'not a directory: %s\n' "$root" >&2
	exit 2
fi

broken=0
checked=0

while IFS= read -r readme; do
	dir="$(dirname "$readme")"
	rel="${readme#"$root"/}"

	# [text](target) — strip the anchor, skip external schemes and bare anchors
	while IFS= read -r target; do
		[ -n "$target" ] || continue
		case "$target" in
			http://*|https://*|mailto:*|\#*) continue ;;
		esac

		path="${target%%#*}"
		[ -n "$path" ] || continue

		checked=$((checked + 1))

		if [ ! -e "$dir/$path" ]; then
			printf '  ✗ %s → %s\n' "$rel" "$target"
			broken=$((broken + 1))
		fi
	done < <(grep -oE '\]\([^)]+\)' "$readme" | sed -E 's/^\]\(//; s/\)$//')
done < <(find "$root" -name README.md -not -path '*/node_modules/*' -not -path '*/.git/*' | sort)

printf '\n%d relative links checked, %d broken\n' "$checked" "$broken"

[ "$broken" -eq 0 ]

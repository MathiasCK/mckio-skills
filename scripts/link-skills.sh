#!/usr/bin/env bash
# Symlink every skill in skills/ into the local Claude Code skills directory,
# so a `git pull` here updates the skills the agent actually loads.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
skills_dir="$repo_root/skills"
target_dir="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
backup_dir="$target_dir.backup"

mkdir -p "$target_dir"

linked=0
skipped=0

for skill_path in "$skills_dir"/*/; do
	skill="$(basename "$skill_path")"
	source_path="${skill_path%/}"
	link="$target_dir/$skill"

	if [ ! -f "$source_path/SKILL.md" ]; then
		printf '  skip   %-24s no SKILL.md\n' "$skill"
		skipped=$((skipped + 1))
		continue
	fi

	if [ -L "$link" ]; then
		if [ "$(readlink "$link")" = "$source_path" ]; then
			printf '  ok     %-24s already linked\n' "$skill"
			linked=$((linked + 1))
			continue
		fi
		rm "$link"
	elif [ -e "$link" ]; then
		# Back up outside the skills directory: a *.backup folder left beside it
		# still carries a SKILL.md, and the harness would load it as a second skill.
		mkdir -p "$backup_dir"
		backup="$backup_dir/$skill.$(date +%Y%m%d%H%M%S)"
		mv "$link" "$backup"
		printf '  moved  %-24s -> %s\n' "$skill" "$backup"
	fi

	ln -s "$source_path" "$link"
	printf '  link   %-24s -> %s\n' "$skill" "$source_path"
	linked=$((linked + 1))
done

printf '\n%d linked, %d skipped -> %s\n' "$linked" "$skipped" "$target_dir"

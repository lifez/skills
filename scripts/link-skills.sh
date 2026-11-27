#!/usr/bin/env bash
# Link this repo's skills and agents (plus skills under ~/.agents/skills) into
# Claude Code, pi, and Codex, and point their global instructions at ~/.agents/AGENTS.md.
# Idempotent: rerunning converges to the same state.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sources=("$repo" "$HOME/.agents/skills")
claude_skills="$HOME/.claude/skills"
mkdir -p "$claude_skills"

for src in "${sources[@]}"; do
  [ -d "$src" ] || continue
  for dir in "$src"/*/; do
    dir="${dir%/}"
    [ -f "$dir/SKILL.md" ] || continue
    target="$claude_skills/$(basename "$dir")"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "skip $target (real directory)"
      continue
    fi
    ln -sfn "$dir" "$target"
  done
done

"$repo/scripts/link-agents.sh"

for dir in "$claude_skills" "$HOME/.pi/agent/skills"; do
  [ -d "$dir" ] || continue
  find "$dir" -maxdepth 1 -type l ! -exec test -e {} \; -print -delete | sed 's/^/removed dangling /'
done

agents_md="$HOME/.agents/AGENTS.md"
if [ -f "$agents_md" ]; then
  for link in "$HOME/.claude/CLAUDE.md" "$HOME/.pi/agent/AGENTS.md"; do
    if [ -e "$link" ] && [ ! -L "$link" ]; then
      echo "skip $link (real file)"
      continue
    fi
    ln -sfn "$agents_md" "$link"
  done
fi

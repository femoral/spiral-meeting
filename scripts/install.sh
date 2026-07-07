#!/usr/bin/env bash
# Install the spiral-meeting skill + agents into a target project's .claude/ directory.
# Usage: scripts/install.sh /path/to/target-project
set -euo pipefail

PLUGIN_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-}"

if [[ -z "$TARGET" ]]; then
  echo "Usage: $(basename "$0") /path/to/target-project" >&2
  exit 1
fi

if [[ ! -d "$TARGET" ]]; then
  echo "Error: '$TARGET' is not a directory." >&2
  exit 1
fi

SKILLS_DEST="$TARGET/.claude/skills"
AGENTS_DEST="$TARGET/.claude/agents"

mkdir -p "$SKILLS_DEST" "$AGENTS_DEST"

cp -R "$PLUGIN_ROOT/skills/spiral-meeting" "$SKILLS_DEST/"
cp -R "$PLUGIN_ROOT/skills/spiral-init" "$SKILLS_DEST/"
cp "$PLUGIN_ROOT"/agents/spiral-*.md "$AGENTS_DEST/"

echo "Installed:"
echo "  $SKILLS_DEST/spiral-meeting/  (SKILL.md + RULEBOOK.md + personas/)"
echo "  $SKILLS_DEST/spiral-init/     (SKILL.md)"
echo "  $AGENTS_DEST/spiral-{po,uiux,tl,architect,mediator}.md"
echo
echo "Run it in the target project with: /spiral-meeting  (or /spiral-meeting dry-run)"
echo "Steer what it proposes first with:  /spiral-init  (writes docs/spiral/FOCUS.md)"

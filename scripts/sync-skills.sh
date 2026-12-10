#!/usr/bin/env bash
# Copy the Refyner skills from their source of truth (marketing-agent/skills,
# the same files the Refyner MCP server serves over the MCP Skills extension)
# into this plugin, then reapply the one Claude Code specific wording change.
#
# Usage: scripts/sync-skills.sh [path-to-marketing-agent-checkout]
#        (defaults to ../marketing-agent next to this repo)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC_REPO="${1:-$ROOT/../marketing-agent}"
SRC="$SRC_REPO/skills"
SKILLS=(refyner-second-brain refyner-newsletter-drafts)

if [ ! -d "$SRC" ]; then
  echo "error: $SRC not found. Pass the marketing-agent checkout path." >&2
  exit 1
fi

for s in "${SKILLS[@]}"; do
  if [ ! -f "$SRC/$s/SKILL.md" ]; then
    echo "error: $SRC/$s/SKILL.md missing" >&2
    exit 1
  fi
  rm -rf "$ROOT/skills/$s"
  cp -R "$SRC/$s" "$ROOT/skills/$s"
done

# Claude Code users connect through /mcp, not a connector settings page.
python3 -I - "$ROOT/skills/refyner-second-brain/SKILL.md" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
old = ("Tell the user to add `https://refyner.me/api/mcp` as a connector in their app "
       "and sign in with their Refyner account, then stop.")
new = ("In Claude Code, tell the user to run `/mcp`, select **refyner** and choose "
       "**Authenticate** (a one-time browser sign-in with their Refyner account). "
       "In other apps, tell them to add `https://refyner.me/api/mcp` as a connector "
       "and sign in. Then stop.")
if old not in s:
    sys.exit("warning: the 'Before you start' sentence changed upstream; "
             "edit skills/refyner-second-brain/SKILL.md by hand")
open(p, "w", encoding="utf-8").write(s.replace(old, new))
PY

echo "Synced: ${SKILLS[*]}"
echo "Next: bump the version in .claude-plugin/plugin.json and marketplace.json, then open a PR."

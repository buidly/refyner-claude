#!/usr/bin/env bash
# Copy the Refyner skills from their source of truth (marketing-agent/skills,
# the same files the Refyner MCP server serves over the MCP Skills extension)
# into this plugin, then reapply the one Claude Code specific wording change.
#
# Everything is staged and checked in a temp folder first; the plugin's skill
# folders are only replaced once every skill copied and patched cleanly.
#
# Usage: scripts/sync-skills.sh [path-to-marketing-agent-checkout]
#        (defaults to ../marketing-agent next to this repo)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
SRC_REPO="${1:-$ROOT/../marketing-agent}"
SKILLS=(refyner-second-brain refyner-newsletter-drafts refyner-voice-profile)

if [ ! -d "$SRC_REPO/skills" ]; then
  echo "error: $SRC_REPO/skills not found. Pass the marketing-agent checkout path." >&2
  exit 1
fi
SRC="$(cd "$SRC_REPO/skills" && pwd -P)"

if [ "$SRC" = "$ROOT/skills" ]; then
  echo "error: source and destination are the same folder ($SRC). Pass the marketing-agent checkout, not this plugin." >&2
  exit 1
fi

for s in "${SKILLS[@]}"; do
  if [ ! -f "$SRC/$s/SKILL.md" ]; then
    echo "error: $SRC/$s/SKILL.md missing" >&2
    exit 1
  fi
done

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
for s in "${SKILLS[@]}"; do
  cp -R "$SRC/$s" "$STAGE/$s"
done

# Claude Code users connect through /mcp, not a connector settings page.
python3 -I - "$STAGE/refyner-second-brain/SKILL.md" <<'PY'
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
    sys.exit("error: the 'Before you start' sentence changed upstream; nothing was "
             "replaced. Update the patch in scripts/sync-skills.sh, then rerun.")
open(p, "w", encoding="utf-8").write(s.replace(old, new))
PY

mkdir -p "$ROOT/skills"
for s in "${SKILLS[@]}"; do
  rm -rf "$ROOT/skills/$s"
  mv "$STAGE/$s" "$ROOT/skills/$s"
done

echo "Synced: ${SKILLS[*]}"
echo "Next: bump the version in .claude-plugin/plugin.json, then open a PR."

#!/usr/bin/env bash
# Rebuild roblox-dev-skills.zip from the current tree.
# Excludes git metadata, editor state and the zip itself.
set -euo pipefail
cd "$(dirname "$0")/.."
rm -f roblox-dev-skills.zip
zip -rq roblox-dev-skills.zip \
  course prompts skills references docs templates vault examples guide \
  README.md SKILL_INDEX.md RESOURCES.md AGENTS.md QUICKSTART.md LICENSE \
  -x '*/.DS_Store' '*/.obsidian/workspace*' '*/__pycache__/*'
unzip -l roblox-dev-skills.zip | tail -3
echo "rebuilt roblox-dev-skills.zip"

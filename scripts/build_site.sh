#!/usr/bin/env bash
# Build the handbook site. MkDocs refuses a docs_dir at the repo root, so the
# markdown that belongs on the site is staged into .site_build/docs first.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf .site_build site
mkdir -p .site_build/docs

for item in course guide docs references skills examples vault templates assets prompts; do
  cp -r "$item" .site_build/docs/
done
for file in README.md SKILL_INDEX.md RESOURCES.md AGENTS.md QUICKSTART.md; do
  cp "$file" .site_build/docs/
done

mkdocs build --strict -f mkdocs.yml
echo "site built in site/"

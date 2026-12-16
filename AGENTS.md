# AGENTS.md

Instructions for any coding agent working in this repository or using it.

## What this repo is

A free library of Roblox development knowledge: 26 skills in `skills/`, a
34-chapter handbook in `guide/`, reference sheets in `references/`, project
templates in `templates/`, a working Obsidian vault in `vault/`, and one
runnable example in `examples/coin-rush/`.

## If you are using the skills in someone's project

1. Read `SKILL_INDEX.md` and choose one skill for the task. Do not load all 26.
2. Follow the skill's `Handoffs` section to pull in neighbours only when the
   task crosses into them.
3. For any engine API or limit, verify it with `skills/roblox-docs-retrieval`
   before writing code. Training data lags the platform.
4. Copy `templates/claude/CLAUDE.md` into the project root as agent context.

## If you are editing this repository

- House style: plain operator voice, no em dashes, no emoji, no hype, no
  invented benchmarks or player counts.
- Every number needs a unit and a source. Platform limits live in
  `references/platform-limits.md` with a verification date.
- Code must be runnable and must say where it runs: server, client, or Studio.
- Placeholder asset ids look like `<your_id>` and must never ship.
- One skill per folder, folder name equals frontmatter `name`.
- New chapters go in `guide/` and must be added to `guide/README.md` and
  `mkdocs.yml`.

## Commands

```bash
python3 scripts/validate_skills.py     # frontmatter, counts, relative links
python3 scripts/check_links.py --quick # external URLs, writes a CSV report
./scripts/build_zip.sh                 # rebuild the download bundle
mkdocs serve                           # read the handbook locally
```

## Rules that are not negotiable

- Server authority. The client requests, the server decides.
- Never invent a Roblox API, a limit, a licence or a benchmark.
- Do not copy code, art or UI from other games or from other skill libraries
  whose licence does not permit it.
- Do not publish. A human publishes.

## Licence

MIT for the repository content. Assets and links keep their own licences,
recorded in `RESOURCES.md` and `vault/04 Art/Asset Tracker.md`.

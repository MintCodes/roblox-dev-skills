# Roblox Dev Skills

A free library of Claude / AI agent skills for building Roblox games
properly, not prompt stubs. Twenty-six detailed skills, 11,600+ lines,
covering setup, Luau, UI, animation, VFX, sound, lighting, maps, NPCs,
combat, inventory, quests, trading, Blender assets, MCP workflows, data,
security, monetization, analytics, community and launch. Plus a routing
index, reference sheets, beginner docs, project templates and a working
Obsidian game-design vault.

Built for Claude Code, Cursor, Codex and any tool that reads the Agent
Skills format (`SKILL.md` with YAML frontmatter). Original content, MIT
licence, no invented stats.

> Note on tools: people ask about "CursorForge" for Roblox UI. We could
> not verify a tool by that name exists. This library covers the real
> stack instead: Cursor rules, Figma to Roblox import plugins (FigBloxUI,
> RoImport), reference-image workflows, and the official Roblox Studio
> MCP server.

## Start here: a published game in 3 days

The old 7-day path had a week of waiting in it. The real work is nine
focused blocks, three hours a day. Full hour-by-hour version:
[`docs/first-game-in-3-days.md`](docs/first-game-in-3-days.md).

| Day | 3 hours | You end the day with | Skills |
|---|---|---|---|
| Day 1 | Blocks 1-3 | A place that syncs, one mechanic, a win and a restart | `roblox-project-setup`, `roblox-mcp-workflow`, `luau-scripting`, `game-loop-design` |
| Day 2 | Blocks 4-6 | A phone-readable HUD, saving that survives a rejoin, your own cheats failing | `roblox-ui-design`, `datastore-profileservice`, `anti-exploit-security` |
| Day 3 | Blocks 7-9 | It reads as a game, two people played it, it is published | `roblox-lighting-atmosphere`, `roblox-vfx-particles`, `publishing-launch-checklist` |

The nine blocks, in order. Each one has an exit test in the full guide. Do
not move on until it passes.

| # | Block | Time | Exit test |
|---|---|---|---|
| 1 | Studio, Rojo, agent connected | 30 min | A file change appears in Studio, and your agent lists the open place |
| 2 | One mechanic, grey boxes | 90 min | A friend understands the goal in 30 seconds with no explanation |
| 3 | Goal, win, restart | 60 min | You can finish a loop and replay in one click |
| 4 | HUD that works on a phone | 45 min | Every number readable, nothing overlaps at phone size |
| 5 | Save progress | 60 min | Coins survive a rejoin, a second server does not dupe or wipe |
| 6 | Cheat your own game | 45 min | Your own fake remote calls are rejected |
| 7 | Lighting, one effect, one sound | 45 min | A screenshot looks intentional, not empty |
| 8 | Two people play, you watch | 30 min | A new player reaches the first reward unaided |
| 9 | Publish | 30 min | A stranger opens the link on a phone and plays |

Short on time? One weekend: Saturday blocks 1-6, Sunday blocks 7-9. One
evening: block 1, a 90-minute mechanic, publish privately, skip saving and
UI. You get a playable thing, not a game, and that is a fine first night.

Open `vault/` in Obsidian to plan as you go. It is a working vault, not a
screenshot. Links: [`SKILL_INDEX.md`](SKILL_INDEX.md) for routing,
[`RESOURCES.md`](RESOURCES.md) for tools and asset sources.

## The library: 26 skills, grouped

### Getting started
| Skill | What it does |
|---|---|
| [roblox-project-setup](skills/roblox-project-setup/SKILL.md) | Rojo, Wally, Rokit, Selene, StyLua, CI |
| [roblox-mcp-workflow](skills/roblox-mcp-workflow/SKILL.md) | Official Studio MCP, safe inspect-edit-playtest loop |
| [cursor-luau-rules](skills/cursor-luau-rules/SKILL.md) | Cursor rules and CLAUDE.md so AI writes Luau your way |
| [roblox-docs-retrieval](skills/roblox-docs-retrieval/SKILL.md) | Live docs search instead of guessed APIs, plus deprecation checks |
| [obsidian-game-vault](skills/obsidian-game-vault/SKILL.md) | Design docs, UI reference boards, devlogs in Obsidian |
| [game-loop-design](skills/game-loop-design/SKILL.md) | Core, session and meta loops, onboarding, economy |

### Building
| Skill | What it does |
|---|---|
| [luau-scripting](skills/luau-scripting/SKILL.md) | Typed Luau, architecture, remotes, performance |
| [roblox-map-building](skills/roblox-map-building/SKILL.md) | Terrain, layout, sightlines, streaming |
| [roblox-npc-ai](skills/roblox-npc-ai/SKILL.md) | Pathfinding, state machines, NPC budgets |
| [datastore-profileservice](skills/datastore-profileservice/SKILL.md) | Session-locked saving that does not dupe or wipe |
| [anti-exploit-security](skills/anti-exploit-security/SKILL.md) | Server authority, remote validation, sanity checks |

### Systems
| Skill | What it does |
|---|---|
| [roblox-combat-system](skills/roblox-combat-system/SKILL.md) | Server-validated combat, hitboxes, cooldowns |
| [roblox-inventory-system](skills/roblox-inventory-system/SKILL.md) | Items, hotbar, stacking, saving |
| [roblox-quest-system](skills/roblox-quest-system/SKILL.md) | Objectives, rewards, progression |
| [roblox-trading-system](skills/roblox-trading-system/SKILL.md) | Atomic player trades, anti-dupe, anti-scam |

### Art and UI
| Skill | What it does |
|---|---|
| [roblox-ui-design](skills/roblox-ui-design/SKILL.md) | Reference images, Figma to Roblox, mobile-safe layout |
| [blender-to-roblox-assets](skills/blender-to-roblox-assets/SKILL.md) | Blender MCP to FBX to Studio, triangle budgets |
| [roblox-animation](skills/roblox-animation/SKILL.md) | Animation Editor, tracks, priorities, markers, IK |
| [roblox-vfx-particles](skills/roblox-vfx-particles/SKILL.md) | Particles, beams, trails, layering, mobile cost |
| [roblox-sound-design](skills/roblox-sound-design/SKILL.md) | SoundGroups, 3D audio, music, licensing |
| [roblox-lighting-atmosphere](skills/roblox-lighting-atmosphere/SKILL.md) | Lighting technology, Atmosphere, post effects, mood |

### Shipping and growth
| Skill | What it does |
|---|---|
| [monetization-gamepasses](skills/monetization-gamepasses/SKILL.md) | Gamepasses and products, idempotent receipts, odds |
| [publishing-launch-checklist](skills/publishing-launch-checklist/SKILL.md) | Creator Dashboard to launch day, no traps |
| [roblox-analytics-retention](skills/roblox-analytics-retention/SKILL.md) | Events, funnels, retention, what to fix first |
| [roblox-performance-budget](skills/roblox-performance-budget/SKILL.md) | Profilers, frame and memory budgets, low-end testing |
| [roblox-community-discord](skills/roblox-community-discord/SKILL.md) | Discord community, webhooks, moderation, events |

## How to find the right skill

Do not read 26 skills. Read one, then its handoffs. [`SKILL_INDEX.md`](SKILL_INDEX.md)
routes by task, by situation, by role, and disambiguates the pairs that look
alike. Three examples:

- "My game stutters when four players fight" leads to
  `roblox-performance-budget`, then `roblox-vfx-particles` if the profiler
  names particles.
- "My data got wiped" leads to `datastore-profileservice`, then
  `anti-exploit-security` if the cause is a remote.
- "The AI invented an API that does not exist" leads to
  `roblox-docs-retrieval`, then `cursor-luau-rules`.

## What is inside

```
roblox-dev-skills/
├── skills/        26 SKILL.md skills, one folder each
├── examples/      coin-rush, a runnable reference project that
│                  implements the 3-day path
├── references/    Cheatsheets: Luau, RemoteEvents, DataStore limits,
│                  UI references, thumbnail/icon specs, platform
│                  limits, skill authoring rules
├── docs/          3-day sprint, install guides for Claude Code and
│                  Cursor, FAQ, all in plain language
├── vault/         Working Obsidian vault: design doc, mechanics, UI refs,
│                  data model, economy, playtests, devlog, decisions,
│                  marketing tracker, note templates
├── templates/     Cursor rules, CLAUDE.md, default.project.json,
│                  rokit.toml, wally.toml, GitHub Actions CI, VS Code
├── scripts/       validate_skills.py, check_links.py, build_zip.sh
├── SKILL_INDEX.md Route by task, situation and role
└── RESOURCES.md   Verified links: docs, tools, MCP, UI, assets, learning
```

## Install

```bash
git clone https://github.com/MintCodes/roblox-dev-skills
# Claude Code, all skills:
cp -r roblox-dev-skills/skills/* ~/.claude/skills/
# Or one skill:
cp -r roblox-dev-skills/skills/roblox-ui-design ~/.claude/skills/
```

Cursor: copy `templates/cursor-rules/roblox-luau.mdc` into your project's
`.cursor/rules/`, and `templates/claude/CLAUDE.md` to the project root.
Codex and other agents: point them at `SKILL_INDEX.md` and the chosen
`SKILL.md`.

Verify the copy:

```bash
python3 roblox-dev-skills/scripts/validate_skills.py
```

## What makes these different from a prompt pack

- **Facts are fetched, not remembered.** Every API name and limit comes from
  a Roblox doc page fetched in the session that wrote it, with a
  `last_verified` date in the frontmatter. `roblox-docs-retrieval` ships a
  runnable script for the same lookup.
- **Runnable code, not pseudo-code.** Templates are Luau that would run, with
  placeholder asset ids marked as placeholders.
- **Decision tables.** Every skill answers "which option, when, and why" so
  an agent does not average two approaches into mush.
- **Failure modes first.** Each skill lists how the thing breaks, including
  the failures AI code causes most often.
- **Handoffs.** Each skill ends by naming the neighbouring skills, so an
  agent can route instead of guessing.
- **Honest limits.** No fake student counts, playtimes, revenue or
  benchmarks. Where a number is unknown, the skill says so.
- **Machine-checked.** `scripts/validate_skills.py` fails CI when a skill is
  missing its frontmatter, when the README count drifts from the tree, or
  when a relative link breaks. `scripts/check_links.py` re-checks every
  external URL and writes a CSV report.

## The stack at a glance

| Layer | Tool |
|---|---|
| Editor / agent | Claude Code, Cursor, Codex |
| Studio bridge | Official Roblox Studio MCP (built in) |
| Sync | Rojo |
| Packages | Wally (Pesde is a newer alternative) |
| Toolchain pinning | Rokit |
| Lint / format | Selene / StyLua |
| Types | luau-lsp + sourcemap |
| Data | ProfileStore (ProfileService successor) |
| UI design | Figma plus reference images, FigBloxUI or RoImport optional |
| 3D assets | Blender plus Blender MCP |
| Design docs | Obsidian vault |
| Framework | Plain modules plus a bootstrap. Knit is archived, do not start new projects on it. Flamework if you are on roblox-ts |

## The three skills that save a launch

If you read only three, read these before you publish:

1. `datastore-profileservice`: session locking, `pcall`, save on leave. This
   is the difference between a game and a review saying "it wiped my data".
2. `anti-exploit-security`: the server decides, the client asks. Every
   remote gets type, range, ownership and cooldown checks.
3. `publishing-launch-checklist`: honest icon and description, age
   questionnaire answered truthfully, licence audit, rollback plan.

## Rules every skill follows

- Server is authority. The client is untrusted, always.
- Honest proof: no fake stats, thumbnails show the real game.
- Synthetic examples are labelled synthetic.
- Human reviews and playtests before publishing.
- No copied assets, code or UI from other games.

## Contributing

Read [`SKILL_INDEX.md`](SKILL_INDEX.md) first so a new skill does not
duplicate an existing one. Then follow the house shape in
`references/skill-authoring.md`, run both validators, and keep examples
synthetic. Dead links get removed, not left to rot.

## Who made this

Justin Vaitkus ([@mintvait](https://x.com/mintvait)). I also build
[Impostro](https://impostro.com), lookalike-domain monitoring. Fake games
and impersonator places are the same problem as phishing domains: check
yours free at
[impostro.com/lookalike-domain-checker](https://impostro.com/lookalike-domain-checker).

New skills and products land in my newsletter first. MIT licence. PRs
welcome; keep examples synthetic and claims honest.

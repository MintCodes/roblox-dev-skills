# Roblox Dev Skills — Zero to Hero

![Roblox Dev Skills — Zero to Hero](assets/hero-banner.png)

[![Join our Discord](https://img.shields.io/badge/Join_our_Discord-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/WHJ6qtTfDH)
[![Free Newsletter](https://img.shields.io/badge/Free_Newsletter-Subscribe-FF6719?style=for-the-badge&logo=substack&logoColor=white)](https://justins-newsletter-b04c9e.beehiiv.com/subscribe)
[![Follow on X](https://img.shields.io/badge/Follow_%40mintvait-000000?style=for-the-badge&logo=x&logoColor=white)](https://x.com/mintvait)
[![MIT License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)


**A free full course + AI skills library for Roblox game dev.**
From "I have no idea what to make" to a published game players can
find, play, and pay for: idea generation, market research, game
design, building, Luau scripting, UI, high-CTR thumbnails (with
reference-board workflow and how to prompt ChatGPT free image gen
properly), pricing gamepasses, publishing, growth, analytics, and
scaling to income — honestly, no fake promises.

Plus 24 detailed Claude / AI agent skills (387+ lines each,
11,322 lines total) that act as your AI crew for every step,
references, beginner docs, templates, and a working Obsidian
game-design vault.

Built for Claude Code, Cursor, Codex and any tool that reads the
Agent Skills format (`SKILL.md` with YAML frontmatter). Original
content, MIT licence, no invented stats.

> Note on tools: people ask about "CursorForge" for Roblox UI — we
> could not verify a tool by that name exists. This library covers
> the real stack instead: Cursor rules, Figma → Roblox import
> plugins (FigBloxUI, RoImport), reference-image workflows, and the
> official Roblox Studio MCP server.

![Course map](assets/course-map.png)

## 🎓 Zero to Hero course — start here

The main repo for kids (and anyone) who want to become Roblox
devs. Thirteen modules, plain language, exercises and checkpoints
in every one. Full index: [`course/README.md`](course/README.md).

| # | Module | What you learn |
|---|---|---|
| 00 | [Start Here](course/00-start-here.md) | How the course works, free setup: Studio, Claude, Cursor, Obsidian, Blender |
| 01 | [Idea Generation](course/01-idea-generation.md) | Finding ideas, trends, genres that work, validating, scoring rubric |
| 02 | [Market Research](course/02-market-research.md) | Reading charts, competitor teardowns, CCU/retention signals, finding a gap |
| 03 | [Game Design](course/03-game-design.md) | Core loop, progression, first 60 seconds, session design |
| 04 | [Building in Studio](course/04-building-in-studio.md) | Maps, blockout, lighting, assets, Blender pipeline |
| 05 | [Scripting Luau](course/05-scripting-luau.md) | Variables → remotes → data → security, debugging, using AI safely |
| 06 | [UI Design](course/06-ui-design.md) | Reference images, scale vs offset, mobile-safe UI |
| 07 | [Thumbnails & Icons](course/07-thumbnails-and-icons.md) | High-CTR thumbnails, reference boards, prompting ChatGPT free image gen |
| 08 | [Monetization & Pricing](course/08-monetization-pricing.md) | Pricing gamepasses/dev products, psychology, discounts, experiments |
| 09 | [Publishing](course/09-publishing.md) | Launch checklist, title/description SEO, private → public |
| 10 | [Growth & Marketing](course/10-growth-marketing.md) | TikTok/Shorts, Discord, updates, algorithm basics |
| 11 | [Analytics & Iteration](course/11-analytics-iteration.md) | D1/D7 retention, session length, fixing drop-off |
| 12 | [Scaling to Income](course/12-scaling-to-income.md) | DevEx honestly, team, reinvesting, avoiding scams/burnout |

Download `roblox-dev-skills.zip`, unzip, open `vault/` in Obsidian — it's a working vault, not a
screenshot. Curated links: [`RESOURCES.md`](RESOURCES.md).

### The 12-day fast path (if you already have an idea)

| Day | Do this | Skill |
|---|---|---|
| 1 | Install Studio + tools, make an empty place sync | 1 project-setup |
| 2 | Connect Claude/Cursor to Studio | 3 mcp-workflow |
| 3 | Write your game idea in the vault | 6 obsidian-vault |
| 4–5 | Build ONE mechanic, ugly but fun | 2 luau + 10 game-loop |
| 6 | Make the UI not break on phones | 4 ui-design |
| 7 | Add one Blender asset | 5 blender-assets |
| 8 | Save player data safely | 7 datastore |
| 9 | Stop exploiters | 8 anti-exploit |
| 10 | Add a gamepass (only if the game is fun) | 9 monetization |
| 11 | Playtest with friends, fix confusion | 6 vault playtests |
| 12 | Publish it | 11 launch-checklist |

## The library — 24 skills, organized

### Getting Started
| Skill | What it does |
|---|---|
| [roblox-project-setup](skills/roblox-project-setup/SKILL.md) | Rojo + Wally + Rokit + Selene + StyLua workflow |
| [roblox-mcp-workflow](skills/roblox-mcp-workflow/SKILL.md) | Official Studio MCP + Claude Code / Cursor, safely |
| [cursor-luau-rules](skills/cursor-luau-rules/SKILL.md) | Cursor rules + CLAUDE.md so AI writes Luau your way |
| [obsidian-game-vault](skills/obsidian-game-vault/SKILL.md) | Design docs, UI reference boards, devlogs in Obsidian |
| [game-loop-design](skills/game-loop-design/SKILL.md) | Core/session/meta loops, onboarding, economy |

### Building
| Skill | What it does |
|---|---|
| [luau-scripting](skills/luau-scripting/SKILL.md) | Typed Luau, architecture, remotes, performance |
| [roblox-map-building](skills/roblox-map-building/SKILL.md) | Terrain, layout, performance, streaming |
| [roblox-npc-ai](skills/roblox-npc-ai/SKILL.md) | Pathfinding, state machines, NPC behaviour |
| [datastore-profileservice](skills/datastore-profileservice/SKILL.md) | ProfileStore saving that doesn't dupe or wipe |
| [anti-exploit-security](skills/anti-exploit-security/SKILL.md) | Server authority, remote validation, sanity checks |

### Systems
| Skill | What it does |
|---|---|
| [roblox-combat-system](skills/roblox-combat-system/SKILL.md) | Server-validated combat, hitboxes, cooldowns |
| [roblox-inventory-system](skills/roblox-inventory-system/SKILL.md) | Items, hotbar, stacking, saving |
| [roblox-quest-system](skills/roblox-quest-system/SKILL.md) | Objectives, rewards, progression |
| [roblox-trading-system](skills/roblox-trading-system/SKILL.md) | Safe player trading, anti-dupe, anti-scam |

### Art & UI
| Skill | What it does |
|---|---|
| [roblox-ui-design](skills/roblox-ui-design/SKILL.md) | Reference images, Figma → Roblox, mobile-safe UI |
| [blender-to-roblox-assets](skills/blender-to-roblox-assets/SKILL.md) | Blender MCP → FBX → Studio pipeline |
| [roblox-animation](skills/roblox-animation/SKILL.md) | Animation Editor, tracks, markers, blending |
| [roblox-vfx-particles](skills/roblox-vfx-particles/SKILL.md) | Particles, beams, trails, performance |
| [roblox-sound-design](skills/roblox-sound-design/SKILL.md) | SoundService, groups, 3D audio, music |
| [roblox-lighting-atmosphere](skills/roblox-lighting-atmosphere/SKILL.md) | Lighting tech, Atmosphere, post effects, mood |

### Shipping & Growth
| Skill | What it does |
|---|---|
| [monetization-gamepasses](skills/monetization-gamepasses/SKILL.md) | Gamepasses + dev products, idempotent receipts |
| [publishing-launch-checklist](skills/publishing-launch-checklist/SKILL.md) | Creator Dashboard to launch day |
| [roblox-analytics-retention](skills/roblox-analytics-retention/SKILL.md) | Analytics events, retention, funnels |
| [roblox-community-discord](skills/roblox-community-discord/SKILL.md) | Discord community, webhooks, moderation |

## Folder map

```
roblox-dev-skills/
├── course/        Zero to Hero course: 13 modules, 00-12
├── skills/        24 detailed SKILL.md skills (above)
├── references/    UI reference guide, Luau + remotes cheatsheets,
│                  DataStore limits, thumbnail/icon guide
├── docs/          Install Claude Code / Cursor, first game in
│                  7 days, FAQ — beginner plain language
├── vault/         Working Obsidian vault (open this folder):
│                  design, mechanics, UI refs, assets, monetization,
│                  playtests, dev log, marketing/TikTok tracker
├── templates/     Cursor rules, CLAUDE.md, project configs,
│                  Obsidian note templates
├── RESOURCES.md   Categorized verified links: docs, tools, MCPs,
│                  UI, assets, learning, communities
```

Templates in [`templates/`](templates/): Obsidian vault notes,
Cursor `.mdc` rules, `CLAUDE.md`, `default.project.json`,
`rokit.toml`, `wally.toml`.

## Install

```bash
git clone https://github.com/MintCodes/roblox-dev-skills
# Claude Code (all skills):
cp -r roblox-dev-skills/skills/* ~/.claude/skills/
# Or one skill:
cp -r roblox-dev-skills/skills/roblox-ui-design ~/.claude/skills/
```

Cursor: copy `templates/cursor-rules/roblox-luau.mdc` into your
project's `.cursor/rules/`, and the skills folder anywhere Cursor
reads skills. Any other AI: paste a `SKILL.md` as instructions.

## Step-by-step: zero to shipping with AI

### 1. Set up the toolchain (skill 1)
Install Rokit, pin Rojo/Wally/Selene/StyLua/luau-lsp in
`rokit.toml`, `rokit install`, `rojo init`. Filesystem is the source
of truth; Studio is the build target. `rojo serve` for live sync,
`rojo build` for CI/publish.

### 2. Connect Claude to Studio via MCP (skill 3)
Update Studio → open a place → **Assistant → … → Manage MCP
Servers → Enable Studio as MCP server** → **Quick connect** →
turn on **Claude Code** (or Cursor). Manual Windows alternative:

```bat
claude mcp add --transport stdio --scope user Roblox_Studio -- cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat
```

Roblox also publishes an official Claude Code plugin: run
`/plugin`, search **Roblox Studio**, install. The old standalone
`studio-rust-mcp-server` is deprecated — use the built-in server.
Only connect clients you trust: MCP can read and modify your place.

### 3. Design in Obsidian first (skill 6)
Copy `templates/obsidian-vault/` into a vault. One note per system,
UI reference images in `03 UI References`, decisions logged, playtest
notes dated. Feed the relevant notes to Claude/Cursor as context —
the agent builds what you designed, not what it guesses.

### 4. UI from references, not vibes (skill 4)
Collect reference screenshots in the vault → mock in Figma at
1920×1080 → build native in Studio: **Scale only, Offset 0**,
AnchorPoint 0.5, UIStroke ScaledSize, UICorner in Scale,
TextScaled + UITextSizeConstraint, DeviceSafeInsets. Detailed art
exports as images (9-slice), layout/text stays native. Always do
the phone pass in the device emulator.

### 5. Assets through Blender MCP (skill 5)
Reference image → model in Blender (agent drives it via Blender
MCP) → 1 unit = 1 stud, far under the 20,000-triangle mesh limit →
apply transforms, set pivot → FBX export (scale 0.01) → Import 3D
in Studio → CollisionFidelity + SurfaceAppearance → screenshot in
context. Check licences on any imported asset (CC0 ≠ everything).

### 6. Data, security, money (skills 7–9)
ProfileStore session-locked saves, server validates every remote,
exactly one `ProcessReceipt`, grant + save before
`PurchaseGranted`, odds shown for paid random items. These three
skills are where AI-generated Roblox code usually breaks — read
them before you ship, not after an exploiter does.

### 7. Launch (skill 11)
Honest icon/thumbnail, age questionnaire answered truthfully,
asset licence audit, private playtest → public, analytics on,
update cadence planned, rollback ready.

## The stack at a glance

| Layer | Tool |
|---|---|
| Editor / agent | Claude Code, Cursor |
| Studio bridge | Official Roblox Studio MCP (built-in) |
| Sync | Rojo |
| Packages | Wally (Pesde is a newer alternative) |
| Toolchain pinning | Rokit |
| Lint / format | Selene / StyLua |
| Types | luau-lsp + sourcemap |
| Data | ProfileStore (ProfileService successor) |
| UI design | Figma + reference images, FigBloxUI/RoImport optional |
| 3D assets | Blender + Blender MCP |
| Design docs | Obsidian vault |
| Framework | Plain modules + bootstrap (Knit is archived — don't start new projects on it; Flamework if you're on roblox-ts) |

## Rules every skill follows

- Server is authority; the client is untrusted, always
- Honest proof: no fake stats, thumbnails show the real game
- Synthetic examples are labelled synthetic
- Human reviews and playtests before publishing
- No copied assets, code or UI from other games

## Who made this

Justin Vaitkus ([@mintvait](https://x.com/mintvait)) — I also build
[Impostro](https://impostro.com), lookalike-domain monitoring.
Fake games and impersonator places are the same problem as phishing
domains: check yours free at
[impostro.com/lookalike-domain-checker](https://impostro.com/lookalike-domain-checker).

New skills and products land in my newsletter first — link in bio.
MIT licence. PRs welcome; keep examples synthetic and claims honest.


## 🖼️ High-CTR thumbnails

![High CTR thumbnails](assets/thumbnails-ctr.png)

Module 07 teaches thumbnail anatomy, reference boards, and prompting
ChatGPT free image generation properly.

## 💰 Price it right

![Price it right](assets/monetization.png)

Module 08 covers gamepass/dev-product pricing, tiers, bundles and
experiments — honestly, no income promises.

## 💬 Community

[![Join our Discord](https://img.shields.io/badge/Join_our_Discord-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/WHJ6qtTfDH)

Get new skills and workflows by email:

[![Free Newsletter](https://img.shields.io/badge/Free_Newsletter-Subscribe-FF6719?style=for-the-badge&logo=substack&logoColor=white)](https://justins-newsletter-b04c9e.beehiiv.com/subscribe)

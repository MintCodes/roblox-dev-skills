# Skill index and routing

34 skills is too many to read in order. This file is the router: find the
task, load one skill, ship. Written for both humans and agents.

## For an agent

1. Match the request to a row in **Route by task**.
2. Load that `SKILL.md` with your skill loader, or read it as text.
3. Follow its `Handoffs` section at the end to pull in neighbours only when
   the task actually crosses into them.
4. If a skill states a Roblox fact that matters, verify it through
   `roblox-docs-retrieval` before writing code.

Do not load all skills. Loading everything wastes context and produces
averaged, hedged output. One skill plus its handoffs is the intended shape.

## Route by task

| I want to... | Skill | Why this one |
|---|---|---|
| Set up a repo, Rojo, Wally, lint, CI | `roblox-project-setup` | Toolchain, folder layout, build commands |
| Connect Claude or Cursor to Studio | `roblox-mcp-workflow` | Studio MCP server, safe inspect-edit-playtest loop |
| Make my AI write Luau my way | `cursor-luau-rules` | Rules files, CLAUDE.md, review checklist |
| Check whether an API still exists | `roblox-docs-retrieval` | Live docs search, deprecation inventory |
| Plan a game before building | `game-loop-design` | Core, session and meta loops, onboarding, economy |
| Write game design docs | `obsidian-game-vault` | Vault structure, notes, decision log |
| Write or review Luau | `luau-scripting` | Typed Luau, architecture, remotes, performance |
| Build a map or level | `roblox-map-building` | Blockout, terrain, streaming, sightlines |
| Physics misbehaves or gets exploited | `roblox-physics-and-ownership` | Ownership, collision groups, Touched |
| Make it playable on phone, pad and console | `roblox-input-and-controls` | Input Action System, focus, touch |
| Ship more than one language | `roblox-localization` | Tables, translators, long strings |
| Turn UI art into Roblox images | `roblox-ui-art-pipeline` | 9-slice, image budgets, Figma export |
| Automate publishing or data from CI | `roblox-open-cloud-automation` | API keys, endpoints, rate limits |
| Add tests or a CI gate | `roblox-testing-and-ci` | TestEZ, Lune, static checks, Actions |
| Player text, reports or a young audience | `roblox-moderation-and-safety` | Filtering, reports, ratings, safe design |
| Run events or update a live game | `roblox-liveops-events` | Cross-server messages, cadence, rollback |
| Set a mood with light | `roblox-lighting-atmosphere` | Lighting technology, Atmosphere, post effects |
| Make a character animation | `roblox-animation` | Editor, tracks, priorities, markers, IK |
| Add particles, beams, trails | `roblox-vfx-particles` | Emitter anatomy, layering, mobile budget |
| Add sound and music | `roblox-sound-design` | SoundGroups, 3D audio, ducking, licensing |
| Make or import a 3D asset | `blender-to-roblox-assets` | Blender to FBX to Studio, triangle budget |
| Design UI that survives phones | `roblox-ui-design` | Scale layout, reference boards, device pass |
| Save player data safely | `datastore-profileservice` | Session locking, migrations, BindToClose |
| Stop exploiters | `anti-exploit-security` | Server authority, remote validation |
| Build combat | `roblox-combat-system` | Hitboxes, cooldowns, server validation |
| Build an inventory or hotbar | `roblox-inventory-system` | Items, stacking, saving, UI |
| Build quests or objectives | `roblox-quest-system` | Objective state, rewards, progression |
| Build player trading | `roblox-trading-system` | Atomic swaps, anti-dupe, anti-scam |
| Build NPCs or enemies | `roblox-npc-ai` | Pathfinding, state machines, budgets |
| Add gamepasses or products | `monetization-gamepasses` | Idempotent receipts, odds, policy |
| Understand retention and funnels | `roblox-analytics-retention` | Events, dashboards, what to fix first |
| Fix frame rate or memory | `roblox-performance-budget` | Profilers, budgets, low-end testing |
| Run a Discord community | `roblox-community-discord` | Webhooks, moderation, events |
| Publish without getting banned | `publishing-launch-checklist` | Dashboard, age rules, licence audit, rollback |

## Route by situation

| Situation | Read first | Then |
|---|---|---|
| Never made a game | `project-setup` | `game-loop-design`, `luau-scripting` |
| Game is fun but ugly | `roblox-ui-design` | `roblox-lighting-atmosphere`, `roblox-vfx-particles` |
| Players leave in the first minute | `game-loop-design` | `roblox-analytics-retention` |
| Data wiped or duped | `datastore-profileservice` | `anti-exploit-security` |
| Exploiters ruining a live game | `anti-exploit-security` | `roblox-combat-system`, `roblox-trading-system` |
| Phone players crash | `roblox-performance-budget` | `roblox-vfx-particles`, `roblox-ui-design` |
| Ready to publish tonight | `publishing-launch-checklist` | `roblox-analytics-retention` |
| Nobody plays it | `roblox-analytics-retention` | `roblox-community-discord`, `game-loop-design` |
| AI keeps inventing APIs | `roblox-docs-retrieval` | `cursor-luau-rules` |

## Disambiguation

These pairs look alike. Pick by the question, not the keyword.

| Question | Skill |
|---|---|
| "How do I structure the whole project?" | `roblox-project-setup` |
| "How do I structure this feature's code?" | `luau-scripting` |
| "The place looks empty and confusing" | `roblox-map-building` |
| "The place looks flat and grey" | `roblox-lighting-atmosphere` |
| "UI is ugly" | `roblox-ui-design` (layout and hierarchy) |
| "UI is unreadable on a phone" | `roblox-ui-design` (Scale, device pass) |
| "Particles look cheap" | `roblox-vfx-particles` (layering, timing) |
| "Frame rate dies during fights" | `roblox-performance-budget` (measure first) |
| "What should the game be?" | `game-loop-design` |
| "Why do players quit?" | `roblox-analytics-retention` |
| "A part flings players or falls through the floor" | `roblox-physics-and-ownership` |
| "The console cannot reach my menu" | `roblox-input-and-controls` |
| "How do I store what the player owns?" | `datastore-profileservice` |
| "How do I stop players duplicating items?" | `roblox-trading-system` and `anti-exploit-security` |

## Reading order for a new build

The dependency order, not the importance order. Each step assumes the one
before it.

1. `game-loop-design` decide what the game is
2. `obsidian-game-vault` write it down
3. `roblox-project-setup` make a repo that syncs
4. `roblox-mcp-workflow` connect the agent
5. `luau-scripting` build the one mechanic
6. `roblox-map-building` give it a place to happen
7. `roblox-physics-and-ownership` make the world behave
8. `roblox-ui-design` make it readable
9. `roblox-input-and-controls` make it playable on every device
10. `datastore-profileservice` make progress survive
11. `anti-exploit-security` close the holes
12. `roblox-performance-budget` prove it runs on a phone
13. `roblox-lighting-atmosphere`, `roblox-vfx-particles`, `roblox-sound-design` make it feel good
14. `roblox-analytics-retention` learn what players do
15. `monetization-gamepasses` only after it is fun
16. `roblox-open-cloud-automation` automate the release
17. `publishing-launch-checklist` ship it
18. `roblox-community-discord` keep it alive

## Negative routing

Do not load these for the following:

- `publishing-launch-checklist` for a game that has no players yet. It is a
  launch checklist, not a design review.
- `monetization-gamepasses` before the core loop is fun. It will tempt you to
  monetise a game nobody wants to play.
- `roblox-performance-budget` before you have a scene worth measuring. There
  is nothing to profile in an empty baseplate.
- `blender-to-roblox-assets` when a Creator Store asset with a clear licence
  would do. Modelling is the slow path.

## Skill dependency map

```
game-loop-design
  └─ obsidian-game-vault
       └─ roblox-project-setup ── roblox-mcp-workflow ── cursor-luau-rules
            ├─ luau-scripting
            │    ├─ roblox-combat-system
            │    ├─ roblox-inventory-system ── roblox-trading-system
            │    ├─ roblox-quest-system
            │    └─ roblox-npc-ai
            ├─ roblox-map-building ── roblox-lighting-atmosphere
            ├─ roblox-ui-design
            ├─ roblox-animation ── roblox-vfx-particles ── roblox-sound-design
            ├─ blender-to-roblox-assets
            ├─ datastore-profileservice ── anti-exploit-security
            ├─ roblox-performance-budget
            ├─ roblox-analytics-retention ── roblox-community-discord
            └─ monetization-gamepasses ── publishing-launch-checklist
```

Cross-cutting: `roblox-docs-retrieval` sits above everything. Any factual
claim about the engine goes through it.

## Counts

The validator (`scripts/validate_skills.py`) fails the build when the README
count, this index and the tree disagree. Run it before every push.

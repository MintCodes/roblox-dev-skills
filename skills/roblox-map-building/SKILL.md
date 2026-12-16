---
name: roblox-map-building
description: Use when planning, building, or fixing Roblox maps — layouts, terrain, buildings, obbies, arenas, tycoon plots, spawn flow — with scale, collision, streaming, and performance discipline. Triggers on "Roblox map", "map building", "Terrain Editor", "obby layout", "arena design", "spawn points", "streaming", or "map lags".
license: MIT
---

# Roblox Map Building

A map is gameplay made solid: routes, sightlines, and scale decide
fun before decoration does. Greybox first, prove the flow, then
dress it — pretty maps that play badly get abandoned, not fixed.

## When to use

- New maps: arenas, obbies, simulators, tycoons, roleplay towns,
  horror houses, race tracks, battlegrounds.
- Terrain: islands, mountains, rivers, caves, flat build plots.
- Layout fixes: dead ends, spawn camping, confusing flow, one
  dominant route, players getting lost or stuck.
- Performance passes: part counts, collision, streaming, shadows.
- Spawn, checkpoint, shop, and objective placement.
- Reviewing a map against a rubric before decorating/launch.

## Do NOT use

- For copying another game's map layout or assets. References set
  scale and mood; routes must be your own design.
- For lighting mood — use roblox-lighting-atmosphere once geometry
  and sightlines exist.
- For NPC behaviour — use roblox-npc-ai; maps owe NPCs navigable
  space, which this skill must provide.
- To invent plugin capabilities or free-model safety. Verify every
  toolbox/plugin asset; free models can carry unwanted scripts.
- For monetisation placement strategy beyond physical slots.

## Inputs — collect before building

Ask for, or state your assumptions about, each of these:

1. **Game type and player count** — arena 12v12, obby solo, tycoon
   plots; decides size, spawns, and route redundancy.
2. **Core loop on the map** — where players start, go, fight, buy,
   respawn, and win. Draw it before placing parts.
3. **Scale references** — character height (~5 studs), jump height,
   WalkSpeed, vehicle size; doorways/corridors sized from these.
4. **References** — layout diagrams/photos for flow and mood; note
   what NOT to copy.
5. **Terrain vs parts** — natural landscape, built structures, or
   hybrid; water needed?
6. **Device floor and streaming** — map size in studs, weakest
   device, StreamingEnabled expected?
7. **Art budget** — custom meshes (Blender), native parts, toolbox
   assets (verified), materials/textures available.
8. **Special spaces** — safe zones, shops, boss arena, secrets,
   spectator/lobby areas and their separation rules.

If references are missing, greybox from the loop diagram and label
all decoration decisions as placeholders.

## Core principles

### 1. Scale in studs, tested by walking

- A character is roughly 5 studs tall; standard doorway ~4 wide ×
  7 high feels right, corridors 6–10 wide allow passing/fighting.
  Verify against your rig, WalkSpeed, and jump power.
- Time routes by walking them: spawn-to-objective time is a design
  value, not an accident. Too far = boredom, too near = spawn camp.
- Build at final scale from the greybox. Rescaling a finished map
  breaks jumps, sightlines, and NPC navigation together.

### 2. Routes need choices and loops

- At least two routes between key areas; one chokepoint map is a
  camping map. Loops beat dead ends except for deliberate secrets.
- Sightlines are weapons: long lanes favour ranged, corners favour
  melee/ambush. Place cover by intention, not decoration density.
- Landmarks orient players: one tall/bright/unique feature per zone
  so "meet at the tower" works without a minimap.

### 3. Collision and cost are design

- Static geometry Anchored. Decorative parts: `CanCollide`,
  `CanTouch`, `CanQuery` off where players never interact;
  `CastShadow` off for tiny detail.
- Every part costs rendering/physics/replication. Merge visual
  detail into fewer, larger parts/meshes where possible; repeated
  props should be identical models, not hand-varied part soup.
- Name and group in Models/Folders by zone so streaming, culling,
  and later edits stay manageable.

## Workflow

### Step 1 — Loop diagram and layout sketch

1. Nodes: spawn, objectives, shops, danger, safe, secrets. Edges:
   routes with intended travel times and risk.
2. Sketch top-down at stud scale (paper, Figma, or Studio greybox
   floor plan). Mark chokepoints, lanes, landmarks, verticality.
3. Decide map bounds and how players read them: walls, cliffs,
   water, void, invisible barriers only as last resort (visible
   bounds feel fair; invisible walls feel broken).

### Step 2 — Greybox

1. Block floors, walls, ramps, platforms in plain parts at final
   scale. No materials, no decoration, no lighting mood yet.
2. Place SpawnLocations, checkpoints, objective markers.
3. Play it: every route, every jump, spawn-to-objective timing,
   worst-case fights. Fix flow now — greybox changes are cheap.
4. Invite a fresh tester if possible; builders cannot see their
   own confusing corners.

### Step 3 — Terrain (where natural landscape fits)

1. Studio Terrain Editor: generate/sculpt with brushes; terrain is
   4×4×4 stud voxels with materials (Grass, Rock, Sand, Snow,
   Water, etc.). Import heightmap/colormap for large landscapes.
2. Scripted terrain: `workspace.Terrain:FillBlock / FillBall /
   FillCylinder` with CFrame, size, material; `Clear()` to reset.
   Bulk voxel work via ReadVoxels/WriteVoxels in chunks.
3. Water: material Water plus Terrain properties `WaterColor`,
   `WaterTransparency`, `WaterReflectance`, `WaterWaveSize`,
   `WaterWaveSpeed`. Decide swim depth, shore slope, exit points —
   players stuck in water with no bank is a classic soft-lock.
4. Paint materials by slope/height logic: rock on cliffs, grass on
   flats, sand at shores. Animated grass renders on Grass material.
5. Keep terrain thick enough; thin shells show gaps and confuse
   pathfinding. Flatten pads where buildings/plots will sit.

### Step 4 — Structures and props

1. Build modularly: wall/floor/roof/door pieces reused across
   buildings; vary colour/material/props for variety, not geometry
   chaos.
2. Materials via `Enum.Material` and colour; custom looks via
   MaterialVariant/SurfaceAppearance where budget allows. Check
   current Studio property names before scripting them.
3. Meshes from Blender for hero props/organic shapes; parts for
   architecture players collide with precisely. Verify mesh
   collision fidelity — pretty mesh, wrong hitbox, angry players.
4. Toolbox/free models: inspect every script inside before use,
   or strip scripts entirely. Never ship unexamined free models.
5. Interactive props get clear affordance: doors that look openable,
   buttons that look pressable, hazards that look dangerous.

### Step 5 — Spawns, flow, and fairness

1. SpawnLocations: enough for player count, spread so respawn is
   not a firing line, `Neutral`/team settings deliberate, force
   field duration considered.
2. Anti-camp: multiple exits, cover near spawn, spawn protection
   or safe-zone rules where genre expects them.
3. Checkpoints (obby): frequent enough to respect time, placed
   after hard sections, respawn facing the next challenge.
4. Shops/objectives on natural routes, not hidden behind the map;
   secrets off routes, rewarding exploration without hiding
   essentials.

### Step 6 — Navigation and interaction audit

1. Walk every route as a player; then check NPC pathfinding space:
   door widths, stair slopes, jump gaps vs AgentRadius/Height
   (roblox-npc-ai). Pathfinding links/modifiers where jumps or
   doors need help — verify current API in Creator Hub docs.
2. Raycast/query audit: decorative CanQuery off so weapons and
   abilities do not hit invisible-feeling detail.
3. Stuck spots: corners, under stairs, between props. Test jumping
   into every crevice a player will find in week one.

### Step 7 — Performance and streaming pass

1. Count parts/instances per zone; find the densest view and test
   frame time there on the floor device.
2. `Workspace.StreamingEnabled` for large maps: content streams by
   distance; group Models logically so streaming units make sense,
   and test that gameplay-critical objects exist when needed.
   Small arena maps may not need streaming at all.
3. Shadows: tiny detail CastShadow off; huge shadow-casting
   decoration reconsidered under your lighting style.
4. Anchored static geometry; unanchored physics props only where
   movement is gameplay, with cleanup/respawn rules.
5. Final playtest at max player count (or bots/testers): flow,
   camping, lag, confusion points logged and fixed or accepted.

## Decision tables

### Terrain, parts, or meshes?

| Need | Choice |
|---|---|
| Hills, islands, rivers, caves | Terrain |
| Buildings, arenas, obby platforms | Parts (precise collision) |
| Trees, statues, vehicles, hero props | Meshes/models |
| Flat tycoon/simulator plots | Parts or flattened terrain pads |
| Destructible cover | Parts with health/script rules |

### Map size sanity (starting points, tune by loop)

| Type | Footprint guide | Why |
|---|---|---|
| Small arena | ~200×200 studs | Fast contact, readable lanes |
| Obby stage | Linear, checkpoint every ~30–60s | Respect player time |
| Tycoon | Plot + shared hub | Personal space + social centre |
| Open world | Streaming + landmarks essential | Travel time is content or boredom |

These are starting points from scale reasoning, not statistics.

## 100-point rubric

Score the map; below 70 means rework, not decoration.

| Area | Points | Full marks look like |
|---|---:|---|
| Flow & routes | 20 | Choices, loops, no dominant camp route |
| Scale & movement | 15 | Doors/jumps/travel times feel right |
| Readability & landmarks | 15 | New players orient without help |
| Fairness (spawns/sightlines) | 15 | No spawn traps, cover by intention |
| Visual coherence | 15 | Materials/props form one place |
| Navigation & stuck-proofing | 10 | Players and NPCs traverse cleanly |
| Performance & streaming | 10 | Densest view holds on floor device |
| **Total** | **100** | |

## Templates

### Short template — zone spec (one per zone)

```markdown
# Zone: <name>
Purpose in loop: <spawn/objective/shop/danger/secret>
Size: <studs>  Routes in/out: <list + travel times>
Landmark: <feature>  Sightlines: <lanes/cover intent>
Spawns/checkpoints: <placement>  NPC navigable: yes/no/how
Part count: <n>  Densest view tested: <device/result>
```

### Full template — map sheet

```markdown
# Map Sheet — <game>
## Loop diagram and layout sketch (link/image)
## Scale constants: rig height, WalkSpeed, jump, door/corridor sizes
## Zones table (short template per zone)
## Terrain plan: materials, water rules, building pads
## Fairness rules: spawn protection, anti-camp, bounds readability
## Performance: streaming decision, part budgets per zone
## Playtest log: date, testers, confusion/camp/lag points, fixes
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: one-lane arena

A fictional arena had a single central lane; first team to hold it
spawn-camped forever. Greybox fix: two side loops with cover and a
second spawn exit. Decoration untouched. Rubric 57 → 83.

### Example B — synthetic: beautiful island, stuck players

A fictional terrain island had steep shores everywhere; swimmers
could not climb out. Fix: graded beaches at three landing points,
flattened building pads, landmark lighthouse. Terrain sculpting,
not scripts, solved it.

## Failure modes

- **Decorating before greybox** — pretty, unplayable, expensive fix.
- **One route everywhere** — camping and boredom by design.
- **Scale by eye** — doors too small, jumps impossible, travel dull.
- **Invisible walls** where visible bounds should teach limits.
- **Free-model scripts** shipped unexamined.
- **Part soup** — thousands of tiny colliding shadow-casters.
- **Water with no exit**, stairs NPCs cannot climb, stuck crevices.
- **Testing alone at spawn** instead of max players, densest view.

## Prompt snippets

```text
"Here is our game type, player count, and loop. Draw the node/route
diagram with travel times and chokepoints before any building."
```

```text
"Greybox spec for this arena: zones, sizes in studs, routes, cover,
landmarks, spawns. No decoration yet."
```

```text
"Audit this map description against the rubric. Flag camping
routes, scale risks, stuck spots, and perf hotspots by zone."
```

```text
"Performance pass plan: part budgets, collision/shadow cuts,
streaming decision, densest-view test procedure."
```

## Metrics to track

- Rubric score per map, before/after playtest.
- Spawn-to-objective travel time per route vs design target.
- Part/instance count per zone; densest-view frame time.
- Confusion/camp/stuck reports per playtest, closed vs open.
- New-player time to first objective without help.

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio build tools, Terrain Editor, playtest, device
  emulator; Explorer organisation by zone.
- Blender for hero meshes (see blender-to-roblox-assets if present).
- Heightmap/colormap sources for large terrain, licence-checked.
- Developer Console/microprofiler for densest-view cost.

## Guardrails

- Never copy another game's map or ship unexamined free models.
- Never invent plugin features, asset safety, or performance stats.
- Bounds and hazards must read honestly; no invisible punishment.
- Accessibility: colour alone never marks routes/danger; jumps
  should not demand frame-perfect input unless genre promises it.
- Spawn fairness is a launch blocker, not polish.

## Checklist

- [ ] Loop diagram, routes, travel times written before building
- [ ] Greyboxed at final scale and played before decoration
- [ ] Two+ routes between key areas; loops over dead ends
- [ ] Landmark per zone; bounds readable without invisible walls
- [ ] Terrain materials/water exits/building pads deliberate
- [ ] Modular structures; free models script-inspected or stripped
- [ ] Spawns/checkpoints fair, spread, facing next challenge
- [ ] NPC navigation space checked (doors, stairs, gaps)
- [ ] Decorative collision/query/shadow flags set deliberately
- [ ] Streaming decision made; densest view tested on floor device
- [ ] Max-player playtest logged; rubric scored

## Ask first

- Before enlarging the map (streaming/perf/travel consequences).
- Before buying asset packs or commissioning meshes.
- Before removing routes/zones players already know.
- If references point at a specific existing game: confirm
  inspiration boundaries before building anything close to it.

## Edge cases

- **Vertical maps** — fall damage/respawn rules, lift/teleport
  clarity, sightlines from above dominating below.
- **Vehicles** — road widths, turning radii, terrain slope limits.
- **Destructible maps** — routes must survive destruction; reset
  rules between rounds.
- **Lobby + game separation** — teleport/streaming boundaries and
  what players see while waiting.

## Handoffs

- To **roblox-lighting-atmosphere**: sightlines, hero views, states.
- To **roblox-npc-ai**: navigable space, patrol routes, spawn zones.
- To **roblox-sound-design**: zone boundaries for ambience/music.
- To gameplay/Luau work: spawn/checkpoint/objective instance names.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-map-building/SKILL.md
```

Keep the map sheet and layout sketches in your project vault, not
inside the skill. Update values per game; keep the workflow.

## FAQ

**Greybox really first?**
Yes. Flow fixes cost minutes in greybox and days after decoration.

**Terrain or parts for my island?**
Terrain for land/water, parts for buildings/precise gameplay,
meshes for hero props. Most good maps mix all three.

**When do I need streaming?**
Large maps where loading everything hurts memory/start time.
Small arenas usually do not; test, do not assume.

**Why do players get lost?**
No landmarks, identical corridors, or objectives off natural
routes. Fix orientation before adding signs everywhere.

---
name: roblox-npc-ai
description: Use when building or fixing Roblox NPCs and enemy AI — patrol, chase, attack, flee, follow, shopkeepers, bosses — with PathfindingService, state machines, perception, and performance for many NPCs. Triggers on "Roblox NPC", "enemy AI", "PathfindingService", "NPC chase", "pathfinding", "NPC stuck", or "boss AI".
license: MIT
---

# Roblox NPC AI

NPCs that feel alive are mostly state machines with good manners:
perceive honestly, move reliably, fail gracefully. Pathfinding
plans the route; your script still has to walk it.

## When to use

- Enemies: patrol, chase, attack, flee, return home, boss phases.
- Friendly NPCs: shopkeepers, quest givers, followers, pets,
  ambient townsfolk, guards.
- Movement fixes: stuck on walls, jitter, falling off paths,
  never reaching targets, pathfinding around doors/stairs.
- Perception: sight range/cone, line of sight, hearing, aggro and
  de-aggro rules, target selection among players.
- Scaling: many NPCs without server frame collapse.
- Spawning, respawning, pooling, and cleanup of NPCs.

## Do NOT use

- For player character controls or anti-exploit validation; NPC
  damage/aggro decisions still belong on the server.
- For copying another game's enemy designs/behaviour wholesale.
  References set feel; behaviour must fit your game.
- For dialogue writing or quest design beyond interaction hooks.
- To invent PathfindingService features. Verify agent parameters,
  modifiers, and links against current Creator Hub docs.
- For animation authoring — use roblox-animation for clip sets.

## Inputs — collect before scripting

Ask for, or state your assumptions about, each of these:

1. **NPC roster** — each type: role, count alive at once, rig
   (Humanoid R6/R15 or AnimationController custom), size/speed.
2. **Behaviour list** — states each type needs (idle, patrol,
   chase, attack, flee, return, dead) and transition triggers.
3. **Perception** — sight range, vision cone, hearing radius,
   line-of-sight required? Memory: how long after losing sight?
4. **Combat rules** — attack range/cooldown/damage, telegraphs,
   who validates hits (server), difficulty intent.
5. **Map navigability** — doors, stairs, jumps, water, lifts;
   agent radius/height the map was built for.
6. **Targeting** — nearest, lowest health, first aggro, threat
   table; what happens when target dies/leaves/hides.
7. **Performance ceiling** — max NPCs, server frame budget,
   cosmetic vs gameplay NPC split.
8. **Failure behaviour** — unreachable target, blocked path, NPC
   knocked off map: teleport, give up, despawn, return home?

If behaviour is vague ("make it smart"), write the state table
first and label numbers as playtest placeholders.

## Core principles

### 1. State machine, not spaghetti

- One current state per NPC, explicit transitions, entry/exit
  actions (start/stop animations, sounds, timers).
- Every state answers: what do I do, what makes me leave, what if
  my target vanishes mid-state?
- Timers and perception run on ticks (e.g. 0.1–0.5s), not every
  frame for every NPC. Frame loops are for movement smoothing only.

### 2. MoveTo is steering, pathfinding is planning

- `Humanoid:MoveTo(position)` walks in a straight line. Walls win.
- `PathfindingService:CreatePath(agentParams)` → `path:ComputeAsync
  (start, goal)` (yields; wrap in pcall) → check
  `path.Status == Enum.PathStatus.Success` → walk
  `path:GetWaypoints()`, `Humanoid:MoveTo` each, wait
  `MoveToFinished`, jump when `waypoint.Action ==
  Enum.PathWaypointAction.Jump`.
- Agent params describe the body: `AgentRadius`, `AgentHeight`,
  `AgentCanJump`, `AgentCanClimb`, `WaypointSpacing`, plus costs/
  modifiers where supported. Wrong radius = paths through walls
  or no path through doors.
- `path.Blocked` fires when the world changes under a computed
  path; recompute if the blocked waypoint is still ahead.

### 3. Server owns gameplay NPCs

- Health, damage, aggro, and rewards: server Scripts. Clients may
  animate cosmetic crowds, never decide outcomes.
- `HumanoidRootPart:SetNetworkOwner(nil)` on the server so NPC
  physics is server-simulated: stops stutter from ownership
  handoffs and exploiters dragging NPCs around.
- Nothing in the rig Anchored (especially HumanoidRootPart) or the
  NPC will never move however good the path is. PrimaryPart set.

## Workflow

### Step 1 — Behaviour table

1. Per NPC type: states, transitions, perception values, combat
   values, home/leash rules, failure behaviour (template below).
2. Define aggro/de-aggro hysteresis: aggro at 40 studs, drop at
   70 or after 5s unseen — one threshold flaps at the boundary.
3. Decide fairness: telegraphs before big attacks, reaction delay
   after spotting player, no perfect tracking through walls.

### Step 2 — Rig and setup

1. Humanoid rig for walk/jump/climb NPCs; AnimationController +
   Animator for turrets, floaters, simple movers moved by
   constraints/CFrames.
2. Unanchor all parts, set PrimaryPart, WalkSpeed, health,
   collision groups so NPCs do not shove each other/player unfairly.
3. Load animation tracks once (roblox-animation priorities: idle
   Idle, walk Movement, attack Action); state changes play/stop.
4. Name/attribute NPCs by type and id for debugging and cleanup.

### Step 3 — Perception

1. Cheap checks first: distance to candidates, then vision cone
   (dot product of look vector vs direction), then line-of-sight
   `workspace:Raycast` with filter excluding the NPC itself.
2. Tick perception at intervals, staggered across NPCs so 50 NPCs
   do not raycast on the same frame.
3. Memory: last known position + expiry. Chase the memory, search
   briefly, then return home — instant amnesia and psychic tracking
   both feel broken.
4. Hearing/events: damage taken aggros attacker; loud actions can
   emit an aggro event with radius. Keep rules explainable.

### Step 4 — Movement and pathfinding

```lua
local PathfindingService = game:GetService("PathfindingService")
local path = PathfindingService:CreatePath({
	AgentRadius = 2, AgentHeight = 5,
	AgentCanJump = true, WaypointSpacing = 4,
})
local function walkTo(humanoid, root, goal)
	local ok = pcall(function() path:ComputeAsync(root.Position, goal) end)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return false -- fallback: direct MoveTo, new goal, or give up
	end
	for _, waypoint in ipairs(path:GetWaypoints()) do
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			humanoid.Jump = true
		end
		humanoid:MoveTo(waypoint.Position)
		if not humanoid.MoveToFinished:Wait() then
			return false -- timed out / stuck; caller decides recovery
		end
	end
	return true
end
```

- Reuse one Path object per NPC/agent type; ComputeAsync yields, so
  never call it every frame for every NPC.
- Chasing moving targets: recompute when target moved several
  studs since last compute or on a 0.5–1s cadence; skip pathfinding
  and MoveTo directly when line of sight is clear and close.
- Stuck detection: position barely changed while state says moving
  → jump, recompute, sidestep, or teleport as last resort (logged).
- Respect path limits: very long routes need intermediate goals;
  check current distance/node limits in Creator Hub docs.

### Step 5 — Combat and interaction

1. Attack state: face target, range check, wind-up telegraph
   (animation marker from roblox-animation), server-validated hit,
   cooldown, recovery. NPCs that instant-hit on contact feel unfair.
2. Cooldowns and attack tokens: in groups, limit simultaneous
   attackers so players are pressured, not deleted.
3. Friendly interaction: proximity prompt/dialogue hook, face the
   player, idle animation; never block doorways with shopkeepers.
4. Flee/low-health and boss phases are states with their own
   perception/combat values, not flags sprinkled through chase code.

### Step 6 — Spawning, pooling, scaling

1. Spawn points/zones with caps per zone; respawn timers; cleanup
   on death (corpse, loot, despawn) and on player leaving.
2. Pool reusable NPCs where counts are high; reset health, state,
   aggro, position on reuse. Destroy is fine at low counts.
3. Scale tactics: perception ticks staggered, path recomputes
   budgeted per second, distant NPCs tick slower or sleep until a
   player is near, cosmetic crowds client-side.
4. Profile with max NPCs + max players; server frame time is the
   budget that matters.

### Step 7 — Playtest the manners

1. Kite enemies around corners, doors, stairs, water, ledges.
2. Break line of sight; check memory/search/return behaviour.
3. Block a path mid-walk (close door, drop crate); Blocked/recompute.
4. Kill target mid-chase; player leaves; NPC knocked off map.
5. Group fight fairness: telegraphs readable, attackers capped.

## Decision tables

### Humanoid or AnimationController?

| NPC | Rig |
|---|---|
| Walks, jumps, climbs, pathfinds | Humanoid + Animator |
| Turret, floater, door, statue | AnimationController + Animator |
| Huge crowd, cosmetic only | Client-side simple movers |
| Boss with phases | Humanoid (or custom) + state machine |

### Direct MoveTo or pathfind?

| Situation | Choice |
|---|---|
| Clear line of sight, close | MoveTo target directly |
| Walls/doors/stairs between | PathfindingService |
| Patrol between known points | Pathfind per leg, cache route |
| Target far across map | Intermediate goals + pathfind |

### When path fails

| Failure | Recovery |
|---|---|
| NoPath to target | Last known position, then return home |
| Blocked ahead | Recompute once; else sidestep/give up |
| MoveToFinished timeout | Jump + recompute; log stuck spot |
| Knocked off map | Teleport home or despawn/respawn |

## 100-point rubric

Score each NPC type; below 70 means rework, not tuning.

| Area | Points | Full marks look like |
|---|---:|---|
| State behaviour | 20 | Transitions clean, no dead states |
| Perception fairness | 15 | Sees honestly, memory believable |
| Movement reliability | 20 | Paths, doors, stairs, stuck recovery |
| Combat/interaction feel | 15 | Telegraphs, cooldowns, group manners |
| Animation/sound sync | 10 | States read visually and audibly |
| Scaling & performance | 10 | Max count holds server frame |
| Spawning & cleanup | 10 | Caps, respawn, pooling, no leaks |
| **Total** | **100** | |

## Templates

### Short template — NPC spec (one per type)

```markdown
# NPC: <name/type>   Count alive: <n>   Rig: Humanoid R15
States: idle/patrol/chase/attack/flee/return/dead
Perception: sight <studs/cone/LoS>, hearing <studs>, memory <s>
Movement: WalkSpeed <x>, AgentRadius/Height <x>, can jump/climb
Combat: range/cooldown/damage/telegraph; group attacker cap
Home/leash: <rules>   Failure: NoPath/blocked/stuck/off-map plan
Animations: idle/walk/attack/hurt/death ids; sounds per state
```

### Full template — AI sheet

```markdown
# AI Sheet — <game>
## Roster table (short template per type)
## Shared systems: perception tick, path budget, targeting rules
## Map requirements: door widths, stairs, links/modifiers, spawn zones
## Scaling: max NPCs, sleep distance, pooling, client/server split
## Playtest log: kiting, LoS breaks, blocked paths, group fights, fixes
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: guard who stared at walls

A fictional guard used MoveTo straight at players and hugged every
wall. Fix: PathfindingService with AgentRadius matched to door
widths, Blocked recompute, direct MoveTo only with clear LoS.
Same rig and animations; movement reliability 40 → 90 in rubric.

### Example B — synthetic: psychic wolves

A fictional wolf pack tracked players through mountains forever.
Fix: sight cone + LoS raycast, last-known-position memory with 4s
expiry, leash return home. Players could finally escape by
breaking line of sight, as the design promised.

## Failure modes

- **MoveTo-only chasing** — wall-hugging NPCs.
- **ComputeAsync every frame** for every NPC — server melts.
- **Anchored root part** — perfect path, zero movement.
- **Client-owned physics** — stutter and exploiter-dragged NPCs.
- **Psychic perception** — aggro through walls, infinite memory.
- **No stuck recovery** — one crate ends a boss fight.
- **Instant contact damage** with no telegraph or cooldown.
- **Uncapped group attacks** — surrounded = deleted, not challenged.

## Prompt snippets

```text
"Here is our NPC roster and map. Write state tables, perception
values, and failure behaviour per type before any code."
```

```text
"Write the Luau state machine for this enemy: patrol/chase/attack/
return, perception tick, pathfinding with Blocked recovery."
```

```text
"Audit this NPC script against the rubric: state leaks, path
recompute rate, perception cost, network ownership, cleanup."
```

```text
"We need 60 NPCs alive. Design tick staggering, path budgets,
sleep distance, and pooling so server frame holds."
```

## Metrics to track

- Rubric score per NPC type, before/after playtest.
- Path computes per second at max NPC count vs budget.
- Stuck/NoPath recoveries logged per session, by map location.
- Server frame time at max NPCs + max players.
- Player deaths to untelegraphed attacks (target: zero by design).

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio playtest, Explorer rig inspection, Developer
  Console/microprofiler for server cost.
- PathfindingService with agent params; visualise waypoints in
  Studio during development (remove/disable for launch).
- RaycastParams filters for line-of-sight checks.
- Animation/sound sheets from roblox-animation/roblox-sound-design.

## Guardrails

- Server validates damage, aggro rewards, and loot; never trust
  client-reported NPC hits.
- Perception must be honest and explainable to players.
- Telegraph dangerous attacks; difficulty from decisions, not
  invisible instant damage.
- Never invent API features; verify modifiers/links/limits in docs.
- NPCs must not soft-lock progression: unreachable quest NPCs and
  immortal blockers are launch blockers.

## Checklist

- [ ] State table per NPC type, transitions and failure plans
- [ ] Rig unanchored, PrimaryPart set, network owner = server
- [ ] Perception: distance/cone/LoS/memory, ticked and staggered
- [ ] Pathfinding: agent params match body and map doors
- [ ] Blocked/stuck/NoPath recovery implemented and logged
- [ ] Chase recompute cadence budgeted; direct MoveTo when clear
- [ ] Combat telegraphs, cooldowns, group attacker caps
- [ ] Animation/sound per state, marker-synced attacks
- [ ] Spawn caps, respawn, pooling/cleanup, sleep when far
- [ ] Max-count profile; kiting/LoS/blocked playtests passed
- [ ] Rubric scored; deductions fixed or explicitly accepted

## Ask first

- Before raising max NPC counts (server cost, difficulty).
- Before difficulty changes: perception, damage, group caps.
- Before client-side NPC simulation for gameplay-relevant NPCs.
- If references point at a specific existing game: confirm
  inspiration boundaries before mimicking its enemies.

## Edge cases

- **Target dies/leaves mid-chase** — drop aggro, return or re-target
  by rule, never chase a corpse across the map.
- **Doors/lifts** — path links, wait states, or NPC-usable doors;
  test both directions.
- **Water/ledges** — swim/fall states or leash prevents suicide.
- **Player hiding in safe zone** — de-aggro at boundary, no camping
  the exit forever.

## Handoffs

- To **roblox-map-building**: door/stair sizes, patrol routes,
  spawn zones, stuck spots found in testing.
- To **roblox-animation**: clip set, priorities, attack markers.
- To **roblox-sound-design**: aggro/attack/death cues, rolloff.
- To gameplay/Luau work: damage validation, loot, quest hooks.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-npc-ai/SKILL.md
```

Keep the AI sheet in your project vault, not inside the skill.
Update values per game; keep the workflow.

## FAQ

**Why does my NPC compute a path but never move?**
Check Anchored parts first, then MoveToFinished waits in the
waypoint loop, then network ownership and WalkSpeed.

**How often should chasing NPCs recompute paths?**
When the target moved several studs or every 0.5–1s, whichever
your budget allows — never every frame for every NPC.

**How do I stop NPCs seeing through walls?**
Distance + vision cone + line-of-sight raycast, plus memory expiry
so losing sight actually matters.

**Humanoid or AnimationController?**
Humanoid for walking/pathfinding bodies; AnimationController for
turrets, floaters, and props that do not need Humanoid physics.

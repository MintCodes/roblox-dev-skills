---
name: roblox-combat-system
description: "Use when building or fixing Roblox combat: melee/ranged abilities, hitboxes, damage, cooldowns, RemoteEvent attack requests, server hit validation, lag compensation limits, i-frames, knockback, status effects, and anti-aimbot sanity checks. Triggers: 'combat system', 'hitbox', 'damage not registering', 'sword swing', 'ability cooldown', 'aimbot exploit', 'server authoritative combat', 'M1 combo'."
license: MIT
---

# Roblox Combat System (server-authoritative)

## Purpose

Build combat that feels responsive on the client and is decided on the
server. The client predicts animation, sound, camera shake, and swing
effects; the server alone decides whether a hit landed, how much damage it
did, whether a cooldown had elapsed, and whether a target dies.

The core mental model, in one sentence: **the client sends an intent
("I swung ability X toward direction D at time T"), never an outcome
("I hit player Y for 50 damage") — the server re-derives the outcome
from state it owns.**

## When to use

- Designing melee combos (M1 chains), abilities, projectiles, or hitscan.
- Debugging hits that do not register, register through walls, or double-hit.
- Adding cooldowns, stamina/energy costs, i-frames, blocking, parrying.
- Hardening combat against exploiters: infinite range, no cooldown,
  aimbot, speed/teleport into range, forged damage values.
- Balancing damage falloff, hitbox size, swing timing, knockback.
- Reviewing a PR that touches damage, Humanoid health, or attack remotes.

## When NOT to use

- Purely cosmetic effects with no gameplay outcome (emotes, trails).
- NPC AI decision-making itself — this skill covers how an NPC's attack
  resolves, not how it chooses targets or pathfinds.
- Movement systems (dash, double jump) except where they grant i-frames
  or interact with hit validation.
- Data persistence of kills/wins — hand off to `datastore-profileservice`.
- Matchmaking, rounds, or win conditions — see `game-loop-design`.
- Client-side-only minigames where cheating harms nobody and nothing
  persists; do not over-engineer, but say so explicitly.

## Inputs to gather first

Ask or inspect before writing code:

1. **Combat type**: melee, hitscan, projectile, AoE, or a mix? PvP, PvE,
   or both? Friendly fire on or off?
2. **Weapon/ability definitions**: damage, range, arc, cooldown, windup,
   active frames, recovery, stamina cost — where do they live? (They must
   be server-readable config, not client-only values.)
3. **Character model**: default Humanoid rig (R6/R15) or custom? Are
   hitboxes character parts or a dedicated invisible hitbox part?
4. **Latency expectation**: mostly same-region players or global? This
   decides how much lag compensation, if any, is defensible.
5. **Death/respawn rules**: respawn time, spawn protection, kill credit,
   assist credit, loot drop on death.
6. **Existing remotes**: what attack RemoteEvents exist, what arguments
   do clients currently send, and does any handler trust them?
7. **Animation set**: swing animations with markers, or code-timed swings?
   Animation markers fire on the client — they are presentation, not proof.
8. **Anti-exploit posture**: kick, flag, silently reject, or log-only for
   impossible attacks? Who reviews the logs?

If inputs 1–2 are unknown, stop and ask. A hitbox written before damage,
range, and cooldown are defined will be rewritten.

## Core rules (non-negotiable)

1. **Server authority on outcomes.** Damage, death, cooldowns, stamina,
   status effects, and kill credit are computed and applied on the server.
   The client never sends a damage number, a target's new health, or
   "this hit connected" as a fact to accept.
2. **Validate every attack request**: attacker alive, ability owned/
   equipped, cooldown elapsed by *server* clock, stamina sufficient,
   attacker not stunned/dead/spectating, request rate within limits.
   Reject silently or with a generic failure — do not tell an exploiter
   which check failed.
3. **Server-side hit detection.** Melee: spatial query
   (`workspace:GetPartBoundsInBox` / `GetPartsInPart` with
   `OverlapParams`) around the attacker's server-known position and facing.
   Hitscan: server raycast (`workspace:Raycast` with `RaycastParams`).
   Projectiles: server-simulated or server-stepped, not client-owned
   physics trusted on contact.
4. **Sanity-check geometry.** Target within max range plus a small,
   documented tolerance; angle between attacker facing and target within
   the ability arc plus tolerance; line of sight raycast for ranged.
   Tolerances exist for latency, not as a second, larger hitbox.
5. **One hit per swing per target.** Track a swing id and a hit set;
   a target already hit by this swing cannot be hit again by the same
   swing, however many parts overlap.
6. **Cooldowns are server timestamps.** Store `nextReadyAt` per player per
   ability using `os.clock()`/`workspace:GetServerTimeNow()`. Client
   cooldown UI is a countdown display, never the gate.
7. **Never trust client time, position, or direction blindly.** Use the
   server's view of the character. A client-supplied aim direction is a
   hint to validate (normalise it, clamp pitch, check it against facing),
   not a fact.
8. **Rate-limit remotes.** An attack remote fired 200 times a second is
   either a bug or an exploit; cap accepted requests per player and drop
   the excess without yielding the handler.

## Workflow

### 1. Define abilities as data

- One server-readable config module: id, damage, range, arc degrees,
  cooldown, windup, active duration, recovery, stamina cost, knockback,
  status effect, falloff curve if ranged.
- Balance changes edit data, not handler code.
- The client may read a replicated copy for UI/animation timing; the
  server copy is the one that decides.

### 2. Design the attack state machine

States per player: `Idle → Windup → Active → Recovery → Idle`, with
`Stunned`, `Blocking`, `Dead` as interrupt states. Define which
transitions each state allows (can you dash out of recovery? block during
windup?). Most combat bugs are undefined transitions, not math errors.

### 3. Client: intent + prediction

- On input, play animation/sound/effects immediately (prediction).
- Fire one RemoteEvent: ability id, aim direction (Vector3), and a
  client swing counter. Nothing else — no target, no damage.
- Use `UnreliableRemoteEvent` only for high-frequency cosmetic streams
  (e.g. aim updates); attack intents that must not be lost use a normal
  RemoteEvent. Know the difference before choosing.
- Show predicted hit feedback (hitmarker) only as prediction; correct it
  when the server result arrives if the design needs certainty.

### 4. Server: validate, then resolve

- Check alive/equipped/cooldown/stamina/state. Deduct cost, set cooldown,
  enter Windup — all before any yield.
- After windup (server-timed), run hit detection once (or per active
  tick for lingering AoE) from server character position/facing.
- For each valid target: apply falloff, armour/resistance, blocking
  reduction, i-frame check; apply damage via your damage function (not
  raw `Humanoid:TakeDamage` scattered everywhere — one funnel).
- Broadcast results (damage numbers, hit effects, death) to relevant
  clients; the attacker gets confirmation, bystanders get effects.

### 5. Damage funnel

One server function `ApplyDamage(source, target, amount, tags)` handles:
i-frames, spawn protection, friendly-fire rules, resistance, kill credit
(last hitter, assist window), death handling, and logging. Every ability,
projectile, trap, and fall-damage path goes through it.

### 6. Status effects

- Server-owned table per character: effect id, stacks, expiry (server
  time), source. Tick on a server loop or heartbeat accumulator.
- Define stacking rules per effect (refresh, stack to cap, independent).
- Replicate a summary (icon + remaining time) to clients for UI; clients
  never decide expiry.

### 7. Knockback and physics

- Server applies impulse (`AssemblyLinearVelocity` change or
  `ApplyImpulse`) with mass-aware magnitude; clamp total velocity.
- Expect client-owned character physics to fight you: characters are
  network-owned by their player by default, so validate resulting
  positions rather than assuming the impulse fully landed. Do not build
  mechanics that require pixel-exact knockback on other players.

### 8. Test like an exploiter and like a laggy player

- Studio: two-player test (Test tab, local server), one client throttled.
- Forged requests: fire the attack remote with no cooldown, huge range
  claims, while dead, while stunned — all must be rejected.
- Wall test: target behind cover must not be hit by melee arc or hitscan.
- Double-hit test: overlapping parts, laggy re-fire — one hit per swing.

## Decision tables

### Hit detection method

| Combat type | Server method | Notes |
|---|---|---|
| Melee swing | `GetPartBoundsInBox` in front of attacker | Arc + range filter after query |
| Hitscan gun | `workspace:Raycast` from server head/origin | LOS is inherent; check origin sanity |
| Slow projectile | Server-stepped part + overlap/raycast per step | Fast projectiles tunnel; raycast the step segment |
| AoE / explosion | `GetPartBoundsInRadius` | Falloff by distance; LOS optional by design |
| Beam / channel | Repeated raycast on server tick | Re-validate range/LOS every tick |

### Client claim → server response

| Client sends | Server does |
|---|---|
| Ability id + aim direction | Validate, resolve from server state |
| Target player + damage | Ignore the design; rewrite the remote |
| "Animation marker fired" | Presentation only; never a hit trigger |
| Cooldown finished | Ignore; server timestamp decides |
| Hit position on target | Hint at most; re-derive with raycast/query |

### Lag compensation posture

| Posture | Feel | Exploit surface |
|---|---|---|
| None (server state only) | Hits can miss moving targets at high ping | Smallest |
| Tolerance window (range/arc slack) | Forgiving melee | Moderate; document the slack |
| Rewind target positions | Best feel for hitscan | Largest; needs position history + strict caps |

Default to tolerance windows for melee and none-or-small for hitscan
unless the team can maintain a rewind system and its anti-cheat checks.

## 100-point quality rubric

Score a combat implementation; below 80 = do not ship.

| Area | Points | Full marks look like |
|---|---|---|
| Server authority | 25 | Client sends intent only; damage/cooldown/death server-decided |
| Request validation | 20 | Alive/equipped/cooldown/stamina/state/rate all checked server-side |
| Hit detection | 15 | Server spatial query/raycast, arc+range+LOS sanity, tolerances documented |
| One-hit-per-swing | 10 | Swing ids + hit sets; no double-hit from part overlap |
| Damage funnel | 10 | Single ApplyDamage: i-frames, FF, resistance, kill credit, logging |
| State machine | 10 | Explicit states/transitions; stun/block/death interrupts defined |
| Feel/prediction | 5 | Client animates instantly, server confirms; no input-eating waits |
| Testing | 5 | Forged-request, wall, lag, and double-hit tests done |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- Server: attack intent handler (skeleton)
local AttackRemote = game.ReplicatedStorage.Remotes.Attack -- RemoteEvent
local ABILITIES = { Slash = { Damage = 12, Range = 7, Arc = 100, Cooldown = 0.45 } }
local nextReady = {} -- [Player][abilityId] = server time

AttackRemote.OnServerEvent:Connect(function(player, abilityId, aimDir)
	local def = ABILITIES[abilityId]
	if not def or typeof(aimDir) ~= "Vector3" then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return end
	local now = os.clock()
	nextReady[player] = nextReady[player] or {}
	if (nextReady[player][abilityId] or 0) > now then return end
	nextReady[player][abilityId] = now + def.Cooldown
	-- hit detection + damage: see full template
end)
```

## Full template (production-shaped)

```lua
-- ServerScriptService/CombatService.lua (ModuleScript, server only)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AttackRemote = ReplicatedStorage.Remotes.Attack
local HitFeedback = ReplicatedStorage.Remotes.HitFeedback

local ABILITIES = {
	Slash = { Damage = 12, Range = 7, Arc = 100, Cooldown = 0.45,
		Windup = 0.12, Stamina = 10, Knockback = 18 },
	Heavy = { Damage = 26, Range = 7.5, Arc = 80, Cooldown = 1.4,
		Windup = 0.35, Stamina = 25, Knockback = 40 },
}
local RANGE_TOLERANCE = 1.5 -- studs of latency slack; documented, not secret
local ARC_TOLERANCE = 15    -- degrees

local state = {} -- [Player] = { nextReady={}, stamina=100, stunnedUntil=0, swing=0 }

local function getState(player)
	state[player] = state[player] or { nextReady = {}, stamina = 100,
		stunnedUntil = 0, swing = 0 }
	return state[player]
end

local function applyDamage(sourcePlayer, targetChar, amount, tags)
	local hum = targetChar:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return 0 end
	if targetChar:GetAttribute("IFramesUntil")
		and os.clock() < targetChar:GetAttribute("IFramesUntil") then
		return 0
	end
	-- Friendly fire, resistance, blocking, kill credit live here, once.
	local dealt = math.max(0, amount)
	hum:TakeDamage(dealt)
	return dealt
end

local function resolveMelee(player, def)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local st = getState(player)
	st.swing += 1
	local swingId, hitSet = st.swing, {}

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	local size = Vector3.new(def.Range * 2, 6, def.Range * 2)
	local parts = workspace:GetPartBoundsInBox(root.CFrame, size, params)

	for _, part in parts do
		local targetChar = part:FindFirstAncestorOfClass("Model")
		local targetPlayer = targetChar
			and Players:GetPlayerFromCharacter(targetChar)
		if targetChar and not hitSet[targetChar] then
			local tRoot = targetChar:FindFirstChild("HumanoidRootPart")
			if tRoot then
				local offset = tRoot.Position - root.Position
				local dist = offset.Magnitude
				local facing = root.CFrame.LookVector
				local flat = Vector3.new(offset.X, 0, offset.Z)
				local angle = math.deg(math.acos(math.clamp(
					facing:Dot(flat.Unit), -1, 1)))
				if dist <= def.Range + RANGE_TOLERANCE
					and angle <= def.Arc / 2 + ARC_TOLERANCE then
					hitSet[targetChar] = true -- one hit per swing per target
					local dealt = applyDamage(player, targetChar,
						def.Damage, { swing = swingId })
					if dealt > 0 then
						HitFeedback:FireClient(player, targetChar, dealt)
					end
				end
			end
		end
	end
end

local function onAttack(player, abilityId, aimDir)
	-- Validate types first; exploiters send anything.
	if typeof(abilityId) ~= "string" or typeof(aimDir) ~= "Vector3" then return end
	local def = ABILITIES[abilityId]
	if not def then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local st = getState(player)
	local now = os.clock()
	if now < st.stunnedUntil then return end
	if (st.nextReady[abilityId] or 0) > now then return end
	if st.stamina < def.Stamina then return end
	-- Commit cost + cooldown BEFORE any yield.
	st.stamina -= def.Stamina
	st.nextReady[abilityId] = now + def.Cooldown
	task.delay(def.Windup, function()
		-- Re-check alive after windup; attacker may have died mid-swing.
		if player.Parent == Players and hum.Health > 0 then
			resolveMelee(player, def)
		end
	end)
end

local CombatService = {}
function CombatService.Init()
	AttackRemote.OnServerEvent:Connect(onAttack)
	Players.PlayerRemoving:Connect(function(p) state[p] = nil end)
end
return CombatService
```

Notes: aim direction is validated for type but melee facing comes from the
server character; for hitscan, validate the direction against facing and
raycast from a server-known origin. Stamina regeneration, blocking, and
status ticks belong in server loops updating the same state table.

## Synthetic examples (labelled)

### Synthetic example A — the trusted target

*Synthetic, invented for illustration; no real game or player.*
A sword remote accepts `(targetPlayer, damage)` because "the client raycast
already checked". Within a day, exploiters fire it from spawn with damage
9999. Fix: remote carries ability id + aim only; server query decides who
was in the arc and config decides damage.

### Synthetic example B — animation-marker hits

*Synthetic, invented for illustration.*
Hits trigger from a client animation marker, so a modified client fires
the marker 30 times per swing. The server had a cooldown but no swing hit
set, so one swing deleted a boss. Fix: server-timed windup, swing id,
hit set; markers return to playing sounds.

## Failure modes

- **Client-sent damage/target accepted** → instant one-shot exploits.
- **Cooldown only on client** → machine-gun abilities.
- **No hit set** → multi-part overlap or re-fire double/triple hits.
- **Hitbox from client position** → teleport-and-hit from across the map.
- **Tolerance too generous** → hits through walls/behind attacker; players
  call it cheating and they are effectively right.
- **Yield between validation and commit** → duplicate swings pass the
  cooldown check in the same frame.
- **Damage scattered across scripts** → i-frames/FF rules applied in some
  paths, bypassed in others.
- **Trusting `Touched` on client-owned projectiles** → forged contacts.
- **No rate limit on the remote** → server CPU spent rejecting garbage.
- **Knockback assumed exact** → mechanics break under real latency and
  character network ownership.

## Prompt snippets

- "Audit this combat code: does the client send anything beyond intent?
  List every trusted client value with line references and the exploit it
  enables."
- "Convert this Touched-based sword to server spatial-query melee with
  swing ids, hit sets, server cooldowns, and a single damage funnel."
- "Design a state machine for M1 combo + block + parry + stun. Table of
  states, allowed transitions, and what interrupts what."
- "My hits feel late at 120ms ping. Propose tolerance values and what
  exploit surface each adds. Do not propose trusting client hits."

## Metrics to watch

- Attack requests rejected per player per minute (exploit/bug signal).
- Hit rate per ability (landed / swung) — sudden shifts after a patch
  mean hitbox or tolerance regressions.
- Time-to-kill distribution per weapon in real matches, not just DPS math.
- Damage dealt by source tag (ability/projectile/trap) for balance.
- Deaths within spawn-protection window (should be zero).
- Server frame time during peak combat; spatial queries are not free.

Do not invent benchmark hit rates or TTK targets from other games; derive
targets from your own playtests and say what sample they came from.

## Tools

- Roblox Studio Test tab: multi-client local server, network simulation.
- `OverlapParams`/`RaycastParams` visualised with debug hitbox parts in a
  Studio-only build flag.
- Server logs of rejected attacks (player, ability, reason category) with
  rate-limited aggregation, not one line per forged packet.
- A balance spreadsheet generated from the ability config module so data
  and docs cannot drift.

## Guardrails

- Never accept damage, target health, cooldown completion, or hit
  confirmation from a client.
- Never put ability definitions only on the client; server config decides.
- Never punish on a single rejected request — lag produces false
  positives. Flag patterns, review, then act.
- Never widen tolerances to fix feel without re-running wall/behind tests.
- Keep debug hitbox visualisation out of production builds.

## Checklist

- [ ] Client sends intent only (ability id, aim hint, counter)
- [ ] Server validates alive/equipped/cooldown/stamina/state/rate
- [ ] Cost + cooldown committed before any yield
- [ ] Server spatial query/raycast; arc, range, LOS sanity-checked
- [ ] Swing ids + hit sets; one hit per swing per target
- [ ] Single damage funnel: i-frames, FF, resistance, kill credit
- [ ] Status effects server-owned with defined stacking
- [ ] Tolerances documented and wall-tested
- [ ] Forged-request and lag tests passed in multi-client Studio
- [ ] Rejection logging aggregated, not spammable

## Ask first

- Before adding position-rewind lag compensation (large anti-cheat cost).
- Before enabling friendly fire or changing kill-credit rules live.
- Before kick/ban automation based on combat rejection patterns.
- Before changing tolerances on a live competitive mode.

## Edge cases

- **Attacker dies during windup**: define whether the swing completes;
  re-check alive before resolving either way.
- **Target dies mid-AoE tick**: hit set + health check prevent corpse hits
  and double kill credit.
- **Character respawns during status effect**: clear per-character state;
  do not carry stun into the new character unless designed.
- **Tool unequipped mid-swing**: ability ownership re-checked at resolve
  time or explicitly allowed to finish — pick one, document it.
- **Very large characters / scaled rigs**: hitbox size from config, not
  assumed part sizes; test with the largest rig.
- **NaN/infinite aim vectors**: type check is not enough; reject
  non-finite components before normalising.

## Handoffs

- To **anti-exploit-security**: rejection patterns, rate limits, and
  movement validation that combat range checks depend on.
- To **roblox-inventory-system**: weapon ownership/equip state combat reads.
- To **roblox-analytics-retention**: ability usage/hit events worth logging
  (server-side, aggregated, no per-swing spam).

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/roblox-combat-system/SKILL.md`) or reference it from your
project instructions. Keep the ability config module server-readable and
version it with balance changes.

## FAQ

**Can the client do hit detection if the server "verifies"?** Only if
verification re-derives the hit from server state — at which point the
server is doing hit detection and the client result is decoration.

**Why do my hits miss at high ping?** The server resolves against where
targets are now, not where the attacker saw them. Small documented
tolerances help melee; full rewind is a bigger system with real costs.

**RemoteEvent or UnreliableRemoteEvent for attacks?** Normal RemoteEvent
for attack intent (must arrive). Unreliable is for frequent cosmetic
streams where loss is acceptable.

**Humanoid:TakeDamage or Health -= ?** Route both through one damage
funnel; TakeDamage respects ForceField, direct assignment does not —
know which your i-frames use and be consistent.

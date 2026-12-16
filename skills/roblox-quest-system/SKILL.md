---
name: roblox-quest-system
description: "Use when building or fixing Roblox quests: quest state machines, objectives (kill/collect/talk/reach), prerequisites and chains, server-side progress counting, idempotent reward grants, daily/weekly resets, quest log UI replication, and anti-farming. Triggers: 'quest system', 'daily quest', 'quest reward duplicated', 'objective tracking', 'quest chain', 'turn in quest', 'NPC quest giver'."
license: MIT
---

# Roblox Quest System (server-counted progress)

## Purpose

Give players goals with trustworthy progress and exactly-once rewards.
A quest is a small state machine per player; objectives advance only when
server gameplay events say so; rewards grant once, even under remote spam,
rejoins, and server hops.

The core mental model, in one sentence: **the client displays quest state
and requests transitions ("accept", "turn in"); the server owns the state
machine, counts objective events, and grants rewards idempotently.**

## When to use

- Building main quests, side quests, dailies/weeklies, or tutorial steps.
- Fixing duplicated rewards, progress resetting, or quests stuck active.
- Adding prerequisites, chains, branching choices, or repeatable quests.
- Designing objective types: kill, collect, talk, reach, craft, survive.
- Reviewing any remote named AcceptQuest / TurnIn / ClaimReward.

## When NOT to use

- Achievements/badges with no accept/turn-in flow — similar counting, but
  platform badges have their own service; reuse the counting discipline,
  not this state machine wholesale.
- Battle-pass/season tracks — progression currency, not quests, though
  daily quest output may feed them.
- Round objectives inside a match (capture the flag) — that is
  `game-loop-design`; persist only meta-progress through quests.
- Dialogue writing itself. This skill covers quest state, not NPC lines.
- Analytics funnels — see `roblox-analytics-retention`; quest events may
  be logged there, server-side.

## Inputs to gather first

Ask or inspect before writing code:

1. **Quest catalogue**: id, name, giver, prerequisites, objectives with
   targets, rewards, repeatable/daily/once, abandon allowed?
2. **Objective sources**: which server systems emit kill/collect/talk
   events, and can they be trusted (server damage funnel, server pickup)?
3. **Party rules**: shared progress for party members in range, or solo
   counting only? Kill credit: last hit, any damage, proximity?
4. **Reset rules**: daily reset at what UTC time, weekly on what day,
   based on server `os.time()` — never client clock.
5. **Reward types**: currency, items (inventory skill), XP, unlocks.
   What if inventory is full at turn-in?
6. **Persistence**: active quests + progress + completed set in profile;
   how many simultaneous active quests; completed-history size cap.
7. **Failure states**: can quests fail (timer, NPC death)? What resets?
8. **UI**: quest log, tracker HUD, markers — what state must replicate?

If inputs 1–2 are unknown, stop and ask. Objective counting wired to
client-reported events is a reward printer.

## Core rules (non-negotiable)

1. **Server counts progress.** Kills counted in the server damage/death
   funnel, pickups in server inventory grants, talk/reach validated by
   server distance to the NPC/zone. A client remote saying "I killed 10"
   is never progress.
2. **Explicit state machine.** `NotStarted → Active → ReadyToTurnIn →
   Completed`, plus `Failed`/`Abandoned` if designed. Transitions are
   server functions with guards; no code sets state directly elsewhere.
3. **Idempotent rewards.** Turn-in checks state is `ReadyToTurnIn`,
   flips it to `Completed` (or increments completions) and grants in the
   same non-yielding sequence. Spam, double-click, and rejoin-retry all
   see a state that no longer pays.
4. **Validate accept/turn-in context.** Right NPC/zone (server distance),
   prerequisites met, level requirement, not already active/completed
   (unless repeatable), active-quest cap not exceeded.
5. **Progress is clamped and typed.** Objective progress is an integer
   0..target; events for non-active quests are ignored; wrong enemy/item
   ids do not count.
6. **Daily/weekly resets use server time** stored in the profile
   (`lastDailyResetDay` as a UTC day number). On load and on a server
   timer, compare and reset once. Client timezone never decides.
7. **Rewards respect other systems' rules.** Item rewards go through
   inventory capacity policy; currency through profile mutators with
   caps. A quest must not become a bypass around those checks.
8. **Completed history is bounded.** Store completed quest ids (set) and
   completion counts for repeatables, not an ever-growing event log.

## Workflow

### 1. Define quests as data

```text
QuestId, Name, GiverId, Prerequisites = {questIds / level},
Objectives = { {Type="Kill", TargetId="goblin", Count=10}, ... },
Rewards = { Coins=100, Items={{Id="health_potion", Count=2}}, XP=50 },
Repeatable = "Once" | "Daily" | "Weekly" | "Always", Abandonable = true
```

Definitions in a shared module for UI text; server copy decides. Quest
ids are stable forever; renaming an id orphans player progress.

### 2. Per-player quest state

Profile field shape:

```text
Quests = {
  Active = { [questId] = { Progress = {3, 0}, AcceptedAt = unix } },
  Completed = { [questId] = completionCount },
  DailyDay = 20454, WeeklyWeek = 2922,
}
```

Progress array aligns with objective order in the definition. If a quest
definition changes objective count in an update, migration/policy must
handle in-flight progress (pad, truncate, or reset that quest with a
player-facing note).

### 3. Objective event bus (server)

Gameplay systems emit server events: `QuestEvents.Fire(player, "Kill",
enemyId)`, `("Collect", itemId, count)`, `("Talk", npcId)`,
`("Reach", zoneId)`. The quest service matches events against active
quests, increments clamped progress, checks completion of all
objectives, transitions to `ReadyToTurnIn`, replicates delta.
One bus beats every system poking quest tables.

### 4. Accept / abandon / turn-in handlers

Remote handlers validate: types, quest exists, distance to giver (for
NPC quests), state guard, prerequisites, caps. Then transition + save
via profile (no manual DataStore writes) + replicate. Reject with a
generic reason code the UI can localise; do not leak internal checks.

### 5. Reward grant

Inside turn-in, in order, no yields: state flip → currency mutator →
item grants (capacity pre-checked *before* the flip if items are
involved, so a full bag blocks turn-in instead of eating the reward) →
XP/unlock → replicate → log for analytics/support.

### 6. Resets

Compute current UTC day number `math.floor(os.time() / 86400)` (offset
if reset hour is not midnight UTC — document the offset). On player load
and periodically for online players: if stored day < current day, clear
daily quest states, store new day. Same pattern weekly. Test across the
boundary with a fake clock in Studio, not by waiting.

### 7. Replication and UI

Snapshot on join (active + progress + completed ids), deltas after
(progress tick, state change). Tracker HUD and markers are client
rendering of server state. Objective text generated from definition +
progress so text and counting cannot drift.

### 8. Anti-farming

- Kill credit rules defined (last-hit vs participation) and counted once
  per death per player.
- Respawn-farming: diminishing or spawn-camped kills still count unless
  designed otherwise — decide, document, do not silently punish.
- Collect objectives count server grants, and dropping/re-picking the
  same item must not recount (count net acquisition events from loot
  sources, or track unique instance GUIDs for quest items).
- Repeatable quest reward rates reviewed against economy sources.

## Decision tables

### State transitions

| From | Event | Guard | To |
|---|---|---|---|
| NotStarted | Accept | Prereqs, distance, cap | Active |
| Active | All objectives met | Server events only | ReadyToTurnIn |
| ReadyToTurnIn | Turn in | Distance, capacity for items | Completed (+rewards) |
| Active | Abandon | Abandonable flag | NotStarted (progress cleared) |
| Active | Timer/NPC fail | Designed fail condition | Failed → NotStarted or retry |
| Completed (daily) | Day rolls over | Server UTC day changed | NotStarted |

### Objective type → trusted source

| Objective | Counted from | Never from |
|---|---|---|
| Kill X | Server death funnel + credit rule | Client hit reports |
| Collect X | Server inventory grant (loot source) | Client pickup claim |
| Talk to NPC | Server distance + interact validation | Dialogue UI opened |
| Reach zone | Server position in zone volume | Client waypoint reached |
| Craft/use item | Server craft/consume operation | Client button press |
| Survive/win | Server round result | Client victory screen |

### Repeatability

| Type | Completed storage | Reset |
|---|---|---|
| Once | Completed set | Never |
| Daily | Completion day | UTC day change |
| Weekly | Completion week | Week change |
| Always | Completion count | Immediately re-acceptable |

## 100-point quality rubric

Score a quest implementation; below 80 = do not ship.

| Area | Points | Full marks look like |
|---|---|---|
| Server-counted progress | 25 | All objective events from trusted server systems |
| State machine | 15 | Explicit states/guards; no direct state poking |
| Idempotent rewards | 20 | State flip + grant atomic, no yield; spam-safe |
| Accept/turn-in validation | 10 | Distance, prereqs, caps, capacity pre-check |
| Resets | 10 | Server UTC day/week, stored marker, boundary-tested |
| Persistence | 10 | Bounded history, definition-change policy, migrations |
| Replication/UI | 5 | Snapshot + deltas; text generated from definition |
| Anti-farming | 5 | Credit rules, drop/repickup, repeat rates considered |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- Quest definition + state skeleton
local Quests = {
	goblin_menace = {
		Name = "Goblin Menace", GiverId = "elder_mira",
		Prerequisites = {},
		Objectives = { { Type = "Kill", TargetId = "goblin", Count = 10 } },
		Rewards = { Coins = 100 },
		Repeatable = "Once",
	},
}
-- Profile: Quests.Active[questId] = { Progress = {0} }
--          Quests.Completed[questId] = 1  (completion count)
-- States derived: Active+progress<target, Active+met = ReadyToTurnIn,
-- Completed count>0 and not repeatable = done.
```

## Full template (production-shaped)

```lua
-- ServerScriptService/QuestService.lua (ModuleScript, server only)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(game.ServerScriptService.PlayerData)
local Inventory = require(game.ServerScriptService.InventoryService)
local QuestDefs = require(ReplicatedStorage.QuestDefs)

local DeltaRemote = ReplicatedStorage.Remotes.QuestDelta
local MAX_ACTIVE = 10

local QuestService = {}

local function questsOf(player)
	local p = PlayerData.Get(player)
	if not p or not p:IsActive() then return nil end
	return p.Data.Quests
end

local function isReady(def, active)
	for i, obj in def.Objectives do
		if (active.Progress[i] or 0) < obj.Count then return false end
	end
	return true
end

function QuestService.Accept(player, questId)
	local def = QuestDefs[questId]
	local q = questsOf(player)
	if not def or not q then return false, "bad_request" end
	if q.Active[questId] then return false, "already_active" end
	if def.Repeatable == "Once" and (q.Completed[questId] or 0) > 0 then
		return false, "already_completed"
	end
	local activeCount = 0
	for _ in q.Active do activeCount += 1 end
	if activeCount >= MAX_ACTIVE then return false, "quest_log_full" end
	for _, pre in def.Prerequisites do
		if (q.Completed[pre] or 0) == 0 then
			return false, "prerequisite"
		end
	end
	-- Caller validates giver distance before calling Accept.
	local progress = {}
	for i in def.Objectives do progress[i] = 0 end
	q.Active[questId] = { Progress = progress, AcceptedAt = os.time() }
	DeltaRemote:FireClient(player,
		{ kind = "accepted", questId = questId, progress = progress })
	return true
end

-- Called ONLY by trusted server systems (death funnel, loot grants...).
function QuestService.OnObjectiveEvent(player, eventType, targetId, amount)
	local q = questsOf(player)
	if not q then return end
	amount = math.max(1, math.floor(amount or 1))
	for questId, active in q.Active do
		local def = QuestDefs[questId]
		if def then
			local changed = false
			for i, obj in def.Objectives do
				if obj.Type == eventType and obj.TargetId == targetId
					and active.Progress[i] < obj.Count then
					active.Progress[i] = math.min(obj.Count,
						active.Progress[i] + amount)
					changed = true
				end
			end
			if changed then
				DeltaRemote:FireClient(player, { kind = "progress",
					questId = questId, progress = active.Progress,
					ready = isReady(def, active) })
			end
		end
	end
end

function QuestService.TurnIn(player, questId)
	local def = QuestDefs[questId]
	local q = questsOf(player)
	if not def or not q then return false, "bad_request" end
	local active = q.Active[questId]
	if not active or not isReady(def, active) then
		return false, "not_ready"
	end
	-- Capacity pre-check BEFORE state flip: full bag blocks turn-in,
	-- reward is never eaten.
	if def.Rewards.Items then
		for _, item in def.Rewards.Items do
			if not Inventory.CanAdd(player, item.Id, item.Count) then
				return false, "inventory_full"
			end
		end
	end
	-- Atomic section: flip state and grant with NO yield in between.
	q.Active[questId] = nil
	q.Completed[questId] = (q.Completed[questId] or 0) + 1
	if def.Rewards.Coins then
		PlayerData.AddCoins(player, def.Rewards.Coins)
	end
	if def.Rewards.Items then
		for _, item in def.Rewards.Items do
			Inventory.Add(player, item.Id, item.Count)
		end
	end
	DeltaRemote:FireClient(player,
		{ kind = "completed", questId = questId })
	return true
end

function QuestService.ApplyResets(player)
	local q = questsOf(player)
	if not q then return end
	local today = math.floor(os.time() / 86400) -- UTC day number
	if q.DailyDay ~= today then
		q.DailyDay = today
		for questId, def in QuestDefs do
			if def.Repeatable == "Daily" then
				q.Active[questId] = nil
				q.Completed[questId] = nil
			end
		end
	end
end

return QuestService
```

Notes: `Inventory.CanAdd` is the capacity pre-check from the inventory
skill; giver-distance validation lives in the remote handler that calls
Accept/TurnIn. Party-shared progress, if designed, calls
`OnObjectiveEvent` for each eligible member from the same server event.

## Synthetic examples (labelled)

### Synthetic example A — client-counted kills

*Synthetic, invented for illustration; no real game or player.*
A kill objective increments when the client fires `EnemyKilled(enemyId)`
"because the client saw the death animation". Exploiters fire it 10,000
times and farm the reward loop. Fix: count in the server death funnel
with a credit rule; the client remote is deleted.

### Synthetic example B — double turn-in

*Synthetic, invented for illustration.*
Turn-in grants coins, then `task.wait()` for a fanfare, then marks
completed. Double-clicking (or a laggy retry) grants twice. Fix: flip
state first, grant in the same non-yielding block, fanfare on client.

## Failure modes

- **Client-reported progress** → instant completion, reward farming.
- **Yield between reward grant and state flip** → duplicate rewards.
- **Item reward into full inventory** → reward eaten, support tickets.
- **Daily reset on client clock/timezone** → reset farming by clock change.
- **Definition objective count changed** → in-flight progress misaligned.
- **Collect recount via drop/repickup** → one item completes the quest.
- **Unbounded completed log** → profile bloat, slow saves.
- **Quest ids renamed** → progress orphaned, chains broken.
- **No active cap** → progress table and UI grow without bound.
- **Prerequisites checked only in UI** → locked quests accepted via remote.

## Prompt snippets

- "Audit this quest code: where does each objective get counted, and can
  a client forge it? Is turn-in idempotent under spam and rejoin?"
- "Design daily/weekly reset logic with server UTC day numbers, stored
  markers, and a Studio fake-clock test."
- "Write a quest state machine with accept/abandon/turn-in guards,
  capacity pre-check, and atomic reward grant. No yields in the grant."
- "Players complete 'collect 10 herbs' with 1 herb by dropping it.
  Propose counting rules that fix this without hurting legit play."

## Metrics to watch

- Accept → complete funnel per quest (where players abandon or stall).
- Median time-to-complete per quest from server timestamps.
- Turn-in rejections by reason (inventory_full spikes = reward design bug).
- Daily quest completion rate by day; reset-boundary anomalies.
- Reward currency issued by quest id vs economy design.
- Quests active-but-stale (accepted long ago, no progress) per quest id.

Do not invent completion-rate benchmarks from other games; compare quests
within your own game and against your playtest expectations.

## Tools

- Quest definition module in version control; id changes treated as
  save-breaking.
- Studio fake-clock flag to test reset boundaries on demand.
- Admin quest-state viewer per player (read-first, access-restricted).
- Server event bus shared with combat/inventory so counting has one door.

## Guardrails

- Never count progress from a client remote.
- Never grant rewards before the state flip, or with a yield between.
- Never let turn-in eat an item reward into a full inventory.
- Never reset dailies on client time.
- Support quest restoration requires server state/log evidence.

## Checklist

- [ ] Definitions as data; quest ids stable; prerequisites explicit
- [ ] Progress counted only from trusted server events
- [ ] State machine with guarded transitions; no direct poking
- [ ] Turn-in idempotent: flip + grant, no yield, spam-tested
- [ ] Capacity pre-check before item rewards
- [ ] Daily/weekly resets on server UTC markers, boundary-tested
- [ ] Active cap + bounded completed history in profile
- [ ] Snapshot + delta replication; UI text from definitions
- [ ] Drop/repickup and kill-credit farming rules decided
- [ ] Definition-change policy for in-flight progress written

## Ask first

- Before changing objectives/rewards of a live quest players are on.
- Before resetting or wiping quest progress for any player group.
- Before adding party-shared progress (economy and credit consequences).
- Before making a once-only quest repeatable (reward inflation).

## Edge cases

- **Player turns in, disconnects before save**: profile session save
  covers it; on rejoin state is Completed, no double grant.
- **Objective target removed from game**: quest becomes uncompletable;
  auto-complete, swap target via migration, or retire with compensation.
- **Party member out of range on kill**: credit rule decides; log the rule.
- **Quest accepted, definition buffed next update**: in-flight players
  get new or old objectives per written policy, not by accident.
- **Daily reset while player online**: periodic ApplyResets handles it;
  UI delta must tell the client.
- **Abandon then re-accept**: progress cleared by design; confirm with
  player in UI for long quests.

## Handoffs

- To **roblox-inventory-system**: item rewards, capacity, collect counting.
- To **roblox-combat-system**: death funnel and kill credit.
- To **datastore-profileservice**: quest state schema and migrations.
- To **roblox-analytics-retention**: accept/complete funnel events.

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/roblox-quest-system/SKILL.md`) or reference it from your
project instructions. Keep quest definitions versioned with the game.

## FAQ

**ReadyToTurnIn as stored state or derived?** Derived from progress vs
targets is fine and self-healing; store it explicitly only if turn-in
needs extra data. Either way the guard runs server-side.

**Auto-turn-in on completion?** Fine for dailies; keep NPC turn-in for
story quests. The idempotency rules are identical.

**Should progress save instantly?** It lives in the profile; autosave +
session end covers it. Do not DataStore-write per kill.

**Branching choices?** Record the choice in quest state at the branch
transition, server-validated; rewards/objectives read the recorded
choice, never a client claim at turn-in.

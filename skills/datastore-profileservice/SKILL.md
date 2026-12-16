---
name: datastore-profileservice
description: "Use when building or fixing Roblox player-data saving with ProfileStore (the maintained successor to ProfileService by loleris): session locking, StartSessionAsync, Reconcile, templates, schema migrations, load-failure handling, BindToClose, and Studio testing. Triggers: 'save player data', 'ProfileService', 'ProfileStore', 'DataStore losing data', 'session lock', 'Reconcile', 'data not saving in Studio'."
license: MIT
---

# Datastore with ProfileStore (ProfileService successor)

## Purpose

Give a Roblox experience durable, corruption-resistant player data without
hand-rolling DataStore retries, session locks, and autosave. ProfileStore is
the successor library to ProfileService (originally by loleris); the concepts
carry over — a profile object owns one player's data for one session, locks it
against other servers, reconciles it against a template, and saves it on
release. This skill is about using that model correctly, not about inventing
a new persistence layer.

The core mental model, in one sentence: **one active session per player key,
the server is the only writer, and every write path checks the session is
still active before it touches data.**

## When to use

- Starting player-data persistence for a new experience.
- Migrating from raw `DataStoreService:GetAsync/SetAsync/UpdateAsync` calls.
- Migrating from ProfileService to ProfileStore, or auditing existing usage.
- Debugging: data resets, rollbacks, duplicated items, "profile locked"
  errors, data saving in Studio but not live (or the reverse).
- Adding a new field to saved data, or changing the shape of an old field.
- Implementing data deletion / right-to-be-forgotten handling.
- Reviewing a PR that touches saving, loading, or currency grants.

## When NOT to use

- Ephemeral per-round state that must not persist (round scores, lobby
  votes). Keep it in server memory; do not put it in a profile.
- Global leaderboards or cross-server shared state. Use OrderedDataStore or
  MemoryStoreService for those, with their own design.
- Large binary blobs, images, or user-generated files. DataStores have size
  limits per key; store references, not payloads.
- Analytics/event logging. That is a different pipeline; a profile is
  current state, not a history log.
- Client-side persistence. The client never owns or writes the profile.
- If the team has already standardised on another maintained data library,
  do not introduce a second one for one feature. One profile system per
  experience.

## Inputs to gather first

Ask or inspect before writing code:

1. **Data shape**: every field, its type, default, and who may change it.
2. **Key scheme**: does the key contain the `UserId`? (It must — see
   right-to-be-forgotten below.)
3. **Existing data**: is there live player data in an old format that must
   migrate, or is this a fresh key namespace?
4. **Studio API access**: is "Enable Studio Access to API Services" on, and
   is the team aware Studio then touches *live* data?
5. **Mock vs live**: how do developers test without polluting real data?
6. **Failure policy**: if a profile cannot load, do we kick politely or let
   the player play unsaved? (Default answer: kick politely.)
7. **Deletion policy**: who handles erasure requests and how are keys found?
8. **Versioning**: is there a `_schemaVersion` field, and what is current?

If inputs 1–3 are unknown, stop and ask. Guessing a template over live data
is how inventories get wiped.

## Core rules (non-negotiable)

1. **Session locking is the point.** `StartSessionAsync` acquires the lock.
   If it returns nil, another server (or a crashed session not yet expired)
   holds the profile. Never fall back to raw DataStore writes "just this
   once" — that is exactly how duplication and rollback happen.
2. **Check `profile:IsActive()` before every mutation**, and **do not yield
   between the check and the write**. A yield (wait, remote call, DataStore
   call, `task.wait`) between check and write lets the session end in
   between, and you write into a dead profile that will never save — or
   worse, save over a newer session.
3. **`Reconcile()` after load.** It fills missing fields from the template
   so old saves gain new fields with defaults. It does not fix wrong types
   or renamed fields — that is what migrations are for.
4. **Serializable data only.** Strings, numbers, booleans, and plain tables
   with string/number keys. No Instances, no Vector3/CFrame/Color3 (convert
   to plain tables), no functions, no metatables, no cyclic tables, no
   mixed array/dictionary ambiguity you depend on. NaN and infinity are not
   safe numbers to store.
5. **End the session on leave.** `profile:EndSession()` on `PlayerRemoving`,
   and rely on the library's BindToClose handling for server shutdown —
   verify it is enabled rather than writing a second, competing save loop.
6. **Load failure = polite kick, not silent unsaved play.** A player who
   plays for an hour unsaved and loses everything is angrier than one asked
   to rejoin. Kick with a clear, kind message and a retry hint.
7. **The key contains the UserId.** Erasure requests are fulfilled by
   finding and removing keys; a key like `"PlayerData_v3_12345678"` makes
   that possible. A key hashed or randomised without a lookup table makes
   it impossible.

## Workflow

### 1. Define the template

- One template table, defined once, in a server-only module.
- Every field gets a sensible default that is safe for a brand-new player.
- Include `_schemaVersion = 1` from day one, even if you never migrate.
- Nested tables are fine; keep depth shallow enough to reason about.
- Never put functions or Instances in the template.

### 2. Create the store

- One store per data domain (usually one per experience).
- Name it with a versioned namespace, e.g. `"PlayerData_v3"`, so a future
  breaking change can start a fresh namespace deliberately.
- In Studio, decide mock vs live explicitly (see Testing).

### 3. Load on join

- On `PlayerAdded`, call `StartSessionAsync(key, {Cancel = ...})` with a
  cancel condition tied to the player leaving during load.
- If it returns nil: the player left, or the profile is locked elsewhere.
  If the player is still present, kick politely with a rejoin message.
- On success: `profile:Reconcile()`, run migrations, then mark the player
  as "data ready" — gameplay systems must wait for this flag.
- Listen for session end (`OnSessionEnd`-style signal) to kick if the lock
  is stolen/lost mid-session, rather than playing on unsaved.

### 4. Mutate through a small API

- Wrap profile access in a `PlayerData` module: `Get(player)`,
  `AddCoins(player, n)`, etc. Gameplay code should not poke
  `profile.Data` from twenty scripts.
- Every mutator: get profile → `IsActive()` check → mutate → return.
  No yields inside that sequence.
- Validate amounts server-side (positive, finite, within caps) before
  mutating. Persistence correctness and anti-exploit meet here.

### 5. Save and release

- The library autosaves periodically and saves on `EndSession()`.
- On `PlayerRemoving`, call `EndSession()`. Do not also `SetAsync` manually.
- Trust BindToClose handling in the library for shutdown; test it by
  shutting down a Studio server / private server and rejoining.
- Never call `EndSession()` and then keep using the profile.

### 6. Migrate deliberately

- Bump `_schemaVersion`, write a migration function per version step
  (`migrate_1_to_2(data)`), run steps in order on load.
- Migrations must be idempotent and must not yield.
- Test migrations against a copied old-shape fixture, not live data.
- Renaming a field = migration (copy old → new, nil the old), not just a
  template change. Reconcile alone would leave the old field orphaned and
  the new field at default — a silent reset.

### 7. Test in Studio safely

- **Studio API access off**: DataStore calls fail; ProfileStore mock mode
  (`ProfileStore.Mock` / mock store, depending on version) simulates
  sessions in memory. Use mock for everyday development.
- **Studio API access on**: Studio reads/writes *live* production data for
  that experience. Use a separate test experience/place or a distinct key
  prefix, and never test destructive migrations this way.
- Test: fresh player, returning player, leaving mid-load, two servers same
  player (lock contention), server shutdown save, load failure kick.

## Decision tables

### Load outcome → action

| Outcome | Player present? | Action |
|---|---|---|
| Session started | Yes | Reconcile, migrate, mark ready |
| Session started | No (left during load) | End session immediately |
| Nil — locked elsewhere | Yes | Polite kick, "rejoin in a moment" |
| Nil — load error | Yes | Polite kick, do not play unsaved |
| Session ends mid-play | Yes | Kick politely; stop granting rewards |

### Where does this state belong?

| State | Profile | Server memory | Ordered/MemoryStore |
|---|---|---|---|
| Coins, inventory, level | ✅ | | |
| Round score, current votes | | ✅ | |
| Global top-100 leaderboard | | | ✅ |
| Cross-server matchmaking queue | | | ✅ |
| Settings/preferences | ✅ | | |
| Temporary buff timer | | ✅ (persist expiry only if needed) | |

### Mock vs live in Studio

| Situation | Choice |
|---|---|
| Daily feature dev | Mock store, API access off |
| Testing real save/load round-trip | Test place + API access on + test keys |
| Testing a migration | Fixture data in mock, never live keys |
| Reproducing a live bug | Copy shape to fixture; do not load the real player |

## 100-point quality rubric

Score a data implementation; below 80 = do not ship.

| Area | Points | Full marks look like |
|---|---|---|
| Session locking | 20 | StartSessionAsync everywhere, nil handled, no raw-write fallback |
| IsActive discipline | 15 | Checked before every mutation, no yield between check and write |
| Template + Reconcile | 15 | Single template, Reconcile on load, defaults safe for new players |
| Migrations/versioning | 15 | `_schemaVersion`, stepwise idempotent migrations, fixture-tested |
| Load-failure UX | 10 | Polite kick with rejoin hint, no unsaved play |
| Serializable hygiene | 10 | Plain data only, no Instances/datatypes/cycles, caps on sizes |
| Shutdown/leave handling | 5 | EndSession on removing, BindToClose verified |
| Studio/testing safety | 5 | Mock by default, live Studio access deliberate and isolated |
| Erasure readiness | 5 | UserId in key, documented deletion path |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- ServerScriptService/PlayerData.server.lua (skeleton)
local Players = game:GetService("Players")
local ProfileStore = require(game.ServerScriptService.ProfileStore)

local TEMPLATE = { Coins = 0, Level = 1, _schemaVersion = 1 }
local Store = ProfileStore.New("PlayerData_v1", TEMPLATE)
local Profiles = {} -- [Player] = profile

Players.PlayerAdded:Connect(function(player)
	local profile = Store:StartSessionAsync("Player_" .. player.UserId, {
		Cancel = function() return player.Parent ~= Players end,
	})
	if not profile then
		player:Kick("Your data is still saving from your last session. Please rejoin in a moment.")
		return
	end
	profile:Reconcile()
	Profiles[player] = profile
end)

Players.PlayerRemoving:Connect(function(player)
	local profile = Profiles[player]
	if profile then Profiles[player] = nil; profile:EndSession() end
end)
```

## Full template (production-shaped)

```lua
-- ServerScriptService/PlayerData.lua  (ModuleScript, server only)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ProfileStore = require(game.ServerScriptService.ProfileStore)

local CURRENT_VERSION = 2

local TEMPLATE = {
	_schemaVersion = CURRENT_VERSION,
	Coins = 0,
	Gems = 0,
	Level = 1,
	Inventory = {},        -- [itemId: string] = count
	Settings = { Music = true, SFX = true },
	LastSeenUnix = 0,
}

-- Mock in Studio unless explicitly testing live; never surprise-write prod.
local USE_MOCK = RunService:IsStudio()
local Store = if USE_MOCK
	then ProfileStore.Mock.New("PlayerData_v1", TEMPLATE)
	else ProfileStore.New("PlayerData_v1", TEMPLATE)

local Profiles = {} -- [Player] = profile

local Migrations = {
	[1] = function(data) -- 1 -> 2: rename Cash to Coins
		data.Coins = data.Cash or data.Coins or 0
		data.Cash = nil
	end,
}

local function migrate(data)
	local v = data._schemaVersion or 1
	while v < CURRENT_VERSION do
		local step = Migrations[v]
		if step then step(data) end
		v += 1
		data._schemaVersion = v
	end
end

local PlayerData = {}

function PlayerData.Get(player)
	return Profiles[player]
end

function PlayerData.IsReady(player)
	local p = Profiles[player]
	return p ~= nil and p:IsActive()
end

-- Example mutator: check IsActive, then write with NO yield in between.
function PlayerData.AddCoins(player, amount)
	local profile = Profiles[player]
	if not profile or not profile:IsActive() then return false end
	if typeof(amount) ~= "number" or amount ~= amount
		or amount == math.huge or amount <= 0 then return false end
	profile.Data.Coins = math.min(profile.Data.Coins + math.floor(amount), 1e12)
	return true
end

local function onPlayerAdded(player)
	local key = "Player_" .. player.UserId -- UserId in key: erasure-ready
	local profile = Store:StartSessionAsync(key, {
		Cancel = function() return player.Parent ~= Players end,
	})
	if not profile then
		if player.Parent == Players then
			player:Kick("We couldn't load your data safely, so we didn't "
				.. "start an unsaved session. Please rejoin in a moment.")
		end
		return
	end
	profile:Reconcile()
	migrate(profile.Data)
	profile.Data.LastSeenUnix = os.time()
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end
	Profiles[player] = profile
	profile.OnSessionEnd:Connect(function()
		Profiles[player] = nil
		if player.Parent == Players then
			player:Kick("Your data session ended (you may have joined "
				.. "another server). Please rejoin.")
		end
	end)
end

local function onPlayerRemoving(player)
	local profile = Profiles[player]
	if profile then
		Profiles[player] = nil
		profile:EndSession() -- saves and releases the lock
	end
end

function PlayerData.Init()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	-- BindToClose: the library saves active sessions on shutdown.
	-- Verify with a shutdown test; do not add a competing save loop.
end

return PlayerData
```

Notes on the template: API names (`New`, `Mock`, `OnSessionEnd`) follow the
ProfileStore/ProfileService lineage; check the exact version vendored in the
project and adapt names rather than assuming. The invariants — lock, check,
no yield, reconcile, end session — do not change across versions.

## Synthetic examples (labelled)

### Synthetic example A — the yield bug

*Synthetic, invented for illustration; no real player or data.*
A shop script does: check `IsActive()`, then `task.wait(0.5)` for an
animation, then deduct coins. During the wait the player leaves, the session
ends, and the deduction lands in a dead profile. The item was granted, the
coins were never saved as deducted. Fix: validate and mutate in one
non-yielding block; animate on the client afterwards.

### Synthetic example B — rename without migration

*Synthetic, invented for illustration.*
A team renames template field `Cash` to `Coins` and ships. Reconcile adds
`Coins = 0` to every old save; `Cash` sits orphaned. Every returning player
appears reset. Fix: schema bump plus a 1→2 migration copying `Cash` into
`Coins`, tested on an old-shape fixture before release.

## Failure modes

- **Unsaved play after load failure** → silent progress loss. Kick instead.
- **Raw DataStore fallback when locked** → duplication/rollback. Never.
- **Yield between IsActive check and write** → writes into dead sessions.
- **Template-only rename** → apparent reset. Migrate explicitly.
- **Storing Instances/datatypes** → save errors or silent drops. Convert.
- **Unbounded tables** (e.g. appending every event forever) → key size
  limits, slow saves. Cap, summarise, or move history elsewhere.
- **Studio API access left on against production** → test writes corrupt
  real players. Mock by default; isolate live testing.
- **Two profile systems / two stores for same data** → locks don't see each
  other. One system, one store per domain.
- **Granting rewards before data-ready flag** → grants race the load.
- **Forgetting EndSession** → lock held until expiry; rejoin kicks.

## Prompt snippets

- "Audit this PlayerData module against: session locking, IsActive checks
  with no yield before writes, Reconcile, migrations, load-failure kick,
  serializable-only data. List violations with line references."
- "Write a migration from schema v{n} to v{n+1} that renames X to Y and adds
  Z with default D. Idempotent, no yields, plus a fixture test."
- "Convert this raw GetAsync/SetAsync code to ProfileStore sessions. Keep
  the same key scheme; flag anything that cannot be converted safely."
- "Explain why this player's data rolled back, given this load/save code.
  Do not propose a fix that bypasses session locking."

## Metrics to watch

- Load failure rate and polite-kick rate per day (spikes = DataStore or
  lock-expiry problems, or a bad deploy).
- Session-steal / OnSessionEnd kicks (duplicate joins, teleport races).
- Save error rate from library warnings; average profile size over time.
- Migration counts per version (old versions should trend to zero).
- Support reports mentioning "lost progress" tagged by build version.
- Time from PlayerAdded to data-ready (slow loads feel like lag).

## Tools

- ProfileStore module (vendored, version pinned in the repo).
- Roblox Studio: mock store for dev; API-access toggle only in a test place.
- DataStore inspection tooling / Open Cloud DataStores API for support
  lookups and erasure, with access restricted to named team members.
- A fixture folder of old-shape profile tables for migration tests.
- Server logs capturing load outcomes (no personal data beyond UserId).

## Guardrails

- Never bypass the session lock to "fix" a stuck player; wait for expiry or
  use the library's supported release path.
- Never edit live player data by hand without a backup copy and a second
  pair of eyes.
- Never put the profile, template with secrets, or store module in
  ReplicatedStorage — server only.
- Never trust client-sent amounts; validate in the mutator.
- Deletion requests: remove the key containing the UserId from every store,
  and confirm completion; keep a minimal audit note without the data.

## Checklist

- [ ] Template defined once, server-only, `_schemaVersion` present
- [ ] Key contains UserId; namespace versioned
- [ ] StartSessionAsync with cancel condition; nil → polite kick
- [ ] Reconcile + migrations run before data-ready
- [ ] Every mutator checks IsActive, no yield before write
- [ ] Serializable data only; sizes capped
- [ ] EndSession on PlayerRemoving; BindToClose shutdown tested
- [ ] Mock in Studio by default; live testing isolated
- [ ] Load-failure and session-end kicks are kind and clear
- [ ] Erasure path documented and tested on a test account

## Ask first

- Before changing the key scheme or store namespace on a live game.
- Before any migration that deletes or transforms existing fields.
- Before enabling Studio API access on a production place.
- Before hand-editing or deleting a real player's data.
- Before adding a second store/system for overlapping data.

## Edge cases

- **Player rejoins instantly / server hop**: old lock may not have expired;
  polite kick with retry wording beats a corrupted merge.
- **Teleport between places** in one experience: same key, lock handover —
  test it; do not assume.
- **Player leaves during load**: cancel condition + post-load parent check.
- **Shutdown with many players**: BindToClose time is limited; keep
  profiles lean so saves finish.
- **Very old saves** skipping several versions: stepwise migrations must
  compose; test the oldest fixture you still support.
- **Numbers**: cap currency, floor integers, reject NaN/infinity at input.

## Handoffs

- To **anti-exploit-security**: every mutator is also a validation boundary;
  remote handlers must validate before calling PlayerData functions.
- To **monetization-gamepasses**: receipt grants must write through the
  profile and only report success after the grant is in active data.
- To support/ops: load-failure metrics, erasure procedure, key scheme.

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/datastore-profileservice/SKILL.md`) or reference it from
your project instructions. Vendor ProfileStore into ServerScriptService,
pin its version, and record the version next to the template module.

## FAQ

**ProfileService or ProfileStore?** ProfileStore is the maintained
successor; new work should use it. Existing ProfileService code follows the
same invariants, so audit with this skill either way.

**Can the player just play if loading fails?** No — unsaved play converts a
30-second rejoin into total progress loss. Kick politely.

**Does Reconcile handle renames?** No. It fills missing fields from the
template. Renames and type changes need versioned migrations.

**Why is Studio not saving?** Usually API access is off (expected — use
mock) or on against a different place than you think. Check both before
changing code.

**How often should I save manually?** You generally shouldn't. Autosave plus
EndSession plus BindToClose is the design; manual saves add failure modes.

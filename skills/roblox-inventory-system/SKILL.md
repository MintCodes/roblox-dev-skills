---
name: roblox-inventory-system
description: "Use when building or fixing a Roblox inventory: item definitions vs unique instances, stackable vs non-stackable items, GUIDs, equip slots, hotbar, capacity/weight, server-authoritative add/remove/consume, replication to the client UI, and persistence schema. Triggers: 'inventory system', 'item duplication', 'equip slot', 'hotbar', 'stackable items', 'inventory not saving', 'item GUID'."
license: MIT
---

# Roblox Inventory System (server-authoritative)

## Purpose

Give players items they can hold, stack, equip, consume, and keep between
sessions — without duplication, loss, or a client that can mint items.
The design separates three things beginners merge: the **definition**
(what a "Health Potion" is), the **instance** (this player's specific
potion, with its own id and metadata), and the **view** (the UI grid the
client draws).

The core mental model, in one sentence: **the server owns a table of item
instances; the client owns a picture of it; every change is a validated
server operation that then replicates a delta.**

## When to use

- Building a first inventory: pickup, drop, equip, consume, hotbar.
- Fixing duplication, items vanishing on rejoin, or stacks going negative.
- Adding rarity, enchantments, durability, or per-item metadata.
- Designing capacity rules: slot count, weight, category limits.
- Migrating an inventory save format (see also `datastore-profileservice`).
- Reviewing any remote that adds, removes, moves, or uses an item.

## When NOT to use

- Currency balances (coins/gems) — those are numbers in the profile with
  their own mutators, not item instances.
- Trading between players — see `roblox-trading-system`; it builds on
  this skill's instance model but has its own atomicity rules.
- Shop/catalogue UI and purchase receipts — see `monetization-gamepasses`;
  this skill covers granting the item after a verified purchase.
- Roblox's built-in avatar inventory (hats, bundles a user owns on the
  platform) — that is MarketplaceService/AvatarEditor territory.
- World loot spawning/rarity tables, except the grant call into inventory.

## Inputs to gather first

Ask or inspect before writing code:

1. **Item catalogue**: every item id, display name, icon, category,
   stackable or not, max stack, equip slot if any, consumable effect.
2. **Uniqueness**: which items need per-instance metadata (durability,
   enchant, serial number, custom name) and therefore GUIDs?
3. **Capacity model**: fixed slots, weight, unlimited with UI paging, or
   per-category caps? What happens on pickup when full?
4. **Equip model**: slots (weapon, armour pieces, accessory), one per
   slot or multiple, stat effects, visual attachment to character.
5. **Persistence**: profile template field shape, existing live data to
   migrate, max items a profile may hold (DataStore size reality).
6. **Drop/pickup**: can items be dropped into the world, picked up by
   others, despawn? This is a duplication surface — decide early.
7. **Hotbar**: how many slots, keyboard/gamepad/mobile bindings, does
   hotbar reference inventory slots or item ids?
8. **Deletion**: can players destroy/sell items? Is it reversible?
   Accidental-deletion protection for rare items?

If inputs 1–3 are unknown, stop and ask. The stackable/GUID decision
shapes the save format; changing it after launch means a migration.

## Core rules (non-negotiable)

1. **Server owns instances.** Add, remove, move, equip, consume, and
   split-stack are server operations validated against server state.
   The client requests; it never declares the new inventory contents.
2. **Definitions are data, instances are records.** Definition (shared,
   read-only): id, name, icon, stackable, max stack, slot, effects.
   Instance (per player): GUID, definition id, count (if stackable),
   metadata (durability etc.). Never store definition fields per instance.
3. **GUID for every non-stackable instance**, generated server-side
   (`HttpService:GenerateGUID(false)`), unique across players. GUIDs are
   how trading, support lookups, and dupe investigations refer to *this*
   sword rather than *a* sword.
4. **Counts are integers with bounds.** Stack count between 1 and max
   stack; zero-count stacks are deleted, never stored; negative or
   fractional counts are rejected at the mutator, not cleaned up later.
5. **No yield between check and mutation.** "Has item → remove item →
   grant effect" is one non-yielding sequence. A yield in the middle is
   how one potion heals twice or one key opens two doors.
6. **Equip state references instances, not copies.** Equipped slot holds
   a GUID (or definition id for stackables); stats are derived from the
   definition + metadata at use time. Unequip/drop/trade must clear or
   move the reference in the same operation.
7. **Replicate deltas, render locally.** Server sends the client its own
   inventory (full snapshot on join, deltas after). Sorting, filtering,
   search, and drag-preview are client-only view operations; the server
   does not care about grid order unless order itself is gameplay.
8. **Validate amounts and ownership on every remote.** The GUID a client
   names must exist *in that player's* inventory. Naming another
   player's GUID, a definition id where a GUID belongs, or count 9999
   must fail closed.

## Workflow

### 1. Define the catalogue

- One module (server + replicated copy for UI): `Items = { health_potion
  = { Name=..., Icon=..., Stackable=true, MaxStack=99, Category=... },
  iron_sword = { Stackable=false, Slot="Weapon", Damage=... } }`.
- Item ids are stable strings, never renamed after launch (renames break
  saves); display names can change freely.
- Unknown id in a save (removed item): keep or convert per a written
  policy — never crash the load.

### 2. Choose the instance model

- Stackable: one record per definition id with a count, or multiple
  stacks if slot capacity matters. Decide whether stacks auto-merge.
- Non-stackable: one record per instance with GUID + metadata table.
- Hybrid games store both in one array of records; stackable records
  simply have count > 1 allowed. One array beats two systems.

### 3. Server inventory module

API shape: `Add(player, itemId, count, metadata?) -> ok, reason`,
`Remove(player, guidOrId, count)`, `Consume(player, guidOrId)`,
`Equip(player, guid)`, `Unequip(player, slot)`, `Has(player, itemId,
count)`, `GetSnapshot(player)`. Every function: profile active check,
ownership check, bounds check, mutate, replicate delta, return.
Gameplay code calls this API; it does not edit profile tables directly.

### 4. Capacity and pickup

- Check capacity *before* removing the world pickup or charging currency.
- Full inventory on quest/shop grant: define overflow behaviour (mailbox,
  hold pending, block purchase) — silently deleting a paid item is the
  worst outcome.
- Weight systems: recompute from instances; never trust a client total.

### 5. Equip and stats

- Slot table per player: `{ Weapon = guid, Head = guid, ... }`.
- On equip: validate item's slot matches, unequip current occupant
  (reference swap, not copy), attach visuals, recompute derived stats
  server-side, replicate.
- Combat reads equipped weapon definition from server state — see
  `roblox-combat-system`.

### 6. Hotbar and UI replication

- Hotbar slots reference GUID/definition id; if the item is consumed or
  traded away, the hotbar entry clears or shows count from live data.
- Client UI: grid from snapshot + deltas, drag-and-drop sends a *move
  request* only if server-side order matters; otherwise reorder locally
  and persist order as a view preference, clearly separated from items.
- Show counts, rarity colour, and metadata from definition + instance;
  never let the client invent a tooltip stat the server does not have.

### 7. Persistence

- Profile field: `Inventory = { {g=guid, id="iron_sword", n=1, m={...}},
  ... }`, `Equipped = { Weapon = guid }`. Short keys keep profiles lean.
- Cap total instances; an unbounded inventory eventually hits DataStore
  key-size limits and slow saves.
- Schema version + migration for format changes (datastore skill rules).

### 8. Test the abuse cases

- Fire consume remote 50 times for one potion: exactly one heal.
- Request equip of another player's GUID: rejected.
- Add beyond capacity / max stack: partial or rejected per policy, never
  overflow into a second silent stack unless designed.
- Rejoin after every operation type: state identical.
- Two servers, same player: session lock prevents split-brain inventory.

## Decision tables

### Stackable or instance?

| Item property | Model |
|---|---|
| Identical, no metadata (potion, arrow, ore) | Stackable count |
| Durability / enchant / serial / custom name | GUID instance |
| Equippable with rolled stats | GUID instance |
| Quest key, one per player | Either; instance if tradable/droppable rules differ |
| Currency-like tokens | Prefer profile number, not items |

### Operation → validation

| Operation | Must check server-side |
|---|---|
| Add (loot/shop/quest) | Capacity, max stack, definition exists, source legitimate |
| Consume | Owned, count ≥ 1, cooldown, alive, effect applies once |
| Equip | Owned, slot matches, level/class requirement if any |
| Drop | Owned, not equipped (or unequip atomically), drop allowed for item |
| Destroy/sell | Owned, confirmation for rare, price from definition |
| Move/split stack | Owned, counts sum conserved, bounds respected |

### Full-inventory grant behaviour

| Source | Recommended behaviour |
|---|---|
| World pickup | Leave pickup in world, tell player why |
| Shop purchase | Block purchase before charging |
| Quest reward | Hold as pending claim, never delete |
| Paid developer product | Grant must succeed or be recoverable; log loudly |

## 100-point quality rubric

Score an inventory implementation; below 80 = do not ship.

| Area | Points | Full marks look like |
|---|---|---|
| Server authority | 25 | All mutations server-validated; client requests only |
| Instance model | 15 | Definitions vs instances separated; GUIDs where metadata exists |
| Count integrity | 15 | Integer bounds, zero stacks deleted, no yield check→mutate |
| Equip integrity | 10 | Slots reference instances; swap/drop/trade keep references valid |
| Capacity policy | 10 | Defined per source; paid grants never silently lost |
| Replication/UI | 10 | Snapshot + deltas; sorting/search client-only |
| Persistence | 10 | Lean schema, caps, versioned migrations, unknown-id policy |
| Abuse testing | 5 | Spam-consume, foreign GUID, overflow, rejoin tests pass |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- Server inventory record shapes (skeleton)
-- Definition (shared config):
--   Items.health_potion = { Stackable = true, MaxStack = 99 }
--   Items.iron_sword    = { Stackable = false, Slot = "Weapon" }
-- Instance (in profile.Data.Inventory, array of records):
--   { g = "guid-string", id = "iron_sword", n = 1, m = { Durability = 87 } }
--   { g = "guid-string", id = "health_potion", n = 12 }
-- Equipped (profile.Data.Equipped): { Weapon = "guid-string" }

local function findRecord(inv, guid)
	for _, rec in inv do
		if rec.g == guid then return rec end
	end
	return nil
end
```

## Full template (production-shaped)

```lua
-- ServerScriptService/InventoryService.lua (ModuleScript, server only)
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(game.ServerScriptService.PlayerData)
local Items = require(ReplicatedStorage.Items) -- definitions, read-only

local DeltaRemote = ReplicatedStorage.Remotes.InventoryDelta
local MAX_INSTANCES = 300

local Inventory = {}

local function profileOf(player)
	local p = PlayerData.Get(player)
	if p and p:IsActive() then return p end
	return nil
end

local function replicate(player, delta)
	DeltaRemote:FireClient(player, delta)
end

function Inventory.Add(player, itemId, count, metadata)
	local def = Items[itemId]
	count = math.floor(tonumber(count) or 0)
	if not def or count <= 0 then return false, "bad_request" end
	local profile = profileOf(player)
	if not profile then return false, "no_profile" end
	local inv = profile.Data.Inventory

	if def.Stackable then
		for _, rec in inv do
			if rec.id == itemId then
				-- No yield between check and write.
				if rec.n + count > def.MaxStack then
					return false, "stack_full"
				end
				rec.n += count
				replicate(player, { kind = "update", rec = rec })
				return true
			end
		end
	end
	if #inv >= MAX_INSTANCES then return false, "inventory_full" end
	local rec = {
		g = HttpService:GenerateGUID(false),
		id = itemId,
		n = def.Stackable and count or 1,
		m = metadata,
	}
	if not def.Stackable and count > 1 then
		-- Non-stackables are added one instance at a time by callers,
		-- or loop here with a capacity pre-check. Never one record n=5.
		return false, "not_stackable"
	end
	table.insert(inv, rec)
	replicate(player, { kind = "add", rec = rec })
	return true
end

function Inventory.RemoveByGuid(player, guid, count)
	local profile = profileOf(player)
	if not profile or typeof(guid) ~= "string" then return false end
	count = math.floor(tonumber(count) or 1)
	if count <= 0 then return false end
	local inv = profile.Data.Inventory
	for i, rec in inv do
		if rec.g == guid then
			if rec.n < count then return false end
			rec.n -= count
			if rec.n == 0 then
				table.remove(inv, i)
				-- Clear equip reference in the same operation.
				for slot, g in profile.Data.Equipped do
					if g == guid then profile.Data.Equipped[slot] = nil end
				end
				replicate(player, { kind = "remove", g = guid })
			else
				replicate(player, { kind = "update", rec = rec })
			end
			return true
		end
	end
	return false -- not owned by this player: fail closed
end

function Inventory.Equip(player, guid)
	local profile = profileOf(player)
	if not profile or typeof(guid) ~= "string" then return false end
	for _, rec in profile.Data.Inventory do
		if rec.g == guid then
			local def = Items[rec.id]
			if not def or not def.Slot then return false end
			profile.Data.Equipped[def.Slot] = guid -- reference, not copy
			replicate(player, { kind = "equipped",
				slot = def.Slot, g = guid })
			return true
		end
	end
	return false
end

function Inventory.Snapshot(player)
	local profile = profileOf(player)
	if not profile then return nil end
	return { Inventory = profile.Data.Inventory,
		Equipped = profile.Data.Equipped }
end

return Inventory
```

Notes: consume = validate + `RemoveByGuid` + apply effect with no yield
between removal and effect. Derived stats are recomputed from equipped
GUIDs whenever they change; they are not stored per instance.

## Synthetic examples (labelled)

### Synthetic example A — the helpful client

*Synthetic, invented for illustration; no real game or player.*
A "sync inventory" remote accepts the client's full item table after drag
and drop "to save server work". Exploiters sync themselves 99 of the
rarest item. Fix: drag order is a client view preference; item records
only change through validated server operations.

### Synthetic example B — yield between check and consume

*Synthetic, invented for illustration.*
Consume checks count, plays a server-side drink animation with
`task.wait(1)`, then decrements. Spamming the remote during the wait
passes the check ten times; one potion, ten heals, count ends negative.
Fix: decrement first in the same non-yielding block, animate after.

## Failure modes

- **Client-declared inventory** → item minting. Requests only.
- **Yield between ownership check and mutation** → duplication/negative
  counts under spam.
- **Equipped copies instead of references** → drop the sword, keep using
  the equipped copy; two swords from one.
- **Renamed item ids** → saves reference definitions that no longer exist.
- **Zero/negative stacks persisted** → UI ghosts, dupe arithmetic later.
- **Unbounded instances** → DataStore size limits, failed saves, data loss.
- **Capacity checked after charging** → paid item deleted into a full bag.
- **Hotbar holding stale copies** → using items no longer owned.
- **Metadata stored on stackable records** → one enchanted potion makes
  the whole stack enchanted.
- **Drop implemented as client-spawned part** → forged drops, dupes.

## Prompt snippets

- "Audit these inventory remotes: for each, list what the client can
  forge and which server check stops it. Flag any yield between check
  and mutation."
- "Design the save schema for stackable consumables plus GUID weapons
  with durability. Include caps, equip references, and a migration from
  my current format: {paste}."
- "Write consume/equip/drop handlers that validate ownership by GUID,
  fail closed, and replicate deltas. No client-sent counts trusted."
- "My players dupe by dropping while trading. Explain which operations
  must lock items and where the lock lives." (Then see trading skill.)

## Metrics to watch

- Rejected inventory operations per player (spam/forge signal).
- Inventory size distribution; players near cap before it breaks saves.
- Item grant vs removal counts per item id (economy leak detection:
  grants persistently exceeding designed sources means a dupe).
- Overflow/full-inventory grant failures by source.
- Support reports of lost items tagged by operation and build.

Do not invent dupe rates or economy benchmarks; measure your own grants
and removals and reconcile them per item id.

## Tools

- ProfileStore-backed PlayerData module (datastore skill) as the store.
- Studio multi-client test for drop/pickup and equip visibility.
- Admin/support lookup by GUID and UserId, access-restricted, read-first.
- Catalogue validation script: duplicate ids, missing icons, stackable
  items with slots, max stack sanity — run before publish.

## Guardrails

- Never accept inventory contents, counts, or metadata from a client.
- Never grant a paid item into a full inventory without a recovery path.
- Never reuse a GUID; never regenerate one on load.
- Never delete a rare item on a single unconfirmed click.
- Support item restoration requires GUID/log evidence, not screenshots.

## Checklist

- [ ] Definitions separate from instances; ids stable forever
- [ ] GUID per non-stackable; stackable counts bounded integers
- [ ] All mutations server-validated, no yield check→mutate
- [ ] Equip slots hold references; removal clears them atomically
- [ ] Capacity policy defined per grant source
- [ ] Snapshot on join, deltas after; UI sorting client-only
- [ ] Profile schema lean, capped, versioned; unknown-id policy written
- [ ] Spam-consume, foreign-GUID, overflow, rejoin tests pass
- [ ] Grant/removal reconciliation per item id is loggable

## Ask first

- Before changing item ids, stackability, or max stack on a live game.
- Before adding player-to-player item transfer outside trading.
- Before raising instance caps (save-size consequences).
- Before any support restoration of items to a real player.

## Edge cases

- **Item definition removed in an update**: unknown-id policy decides
  keep/convert/refund; load must not crash.
- **Stack split/merge**: total count conserved exactly; test odd numbers.
- **Equip while dead/spectating**: reject or queue explicitly.
- **Consume at full health**: decide waste vs block; block is kinder.
- **Metadata on load from old schema**: defaults via migration, not nil
  crashes in UI.
- **Same item granted by two systems same frame**: mutator serialises;
  no yield means no interleave.

## Handoffs

- To **roblox-trading-system**: GUID instances and item locking are the
  foundation trading builds on.
- To **datastore-profileservice**: schema, migrations, session locking.
- To **roblox-combat-system**: equipped weapon definition and stats.
- To **monetization-gamepasses**: verified purchase → grant call.

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/roblox-inventory-system/SKILL.md`) or reference it from
your project instructions. Keep the item catalogue in version control;
id changes are save-breaking changes.

## FAQ

**Slots or weight?** Slots are easier to reason about and display; weight
suits survival games. Either way the server computes it from instances.

**Should grid order save?** Only as a view preference. The moment order
is authoritative data, drag-and-drop becomes an attack surface.

**One record per stack or per item?** Per stack for identical items,
per instance when metadata differs. Mixing both in one array is fine.

**Why GUIDs if items are not tradable?** Support, logs, equip references,
and future trading. Retrofitting identity after launch is a migration.

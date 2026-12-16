---
name: roblox-trading-system
description: "Use when building or fixing Roblox player-to-player trading: trade sessions, item locking/escrow, two-phase confirm, offer versioning, atomic swap with no yields, anti-dupe and anti-scam design, disconnect handling, and trade logging. Triggers: 'trading system', 'trade dupe', 'item duplication trade', 'trade scam', 'confirm trade', 'escrow items', 'trade window'."
license: MIT
---

# Roblox Trading System (atomic, anti-dupe, anti-scam)

## Purpose

Let two players exchange items/currency with three guarantees: nothing is
duplicated, nothing is lost, and neither side can be tricked by a
last-second offer change. Trading is the highest-risk system in most
Roblox games — every dupe and most scams live here — so it gets the
strictest design in the codebase.

The core mental model, in one sentence: **offered items are locked in
escrow, any offer change resets both confirmations, and the final swap
is one non-yielding server operation that either fully happens or does
not happen at all.**

## When to use

- Building player-to-player item/currency trading.
- Fixing a trade dupe, lost items on disconnect, or scam reports.
- Adding trade restrictions: level/account-age gates, item tradeability,
  currency caps, cooldowns after trades.
- Designing the trade UI flow: request, offer, confirm, final review.
- Reviewing any code that moves items between two players' profiles.

## When NOT to use

- Buying from an NPC/shop — single-player grant, see inventory and
  monetization skills.
- Auction house / marketplace listings — asynchronous escrow is a
  different (harder) design; do not improvise it from this skill.
- Gifting with no return offer — simpler, but still needs locking and
  logging; reuse the escrow ideas, not the full two-phase flow.
- Real-money or Robux trades between players. Roblox prohibits trading
  Robux/items for real money or off-platform value; never build features
  that facilitate that, and never take a "fee" in Robux outside approved
  systems. Check current Roblox Terms/Community Standards before adding
  any value-transfer feature.
- Platform avatar-item trading (Roblox's own trade system for limiteds)
  — that is Roblox-operated, not something your experience implements.

## Inputs to gather first

Ask or inspect before writing code:

1. **Tradeable assets**: which items (by definition flag), currency yes/no,
   caps per trade, max items per offer side.
2. **Eligibility**: minimum level/playtime/account age, trade bans,
   whether new players can receive (scam/alt-farming surface).
3. **Inventory model**: GUID instances exist? (Required — see inventory
   skill.) Stackable counts in offers: partial stacks allowed?
4. **Persistence**: profile session locking in place? Both players must
   have active sessions on this server for an in-server trade.
5. **Disconnect policy**: if either side leaves at any stage, trade
   cancels and locks release. Confirm no cross-server trade is promised.
6. **Scam history**: what tricks are players reporting (last-second swap,
   lookalike items, fake middleman)? Design against named tricks.
7. **Logging/support**: trade log retention, who can look up a trade,
   restoration policy (evidence bar, dupe risk of restoring).
8. **UI**: two offer panels, exact item identity display (name, rarity,
   metadata), confirm + final-confirm stages, change highlighting.

If inputs 1–4 are unknown, stop and ask. Trading on a non-GUID inventory
cannot be made dupe-proof or auditable.

## Core rules (non-negotiable)

1. **Escrow/locking.** The moment an item enters an offer, it is locked:
   cannot be dropped, consumed, equipped-and-used, sold, or offered in a
   second trade. Lock lives server-side (set of locked GUIDs per player
   or a flag checked by every inventory mutator). One active trade per
   player, enforced server-side.
2. **Offer versioning.** Every offer change increments a trade version
   and resets both players' confirmations to false. A confirmation is
   only valid for the exact version it was given on.
3. **Two-phase confirm.** Phase 1: both accept the current offer.
   Phase 2: final review screen showing the exact final exchange; both
   confirm again. Any change in either phase returns to phase 1 with
   confirmations cleared. This is the anti-last-second-swap rule.
4. **Atomic swap, no yields.** Final execution: re-validate everything
   (both present, sessions active, items still owned and locked,
   capacity for receivers, currency balances), then move all items and
   currency in one non-yielding sequence. No `task.wait`, no remote
   calls, no DataStore calls between first and last mutation.
5. **Re-validate at execution, not just at offer time.** State changes
   during negotiation (other systems, bugs, exploits). The swap trusts
   only what it re-checks in the atomic section.
6. **Capacity checked for both receivers before the swap.** A trade that
   would overflow a receiver is blocked with a clear message, never
   partially completed with items deleted.
7. **Cancel paths release locks.** Decline, timeout, disconnect, server
   shutdown, either player entering combat/death if designed: cancel,
   unlock, notify. Locks must never leak — a leaked lock bricks an item.
8. **Log every completed trade** server-side: timestamp, both UserIds,
   GUIDs and definition ids both ways, currency amounts, trade id.
   Logs are for support/fraud review; access-restricted, retained per a
   written policy.
9. **Exact-identity UI.** Show real item names, rarity, and metadata
   (enchant, durability, count) from server-replicated offer state.
   Lookalike-name and count tricks fail when the UI shows server truth
   and highlights what changed since last confirm.

## Workflow

### 1. Trade session object (server)

One table per active trade: id, playerA, playerB, offers
`{A = {guids..., currency=0}, B = {...}}`, version, confirms
`{A=false, B=false}`, phase, expiry time. Stored in a server registry
keyed by both players (one trade per player). All remotes reference the
session implicitly by sender — a client never names the other player or
trade id to act on.

### 2. Request and accept

- Request: validate target online, same server, neither in a trade,
  eligibility gates, request rate limit (trade-request spam is harassment).
- Target accepts/declines; requests expire. Blocking/muting a player
  blocks their trade requests if your game has block integration.

### 3. Building offers

- Add item: validate owned by sender, tradeable flag, not already
  offered, offer size cap; lock GUID; bump version; clear confirms;
  replicate offer state to both.
- Remove item: unlock, bump version, clear confirms, replicate.
- Set currency: validate balance and cap; same version/confirm reset.
- Stackables: offer records count; locked count cannot exceed owned;
  partial-stack offers reserve that count against consume/drop.

### 4. Confirm phases

- Confirm remote: record confirm for current version only.
- Both confirmed phase 1 → phase 2 final review (replicate exact final
  state; UI shows "you give X, you receive Y").
- Both confirmed phase 2 → execute. Any offer change attempt in phase 2
  either is rejected or drops back to phase 1 with confirms cleared —
  pick one, document it. (Dropping back is kinder; rejecting is clearer.)

### 5. Atomic execution

```text
re-validate: both present, profiles active, every GUID still owned by
  its offerer and locked to this trade, currency balances sufficient,
  receiver capacities sufficient
mutate (NO YIELD): remove items/currency from A, add to B;
  remove from B, add to A; clear locks; close session
log trade; replicate result to both; save via profile autosave/session
```

Order inside the atomic section does not matter because nothing can
interleave without a yield — that is the point. If any re-validation
fails, cancel cleanly with locks released and nothing moved.

### 6. Timeouts and disconnects

- Session expiry (e.g. a few minutes of inactivity): cancel + unlock.
- `PlayerRemoving`: if in a trade, cancel + unlock the other side's
  items immediately; the leaver's locks die with their session.
- Death/combat/teleport during trade: cancel or pause per design;
  default cancel — fewer states to audit.

### 7. Post-trade

- Cooldown before next trade if alt-farming is a concern.
- Both clients show a receipt summary matching the log.
- Analytics: trade completed event (server-side, no item-level spam).

### 8. Test like a duper and a scammer

- Spam confirm + add/remove in the same frame; version resets must win.
- Disconnect at every phase; items intact, locks released.
- Offer item, try to drop/consume/sell/equip-use it; all blocked.
- Second trade request while in a trade; blocked.
- Receiver inventory exactly full; trade blocked, nothing moved.
- Currency offer above balance via forged remote; rejected.
- Last-second swap drill: change offer after partner confirms; partner
  confirm must clear and change must highlight.

## Decision tables

### Event → session outcome

| Event | Outcome |
|---|---|
| Offer change (any) | Version +1, both confirms cleared |
| Both confirm phase 1 | Advance to final review |
| Both confirm phase 2 | Re-validate → atomic swap or clean cancel |
| Either declines/cancels | Cancel, unlock all, notify both |
| Either disconnects | Cancel, unlock remaining player's items |
| Timeout | Cancel, unlock all |
| Re-validation fails at swap | Cancel, nothing moved, reason logged |

### Scam trick → design counter

| Trick | Counter |
|---|---|
| Last-second item swap | Versioning + confirm reset + change highlight |
| Lookalike item / fake rarity | UI shows server definition name/rarity/metadata |
| Count trick (99 → 9) | Exact counts in final review, change highlight |
| "Trust trade" / middleman | No design fix; warnings, report path, never endorse |
| Currency display confusion | Formatted amounts, give/receive summary both phases |
| Lag-switch confirm | Server version check; stale confirms invalid |

### Eligibility gates (choose deliberately)

| Gate | Protects against | Cost |
|---|---|---|
| Min level/playtime to trade | Alt farming, throwaway scammers | New-player friction |
| Item tradeable flag | Quest/paid items leaking | Catalogue discipline |
| Per-trade caps | One-trade account stripping | Whale inconvenience |
| Post-trade cooldown | Rapid alt funneling | Minor friction |

## 100-point quality rubric

Score a trading implementation; below 80 = do not ship. Below 90 on a
game with valuable items = do not ship either.

| Area | Points | Full marks look like |
|---|---|---|
| Locking/escrow | 20 | Offered items unusable elsewhere; one trade per player |
| Atomic swap | 20 | Re-validate + mutate, zero yields, all-or-nothing |
| Versioning/confirms | 15 | Any change resets confirms; two-phase final review |
| Validation | 15 | Ownership, tradeable, caps, capacity, balances re-checked |
| Cancel/disconnect | 10 | Every exit path unlocks; no leaked locks |
| Anti-scam UI | 10 | Server-truth identity/counts, change highlighting |
| Logging/support | 5 | Complete trade log, restricted lookup, policy written |
| Abuse testing | 5 | Dupe/scam/disconnect drills pass |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- Trade session shape (server only)
-- session = {
--   Id = guid, A = playerA, B = playerB,
--   Offers = { A = { Guids = {}, Currency = 0 },
--              B = { Guids = {}, Currency = 0 } },
--   Version = 1, Phase = 1,
--   Confirms = { A = false, B = false }, -- valid only for Version
--   ExpiresAt = os.clock() + 180,
-- }
-- LockedGuids[player] = { [guid] = sessionId }
-- Any offer mutation: Version += 1; Confirms.A = false; Confirms.B = false
```

## Full template (production-shaped)

```lua
-- ServerScriptService/TradeService.lua (ModuleScript, server only)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerData = require(game.ServerScriptService.PlayerData)
local Items = require(ReplicatedStorage.Items)

local StateRemote = ReplicatedStorage.Remotes.TradeState
local MAX_ITEMS_PER_SIDE = 12

local sessionsByPlayer = {} -- [Player] = session
local locked = {}           -- [Player] = { [guid] = true }

local Trade = {}

local function replicate(session)
	for _, p in { session.A, session.B } do
		StateRemote:FireClient(p, {
			version = session.Version, phase = session.Phase,
			offers = session.Offers, confirms = session.Confirms,
		})
	end
end

local function bump(session)
	session.Version += 1
	session.Confirms.A, session.Confirms.B = false, false
	session.Phase = 1
end

local function findOwned(player, guid)
	local profile = PlayerData.Get(player)
	if not profile or not profile:IsActive() then return nil end
	for _, rec in profile.Data.Inventory do
		if rec.g == guid then return profile, rec end
	end
	return nil
end

function Trade.AddItem(player, guid)
	local session = sessionsByPlayer[player]
	if not session or typeof(guid) ~= "string" then return false end
	local side = (player == session.A) and "A" or "B"
	local offer = session.Offers[side]
	if #offer.Guids >= MAX_ITEMS_PER_SIDE then return false end
	if locked[player] and locked[player][guid] then return false end
	local _, rec = findOwned(player, guid)
	if not rec then return false end
	local def = Items[rec.id]
	if not def or def.Tradeable == false then return false end
	locked[player] = locked[player] or {}
	locked[player][guid] = true -- escrow: mutators must check this
	table.insert(offer.Guids, guid)
	bump(session)
	replicate(session)
	return true
end

local function cancel(session, reason)
	for _, p in { session.A, session.B } do
		if locked[p] then
			local side = (p == session.A) and "A" or "B"
			for _, guid in session.Offers[side].Guids do
				locked[p][guid] = nil
			end
		end
		sessionsByPlayer[p] = nil
		if p.Parent == Players then
			StateRemote:FireClient(p, { kind = "cancelled", reason = reason })
		end
	end
end

local function execute(session)
	-- Re-validate EVERYTHING, then mutate with NO yield in between.
	local sides = { { p = session.A, o = session.Offers.A, other = session.B },
		{ p = session.B, o = session.Offers.B, other = session.A } }
	local records = {}
	for _, s in sides do
		local profile = PlayerData.Get(s.p)
		if not profile or not profile:IsActive() then
			return cancel(session, "session_lost")
		end
		if profile.Data.Coins < s.o.Currency then
			return cancel(session, "insufficient_currency")
		end
		for _, guid in s.o.Guids do
			local _, rec = findOwned(s.p, guid)
			if not rec or not (locked[s.p] and locked[s.p][guid]) then
				return cancel(session, "item_missing")
			end
			records[guid] = rec
		end
	end
	-- Capacity pre-check for both receivers happens here too
	-- (inventory count + incoming - outgoing <= cap), before mutating.

	-- ===== ATOMIC SECTION: no yields from here to session close =====
	for _, s in sides do
		local from = PlayerData.Get(s.p)
		local to = PlayerData.Get(s.other)
		from.Data.Coins -= s.o.Currency
		to.Data.Coins += s.o.Currency
		for _, guid in s.o.Guids do
			local rec = records[guid]
			for i, r in from.Data.Inventory do
				if r.g == guid then table.remove(from.Data.Inventory, i) break end
			end
			table.insert(to.Data.Inventory, rec) -- same GUID, new owner
			locked[s.p][guid] = nil
		end
	end
	sessionsByPlayer[session.A], sessionsByPlayer[session.B] = nil, nil
	-- ===== END ATOMIC SECTION =====
	-- Log: timestamp, UserIds, GUIDs+ids both ways, currency, session.Id
	replicate(session)
end

function Trade.Confirm(player, version)
	local session = sessionsByPlayer[player]
	if not session or version ~= session.Version then return false end
	local side = (player == session.A) and "A" or "B"
	session.Confirms[side] = true
	if session.Confirms.A and session.Confirms.B then
		if session.Phase == 1 then
			session.Phase = 2
			session.Confirms.A, session.Confirms.B = false, false
			replicate(session)
		else
			execute(session)
		end
	else
		replicate(session)
	end
	return true
end

function Trade.Init()
	Players.PlayerRemoving:Connect(function(player)
		local session = sessionsByPlayer[player]
		if session then cancel(session, "partner_left") end
		locked[player] = nil
	end)
end

-- Inventory mutators (drop/consume/sell) must consult this:
function Trade.IsLocked(player, guid)
	return locked[player] ~= nil and locked[player][guid] == true
end

return Trade
```

Notes: stackable partial offers need locked-count reservation, not just
a GUID flag — extend `locked` to counts for stackables. Currency is a
profile number moved inside the same atomic section; never use a
separate "pay" remote.

## Synthetic examples (labelled)

### Synthetic example A — the yield dupe

*Synthetic, invented for illustration; no real game or player.*
Swap code removes item from A, `task.wait()`s for a sparkle effect, then
adds to B. A disconnects during the wait; profile saves without the
item, B never receives it — or, in the mirrored bug, B receives it and
A's save still has it: dupe. Fix: effects after the atomic section,
never inside it.

### Synthetic example B — confirm without version

*Synthetic, invented for illustration.*
Confirms are booleans with no version. A confirms, B swaps a rare item
for a lookalike common, A's confirm still stands, trade executes.
Fix: versioned confirms, reset on any change, final review phase,
change highlighting in UI.

## Failure modes

- **Yield inside swap** → dupe or loss on disconnect/save timing.
- **No locking** → offered item dropped/consumed/sold mid-trade.
- **Unversioned confirms** → last-second swap scams.
- **Validation only at offer time** → state changed before execution.
- **Capacity not pre-checked** → receiver overflow deletes items.
- **Leaked locks on cancel paths** → permanently bricked items.
- **Client-named partner/trade id** → acting on someone else's session.
- **No trade log** → scam/dupe reports unresolvable, restorations guessy.
- **Restoring items without invalidating dupes** → support becomes the
  dupe source.
- **Facilitating off-platform/Robux-for-items trades** → policy violation;
  design and messaging must not enable it.

## Prompt snippets

- "Audit this trading code for dupes: find every yield between validation
  and mutation, every unlock path, every way an offered item can be used
  elsewhere."
- "Add offer versioning + two-phase confirm to this trade session. Any
  change resets confirms; stale-version confirms are rejected."
- "Design trade eligibility gates and caps for a game where alts farm
  tradable items. Trade-offs per gate."
- "Write the disconnect/timeout/decline cancel paths and prove locks
  cannot leak. Include a test list."

## Metrics to watch

- Trades completed/cancelled by reason; cancel spikes after updates.
- Re-validation failures at execution (should be rare; spikes = bug or
  active exploit attempt).
- Items/currency moved per item id vs designed sources (economy leaks).
- Scam reports per 1,000 trades, by trick type, to prioritise UI fixes.
- Accounts trading immediately after creation (alt-funnel signal).
- Lock-leak reports ("item stuck") — target zero, treat each as a bug.

Do not invent acceptable scam/dupe rates; any confirmed dupe is a
stop-and-fix incident, and rates are measured on your own logs.

## Tools

- GUID inventory + session-locked profiles (inventory/datastore skills).
- Trade log store (DataStore or external logging) with restricted lookup
  by UserId/GUID/trade id.
- Studio two-client trade drills, including forced disconnects.
- Admin trade-ban flag checked at request and execution.

## Guardrails

- Never yield inside the swap; never split it across remotes.
- Never let an offered item be used, dropped, or re-offered.
- Never execute on stale confirms or un-revalidated state.
- Never build or advertise real-money/Robux/off-platform item trading.
- Never restore traded items without log evidence and dupe invalidation.

## Checklist

- [ ] GUID instances; tradeable flag per definition; caps set
- [ ] One trade per player; offered items locked server-side
- [ ] Offer versioning; any change resets both confirms
- [ ] Two-phase confirm with exact final review
- [ ] Execution re-validates ownership, locks, balances, capacity
- [ ] Atomic swap: zero yields, all-or-nothing
- [ ] Cancel/timeout/disconnect unlock everything, every time
- [ ] UI shows server-truth names/rarity/counts; changes highlighted
- [ ] Complete trade log; restricted support lookup; policy written
- [ ] Dupe/scam/disconnect drill suite passes

## Ask first

- Before making previously untradeable items tradeable (economy shock).
- Before raising caps or removing eligibility gates live.
- Before any item restoration or trade reversal for real players.
- Before adding currency to trades if items-only today.

## Edge cases

- **Both players offer the same stackable**: counts reserve separately;
  net movement still atomic.
- **Receiver becomes full via another grant mid-negotiation**:
  re-validation catches it; clean cancel, nothing moved.
- **Player trades with an alt on same server**: allowed by mechanics;
  gates/cooldowns/logs are the policy layer.
- **Server shutdown mid-negotiation**: cancel; locks die with sessions;
  no swap without execution.
- **Item metadata (enchant) display**: final review shows it; hidden
  metadata is a scam vector.
- **Trade request spam**: rate limit + block integration.

## Handoffs

- To **roblox-inventory-system**: GUIDs, locking checks in mutators.
- To **datastore-profileservice**: session locks both profiles rely on.
- To **anti-exploit-security**: forged remotes, alt-farming patterns.
- To **roblox-community-discord**: scam-report intake and warnings
  (never resolve trades or move items via Discord).

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/roblox-trading-system/SKILL.md`) or reference it from
your project instructions. Trading changes get the drill suite run
before publish, every time.

## FAQ

**Cross-server trading?** A different, much harder design (escrow store,
claim flow, failure recovery). Do not stretch this skill to cover it
without a dedicated design review.

**Should trades have a tax/fee?** In-game currency sink fees are a design
choice; disclose in final review. Never a Robux fee outside approved
systems.

**One confirm or two?** Two. The final review phase is what defeats
last-second swaps; removing it for "friction" re-opens the main scam.

**What if a dupe is confirmed live?** Disable trading first, then fix.
Every hour trading stays open multiplies cleanup.

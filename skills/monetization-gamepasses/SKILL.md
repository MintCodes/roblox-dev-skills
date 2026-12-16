---
name: monetization-gamepasses
description: "Use when adding Roblox monetization: gamepasses vs developer products, UserOwnsGamePassAsync with pcall and caching, PromptGamePassPurchaseFinished, a single ProcessReceipt handler with PurchaseId idempotency, product config, GetProductInfo pricing, paid random items odds and PolicyService restrictions, Premium payouts, and fair shop UI. Triggers: 'gamepass', 'dev product', 'ProcessReceipt', 'players not receiving purchase', 'paid random items', 'Robux shop'."
license: MIT
---

# Monetization: Gamepasses & Developer Products

## Purpose

Sell things in a Roblox experience without losing purchases, double-granting
them, or designing a shop players resent. The technical heart is receipt
handling: Roblox can deliver a purchase receipt more than once, servers
crash, and players leave mid-grant. Correct code treats every purchase as
"grant exactly once, durably, then acknowledge" — in that order.

One-sentence model: **gamepasses are permanent ownership to check;
developer products are consumable receipts to process idempotently.**

## When to use

- Adding a first gamepass, dev product, or in-experience shop.
- Debugging "player paid but got nothing" or double grants.
- Reviewing `ProcessReceipt`, purchase prompts, or ownership checks.
- Adding paid random items (crates/gacha-style) and checking policy duties.
- Displaying prices, designing shop UI, or planning Premium benefits.
- Auditing fairness: what is sold, what stays earnable, what is pay-to-win.

## When NOT to use

- For off-platform payments or selling Robux/items outside Roblox systems.
  Use platform monetization only.
- For pricing strategy as market research. This skill covers correct
  implementation and fair design; it does not invent market prices. Any
  example prices here are synthetic and labelled.
- For ads, sponsorships, or brand deals — different rules and contracts.
- To design manipulative dark patterns (fake discounts, hidden odds,
  pressure timers aimed at children). This skill explicitly refuses that
  direction; see Guardrails.
- For trading/economy design beyond purchase grants.

## Inputs to gather first

1. **Catalog**: what is sold, permanent or consumable, and its product/pass
   ID (created in Creator Dashboard / Open Cloud, recorded in one config).
2. **Grant logic**: exactly what each purchase gives, and where it is stored
   (profile data — see datastore skill).
3. **Existing receipt code**: is there already a `ProcessReceipt`? There
   must be exactly one; find it before adding another.
4. **Randomness**: any paid random items? Odds, restrictions, disclosures?
5. **Audience/regions**: PolicyService restrictions vary by player; design
   for restricted players from the start.
6. **Fairness line**: what must remain earnable/free (core progression,
   competitive basics)?
7. **Support process**: how purchase problems are investigated (PurchaseId,
   logs, grant records).

## Core rules (non-negotiable)

1. **Exactly ONE `ProcessReceipt` handler, on the server.** Assigning
   `MarketplaceService.ProcessReceipt` twice means the second assignment
   wins and the first product line silently breaks. One dispatcher routes
   by `ProductId`.
2. **Idempotency by PurchaseId.** Record processed `PurchaseId`s in the
   player's profile data. If a receipt arrives again with a recorded ID,
   return `PurchaseGranted` without granting twice.
3. **Grant and save before acknowledging.** Apply the grant to active
   profile data and record the PurchaseId, *then* return
   `Enum.ProductPurchaseDecision.PurchaseGranted`. If anything is not
   ready (profile not loaded, grant failed), return `NotProcessedYet` so
   Roblox retries later instead of the purchase vanishing.
4. **Ownership checks are pcall-wrapped and cached.**
   `UserOwnsGamePassAsync` can error; wrap in `pcall`, cache the result
   per session, and refresh on purchase-finished events. Never call it in
   a loop or per frame.
5. **One config module for IDs.** Every pass/product ID lives in a single
   server-readable config (client may read IDs/prices for UI, never grant
   logic). No magic numbers scattered through scripts.
6. **Prices from `GetProductInfo`, not hardcoded.** Displayed prices must
   match what Roblox charges; fetch product info (pcall, cache) and format
   from it. Hardcoded UI prices drift from dashboard changes.
7. **Paid random items: disclose odds, respect restrictions.** Show the
   odds for paid random items in the UI, and check
   `PolicyService:ArePaidRandomItemsRestricted(player)` (pcall) — if
   restricted for that player, do not sell them paid random items.
8. **Fair design.** Do not paywall competitive basics or core progression
   in a way that makes free players fodder. Sell convenience, cosmetics,
   content, and time — not wins over other players. (Design guidance, not
   a platform rule; apply it deliberately.)

## Gamepass vs developer product

| Aspect | Gamepass | Developer product |
|---|---|---|
| Nature | Permanent, one-time ownership | Consumable, buyable repeatedly |
| Examples | VIP, 2× slots, extra save slot | Coins pack, revive, crate key |
| Check | `UserOwnsGamePassAsync` (pcall + cache) | Receipt via `ProcessReceipt` |
| Grant timing | On join + on purchase finished | In receipt handler, idempotently |
| Refund/revoke | Ownership can change; recheck per session | Receipt already granted; handle via policy |
| Duplicate risk | Low (boolean ownership) | High without PurchaseId records |
| Price display | `GetProductInfo(id, Enum.InfoType.GamePass)` | `GetProductInfo(id, Enum.InfoType.Product)` |
| Prompt | `PromptGamePassPurchase` | `PromptProductPurchase` |
| Finished event | `PromptGamePassPurchaseFinished` | Receipt is the source of truth |

Rule of thumb: if a player should own it forever and you check ownership,
it is a gamepass. If each purchase delivers a consumable amount, it is a
developer product. Subscriptions are a third category with their own APIs;
do not fake them with either of the above.

## Workflow

### 1. Create products and centralise config

- Create passes/products in Creator Dashboard; copy IDs into one config
  module with names, grant keys, and UI metadata (not prices).
- Name grant keys stably (`coins_1000`); renaming a key orphans receipts.

### 2. Gamepass ownership

- On join (after profile load), pcall `UserOwnsGamePassAsync` for each
  relevant pass; cache booleans in a per-player table.
- On `PromptGamePassPurchaseFinished(player, passId, wasPurchased)`, if
  purchased, update cache and apply benefits immediately.
- Benefits are applied server-side from the cache; client UI only reflects.
- On error from the ownership check: treat as "unknown", retry later, do
  not strip benefits a player may own, and do not grant on error either.

### 3. Developer product receipts

- Single `ProcessReceipt` dispatcher; look up product by `ProductId`.
- Find the player; if absent or profile not active → `NotProcessedYet`.
- If `PurchaseId` already recorded → `PurchaseGranted` (no re-grant).
- Apply grant + record PurchaseId in profile data (no yield between check
  and write), then return `PurchaseGranted`.
- Unknown ProductId: log it and return `NotProcessedYet` (do not
  acknowledge a purchase you did not grant) while you investigate.
- Keep PurchaseId history bounded but sufficient (e.g. recent N IDs per
  player, sized generously; receipts retry for a limited window).

### 4. Shop UI

- Client requests prompt via `MarketplaceService:Prompt...`; the prompt
  itself is platform UI. Your UI shows name, icon, price from
  `GetProductInfo`, ownership state for passes, and odds for random items.
- Disable/annotate buy buttons for owned passes ("Owned").
- Handle restricted players: hide or disable paid random items with a
  plain explanation, per PolicyService result.
- Never fake a discount: show a strikethrough price only if it is a real
  previous price you actually charged.

### 5. Paid random items

- Compute odds from the actual loot table; display them where the player
  decides, in percentages a child can parse.
- Check `ArePaidRandomItemsRestricted` per player (pcall, cache per
  session); restricted → no sale of paid random items to that player.
- Consider non-random alternatives (direct purchase) — fairer and simpler.
- Log rolls server-side so support can verify outcomes.

### 6. Premium payouts

- Roblox Premium members generate engagement-based payouts to experiences
  they spend time in; you do not charge for this directly.
- You may offer Premium-only cosmetic/convenience benefits; check
  `player.MembershipType` server-side, never client claims.
- Do not design AFK-farming loops to farm Premium payouts; design a game
  Premium members genuinely play. (Exact payout formulas are platform
  business; do not quote rates you have not verified in current docs.)

### 7. Testing

- Test in a private/test experience or with test purchases where possible;
  remember real purchases spend real Robux.
- Test: first grant, duplicate receipt (simulate by calling handler logic
  with same PurchaseId in a test harness), profile-not-loaded receipt,
  purchase while leaving, owned-pass UI, restricted-player UI.
- Verify prices in UI match dashboard after a price change (GetProductInfo
  cache refresh).

## Decision tables

### Receipt outcome → return value

| Situation | Return |
|---|---|
| Grant applied + PurchaseId recorded | `PurchaseGranted` |
| PurchaseId already recorded | `PurchaseGranted` (no re-grant) |
| Player not in server / profile not loaded | `NotProcessedYet` |
| Grant logic errored | `NotProcessedYet` + log |
| Unknown ProductId | `NotProcessedYet` + log + investigate |

### What to sell how

| Offer | Vehicle | Fairness note |
|---|---|---|
| Permanent VIP area | Gamepass | Cosmetic/social, low harm |
| Extra inventory slots | Gamepass | Convenience; base slots must suffice |
| Currency pack | Dev product | Cap impact on competitive balance |
| Revive / retry | Dev product | Avoid punishing design that forces buys |
| Random crate | Dev product + odds + policy check | Prefer direct-purchase alternative |
| Strongest weapon, PvP | Neither | Pay-to-win basic; do not sell |

## 100-point quality rubric

Score the monetization implementation; below 80 = do not launch sales.

| Area | Points | Full marks look like |
|---|---|---|
| Receipt correctness | 30 | One ProcessReceipt, PurchaseId idempotency, grant+record before PurchaseGranted, NotProcessedYet on not-ready |
| Gamepass handling | 15 | pcall + cache, purchase-finished refresh, server-side benefits |
| Config & pricing | 15 | One config module, GetProductInfo prices, no hardcoded UI prices |
| Paid random items | 15 | Odds disclosed from real table, PolicyService restriction enforced |
| Fair design | 15 | No pay-to-win basics, core progression earnable, no dark patterns |
| Shop UX & support | 10 | Owned states, clear UI, logs/PurchaseId trail for support |
| **Total** | **100** | |

## Short template (config + prompt)

```lua
-- ReplicatedStorage/MonetizationConfig.lua (IDs are public; grants are not)
return {
	GamePasses = {
		VIP = { Id = 0, Key = "vip" }, -- replace 0 with real ID
	},
	Products = {
		Coins1000 = { Id = 0, Key = "coins_1000", Coins = 1000 },
	},
}
```

## Full template (ownership cache + single ProcessReceipt)

```lua
-- ServerScriptService/Monetization.server.lua
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local Config = require(game.ReplicatedStorage.MonetizationConfig)
local PlayerData = require(game.ServerScriptService.PlayerData)

local passCache = {} -- [Player] = { [passKey] = boolean }
local randomRestricted = {} -- [Player] = boolean

local function checkPass(player, pass)
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.Id)
	end)
	if not ok then return nil end -- unknown; do not grant or strip
	passCache[player] = passCache[player] or {}
	passCache[player][pass.Key] = owns
	return owns
end

local function applyPassBenefits(player)
	-- Server-side only: read passCache[player], grant VIP tag/area/etc.
end

Players.PlayerAdded:Connect(function(player)
	for _, pass in Config.GamePasses do
		task.spawn(function()
			checkPass(player, pass)
			applyPassBenefits(player)
		end)
	end
	local ok, restricted = pcall(function()
		return PolicyService:ArePaidRandomItemsRestricted(player)
	end)
	randomRestricted[player] = ok and restricted or true -- fail safe
end)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(
	function(player, passId, wasPurchased)
		if not wasPurchased then return end
		for _, pass in Config.GamePasses do
			if pass.Id == passId then
				passCache[player] = passCache[player] or {}
				passCache[player][pass.Key] = true
				applyPassBenefits(player)
			end
		end
	end)

Players.PlayerRemoving:Connect(function(player)
	passCache[player] = nil
	randomRestricted[player] = nil
end)

-- Product lookup by ID, built once from the single config.
local productById = {}
for _, product in Config.Products do
	productById[product.Id] = product
end

local function grantProduct(profile, product)
	-- Mutate profile.Data only; no yields in here.
	if product.Coins then
		profile.Data.Coins += product.Coins
	end
end

-- Exactly ONE ProcessReceipt assignment in the whole experience.
MarketplaceService.ProcessReceipt = function(receipt)
	local product = productById[receipt.ProductId]
	if not product then
		warn("Unknown ProductId", receipt.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local profile = PlayerData.Get(player)
	if not profile or not profile:IsActive() then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local processed = profile.Data.ProcessedPurchases or {}
	profile.Data.ProcessedPurchases = processed
	if processed[receipt.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- already done
	end
	-- Grant + record first, acknowledge second. No yield between.
	local ok = pcall(grantProduct, profile, product)
	if not ok then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	processed[receipt.PurchaseId] = os.time()
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
```

```lua
-- Client shop price display: fetch, cache, never hardcode.
local MarketplaceService = game:GetService("MarketplaceService")
local priceCache = {}
local function getPrice(id, infoType)
	if priceCache[id] then return priceCache[id] end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(id, infoType)
	end)
	if ok and info then
		priceCache[id] = info.PriceInRobux
		return info.PriceInRobux
	end
	return nil -- UI shows "—" rather than a wrong price
end
```

Profile template must include `ProcessedPurchases = {}` so Reconcile adds
it to old saves (see datastore skill).

## Synthetic examples (labelled)

### Synthetic example A — the vanishing purchase

*Synthetic, invented for illustration; prices/IDs are not real.*
A receipt handler grants coins, then yields saving, then returns
`PurchaseGranted`. The server crashes during the yield; on retry the
PurchaseId was never recorded, so the player is granted twice — or, in the
mirror-image bug, the handler acknowledges first and grants after, and a
crash loses the purchase entirely. Fix: grant + record PurchaseId in
active profile data, then acknowledge; otherwise `NotProcessedYet`.

### Synthetic example B — synthetic shop pricing

*Synthetic example prices only, invented for layout illustration: a "VIP"
pass shown at 199 Robux and a coin pack at 49 Robux.* The lesson is not the
numbers; it is that the UI fetched both via `GetProductInfo`, so when the
team later changed dashboard prices, the shop updated itself and no player
saw a stale hardcoded price.

## Failure modes

- **Two ProcessReceipt assignments** → one product line silently dead.
- **Acknowledge before grant/record** → paid, nothing received.
- **No PurchaseId record** → duplicate grants on receipt retry.
- **Granting to a not-loaded profile** → grant overwritten by load.
- **Uncached UserOwnsGamePassAsync in loops** → throttling, errors, lag.
- **No pcall on ownership/policy/info calls** → one error breaks the shop.
- **Hardcoded prices** → UI/dashboard mismatch, angry players, refunds.
- **Paid random items without odds or restriction check** → policy breach.
- **IDs scattered as magic numbers** → wrong-product grants after edits.
- **Client-decided grants** ("client says purchase succeeded") → free
  everything for exploiters. Receipts and ownership are server facts.

## Prompt snippets

- "Audit monetization: count ProcessReceipt assignments, trace one receipt
  end-to-end, check PurchaseId idempotency and NotProcessedYet paths."
- "Add a dev product {key} granting {reward}: config entry, grant function,
  receipt routing, shop button with GetProductInfo price."
- "Add paid random item {name}: loot table, odds display text computed
  from the table, PolicyService restriction handling in UI and server."
- "Review this shop for pay-to-win basics and dark patterns; propose fair
  alternatives that still monetize cosmetics/convenience."

## Metrics to watch

- Receipt outcomes: granted / not-processed-yet / unknown product counts.
- Duplicate-receipt hits (idempotency working) and grant-error rate.
- Purchase-to-grant latency; support tickets per 1,000 purchases.
- Conversion by product and refund rate (quality signal, not just revenue).
- Restricted-player share seeing paid-random UI (should be zero sales).
- Premium engagement time, without designing AFK farms.

## Tools

- Creator Dashboard for creating passes/products and changing prices.
- One config module in the repo; IDs reviewed in PRs like code.
- Server logs keyed by PurchaseId for support investigations.
- Test experience / private server for purchase-flow rehearsals.
- PolicyService + current Roblox policy docs for random-item rules —
  re-check at implementation time; rules change.

## Guardrails

- No dark patterns: no fake discounts, hidden odds, misleading timers, or
  purchase prompts designed to trick children into misclicks.
- Odds shown must equal the real loot table; update both together.
- Restricted players are not sold paid random items, full stop.
- Grants only from server-verified receipts/ownership, never client claims.
- Support can trace any purchase by PurchaseId; keep that trail.
- Do not quote Premium payout rates or market prices from memory; verify
  in current official docs or label numbers synthetic.

## Checklist

- [ ] Exactly one ProcessReceipt, server-side, routing by ProductId
- [ ] PurchaseId recorded in profile; duplicates acknowledged, not re-granted
- [ ] Grant+record before PurchaseGranted; NotProcessedYet when not ready
- [ ] UserOwnsGamePassAsync pcall-wrapped and cached per session
- [ ] PromptGamePassPurchaseFinished updates cache and benefits
- [ ] Single config module for all IDs; no magic numbers
- [ ] Prices via GetProductInfo (pcall + cache), none hardcoded in UI
- [ ] Paid random odds disclosed; ArePaidRandomItemsRestricted enforced
- [ ] No pay-to-win basics; core progression earnable
- [ ] Owned states, restricted states, and error states handled in UI
- [ ] Logs support PurchaseId investigations

## Ask first

- Before changing prices on live products (UI, announcements, fairness).
- Before adding paid random items or changing odds/loot tables.
- Before removing a product players already own benefits from.
- Before any "limited time" pressure mechanic.
- Before granting compensation for purchase bugs at scale.

## Edge cases

- **Player leaves mid-purchase**: receipt retries next session; profile
  must be loaded before granting — `NotProcessedYet` until then.
- **Purchase in another place** of the same experience: receipts route to
  the place/server handling them; ensure config/grants exist everywhere
  the product can be bought, or restrict prompts to one place.
- **Pass bought while offline / gifted**: ownership check on join covers it.
- **Price changed mid-session**: cached GetProductInfo may be stale;
  refresh cache on shop open if accuracy matters more than call volume.
- **ProcessedPurchases growth**: prune old IDs on a generous schedule;
  never prune so aggressively that a retry double-grants.
- **Restricted region + random items already owned**: restriction is about
  selling; handle owned-item use per current policy docs.

## Handoffs

- To **datastore-profileservice**: `ProcessedPurchases` in template,
  Reconcile for old saves, grants through checked profile mutators.
- To **anti-exploit-security**: shop remotes validate IDs server-side;
  purchase prompts are not a substitute for grant validation.
- To support/community: purchase-problem process, odds page, fairness
  statement for the shop.

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/monetization-gamepasses/SKILL.md`) or reference it from
your project instructions. Keep the monetization config module as the
single source of IDs alongside it.

## FAQ

**Why did my second product stop granting?** Almost certainly a second
`ProcessReceipt` assignment overwrote the first. One dispatcher, always.

**Player paid and got nothing — where do I look?** Logs by PurchaseId:
was the receipt seen, was the profile loaded, did grant error, what was
returned? `NotProcessedYet` means Roblox will retry; `PurchaseGranted`
without a record means the bug is in grant ordering.

**Gamepass or dev product for 2× coins?** Permanent multiplier = gamepass
(ownership check). One-time coin amount = dev product (receipt).

**Can I hardcode prices if I never change them?** You will change them, or
a teammate will. Fetch with GetProductInfo and cache.

**Do I need odds if the random item is cheap?** If it is a paid random
item, disclose odds and respect restrictions regardless of price. Check
current policy docs at build time.

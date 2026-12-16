# Remote Events Cheatsheet

Client ↔ server communication in Roblox. Docs:
https://create.roblox.com/docs/scripting/events/remote

**The one rule:** the client is hostile territory. Exploiters can fire
any remote with any arguments, as often as they like. The server
decides what is true; the client only *asks*.

## Which one do I use?

| Tool | Direction | Waits for reply? | Use for |
|---|---|---|---|
| `RemoteEvent` | both | No | "I clicked buy", "play this effect" |
| `RemoteFunction` | both | **Yes, yields** | "Give me my inventory" (sparingly) |
| `UnreliableRemoteEvent` | both | No, may drop/reorder | Frequent small updates (aim direction, footsteps) |
| `BindableEvent` | same side only | No | Server↔server or client↔client signals |
| Attributes | server → all | No | Replicated state on an instance (Health, Level) |

Prefer RemoteEvent + a reply RemoteEvent over RemoteFunction: a
RemoteFunction handler that errors or never returns leaves the caller
yielding, and server→client RemoteFunctions can hang if the client
never answers. Never invoke a RemoteFunction on the client from the
server expecting a trustworthy answer.

## Setup

Put remotes in `ReplicatedStorage` (both sides can see them), grouped
in a `Remotes` folder. Name them by intent: `BuyItemRequest`,
`CoinsUpdated`. Create them in Studio/Rojo — don't create remotes from
client code.

## Client → server (the dangerous direction)

```lua
-- Client (LocalScript)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local buyRequest = ReplicatedStorage.Remotes.BuyItemRequest

buyButton.MouseButton1Click:Connect(function()
	buyRequest:FireServer("sword_01")  -- send an ID, not a price!
end)
```

```lua
-- Server (Script) — validate EVERYTHING
local ITEMS = { sword_01 = { Price = 100 }, shield_01 = { Price = 250 } }
local lastBuy: { [Player]: number } = {}

buyRequest.OnServerEvent:Connect(function(player: Player, itemId: unknown)
	-- 1. Type check
	if typeof(itemId) ~= "string" then return end
	-- 2. Allowlist: does this item exist? (server owns prices)
	local item = ITEMS[itemId]
	if not item then return end
	-- 3. Rate limit per player
	local now = os.clock()
	if lastBuy[player] and now - lastBuy[player] < 0.5 then return end
	lastBuy[player] = now
	-- 4. Game state checks: alive? near the shop? enough coins?
	-- 5. Only now mutate server state
end)
```

Note: `player` is filled in by Roblox and **can be trusted**. Every
argument after it came from the client and cannot.

### Server validation checklist
- [ ] `typeof` every argument (string/number/boolean/Instance…)
- [ ] Numbers: range-check, reject NaN (`x ~= x`) and infinity
- [ ] Strings: allowlist IDs or length-cap; never use as code/paths
- [ ] Instances: check it's the *kind* you expect and in an allowed
      place (e.g. inside the shop folder, owned by this player)
- [ ] Distance: is the character actually near the thing?
- [ ] Cooldown/rate limit per player per remote
- [ ] State: enough currency, item not already owned, game phase right
- [ ] Never accept: prices, damage amounts, "I won", positions to
      teleport to, user IDs of other players to act on

## Server → client

```lua
-- Server
coinsUpdated:FireClient(player, newBalance)     -- one player
roundStarted:FireAllClients(roundNumber)        -- everyone

-- Client
coinsUpdated.OnClientEvent:Connect(function(balance: number)
	coinsLabel.Text = tostring(balance)
end)
```

`FireAllClients` costs bandwidth × player count. Send small payloads,
only when something changed — not every frame. For per-frame-ish data
use `UnreliableRemoteEvent` and accept drops.

## Limits & behaviour (accurate as of Dec 2026 — re-check docs)

- Client→server remotes are throttled at roughly **500 requests per
  second per client**, shared across all RemoteEvents (and separately
  for UnreliableRemoteEvents). Over the limit, RemoteEvent calls are
  delayed/queued rather than instantly dropped — spam makes actions
  arrive late, which is another reason to rate-limit in your handler.
- `UnreliableRemoteEvent` payloads over **1,000 bytes are dropped**,
  and messages may arrive out of order or not at all.
- Arguments are copied across the boundary: tables arrive as copies,
  metatables and functions do not survive (functions arrive as nil),
  and Instances only pass if the other side can see them.
- Keep tables flat and simple: arrays or string-keyed dictionaries.
  Mixed keys, nil holes, and Instance/function keys mangle in transit.
- If no listener is connected yet, RemoteEvent invocations queue
  briefly; connect your handlers early (bootstrap scripts first).

## Patterns that work

**Request/response without RemoteFunction**
```lua
-- Client fires GetInventoryRequest; server replies on
-- InventoryUpdated:FireClient(player, items). Client renders on reply.
-- Also fire InventoryUpdated whenever inventory changes server-side,
-- so the client never needs to poll.
```

**Server-authoritative state + client prediction**
Client plays the animation/sound instantly (feels responsive), server
validates and applies the real result, then replicates truth back.
If the server says no, the client rolls back the cosmetic effect.

**One remote per intent, not one mega-remote**
`FireServer("buy", ...)` / `FireServer("sell", ...)` string-switching
is harder to validate and rate-limit than separate remotes. Separate
remotes, each with its own handler and cooldown.

## Testing like an exploiter

In Studio, open the Developer Console / command bar as the client and
fire your own remotes with garbage: wrong types, negative numbers,
huge numbers, other players' items, 100 fires in a loop. Your server
should shrug at all of it. If a test fire gives you free coins, an
exploiter will find it on day one.

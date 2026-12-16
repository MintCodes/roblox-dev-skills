---
name: roblox-liveops-events
description: "Use when running a live Roblox game: scheduled events, cross-server announcements with MessagingService, shared state with MemoryStoreService, update cadence, patch notes, seasonal content, and keeping a live game healthy without breaking saves."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox live operations and events

## When to use

- The game is published and needs a reason to come back.
- You want a weekend event, a double-XP hour, or a seasonal update.
- Every server needs to know something at the same time.
- A patch might break existing saves and you need a rollback plan.
- Players are asking "what is new" and you have no answer.

## The live game contract

Once players have progress, every update is a data migration and a promise.

1. **Never break existing saves.** New fields get defaults, old fields stay
   readable until a migration has run everywhere.
2. **Never ship a change you cannot roll back.** Keep the previous place
   version and the previous config.
3. **Announce before you change.** A surprise nerf reads as a bug.
4. **Small and often beats big and rare**, if you can sustain it.
5. **An event is a schedule, not a code change.** Prefer data plus a timer.

## Events without a deploy

Design events as data: start time, end time, multiplier, reward table. The
server reads the config and decides whether the event is live.

```lua
-- shared/Events.lua
return {
	DoubleCoins = {
		startAt = 1767225600, -- unix seconds, UTC
		endAt = 1767312000,
		multiplier = 2,
	},
}
```

```lua
-- server: one authority for "is the event live"
local Events = require(game:GetService("ReplicatedStorage").shared.Events)

local function isLive(eventName: string): boolean
	local event = Events[eventName]
	if not event then
		return false
	end
	local now = os.time()
	return now >= event.startAt and now < event.endAt
end

local function multiplier(): number
	return isLive("DoubleCoins") and Events.DoubleCoins.multiplier or 1
end
```

Rules:
- Times are UTC, stored as unix seconds. Local time zones cause support tickets.
- The server decides. The client may display a countdown, never the reward.
- A missed event is better than an event that runs forever because nobody
  turned it off.

## Cross-server announcements

`MessagingService` publishes to every server in the universe. Verified API:
`MessagingService:PublishAsync(topic, message)` and
`MessagingService:SubscribeAsync(topic, callback)`.

```lua
-- server: broadcast a live event to every server
local MessagingService = game:GetService("MessagingService")

MessagingService:PublishAsync("live_event", {
	kind = "double_coins",
	endsAt = 1767312000,
})
```

```lua
-- server: receive it
MessagingService:SubscribeAsync("live_event", function(message)
	local data = message.Data
	-- apply locally, idempotently
end)
```

Rules:
- Delivery is at-most-once per server and can arrive out of order. Handlers must
  be idempotent: applying the same message twice must not double a reward.
- Do not use it for player data. It is a notification bus.
- Topics are cheap. Use one per concern, not one giant topic.
- A server that joins after the message missed it. Reconcile from config on
  start, do not rely on the message alone.

## Shared state with MemoryStore

`MemoryStoreService` gives you short-lived shared structures, verified methods:
`GetSortedMap`, `GetQueue`, `GetHashMap`, with `SetAsync`, `GetAsync`,
`UpdateAsync`, `GetRangeAsync` and `AddAsync` / `ReadAsync` on queues.

Use it for:
- Matchmaking queues.
- Cross-server leaderboards for an event.
- A global boss health pool during a world event.

Do not use it for anything that must survive a shutdown. MemoryStore data
expires; that is the point.

## Update cadence

Pick a rhythm you can sustain for three months, not one you can survive for
two weeks.

| Cadence | Work | Risk |
|---|---|---|
| Weekly small patch | One fix, one small feature | Low, keeps the game visible |
| Biweekly | A feature plus a balance pass | Medium |
| Monthly event | Seasonal content, new rewards | Higher, needs a rollback plan |
| Never | Nothing | The game looks abandoned |

Patch notes format that players actually read:

```
Update 1.4
- New: double coins this weekend, Friday 18:00 UTC to Sunday 22:00 UTC.
- Fixed: coins could be collected twice when two players touched at once.
- Changed: starter sword damage 8 to 10, based on playtest feedback.
- Known: mobile chat overlaps the shop button, fix next week.
```

Four lines: new, fixed, changed, known. Honesty about the known issue buys more
goodwill than silence.

## Shipping a patch safely

1. Build and test on a private place with a copy of the data schema.
2. Run any migration against a test store first.
3. Publish to a test place, then to live, at a low-traffic hour.
4. Watch the error rate and the first-hour retention.
5. Keep the previous version ready to republish.

What to watch in the first hour:
- Server errors in the Developer Console.
- Data load failures, the leading indicator of a bad migration.
- Session length and D1 retention versus last week.
- Support messages in Discord.

## Seasonal content without power creep

- Seasonal rewards should be cosmetic or sidegrades, not strictly better, or
  every season invalidates the last one.
- Time-limited means time-limited. Do not re-run the same "exclusive" item
  every month.
- Reuse systems. A new event should be new data in an existing system, not a
  new system each time.
- Budget the art. A season that needs fifteen new models will slip.

## Failure modes

- Event times in local time, so half the players miss it.
- Reward granted by the client, so it is farmable.
- Messaging handler not idempotent, so a duplicate message doubles rewards.
- A migration shipped without a backup, and no way back.
- Patch notes that only list features and hide the nerfs.
- Seasonal items strictly better than everything, resetting the economy.
- Announcing a date the team cannot hit.

## Checklist

- [ ] Event times in UTC, in one config file
- [ ] Server authoritative on rewards
- [ ] Messaging handlers idempotent and reconciled on server start
- [ ] Migration tested on a copy with a backup
- [ ] Previous version retained for rollback
- [ ] Patch notes drafted before publishing
- [ ] First-hour monitoring plan
- [ ] Seasonal rewards cosmetic or sidegrade

## Handoffs

- Release automation: `roblox-open-cloud-automation`.
- Data safety: `datastore-profileservice`.
- Retention reading: `roblox-analytics-retention`.
- Community comms: `roblox-community-discord`.

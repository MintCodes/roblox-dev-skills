# DataStore Limits & Saving Rules

Numbers below are from Roblox Creator Docs (checked Dec 2026).
Roblox revises limits — re-check before designing around an exact
figure: https://create.roblox.com/docs/cloud-services/data-stores
and the error-codes-and-limits page under it.

## The limits that matter

| Limit | Value |
|---|---|
| Value per key | **4,194,304 characters** (~4 MB), measured as JSON |
| Key name / store name / scope | **50 characters** each |
| Reads from one key (all servers) | 25 MB per minute |
| Writes to one key (all servers) | 4 MB per minute (each request rounded up to next KB) |
| Queued requests | 30 per queue, then requests error |
| Total storage per experience | 500 MB + 1 MB per lifetime user (latest versions, compressed) |

### Request budgets (per minute)

Per **server** (defaults; `numPlayers` = players in that server):

| Type | Standard store | Ordered store |
|---|---|---|
| Read (`GetAsync`, read part of `UpdateAsync`) | 60 + 40×players | 60 + 40×players |
| Write (`SetAsync`, `IncrementAsync`, write part of `UpdateAsync`) | 60 + 40×players | 30 + 5×players |
| List (`ListKeysAsync` / `GetSortedAsync`) | 5 + 2×players | 5 + 2×players |
| Remove (`RemoveAsync`) | 60 + 40×players | 30 + 5×players |

Per **experience** (all servers + Open Cloud combined): reads
300 + 40×concurrent users, writes 300 + 20×concurrent users per minute
(list/remove have their own shared caps). In practice: a normal game
that saves on leave + autosaves every few minutes is nowhere near
these limits. A game that saves on every coin pickup will hit them.

Check live headroom instead of guessing:

```lua
local DataStoreService = game:GetService("DataStoreService")
local budget = DataStoreService:GetRequestBudgetForRequestType(
	Enum.DataStoreRequestType.StandardWrite)
```

Note: Studio play-solo uses its own (possibly lower) static limits,
and DataStores need **Game Settings → Security → Enable Studio Access
to API Services** to work in Studio at all. That toggle means Studio
reads/writes your *live* data — use a separate test place or a
`_TEST` store suffix while developing.

## Design rules

1. **One key per player**, one table: key `User_{UserId}` (UserId,
   never username — usernames change). Store everything for that
   player in that table. Fewer keys = fewer requests = fewer races.
2. **Use a session-locking library** (ProfileStore, the successor to
   ProfileService — see the `datastore-profileservice` skill) instead
   of hand-rolling `GetAsync`/`SetAsync`. Session locking stops two
   servers writing the same profile and duping/wiping data.
3. **Save on leave + autosave** every 3–5 minutes + `BindToClose`
   for server shutdown. Never save on every change.
4. **Always `pcall`** DataStore calls and retry with backoff. They
   fail: throttling, outages, budget. A failed load must NOT turn
   into "new player with 0 coins" that then overwrites real data —
   if load fails after retries, kick with a friendly message.
5. **Version your schema**: `DataVersion = 3` inside the table, plus
   a reconcile step that fills missing fields from a template when
   you add new fields. Old saves must keep loading forever.
6. **Store state, not history.** Current coins/inventory/settings —
   not every transaction ever. History blows the 4 MB cap.
7. **Measure size** before it surprises you:
   `#game:GetService("HttpService"):JSONEncode(data)` ≈ stored size.
   A normal profile is a few KB. If you're near MBs, something's wrong.
8. **OrderedDataStore is for leaderboards only**: integer values,
   sorted reads via `GetSortedAsync`. Cache leaderboard results
   server-side for a minute; don't fetch per player per frame.
9. **MemoryStore** is for temporary cross-server data (matchmaking
   queues, global events) — it expires; it is not a save system.
10. **MessagingService** is for cross-server *messages* (announcements,
    "server shutting down"), not storage.

## What can be stored

Strings, numbers, booleans, and nested tables of those (arrays or
string-keyed dictionaries). NOT stored: Instances, functions,
Vector3/CFrame (serialize to `{x, y, z}` tables), metatables, mixed
array+dictionary tables, nil holes in arrays. Keys in dictionaries
must be strings to survive the JSON round-trip.

## Error handling skeleton (if not using a library)

```lua
local store = DataStoreService:GetDataStore("PlayerData_v1")

local function loadData(userId: number)
	for attempt = 1, 3 do
		local ok, result = pcall(function()
			return store:GetAsync(`User_{userId}`)
		end)
		if ok then return result end
		warn(`DataStore load failed (attempt {attempt}): {result}`)
		task.wait(2 ^ attempt)  -- backoff: 2s, 4s, 8s
	end
	return nil  -- caller kicks the player; never overwrite blind
end
```

Prefer `UpdateAsync` over `SetAsync` when the new value depends on
the old (it reads-modifies-writes atomically and avoids clobbering
another server's write).

## Testing checklist

- [ ] Studio API access on; using a test store/place, not live data
- [ ] New player, returning player, and "load fails" paths all tested
- [ ] Leave + rejoin keeps data; server shutdown (`BindToClose`) saves
- [ ] Two servers, same player (session lock kicks/queues correctly)
- [ ] Schema change: old save loads, new fields get defaults
- [ ] Data size measured; nowhere near 4 MB
- [ ] No saves in per-frame or per-pickup code paths

# Systems prompts: data, economy, combat, inventory, quests, trade, NPCs

## P-13 Design the save shape

**Use when** a game is about to store player progress.
**Prompt**

```
Design the player data table for <game>. List every field, its type, its
default, who writes it, and when. Add a schema version. Keep it under 4 KB
typical. Flag anything that grows without bound.
```

**Reject if** it stores a transaction log in the profile.

## P-14 Save path review

**Use when** data can be lost.
**Prompt**

```
Review this load and save path: <paste>. Check: pcall coverage, retry with
backoff, session locking, save on leave, BindToClose, load failure behaviour,
what happens if a save fails mid-session. Say what a player loses in each case.
```

**Reject if** a failed load silently creates a fresh profile.

## P-15 Design an economy

**Use when** currency exists but has no shape.
**Prompt**

```
Design the economy for <game>: sources, sinks, caps, and a first-hour curve.
Give a table of upgrades with cost, effect and sessions-to-afford for a casual
player. Name the inflation risk and the sink that controls it.
```

**Reject if** the only sink is "buy power".

## P-16 Hit registration plan

**Use when** combat decides hits.
**Prompt**

```
Design server-authoritative hit registration for <weapon type>.
Cover: client input, server validation, hitbox or raycast choice, latency
handling, cooldown, what the client is allowed to predict, and what happens on
a miss. No code yet, just the rules.
```

**Reject if** the client reports damage numbers.

## P-17 Inventory model

**Use when** items exist but stacking or saving is unclear.
**Prompt**

```
Model the inventory for <game>. Separate item definitions from item instances.
Show the table shape, the stack limit rule, what happens when full, how it
saves, and how the UI reads it without duplicating state.
```

**Reject if** the UI holds its own source of truth.

## P-18 Quest state machine

**Use when** quests have multiple steps.
**Prompt**

```
Design quests as a state machine for <game>. States, transitions, what
persists, what happens on abandon, what happens if two objectives complete on
the same frame, and how rewards are granted exactly once.
```

**Reject if** rewards are granted on a client event.

## P-19 Trade safety

**Use when** players exchange items.
**Prompt**

```
Design a two-sided trade: request, both sides confirm, atomic swap, cancel on
leave, anti-dupe. List every race condition and the check that prevents it.
Show the data structure held during the trade.
```

**Reject if** the swap removes from one side before confirming the other.

## P-20 NPC behaviour

**Use when** NPCs feel dumb or expensive.
**Prompt**

```
Design an NPC for <role> in <game>. States, perception rules, pathfinding
usage, how often it thinks, how it is capped when many are alive, and what it
does when the player is unreachable. Include the performance budget per NPC.
```

**Reject if** every NPC runs a full path recompute per frame.

## P-21 Shop and pricing rules

**When** selling items for soft currency.
**Prompt**

```
Design the soft-currency shop for <game>: item list, price, unlock order, what
happens when the player cannot afford it, and how the server validates a
purchase. Include the anti-spam rule.
```

**Reject if** the client sends the price.

## P-22 Leaderboard design

**When** players compare progress.
**Prompt**

```
Design a leaderboard for <metric> using OrderedDataStore. Cover: write
frequency, what is cached, how the board reads without hammering the store,
tie-breaking, and what a new player sees.
```

**Reject if** it reads the DataStore per player per frame.

## P-23 Migration plan

**When** the save shape changes.
**Prompt**

```
I need to add <field> and rename <old field> in player data. Write the
migration: detection, default values, order of operations, rollback, and the
test that proves old data loads. Assume some players are offline for a month.
```

**Reject if** it rewrites every key in one pass with no backup.

## P-24 Anti-dupe review

**When** there is trading, dropping or gifting.
**Prompt**

```
Review <feature> for duplication bugs. Trace what happens if: the player
leaves mid-operation, the server crashes after the remove but before the add,
two servers act at once, the client retries. List each risk and the fix.
```

**Reject if** the answer assumes the client will not retry.

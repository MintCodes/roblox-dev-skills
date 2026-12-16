# Coin Rush: the 3-day game, as code

A small reference project that implements the sprint in
[`docs/first-game-in-3-days.md`](../../docs/first-game-in-3-days.md): one
mechanic, a goal, a HUD, saving, server validation, one effect.

Read it, copy the parts you need, or use it as the answer key when your own
version misbehaves. It is a starter reference, not a finished game: no art,
no shop, no extra mechanics.

## What each file teaches

| File | Skill it demonstrates |
|---|---|
| `src/shared/Config.lua` | `game-loop-design`: every tunable number in one place |
| `src/server/CoinService.lua` | `luau-scripting`, `anti-exploit-security`: server-owned scoring, distance check |
| `src/server/PlayerData.lua` | `datastore-profileservice`: load, autosave, save on leave, `BindToClose` |
| `src/client/Hud.client.lua` | `roblox-ui-design`: Scale layout, phone-safe HUD |
| `src/client/Effects.client.lua` | `roblox-vfx-particles`: one burst, one sound, no leaking instances |
| `src/server/Main.server.lua` | `roblox-project-setup`: bootstrap order |

## Run it

```bash
cd examples/coin-rush
rokit install
rojo serve
```

In Studio: new Baseplate place, Rojo plugin, Connect. Then:

1. Add a `Part` named `CoinSpawn` where coins should appear. Any size, any
   colour, `Anchored = true`, `CanCollide = false`.
2. Add a `SpawnLocation` if the baseplate does not have one.
3. Press Play. Coins spawn, touching one adds to your score, 20 ends the run.

## What is deliberately missing

- A real coin mesh, sound and particle asset. Placeholder ids are marked
  `<your_id>` and must be replaced or the effect is silent and invisible.
- Session locking from ProfileStore. `PlayerData.lua` uses a simple guarded
  DataStore so the project has no dependencies; the file carries a comment
  where ProfileStore drops in.
- Shop, upgrades, leaderboard, daily rewards, analytics events.

Those are week-two work. Adding them before the loop is fun is how a first
game dies.

---
name: roblox-physics-and-ownership
description: "Use when physics feels wrong or exploitable in a Roblox game: network ownership, anchored versus simulated parts, assemblies, seats and vehicles, collision groups, Touched reliability, raycasts, and physics cost on the server."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox physics and ownership

## When to use

- A vehicle stutters, or a player can fling others.
- Parts fall through the world, jitter, or explode on join.
- `Touched` fires twice, zero times, or for the wrong player.
- Physics is eating the server frame budget.
- You need collision groups, raycast filters, or a seat that behaves.

## How ownership actually works

Roblox physics is distributed. Every unanchored `BasePart` has a **network
owner**: either the server or one client. The owner simulates the part and
replicates the result.

- The server owns everything by default.
- **Anchored parts are always server-owned.** You cannot change that.
- The engine reassigns ownership automatically based on the player's hardware
  and the distance from their character to the part. Parts near a player tend
  to become theirs.
- Setting ownership on one assembly in a mechanism sets it for the whole
  mechanism.
- Unanchoring clears a manual ownership assignment.

The security consequence: a client that owns a part can move it, and the
server accepts that movement. That is why "the client owns the physics" is
also "the client can cheat the physics".

## Server or client ownership

| Situation | Owner | Why |
|---|---|---|
| Static world | Server | Anchored anyway |
| Player character | Player | Responsiveness; the engine does this |
| Vehicle the player drives | Player | Otherwise steering feels laggy |
| Loose props near a player | Automatic | Usually fine |
| Anything that awards currency or damage | Server | Never let a client own the thing that pays out |
| Boss or NPC ragdoll | Server | Must be authoritative |
| Competitive physics puzzle | Server | Client ownership is a cheat surface |

Set it explicitly on the server:

```lua
-- server
local part = workspace.Crate
part:SetNetworkOwner(player)   -- this player simulates it
part:SetNetworkOwner(nil)      -- back to the server
```

Only the server may call it. Do not call it per frame; call it on the event
that changes the situation (enter vehicle, leave vehicle, pick up).

## Keep the simulation small

- Anchor everything that does not move. An anchored part costs almost nothing.
- Use `CanCollide`, `CanQuery` and `CanTouch` as separate switches. A decorative
  part usually needs all three off.
- Prefer one `MeshPart` over fifty parts welded together for a prop.
- Avoid stacking hundreds of unanchored parts in one mechanism; the solver cost
  grows faster than the part count.
- Turn off `CastShadow` on small physics debris. Shadows are rendering cost on
  top of simulation cost.

## Collision groups

Collision groups let two sets of parts ignore each other without changing
`CanCollide`.

```lua
-- server, once at startup
local PhysicsService = game:GetService("PhysicsService")

PhysicsService:RegisterCollisionGroup("Players")
PhysicsService:RegisterCollisionGroup("Debris")
PhysicsService:CollisionGroupSetCollidable("Players", "Debris", false)

local function assign(part: BasePart, group: string)
	part.CollisionGroup = group
end
```

Use cases: player versus player in a hub, bullets that pass through the shooter,
ragdolls that do not push the cart, spectator ghosts.

## Touched is not a hit detector

`Touched` is a contact event with the physics engine, not a gameplay event.

- It fires per contact point, several times per touch.
- It may not fire at all for fast projectiles that tunnel through thin parts.
- It fires for accessories, tools and debris unless you filter.
- It can fire on the client and the server, with different timing.

Rules:
- Filter to a `Humanoid` in a `Model`, then to a `Player`.
- Debounce per player with a timestamp.
- Add a distance check on the server before granting anything.
- For fast projectiles, raycast along the path instead of relying on touch.

```lua
-- server, minimal safe touch handler
local Players = game:GetService("Players")
local COOLDOWN = 0.25
local last = {}

part.Touched:Connect(function(hit)
	local model = hit:FindFirstAncestorOfClass("Model")
	local player = model and Players:GetPlayerFromCharacter(model)
	if not player then
		return
	end
	local now = os.clock()
	if now - (last[player] or 0) < COOLDOWN then
		return
	end
	last[player] = now
	-- validate distance, then grant
end)
```

## Raycasts

For anything that must be reliable, raycast:

```lua
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { character }

local result = workspace:Raycast(origin, direction, params)
if result and result.Instance then
	-- result.Position, result.Normal, result.Instance
end
```

- Exclude the shooter, or you hit your own character.
- Use `RaycastParams` reuse, not a new one per shot, if you shoot a lot.
- A raycast hit is geometry. Deciding it was a headshot is your rule, validated
  on the server.

## Seats and vehicles

- `VehicleSeat` and `Seat` weld the occupant to the seat. The assembly's owner
  becomes the driver's client.
- `Occupant` tells you who is sitting. Check it on the server before trusting
  any input from that player.
- Driver input arrives through `VehicleSeat.Throttle` and `Steer`, which are
  replicated values. A client can set them, so treat them as intent.
- If the vehicle awards speed boosts or damage, the server decides the effect.

## Failure modes

- Setting `SetNetworkOwner` on an anchored part. It does nothing.
- Letting the client own a part that grants rewards.
- `Touched` granting currency with no debounce and no distance check.
- Fifty welded parts jittering because the assembly is half anchored.
- Collision groups registered per player join. Register once at startup.
- Assuming a raycast hit means damage. It means geometry.
- Testing physics in Studio with zero latency and no packet loss.

## Checklist

- [ ] Static parts anchored, collision and query flags set deliberately
- [ ] Ownership set on the events that need it, not per frame
- [ ] Reward-granting parts server-owned
- [ ] Touched handlers debounced and distance-checked
- [ ] Fast projectiles raycast, not touched
- [ ] Collision groups registered once
- [ ] Tested with Network Simulation on
- [ ] Physics cost checked in the MicroProfiler

## Handoffs

- Combat hit rules: `roblox-combat-system`.
- Server authority: `anti-exploit-security`.
- Frame cost: `roblox-performance-budget`.
- Verifying ownership APIs: `roblox-docs-retrieval`.

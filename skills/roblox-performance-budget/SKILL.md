---
name: roblox-performance-budget
description: "Use when a Roblox game stutters, loads slowly, drains phone batteries, or before adding anything expensive: MicroProfiler and Developer Console workflow, frame and memory budgets, instance count, draw calls and transparency overdraw, physics and Humanoid cost, replication volume, StreamingEnabled, and low-end device testing."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox performance budget

## When to use

- Frame rate drops, spikes, or degrades over a session.
- Load time is long, or memory climbs until mobile clients crash.
- Before adding terrain, many NPCs, a big UI, or a particle-heavy effect.
- After a content update, to prove nothing regressed.
- When someone says "it runs fine on my PC". It does. That is not the question.

## The budgets that matter

Roblox targets 60 FPS by default on both client and server. The frame budget is 16.67 ms. Server heartbeat is capped at 60 FPS, so a server step over 16.67 ms is a server problem, not a client one.

- **Server heartbeat below 60** means the server cannot finish its work each frame. Everything downstream feels laggy.
- **Client FPS** is what players see. Test on the lowest device you support, not the fastest.
- **Memory** on mobile is the hard wall. A crash is worse than a low frame rate.
- **Load time** decides whether a player reaches the first minute at all.

Set explicit budgets per scene and write them down in the vault: max parts in view, max NPCs active, max particles on screen, max remote calls per second.

## Measure before you touch anything

| Tool | Where | Shortcut | Use it for |
|---|---|---|---|
| Developer Console | Studio and live | `F9` | Script errors, memory tags, server heartbeat, per-script activity |
| MicroProfiler | Studio and live | `Ctrl+Alt+F6` | Which task eats the frame. Client or server |
| Performance Stats | In game | `Ctrl+Alt+F7` | Memory, CPU, GPU, network, ping at a glance |
| Debug Stats overlays | Studio and live | `Shift+Ctrl+F1` to `F5` | Graphics, physics, network, FPS detail |
| Scene Analysis | Studio | toolbar | Which instances own the resource usage |
| Network Simulation | Studio | `Alt+S` | Latency, jitter and packet loss while playtesting |
| Performance Dashboard | Creator Dashboard | web | Aggregate client and server memory, frame rate, heartbeat, crashes |
| ScriptProfiler | Studio | plugin API | Sampling profile of Luau, per function |

The discipline: reproduce, measure, change one thing, measure again. A change you cannot measure is a guess.

## Server compute

Common causes, in order of how often they are the answer:

1. **Per-frame loops over many instances.** `for _, part in workspace:GetDescendants()` every frame. Cache the list, or use events.
2. **Pathfinding and Humanoid state for many NPCs.** Every active `Humanoid` is expensive. Cap active NPCs and disable their `Humanoid` when off screen.
3. **Physics on parts that do not need it.** Anchor everything static. Set `CanCollide`, `CanQuery`, `CanTouch` to false where unused.
4. **Remote spam.** One remote per player per frame will saturate the server. Batch into one call per 0.1s.
5. **DataStore calls in hot paths.** `UpdateAsync` per action is a bottleneck and a throttling risk. Save on a timer and on leave.
6. **String and table churn.** Building large strings per frame creates GC pressure. Cache formatted text.

## Client compute and rendering

- **Instance count** is the biggest lever. Tens of thousands of parts in view will hurt any device. Merge static geometry, use meshes for detail, and delete what is never seen.
- **Draw calls** come from unique materials, textures and meshes. Reusing one texture and one material across many parts is cheaper than variety.
- **Transparency and overdraw.** Many large transparent surfaces stacked in front of the camera is the classic mobile killer. Glass, fog planes, and stacked particle sprites all cost fill rate.
- **Lighting.** Many dynamic lights force rebuilds. `Future` lighting is the most expensive technology; `ShadowMap` is the usual choice.
- **Shadows.** `CastShadow = false` on small parts, and on anything the player will never see cast.
- **Unions and MeshParts** are not automatically cheaper. A union with many triangles can cost more than the parts it replaced.
- **Texture memory.** Large unique textures add up fast. Reuse atlases; keep UI art at the size it is displayed.
- **StreamingEnabled** cuts client memory and load time in large worlds. It also introduces streaming pauses and pop in. Test the worst case: a player sprinting into a dense area.
- **UI.** Hundreds of individual frames with `UIScale` and `UIStroke` cost layout time. Use one scrolling frame with pooled rows, not one frame per item recreated per update.

## Luau cost

- `Instance.new` is expensive. Pool bullets, damage numbers and UI rows.
- `:GetChildren()` allocates. Prefer `:GetDescendants()` once at startup, or maintain a registry.
- `task.wait()` in a tight loop is not a scheduler. `RunService.Heartbeat` with a time accumulator is.
- `pcall` in a hot loop is measurable. Validate once at the boundary.
- String concatenation in a loop builds garbage. Use `table.concat`.
- Attribute and property writes replicate. Write on the server only when state actually changes.

## Workflow

1. Write the budget: target device, target FPS, max memory, max load time.
2. Reproduce on the weakest supported device preset.
3. Open the MicroProfiler and capture a 5 second window during the worst moment.
4. Name the biggest bar. Fix only that.
5. Re-measure. If the bar did not move, revert the change.
6. Repeat until the frame is under budget or the remaining cost is content, not code.
7. Add a regression check: a repeatable scene, a fixed camera, a scripted 20 second run, and the same capture every time.
8. Track the Creator Dashboard performance charts after each release.

## Decision table

| Symptom | Likely cause | First move |
|---|---|---|
| Spikes when many players fight | Remote or physics burst | Batch remotes, cap active effects |
| FPS falls over 10 minutes | Leak: connections or instances | Count instances and connections over time |
| Low FPS everywhere | Instance count or overdraw | Scene Analysis, then merge and cull |
| Long load | Asset count and texture size | StreamingEnabled, atlas, drop unused assets |
| Server heartbeat below 60 | Per-frame loops or too many Humanoids | Profile server, cache, cap |
| Mobile crashes | Memory | Reduce textures, streaming, pool |
| Stutter when moving fast | Streaming or physics wake | Preload, anchor, simplify collision |
| UI lag | Rebuilding frames per update | Pool rows, update text only |

## Template: measure in code

```lua
-- Lightweight frame time sampler for a stress scene.
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local samples = {}
local last = os.clock()

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	local dt = now - last
	last = now
	table.insert(samples, dt)
	if #samples > 600 then
		table.remove(samples, 1)
	end
end)

-- Call from a debug command, never in production UI.
local function report()
	local sum = 0
	for _, dt in samples do
		sum += dt
	end
	local avg = sum / math.max(#samples, 1)
	print(string.format("avg frame %.2f ms (%.0f fps)", avg * 1000, 1 / avg))
	print(string.format("client memory %.0f MB", Stats:GetTotalMemoryUsageMb()))
end

return { report = report }
```

Note: `Stats:GetTotalMemoryUsageMb()` is client-side and approximate. Use the Developer Console memory tags for a breakdown.

## Failure modes

- **Optimizing without a baseline.** No before number, no proof, no credit.
- **Testing on the dev machine only.** The only device that matters is the worst supported one.
- **Assuming unions fix part count.** They often trade part count for triangle count and skinning cost.
- **Turning on Future lighting for a night scene** and shipping it to phones. Measure first.
- **StreamingEnabled enabled late.** It changes how the world loads; add it before content, not after.
- **Caching everything forever.** A cache that grows is a leak with better manners.
- **Killing the effect that was not the problem.** The MicroProfiler names the culprit; trust the bar, not the vibe.

## Verification checklist

- [ ] Budget written down (device, FPS, memory, load)
- [ ] Baseline captured before changes
- [ ] MicroProfiler capture of the worst moment saved
- [ ] Server heartbeat checked, not just client FPS
- [ ] Tested on the lowest supported device preset
- [ ] Instance count and connection count stable over 10 minutes
- [ ] Remote calls per second measured
- [ ] Memory checked after a full gameplay loop
- [ ] Post release: Performance Dashboard reviewed

## Handoffs

- Particle and VFX cost: `roblox-vfx-and-particles`.
- NPC and Humanoid cost: `roblox-npc-and-ai`.
- UI layout cost: `roblox-ui-design`.
- Data saving cadence: `datastore-profileservice`.
- Launch readiness thresholds: `publishing-launch-checklist`.

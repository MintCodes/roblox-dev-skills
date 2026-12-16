---
name: roblox-vfx-particles
description: Use when creating, tuning, or fixing Roblox visual effects — ParticleEmitters, Beams, Trails, explosions, auras, spell casts, hit sparks, weather — with performance budgets for mobile. Triggers on "Roblox VFX", "ParticleEmitter", "particles", "Beam", "Trail", "aura effect", "explosion effect", or "particles lag".
license: MIT
---

# Roblox VFX & Particles

Effects that sell the hit without melting a phone. Shape first,
motion second, glow last — most bad VFX is one emitter doing
everything at maximum brightness.

## When to use

- Hit sparks, explosions, muzzle flashes, impacts, shatters.
- Auras, spell casts, portals, heal/level-up bursts, trails.
- Ambient effects: fire, smoke, dust, rain, snow, bubbles, mist.
- Beams: lasers, energy links, waterfalls, light shafts, ropes.
- Fixing effects that look cheap, blow out to white, or lag mobile.
- Budgeting particle counts across a whole game, not one effect.

## Do NOT use

- For copying another game's effect assets, textures, or exact
  recipes. References set mood and readability, not asset reuse.
- For lighting design itself — use roblox-lighting-atmosphere;
  VFX must survive that lighting, not replace it.
- For damage/hit logic. Particles show the hit; server decides it.
- To invent texture asset ids or plugin capabilities.
- For screen-shake/camera work beyond naming the handoff.

## Inputs — collect before building

Ask for, or state your assumptions about, each of these:

1. **Effect list** — every effect in scope, ranked by frequency.
2. **Read** — what must a player understand in 0.2s? (hit, heal,
   danger zone, rare drop, charge complete)
3. **Duration type** — one-shot burst, looped ambient, or sustained
   while active (beam, aura, trail).
4. **Palette** — effect colours vs world/UI colours; danger colour
   reserved or shared?
5. **Camera distance** — first person, third person, top-down;
   decides particle size and count.
6. **Device floor** — weakest phone/tablet you support.
7. **Textures available** — soft circle, spark, smoke puff, star,
   streak; can custom textures be drawn/uploaded?
8. **Simultaneity** — worst case: how many effects on screen at once
   (boss fight, 12 players casting)?

If textures are missing, build with soft-gradient placeholders and
mark them for replacement; shape/motion tuning still transfers.

## Core principles

### 1. Count = Rate × Lifetime

- A continuous emitter keeps roughly `Rate × Lifetime` particles
  alive. Rate 100, Lifetime 5 ≈ 500 live sprites, every frame.
- Budget the product, not Rate alone. Halving Lifetime halves cost
  and often looks snappier.
- Large transparent sprites cost fill-rate. Ten huge soft particles
  can cost more than a hundred tiny sparks, especially on mobile.

### 2. Sequences, not single values

- `Size`, `Color`, and `Transparency` are sequences over particle
  lifetime. Fade in fast, hold, fade out — popping in/out at full
  opacity is the mark of an untuned emitter.
- Use NumberRange for `Lifetime` and `Speed`, plus `Rotation` /
  `RotSpeed` spread, so particles do not move as one object.
- Variance is realism: identical sprites at identical speed read as
  machine-made instantly.

### 3. Glow is a budget too

- `LightEmission` 0–1: additive blending. Near 1, overlapping
  particles stack toward white; over bright backgrounds additive
  effects disappear.
- `LightInfluence` 0–1: how much scene lighting dims particles.
  Fire/magic often near 0; smoke/dust should take scene light.
- Reserve full additive glow for the rarest, most important beats.

## Workflow

### Step 1 — Effect brief

1. One line per effect: trigger, read, duration, colours, size in
   studs, worst-case simultaneous count.
2. Rank by gameplay importance. Danger and reward outrank ambient.
3. Set a per-effect live-particle budget and a whole-screen budget
   before opening Studio. Write them down (template below).

### Step 2 — Choose the object

| Need | Object | Why |
|---|---|---|
| Sparks, fire, smoke, rain | ParticleEmitter | Many independent sprites |
| Laser, link, waterfall | Beam | Textured band between 2 Attachments |
| Sword swing, dash, projectile tail | Trail | Ribbon behind moving Attachments |
| Shockwave ring, flash quad | MeshPart/Part + tween | One shape, precise timing |
| Outline/highlight | Highlight instance | Selection/target reads |

### Step 3 — Build in layers

A readable effect usually has 3–5 layers, each one job:

1. **Core flash** — brief, bright, small; sells the moment.
2. **Main body** — the recognisable shape (flame, shards, ring).
3. **Sparks/debris** — fast, small, gravity-affected (`Acceleration`
   downward, e.g. (0, -30, 0) tuned to taste).
4. **Smoke/dust** — slow, large, low opacity, scene-lit.
5. **Light** — a PointLight pulse only if the beat earns it; local
   lights are not free, especially shadow-casting ones.

Tune one layer at a time with others hidden. If removing a layer
changes nothing, delete it.

### Step 4 — Tune the emitter knobs

| Property | Controls | Tuning note |
|---|---|---|
| Rate | Particles/sec (continuous) | 0 + `Emit(n)` for bursts |
| Lifetime | Seconds alive (NumberRange) | Variance prevents pulsing |
| Speed | Launch speed (NumberRange) | With SpreadAngle = cone shape |
| SpreadAngle | Cone width X/Y degrees | Narrow = jet, wide = burst |
| EmissionDirection | Face particles launch from | Attachment orientation matters |
| Acceleration | Gravity/wind after launch | Sparks fall, embers rise |
| Drag | Air resistance | Softens fast particles |
| Size/Color/Transparency | Sequences over life | Always fade out |
| Texture | Sprite image | Soft edges hide quad corners |
| LightEmission/Influence | Additive glow / scene light | See principle 3 |
| Shape | Volume particles spawn in | Box/Sphere/etc. for ambient |
| LockedToPart | Particles follow part | Auras yes, explosions no |
| VelocityInheritance | Inherit emitter motion | Moving casters/projectiles |

- Burst pattern: `Enabled=false, Rate=0`, call `emitter:Emit(n)` on
  the event. Continuous pattern: `Enabled=true`, modest Rate.
- Flipbook textures (sprite sheets) exist for animated particles;
  check current Studio properties before designing around them.

### Step 5 — Beams and Trails

- **Beam**: needs `Attachment0`/`Attachment1`; `Width0/Width1` taper,
  `CurveSize0/CurveSize1` bend, `TextureSpeed` scrolls texture
  (waterfalls, energy), `FaceCamera` for lasers, Color/Transparency
  sequences run along its length.
- **Trail**: two Attachments apart on the moving part set ribbon
  width; `Lifetime` = how long ribbon lingers, `WidthScale` curve
  tapers it, Transparency sequence fades it. Trails only draw while
  moving — that is the point; they read as speed.
- Both support LightEmission/LightInfluence like particles.

### Step 6 — Trigger and cleanup in code

```lua
-- One-shot burst at a position: clone a template, emit, clean up
local fx = template:Clone()
fx.Parent = workspace -- or an Attachment on the target part
for _, e in fx:GetDescendants() do
	if e:IsA("ParticleEmitter") then e:Emit(e:GetAttribute("Burst") or 20) end
end
task.delay(2, function() fx:Destroy() end) -- longest Lifetime + margin
```

- Prefer client-side playback for cosmetic effects (replicate the
  event, not every particle). Server-spawned emitters replicate and
  cost everyone.
- Pool frequently reused effects instead of clone/destroy churn.
- Sync to animation markers (roblox-animation) for hit frames.

### Step 7 — Performance and readability pass

1. Spawn worst case: max players casting, boss AoE, ambient on.
2. Test on the weakest target device/emulator graphics level.
3. Check reads at gameplay distance, in bright and dark scenes,
   and with colour-vision differences (shape/motion, not hue only).
4. Cut in order: smoke size, ambient Rate, glow layers, then counts
   on the least important effects. Never cut danger telegraphs.

## Decision tables

### Burst vs continuous

| Effect | Mode |
|---|---|
| Explosion, hit, pickup, level-up | Emit(n) burst, Rate 0 |
| Torch, waterfall mist, portal | Continuous Rate, Enabled |
| Charge-up | Continuous, Rate ramps with charge |
| Aura | Continuous, LockedToPart, low Rate |

### Additive or normal blending?

| Look | LightEmission |
|---|---|
| Magic, sparks, fire core, laser | High (0.7–1) |
| Smoke, dust, dirt, leaves | Low (0–0.2) |
| Snow, bubbles, healing motes | Mid, test over bright sky |
| Danger telegraph | Whatever reads best; test both |

## 100-point rubric

Score each effect set; below 70 means rework, not polish.

| Area | Points | Full marks look like |
|---|---:|---|
| Readability | 20 | Meaning clear in 0.2s at distance |
| Shape & motion | 20 | Layered, varied, eased; no popping |
| Colour & glow discipline | 15 | Palette held, no white blowout |
| Timing | 15 | Syncs to animation/sound/hit frame |
| Performance | 15 | Worst case holds on weakest device |
| Consistency | 10 | Effects feel like one game's family |
| Cleanup & hygiene | 5 | Pooled/destroyed, named, budgeted |
| **Total** | **100** | |

## Templates

### Short template — effect spec (one per effect)

```markdown
# Effect: <name>
Trigger: <event/marker>   Read: <what player understands>
Type: burst Emit(n) / continuous / beam / trail
Layers: flash / body / sparks / smoke / light
Budget: <max live particles>  Duration: <s>  Colours: <roles>
Worst case: <x on screen>  Devices checked: <floor device>
```

### Full template — VFX sheet

```markdown
# VFX Sheet — <game>
## Palette and reserved colours (danger, heal, rare)
## Budgets
Per-effect live particles; whole-screen worst case; device floor
## Effect table
Name | Object | Mode | Layers | Budget | Trigger | Texture
## Rules
Fade always; additive reserved for <x>; client-side playback;
cleanup/pooling pattern; marker sync list
## Perf log
Date, worst-case test, device, cuts made
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: fireball impact

A fictional impact: 0.1s core flash, 24 additive sparks with gravity,
8 smoke puffs at low opacity taking scene light, brief PointLight.
First version used Rate 200 continuous and melted the test phone;
burst Emit with Lifetime under 0.8s looked better and cost less.
Rubric 88.

### Example B — synthetic: heal aura nobody noticed

A fictional heal used pale green additive motes over a bright map —
invisible. Fix: normal blending, darker saturated green, rising
motion with ring pulse on the ground. Same count, readable read.
Lesson: additive over bright backgrounds disappears.

## Failure modes

- **One mega-emitter** doing flash, body, and smoke at once.
- **Rate × Lifetime ignored** — 500 live sprites per torch.
- **No fade-out** — particles pop out of existence.
- **Glow stacking to white** — every layer additive at full size.
- **Server-spawned cosmetics** replicating to everyone.
- **No cleanup** — cloned effects accumulate all session.
- **Danger telegraphs cut for perf** before ambient decoration.
- **Testing solo** — worst case is 12 players, not one.

## Prompt snippets

```text
"Here is our effect list and device floor. Set per-effect and
whole-screen particle budgets and layer plans before building."
```

```text
"Design this explosion as layers with exact emitter properties:
Rate/Emit, Lifetime, Speed, SpreadAngle, sequences, LightEmission."
```

```text
"Audit these effects against the 100-point rubric. Estimate live
particles (Rate x Lifetime) per effect and flag blowout risks."
```

```text
"Rewrite this server-spawned effect as a client-side pooled burst
triggered by a remote event, with cleanup."
```

## Metrics to track

- Live-particle estimate per effect and worst-case screen total.
- Frame time in worst-case test on the floor device.
- Rubric score per effect set, before/after perf pass.
- Effects verified client-side vs server-spawned (target: cosmetic
  effects client-side).
- Player complaints mentioning lag near effects, per update.

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio (emitter properties, Attachment placement, playtest).
- Image editor for particle textures (PNG with alpha, soft edges).
- Developer Console / microprofiler for frame cost in worst case.
- Device emulator / real low-end device for the perf pass.

## Guardrails

- Never copy another game's textures or effect assets.
- Never invent texture ids, plugin features, or performance stats.
- Effects never decide gameplay: telegraphs must match real hit
  areas/timing from the server, not approximate them.
- Avoid intense strobing; keep flash frequency/brightness sane for
  photosensitive players.
- Colour alone never encodes danger vs safety; add shape/motion.

## Checklist

- [ ] Effect list ranked; read and trigger written per effect
- [ ] Budgets set: per-effect and whole-screen worst case
- [ ] Object chosen deliberately: emitter / beam / trail / mesh
- [ ] Layered build; each layer has one job
- [ ] Sequences fade in/out; Lifetime/Speed use ranges
- [ ] LightEmission/Influence chosen per layer, glow reserved
- [ ] Burst = Emit(n); continuous = modest Rate; cleanup/pooling
- [ ] Cosmetic playback client-side; marker sync where needed
- [ ] Worst-case test on weakest device passed
- [ ] Readable bright + dark, colour-vision safe
- [ ] Rubric scored; deductions fixed or explicitly accepted

## Ask first

- Before raising the device floor or whole-screen budget.
- Before custom texture production (upload/iteration cost).
- Before changing reserved danger/heal colours mid-project.
- If references point at a specific existing game: confirm
  inspiration boundaries before building anything close to it.

## Edge cases

- **First-person effects** — huge near-camera sprites blind the
  caster; shrink or offset own-player effects.
- **Underwater / fog scenes** — additive and smoke reads change.
- **Effects on moving parts** — LockedToPart and VelocityInheritance
  decide whether particles trail or ride along.
- **Graphics quality scaling** — low settings may cull particles;
  danger reads must survive without them.

## Handoffs

- To **roblox-animation**: marker names/times effects sync to.
- To **roblox-sound-design**: paired sound per effect layer.
- To **roblox-lighting-atmosphere**: scenes effects must read in.
- To gameplay/Luau work: trigger events, pooling, budget constants.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-vfx-particles/SKILL.md
```

Keep the VFX sheet and textures in your project vault, not inside
the skill. Update budgets per game; keep the workflow.

## FAQ

**Why do my particles lag on mobile but not desktop?**
Usually live count (Rate × Lifetime) plus large transparent
sprites. Cut Lifetime and smoke size first, then Rate.

**Emit or Rate?**
Emit(n) for events, Rate for ambient/continuous. Bursts at Rate 0.

**Why does my glow vanish outdoors?**
Additive blending over bright backgrounds. Use normal blending or
darker saturated colour for daytime reads.

**Beam or Trail for a sword swing?**
Trail — it ribbons behind motion. Beam links two fixed points.

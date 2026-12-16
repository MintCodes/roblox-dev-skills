---
name: roblox-lighting-atmosphere
description: Use when lighting a Roblox place or fixing its mood — day/night, sun and sky, Atmosphere haze, post-processing, interior lights, horror/sunset looks — with performance awareness for mobile. Triggers on "Roblox lighting", "Future lighting", "ShadowMap", "Atmosphere", "Bloom", "ColorCorrection", "day night cycle", or "game looks flat".
license: MIT
---

# Roblox Lighting & Atmosphere

Light is the cheapest art direction you own: one sun angle and one
atmosphere can re-skin a whole map. Mood first, visibility always —
a beautiful scene players cannot read is a failed scene.

## When to use

- Setting up a place's base look: time of day, sky, exposure.
- Sunsets, night, horror, underwater, cave, and interior moods.
- Day/night cycles and weather-driven lighting changes.
- Post-processing: bloom, colour grade, depth of field, sun rays.
- Fixing flat, washed-out, too-dark, or milky-looking scenes.
- Local light rigs: lamps, torches, neon signs, windows.
- Checking a look survives low-end devices and graphics settings.

## Do NOT use

- For building geometry — use roblox-map-building; light what exists.
- For particle effects — use roblox-vfx-particles; effects must read
  inside this lighting, not fight it.
- For copying another game's exact look values as a shortcut.
  References set mood; tune values to your map.
- To claim "shader" plugins or external tools do what native
  Lighting/Atmosphere/post effects already do. Verify any tool.
- For gameplay visibility cheats: darkness must be fair to all.

## Inputs — collect before lighting

Ask for, or state your assumptions about, each of these:

1. **Mood references** — 3–8 images: time of day, colour, contrast,
   haze. Include one "not this" example.
2. **Map type** — outdoor, interior, mixed; size in studs; how far
   players need to see for gameplay (snipers vs obby vs tycoon).
3. **Time behaviour** — fixed time, day/night cycle (length?), or
   per-zone/per-player lighting states.
4. **Device floor** — weakest phone/tablet; lighting quality scales
   down there whether you plan for it or not.
5. **Palette** — map materials/colours already chosen; lighting
   multiplies them, it does not replace them.
6. **Gameplay reads** — enemies, pickups, danger zones, exits that
   must stay visible in the darkest intended moment.
7. **Local lights budget** — how many lamps/torches/signs, and do
   they move or cast shadows?
8. **Sky assets** — custom skybox available, or default Sky tuned?

If references are missing, pick a stated direction (e.g. "late
afternoon, warm sun, light haze, gentle grade") and label values
as a starting preset to be tuned on the real map.

## Core principles

### 1. Technology/style decides the ceiling

- Historically `Lighting.Technology`: **Future** (per-pixel local
  light shadows, specular, most realistic, heaviest), **ShadowMap**
  (sharp sun shadows, lighter), **Voxel/Compatibility** (flattest,
  weakest devices). Newer Studio builds may present this as
  `LightingStyle` (Realistic ≈ Future, Soft ≈ ShadowMap/Voxel) with
  `PrioritizeLightingQuality` — check your Studio's Lighting
  properties and current Creator Hub docs; names evolve.
- Choose for your device floor, then light for that choice. A scene
  tuned in Future can collapse to mush when quality scales down.
- `GlobalShadows` on unless style/performance says otherwise;
  `ShadowSoftness` trades crispness for softness.

### 2. Sun angle beats post-processing

- `ClockTime` (0–24) and `GeographicLatitude` place the sun. Low
  angles (morning/late afternoon) give long shadows, rim light, and
  depth for free. Noon is flat; midnight needs local lights.
- `Brightness`, `Ambient`/`OutdoorAmbient` (shadow colour),
  `ColorShift_Top/Bottom`, and `EnvironmentDiffuseScale` /
  `EnvironmentSpecularScale` (sky light and reflections) shape the
  base exposure before any effect is added.
- `Sky` object: skybox faces, `SunAngularSize`, `MoonAngularSize`,
  `StarCount`. Sky must match ClockTime or the scene feels wrong
  before players know why.

### 3. Atmosphere is depth, not fog soup

- `Atmosphere` under Lighting: `Density` (how fast distance fades),
  `Offset` (where haze sits vs horizon), `Color`/`Decay` (haze tint
  near/away from sun), `Haze` (horizon layer), `Glare` (sun halo,
  needs haze present).
- Small Density sells scale; large Density is fog. Tune against
  your gameplay sight distance, not a screenshot.
- Classic `FogStart/FogEnd/FogColor` still exist; pick Atmosphere
  or fog as the main depth tool, not both fighting.

## Workflow

### Step 1 — Direction and base preset

1. Write the direction sentence from references.
2. Set technology/style for device floor; GlobalShadows on.
3. Set ClockTime for the hero moment (e.g. 16.5 late afternoon,
   6.5 dawn, 0 midnight with local rig). Latitude for sun path.
4. Set Brightness and Ambient so shadow sides are coloured, not
   black holes or grey wash. OutdoorAmbient usually brighter.

### Step 2 — Sky and environment light

1. Insert/tune `Sky`; match sun/moon size and stars to ClockTime.
2. EnvironmentDiffuseScale ~1 lets sky light surfaces;
   EnvironmentSpecularScale ~1 lets glossy materials reflect sky.
   Lower for stylised/flat looks, raise carefully for realism.
3. Walk the map: interiors, shadow sides, bright ground. Fix base
   exposure here; post effects cannot rescue a broken base.

### Step 3 — Atmosphere pass

1. Add `Atmosphere`. Start gentle: Density ~0.3, Offset ~0.25,
   Haze low, Glare low; tint Color/Decay toward mood (warm sunset,
   blue-grey rain, pale horror).
2. Check longest gameplay sightline: target still readable?
3. Check skybox blend at horizon: Offset/Density balanced so sky
   does not show through solid geometry.
4. Horror/fog looks: raise Density deliberately and re-check
   fairness reads (exits, enemies, telegraphs).

### Step 4 — Post-processing stack

Children of Lighting; add one at a time, screenshot before/after:

| Effect | Job | Discipline |
|---|---|---|
| ColorCorrectionEffect | Brightness/Contrast/Saturation/TintColor grade | Small moves; contrast = punch, saturation = mood |
| BloomEffect | Glow on bright things (Intensity/Size/Threshold) | Raise Threshold so only true brights bloom |
| SunRaysEffect | Light shafts from sun (Intensity/Spread) | Subtle; needs visible sun angle |
| DepthOfFieldEffect | Focus blur (distance/intensity) | Cutscenes/menus; risky in gameplay |
| BlurEffect | Full-screen blur | Menus/transitions, rarely gameplay |

- Milky frame = bloom threshold too low or haze too high.
- Neon materials and bright particles bloom first; coordinate with
  VFX so everything does not glow at once.

### Step 5 — Local light rigs

1. `PointLight` (bulb), `SpotLight` (cone), `SurfaceLight` (panel)
   inside parts/attachments. Set Color, Brightness, Range (and
   Angle for spots) per fixture; warm/cool contrast sells interiors.
2. Shadows from local lights are the Future/Realistic payoff and
   the cost. Enable `Shadows` only on hero fixtures; small fill
   lights stay shadowless.
3. Neon parts glow visually but do not light the world by
   themselves; pair neon with a real light where illumination is
   expected.
4. Night scenes: pools of light with dark between them read better
   than uniform dim ambient. Guide eyes with light placement.
5. Count lights in view at once; overlapping large-Range lights in
   one room is the classic interior perf trap.

### Step 6 — Day/night and dynamic states

1. Cycle: advance ClockTime smoothly; lerp Atmosphere, Ambient,
   Brightness, and post values with it (dawn/dusk are not just a
   moving sun). Compute time on clients from server time where
   possible to avoid replication churn.
2. Zone states (cave, underwater, boss arena): tween lighting
   values on entry/exit per player; never snap.
3. Weather: density/haze up, saturation down, sun dimmed — one
   coherent preset per weather state, crossfaded.
4. Decide fairness: night must not hide gameplay information from
   some players (graphics settings) while others see clearly.

### Step 7 — Device and readability pass

1. Test lowest graphics quality / weakest device: shadows, local
   lights, and atmosphere all degrade; scene must still read.
2. Screenshot hero views at each time state; compare to references.
3. Check UI/HUD contrast over brightest and darkest scenes.
4. Check enemy/pickup/exit visibility at max intended darkness.

## Decision tables

### Technology/style choice

| Priority | Choose | Trade-off |
|---|---|---|
| Realistic interiors/night, capable devices | Future / Realistic | Heaviest; test floor device |
| Sharp sun shadows, broad device support | ShadowMap / Soft + quality | Local lights cast no shadows |
| Flat stylised, weakest devices | Voxel/Soft, quality off | Least depth; lean on colour |

Verify exact property names in your Studio version before scripting.

### Mood starting points (tune on your map)

| Mood | ClockTime | Atmosphere | Grade |
|---|---|---|---|
| Bright simulator day | 13–15 | Density low, Haze low | Saturation up slightly |
| Golden hour | 16.5–17.5 | Warm Color/Decay, Glare low | Contrast +, warm tint |
| Horror night | 0 | Density higher, cold tint | Saturation down, contrast + |
| Foggy morning | 6.5–8 | Density mid, Haze up | Saturation down, soft |

These are starting points, not guarantees; map materials decide.

## 100-point rubric

Score the lighting pass; below 70 means rework, not polish.

| Area | Points | Full marks look like |
|---|---:|---|
| Mood & direction | 20 | Matches references, coherent sky/sun |
| Readability & fairness | 20 | Gameplay reads at darkest moment |
| Depth (atmosphere) | 15 | Scale sells, sightlines survive |
| Colour grade discipline | 15 | Punch without milk or clipping |
| Local light rigs | 15 | Motivated fixtures, shadow budget held |
| Dynamic states | 10 | Cycle/zones tween smoothly, no snaps |
| Performance & fallback | 5 | Floor device still reads well |
| **Total** | **100** | |

## Templates

### Short template — lighting state (one per state)

```markdown
# State: <day / night / cave / boss>
ClockTime: <x>  Brightness: <x>  Ambient/OutdoorAmbient: <rgb>
Atmosphere: Density/Offset/Color/Decay/Haze/Glare
Post: ColorCorrection / Bloom / SunRays / DoF values
Local rigs: <fixtures, shadow-casting count>
Sightline check: <longest read verified>  Devices: <floor>
```

### Full template — lighting sheet

```markdown
# Lighting Sheet — <game>
## Direction sentence and references
## Base: technology/style, GlobalShadows, sky, environment scales
## States table (short template per state) and transition rules
## Local light budget: max in view, shadow-casting allowance
## Rules: reserved colours, darkness fairness, bloom threshold floor
## Test log: dates, devices, graphics levels, screenshots, fixes
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: flat tycoon at noon

A fictional tycoon looked washed out at ClockTime 12 with high
Ambient and bloom threshold near zero. Fix: ClockTime 16.5, Ambient
lowered and cooled, Atmosphere Density 0.3 warm tint, bloom
Threshold raised. Same map, depth appeared. Rubric 58 → 84.

### Example B — synthetic: horror map nobody could navigate

A fictional horror place pushed Density high and Ambient near
black; exits vanished on low graphics. Fix: density lowered,
exit signs given SurfaceLights as motivated guides, enemy rim
light added. Still scary, now fair.

## Failure modes

- **Noon + max Ambient** — flat, shadowless, cheap.
- **Bloom everything** — milky frame, UI fights the world.
- **Fog soup** — atmosphere hides gameplay, not just distance.
- **Neon with no real light** — glowing sign, dark room.
- **Every lamp casts shadows** — interior frame rate collapses.
- **Sky/ClockTime mismatch** — noon sun, sunset skybox.
- **Tuned only in Future/high graphics** — floor devices get mush.
- **Snapping lighting states** on zone entry or cycle jumps.

## Prompt snippets

```text
"Here are mood references and our device floor. Write the direction
sentence and base preset (technology/style, ClockTime, sky,
atmosphere, grade) before touching local lights."
```

```text
"Audit this Lighting setup against the rubric. Flag flatness,
milkiness, fairness risks, and shadow-casting light count."
```

```text
"Design day/dusk/night states with tweened values for ClockTime,
Atmosphere, Ambient, and post — no snaps, fairness preserved."
```

```text
"Our night interior lags on phones. List cuts in order that keep
the mood: which lights lose shadows, ranges, or fixtures."
```

## Metrics to track

- Rubric score per lighting state, before/after device pass.
- Shadow-casting local lights in worst view vs budget.
- Frame time at night/interior worst case on floor device.
- States screenshot-checked vs total states (target: all).
- Player complaints mentioning darkness/visibility, per update.

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio Lighting properties, Sky/Atmosphere/post objects.
- Reference images and screenshot comparison per state.
- Device emulator / real low-end device at low graphics quality.
- Developer Console/microprofiler for interior light cost.

## Guardrails

- Never copy another game's exact look as a substitute for tuning.
- Never invent property names; verify in Studio/Creator Hub docs,
  especially Technology vs LightingStyle naming.
- Darkness and fog must stay fair across graphics settings.
- Avoid rapid light flashing; photosensitive players matter.
- HUD/UI contrast is part of lighting sign-off.

## Checklist

- [ ] Direction sentence and references written
- [ ] Technology/style chosen for device floor, names verified
- [ ] ClockTime/latitude, Brightness, Ambient set as base exposure
- [ ] Sky matches time; environment diffuse/specular tuned
- [ ] Atmosphere tuned against longest gameplay sightline
- [ ] Post stack added one at a time; bloom threshold disciplined
- [ ] Local rigs motivated; shadow-casting count within budget
- [ ] Neon paired with real lights where illumination expected
- [ ] Dynamic states tween; no snaps; fairness preserved
- [ ] Floor device + low graphics + HUD contrast checked
- [ ] Rubric scored; deductions fixed or explicitly accepted

## Ask first

- Before raising the device floor for a heavier lighting style.
- Before custom skybox production or paid asset purchases.
- Before changing established day/night identity mid-project.
- If references point at a specific existing game: confirm
  inspiration boundaries before matching its look closely.

## Edge cases

- **Interiors at midday** — sun leaks through roofs/gaps; seal
  geometry or accept shafts deliberately.
- **Underwater** — fog/atmosphere, tint, and caustic illusions via
  light/particles; visibility fairness still applies.
- **Per-player states** — cave lighting for one player must not
  change another's sky; tween locally.
- **Bright UI over bright sky** — grade and HUD tested together.

## Handoffs

- To **roblox-map-building**: sightlines, window/shaft placement.
- To **roblox-vfx-particles**: bloom/glow budget coordination.
- To **roblox-ui-design**: brightest/darkest scenes for HUD contrast.
- To gameplay/Luau work: state triggers, cycle length, tween rules.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-lighting-atmosphere/SKILL.md
```

Keep the lighting sheet and reference screenshots in your project
vault, not inside the skill. Update values per game; keep workflow.

## FAQ

**Future or ShadowMap?**
Future/Realistic for local-light shadows and realism if your device
floor holds it; ShadowMap/Soft for broader support. Verify current
property names in your Studio.

**Why does my scene look milky?**
Bloom threshold too low, haze/density too high, or Ambient washing
shadows. Fix in that order, one change at a time.

**Why is noon flat?**
Overhead sun kills long shadows. Move ClockTime to morning or
late afternoon for depth.

**Do neon parts light rooms?**
No — they glow and bloom. Add Point/Spot/SurfaceLights for actual
illumination.

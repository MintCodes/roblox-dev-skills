---
name: roblox-animation
description: Use when creating, importing, playing, blending, or fixing Roblox animations — idle/walk/run cycles, attacks, emotes, tool animations, cutscenes, NPC poses — with the Animation Editor, Moon Animator, Animator and AnimationTrack. Triggers on "Roblox animation", "AnimationTrack", "walk cycle", "emote", "Moon Animator", "animation priority", "animation not playing", or "marker event".
license: MIT
---

# Roblox Animation

Make movement read clearly at gameplay distance, blend without pops,
and fire gameplay events on the exact frame. Pose first, timing
second, code last — but plan all three before keyframing.

## When to use

- Authoring idle, walk, run, jump, fall, climb, or swim cycles.
- Attacks, tool swings, reloads, emotes, dances, and interactions.
- Replacing default character animations via the Animate script.
- Animating NPCs, creatures, doors, props, or cutscene actors.
- Fixing animations that play at half strength, pop, slide, or
  silently fail in a live server but work in Studio.
- Syncing sounds, hitboxes, or particles to a frame with markers.

## Do NOT use

- For physics ragdolls, vehicles, or constraint-driven motion except
  where an animation must hand off to them.
- For copying another game's animation assets or tracing its motion.
  Reference video is for timing and mood, never for asset reuse.
- For UI tweening — use a UI workflow; GuiObject tweens differ.
- To invent AnimationIds. An id you have not uploaded does not exist.
- For facial animation capture specifics beyond naming the option;
  check current Creator Hub docs, as capture tools evolve.

## Inputs — collect before animating

Ask for, or state your assumptions about, each of these:

1. **Rig type** — R6 or R15, custom rig, or non-humanoid model.
   R6 has fewer joints; R15 splits arms/legs and allows finer bends.
2. **Animation list** — every clip in scope, ranked by screen time.
3. **Loop or one-shot** — and what pose it starts/ends in.
4. **Gameplay timing** — wind-up, hit frame, recovery, cancel window.
5. **Speed match** — Humanoid WalkSpeed the cycle must match so feet
   do not slide (stride length × cycles per second ≈ WalkSpeed).
6. **References** — video or GIFs for timing; note what NOT to copy.
7. **Ownership** — who owns the uploaded asset, and is it shared
   with the experience owner/group so it plays in live servers?
8. **Where it plays** — local player, other players, NPC, prop.

If references are missing, block the key poses first and label
timing values as placeholders to be tuned in playtest.

## Core principles

### 1. Animator loads, AnimationTrack plays

- Every animated rig plays through an `Animator`: inside the
  `Humanoid` for characters/humanoid NPCs, inside an
  `AnimationController` for doors, creatures, and props.
- `animator:LoadAnimation(animation)` returns an `AnimationTrack`.
  Never use deprecated `Humanoid:LoadAnimation` in new code.
- Load each clip once per Animator and reuse the track. Calling
  LoadAnimation on every swing leaks tracks; there is a per-Animator
  limit and memory cost long before you hit it.
- `track.Length` is 0 until loaded. Preload with
  `ContentProvider:PreloadAsync` before a cutscene or boss intro.

### 2. Priority decides, weight blends

- `Enum.AnimationPriority`: Core < Idle < Movement < Action <
  Action2 < Action3 < Action4. Higher priority wins contested joints.
- Equal priorities blend by weight (`Play(fade, weight, speed)`,
  `AdjustWeight`). A 50/50 blend looks like half-strength motion.
- Always set `track.Priority` yourself after loading. Animation
  packs and marketplace clips can ship at unexpected priorities,
  which is the classic "emote looks stiff" bug.
- Only joints a clip keys are contested. An arms-only wave at Action
  leaves legs to the Movement walk cycle — author it that way.

### 3. Markers are the contract with code

- Place named keyframe markers in the Animation Editor at hit,
  footstep, release, and sound frames.
- Connect with `track:GetMarkerReachedSignal("Hit")`; the handler
  receives the marker's optional string parameter.
- Gameplay timing lives in markers, not in `task.wait(0.37)` guesses
  that break when playback speed changes.

## Workflow

### Step 1 — Animation list and state map

1. List states: idle, walk, run, jump, fall, land, attack chain,
   hurt, death, emote. Draw allowed transitions between them.
2. For each clip record: loop?, priority, fade in/out, speed,
   markers, and what interrupts it.
3. Decide the default set first (idle/walk/run/jump/fall); actions
   layered on top only read well if the base is solid.

### Step 2 — Choose the authoring tool

| Tool | Fits | Watch out for |
|---|---|---|
| Studio Animation Editor | Most clips; built in, Curve Editor, IK tools, markers, publish flow | Timeline is character-rig focused |
| Moon Animator 2 (plugin) | Cutscenes: camera, props, multiple rigs on one timeline | Third-party, paid listing; verify price/version |
| Blender + export | Complex rigs, existing 3D pipeline | Export/import friction; check joint naming |

- Verify any plugin's current Creator Store listing, price, and
  permissions yourself before building a pipeline on it.
- Whichever tool: export/publish produces an Animation asset with an
  AnimationId (`rbxassetid://...`). Ownership must match the
  experience owner or be shared via asset permissions, otherwise
  clips silently fail in live servers.

### Step 3 — Block key poses

1. Pose the extremes first: contact, passing, recoil, anticipation.
2. Root/hips first, then torso, then limbs, then head. Motion reads
   from the centre outward.
3. Push silhouettes: if the pose is unreadable as a black shape at
   gameplay camera distance, more keyframes will not save it.
4. For cycles, first and last pose must match (or loop seamlessly).

### Step 4 — Timing and easing

1. Set clip length from gameplay: e.g. attack = wind-up + strike +
   recovery. Faster is not always better; anticipation sells power.
2. Easing per keyframe (Linear, Constant, Cubic, Elastic, Bounce
   styles with In/Out/InOut directions in the editor). Linear
   everywhere reads robotic; ease into holds, snap through strikes.
3. Use the Curve Editor to fix arcs and spacing when poses are right
   but motion feels floaty or jerky.
4. Add secondary motion last: head lag, arm counter-swing, cloth or
   accessory follow-through if the rig supports it.

### Step 5 — Markers, priority, publish

1. Add markers: `FootstepL/R`, `Hit`, `Release`, `Sound:<name>`.
2. Set loop and priority in the editor; still set priority in code.
3. Publish, record the AnimationId in your asset sheet (template
   below) with rig type and version. Never paste ids from memory.

### Step 6 — Playback code

```lua
local animator = humanoid:WaitForChild("Animator")
local track = animator:LoadAnimation(swingAnimation)
track.Priority = Enum.AnimationPriority.Action
track.Looped = false
track:GetMarkerReachedSignal("Hit"):Connect(function(param)
	-- open hitbox window, play whoosh, emit particles
end)
track:Play(0.1) -- fadeTime; then weight, speed if needed
-- track:AdjustSpeed(1.2); track:Stop(0.15); track.Stopped:Once(...)
```

- Local player's own character: play on the client; it replicates
  through the Animator. NPCs: play on the server, or on clients for
  purely cosmetic high-count crowds.
- Stop everything: iterate `animator:GetPlayingAnimationTracks()`.
- Replace defaults by editing AnimationIds under the character's
  `Animate` script (idle, walk, run, jump, fall, climb, swim,
  swimidle, toolnone, toolslash, toollunge) on CharacterAdded, or
  ship a custom Animate script in StarterCharacterScripts.

### Step 7 — In-game test pass

1. Play at real camera distance, real WalkSpeed, with other clips
   layering (walk + attack, idle + emote, jump + tool).
2. Check foot sliding, pops at loop point, half-strength blends,
   marker timing vs hitbox/sound, and death/interrupt behaviour.
3. Test in a live server (or a second account), not only Studio:
   ownership and replication bugs hide in Studio solo play.
4. Test with animation packs / different avatars if players bring
   their own; your priorities must survive theirs.

## Decision tables

### Which priority?

| Clip | Priority |
|---|---|
| Breathing idle, stance | Idle |
| Walk, run, swim, climb | Movement |
| Attack, tool use, emote, interact | Action |
| Hurt flinch over an attack | Action2 |
| Cutscene / forced pose over emotes | Action3 or Action4 |
| Core | Leave to Roblox defaults |

### R6 vs R15

| Need | R6 | R15 |
|---|---|---|
| Classic blocky look | Yes | Can approximate |
| Elbow/knee bends, finer poses | No | Yes |
| Avatar animation packs | Limited | Full support |
| Simpler authoring | Yes | More joints to manage |

### Client vs server playback

| Rig | Play where | Why |
|---|---|---|
| Local player character | Client | Responsive, replicates |
| Other players | Their client | Same, via replication |
| Gameplay NPC | Server | Everyone sees the same state |
| Cosmetic crowd | Client | Saves server/replication cost |

## 100-point rubric

Score each clip set; below 70 means rework, not polish.

| Area | Points | Full marks look like |
|---|---:|---|
| Readability | 20 | Silhouette clear at gameplay distance |
| Timing & easing | 20 | Anticipation, strike, recovery feel right |
| Blending & priority | 15 | No pops, no half-strength layers |
| Foot contact / no sliding | 15 | Cycle speed matches WalkSpeed |
| Markers & sync | 10 | Hit/sound/VFX on exact frames |
| Loop & transitions | 10 | Seamless loop, clean interrupts |
| Ownership & loading | 5 | Plays live, preloaded, ids recorded |
| Performance & hygiene | 5 | Tracks reused, named, no leaks |
| **Total** | **100** | |

## Templates

### Short template — clip spec (one per animation)

```markdown
# Clip: <name>
Rig: R6 / R15 / custom    Loop: yes/no    Priority: Action
Length: <s>  Fade in/out: <s>  Playback speed: <x>
Markers: Hit @0.32, Sound:whoosh @0.28
Starts/ends in: <pose>  Interrupted by: <clips>
AnimationId: rbxassetid://<from asset sheet>
```

### Full template — animation sheet

```markdown
# Animation Sheet — <game>
## Rig and defaults
Rig type, WalkSpeed, Animate-script slots replaced, pack policy
## Clip table
Name | Loop | Priority | Length | Markers | AnimationId | Version
## State map
States and allowed transitions; what interrupts what
## Playback rules
Who plays what (client/server), fade times, track reuse, preload list
## Test log
Date, live-server check, avatar/pack check, issues, fixes
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: sword combo

A fictional three-hit combo: each swing authored arms+torso only at
Action so legs keep walking, markers `Hit` at the strike frame open
a short hitbox window, third hit at Action2 with longer recovery.
First version slid because cycle speed ignored WalkSpeed; fixing
stride timing, not adding keyframes, solved it. Rubric 86.

### Example B — synthetic: emote at half strength

A fictional wave emote looked stiff over an animation-pack idle.
Cause: both tracks sat at Action, blending 50/50. Fix: set idle to
Idle and wave to Action in code after LoadAnimation, regardless of
authored priority. No re-authoring needed.

## Failure modes

- **LoadAnimation every use** — track leak, eventual warnings.
- **Deprecated Humanoid:LoadAnimation** in new code.
- **Trusting authored priority** — pack clips override your emotes.
- **task.wait timing** instead of markers; breaks at other speeds.
- **Studio-only testing** — ownership bug ships to live servers.
- **Full-body action clips** that freeze the legs mid-walk.
- **Foot sliding** — cycle stride does not match WalkSpeed.
- **Invented AnimationIds** pasted from memory or another game.

## Prompt snippets

```text
"Here is our clip list and WalkSpeed. Build the state map, priority
for each clip, marker list, and fade times before any keyframing."
```

```text
"Audit this playback code: track reuse, priority setting, marker
sync, client vs server, preload. Cite the exact line per issue."
```

```text
"This emote plays at half strength over a pack idle. List causes in
order of likelihood and the check for each."
```

```text
"Write the Luau module that loads these clips once per Animator,
plays by name with fade/weight/speed, and exposes marker callbacks."
```

## Metrics to track

- Rubric score per clip set, before/after playtest.
- Loaded tracks per Animator in a long session (should stay flat).
- Marker-to-hitbox offset complaints from playtests.
- Clips verified in a live server vs total clips (target: all).
- Foot-slide checks passed at each WalkSpeed tier.

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio Animation Editor (Curve Editor, IK, markers).
- Moon Animator 2 plugin — third-party; verify current listing,
  price, and permissions before relying on it.
- Blender for rigs already in a 3D pipeline; verify export path.
- ContentProvider:PreloadAsync for clip loading; Developer Console
  for track/memory warnings.

## Guardrails

- Never copy another game's animation assets or ids.
- Never invent AnimationIds, plugin features, or prices.
- Animation is presentation: damage, cooldowns, and hit validation
  stay server-authoritative, never trusted from the client marker.
- Keep flashing/rapid motion reasonable for photosensitive players.
- Respect avatar/pack variety; do not assume one body type.

## Checklist

- [ ] Clip list, state map, loop/priority/markers per clip written
- [ ] Rig type and WalkSpeed match checked (no foot sliding)
- [ ] Key poses readable as silhouettes at gameplay distance
- [ ] Easing set deliberately; loop point seamless
- [ ] Markers placed; code connects via GetMarkerReachedSignal
- [ ] Priority set in code after every LoadAnimation
- [ ] Tracks loaded once and reused; preload before cutscenes
- [ ] Client/server playback choice per rig documented
- [ ] Asset ownership/shared permissions verified in live server
- [ ] Tested layered: walk+attack, idle+emote, jump+tool
- [ ] Rubric scored; deductions fixed or explicitly accepted

## Ask first

- Before switching rig type (R6↔R15) mid-project; clips do not port
  for free.
- Before buying plugins or animation packs for the pipeline.
- Before replacing default animations players may have paid for.
- If references point at a specific existing game: confirm
  inspiration boundaries before animating anything close to it.

## Edge cases

- **Death mid-clip** — stop tracks, let ragdoll/death state win.
- **Tool equip during emote** — decide interrupt priority up front.
- **Speed buffs** — AdjustSpeed on Movement clips with WalkSpeed,
  or feet slide exactly when players feel powerful.
- **Huge/tiny avatars** — stride and reach markers shift; test.
- **Animation not loaded yet** — Length 0; guard marker/time logic.

## Handoffs

- To **roblox-vfx-particles**: marker names/times for bursts/trails.
- To **roblox-sound-design**: marker names for whoosh/footsteps.
- To **roblox-npc-ai**: NPC clip set, priorities, interrupt rules.
- To gameplay/Luau work: clip names, ids, marker contract per clip.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-animation/SKILL.md
```

Keep the animation sheet and asset ids in your project vault, not
inside the skill. Update clip values per game; keep the workflow.

## FAQ

**Why does my animation play in Studio but not live?**
Usually ownership: the asset is not owned by/shared with the
experience owner. Re-publish under the right owner or share it.

**Why is my emote half strength?**
Equal-priority blending. Set priorities explicitly in code.

**Animation Editor or Moon Animator?**
Editor for gameplay clips; Moon Animator 2 when camera, props, and
multiple rigs share one cutscene timeline. Verify its listing first.

**How do I stop foot sliding?**
Match stride length × cycles/sec to WalkSpeed, or AdjustSpeed the
Movement track when WalkSpeed changes.

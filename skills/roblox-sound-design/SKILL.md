---
name: roblox-sound-design
description: Use when adding, mixing, or fixing Roblox audio — music, ambience, footsteps, UI sounds, combat SFX, positional 3D sound — with SoundService, SoundGroups, rolloff, and volume hierarchy. Triggers on "Roblox sound", "SoundService", "SoundGroup", "background music", "footstep sounds", "3D audio", "rolloff", or "sounds too loud".
license: MIT
---

# Roblox Sound Design

Audio players feel before they notice: hits land, menus click,
worlds breathe. Mix hierarchy first, individual sounds second —
a great sound at the wrong volume is a bug.

## When to use

- Background music systems: menu, gameplay, combat, boss, zones.
- Ambience: wind, water, crowd, cave, machinery, weather.
- SFX: footsteps, swings, hits, pickups, abilities, explosions.
- UI sounds: click, hover, error, purchase, notification.
- Positional audio so players hear where things happen.
- Fixing clipping, muddiness, repetition fatigue, silent sounds.
- Player volume settings (music/SFX sliders) that actually work.

## Do NOT use

- For uploading audio you do not have rights to. Check licences;
  "found on the internet" is not a licence.
- For copying another game's music or signature sounds.
- For voice chat features beyond naming the option; check current
  Creator Hub docs and eligibility rules.
- To invent audio asset ids. An id you have not uploaded/licensed
  does not exist in your game.
- For gameplay logic. Sound reports state; server decides state.

## Inputs — collect before mixing

Ask for, or state your assumptions about, each of these:

1. **Sound list** — every sound in scope, grouped: music, ambience,
   SFX, UI, character, world objects.
2. **Mood references** — tracks/games for tone; note what NOT to copy.
3. **Sources** — uploaded assets, Creator Store audio, original
   recordings, licensed library; who owns each id?
4. **Camera/gameplay** — first/third person decides how positional
   audio must be; competitive games need audio cues to be fair.
5. **Worst case** — boss fight + 12 players + weather + UI: what
   must still be audible, what ducks or drops?
6. **Settings** — music/SFX/ambience sliders promised to players?
7. **Loop needs** — seamless loops for music/ambience, or stingers?
8. **Device reality** — many players on phone speakers or muted;
   nothing critical may be audio-only.

If sources are missing, build the hierarchy with placeholders and
mark every id as to-be-replaced; mix structure still transfers.

## Core principles

### 1. Hierarchy beats volume

- Assign every `Sound` to a `SoundGroup` (Music, Ambience, SFX, UI,
  Character). Group `Volume` scales members; player sliders drive
  group volumes, never individual sounds.
- Decide the pecking order: gameplay cues > UI feedback > character
  > world SFX > ambience > music. When everything fights, music
  and ambience yield first.
- `Sound.Volume` runs 0–10, but sane mixes live well under 1 per
  sound. Stacking ten sounds at Volume 1 clips and muddies.

### 2. Parent decides positional or global

- `Sound` under `SoundService` or `Workspace`: global — same volume
  and pan everywhere. Music, UI, and stingers live here.
- `Sound` under a `BasePart` or `Attachment`: positional — volume
  falls off with listener distance. Footsteps, machines, NPCs,
  projectiles live here.
- Moving the parent changes the behaviour. "My 3D sound plays
  everywhere" almost always means wrong parent.

### 3. Rolloff is level design

- `RollOffMinDistance`: full volume inside this range.
- `RollOffMaxDistance`: silent beyond this range.
- `RollOffMode`: curve shape (Inverse, InverseTapered, Linear,
  LinearSquare). InverseTapered is a good default for world sounds.
- Tune distances in studs against your map scale: a door creak at
  200 studs is noise; a boss roar at 40 studs is a missed warning.
- `SoundService` globals (`RolloffScale`, `DopplerScale`,
  `DistanceFactor`, `AmbientReverb`) shape everything; set them
  deliberately, once, and document why.

## Workflow

### Step 1 — Sound list and hierarchy

1. Table every sound: group, positional/global, loop?, trigger,
   priority when busy, source/licence, asset id.
2. Create SoundGroups under SoundService: Master approach via group
   volumes; Music/Ambience/SFX/UI/Character beneath.
3. Set starting group volumes conservatively (music low, cues
   clear). You will raise things in playtest; starting loud hides
   which sound is actually carrying the read.

### Step 2 — Source and prepare assets

1. Upload/licence audio; record ids in the sound sheet. Verify each
   id plays in a live server, not only Studio (ownership matters).
2. Trim silence at heads: a 200ms silent lead makes hits feel late.
3. Make loops seamless: loop point at zero-crossing/beat, test
   `Looped = true` for a full minute; clicks at the seam fatigue.
4. Normalise perceived loudness across a group so one footstep
   variant is not twice as loud as its siblings.
5. Keep files as short as the job allows; long ambience loops cost
   download/memory for every player.

### Step 3 — Music system

1. One music Sound at a time under SoundService, in Music group.
2. Crossfade, never hard-cut: tween outgoing Volume to 0 while
   incoming rises (TweenService on Volume), then Stop the old.
3. States: menu / explore / combat / boss / victory. Define entry
   and exit conditions with hysteresis so combat music does not
   flap when one enemy aggros for a second.
4. Duck music briefly under big stingers (level-up, boss intro)
   instead of making stingers louder.
5. Respect the player's music slider at all times, including
   cutscenes. Forced loud music is an instant mute.

### Step 4 — Ambience and world audio

1. Base bed per zone (wind, birds, crowd) global or large-rolloff
   positional; crossfade on zone change.
2. Detail emitters positional: waterfall, forge, alarm, vending
   hum — each with rolloff matched to its importance radius.
3. Random one-shots (distant thunder, creaks) on timers with wide
   variance; metronome ambience reads as a bug.
4. Reverb: `AmbientReverb` presets (cave, room, etc.) or SoundGroup
   effects where suitable; test speech/cues stay intelligible.

### Step 5 — SFX and character audio

1. Layer hits: transient (click/thock) + body (thump) + tail
   (ring/debris). One sample rarely sells weight alone.
2. Vary repetition: 3–5 variants per frequent sound, or randomise
   `PlaybackSpeed` slightly (e.g. 0.95–1.05). Identical footsteps
   are the fastest route to "cheap".
3. Footsteps by surface material where it matters; sync to
   animation markers (roblox-animation), not timers.
4. Cap simultaneous instances of the same sound; 12 identical hit
   sounds in one frame is clipping, not impact. Pool and throttle.
5. Positional cues for off-screen danger must be fair: consistent
   rolloff, no silent-but-deadly attacks in competitive modes.

### Step 6 — UI audio

1. Small set: click, hover (subtle or none), confirm, error,
   purchase, notification. UI group, global parent.
2. Error and confirm must differ by more than pitch alone.
3. Never punish: repeated error buzzes at full volume train players
   to mute the game.
4. UI sounds obey the SFX/UI slider and stay quieter than cues.

### Step 7 — Mix and test pass

1. Play worst case: combat + music + ambience + UI + weather.
2. Test on phone speaker, earbuds, and muted (visuals must carry).
3. Walk away from positional sources; check rolloff radii vs map.
4. Loop test: music/ambience seams for several minutes.
5. Settings test: every slider to 0 and max; nothing escapes its
   group. Save settings per player if promised.

```lua
-- Crossfade sketch: groups + tweens, ids from your sound sheet
local TweenService = game:GetService("TweenService")
local function crossfade(from: Sound?, to: Sound, seconds: number)
	to.Volume = 0
	to:Play()
	TweenService:Create(to, TweenInfo.new(seconds), {Volume = 0.5}):Play()
	if from then
		local fade = TweenService:Create(from, TweenInfo.new(seconds), {Volume = 0})
		fade:Play()
		fade.Completed:Once(function() from:Stop() end)
	end
end
```

Note: newer audio objects (AudioPlayer/AudioEmitter and related)
exist alongside legacy `Sound`. Check current Creator Hub docs
before starting a greenfield system; this skill's hierarchy,
rolloff, and mixing rules transfer either way.

## Decision tables

### Global or positional?

| Sound | Parent | Why |
|---|---|---|
| Music, stingers | SoundService | Same everywhere |
| UI click/error | SoundService | Interface, not world |
| Footsteps, NPC voice | Character part | Location is information |
| Waterfall, machine | World part/Attachment | Findable by ear |
| Zone ambience bed | SoundService or wide rolloff | Mood, not a point |

### Rolloff starting points (tune to your map)

| Sound | Min | Max | Mode |
|---|---:|---:|---|
| Footstep, door | 5–10 | 40–60 | InverseTapered |
| Combat hit, ability | 10–20 | 80–120 | InverseTapered |
| Boss roar, alarm | 30–60 | 250+ | Inverse |
| UI/music | — | — | Global, no rolloff |

## 100-point rubric

Score the audio pass; below 70 means rework, not polish.

| Area | Points | Full marks look like |
|---|---:|---|
| Hierarchy & clarity | 20 | Cues audible in worst case, no clipping |
| Music system | 15 | States, crossfades, ducking, slider-safe |
| Ambience | 15 | Zones breathe, seams inaudible |
| SFX quality & variety | 20 | Layered, varied, synced to markers |
| Positional accuracy | 15 | Rolloff matches map and fairness |
| Settings & accessibility | 10 | Sliders work, muted play still fair |
| Hygiene | 5 | Ids/licences recorded, pooled, throttled |
| **Total** | **100** | |

## Templates

### Short template — sound spec (one per sound)

```markdown
# Sound: <name>
Group: Music/Ambience/SFX/UI/Character   Parent: global/positional
Loop: yes/no   Trigger: <event/marker>   Priority: <when busy>
Volume: <x>  PlaybackSpeed: <x or range>  Rolloff: min/max/mode
AssetId: rbxassetid://<from sheet>   Source/licence: <...>
Variants: <count>   Max simultaneous: <n>
```

### Full template — sound sheet

```markdown
# Sound Sheet — <game>
## Hierarchy and group volumes; slider mapping
## Music states and transition rules (with hysteresis)
## Sound table
Name | Group | Parent | Loop | Trigger | Rolloff | AssetId | Licence
## Rules
Cue priority order; variation policy; throttle caps; ducking rules
## Test log
Date, worst case, devices, loop seams, slider test, fixes
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: combat that turned to mud

A fictional arena: music, ambience, and 12 players' hits all near
Volume 1, no groups. Fix: groups with music/ambience lowered,
per-sound throttle caps, hit layers trimmed. Nothing re-recorded;
hierarchy alone cleared the mix. Rubric 61 → 85.

### Example B — synthetic: footsteps heard across the map

A fictional stealth game's footsteps were global (parented to
SoundService) with no rolloff, so hiding was impossible. Moving
them onto character parts with 8/50 InverseTapered rolloff made
distance readable and stealth fair.

## Failure modes

- **Everything at Volume 1** — clipping, mud, no hierarchy.
- **Wrong parent** — positional intent, global result (or reverse).
- **Identical repetition** — one footstep sample, no variation.
- **Hard-cut music** and combat-state flapping.
- **Silent lead-in** on hit sounds; impact feels delayed.
- **Loop seams** clicking every 30 seconds.
- **Unlicensed audio** uploaded on hope; takedowns break the game.
- **Audio-only critical cues** for muted/phone-speaker players.

## Prompt snippets

```text
"Here is our sound list and map scale. Assign groups, parents,
rolloff values, and priority order before any asset work."
```

```text
"Design the music state machine: states, transitions with
hysteresis, crossfade times, ducking rules, slider behaviour."
```

```text
"Audit this mix against the rubric. Flag clipping risks, wrong
parents, repetition fatigue, and sounds escaping their group."
```

```text
"Write the Luau sound manager: group volumes from player settings,
pooled one-shots with throttling, crossfading music states."
```

## Metrics to track

- Rubric score per audio pass, before/after mix test.
- Sounds verified live with licence recorded vs total (target: all).
- Worst-case test passed on phone speaker (yes/no per release).
- Player mute rate / slider changes if you instrument settings.
- Complaints mentioning loudness or repetition, per update.

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio (SoundService, SoundGroups, properties, playtest).
- Audio editor for trimming, looping, normalising (any DAW/editor).
- Creator Store audio / licensed libraries — verify licence terms.
- Headphones + phone speaker for the mix pass; Developer Console
  for failed-to-load asset warnings.

## Guardrails

- Never upload audio without rights; record source and licence.
- Never invent asset ids or licence terms.
- Keep peak loudness sane; sudden full-volume stingers harm trust
  and ears. Duck instead of blasting.
- Critical information is never audio-only.
- Player volume settings are promises: nothing bypasses them.

## Checklist

- [ ] Sound list tabled: group, parent, loop, trigger, licence, id
- [ ] SoundGroups created; sliders drive groups, not sounds
- [ ] Global vs positional parent correct per sound
- [ ] Rolloff min/max/mode tuned to map scale
- [ ] Music states, crossfades, hysteresis, ducking defined
- [ ] Loops seamless; heads trimmed; loudness normalised per group
- [ ] Frequent sounds varied (variants or PlaybackSpeed jitter)
- [ ] Simultaneous-instance caps and pooling for busy SFX
- [ ] Marker sync for footsteps/hits where animation exists
- [ ] Worst-case mix tested: phone speaker, earbuds, muted
- [ ] Rubric scored; deductions fixed or explicitly accepted

## Ask first

- Before licensing/purchasing audio or commissioning music.
- Before changing established music identity mid-project.
- Before adding voice features or always-on ambience layers.
- If references point at a specific existing game: confirm
  inspiration boundaries before sounding anything close to it.

## Edge cases

- **Muted players** — telegraphs and UI must carry the same info.
- **Many same-frame sounds** — throttle by priority, drop ambience.
- **Underwater/cave zones** — reverb/filter changes, cue clarity.
- **Long sessions** — ambience/music fatigue; vary or rest layers.
- **Asset fails to load** — game must not break or spam errors.

## Handoffs

- To **roblox-animation**: marker names sounds sync to.
- To **roblox-vfx-particles**: paired effect per sound layer.
- To **roblox-map-building**: zone boundaries for ambience/music.
- To gameplay/Luau work: trigger events, settings save format.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-sound-design/SKILL.md
```

Keep the sound sheet and licences in your project vault, not inside
the skill. Update values per game; keep the workflow.

## FAQ

**Why is my 3D sound heard everywhere?**
It is probably parented to SoundService/Workspace (global). Parent
it to a BasePart/Attachment for positional rolloff.

**How loud should music be?**
Quieter than cues and UI, always. If players raise SFX to hear
hits over music, the hierarchy is upside down.

**One footstep sound or many?**
Several variants or slight PlaybackSpeed jitter. Repetition is
fatigue.

**Legacy Sound or newer audio objects?**
Check current Creator Hub docs for your start date and needs;
hierarchy, rolloff thinking, and mixing rules apply to both.

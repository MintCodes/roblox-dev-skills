# Art and feel prompts: UI, Blender, VFX, animation, audio, lighting

## P-25 UI screen plan

**Use when** a new screen is needed.
**Prompt**

```
Plan the <screen name> for <game>. List every element, its job, its priority,
what it shows when data is missing, and the phone layout at 720p. Scale only,
one accent colour, two fonts maximum. No code yet.
```

**Reject if** the plan needs a mouse to navigate.

## P-26 UI implementation

**Use when** the plan is agreed.
**Prompt**

```
Implement <screen> as a ScreenGui with typed Luau that builds it.
Rules: Scale only, AnchorPoint set explicitly, UICorner in Scale, UIStroke
scaled, TextScaled with UITextSizeConstraint, safe insets respected.
Show the tree first, then the code.
```

**Reject if** it hardcodes Offset for layout.

## P-27 Fix a broken phone layout

**Use when** the UI works on desktop only.
**Prompt**

```
This UI breaks on a phone: <screenshot description or measurements>.
Here is the tree and the sizes: <paste>.
Find every Offset that should be Scale, every missing AnchorPoint, and every
text that can overflow. Give a minimal diff.
```

**Reject if** the fix adds a UIScale that hides the problem.

## P-28 Blender model brief

**Use when** an asset must be modelled.
**Prompt**

```
Model brief for <object>: silhouette in one sentence, real-world size in
studs, triangle budget <n>, texture set (colour, normal, roughness, metalness),
UV rules, pivot location, collision shape. Output: FBX at 1 unit = 1 stud.
```

**Reject if** the brief has no triangle budget.

## P-29 Model review before import

**Use when** a mesh is about to be uploaded.
**Prompt**

```
Check this model against Roblox limits: triangle count, watertight, no n-gons,
no zero-thickness faces, scale, applied transforms, pivot, UVs inside 0-1,
texture sizes. List violations with the fix, before I export.
```

**Reject if** it skips the 20,000 triangle limit.

## P-30 VFX recipe

**Use when** an effect needs to read as impactful.
**Prompt**

```
Design a VFX stack for <action> lasting <ms>. Layers: flash, core, debris,
ring, light, sound. Give each: emitter properties, lifetime, size curve,
transparency curve, colour, and the mobile budget. Say which layer to cut
first if it is too expensive.
```

**Reject if** every layer starts and ends on the same frame.

## P-31 Fix a flat effect

**Use when** an effect looks cheap.
**Prompt**

```
This effect reads flat: <describe>. Here are the emitter settings: <paste>.
Diagnose against: silhouette, timing, transparency curve, colour ramp, light
emission, layering. Give three changes ranked by impact.
```

**Reject if** the advice is "add more particles".

## P-32 Animation brief

**Use when** a clip must communicate weight.
**Prompt**

```
Animation brief for <action>: rig, duration, priority, key poses with timing,
what the marker at <frame> means for gameplay, loop or one-shot, and how it
blends back to idle. Keep it under <n> seconds.
```

**Reject if** the clip has no gameplay marker.

## P-33 Animation debugging

**Use when** a clip does not play or gets overridden.
**Prompt**

```
This animation <does not play | snaps back | is overridden>. Rig: <R6/R15>.
Load path: <paste>. Check: Animator vs Humanoid, ownership, priority, Looped,
weight, and whether the asset belongs to the right account.
```

**Reject if** the fix is "add task.wait".

## P-34 Sound design pass

**Use when** a game sounds thin.
**Prompt**

```
Sound pass for <action>. Give three layers: transient, body, tail. For each:
what it communicates, duration, volume relative to music, randomisation range,
and a licence-safe source type. Then list what to remove.
```

**Reject if** every sound is at full volume.

## P-35 Lighting mood

**Use when** a scene looks grey.
**Prompt**

```
Lighting plan for <scene mood>. Choose technology, ambient and outdoor light,
Atmosphere settings, one or two post effects, and shadow rules. State the
mobile cost of each choice and what to drop on low-end devices.
```

**Reject if** it turns on every post effect at maximum.

## P-36 Asset licence audit

**Use when** shipping anything you did not make.
**Prompt**

```
Audit these assets for a Roblox release: <list with sources>.
For each: licence, attribution required (yes/no), commercial use allowed,
modification allowed, share-alike risk, and whether it can ship in a monetised
experience. Flag anything that cannot be verified.
```

**Reject if** the answer treats "free download" as a licence.

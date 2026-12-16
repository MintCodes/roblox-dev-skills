---
name: blender-to-roblox-assets
description: Use when creating or importing 3D assets for Roblox via Blender — concept reference to model, Blender MCP assisted modelling, FBX export at stud scale, triangle budgets, UVs and PBR textures, Studio Import 3D, collision settings, and Open Cloud Assets API uploads. Triggers on "Blender to Roblox", "FBX import", "mesh too big", "SurfaceAppearance", "Blender MCP", or "asset upload".
license: MIT
---

# Blender to Roblox Assets

Take an asset from a reference image to a correctly scaled, textured,
collidable mesh in Roblox Studio — with the source .blend saved, the
licence checked, and no mystery giant/tiny imports.

## When to use

- Modelling props, weapons, vehicles, buildings, or set dressing.
- Driving Blender through an MCP connection from an AI assistant.
- Fixing imports that arrive huge, tiny, rotated, untextured, or
  with broken collision.
- Setting triangle, texture, and naming budgets for a team.
- Batch-uploading finished assets via the Open Cloud Assets API.
- Auditing third-party models/textures for licence safety.

## Do NOT use

- For UI design (see roblox-ui-design) or Luau systems.
- To rip, re-upload, or lightly edit other creators' Roblox assets,
  or models from other games. Licence check is mandatory, not decor.
- For character rigging/animation beyond noting handoff needs; that
  deserves its own workflow with rig tests in Studio.
- To claim an MCP tool did something it did not report back.

## Inputs — collect before modelling

1. **Concept reference image(s)** — front, side, and detail views if
   possible; note what to take (silhouette, palette, proportions)
   and what to change.
2. **Asset role** — hero prop seen close, background dressing, or
   repeated modular piece. Role sets the triangle/texture budget.
3. **Target size in studs** — height/length in world; compare against
   a character at roughly **5–6 studs tall**.
4. **Style** — low-poly flat, stylised PBR, realistic; match the game.
5. **Texture plan** — flat colours, hand-painted, or PBR maps.
6. **Collision need** — walk-through decor, solid prop, or precise
   gameplay collision (stairs, ramps, cover).
7. **Licence/source** — original, commissioned, or third-party with
   terms you have actually read.
8. **Destination** — single Studio import, or API upload for reuse
   across places.

## Scale ground rules

- **1 Blender unit = 1 stud** is the working convention in this skill.
- Model in metres-as-studs: a door about 7 studs tall, a character
  reference block 5–6 studs tall standing next to your model.
- FBX export: use **global_scale 0.01** in the common Blender→Roblox
  recipe (Blender's FBX exporter works in centimetre assumptions;
  0.01 brings units back to 1 unit = 1 stud in Studio). Verify on
  first import of every new pipeline version — exporters change.
- Always place a known-size reference (character block or door frame)
  in the Blender scene and again in Studio after import. Eyeballing
  scale without a reference is how 40-stud chairs happen.
- If an import arrives exactly 100× too big or small, suspect the
  global_scale / unit setting before touching the model.

## Workflow

### Step 1 — Concept reference pass

1. Pin references where you can see them while modelling (Blender
   reference images, or a board in your vault).
2. Write three lines: silhouette, key proportions (in studs), palette.
3. Decide the simplification: which details become geometry, which
   become texture, which get dropped for the triangle budget.
4. Check licence now if any part is third-party (see Step 9).

### Step 2 — Blockout

1. Primitive shapes only; match silhouette and stud dimensions.
2. Character reference block (5–6 studs) beside the asset.
3. Screenshot blockout next to reference; fix proportions before detail.
4. Set the **origin/pivot** deliberately: ground contact point for
   props, hinge point for doors, grip point for tools/weapons,
   centre for things that rotate. Pivot pain is permanent if ignored.

### Step 3 — Modelling (manual or Blender MCP)

**Manual:** model clean topology, keep quads where deformation or
subdivision matters, avoid n-gons on visible curved surfaces, bevel
hard edges slightly so light catches them in Roblox.

**Blender MCP assisted:** the community **ahujasid/blender-mcp**
project connects an AI assistant to Blender via an addon and MCP
server. Typical tools exposed include:

- `get_scene_info` — inspect objects, transforms, and scene state.
- `execute_blender_code` — run Python inside Blender to create or
  modify objects.
- Viewport/screenshot-style tools (naming varies by version) so the
  assistant can *look* at the result instead of guessing.

Working rules for MCP modelling:

1. Start with `get_scene_info`; never assume an empty scene.
2. Build in small `execute_blender_code` steps: blockout first,
   screenshot/look, adjust, then detail. One giant script that
   "makes a castle" produces an uneditable castle.
3. Name every object meaningfully as it is created.
4. After each step, verify dimensions in studs from scene info,
   not from the script's intentions.
5. Save the .blend after each accepted stage (see Step 10).
6. The human judges silhouette and style; the assistant executes.
   If it looks wrong, say what is wrong in proportion terms.

Verify current blender-mcp installation steps from its repository;
addon/server versions change, and this skill does not pin them.

### Step 4 — Triangle budget

- Hard ceiling to respect: **≤20,000 triangles per mesh** — treat
  this as an upper bound you should rarely approach, and confirm
  current Studio limits, as platform limits can change.
- Aim far lower for anything repeated or background:
  - Small prop: a few hundred triangles is often plenty.
  - Hero prop / weapon: low thousands.
  - Building shell: split into modular meshes instead of one giant.
- Reduce with decimation only on organic shapes; on hard-surface
  models, remove hidden faces, simplify cylinders' segment counts,
  and delete interior geometry first.
- Count triangles in Blender (statistics overlay) before export,
  and again from the imported mesh in Studio.

### Step 5 — Apply transforms and clean up

Before export, for every object:

1. **Apply transforms** (location/rotation/scale) so Studio receives
   the size you see, not a scale multiplier waiting to surprise you.
   Keep intentional pivot placement — applying transforms must not
   move the origin you chose in Step 2; check after applying.
2. Recalculate normals; fix flipped faces (they render dark/invisible).
3. Remove stray vertices, duplicate geometry, and unused materials.
4. Join or separate meshes deliberately: one mesh per material set
   and per collision need is a good default. Name meshes finally —
   names travel into Studio and into your asset records.

### Step 6 — UVs and textures

1. UV unwrap with seams hidden on undersides/backs; keep texel
   density roughly even across the asset.
2. Texture size: **PNG, ≤1024×1024 typical** for props; smaller
   (256/512) for repeated or distant items. Bigger only for hero
   assets seen very close, with a reason.
3. Power-of-two dimensions; no baked text you may need to change.
4. For PBR: prepare maps for **SurfaceAppearance** in Studio —
   ColorMap, NormalMap, RoughnessMap, MetalnessMap. Keep maps from
   the same source/set so they align; mismatched maps look broken
   in ways players notice but cannot name.
5. Flat-colour stylised assets may skip textures entirely and use
   part colour/material — cheaper and often cleaner. Decide early.
6. Name texture files after the asset: `crate_color.png`,
   `crate_normal.png`, and keep them beside the .blend.

### Step 7 — FBX export

Recipe (verify against your Blender version):

```text
Format:            FBX (.fbx)
Selected objects:  only the asset (not lights, cameras, references)
global_scale:      0.01   (1 unit = 1 stud in Studio)
Apply transforms:  on, where the exporter offers it
Forward/up axes:   defaults first; fix only if import is rotated,
                   and record the working settings in the vault
Embed textures:    off — upload textures separately and reference
                   them, so you control asset IDs and reuse
```

Export to a versioned folder: `exports/crate_v3.fbx`. Never overwrite
the only copy of a known-good export.

### Step 8 — Import into Studio

1. Studio → **Import 3D** (Avatar/Asset import tools; exact ribbon
   location varies by Studio version). Select the FBX.
2. In the import preview: check size against a character, check
   orientation, check that all meshes/materials arrived.
3. After import: place beside a 5–6 stud character reference.
   Measure. A door you can walk through beats a door that looks right.
4. Apply textures / SurfaceAppearance with the uploaded map IDs.
5. Set **CollisionFidelity** per need (table below), plus
   CanCollide / CanQuery / CanTouch deliberately, not by default.
6. Anchor, group into a Model with a clean name, set PrimaryPart
   if scripts will move it.
7. Playtest: walk into it, jump on it, shoot/raycast it if relevant,
   view it from gameplay camera distance, not editor close-up.

### CollisionFidelity decision table

| Setting | Use when | Cost/risk |
|---|---|---|
| Default | Simple props, roughly boxy | Cheap; may block doorways oddly |
| Hull | Convex-ish props, rocks | Moderate; fills concavities |
| Box | Crates, walls, performance-critical repeats | Cheapest; corners may float/block |
| PreciseConvexDecomposition | Stairs, ramps, cover, hero geometry | Most accurate; heaviest — use sparingly |

Rule: precise collision only where gameplay touches it. Background
dressing gets Box or no collision at all.

### Step 9 — Licence check (before upload, not after)

- Original work: fine; keep source files as proof of authorship.
- **Poly Haven** and similar libraries: many assets are **CC0** —
  still open the specific asset page and confirm its licence and
  any attribution note; "the site is mostly CC0" is not a licence.
- Other libraries/marketplaces: read the actual terms for commercial
  use, redistribution inside a game, and modification. Screenshot
  or save the licence text with the asset record.
- Commissioned work: confirm in writing that game use and
  modification are included.
- No licence found = do not ship it. Replace or remodel.

### Step 10 — Save and record

- Save the **.blend** with packed or clearly-pathed textures.
- Keep: reference images, .blend, exported FBX, texture PNGs,
  licence note, and Studio asset IDs in one asset folder.
- Record in the vault: stud dimensions, triangle count, texture
  sizes, collision setting, asset IDs, version history.

### Step 11 — Open Cloud Assets API upload (optional)

For teams reusing assets across places or automating uploads:

- The **Open Cloud Assets API** can upload assets programmatically
  with an API key scoped to the owning user/group.
- Use it for batch uploads and CI-style pipelines; use Studio
  Import 3D for one-offs and first-time verification.
- Guardrails: API keys are secrets — never commit them, never paste
  them into chat or code shared publicly; scope keys minimally;
  test on one asset and verify the returned asset ID in Studio
  before batching.
- Record every returned asset ID against the asset version; an
  upload you cannot trace is an asset you cannot update.

## Decision tables

### Geometry vs texture detail

| Detail | Geometry | Texture/normal map |
|---|---|---|
| Silhouette-changing (handles, spikes) | Yes | No |
| Surface pattern (planks, rivets) | No | Yes |
| Shallow grooves, scratches | No | Normal/roughness |
| Gameplay collision shape | Yes, simplified | n/a |

### One mesh vs many

| Situation | Choice |
|---|---|
| Single material, single collision need | One mesh |
| Parts move separately (door, lid) | Separate meshes/models |
| Repeated modular pieces | Separate, reuse the same mesh |
| Approaching triangle ceiling | Split by area/material |

## 100-point rubric

| Area | Points | Full marks look like |
|---|---:|---|
| Scale & pivot | 20 | Correct studs vs character, sane origin |
| Silhouette/style match | 15 | Reads as the reference at gameplay distance |
| Triangle economy | 15 | Far under ceiling, no hidden waste |
| UVs & textures | 15 | Even density, ≤1024 typical, maps aligned |
| Materials/PBR | 10 | SurfaceAppearance set correctly or clean flat |
| Collision | 10 | Right fidelity, playtested on foot |
| Hygiene | 10 | Applied transforms, names, saved .blend, records |
| Licence | 5 | Checked and filed before upload |
| **Total** | **100** | |

## Templates

### Short template — asset card

```markdown
# Asset: <name> v<n>
Role: hero / prop / modular / background
Size (studs): L x W x H   Triangles: <n>   Textures: <sizes>
CollisionFidelity: <setting>   Pivot: <where>
Source: original / <library + licence>
Files: .blend / .fbx / textures / asset IDs
```

### Full template — asset production sheet

```markdown
# Asset Production — <name>
## Reference & direction
Images, silhouette notes, palette, simplifications decided.
## Budgets
Studs, triangles, texture sizes, mesh count.
## Build log
Blockout screenshot, MCP/manual steps, problems and fixes.
## Export record
Blender version, FBX settings (global_scale etc.), file versions.
## Studio record
Import date, asset IDs, SurfaceAppearance maps, collision,
playtest notes (walk/jump/raycast), rubric score.
## Licence
Source, licence name, link/screenshot filed, attribution needed?
## Versions
v1 ... v2 ... what changed and why.
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: market crate

A fictional wooden crate, 3×3×3 studs, blockout checked against a
5.5-stud character block. 412 triangles after removing hidden faces.
One 512×512 colour map, no normal map (stylised game). FBX at
global_scale 0.01 imported at exactly 3 studs. CollisionFidelity Box.
Rubric 88; deduction for slightly uneven texel density on the lid.

### Example B — synthetic: MCP-assisted lantern

A fictional hanging lantern built via blender-mcp: `get_scene_info`
first, blockout cylinders via `execute_blender_code`, viewport check,
proportions corrected (too tall by 1 stud), then detail. Emissive
look faked with a bright material part in Studio rather than baked
texture. .blend saved at blockout and final stages. Licence: original.

## Failure modes

- **100× scale error** — global_scale/unit mismatch; fix export, not
  by scaling the part in Studio (collision and reuse suffer).
- **Unapplied transforms** — asset resizes or rotates when grouped,
  scripted, or re-imported.
- **Pivot at world origin** — rotation orbits the asset around a
  point metres away; doors swing through walls.
- **Triangle blowout** — subdivision left on, cylinder segments in
  the hundreds, hidden interior geometry exported.
- **Oversized textures** — 4096 maps on background props; slow loads,
  memory pressure, no visible benefit.
- **Mismatched PBR maps** — normal map from another asset; lighting
  looks haunted.
- **Precise collision everywhere** — physics cost for decor nobody
  touches; or Default collision blocking a doorway.
- **Licence assumed** — "free download" treated as "free to ship".
- **No .blend saved** — every fix means remodeling from the FBX.
- **MCP one-shot scripts** — giant generated scene, nothing named,
  nothing editable, proportions unverified.

## Prompt snippets

```text
"Using Blender MCP: get_scene_info first. Block out a <asset> at
<LxWxH> studs next to a 5.5-stud character block. Screenshot before
adding detail. Name every object."
```

```text
"Audit this asset card against the rubric: scale, triangles,
textures, collision, licence. List deductions with fixes."
```

```text
"My FBX imports 100x too big. Walk the export settings checklist
(global_scale, units, applied transforms) before suggesting rescale."
```

```text
"Plan the simplification: which reference details become geometry,
which become texture, which drop — within <n> triangles?"
```

## Metrics to track

- Triangles per asset vs budget; total scene triangle trend.
- Texture memory: count and sizes of maps per area.
- Import first-try success rate (scale/orientation correct).
- Assets with filed licence notes (target: 100% of shipped assets).
- Rubric score per hero asset; rework count after playtest.

No industry statistics are claimed; measure your own pipeline.

## Tools

- Blender (modelling, UVs, FBX export) — save .blend sources.
- ahujasid/blender-mcp (addon + MCP server) for assistant-driven
  modelling: `execute_blender_code`, `get_scene_info`, viewport look.
  Verify install steps from its repository for your version.
- Roblox Studio Import 3D, SurfaceAppearance, CollisionFidelity.
- Open Cloud Assets API for programmatic uploads (scoped API key).
- Reference/licence sources such as Poly Haven (check per-asset CC0).
- Image editor for texture cleanup and map preparation.

## Guardrails

- Licence checked and filed before any upload or publish.
- API keys never in chat, code commits, or shared documents.
- Never re-upload others' Roblox assets or ripped game models.
- Verify scale against a character reference on every first import.
- Keep .blend + textures + licence together; FBX alone is not source.
- Confirm current platform limits (triangles, texture sizes) in
  official docs when close to a ceiling; limits can change.

## Checklist

- [ ] Reference annotated; silhouette/proportions/palette written
- [ ] Stud dimensions set; character block (5–6 studs) in scene
- [ ] Pivot/origin placed deliberately
- [ ] Triangles counted; far under 20,000 per mesh or justified
- [ ] Transforms applied; normals correct; names final
- [ ] UVs clean; PNG textures ≤1024 typical; PBR maps aligned
- [ ] FBX exported, global_scale 0.01, versioned filename
- [ ] Studio Import 3D checked vs character; orientation correct
- [ ] SurfaceAppearance/materials applied; IDs recorded
- [ ] CollisionFidelity chosen per need; playtested on foot
- [ ] Licence verified and filed
- [ ] .blend saved with textures; asset card completed
- [ ] API upload (if used) verified in Studio, IDs recorded

## Ask first

- Before exceeding triangle/texture budgets for a hero asset.
- Before using any third-party asset with unclear licence terms.
- Before batch API uploads or creating/scoping API keys.
- Before replacing an asset already placed throughout a live game.
- Before adopting MCP automation for a whole asset set (pilot one).

## Edge cases

- **Very large structures** — split into modular meshes; one giant
  mesh hits ceilings and culling/collision get awkward.
- **Thin geometry** (blades, signs) — give slight thickness or
  double-sided material thought; single planes vanish edge-on.
- **Transparent/glass parts** — separate mesh/material; sorting and
  collision decided explicitly.
- **Animated/moving parts** — pivot at hinge/axle from blockout;
  retrofitting pivots after texturing is miserable.
- **Re-import of updated asset** — new version, new asset ID; plan
  replacement in placed instances instead of assuming in-place update.
- **Console/mobile performance** — budgets tighten; test on the
  weakest target device you support.

## Handoffs

- To **roblox-ui-design**: rendered icons/previews with size and
  transparency specs.
- To **obsidian-game-vault**: asset cards, licence notes, reference
  boards, export settings that worked.
- To building/level work: modular piece dimensions and snapping
  increments (whole studs) so pieces align in Studio.
- To scripting: Model structure, PrimaryPart, pivot behaviour, and
  which parts are collidable/queryable.

## Install

Copy this folder into your skills directory:

```text
skills/blender-to-roblox-assets/SKILL.md
```

Install Blender and, if used, the blender-mcp addon/server per its
repository instructions. Keep asset folders in the project, not here.

## FAQ

**Why global_scale 0.01?**
It is the common recipe that makes 1 Blender unit arrive as 1 stud
through FBX. Verify on first import; if your versions differ, record
the setting that works in your vault and use it consistently.

**How tall is a Roblox character for scale reference?**
Roughly 5–6 studs for typical avatars. Keep a reference block in
every scene rather than trusting memory.

**20,000 triangles — is that a target?**
No. It is a ceiling to stay under per mesh; aim far lower, especially
for repeated assets. Confirm current limits in official docs.

**Studio import or Assets API?**
Studio Import 3D for one-offs and verification; Open Cloud Assets
API for batch/repeat uploads once the pipeline is proven.

**Can I use Poly Haven assets?**
Many are CC0, but confirm the specific asset's licence on its page
and file the note. Per-asset check, every time.

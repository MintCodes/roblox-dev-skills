---
name: roblox-ui-design
description: Use when designing, importing, or fixing Roblox UI — HUDs, shops, menus, inventories, buttons — from reference images or Figma, with Scale-based responsive layout for phone, tablet, desktop, and console. Triggers on "Roblox UI", "Figma to Roblox", "HUD", "shop UI", "menu design", "UIStroke", "AnchorPoint", or "mobile UI looks broken".
license: MIT
---

# Roblox UI Design

Build Roblox interfaces that survive every screen size, read at a glance
in motion, and can be re-skinned without rebuilding the hierarchy.
Reference first, system second, pixels last.

## When to use

- Starting a HUD, shop, menu, inventory, quest tracker, or settings screen.
- Converting a Figma frame or reference image into Studio GuiObjects.
- Fixing UI that overlaps, stretches, or becomes unreadable on mobile.
- Choosing between native GuiObjects and uploaded image art.
- Reviewing an existing ScreenGui against a rubric before launch.
- Setting a palette, type scale, and component set for a whole game.

## Do NOT use

- For 3D world building, terrain, or lighting — use a building workflow.
- For Luau gameplay logic beyond wiring buttons to existing remotes.
- For copying another game's UI art, icons, or layout verbatim.
  Reference images are for structure and mood, never for tracing assets.
- For web or mobile-app UI outside Roblox; constraints differ.
- To invent tool capabilities. If a plugin is unverified, say so.

## Inputs — collect before designing

Ask for, or state your assumptions about, each of these:

1. **Reference images** — 3 to 8 screenshots: one for layout, one for
   colour, one for type, one for buttons/cards, one "not this" example.
2. **Screen list** — every screen in scope, ranked by how often seen.
3. **Target devices** — phone-first or desktop-first? Console too?
4. **Game genre and camera** — first person, third person, simulator,
   tycoon, obby; camera decides how much screen the world needs.
5. **Existing brand** — logo, palette, font choices already locked.
6. **Content volume** — worst case: longest username, biggest currency
   number, most inventory items, longest item name.
7. **Figma file** — if present, frame size and whether components exist.
8. **Art budget** — can custom icons/backgrounds be drawn and uploaded,
   or must everything be native shapes and text?

If references are missing, proceed with a stated direction and mark
every colour and spacing value as a placeholder to be replaced.

## Core principles

### 1. Scale, not Offset

- Size and Position use Scale (0–1 of parent) for anything structural.
- Offset (pixels) is only for deliberate fixed details: a 2px divider,
  a minimum padding, an icon that must never shrink below tap size.
- A layout built in Offset looks perfect on your monitor and breaks
  everywhere else. This is the single most common Roblox UI failure.
- Test rule: resize the Studio viewport to phone width. If anything
  moves off-screen or overlaps, Offset crept in somewhere.

### 2. AnchorPoint 0.5 as the default mental model

- Set AnchorPoint to (0.5, 0.5) for centred elements, then Position
  Scale is the element's centre — easy to reason about and to tween.
- Use (0, 0) top-left for top-left HUD clusters, (1, 0) for top-right,
  (0.5, 1) for bottom-centre bars. Match anchor to the corner the
  element belongs to, so it stays glued to that corner on resize.
- Never mix anchors inside one layout group without a reason you can
  say out loud; mixed anchors cause mystery drift.

### 3. One system, many screens

- Define palette, type scale, corner radius, stroke weight, and
  spacing steps once. Every screen draws from the same tokens.
- A shop card, an inventory slot, and a quest row should look like
  siblings. Players learn the visual language once.

## Workflow

### Step 1 — Reference image pass

1. Lay references side by side. Annotate, in writing:
   - Layout skeleton: where is the eye led first, second, third?
   - Density: how much empty space? Where is breathing room kept?
   - Shape language: sharp, rounded, chunky, thin, outlined, flat?
   - Colour roles: background, surface, accent, danger, success, text.
   - Type: display font character, body font, weight contrast.
2. Write a one-paragraph direction: "Chunky rounded cards, dark navy
   surfaces, one lime accent reserved for buy/confirm, heavy display
   type for numbers, quiet body text."
3. List what you are deliberately NOT taking from the references.
4. Save references and the direction note together (see the
   obsidian-game-vault skill for a reference-board workflow).

### Step 2 — Figma frame setup

1. Create the master frame at **1920×1080**. This is your desktop
   design canvas; Scale values in Studio map cleanly from it
   (element width ÷ 1920 = Size.X.Scale).
2. Add a second frame at a phone size (e.g. 844×390 landscape, and
   check portrait if your game supports it) as the **mobile check**.
   Duplicate the layout, do not redesign it — if it cannot survive
   duplication, the layout is too fragile.
3. Build components in Figma for button, card, slot, tab, and bar.
   Name them exactly as you will name GuiObjects in Studio.
4. Use auto-layout in Figma wherever Studio will use UIListLayout or
   UIGridLayout, so spacing behaviour matches after import.
5. Export a PNG of each frame for side-by-side comparison in Studio.

### Step 3 — Figma to Roblox transfer

Options, in order of reliability:

| Route | When it fits | Watch out for |
|---|---|---|
| Manual rebuild in Studio | Small screens, final polish | Slow; measure Scale from Figma |
| Import plugin | Large screens, many elements | Verify output hierarchy and Scale |
| Image export of whole screen | Almost never | Text unscalable, buttons dead |

- Import plugins exist for this job — names seen in the community
  include **FigBloxUI** and **RoImport**. Treat any plugin as a
  starting point: check its current availability, permissions, and
  output quality yourself before trusting it on a real project.
- Note: **"CursorForge" is not verified as a real tool.** Do not
  present it as real, do not write install steps for it, and do not
  promise a workflow around it. If a user mentions it, say it could
  not be verified and offer the routes above instead.
- After any import: rename objects, delete Figma artefacts, convert
  Offset sizes to Scale, and re-apply the token system. Imported UI
  is a draft, never the finished screen.

### Step 4 — Build the hierarchy in Studio

Recommended ScreenGui structure:

```text
ScreenGui (ResetOnSpawn as needed, DisplayOrder set deliberately)
  Root (Frame, full-screen, transparent, AnchorPoint 0.5/0.5)
    TopLeft / TopRight / BottomCentre clusters (Frames, Scale-sized)
    ModalLayer (shop, settings — one visible at a time)
    ToastLayer (pickups, errors — above modals)
```

- Set `ScreenInsets` to **DeviceSafeInsets** so UI respects notches
  and rounded corners on phones instead of hiding under them.
- Set `IgnoreGuiInset` only with a deliberate reason; the default
  topbar inset exists so your HUD does not fight Roblox's own UI.
- Keep one ScreenGui per concern (HUD, Shop, Menus) rather than one
  giant gui; toggling and DisplayOrder stay manageable.

### Step 5 — Apply the component recipes

**Buttons and cards**

- `UICorner` with **CornerRadius in Scale** (e.g. 0.12, 0) so radius
  grows with the element instead of staying a fixed pixel value.
- `UIStroke` for outlines; set `Thickness` modestly and prefer
  **ScaledSize**-style behaviour where available so strokes do not
  look hair-thin on desktop or chunky on phone. Check the current
  Studio property names — they evolve.
- Add a subtle darker bottom edge or inner shadow frame for depth;
  flat single-colour buttons read as disabled to many players.

**Text**

- `TextScaled = true` plus a **`UITextSizeConstraint`** with Min and
  Max text size. TextScaled alone makes long words tiny and short
  words enormous; the constraint keeps both inside your type scale.
- Set `TextWrapped` deliberately per label; truncation hides prices.
- RichText only where needed (coloured numbers inside a sentence).
- Font: pick one display family and one body family from Roblox's
  font list; more than two families reads as unfinished.

**Lists and grids**

- `UIListLayout` for vertical/horizontal stacks: set Padding in
  Scale, SortOrder by LayoutOrder, and HorizontalAlignment once.
- `UIGridLayout` for inventories/shops: CellSize in Scale,
  CellPadding in Scale, FillDirectionMaxCells for fixed columns.
- ScrollingFrame + UIListLayout: set CanvasSize from the layout's
  AbsoluteContentSize (AutomaticCanvasSize where suitable).
- **`UIAspectRatioConstraint`** on icons, slots, and cards so they
  stay square (or 4:3, 16:9) on every aspect ratio. Without it,
  Scale sizing stretches art on ultrawide and squashes it on phone.

**Images**

- ImageLabel/ImageButton with ScaleType Fit for icons, Crop for
  backgrounds, Slice for 9-slice panels (see decision table below).
- Upload at 2× the largest display size you expect, then let it
  scale down; upscaling uploaded art looks soft immediately.

### Step 6 — Thumb zones and touch targets

- Primary actions (jump-adjacent abilities, interact, buy) belong in
  the **bottom corners** where thumbs rest on a phone held landscape.
- Keep the centre of the screen for the world; HUD lives at edges.
- Minimum comfortable tap target: roughly 44px at phone scale.
  Smaller targets get mis-tapped and blamed on "bad controls".
- Keep destructive actions (sell, delete, leave) away from confirm
  actions and away from thumb-rest corners.
- Leave the top-left for Roblox's own menu/chat area; do not stack
  your most important button under the platform UI.

### Step 7 — Device emulator pass

1. Studio → Test → Device emulator. Cycle: small phone, large phone,
   tablet, desktop 1080p, and a wide/ultrawide size.
2. On each: open every screen, scroll every list to the end, trigger
   every toast, enter the longest plausible text.
3. Check portrait if supported; many players rotate by accident.
4. Screenshot each device size next to the Figma frame. Differences
   you can see are bugs you can fix; differences you imagine are not.
5. Fix in Scale/token terms, never by nudging Offset for one device.

## Decision tables

### Native shapes vs image art

| Need | Native GuiObjects | Uploaded image art |
|---|---|---|
| Buttons, panels, bars | Yes — crisp, recolourable | Only for textured/painted style |
| Icons | Simple glyphs only | Yes — drawn icons read better |
| Backgrounds | Flat/gradient (UIGradient) | Painted scenes, patterns |
| Frames with ornament | No | Yes, with 9-slice |
| Fast iteration | Yes — edit in Studio | No — re-export, re-upload |
| Localisation of text | TextLabels, easy | Never bake text into images |

Rule of thumb: structure native, decoration as art, text always native.

### 9-slice (SliceCenter) panels

- Use when a panel has corners/borders that must not stretch:
  wooden sign, metal plate, ornate frame.
- Set ScaleType to Slice and SliceCenter to the inset rectangle
  (in pixels of the source image) that protects the corners.
- The centre region stretches; test at very small and very large
  sizes — if the border warps, the slice insets are wrong.
- Do not 9-slice photographs or gradients; seams will show.

### Layout container choice

| Content | Container |
|---|---|
| Fixed cluster (currency, level) | Frame + UIListLayout horizontal |
| Shop/inventory items | ScrollingFrame + UIGridLayout |
| Quest/objective rows | ScrollingFrame + UIListLayout vertical |
| Tabs | Frame + UIListLayout, equal Scale widths |
| Modal dialog | Centred Frame, AnchorPoint 0.5/0.5, aspect locked |

## Palette and type system

Define tokens before screens. Example shape (replace values):

```text
--surface:      dark navy      (panels)
--surface-2:    lighter navy   (cards on panels)
--accent:       lime           (buy / confirm / progress ONLY)
--danger:       red            (sell / delete / error ONLY)
--text:         near-white     (primary)
--text-muted:   grey-blue      (secondary, never for prices)
Display type:   heavy weight, numbers and headings
Body type:      regular weight, descriptions and buttons
Radius:         0.12 Scale on cards, full-round on pills
Spacing steps:  0.01 / 0.02 / 0.04 Scale of screen width
```

- One accent colour, reserved. If everything is accented, nothing is.
- Check text contrast on the actual surface colour, in bright and
  dark game scenes — HUD text sits over the world, not over Figma grey.
- Colour-blind check: never encode buy vs sell, or friend vs enemy,
  by colour alone; add icon, position, or label differences.

## Screen patterns

### HUD

- Corners only; centre stays clear. Currency top-right, health/energy
  bottom-left or bottom-centre bar, quest tracker under top-right.
- Bars: background frame, fill frame with Scale X = fraction, number
  label on top. Tween fill Scale, never Offset.
- Ability buttons bottom-right in thumb zone, cooldown shown as a
  dark overlay whose Scale Y shrinks, plus seconds text.

### Shop

- Grid of cards; each card: icon (aspect-locked), name (2 lines max),
  price row with currency icon, buy button full card width.
- Owned / equipped / locked states visually distinct without reading.
- Confirm step for expensive or irreversible purchases; show balance
  before and after in the confirm dialog.
- Tabs across the top; selected tab uses accent, others muted.

### Menu / settings

- One column, generous row height, labels left, controls right.
- Sliders and toggles sized for thumbs, not mouse precision.
- Back/close button in a consistent corner on every modal.

## 100-point rubric

Score each screen; below 70 means rework, not polish.

| Area | Points | Full marks look like |
|---|---:|---|
| Responsive layout | 20 | Scale-based, survives phone→ultrawide |
| Readability | 15 | Type scale held, contrast over world OK |
| Touch usability | 15 | Thumb zones, ≥44px targets, no traps |
| Visual system | 15 | Tokens used, accent reserved, siblings match |
| Hierarchy | 10 | Eye lands on primary action first |
| States | 10 | Hover/press/disabled/owned/locked all shown |
| Edge content | 10 | Long names, big numbers, empty lists handled |
| Performance & hygiene | 5 | Named objects, no dead frames, sane DisplayOrder |
| **Total** | **100** | |

## Templates

### Short template — screen spec (one per screen)

```markdown
# Screen: <name>
Purpose: <one sentence>
References: <links/files>
Layout: <clusters and anchors>
Components: <button/card/list used>
States: <empty, loading, error, owned...>
Worst-case content: <longest text, biggest number>
Devices checked: phone / tablet / desktop / console
```

### Full template — UI system sheet

```markdown
# UI System — <game>
## Direction paragraph
<from reference pass>
## Tokens
Palette / type / radius / stroke / spacing (values + roles)
## Components
Button (primary, secondary, danger, disabled) — sizes, states
Card / Slot / Tab / Bar / Toast — anatomy of each
## Screens
Per screen: spec (short template) + Figma frame link + screenshot
## Rules
Scale not Offset; anchor conventions; accent reserved for <x>;
text never baked into images; min tap target.
## Device pass log
Date, device sizes checked, issues found, fixes applied.
```

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: simulator shop

A fictional pet-simulator shop: dark navy panel, UIGridLayout 4 columns
desktop / 3 phone via CellSize Scale, cards with aspect-locked pet
icon, name label TextScaled with Min 12 Max 22, price row, lime buy
button. Owned state swaps button to muted "Owned" with a check icon.
Rubric self-score 84; lost points on empty-state (no pets) missing.

### Example B — synthetic: obby HUD fix

A fictional obby HUD built in Offset for 1920×1080 broke on phone:
timer off-screen, skip button under the notch. Fix: clusters anchored
to corners, ScreenInsets DeviceSafeInsets, sizes converted to Scale,
skip button moved into bottom-right thumb zone at 56px. Same look on
desktop, usable on phone. No art changed — layout only.

## Failure modes

- **Offset everywhere** — perfect on your screen, broken elsewhere.
- **TextScaled with no constraint** — one long name shrinks a whole
  row; one short word becomes a billboard.
- **Accent inflation** — five bright colours, no primary action.
- **Baked text in images** — untranslatable, blurry, uneditable.
- **Centre-screen HUD** — blocks gameplay, especially first person.
- **Import-and-ship** — plugin output with Offset, junk names, and
  Figma's spacing baked in; breaks on first phone test.
- **Designing only at 1920×1080** — mobile check skipped, launch-day
  reviews mention unreadable UI.
- **Tiny tap targets** — desktop mouse thinking on a touch platform.
- **Invented tooling** — presenting unverified plugins (for example
  "CursorForge", not verified as real) as part of the pipeline.

## Prompt snippets

```text
"Here are 5 reference screenshots and our palette. Write the direction
paragraph, token list, and component list before any layout."
```

```text
"Convert this Figma frame (1920x1080) to a Studio hierarchy spec:
every element with AnchorPoint, Position Scale, Size Scale, and which
layout object controls it. Flag anything that should stay Offset."
```

```text
"Audit this ScreenGui description against the 100-point rubric.
Score each area, cite the exact element causing each deduction."
```

```text
"Mobile check: list everything on this screen that fails at
844x390 landscape or under a notch, and the Scale-based fix."
```

## Metrics to track

- Rubric score per screen, before and after each device pass.
- Count of Offset-sized structural elements (target: near zero).
- Screens checked on phone emulator before publish (target: all).
- Player complaints mentioning UI readability or mis-taps, per update.
- Time to re-skin: if a palette change takes hours, tokens leaked.

No industry statistics are claimed here; measure your own game.

## Tools

- Roblox Studio (UI editor, device emulator, properties panel).
- Figma (frames, components, auto-layout) or any design tool that
  exports measurements and PNGs.
- Import plugins such as FigBloxUI / RoImport — verify current
  availability and permissions before use; output always needs cleanup.
- Image editor for icons and 9-slice panels (export PNG, 2× size).
- "CursorForge": **not verified as a real tool** — do not rely on it.

## Guardrails

- Never copy another game's art, icons, or exact layout.
- Never bake essential text into images.
- Never ship a screen unchecked on a phone-sized viewport.
- Never present unverified tools, plugins, or statistics as fact.
- Keep platform UI areas clear; do not mimic Roblox system prompts
  (purchase dialogs, warnings) in a way that could deceive players.
- Prices and currency amounts must match server truth; UI displays,
  server decides.

## Checklist

- [ ] References annotated; direction paragraph written
- [ ] Figma master 1920×1080 + mobile check frame done
- [ ] Tokens defined (palette, type, radius, stroke, spacing)
- [ ] Structure in Scale; Offset only for deliberate fixed details
- [ ] Anchors match corners; centred elements AnchorPoint 0.5/0.5
- [ ] UICorner Scale radius; UIStroke weight checked at both sizes
- [ ] TextScaled + UITextSizeConstraint on every scaled label
- [ ] UIList/UIGridLayout for stacks and grids; aspect constraints on art
- [ ] ScreenInsets DeviceSafeInsets; notch and topbar respected
- [ ] Thumb zones and ≥44px targets on touch screens
- [ ] Native vs image decision made per element; 9-slice tested
- [ ] All states shown: empty, loading, error, owned, locked, disabled
- [ ] Device emulator pass: phone, tablet, desktop, wide
- [ ] Rubric scored; deductions fixed or explicitly accepted

## Ask first

- Before changing an established palette/type system mid-project.
- Before choosing image-art-heavy direction (upload and iteration cost).
- Before removing a screen or merging two flows players already know.
- Before using any plugin that requests broad account permissions.
- If references point at a specific existing game: confirm inspiration
  boundaries before designing anything close to it.

## Edge cases

- **Ultrawide / console safe areas** — aspect-lock modals, cap modal
  width with a constraint so dialogs do not stretch across a TV.
- **Portrait phones** — decide support explicitly; test rotation.
- **Huge currency numbers** — abbreviate (1.2M) with full value on
  hover/tap where it matters; never let numbers shrink text to fit.
- **Long localised strings** — some languages run far longer than
  English; leave wrap room and test with placeholder long text.
- **Empty states** — empty inventory/shop needs art, text, and a
  next action, not a blank grid.
- **Rapid state changes** — toasts queue or replace; never stack
  unbounded over the centre of the screen.

## Handoffs

- To **obsidian-game-vault**: file references, direction note, rubric
  scores, and device-pass screenshots on the reference board.
- To **blender-to-roblox-assets**: icon renders or 3D previews needed
  as UI art, with size and transparency requirements.
- To gameplay/Luau work: button names, remote names, and state list
  per screen, so wiring matches the spec exactly.
- To monetization work: shop layout slots for gamepasses/products,
  with price-display rules agreed before art is final.

## Install

Copy this folder into your skills directory:

```text
skills/roblox-ui-design/SKILL.md
```

Keep reference images and the UI system sheet in your project vault,
not inside the skill. Update token values per game; keep the workflow.

## FAQ

**Scale or Offset for padding?**
Scale for structural padding so spacing breathes with screen size;
small fixed Offset padding is fine inside a component.

**Why AnchorPoint 0.5 everywhere in examples?**
Centred anchors make Position mean "centre", which matches how
designers think and how tweens behave. Corner clusters use corner
anchors — the rule is anchor matches belonging, not 0.5 always.

**Can I design only in Studio and skip Figma?**
Yes for small screens. Figma pays off when iterating layout, sharing
with others, or building many screens from shared components.

**My imported UI looks right but breaks on phone. Why?**
Imports often carry Offset sizes. Convert structure to Scale, add
layout objects and aspect constraints, then run the device pass.

**Is "CursorForge" part of this pipeline?**
No. It is not verified as a real tool and is not presented as one.
Use Studio, Figma, and verified import plugins such as FigBloxUI or
RoImport after checking them yourself.

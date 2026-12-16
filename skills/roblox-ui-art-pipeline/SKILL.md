---
name: roblox-ui-art-pipeline
description: "Use when turning UI art into Roblox: 9-slice panels and buttons, SliceCenter and SliceScale, image import and resolution budgets, icon sizing, atlases, Figma export to Studio, and fixing stretched or blurry UI images on phones."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox UI art pipeline

## When to use

- A hand-drawn panel stretches and the corners smear.
- Icons look blurry on a phone, or crisp on desktop and huge on mobile.
- A Figma mock needs to become a real Roblox screen.
- The UI uses twenty image files where three would do.
- Buttons need a hover, pressed and disabled state that does not distort.

## The one technique that matters: 9-slice

Roblox divides a 9-sliced image into nine sub-images:

| Region | Scaling |
|---|---|
| Four corners | none |
| Top and bottom edges | horizontal only |
| Left and right edges | vertical only |
| Centre | both |

That is how a 64x64 panel becomes a 10x400 button without smearing its corners.

Set it with three properties on an `ImageLabel` or `ImageButton`:

- `ScaleType = Enum.ScaleType.Slice`
- `SliceCenter = Rect.new(left, top, right, bottom)`, the pixel border inset in
  the source image
- `SliceScale`, which enlarges the border proportionally when the element is
  large

Art rules for a 9-sliced asset:
- Draw the corners at a size you never want scaled, usually 16 to 48 px.
- Keep the edges uniform, so horizontal and vertical tiling both work.
- Leave a transparent margin; a border that touches the image edge clips.
- Export at one size and let the engine scale, do not ship three variants.

## Resolution budget

| Element | Source size | Why |
|---|---|---|
| Panel or frame | 128 to 256 px | Large on screen, 9-sliced so size is not needed |
| Button | 128 to 256 px | Same |
| Icon, small | 64 to 128 px | Displayed at 32 to 64 px, 2x for high DPI |
| Icon, large | 128 to 256 px | Card art, shop tiles |
| Full-screen background | 1024 to 1920 px | Only where it actually covers the screen |

Rules:
- A 2048 px texture on a 64 px icon wastes memory on every phone that loads it.
- Reuse one atlas for many icons when the UI shows a grid; fewer textures means
  fewer draw calls.
- Keep total UI texture memory small. UI is always loaded, unlike world assets.

## Import

1. Save as PNG with alpha. JPG has no transparency; do not use it for UI.
2. Upload through the Asset Manager, or Open Cloud for batches.
3. Copy the `rbxassetid://<id>` and put it in a config module, not scattered
   through scripts.
4. Wait for moderation approval before testing; an unapproved image renders
   blank.
5. Check the image in Studio at the actual display size, not zoomed in.

## From Figma

- Design at 1920x1080, the common desktop target, and check a 1280x720 frame
  for the phone pass.
- Mark which layers export as images and which stay native. Text, layout and
  simple shapes should stay native; gradients, textures and illustrated edges
  export.
- Export PNG at 1x and 2x, then downscale to the budgets above.
- Do not export a whole screen as one image. It cannot be localised, it cannot
  scale, and it cannot be read by a screen reader or a text-size setting.

## Code

```lua
-- client: build a 9-sliced button from a config entry
local ASSETS = {
	Panel = "rbxassetid://<your_panel>",
}

local function panel(parent: Instance, size: UDim2): ImageLabel
	local image = Instance.new("ImageLabel")
	image.Image = ASSETS.Panel
	image.ScaleType = Enum.ScaleType.Slice
	image.SliceCenter = Rect.new(24, 24, 104, 104) -- inset in the source pixels
	image.SliceScale = 1
	image.Size = size
	image.BackgroundTransparency = 1
	image.Parent = parent
	return image
end

local frame = panel(script.Parent, UDim2.fromScale(0.4, 0.3))
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
```

Replace the id and the `SliceCenter` values with your own image's insets. A
wrong inset is the usual cause of "the 9-slice looks broken".

## States without extra images

- Hover and press: tween `ImageColor3` or `ImageTransparency`, do not ship a
  second asset per state.
- Disabled: desaturate with `ImageColor3` and block `Activated`.
- Focus (console): `SelectionImageObject`, not a new texture.

## Failure modes

- `ScaleType` left at `Stretch` on a bordered panel, so corners smear.
- `SliceCenter` set in display pixels instead of source pixels.
- A 9-slice asset whose border is not uniform, so edges tile wrong.
- Text baked into the image, so it cannot be localised or resized.
- One 2048 atlas for six icons, wasting memory.
- UI images uploaded as JPG, with black boxes where transparency should be.
- Testing at 100 percent zoom only.

## Checklist

- [ ] Bordered elements use `SliceType.Slice` with a correct `SliceCenter`
- [ ] Source images sized to the budget, not to the designer's canvas
- [ ] No text baked into images that might be translated
- [ ] Asset ids live in one config module
- [ ] Moderation approved before testing
- [ ] Checked at phone size and at 100 percent zoom
- [ ] Atlas or reuse plan for icon-heavy screens

## Handoffs

- Layout and responsive rules: `roblox-ui-design`.
- Icon and font licences: `RESOURCES.md`.
- Translating UI: `roblox-localization`.
- Source image pipeline: `blender-to-roblox-assets` for 3D, this skill for 2D.

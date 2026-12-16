# UI Reference Guide — collect it, steal the structure, not the art

How to build a reference board that actually improves your Roblox UI,
and how to turn references into a palette, fonts, and components you
can build in Studio. Companion to the `roblox-ui-design` skill and the
vault's `03 UI References/UI Reference Board.md`.

> Golden rule: references are for **layout, hierarchy, spacing, and
> mood**. Never trace or copy another game's UI art, icons, logos, or
> exact layout. If a player could screenshot yours next to theirs and
> call it a copy, start over.

## 1. Collect references (30–45 minutes, before you design)

Collect **3–8 images per screen**, not 200 random screenshots:

| Slot | What to find | Why |
|---|---|---|
| Layout | A screen with the same job (shop, HUD, inventory) | Where things sit, reading order |
| Colour | Anything with the mood you want (game, poster, app) | Palette source |
| Type | Big chunky numbers / clean labels | Font + size hierarchy |
| Buttons & cards | Buttons that look tappable and juicy | Corner radius, stroke, shadow |
| "Not this" | One screen you hate | Stops you drifting into it |
| Phone shot | The same kind of screen on a phone | Thumb reach, safe areas |

Where to look (see `../RESOURCES.md` → UI for verified links):
Mobbin and Interface In Game for real game/app screens, Dribbble-style
galleries for mood, Figma Community files for component structure, and
— best of all — screenshots from Roblox games you actually play.
Play the game, screenshot the moment the shop opens, note what your
thumb did. That beats any gallery.

### How to save them
- In the vault: `vault/03 UI References/attachments/` plus one note
  per screen (see `04 Assets/Reference Images Log.md` in the vault).
- Name files so future-you knows the job:
  `shop-layout-ref-01.png`, `hud-colour-ref-02.png` — not `IMG_4831`.
- For every image write **one sentence**: "Steal: price under the item
  icon, big green buy button bottom-right. Ignore: their art style."
  An image without that sentence is decoration, not reference.

### Legal / safety notes
- Screenshots for private study are fine; shipping copied art is not.
- Don't upload another game's icons, fonts, or textures to your game.
- Check licences before using any downloaded icon pack or font
  (record it in the vault `Asset Tracker`).

## 2. Read a reference like a designer (the 5 questions)

For each reference, answer in the note:

1. **One job:** what is the single thing this screen wants me to do?
2. **First thing seen:** biggest / brightest / most contrasted element.
   That's the primary action — is yours that obvious?
3. **Reading order:** eye goes title → content → button? Or zigzag?
4. **Spacing rhythm:** are gaps consistent (e.g. everything 8/16/24)?
   Random gaps are why amateur UI feels "off".
5. **Phone test:** could a thumb hit every button one-handed?
   Is anything hiding under the topbar, notch, or chat?

## 3. Turn references into a palette

Pick colours from your colour reference with an eyedropper
(Figma has one built in; Coolors can generate/check palettes), then
reduce to a **system**, not a rainbow:

| Role | Example | Used for |
|---|---|---|
| Background | `#141821` | Panels, dim overlays |
| Surface | `#1F2733` | Cards, buttons at rest |
| Primary | `#FFC93C` | THE main action, currency |
| Accent | `#4CC9F0` | Links, secondary highlights |
| Success | `#51CF66` | Buy/claim/complete |
| Danger | `#FF6B6B` | Delete, damage, errors |
| Text | `#FFFFFF` | Headings, numbers |
| Text muted | `#9AA7B8` | Labels, descriptions |

Rules that save you:
- **One primary colour.** If everything is bright, nothing is.
- **Contrast:** body text needs roughly 4.5:1 against its background.
  White on yellow fails; black/dark text on yellow passes.
- **Never colour-only meaning.** "Red = bad, green = good" also needs
  an icon or word — colour-blind players exist.
- In Studio, store the palette once (a shared module returning
  `Color3.fromHex(...)` values, or attributes on a theme folder) so
  re-skinning is one edit, not 400 property changes.

```lua
-- Shared/Theme.luau
return {
	Background = Color3.fromHex("#141821"),
	Surface = Color3.fromHex("#1F2733"),
	Primary = Color3.fromHex("#FFC93C"),
	Text = Color3.fromHex("#FFFFFF"),
	TextMuted = Color3.fromHex("#9AA7B8"),
}
```

## 4. Fonts in Roblox

- Roblox ships built-in fonts via `FontFace` / the `Font` property
  (e.g. Gotham-style families, `BuilderSans`, `Montserrat`,
  `FredokaOne`-style display faces — check the current list in
  Studio's font picker, it changes over time).
- You can also upload **custom fonts** as assets and reference them
  with `FontFace` using the asset ID — only upload fonts whose licence
  allows embedding/redistribution, and record the licence.
- Pick **two fonts max**: one display font for titles/numbers, one
  clean sans for body/labels. More fonts = visual noise.
- Numbers matter: currency and timers should not jitter as digits
  change. Test `111` vs `888` widths in your chosen font.
- Sizing: prefer `TextScaled = true` with a `UITextSizeConstraint`
  (min/max) over fixed `TextSize`, so text survives phone screens.
  Set a sensible minimum — tiny text on a phone is unreadable text.

## 5. From reference to Studio (the build order)

1. **Greybox first:** plain grey `Frame`s, Scale-only sizing
   (Offset 0 for structure), `AnchorPoint` set deliberately
   (0.5, 0.5 for centred panels). No colours, no art yet.
2. **Check the phone pass early:** Studio device emulator, smallest
   phone you support. Fix overlap/clipping now, not after art.
3. **Apply the system:** palette colours, `UICorner` (Scale-based
   radius), `UIStroke` (consider `ApplyStrokeMode` and scaled
   thickness), consistent `UIPadding` / `UIListLayout` spacing.
4. **Respect safe areas:** keep interactive UI clear of the topbar
   and device insets (`ScreenGui` safe-inset behaviour — test with
   the emulator's notch devices).
5. **States:** every button needs default / hover (desktop) /
   pressed / disabled looks. A button that doesn't react feels broken.
6. **Worst-case content:** longest username, `1,234,567` coins,
   longest item name, empty inventory. Design for those, not "Player1".
7. **Detailed art as images, layout as native UI:** fancy panels can
   be uploaded images (consider 9-slice via `ImageLabel.SliceCenter`),
   but text and buttons stay native so they scale and localise.

Touch targets: aim for buttons at least ~44×44 px equivalent on a
phone. If a button is hard to tap in the emulator, it's hard in life.

## 6. Feeding references to an AI agent

Agents design better with references than with adjectives:
- Attach 2–3 reference images and say what to take from each
  ("layout from A, palette from B, ignore C's art").
- Give the palette hex values and font names explicitly.
- State constraints: "Scale only, Offset 0, phone-first, thumb-reach
  primary button, safe insets respected."
- Ask for a screenshot/self-check at phone size before calling it done.

## 7. Reference board checklist

- [ ] 3–8 references per screen, each with a one-sentence "steal this"
- [ ] One "not this" example
- [ ] Palette reduced to roles (bg/surface/primary/accent/text…)
- [ ] Contrast checked; meaning never colour-only
- [ ] Two fonts max, licences recorded
- [ ] Greybox built Scale-only; phone pass done before art
- [ ] Button states + worst-case content tested
- [ ] Nothing copied: structure and mood only

---
name: roblox-localization
description: "Use when a Roblox experience needs more than one language: LocalizationTable setup, automatic text capture, GetTranslatorForPlayerAsync, FormatByKey, translating UI, images and audio, right-to-left layouts, and testing a locale you cannot read."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox localization

## When to use

- The game is English-only and players are not.
- A translated string exists but the UI still shows English.
- Text overflows in German, or the layout breaks in Arabic.
- Images or audio differ per locale.
- You need to test a language you do not speak.

## Core rules

1. **Every player-facing string goes through a key.** A literal in a `TextLabel`
   is a string you cannot translate later without hunting it down.
2. **The translator is asynchronous.** `GetTranslatorForPlayerAsync` can fail.
   Wrap it in `pcall` and have a fallback, or your UI hangs on a spinner.
3. **Never machine-translate at display time.** Translations are data you
   review, not a live API call per frame.
4. **Layout must survive length and direction.** German is longer than
   English; Arabic is right to left.
5. **Do not translate player names, item ids or developer jargon.** Keep an
   exclusion list.
6. **Translate numbers and dates with the player's locale**, not with string
   concatenation.

## How the pieces fit

| Object | Job |
|---|---|
| `LocalizationTable` | Rows of `Key`, `Source`, and one column per locale |
| `LocalizationService` | Owns tables, hands out a `Translator` |
| `Translator` | Looks up a key or a source string for one locale |
| Auto text capture | Fills a table from strings found in the place |

Create the table: Studio, **Localization** tab, **Manage Localization Tables**,
add a table, then **Capture Text** to pull existing strings out of the place.
Captured strings get a key you can call from code.

## Workflow

1. Decide the launch locales. Two or three real ones beat twenty machine ones.
2. Turn on text capture and run it over the place. Review the rows it produced;
   capture picks up junk such as numbers and debug text.
3. Replace literal strings in scripts with keys. `TextLabel.Text` set in a
   script becomes a lookup.
4. Export the table as CSV, hand it to a translator, import it back.
5. Translate images and audio by adding asset-id rows keyed the same way.
6. Test each locale in Studio by setting the locale, then on a real device
   where the font may differ.
7. Fix layout: longer strings, right-to-left, wrapping.

## Code

```lua
-- client: resolve once per player, then reuse the translator
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")

local player = Players.LocalPlayer

local ok, translator = pcall(function()
	return LocalizationService:GetTranslatorForPlayerAsync(player)
end)

if not ok or not translator then
	warn("Localization unavailable, falling back to source strings")
	translator = nil
end

local function t(key: string, fallback: string?): string
	if not translator then
		return fallback or key
	end
	local success, value = pcall(function()
		return translator:FormatByKey(key)
	end)
	if success and value ~= "" then
		return value
	end
	return fallback or key
end

local label = script.Parent.Title
label.Text = t("UI_PlayButton", "Play")
```

Rules for this snippet:
- `GetTranslatorForPlayerAsync` runs on the client, because it needs the
  player's locale.
- One translator per player, resolved once at join, not per label.
- `t()` always has a fallback. A missing key should show readable English,
  not `Key_PlayButton`.

Locale testing without a player:

```lua
local LocalizationService = game:GetService("LocalizationService")
local ok, translator = pcall(function()
	return LocalizationService:GetTranslatorForLocaleAsync("de")
end)
```

Use that in a test harness to render every screen in a locale you do not speak.

## Translating more than text

- **Images**: add an entry where `Source` is the English asset id and the
  locale column holds the localized asset id. Look it up with
  `translator:FormatByKey("Key_JewelsImage")` and prepend
  `rbxassetid://`.
- **Audio**: same pattern. A localized voice line is another asset id.
- **Fonts**: some locales need a different `FontFace`. If the glyphs do not
  exist, text renders as boxes.
- **Strings built in code**: build from a key plus parameters, not by
  concatenating translated fragments. Word order differs by language.

## Layout rules

| Problem | Fix |
|---|---|
| Text overflows the button | `TextScaled` with `UITextSizeConstraint`, and a minimum readable size |
| Label truncates in German | Wider container, or shorter source string |
| Arabic layout is mirrored | Mirror the container with `LayoutOrder` and anchor changes, not by flipping text inside out |
| Numbers look wrong | Format with the locale, do not hardcode separators |
| Text is cut on console | Test at 720p, the smallest common TV resolution |

Add a `UIScale` or a length check in your test pass: if a translated string is
more than 1.4 times the English length, the layout needs attention.

## Decision table

| Situation | Do |
|---|---|
| One language, no plans | Skip localization, but keep strings in one module so it is possible later |
| Launching in 3 locales | Manual capture plus human translation for UI, machine for long descriptions |
| User-generated content | Leave it alone, or use the platform's translation tooling, never your own |
| Paid random items | Odds text is policy-sensitive, translate it carefully and keep the English fallback |
| Right-to-left locale | Mirror layout, test every screen, check icon direction |

## Failure modes

- Translator fetched per label, once per frame. Costs a remote call each time.
- `pcall` missing: one network blip and the UI never populates.
- Keys renamed in the table but not in code. Silent fallback to English.
- Auto-capture translated debug strings and internal names.
- Concatenating `"You have " .. count .. " coins"`. Word order breaks.
- Forgetting the image and audio rows, so a "translated" game still shows
  English art.

## Checklist

- [ ] Every visible string has a key
- [ ] Translator resolved once, in `pcall`, with a fallback
- [ ] CSV round trip tested
- [ ] Longest locale checked at phone size
- [ ] RTL locale checked, if supported
- [ ] Images and audio rows exist
- [ ] Odds and policy text reviewed by a human
- [ ] Untranslated keys logged, not silently shown

## Handoffs

- UI layout under longer strings: `roblox-ui-design`.
- Text inside a paid offer: `monetization-gamepasses`.
- Verifying locale APIs: `roblox-docs-retrieval`.

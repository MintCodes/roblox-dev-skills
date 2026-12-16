---
name: roblox-moderation-and-safety
description: "Use when a Roblox game has player text, chat, user content or a young audience: text filtering with TextService, TextChatService basics, age and content ratings, report and mute flows, safe defaults, and what you must never build yourself."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox moderation and safety

## When to use

- Players can type anything: names, signs, chat, custom text.
- The audience skews young and you need safe defaults.
- You are adding a report button, a mute, or a block.
- A custom chat or naming system is being designed.
- You need to answer the age and content questionnaire honestly.

## The rule that overrides everything

Roblox already filters chat and provides platform reporting. Your job is not to
build a better filter. Your job is to:

1. Never display unfiltered player text.
2. Give players a way to report and mute inside your game.
3. Design features so abuse has limited surface.
4. Answer the age questionnaire honestly so the wrong audience is not shown
   your game.

## Filtering text you display

If a player can type it and another player can see it, it goes through
`TextService:FilterStringAsync` first. That includes names on signs, custom
titles, guild names, shop names, pet names and anything rendered on a SurfaceGui.

```lua
-- server: filter before broadcasting or storing
local TextService = game:GetService("TextService")

local function filterForBroadcast(text: string, fromUserId: number): string?
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(text, fromUserId)
	end)
	if not ok or not result then
		return nil
	end
	local okText, filtered = pcall(function()
		return result:GetNonChatStringForBroadcastAsync()
	end)
	if not okText then
		return nil
	end
	return filtered
end
```

Rules:
- Filter on the server, before the text is replicated or saved.
- `GetNonChatStringForBroadcastAsync` is for text many players can see.
  `GetNonChatStringForUserAsync(userId)` is for text one specific player sees.
- If filtering fails, show a neutral fallback or nothing. Never show the raw
  string "just this once".
- Filtered text can change length. Your UI must handle a shorter or longer
  result without breaking layout.
- Do not cache the filtered result forever; re-filter when the source changes.

Chat itself: Roblox's `TextChatService` handles the default chat and its
filtering. If you build a custom chat UI, you are responsible for filtering
every message, and for the same age rules the default chat follows. The safest
choice for a first game is the default chat.

## Age and content ratings

The maturity questionnaire in the Creator Dashboard decides who can discover
the experience. Answer it for the worst thing the game actually contains, not
for the version you wish you had built.

- Violence, blood, scary content, gambling-like mechanics, alcohol references,
  and user-generated content all matter.
- A wrong rating does not just risk moderation, it shows the game to the wrong
  audience, which reads as a retention problem later.
- Paid random items have their own policy page. Read it before shipping a crate,
  egg or loot box, and gate with `PolicyService` at runtime.

```lua
-- server: ask the platform what this player is allowed to see
local PolicyService = game:GetService("PolicyService")

local function canSeePaidRandom(player: Player): boolean
	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if not ok or not info then
		return false -- fail closed
	end
	return not info.ArePaidRandomItemsRestricted
end
```

The returned dictionary has more fields than this. Read the PolicyService page
for the exact keys before relying on any of them, and fail closed when the call
fails.

## Report and mute

You cannot action a report yourself. You can:

- Give a clear report button that tells the player to use the platform report
  flow, and record what happened in your own analytics so you can see patterns.
- Provide a local mute that hides a player's chat and character from that
  client, immediately, without waiting for anyone.
- Make it easy to leave an interaction: a "block and leave" is kinder than a
  maze of menus.

Report UI rules:
- One tap from the offending message or player, not four menus deep.
- Say what happens next: "This sends a report to Roblox, not to us."
- Never promise a ban. You do not control that outcome.
- Log the report locally (who, what, when) for your own trend analysis, with no
  expectation of privacy you cannot keep.

## Designing abuse out

Most moderation work is design, not tooling:

| Risk | Design change |
|---|---|
| Offensive names | Curated name lists, or no naming at all |
| Free-text signs | Preset symbols, or filter and moderate |
| Voice or music spam | No custom audio uploads from players |
| Scam trades | Both-sides confirmation, no "trust" trades |
| Grooming risk | No private messaging inside the game; use platform chat |
| Bullying in a social hub | Mute, block, and a report button within reach |

If a feature needs a full-time moderator to be safe, it is the wrong feature for
a solo developer.

## What not to do

- Do not build a custom profanity list and think it is filtering.
- Do not store raw player text and filter it only for display later; filter
  before it lands anywhere.
- Do not add a Discord invite for children to a game with no moderation there.
- Do not collect personal information in a form.
- Do not promise privacy you cannot deliver with a client-side log.

## Failure modes

- Unfiltered text shown on a sign because "only friends see it".
- Filtering on the client, where it protects nobody.
- A report button that only sends a Discord webhook and never tells the player
  to use the platform report.
- Age questionnaire answered for a nicer version of the game.
- Paid random items gated in the UI but not at the server.
- Custom chat shipped without filtering.

## Checklist

- [ ] All player-authored text filtered server-side before display or save
- [ ] Failure path shows a fallback, never the raw string
- [ ] Layout survives a different filtered length
- [ ] Age questionnaire answered truthfully and reviewed after content updates
- [ ] Paid random items gated with `PolicyService`, failing closed
- [ ] Report flow explains that it goes to Roblox
- [ ] Mute available in one tap
- [ ] No private messaging built inside the game

## Handoffs

- Chat UI decisions: `roblox-ui-design`.
- Paid random items and odds: `monetization-gamepasses`.
- Launch questionnaire: `publishing-launch-checklist`.
- Community spaces you run: `roblox-community-discord`.

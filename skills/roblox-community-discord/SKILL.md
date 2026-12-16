---
name: roblox-community-discord
description: "Use when building a Roblox game's Discord community: server structure, roles/permissions, AutoMod and moderation, verification without credential collection, announcement/bug-report flows, Discord webhooks from game servers via HttpService, and Roblox off-platform communication policy. Triggers: 'Discord server for my game', 'webhook announcements', 'Discord moderation', 'verify Roblox account Discord', 'community management', 'bug report channel'."
license: MIT
---

# Roblox Community & Discord (safe, moderated, policy-aware)

## Purpose

Run a Discord community that helps a Roblox game — announcements, bug
reports, feedback, events — without creating safety, privacy, or policy
problems. Discord is off-platform: younger players, different rules,
and real moderation load. Design for that from day one.

The core mental model, in one sentence: **Discord is a public square
you are responsible for moderating, connected to the game by one-way,
server-side webhooks and human processes — never by shared credentials
or in-game rewards for off-platform behaviour.**

## When to use

- Setting up a game's Discord: channels, roles, permissions, rules.
- Adding moderation: AutoMod, slowmode, raid protection, mod logging.
- Posting game events to Discord via webhooks (updates, milestones).
- Designing bug-report/feedback intake that developers can act on.
- Account linking/verification between Roblox and Discord identities.
- Handling scams impersonating the game/staff in Discord.
- Reviewing in-game prompts that mention Discord or other platforms.

## When NOT to use

- In-game chat moderation — Roblox text filtering and platform
  moderation govern that; never bypass or replicate it off-platform.
- Support actions on player accounts (item restoration, unbans) —
  decided from game logs by authorised staff, never granted in Discord
  DMs. See trading/inventory guardrails.
- Marketing growth hacking, member-buying, or engagement bait. Bought
  members are a moderation liability and violate platform policies.
- Private staff infrastructure beyond community ops (CI alerts, internal
  chat) — same webhook mechanics, different risk profile.
- Collecting player data (emails, ages, locations) through Discord forms.

## Inputs to gather first

Ask or inspect before building:

1. **Audience age profile**: is the game aimed at younger players?
   This drives whether off-platform direction is appropriate at all.
2. **Current Roblox policy**: off-platform communication rules in the
   Roblox Terms / Community Standards *as of today* — read them, do not
   rely on memory. Rules on directing users off-platform, social links,
   and age gates change.
3. **Discord ToS/community guidelines** constraints, including minimum
   age (13+) and server-owner responsibilities.
4. **Moderation capacity**: who mods, what hours/timezones, escalation
   path, and what happens when nobody is online (slowmode, lockdown).
5. **Purpose ranking**: announcements, support, feedback, events,
   creator content — channel structure follows purpose.
6. **Webhook needs**: which game events post to Discord, volume, and who
   owns/rotates webhook URLs (they are secrets).
7. **Verification need**: do roles actually require linked Roblox
   accounts, or is it vanity? Linking has privacy/security cost.
8. **Incident history**: raids, impersonation scams, NSFW spam attempts.

If inputs 1–2 are unknown, stop and check. Directing underage players
off-platform against current policy is the fastest way to harm players
and the game.

## Core rules (non-negotiable)

1. **Follow current Roblox off-platform policy.** Only direct players to
   Discord where and how current Roblox rules allow (including any age
   restrictions and approved social-link mechanisms). No in-game rewards
   for joining Discord, no codes only obtainable off-platform aimed at
   children, no "DM staff on Discord" support funnels for minors.
   Re-read the policy before launch and on major updates.
2. **Never collect credentials.** Verification never asks for a Roblox
   password, cookie, or 2FA code. Legitimate linking uses OAuth-style
   flows or in-game code entry (player types a code shown by a bot into
   the game, or joins a verification place) — and even then, collect
   the minimum: Roblox UserId ↔ Discord user id mapping.
3. **Webhook URLs are secrets.** They live in server-side config only,
   never in client scripts, ReplicatedStorage, public repos, or Discord
   messages. Anyone with the URL can post as your webhook. Rotate on
   leak or staff departure.
4. **Moderation before growth.** Rules channel, AutoMod, slowmode
   readiness, mod log, and a lockdown procedure exist before public
   invite links. An unmoderated server attached to a kids' game is a
   safety incident waiting for a timestamp.
5. **No personal data collection.** No real names, ages beyond what
   Discord/Roblox already gate, locations, photos, or school info.
   Bug reports ask for game facts (place, version, steps), not identity.
6. **Staff impersonation defence.** Official announcements only from
   named staff roles/webhooks; pinned warning that staff never DM for
   passwords/items/Robux; report-and-ban process for impersonators.
7. **Rate-limit webhooks.** Discord webhooks have rate limits (HTTP 429
   with retry guidance). Queue and batch game events; a popular game
   event must not become a webhook spam cannon or get the webhook
   banned.
8. **Accessibility and clarity.** Rules in plain language, channel topics
   that say what belongs where, announcement formatting readable on
   mobile, alt text/captions where practical.

## Workflow

### 1. Policy check (before structure)

Read current Roblox Community Standards/Terms sections on off-platform
communication and social links, and Discord's guidelines. Write down:
who may be directed to Discord, through which in-game surfaces, with
what wording. Store the check date; re-check quarterly or on policy
news. This note is part of the deliverable, not homework.

### 2. Server structure (minimal, purposeful)

```text
#welcome-and-rules   (read-only, pinned rules + safety warnings)
#announcements       (staff/webhook only)
#patch-notes         (staff only, version-tagged)
#general             (slowmode-ready)
#bug-reports         (forum or structured thread template)
#feedback-suggestions
#creations           (fan art/clips, media rules explicit)
#support-faq         (read-only; account issues -> official channels)
Staff category: #mod-log, #mod-chat, #webhook-alerts (private)
```

Fewer active channels beat twenty dead ones. Merge until each channel
has a daily reason to exist.

### 3. Roles and permissions

- Least privilege: default role cannot mention @everyone, post links/
  embeds if spam is a problem, or create threads everywhere.
- Staff roles separated: Moderator (timeout/kick, message manage),
  Admin (ban, channel manage), Owner only for server settings/bots.
- Bot roles scoped to their function; audit bot permissions before
  inviting — a fun bot with Administrator is a takeover waiting.
- Verification role (if linking exists) gates chat access, not perks
  that pressure minors to link accounts.

### 4. Moderation system

- Discord AutoMod: keyword lists (slurs, scam phrases, invite links),
  mention-spam limits, raid protection settings.
- Slowmode presets per channel; lockdown command/procedure documented.
- Mod log channel: every timeout/kick/ban with reason and moderator.
- Escalation ladder written down: warn → timeout → kick → ban, with
  instant-ban categories (NSFW, scams, personal-data posting, raids).
- Report path members can actually find; mods acknowledge reports.
- Coverage rota across timezones; if uncovered hours exist, slowmode
  defaults reflect that honestly.

### 5. Webhooks from the game (server-side)

Use cases: update published, event starting, milestone reached,
server-health alerts to staff channel. Implementation rules:

- `HttpService:PostAsync` from server scripts only; HttpService enabled
  deliberately, requests wrapped in pcall with timeout handling.
- Queue + batch: collect events, send at most a few messages per minute
  per webhook; respect 429 `retry_after` responses.
- Embeds with fixed templates; player-supplied strings (usernames) are
  data, escaped/limited, never raw markdown injection into announcements.
- No per-player spam: "X joined the game" does not scale and leaks
  play patterns. Aggregate milestones only.
- Staff-alert webhook separate from public announcement webhook.

### 6. Bug reports and feedback intake

Structured template: game version/place, platform/device class, steps
to reproduce, expected vs actual, screenshot/video rules (no personal
info in media). Forum channels with tags (bug/feedback/question) and
status tags (acknowledged/fixed/wontfix) close the loop publicly.
Triage cadence owned by a named person; stale reports get status, not
silence.

### 7. Verification/linking (only if needed)

If roles truly need it: reputable verification bot or custom OAuth flow;
player proves control of Roblox account without sharing credentials
(in-game code or OAuth). Store only the id mapping; provide unlink;
never display more profile data than the player consented to share.
Reconsider whether perks tied to linking pressure younger players
off-platform — if so, remove the perks.

### 8. Events and announcements

Announcement template: what, when (with timezone), where in-game, what
players need to do. Patch notes version-tagged and mirrored in-game
where policy allows, so Discord is never the only source of essential
game information. Event rules (giveaways etc.) checked against both
Roblox and Discord promotion policies before posting; no Robux/item
giveaways that facilitate off-platform trading.

## Decision tables

### Need → mechanism

| Need | Mechanism | Avoid |
|---|---|---|
| Update announcements | Staff posts + webhook mirror | @everyone for minor patches |
| Game milestone posts | Queued server webhook, aggregated | Per-join/per-kill spam |
| Bug reports | Forum channel + template + tags | DMs to developers |
| Account help | Official Roblox/support channels + FAQ | Discord DM "support" |
| Verified roles | OAuth/in-game-code linking bot | Password/cookie "verification" |
| Scam warnings | Pinned + announcement template | Naming-and-shaming threads |

### Incident → response

| Incident | First response |
|---|---|
| Raid / spam flood | Slowmode/lockdown, AutoMod tighten, purge, log |
| NSFW posted | Delete, ban, check rejoin alts, log |
| Staff impersonation | Warn in announcements, ban, report to Discord |
| Personal data posted | Delete immediately, timeout/ban, do not quote it |
| Webhook URL leaked | Delete/rotate webhook, audit posts, find leak source |
| Minor safety concern | Follow Discord + Roblox reporting paths; escalate, do not investigate solo in DMs |

### Channel permissions default

| Channel type | Members | Staff | Webhooks |
|---|---|---|---|
| Announcements | Read | Post | Post (announcement hook) |
| General | Post (slowmode-ready) | Moderate | No |
| Bug reports | Create thread, reply | Tag/triage | No |
| Mod log | No access | Read/write | Post (alert hook) |

## 100-point quality rubric

Score a community setup; below 80 = do not publicise the invite.

| Area | Points | Full marks look like |
|---|---|---|
| Policy compliance | 25 | Current Roblox off-platform rules checked, dated, followed |
| Moderation readiness | 20 | AutoMod, ladder, log, lockdown, coverage rota |
| Credential/data safety | 15 | No password collection, minimal linking data, no PII asks |
| Webhook hygiene | 15 | Server-only secrets, queued, 429-aware, rotatable |
| Structure clarity | 10 | Few purposeful channels, plain-language rules |
| Intake quality | 10 | Structured bug/feedback flow with status loop |
| Impersonation defence | 5 | Official-only announcements, pinned warnings, process |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- Server-only webhook post (skeleton)
local HttpService = game:GetService("HttpService")
local WEBHOOK_URL = require(game.ServerScriptService.Secrets).AnnounceHook

local function postAnnouncement(title, body)
	local payload = HttpService:JSONEncode({
		embeds = { { title = title, description = body } },
	})
	local ok, err = pcall(function()
		HttpService:PostAsync(WEBHOOK_URL, payload,
			Enum.HttpContentType.ApplicationJson)
	end)
	if not ok then warn("[Discord webhook]", err) end
end
```

## Full template (production-shaped)

```lua
-- ServerScriptService/DiscordAnnouncer.lua (ModuleScript, server only)
-- Queued, rate-limit aware webhook announcer. Webhook URL is a secret:
-- server config only, never replicated, never in a public repo.
local HttpService = game:GetService("HttpService")
local Secrets = require(game.ServerScriptService.Secrets)

local MAX_QUEUE = 50
local MIN_INTERVAL = 2 -- seconds between sends; batch above this rate

local queue = {}
local sending = false

local function sendOne(item)
	local payload = HttpService:JSONEncode({
		username = "Game Announcements",
		embeds = { {
			title = item.title,
			description = item.body,
			color = 0x2ECC71,
			footer = { text = "Version " .. item.version },
		} },
	})
	local ok, result = pcall(function()
		return HttpService:RequestAsync({
			Url = Secrets.AnnounceWebhook,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload,
		})
	end)
	if not ok then
		warn("[DiscordAnnouncer] request failed:", result)
		return false
	end
	if result.StatusCode == 429 then
		-- Respect Discord rate limits: back off, keep item queued.
		local retry = 5
		local decodedOk, decoded = pcall(function()
			return HttpService:JSONDecode(result.Body)
		end)
		if decodedOk and decoded.retry_after then
			retry = math.ceil(decoded.retry_after)
		end
		task.wait(retry)
		return false -- caller retries same item
	end
	if result.StatusCode >= 400 then
		warn("[DiscordAnnouncer] HTTP", result.StatusCode, result.Body)
		return true -- drop: retrying a 4xx will not fix it
	end
	return true
end

local function pump()
	if sending then return end
	sending = true
	while #queue > 0 do
		local item = queue[1]
		if sendOne(item) then
			table.remove(queue, 1)
		end
		task.wait(MIN_INTERVAL)
	end
	sending = false
end

local Announcer = {}

-- Only fixed templates with server-owned strings. Player-supplied text
-- must be length-capped and markdown-escaped by the caller, or omitted.
function Announcer.Announce(title, body, version)
	if #queue >= MAX_QUEUE then
		warn("[DiscordAnnouncer] queue full, dropping announcement")
		return false
	end
	table.insert(queue, { title = title, body = body, version = version })
	task.spawn(pump)
	return true
end

return Announcer
```

Notes: one announcer per webhook; staff alerts use a separate webhook
and queue. Test in a private staff channel first. If the game has many
servers, coordinate so 200 servers do not each announce the same event —
announce from a single designated source (update pipeline or one
reserved server), not from every game server.

## Synthetic examples (labelled)

### Synthetic example A — the leaked webhook

*Synthetic, invented for illustration; no real server or game.*
A webhook URL is pasted into a client LocalScript "for join messages".
It is extracted within hours; the announcements channel fills with scam
links posted as the game. Fix: server-only secret, rotate webhook,
delete scam posts, pinned warning, audit where the URL was exposed.

### Synthetic example B — reward for joining

*Synthetic, invented for illustration.*
An in-game popup offers a rare item for joining the Discord, aimed at a
young audience. This pressures minors off-platform and risks policy
violation. Fix: remove the incentive, use only policy-approved social
link surfaces, mirror essential info in-game.

## Failure modes

- **Directing minors off-platform against policy** → player harm,
  enforcement against the game. Check current rules first.
- **Credential "verification"** → account theft; ban the practice and
  any bot that does it.
- **Webhook URL in client/repo** → impersonation spam as your game.
- **Unmoderated growth** → raids/NSFW in a kids' community space.
- **Per-event webhook spam** → 429s, webhook ban, muted channel.
- **Support via DMs** → scams, inconsistent decisions, no audit trail.
- **Bot with Administrator** → one compromised bot owns the server.
- **Essential info only on Discord** → players who cannot/should not
  join are excluded; mirror in-game.
- **Giveaways facilitating off-platform trading** → policy problems on
  both platforms.
- **Collecting PII in forms/reports** → privacy risk with no benefit.

## Prompt snippets

- "Design a Discord structure for a Roblox game with audience {age
  profile}: channels, roles, AutoMod, moderation ladder. Flag anything
  that conflicts with off-platform policy I should verify."
- "Write a queued, 429-aware Discord webhook announcer in Luau,
  server-side only, with secret handling and multi-server dedup notes."
- "Audit this community plan for credential collection, PII asks,
  impersonation surface, and unmoderated hours."
- "Draft rules + pinned safety warnings in plain language for a young
  audience: scams, DMs, personal info, reporting."

## Metrics to watch

- Reports per week by category; median mod response time.
- AutoMod actions and false positives (tune keyword lists).
- Bug reports triaged vs stale; time to first status tag.
- Announcement reach vs in-game population (is Discord the only channel
  hearing news?).
- Webhook failures/429s; queue drops.
- Member growth vs moderation capacity — growth outpacing mods is a
  risk metric, not a success metric.

Do not invent community-size or engagement benchmarks; judge health by
report load, response time, and whether feedback loops close.

## Tools

- Discord server settings: AutoMod, verification level, raid protection,
  audit log.
- A moderation bot with scoped permissions and mod-log output.
- Verification/linking bot using OAuth or in-game codes (if needed).
- HttpService webhook announcer (server-only) with queue + backoff.
- Policy check note with date, stored with community docs.

## Guardrails

- Never direct players off-platform outside current Roblox policy.
- Never ask for passwords, cookies, or 2FA codes for any reason.
- Never put webhook URLs in client code, public repos, or messages.
- Never grant items/unbans/restorations through Discord DMs.
- Never run giveaways or trades that facilitate off-platform value
  transfer.
- Never publicise the invite before moderation is staffed and tested.

## Checklist

- [ ] Current Roblox off-platform policy read, dated note stored
- [ ] Rules + safety warnings pinned, plain language
- [ ] Roles least-privilege; bots scoped, no stray Administrator
- [ ] AutoMod, slowmode presets, lockdown procedure tested
- [ ] Mod log + escalation ladder + coverage rota in place
- [ ] Webhooks server-only secrets, queued, 429-aware, rotatable
- [ ] Bug/feedback intake structured with status tags + triage owner
- [ ] Verification (if any) credential-free, minimal data, unlinkable
- [ ] Essential game info mirrored in-game, not Discord-only
- [ ] Impersonation warning pinned; report path obvious

## Ask first

- Before publicising the invite or adding in-game Discord prompts.
- Before enabling account linking or perks tied to it.
- Before giveaways, contests, or creator programmes.
- Before adding a bot with broad permissions.
- Before changing who holds Admin/Owner roles.

## Edge cases

- **Viral growth overnight**: lockdown/slowmode first, recruit mods
  second, celebrate third.
- **Staff account compromised**: remove roles, rotate webhooks, audit
  log review, announcement from a known-good account.
- **Player shares personal data**: delete fast, do not quote, follow
  platform reporting paths for safety concerns.
- **Cross-platform drama imported**: moderate behaviour in your server;
  do not adjudicate off-server disputes beyond safety.
- **Game shutdown/sunset**: announce clearly, archive patch notes,
  decide server fate with the community rather than vanishing.

## Handoffs

- To **roblox-analytics-retention**: qualitative feedback explaining
  funnel/retention movements.
- To **publishing-launch-checklist**: announcement timing with releases.
- To **anti-exploit-security**: scam/impersonation patterns seen in
  Discord that indicate in-game exploit or phishing campaigns.
- To **roblox-trading-system**: scam-report intake; trade decisions
  still come from server trade logs only.

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/roblox-community-discord/SKILL.md`) or reference it from
your project instructions. Keep the dated policy-check note beside it
and refresh it when Roblox or Discord rules change.

## FAQ

**Can we reward players for joining Discord?** Treat as no until current
Roblox policy clearly allows your exact mechanic for your audience.
Incentivising off-platform movement, especially for younger players, is
the risky pattern.

**Verification bot asks for password — legit?** Never. Legitimate
linking uses OAuth or in-game codes. Remove the bot, warn members.

**Webhook or bot for announcements?** Webhook for simple one-way posts;
bot when you need commands, moderation, or linking. Scope bot
permissions tightly either way.

**How many mods do we need?** Enough that reports are answered and
uncovered hours are slowmoded. If growth outpaces coverage, slow
growth — an unmoderated server is worse than a small one.

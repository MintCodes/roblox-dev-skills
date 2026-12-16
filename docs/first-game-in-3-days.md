# Your first game in 3 days

Three days, three hours a day, one small published game. The 7-day version
of this had a lot of waiting in it. Most of that work is six focused blocks
and a publish button.

This is the fast path. It is not the lazy path: every block has an exit test,
and you do not move on until it passes. Skipping the test is how people end
up on day 3 with a broken game and no idea which block broke it.

**Scope is the whole trick.** You are building one mechanic, one goal, one
HUD, one save file. Not a hub, not a shop, not a battle pass.

## Before you start (20 minutes, any evening)

- [ ] Roblox account, verified email
- [ ] Roblox Studio installed from https://create.roblox.com
- [ ] Obsidian installed from https://obsidian.md, open this repo's `vault/`
- [ ] Optional: Claude Code or Cursor, see [install guides](install-claude-code.md)
- [ ] Pick the idea, one sentence: "A game where you ___ to ___ before ___."

Good first games: obby with one twist, coin collector with a timer, don't-fall
platform, clicker with two upgrades, maze race.

Bad first games: open world, battle royale, anything with "MMO", anything with
"procedural" in the pitch.

Write the sentence in `vault/01 Design/Game Design Doc.md`. If you cannot fill
in the blanks, the idea is not small enough yet.

## The plan at a glance

| Block | When | Time | Outcome | Skill |
|---|---|---|---|---|
| 1 | Day 1 | 30 min | Studio open, place syncs, agent connected | `roblox-project-setup`, `roblox-mcp-workflow` |
| 2 | Day 1 | 90 min | One mechanic, grey boxes, server authoritative | `luau-scripting` |
| 3 | Day 1 | 60 min | A goal, a win, a restart | `game-loop-design` |
| 4 | Day 2 | 45 min | HUD readable on a phone | `roblox-ui-design` |
| 5 | Day 2 | 60 min | Progress survives a rejoin | `datastore-profileservice` |
| 6 | Day 2 | 45 min | Cheating your own game fails | `anti-exploit-security` |
| 7 | Day 3 | 45 min | It looks like a game, not a baseplate | `roblox-lighting-atmosphere`, `roblox-vfx-particles` |
| 8 | Day 3 | 30 min | Two people played it and you watched | `obsidian-game-vault` |
| 9 | Day 3 | 30 min | Published, link works on a phone | `publishing-launch-checklist` |

Nine blocks, nine hours. If a block runs long, cut scope from block 7, never
from blocks 2, 3, 5 or 9.

---

## Day 1: something playable

### Block 1 (30 min) - a place that syncs

1. Open Studio, sign in, create a new Baseplate experience. Name it.
2. Press Play, walk around, move a part, change its colour, resize it. Break
   something on purpose and press Ctrl+Z.
3. Set up the file workflow so your agent can edit code as files. Install
   [Rokit](https://github.com/rojo-rbx/rokit), then in an empty folder:

```bash
rokit init
rojo init
rojo serve
```

4. In Studio: Plugins, Rojo, Connect. A part you add in the file tree appears
   in Studio within a second.
5. If you use Claude Code or Cursor, connect it to Studio through the official
   MCP server: Assistant, then the three dots, then Manage MCP Servers, then
   enable Studio as MCP server, then Quick connect. The `roblox-mcp-workflow`
   skill has the full sequence and the safety rules.

**Exit test:** you change a file, Studio updates, and your agent can list the
open place. If any of those three is false, fix it now. Every later block
depends on this loop.

### Block 2 (90 min) - one mechanic, ugly but fun

Build the one thing players do over and over. Pick one from the design doc and
ignore the rest.

Start with the coin. A part, a `Script` in `ServerScriptService`, a touch
handler that adds one to a per-player number.

```lua
-- ServerScriptService/CoinService.server.lua
local Players = game:GetService("Players")

local scores: { [Player]: number } = {}

Players.PlayerAdded:Connect(function(player)
	scores[player] = 0
end)

Players.PlayerRemoving:Connect(function(player)
	scores[player] = nil
end)

local coin = workspace:WaitForChild("Coin")

coin.Touched:Connect(function(hit)
	local player = Players:GetPlayerFromCharacter(hit.Parent)
	if not player then
		return
	end
	if not scores[player] then
		return
	end
	scores[player] += 1
	coin:Destroy()
end)
```

Then make it a game rather than a demo: respawn the coin after 3 seconds, add
five coins, add a sound on pickup.

Rules for this block:
- Server decides the score. The client only displays it.
- Grey boxes. No textures, no meshes, no particles. Art now is procrastination.
- One mechanic. The second mechanic is day-4 work at the earliest.

**Exit test:** a friend plays for 30 seconds and understands the goal without
you explaining it. If you had to explain, the mechanic or the feedback is
wrong.

### Block 3 (60 min) - a goal, a win, a restart

A mechanic is not a game until it can be won and replayed.

1. Add a target: collect 20 coins, reach the end, survive 60 seconds.
2. Add a win state: a message, a sound, a stop.
3. Add a restart that takes one click, not a rejoin.
4. Add a timer or a best score so there is something to beat.

```lua
-- inside the same script, after the score increment
if scores[player] >= 20 then
	-- fire a RemoteEvent the client listens to, so it can show the win screen
	winRemote:FireClient(player, scores[player])
end
```

**Exit test:** you can finish the game, and playing again is one click. Time
yourself: if a full loop takes more than 90 seconds, the loop is too long for
a first game.

Day 1 ends here even if it is ugly. Ugly and playable beats pretty and broken.

---

## Day 2: something that survives contact with players

### Block 4 (45 min) - a HUD that works on a phone

Most Roblox players are on phones. A HUD that only works on your monitor is a
HUD for you.

1. Collect three reference screenshots into `vault/03 UI/Refs/`. Name them by
   what you like, not by the game you took them from.
2. Build four things only: score, goal, timer if you have one, and the win
   message.
3. Scale, never Offset. `AnchorPoint` 0.5 where you center. `TextScaled` with a
   `UITextSizeConstraint` so text cannot grow forever.
4. Test in the device emulator: iPhone SE size, then a large phone, then
   desktop. Fix overlaps before adding anything new.

**Exit test:** every number is readable at phone size and no element overlaps
another. Screenshot it and put the screenshot in the vault.

### Block 5 (60 min) - progress that survives a rejoin

A game that forgets your coins on rejoin is a demo.

1. Save the score against the player's `UserId`.
2. Load it on join, save on leave, autosave every few minutes.
3. Test the hard case: earn coins, close the client mid-session, rejoin.

Use a session-locking library rather than raw `DataStoreService`. The
`datastore-profileservice` skill has the current package and the exact call
order. The short version: one key per player, `pcall` everything, retry with
backoff, save on `BindToClose`.

**Exit test:** coins survive a rejoin, and a second server running at the same
time does not wipe or duplicate them. If you cannot test two servers, at least
test a fast rejoin.

### Block 6 (45 min) - cheat your own game

Spend this block trying to break your game. This is the most useful 45 minutes
in the whole sprint.

- Fire your own `RemoteEvent` with a huge number. Does the server believe it?
- Send a request for a coin you did not touch. Does it land?
- Spam the action button 50 times per second. Does anything break or dupe?
- Change a value in the client with an executor. Does the server care?

Fix by moving every decision to the server: validate type, range, ownership,
and cooldown before granting anything. `anti-exploit-security` has the
checklist.

**Exit test:** your own cheat attempts fail, and the game still plays normally.

Day 2 ends with a game that saves and cannot be trivially cheated. That is
most of the way to shippable.

---

## Day 3: something you can show people

### Block 7 (45 min) - make it read as a game

Cheap wins, in this order:

1. Lighting: one technology choice, an `Atmosphere`, a colour grade. Ten
   minutes, huge difference. See `roblox-lighting-atmosphere`.
2. One effect on the core action: a burst on pickup, a flash on hit. One, not
   five. See `roblox-vfx-particles`.
3. One sound on the same action, with randomised pitch so repeats do not
   grate. See `roblox-sound-design`.
4. Skybox or a simple backdrop so the horizon is not the grey void.

Do not model new assets today. If a Creator Store asset has a clear licence,
use it and record it in `vault/04 Art/Asset Tracker.md`.

**Exit test:** a screenshot of your game looks intentional rather than empty.

### Block 8 (30 min) - two people play it

1. Publish as private or friends-only.
2. Sit next to two people, or share your screen. Say nothing.
3. Write down where they hesitate, what they click first, and what they say.
4. Fix the top three confusions. Only three.

Record it in `vault/06 Playtests/Playtest Log.md` with the date. Undated notes
are fiction.

**Exit test:** a new player reaches the first reward without help.

### Block 9 (30 min) - publish

1. Creator Dashboard: name, description (first line says what you do), icon
   512x512, thumbnail 1920x1080, genre, age questionnaire answered truthfully.
2. Set the experience public.
3. Open the link on a phone on mobile data, not wifi, signed out of your
   account. If it loads and plays, it is shipped.
4. Post the link. Ask three people for one specific piece of feedback.

**Exit test:** a stranger with the link can play it on a phone.

The `publishing-launch-checklist` skill is the long version. Read it before a
real launch, not for a first test.

---

## If you only have one evening (3 hours)

Cut to the bone:

| Time | Do | Skip |
|---|---|---|
| 20 min | Studio, baseplate, one part | Rojo, MCP, file workflow |
| 90 min | One mechanic with a score | UI beyond a text label |
| 40 min | Win plus restart | Saving |
| 30 min | Publish privately, play it yourself on a phone | Playtests, effects |

You will have a playable thing, not a game. That is a fine first evening.
Add saving and a HUD the next evening and it becomes a game.

## If you have one weekend

- **Saturday:** blocks 1 to 6, with a real lunch break. Nine hours is a long
  day; split it into morning and afternoon sessions.
- **Sunday:** blocks 7 to 9, then one hour of watching analytics and fixing the
  first thing players hit.

## What this sprint deliberately leaves out

- Monetisation. Add it in week two if players come back.
- Multiple mechanics, maps, classes, pets, trading.
- Marketing beyond one post and one clip.
- Polish passes on art, audio and UI.

None of those are wrong. They are all second-game work, and every one of them
makes the first game slower to finish. The point of the first game is to be
finished.

## When you are stuck

| Symptom | Read |
|---|---|
| Nothing syncs | `roblox-project-setup` pitfalls |
| Script errors on join | `luau-scripting` failure modes |
| Players do not understand the goal | `game-loop-design`, first 60 seconds |
| UI breaks on phone | `roblox-ui-design`, device pass |
| Data resets | `datastore-profileservice`, session locking |
| Exploiters dupe items | `anti-exploit-security`, `roblox-trading-system` |
| Frame rate collapses | `roblox-performance-budget`, measure first |
| Published but nobody joins | `roblox-analytics-retention`, `roblox-community-discord` |

Every skill is routed by task in [`SKILL_INDEX.md`](../SKILL_INDEX.md).

## After day 3

The first week after publishing is worth more than the three days before it,
because now you have real players.

- Day 4 to 7: watch where players leave. Fix that one spot.
- Day 8: test two thumbnails, keep the winner.
- Day 9: add one small thing players asked for.
- Day 10: start game two. Smaller than you want, faster than you think.

Stuck? [FAQ](faq.md) · Links: [`RESOURCES.md`](../RESOURCES.md) · Skills: [`SKILL_INDEX.md`](../SKILL_INDEX.md)

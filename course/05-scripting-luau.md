# Module 05 — Scripting in Luau: From Variables to Saving Data

**Zero to Hero · Roblox Dev Skills course** · **You need:** a walkable map (Module 04) and zero coding experience. · **You will finish with:** a working coin pickup, a button that talks to the server, a tidy module, and a clear map of what to learn next.

> **Honest note:** you will not "learn to code" in one module. Nobody does. This module gives you the correct *order* to learn things in, enough real
> code to make things happen in your map, and — most importantly — how to read errors and debug without giving up. Every working dev you admire was
> once stuck on a missing `end`. The difference is they learned to read the error.

| ⬅ Previous | Next ➡ |
|---|---|
| [Module 04 — Building in Studio](04-building-in-studio.md) | [Module 06 — UI Design](06-ui-design.md) |


## 1. What Luau is, and where code lives
**Luau** is Roblox's scripting language (based on Lua). You write text; Studio runs it. Code lives in three kinds of objects:

| Object | Runs where | Use it for |
|---|---|---|
| `Script` | Server (one copy, for everyone) | Coins, damage, saving, rules |
| `LocalScript` | One player's device (client) | Buttons, camera, local effects |
| `ModuleScript` | Wherever it's required from | Shared code libraries |

And three places matter most:

| Place | What belongs there |
|---|---|
| `ServerScriptService` | Server Scripts (players can't see them) |
| `ReplicatedStorage` | Things both sides need: ModuleScripts, RemoteEvents |
| `StarterPlayerScripts` / `StarterGui` | LocalScripts and UI that each player gets |

**The one rule that explains half of Roblox scripting:** the **server** is the referee — one shared truth for all players. The **client** is each
player's screen — fast, pretty, and *untrustworthy*, because exploiters can change anything on their own device. Coins counted on the client can be
faked. Coins counted on the server cannot. Remember this; Section 8 depends on it, and so does every system you will ever build.

Full architecture guidance: [luau-scripting](../skills/luau-scripting/SKILL.md). Keep the [Luau cheatsheet](../references/luau-cheatsheet.md) open in
a tab while you learn — looking things up is not cheating, it is the job.


## 2. The learning path (learn in this order)
Skipping steps is why beginners drown. Each step below uses only the steps before it:

| # | Learn | You can then make | Time feel |
|---|---|---|---|
| 1 | Variables & types | Store numbers, text, true/false | Day 1 |
| 2 | Printing & the Output window | See what your code is doing | Day 1 |
| 3 | `if` statements | Doors that check a key, win/lose checks | Day 1–2 |
| 4 | Functions | Reusable actions: `giveCoins(player, 5)` | Day 2–3 |
| 5 | Tables (lists & dictionaries) | Inventories, shop items, player data | Week 1 |
| 6 | Loops (`for`, `while`) | Spawn 10 coins, countdown timers | Week 1 |
| 7 | Events (`Touched`, `MouseClick`, …) | Pickups, buttons, triggers | Week 1 |
| 8 | Client vs server + RemoteEvents | UI buttons that affect the game | Week 2 |
| 9 | ModuleScripts | Organised code you can reuse | Week 2 |
| 10 | DataStores (saving) | Coins that survive leaving the game | Week 3 |
| 11 | Security: never trust the client | A game exploiters can't ruin | Ongoing |

Notice what is *not* early: saving data and security come after you can write functions and events, because they are built from those. Beginners who
start with a copied DataStore script learn nothing except how to paste. Walk the path.


## 3. Step 1–3: Variables, printing, decisions
Create a `Script` in `ServerScriptService`, delete the default `print("Hello world!")`, and type this yourself (typing beats pasting — your fingers
learn too):

```lua
-- Synthetic example for this lesson: Coin Caves scoring
local coins = 0              -- a number
local playerName = "Alex"    -- a string (text, in quotes)
local hasKey = false         -- a boolean (true/false)

coins = coins + 5            -- change the value
print(playerName, "now has", coins, "coins")

if hasKey then
	print("The cave door opens.")
else
	print("Locked. Find the key first.")
end
```

Things to notice:

- `local` means "this variable belongs to this script." Always write `local`. (Forgetting it creates a *global*, which causes confusing bugs later.)
- `--` starts a **comment**: notes for humans, ignored by Luau. Comment *why*, not *what*.
- `=` puts a value in. `==` asks "are these equal?" Mixing them up is the classic beginner bug.
- Press Play, then look at **View → Output**. `print` is how your code talks to you. Use it constantly while learning.

### Exercise 1 — Predict, then run (10 minutes)
Before pressing Play, write down what you think the Output will say. Then run it. Then change `hasKey` to `true` and predict again.
Predicting-then-checking is how you build a mental model instead of just copying. If your prediction was wrong, that is the most useful moment in the
exercise — figure out why.


## 4. Step 4–6: Functions, tables, loops
A **function** is a named recipe you can run many times:

```lua
-- Synthetic example
local function giveCoins(currentCoins, amount)
	local newTotal = currentCoins + amount
	print("Coins:", currentCoins, "->", newTotal)
	return newTotal
end

local coins = 0
coins = giveCoins(coins, 5)   -- prints Coins: 0 -> 5
coins = giveCoins(coins, 10)  -- prints Coins: 10 -> 20
```

A **table** holds many values. Two flavours:

```lua
-- Array: an ordered list (positions start at 1, not 0!)
local coinValues = {5, 10, 25}
print(coinValues[1])  -- 5

-- Dictionary: labelled values
local playerData = {
	coins = 100,
	level = 3,
	hasKey = true,
}
print(playerData.coins)  -- 100
```

A **loop** repeats work:

```lua
-- Synthetic example: count down a cave timer
for secondsLeft = 5, 1, -1 do
	print("Cave closes in", secondsLeft)
	task.wait(1)
end
print("Cave closed!")
```

(`task.wait(1)` pauses one second. Old tutorials use `wait(1)`; `task.wait` is the modern version — prefer it.)

> **Checkpoint 1:** Without looking, can you write a function that takes a number and returns it doubled? A table with three shop items and prices? A
> loop that prints 1 to 10? If not, re-do the examples with different numbers until you can. Fluency here makes everything after it ten times easier.


## 5. Step 7: Events — making the world react
So far code runs once, top to bottom. Games react: a player *touches* a coin, *clicks* a button, *joins* the game. That is an **event**: "when X
happens, run this function."

```lua
-- Synthetic example: a coin pickup.
-- Put this Script INSIDE a coin part in Workspace.
local coin = script.Parent
local collected = false

coin.Touched:Connect(function(hit)
	if collected then
		return  -- already taken; ignore extra touches
	end

	local character = hit.Parent
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return  -- a falling brick touched it, not a player
	end

	collected = true
	print(character.Name, "collected the coin!")
	coin:Destroy()
end)
```

Read it slowly — this pattern (event → check it's really a player → do the thing once) is 50% of beginner game code:

- `script.Parent` = the object the script sits inside.
- `:Connect(function() ... end)` = "run this when Touched fires." `Touched` fires a *lot* (every body part!), hence the `collected` guard.
- `FindFirstChildOfClass("Humanoid")` checks the toucher is a character, not scenery.
- `return` exits the function early. Early returns keep code flat and readable.

Other events you will meet constantly: `Players.PlayerAdded` (someone joined), `Humanoid.Died`, `ClickDetector.MouseClick`,
`ProximityPrompt.Triggered` (the "hold E" prompt — perfect for doors, shops, and NPC talk).

### Exercise 2 — The door that needs a key (30 minutes)
In your Module 04 map: make a door part that blocks the cave. Add a key part somewhere in the village. When a player touches the key, remember it (a
variable per player is tricky — for now, one shared `keyTaken` boolean is fine for learning). When a player touches the door *and* the key was taken,
make the door transparent and non-collidable (`CanCollide = false`, `Transparency = 0.7`). Print helpful messages at each step. Stuck? Print more.
Printing is debugging (Section 9).


## 6. Step 8: Remotes — client asks, server decides
UI buttons live on the client. Coins live on the server. They communicate through a **RemoteEvent** in `ReplicatedStorage`:

```text
[Client: player clicks "Buy" button]
        │  RemoteEvent:FireServer("HealthPotion")
        ▼
[Server: checks coins, checks item exists, then gives it]
        │  RemoteEvent:FireClient(player, "Bought!")
        ▼
[Client: shows a happy message]
```

Client side (LocalScript inside the button — UI itself is Module 06):

```lua
-- Synthetic example
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local buyEvent = ReplicatedStorage:WaitForChild("BuyItem")

script.Parent.MouseButton1Click:Connect(function()
	buyEvent:FireServer("HealthPotion")  -- a REQUEST, not a fact
end)
```

Server side (Script in ServerScriptService):

```lua
-- Synthetic example
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local buyEvent = ReplicatedStorage:WaitForChild("BuyItem")

local PRICES = { HealthPotion = 50, SpeedBoots = 200 }

buyEvent.OnServerEvent:Connect(function(player, itemName)
	local price = PRICES[itemName]
	if not price then
		return  -- item doesn't exist; ignore (or it's an exploiter)
	end
	-- check the player's real coins here, deduct, give item...
	print(player.Name, "wants", itemName, "for", price)
end)
```

Notice what the client did **not** send: the price. The server looks the price up itself. If the client sent the price, an exploiter would send `0`.
That single idea — *the client asks, the server checks everything* — is the whole of Roblox security in miniature.

Which remote when, limits, and validation checklists: [remote-events cheatsheet](../references/remote-events-cheatsheet.md).


## 7. Step 9: ModuleScripts — organising like a grown-up
When three scripts all need the coin logic, copy-pasting creates three places for bugs to hide. A **ModuleScript** is a shared library: write once,
`require` anywhere.

```lua
-- ModuleScript named "CoinService" in ReplicatedStorage
-- Synthetic example
local CoinService = {}

local balances = {}  -- [player] = coins

function CoinService.give(player, amount)
	balances[player] = (balances[player] or 0) + amount
	return balances[player]
end

function CoinService.get(player)
	return balances[player] or 0
end

return CoinService  -- modules must return something
```

```lua
-- Any server Script:
local CoinService = require(game.ReplicatedStorage.CoinService)
CoinService.give(player, 25)
```

Rules that keep modules sane: one job per module (`CoinService`, `ShopData`, `QuestLogic`), no printing spam inside modules, and data tables (prices,
item stats) in their own module so balancing means editing one file. The full architecture pattern is in
[luau-scripting](../skills/luau-scripting/SKILL.md).


## 8. Step 10–11: Saving data and not trusting the client
### 8.1 DataStores in one honest paragraph
A **DataStore** is Roblox's built-in saving: key → value, stored on Roblox servers, surviving after players leave. It has strict rate limits, it can
fail (network hiccups), and beginners lose player data by saving too often, not handling errors, or saving over good data with empty data when a load
fails. The safe path is a proven library (ProfileStore / ProfileService pattern) that handles session-locking and retries for you — do not hand-roll
saving for a real game. Learn the concepts, then use the skill: [datastore-profileservice](../skills/datastore-profileservice/SKILL.md) and the
[DataStore limits reference](../references/datastore-limits.md). Also: **enable Studio API access** (Game Settings → Security) only in a test place,
and test saving with throwaway data before real players' coins depend on it.

### 8.2 Security basics (non-negotiable)
| Rule | Why |
|---|---|
| Server owns coins, health, inventory, damage | Client values can be edited by exploiters |
| Validate every RemoteEvent argument (type, range, ownership) | Exploiters fire remotes with fake values |
| Never accept prices/damage amounts from the client | They will send 0 / 999999 |
| Rate-limit remote handlers (cooldown per player) | Spam-firing remotes lags or dupes |
| Client shows effects; server decides outcomes | Pretty on client, true on server |

Full treatment: [anti-exploit-security](../skills/anti-exploit-security/SKILL.md). You do not need to be paranoid while learning in a private place.
You *do* need these habits before publishing, because retrofitting security onto a client-trusting game means rewriting it.


## 9. Reading errors and debugging like a detective
Errors are not failure; they are messages. The Output window tells you the file, the line, and what went wrong:

```text
ServerScriptService.CoinScript:12: attempt to index nil with 'Touched'
```

Translation: "In CoinScript, line 12, you tried to use `.Touched` on something that doesn't exist (`nil`)." Usually the variable above is wrong: a
misspelled name, `FindFirstChild` that found nothing, or code running before the object loaded (fix: `WaitForChild`).

Common beginner errors, decoded:

| Error (paraphrased) | Usually means | First check |
|---|---|---|
| `attempt to index nil` | Variable is empty | Spelling? Object exists? Loaded yet? |
| `attempt to call a nil value` | Function name wrong | Typo? Wrong object? |
| `Expected 'end', got ...` | Missing `end` for if/function/loop | Count your blocks; indent properly |
| `'=' expected near ...` | Syntax slip | `==` vs `=`, missing comma in table |
| Infinite yield possible on WaitForChild | Waiting for something that never comes | Name/path wrong, or it's server-only |
| Nothing errors, nothing happens | Code never runs / wrong side | Script vs LocalScript? Right place? Event connected? |

**The debugging method** (use it every time, in order):

1. **Read the error out loud.** File, line, message.
2. **Go to that line.** What is `nil`/wrong there?
3. **Print the suspects** just before the line: `print("coin is", coin)`. Run again.
4. **Shrink the problem.** Comment out (`--`) half the code. Still broken? The bug is in the other half.
5. **Change one thing, retest.** Five changes at once teaches you nothing.
6. **Ask well.** If you ask a human or an AI, include the error text, the code around the line, and what you expected. "It doesn't work" helps nobody;
   the error message helps everybody.

> **Checkpoint 2:** Break your coin script on purpose (rename a variable). Read the error, find the line, fix it using prints. Doing this once,
> calmly, removes 90% of the fear of errors.


## 10. Using AI (Claude / Cursor / MCP) without becoming helpless
AI assistants can write Luau with you — this repo exists for that. Used well, they speed you up enormously. Used badly, you end up with a game you
cannot fix. The safe way:

**Do:**

- Ask for **explanations with code**: "Write a coin pickup and explain each line like I'm new." Then actually read it.
- Give **context**: which side (server/client), where the script lives, what objects exist, the exact error message.
- Ask for **small pieces**: one system at a time, test, then next.
- **Type or at least re-read** what you paste. If you can't explain a line, ask about that line before using it.
- Use the repo's guardrails: [cursor-luau-rules](../skills/cursor-luau-rules/SKILL.md) and the templates so the AI writes Luau *your* way, and
  [roblox-mcp-workflow](../skills/roblox-mcp-workflow/SKILL.md) to connect Claude/Cursor to Studio safely (review changes before accepting; keep a
  saved copy of your place first).

**Don't:**

- Paste a 600-line system you don't understand into a live game.
- Let an AI "fix" errors by deleting checks or trusting the client — it will, if you let it, and Section 8.2 explains why that ends badly.
- Accept invented APIs. If code calls a function you've never seen, ask "is that a real Roblox API?" and check the docs. AI can sound confident and be
  wrong; the Output window is the referee.
- Skip the exercises because the AI did them. The goal is a game *you* can maintain.

Rule of thumb: **AI is a tutor and a typist, not a replacement brain.** The devs who get good with AI are the ones who could almost write it
themselves and use AI for speed.


## 11. Where systems live (when you're ready)
Once the path in Section 2 feels comfortable, whole game systems are waiting — each is "functions + events + remotes + data, arranged carefully":

| System | Builds on | Skill |
|---|---|---|
| Combat (hitboxes, cooldowns, server damage) | Events, remotes, security | [roblox-combat-system](../skills/roblox-combat-system/SKILL.md) |
| Inventory & hotbar | Tables, modules, saving | [roblox-inventory-system](../skills/roblox-inventory-system/SKILL.md) |
| Quests (objectives, rewards) | Tables, events, data | [roblox-quest-system](../skills/roblox-quest-system/SKILL.md) |
| Trading (safe, anti-dupe) | Remotes, security, saving | [roblox-trading-system](../skills/roblox-trading-system/SKILL.md) |
| NPCs (pathfinding, behaviour) | Loops, events, modules | [roblox-npc-ai](../skills/roblox-npc-ai/SKILL.md) |
| Game loop (why players return) | All of it + design | [game-loop-design](../skills/game-loop-design/SKILL.md) |

Do not start with trading. Seriously. It is the system where security mistakes cost players real items. Earn your way up.


## 12. The mini-projects ladder
Build these in order, in your Module 04 map. Each is small, finished, and playable — finished beats ambitious:

| # | Project | Skills used |
|---|---|---|
| 1 | Coin that prints your name when touched, then disappears | Events, Humanoid check |
| 2 | Ten coins; a counter variable; print total each pickup | Variables, guard flags |
| 3 | Key + locked door (Exercise 2) | Booleans, properties |
| 4 | Countdown timer that closes the cave (door reappears) | Loops, task.wait |
| 5 | ProximityPrompt shop sign: press E, print "shop coming soon" | Prompts, events |
| 6 | Buy button (simple UI) → RemoteEvent → server checks coins | Remotes, validation |
| 7 | Move coin logic into a CoinService module; two scripts use it | Modules |
| 8 | Save coins with a DataStore library in a *test* place; rejoin, coins persist | Data, error handling |
| 9 | Try to exploit yourself: fire the buy remote with fake data from a test LocalScript; confirm the server rejects it | Security mindset |

> **Final checkpoint:** Projects 1–6 working in your map, code you can explain line by line, and one error you debugged with prints instead of panic.
> That is a real foundation. Everything else in this course is decoration on top of it — including the UI in the next module, which is where your coin
> counter becomes something players can actually see.


## Where to go deeper
- [luau-scripting](../skills/luau-scripting/SKILL.md) — typed Luau, architecture, performance
- [Luau cheatsheet](../references/luau-cheatsheet.md) · [Remote events cheatsheet](../references/remote-events-cheatsheet.md) · [DataStore
  limits](../references/datastore-limits.md)
- [datastore-profileservice](../skills/datastore-profileservice/SKILL.md) · [anti-exploit-security](../skills/anti-exploit-security/SKILL.md)
- [roblox-mcp-workflow](../skills/roblox-mcp-workflow/SKILL.md) · [cursor-luau-rules](../skills/cursor-luau-rules/SKILL.md) — AI tooling, safely

| ⬅ Previous | Next ➡ |
|---|---|
| [Module 04 — Building in Studio](04-building-in-studio.md) | [Module 06 — UI Design](06-ui-design.md) |

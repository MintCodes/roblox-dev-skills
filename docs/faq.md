# FAQ — beginner questions, straight answers

## Getting started

**Do I need to pay to make a Roblox game?**
No. Roblox Studio is free, publishing is free, and everything in this
repo is free (MIT). AI tools like Claude Code/Cursor have their own
plans, but you can build without them.

**What computer do I need?**
Any reasonably modern Windows or Mac that runs Roblox. Studio is
heavier than the player app; 8 GB RAM is workable, 16 GB is comfy.
You cannot build properly on a phone/tablet — Studio is desktop.

**How old do I have to be?**
Roblox accounts have age rules and some creator/monetization features
have age and ID requirements that vary by country. Check Roblox's
current terms and Creator Docs — don't take a random video's word.

**Lua or Luau?**
Luau — it's Roblox's language (Lua 5.1 plus types and extras). If a
tutorial says "Lua" but shows Roblox Studio, it means Luau.
Cheatsheet: [`../references/luau-cheatsheet.md`](../references/luau-cheatsheet.md).

**How long until I'm good?**
You can publish a tiny game in a week
([First game in 7 days](first-game-in-7-days.md)). Getting *good*
takes months of finishing small things. Finishing beats tutorials.

## AI tools

**Claude Code or Cursor?**
Either works with this repo. Claude Code lives in a terminal and is
great at multi-file tasks; Cursor is a visual editor with AI inside.
Many devs use both. Guides:
[Claude Code](install-claude-code.md) · [Cursor](install-cursor.md).

**What is MCP / "connecting AI to Studio"?**
MCP (Model Context Protocol) is a standard way for an AI tool to talk
to another program. Roblox Studio has a built-in MCP server, so
Claude Code/Cursor can inspect and edit your open place directly.
Docs: https://create.roblox.com/docs/studio/mcp
Only connect tools you trust — MCP access is real access to your game.

**What is a "skill" in this repo?**
A folder with a `SKILL.md` file: instructions that teach an AI agent
how to do one Roblox job properly (UI, DataStores, security…).
Install them and the AI loads the right one when you ask.

**The AI wrote code that errors. Now what?**
Normal. Paste the exact error message back and ask it to fix that
error. Smaller asks = fewer errors. Always playtest AI code yourself
before publishing, and keep backups/Git so you can undo.

**Can I use AI-generated art/music/models?**
Only within Roblox's policies and the generating tool's licence, and
never imitating copyrighted characters/brands or another game's art.
Record where every asset came from (vault Asset Tracker).

## Building

**My UI looks fine on PC but broken on phone. Why?**
You probably sized things in Offset (pixels) instead of Scale
(fractions of screen). Rebuild structural UI in Scale, test in
Studio's device emulator. See
[`../references/ui-reference-guide.md`](../references/ui-reference-guide.md).

**Where do scripts go?**
Server logic: `ServerScriptService`. Client/UI logic:
`StarterPlayerScripts` or inside the GUI. Shared modules:
`ReplicatedStorage`. Anything on the client can be read and changed
by exploiters — never put secrets or "give coins" logic there.

**RemoteEvent or RemoteFunction?**
RemoteEvent almost always (fire and forget; reply with another event
if needed). RemoteFunctions yield and can hang. Full guide:
[`../references/remote-events-cheatsheet.md`](../references/remote-events-cheatsheet.md).

**How do I save player data?**
DataStores, via a session-locking library like ProfileStore — not
hand-rolled Get/Set. Limits and rules:
[`../references/datastore-limits.md`](../references/datastore-limits.md).

**Why doesn't my DataStore work in Studio?**
Turn on Game Settings → Security → **Enable Studio Access to API
Services**. Careful: Studio then touches live data — use a test place
or test store name while developing.

**How do I stop exploiters?**
You can't stop them *trying*; you make trying useless: server owns
coins/damage/inventory, validate every remote argument, rate-limit.
`anti-exploit-security` skill covers it.

**Free models from the Creator Store — safe?**
Check the creator and licence, and **inspect scripts inside** before
using: free models are a classic place for malicious/backdoor scripts.
If a model contains scripts you don't understand, delete the scripts
or don't use the model.

## Publishing & money

**How do I publish?**
Creator Dashboard → your experience → set name/description/icon/
thumbnails → make it Public. Checklist skill:
`publishing-launch-checklist`. Icon/thumbnail sizes:
[`../references/thumbnail-icon-guide.md`](../references/thumbnail-icon-guide.md).

**Why does nobody play my game?**
Usually: icon/thumbnail don't communicate the fun in one second, or
the first 10 seconds confuse new players. Fix those before ads.
Playtest with strangers, watch where they quit, iterate weekly.

**When do I add gamepasses?**
After the game is fun without them. Sell convenience/cosmetics/more
fun — not "pay to not be miserable". Odds must be shown for paid
random items, and some regions restrict them (PolicyService checks).
See `monetization-gamepasses` skill.

**Can I actually earn money?**
Yes, established creators earn via Robux → Developer Exchange, but it
has eligibility requirements (age, ID, tax, minimums) that change —
read the current Creator Docs. Most first games earn little; treat
game #1 as learning, not income.

## Safety

**Someone offered to "help" if I share my password/cookie/screen.**
Scam. Nobody legitimate needs your password or `.ROBLOSECURITY`
cookie. Don't run random plugins/scripts people send you either.

**A plugin/MCP server/tool asks me to paste a command. Safe?**
Only if it comes from the official source you verified (official
docs/repo) and you understand what it does. When in doubt, don't.

**I found a bug/security issue in someone else's game.**
Report it to the creator or Roblox; don't exploit it. That protects
your account too.

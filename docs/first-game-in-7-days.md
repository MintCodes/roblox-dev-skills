# Your First Game in 7 Days

One week, one tiny finished game. Not a huge RPG — a small game that
is **done and published**. Finishing teaches you more than starting
ten big games. Each day is roughly 1–2 hours. If a day takes two
days, that's fine — the order matters, not the speed.

You need: Roblox Studio (free, from https://create.roblox.com),
a Roblox account, and optionally Claude Code or Cursor
([install guides](install-claude-code.md) / [Cursor](install-cursor.md)).
Open this repo's `vault/` folder in Obsidian (free, https://obsidian.md)
to plan — or just use a notebook. Planning on paper first is the cheat code.

**Pick a tiny idea now.** Good first games: obby with a twist, coin
collector arena, "don't fall" platform, clicker with upgrades, maze
race. Bad first games: open-world RPG, battle royale, anything with
"MMO" in it. Write your idea in one sentence:
"A game where you ___ to ___ before ___."

## Day 1 — Set up and make an empty place

- Install Studio, sign in, create a new experience (Baseplate).
- Walk around in Play mode. Move a part, change its colour, resize it.
  Break things; Ctrl+Z fixes them.
- Optional but recommended: set up the file workflow (Rojo etc.)
  using the `roblox-project-setup` skill, so your code lives in files
  your AI tools can edit.
- Fill in the vault **Game Design Doc**: one-sentence pitch, who it's
  for, core loop. Ten minutes, no more.

✅ Done when: you can open Studio, press Play, and walk around your place.

## Day 2 — One mechanic, ugly but fun

Build the ONE thing players do repeatedly: jump platforms, collect
coins, click to earn, dodge obstacles.

- Write your first script (a `Script` in ServerScriptService).
  The `luau-scripting` skill + `references/luau-cheatsheet.md` help.
- Example starter: a coin part that disappears and adds to a counter
  when touched. Server script, not client — the server is the truth.
- Grey boxes only. No art today. If it's not fun with grey boxes,
  pretty art won't save it.

✅ Done when: a friend could play 30 seconds and understand the goal
without you explaining.

## Day 3 — Win, lose, restart (a real loop)

- Add a goal: reach the end / collect 20 coins / survive 60 seconds.
- Add a win message and a restart (respawn or reset button).
- Add a timer or score so players can beat their best.
- Write what you built in the vault dev log. Future-you says thanks.

✅ Done when: the game can be finished, and playing again is one click.

## Day 4 — UI that works on a phone

Most Roblox players are on phones. Your UI must survive a small screen.

- Add a HUD: score/coins counter, timer, one big button if needed.
- Collect 3 reference screenshots first
  (`references/ui-reference-guide.md`), pick a palette, two fonts max.
- Build with **Scale, not Offset**; test in Studio's device emulator
  on a phone size. Fix overlaps now.
- The `roblox-ui-design` skill walks through this properly.

✅ Done when: HUD is readable and tappable at phone size.

## Day 5 — Save progress + stop cheaters (the grown-up day)

- Save coins/best time with a DataStore via ProfileStore
  (`datastore-profileservice` skill,
  `references/datastore-limits.md`). Test: earn coins, leave, rejoin,
  coins still there.
- Check your remotes: can a cheater fire them to get free coins?
  Validate on the server (`references/remote-events-cheatsheet.md`,
  `anti-exploit-security` skill).
- Enable Studio API access only with a test place/store — don't
  experiment on live player data.

✅ Done when: data saves, and your own cheat attempts fail.

## Day 6 — Make it look like a game + playtest

- Add colour, lighting, a few models (your own, Blender via the
  `blender-to-roblox-assets` skill, or Creator Store assets you have
  rights to — record licences in the vault Asset Tracker).
- Make your icon (512×512) and thumbnail (1920×1080):
  `references/thumbnail-icon-guide.md`.
- **Playtest with 2–3 friends.** Watch silently. Where they get
  stuck IS the bug list. Write it in the vault Playtest Log.
- Fix the top 3 confusions. Only the top 3.

✅ Done when: a new player understands the game in 10 seconds.

## Day 7 — Publish it

- Creator Dashboard: name, description (what you DO in the game,
  first line), icon, thumbnails, genre, age-appropriate settings.
- Set the game **Public**. Use the `publishing-launch-checklist`
  skill so you don't miss privacy/monetization settings.
- No gamepasses yet unless the game is already fun — money comes
  after fun (`monetization-gamepasses` skill).
- Share the link with friends. Post a short clip (see
  `../tiktok-scripts.md` and the vault TikTok Tracker).
- Write the dev log: what worked, what you'd cut, next game's idea.

✅ Done when: a stranger could find and play your game. You shipped. 🎉

## After day 7

- Watch analytics: where do players leave? Fix that spot first.
- Update weekly, small: one feature, one fix, one thumbnail test.
- Start game #2 slightly bigger. Every finished game makes the next
  one faster.

Stuck? [FAQ](faq.md) · Resources: [`../RESOURCES.md`](../RESOURCES.md)

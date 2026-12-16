# Curated Resources

Every URL below was verified live with `curl -I` (HTTP 200 after
redirects) on **2026-12-16**. Dead, guessed, and bot-blocked links
were excluded rather than left to rot. If one dies later, open an
issue — dead links get removed. Always check licences before using
any asset, font, or library in a shipped game.

## Official Roblox docs

- Creator Docs home — https://create.roblox.com/docs
- Get started — https://create.roblox.com/docs/get-started
- Scripting — https://create.roblox.com/docs/scripting
- Remote events & callbacks — https://create.roblox.com/docs/scripting/events/remote
- UI — https://create.roblox.com/docs/ui
- UI appearance modifiers — https://create.roblox.com/docs/ui/appearance-modifiers
- Data stores — https://create.roblox.com/docs/cloud-services/data-stores
- Data store error codes & limits — https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- Memory stores — https://create.roblox.com/docs/cloud-services/memory-stores
- Monetization — https://create.roblox.com/docs/production/monetization
- Analytics — https://create.roblox.com/docs/production/analytics
- Localization — https://create.roblox.com/docs/production/localization
- Scaling / growth — https://create.roblox.com/docs/scale
- Thumbnails — https://create.roblox.com/docs/production/publishing/thumbnails
- Art — https://create.roblox.com/docs/art
- Modeling — https://create.roblox.com/docs/art/modeling
- Physics — https://create.roblox.com/docs/physics
- Parts — https://create.roblox.com/docs/parts
- Characters — https://create.roblox.com/docs/characters
- Sound — https://create.roblox.com/docs/sound
- Studio — https://create.roblox.com/docs/studio
- Engine API reference — https://create.roblox.com/docs/reference/engine
- Creator Dashboard — https://create.roblox.com/dashboard
- Teleport between places — https://create.roblox.com/docs/projects/teleport

## Roblox docs, the agent way

The documentation ships a machine-readable layer. Use it instead of guessing
URLs or trusting training data.

- LLM index of all 2,341 pages, with rules — https://create.roblox.com/docs/llms.txt
- Semantic search, returns Markdown URLs — https://create.roblox.com/docs/api/search?q=particle%20emitter
- Current API guidance JSON (status: stable, beta, deprecated) — https://create.roblox.com/docs/best-practices.json
- Deprecated engine API inventory (595 members) — https://create.roblox.com/docs/reference/engine/deprecated.md
- Engine API index (Luau, in-experience) — https://create.roblox.com/docs/reference/engine/llms.txt
- Open Cloud API index (HTTP, from outside) — https://create.roblox.com/docs/cloud/llms.txt
- Any doc page as Markdown: append `.md` to its URL

Never fetch `llms-full.txt`: it is tens of megabytes and will exhaust context.

## Tools & libraries

- Rojo (filesystem ↔ Studio sync) — https://rojo.space · https://github.com/rojo-rbx/rojo
- Rokit (tool version manager) — https://github.com/rojo-rbx/rokit
- Aftman (older tool manager) — https://github.com/LPGhatguy/aftman
- Wally (package manager) — https://wally.run · https://github.com/UpliftGames/wally
- Selene (Luau linter) — https://github.com/Kampfkarren/selene
- StyLua (Luau formatter) — https://github.com/JohnnyMorganz/StyLua
- luau-lsp (type checking in your editor) — https://github.com/JohnnyMorganz/luau-lsp
- darklua (Luau code transformer) — https://github.com/seaofvoices/darklua
- Lune (standalone Luau runtime) — https://github.com/lune-org/lune
- roblox-ts (TypeScript → Luau) — https://roblox-ts.com
- TestEZ (testing framework) — https://github.com/Roblox/testez
- Zap (networking library) — https://github.com/red-blox/zap
- Blink (networking library) — https://github.com/1Axen/blink
- ProfileService docs (ProfileStore is its successor; check Wally for the current package) — https://madstudioroblox.github.io/ProfileService/ · https://github.com/MadStudioRoblox/ProfileService
- RbxUtil (Trove, Signal, etc.) — https://sleitnick.github.io/RbxUtil/
- Promise — https://github.com/evaera/roblox-lua-promise
- Fusion (reactive UI) — https://elttob.uk/Fusion/ · https://github.com/dphfox/Fusion
- React Lua — https://github.com/jsdotlua/react-lua
- Charm (state management) — https://github.com/littensy/charm
- Jecs (ECS) — https://github.com/Ukendio/jecs
- Flamework (roblox-ts only) — https://flamework.fireboltofdeath.dev
- Knit (archived 2024 — legacy projects only, not for new work) — https://github.com/sleitnick/Knit
- VS Code — https://code.visualstudio.com
- Cursor — https://cursor.com
- Obsidian (game-design vault) — https://obsidian.md · help: https://help.obsidian.md
- Git — https://git-scm.com

## MCPs & AI tooling

- Roblox Studio MCP server (official docs) — https://create.roblox.com/docs/studio/mcp
- Official Roblox Claude plugin — https://github.com/Roblox/roblox-studio-agent-plugin
- Blender MCP — https://github.com/ahujasid/mcp-for-blender
- Model Context Protocol (what MCP is) — https://modelcontextprotocol.io
- Claude Code docs — https://code.claude.com/docs
- Claude Code product page — https://claude.com/product/claude-code
- GitHub MCP server — https://github.com/github/github-mcp-server
- Figma MCP server docs — https://developers.figma.com/docs/figma-mcp-server/

> Only connect MCP servers you trust: an MCP connection gives an AI
> tool real read/write access to your place, files, or accounts.
> Never paste MCP install commands from strangers.

## UI design

- Figma (mockups before Studio) — https://www.figma.com
- FigBloxUI (Figma → Roblox) — https://figbloxui.dev
- Coolors (palette generator/checker) — https://coolors.co
- Google Fonts (check each font's licence before uploading) — https://fonts.google.com
- Mobbin (real app/game screen references) — https://mobbin.com
- Interface In Game (game UI references) — https://interfaceingame.com
- Lucide (open-source icons) — https://lucide.dev
- Iconify (icon sets; check per-set licence) — https://iconify.design

Method: [`references/ui-reference-guide.md`](references/ui-reference-guide.md)

## Assets

- Creator Store (official marketplace; inspect scripts in free models) — https://create.roblox.com/store
- Poly Haven (CC0 HDRIs/textures/models) — https://polyhaven.com
- ambientCG (CC0 PBR textures) — https://ambientcg.com
- Kenney (free game assets) — https://kenney.nl
- OpenGameArt (mixed licences — check each asset) — https://opengameart.org
- Freesound (sounds; check each licence) — https://freesound.org
- Sketchfab (3D models; check each licence) — https://sketchfab.com
- itch.io game assets (mixed licences/prices) — https://itch.io/game-assets

Record source + licence for everything you ship in the vault
`04 Assets/Asset Tracker.md`. "Free to download" ≠ "free to ship".

## Learning

- Luau language — https://luau.org
- Roblox tutorials — https://create.roblox.com/docs/tutorials
- Roblox Education — https://education.roblox.com
- Lua 5.1 manual (Luau's ancestor; useful background) — https://www.lua.org/manual/5.1/
- Roblox on YouTube — https://www.youtube.com/@Roblox
- This repo's beginner path — [`docs/first-game-in-3-days.md`](docs/first-game-in-3-days.md)

## Communities

- DevForum (official; announcements, help, collaboration) — https://devforum.roblox.com
- Talent / collaboration hub (redirects to DevForum) — https://create.roblox.com/talent
- r/robloxgamedev — https://www.reddit.com/r/robloxgamedev/
- r/roblox — https://www.reddit.com/r/roblox/
- GitHub topic: roblox (open-source projects to learn from) — https://github.com/topics/roblox
- RobloxDev on X — https://x.com/RobloxDev

## Niche but gold

- **Rojo sourcemaps**: regenerate the sourcemap after adding files or
  luau-lsp types silently go stale.
- **Studio device emulator**: the phone pass is not optional — most
  players are on phones.
- **Open Cloud Assets API**: upload meshes/decals programmatically
  instead of clicking Import 3D fifty times.
- **PolicyService**: check paid-random-item restrictions per player
  before showing any crate/egg.
- **BindToClose + session locking**: the two things between you and
  "my data got wiped" reviews.

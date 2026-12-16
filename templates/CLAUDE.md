# CLAUDE.md — <Game Name>

<!-- Template: fill every <placeholder>, delete unused sections.
     Mirror to AGENTS.md (or make AGENTS.md point here) so all agents
     follow the same instructions. Keep this file current and dated. -->
Last updated: <YYYY-MM-DD>

## Project
- Genre / fantasy: <one sentence>
- Places: <start place + others>
- Architecture: <services/controllers/plain modules; data layer name>
- Networking: <remotes registry location; any library>

## Commands
```bash
rokit install            # pinned tools (rojo, wally, stylua, selene)
wally install            # packages, if used
rojo serve               # sync code into Studio (connect via plugin)
stylua src/              # format
selene src/              # lint
# <test command, if any>
```
Never publish the game, change monetization, or delete player data.
Publishing is a human action.

## Layout
```text
src/server/   ServerScriptService — server authority lives here
src/client/   StarterPlayerScripts — input, camera, local effects
src/shared/   ReplicatedStorage — types, config, shared modules
src/ui/       interface code
docs/         architecture.md (read first), decisions/
```
Read `docs/architecture.md` before designing new systems. If code and
docs disagree, flag it — do not silently follow either.

## Hard rules
1. Server decides currency, damage, inventory, purchases, rewards.
   Clients send intent; validate type/range/ownership/rate server-side.
2. Never invent asset/product IDs, remote names, data fields, or APIs.
   Ask when missing.
3. Persistence only through <profile/data layer>. Schema changes need
   human approval + migration plan.
4. No deprecated APIs: task.* not wait/spawn/delay; constraint movers
   not legacy body movers; Animator:LoadAnimation. Verify unsure APIs
   in current Creator Hub docs.
5. New files `--!strict`; type public signatures; one module per file.
6. Clean up connections/instances; clear per-player state on leave.
7. No secrets in repo, prompts, or docs.

## Style
- Naming: <PascalCase modules, camelCase locals, ...>
- Comments: explain why, not what. No commented-out code in commits.
- Formatter/linter config in repo root is source of truth.

## Verifying your work
- Run format + lint; report output honestly, including failures.
- State how to playtest: fresh account, device, steps, expected result.
- For remotes/economy: include hostile-input checks (spam, impossible
  values) in the playtest plan.
- Report files changed + risks. "Should work" is not verification.

## Known traps
- <Init order gotcha>
- <Remote that must not be renamed>
- <Studio-only content Rojo does not manage>

## Ask first
Schema changes, new packages, economy changes, anything publishing-
or moderation-related, deleting files outside the task scope.

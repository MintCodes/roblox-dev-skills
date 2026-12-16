---
name: luau-scripting
description: "Write and review typed Luau for Roblox: server/client/shared architecture, validated remotes, Trove cleanup, Promises, signals over polling, and performance. Use when the user says 'write a Luau module', 'fix this script', 'RemoteEvent validation', 'typed Luau', 'server authoritative', 'clean up connections', or 'why is this laggy'. Do not use for project scaffolding, Studio MCP setup, UI visual design, or DataStore schema design."
license: MIT
---

# Luau Scripting

Write Luau that is typed, server-authoritative, cleanup-safe, and readable:
small framework-less modules, one bootstrap per side, validated remotes, and
event-driven code instead of polling loops.

## When to use

- Writing a new server, client, or shared Luau module.
- Reviewing or refactoring existing Luau for correctness, typing, or leaks.
- Adding or hardening a RemoteEvent / RemoteFunction boundary.
- Fixing connection, instance, or task leaks when players/objects are removed.
- Replacing polling loops with signals, or callback pyramids with Promises.
- Diagnosing performance problems: frame hitches, memory growth, excess work.
- Deciding where code belongs: server, client, or shared.

## Do NOT use

- Scaffolding a Rojo/Wally/Rokit project (use `roblox-project-setup`).
- Connecting an AI client to Studio via MCP (use `roblox-mcp-workflow`).
- Visual UI design, layout, or icon/asset creation.
- DataStore schema, session-locking, or migration design (use the datastore
  skill if available; this skill covers calling code, not storage design).
- Monetisation pricing or game-economy balancing decisions.
- Recommending Knit for new projects: Knit was archived in July 2024, so do
  not build new work on it. Flamework belongs to the roblox-ts (TypeScript)
  ecosystem, not plain Luau projects.

## Inputs

| Input | Why it matters | Default if unstated |
|---|---|---|
| Side: server, client, shared | Determines trust, available APIs, folder | Ask if ambiguous |
| Existing module/code | Match local style, naming, dependencies | Read before writing |
| Packages available | Trove/Promise/signal libraries must actually be installed | Check `wally.toml` / `Packages/` |
| Typing level in codebase | `--!strict` vs gradual adoption | New modules `--!strict` |
| Performance constraints | Player count, entity count, device targets | Ask; do not invent numbers |
| Remote contract | Arguments, return values, rate expectations | Define explicitly in shared types |

Never assume a package is installed. Check the project first; if Trove or a
Promise library is absent, either propose adding it via Wally or write plain
Luau that does not pretend the dependency exists.

## Core principles

1. **Server is authoritative.** Clients request; the server validates and
   decides. Anything a client sends can be forged by an exploiter.
2. **Types are documentation that checks itself.** Prefer `--!strict`, typed
   function signatures, and exported types for shared contracts.
3. **Clean up what you create.** Every connection, instance, and task has an
   owner and a teardown path (Trove or equivalent).
4. **Events over polling.** React to signals; do not spin `while true` loops
   checking state that an event could announce.
5. **Small modules, explicit bootstrap.** Framework-less modules with clear
   `Init`/`Start`-style entry points, wired from one bootstrap script per side.
6. **Fail loudly in development, safely in production.** Assert programmer
   errors; validate and reject bad client input without crashing the server.

## Architecture: server / client / shared

| Layer | Runs where | Contains | Never contains |
|---|---|---|---|
| Server | ServerScriptService | Authoritative state, validation, economy, persistence calls | Trust in client-sent values |
| Client | StarterPlayerScripts | Input, camera, local UI, effects, prediction visuals | Decisions other players depend on |
| Shared | ReplicatedStorage | Types, constants, pure helpers, remote definitions | Secrets, server-only logic |

Dependency direction: server and client may require shared; shared requires
neither. Server and client never require each other — they communicate through
remotes whose contract lives in shared.

### Framework-less modules + bootstrap

1. Each system is a ModuleScript returning a table (or class-like table) with
   a small public API.
2. A single server bootstrap requires server modules in a deliberate order,
   calls their init/start functions, and is the only auto-running server script
   besides deliberate entry points.
3. A single client bootstrap does the same for client controllers.
4. Modules do not `require` each other in cycles; shared state goes through a
   dedicated state module or explicit parameters.
5. Why not a framework: Knit is archived (July 2024) and should not be
   recommended for new projects. Flamework is for roblox-ts/TypeScript, so it
   is not a Luau answer. Plain modules plus bootstrap give the same structure
   without an unmaintained or wrong-language dependency.

## Workflow

### Step 1 — Locate the code and its side

1. Find the relevant folders/modules; read neighbouring code for style.
2. Decide server vs client vs shared using the architecture table.
3. Check `wally.toml`/`Packages/` for Trove, Promise, signal libraries.
4. Note the typing mode of nearby files (`--!strict`, `--!nonstrict`, none).

### Step 2 — Define the contract first

1. Write the public API: function names, argument types, return types.
2. For remotes, write the shared contract: event/function name, argument
   types in order, what the server returns or fires back, rate expectations.
3. Export shared types (`export type ...`) so both sides check against them.
4. Decide error behaviour: reject silently, return a failure value, or fire a
   correction event — never throw on client input.

### Step 3 — Write typed Luau

1. Start new modules with `--!strict`.
2. Type every public function parameter and return value.
3. Use Luau type features deliberately: unions, optionals (`T?`), table types,
   `typeof` where it prevents duplication.
4. Avoid `any` as a shortcut; if `any` is unavoidable at a boundary, convert
   to a checked type immediately after validation.
5. Prefer `local` variables, descriptive names, and early returns over deep
   nesting.
6. Use string interpolation and compound assignment where they improve clarity,
   consistent with the codebase style and StyLua formatting.

Illustrative module skeleton (synthetic names):

```lua
--!strict
-- src/server/CurrencyService.luau (synthetic example)
local Players = game:GetService("Players")

export type CurrencyService = {
	Init: (self: CurrencyService) -> (),
	GetBalance: (self: CurrencyService, player: Player) -> number,
}

local CurrencyService = {} :: CurrencyService
local balances: { [Player]: number } = {}

function CurrencyService:GetBalance(player: Player): number
	return balances[player] or 0
end

function CurrencyService:Init()
	Players.PlayerRemoving:Connect(function(player)
		balances[player] = nil
	end)
end

return CurrencyService
```

### Step 4 — Use services correctly

1. Get services once at the top: `local Players = game:GetService("Players")`.
2. Cache service references; do not call `game:GetService` inside hot loops.
3. Use the right service for the job (e.g. `RunService` for frame events,
   `CollectionService` for tagged instances, `TweenService` for tweens).
4. On the client, `Players.LocalPlayer` exists; on the server it does not —
   never write shared code that assumes either.
5. Wait for instances with `WaitForChild` where replication timing requires
   it, with a timeout where a hang would soft-lock the player.

### Step 5 — Harden every remote

Treat every remote argument as hostile. On the server, for each handler:

1. **Type-check** every argument (`typeof(x) == "number"`, etc.). Reject
   wrong types immediately.
2. **Range-check** numbers (finite, within sane min/max), string lengths,
   and table sizes. Reject `NaN` and infinities where they make no sense.
3. **Ownership-check**: the player may only act on their own character,
   inventory, plot, etc. Derive identity from the `player` parameter the
   engine provides, never from a client-sent user ID.
4. **State-check**: is this action legal right now (alive, in range, has the
   item, cooldown elapsed)? Recompute on the server; do not trust client
   claims about distance, currency, or timing.
5. **Rate-limit** per player so a spammed remote cannot flood the server;
   drop excess calls rather than queueing them.
6. Prefer RemoteEvents for fire-and-forget and server→client updates; use
   RemoteFunctions sparingly, knowing a client that never returns can yield
   the calling server thread — never let critical server flow depend on a
   client answering.
7. Never send secrets or other players' private data to a client "just in
   case"; replicate the minimum each client needs.

Synthetic validation sketch:

```lua
--!strict
-- Server handler: every argument is untrusted (synthetic example)
local function onBuyRequest(player: Player, itemId: unknown)
	if typeof(itemId) ~= "string" then
		return -- wrong type: drop silently
	end
	local item = Catalog[itemId] -- server-side catalog, not client data
	if not item then
		return -- unknown item
	end
	-- ownership, balance, cooldown checks happen here, on the server
end
```

### Step 6 — Cleanup with Trove (or equivalent)

1. Anything created per-player, per-character, per-object, or per-UI gets a
   Trove (or a clearly owned cleanup list if Trove is not installed).
2. Add connections, instances, and tasks to the trove as they are created:
   `trove:Add(connection)`, `trove:Add(instance)`, `trove:Add(function() ... end)`.
3. Destroy the trove on the matching teardown event: `PlayerRemoving`,
   character removal, object destruction, UI close.
4. Use `trove:Extend()` for nested lifetimes (player → character → tool).
5. Audit for leaks: connections to long-lived signals (`RunService.Heartbeat`,
   `Players.PlayerAdded`) from short-lived objects are the classic leak.
6. If Trove is not a project dependency, say so and either add it via Wally
   (with approval) or implement explicit disconnect/destroy bookkeeping.

### Step 7 — Async with Promises, events with signals

1. Use Promises for one-shot async results (DataStore calls, HTTP, loading):
   chain with `:andThen`, handle failure with `:catch`, always consider
   cancellation/timeout where the library supports it.
2. Do not block the main flow with bare `task.wait` chains when an event or
   Promise expresses the dependency directly.
3. Use signals (engine events, BindableEvents, or a signal library if
   installed) for "something happened" communication between modules.
4. **Signals, not polling:** replace `while true do task.wait() check end`
   with the event that announces the change (`Changed`, `GetPropertyChangedSignal`,
   `ChildAdded`, custom signals). Poll only when no event exists, at the
   slowest acceptable rate, and comment why.
5. Debounce/throttle high-frequency signals (input, touch, heartbeat work)
   instead of doing full work on every fire.

### Step 8 — Performance pass

1. Profile before optimising: use the MicroProfiler / developer console to
   find the actual hot spot; do not guess.
2. Cache lookups: services, `FindFirstChild` results, and repeated property
   reads outside loops.
3. Avoid per-frame allocations in hot paths (new tables/closures every
   Heartbeat for every player adds up).
4. Batch work: update UI on change, not every frame; replicate state changes,
   not continuous streams, where possible.
5. Mind instance counts and physics: anchored/decorative parts, collision
   groups, and streaming settings are design decisions with script impact —
   flag them rather than silently working around them.
6. Keep server work proportional to need: distance/interest checks before
   expensive per-player computation.
7. Re-profile after the change and report measured difference, or state that
   measurement was not possible. Never invent performance numbers.

### Step 9 — Avoid deprecated and dangerous APIs

Check code against current Roblox documentation; as a rule, avoid:

| Avoid | Prefer | Why |
|---|---|---|
| `wait()`, `spawn()`, `delay()` globals | `task.wait`, `task.spawn`, `task.delay` | Legacy globals are deprecated and less predictable |
| `Instance.new` with a parent argument | Create, set properties, then parent last | Parenting early triggers replication/events on half-built instances |
| `FindFirstChild` chains without nil checks | `WaitForChild` or checked lookups | Replication timing causes intermittent nil errors |
| Polling `while true` state checks | Signals / property-changed events | Wasted work, delayed reactions |
| Trusting client-sent positions/values | Server recomputation and sanity checks | Exploitable |
| `math.random` seeding hacks from old tutorials | `Random.new()` where appropriate | Modern, clearer randomness |
| Yielding server flow on RemoteFunction client replies | RemoteEvents + server state | A silent client must not stall the server |

If unsure whether an API is deprecated, verify in current docs rather than
asserting from memory, and say what was checked.

### Step 10 — Test and review

1. Run Selene and StyLua check; fix findings rather than suppressing them.
2. Type-check with luau-lsp; resolve `--!strict` errors, do not downgrade the
   file to silence them without a stated reason.
3. Playtest the happy path and the abuse path: wrong types, spammed remote,
   leaving mid-action, respawning, two players interacting.
4. Check cleanup: join/leave repeatedly and watch instance/connection counts.
5. Review the diff for: trust boundary, cleanup ownership, typing, polling,
   deprecated APIs, and accidental `print` spam left in production code.

## Decision tables

### Where should this run?

| Question | Answer → side |
|---|---|
| Must other players trust the result? | Yes → server |
| Is it only visual/input for one player? | Yes → client |
| Is it a type, constant, or pure function both sides need? | Shared |
| Does it contain secrets or economy rules? | Server only, never shared |
| Does it need `LocalPlayer`? | Client only |

### RemoteEvent vs RemoteFunction vs Bindable

| Need | Use |
|---|---|
| Client requests an action | RemoteEvent client→server, server validates |
| Server pushes state to clients | RemoteEvent server→client(s) |
| Client needs a one-off answer and can tolerate failure | RemoteFunction, with timeout/fallback thinking |
| Same-side module communication | Signal / BindableEvent, or direct function call |
| Continuous high-frequency updates | Reconsider: replicate state, throttle, or use attributes |

### Polling replacement

| Polling pattern | Event-driven replacement |
|---|---|
| Loop checking a value | `GetPropertyChangedSignal` / attribute changed signal |
| Loop checking children | `ChildAdded` / `ChildRemoved` |
| Loop checking player list | `Players.PlayerAdded` / `PlayerRemoving` |
| Loop checking distance every frame for all players | Heartbeat with throttling + early distance cull, or touch/zone events |
| Loop waiting for a flag | Promise or signal fired when the flag is set |

## Scoring rubric (100 points)

| Criterion | Points | Full marks look like |
|---|---:|---|
| Correct side / trust boundary | 20 | Server authoritative; no secrets replicated |
| Remote validation | 20 | Type, range, ownership, state, rate checks on every handler |
| Typing | 15 | `--!strict`, typed public API, shared contract types, no lazy `any` |
| Cleanup | 15 | Trove/owned teardown for connections, instances, tasks |
| Event-driven design | 10 | Signals/Promises; no unjustified polling |
| Module structure | 10 | Small modules, explicit bootstrap, no require cycles |
| Performance | 5 | Cached lookups, no hot-path waste, profiled not guessed |
| Modern APIs & hygiene | 5 | No deprecated globals; lint/format/type checks clean |
| **Total** | **100** | |

## Output templates

### Short output

```markdown
## <Module/feature> — <server|client|shared>
- API: <functions + types>
- Remotes: <contract + validation summary>
- Cleanup: <trove owner + teardown event>
- Checks: selene ✅ / stylua ✅ / types ✅ / playtest: <what was tried>
- Risks: <unverified or known limits>
```

### Full output

```markdown
## Luau change: <name>

### Placement and rationale
- Side: ... because ...
- Files created/changed: ...

### Contract
- Public API (typed): ...
- Remote contract (shared types): ...
- Validation performed on server: type / range / ownership / state / rate

### Implementation notes
- Cleanup ownership: ...
- Async/events used (Promise/signal), polling avoided: ...
- Performance considerations: ...

### Verification
- Selene / StyLua / luau-lsp results: ...
- Playtest scenarios tried (happy + abuse): ...
- Not verified: ...

### Rubric score
- <criterion>: x/points ... Total: xx/100

### Follow-ups
1. ...
```

## Worked examples (synthetic)

### Good example — synthetic

> **Synthetic example.** "ShopService" (fictional) lives on the server with a
> shared `ShopTypes` module defining the buy request. The client fires a
> RemoteEvent with only an item ID string. The server type-checks the ID,
> looks the price up in its own catalog, checks the player's server-side
> balance and a per-player cooldown, then deducts and grants. Per-player
> connections go into a Trove destroyed on `PlayerRemoving`. The module is
> `--!strict`, bootstrapped from the server init script, and the report lists
> abuse cases playtested: forged item ID, spammed remote, insufficient funds.
> **Why it is good:** server authority, minimal client trust, typed contract,
> owned cleanup, verified abuse paths.

### Bad example — synthetic

> **Synthetic example.** A client script decides the price, fires
> `BuyRemote:FireServer(itemName, price, playerUserId)`, and the server
> handler trusts all three values, deducts `price`, and grants the item. A
> `while true do task.wait() end` loop polls the balance for the UI, a
> Heartbeat connection is created per purchase and never disconnected, and
> the code uses global `wait()` with no types.
> **Why it is bad:** exploitable trust, polling instead of signals, leaked
> connections, deprecated API, untyped boundary.

## Failure modes

| Failure | Symptom | Fix |
|---|---|---|
| Exploiter buys for free | Server trusted client price/amount | Server-side catalog and balance; validate everything |
| Memory grows over session | Connections/instances never cleaned | Trove per lifetime; audit long-lived signal connections |
| Intermittent nil errors | Instance not yet replicated | `WaitForChild` with timeout; check before use |
| Server thread stalls | Yielding on client RemoteFunction reply | RemoteEvents; never block critical flow on clients |
| UI lags / frame hitches | Per-frame polling and allocations | Signals, change-only updates, cache lookups, profile |
| Type errors ignored | File downgraded from `--!strict` to silence errors | Fix types; convert `any` at boundaries after validation |
| Require cycle errors | Modules requiring each other | Extract shared state/types; bootstrap wires dependencies |
| Duplicate handlers after respawn | Connections re-created, old ones alive | Character-scoped Trove destroyed on removal |

## Copyable prompt snippets

```text
Write a server Luau module for <feature>. --!strict, typed public API,
shared contract types in ReplicatedStorage. The client may only send
<minimal arguments>; validate type, range, ownership, state, and rate
on the server. Use Trove for per-player cleanup. No polling, no
deprecated globals (task.* only). Show the bootstrap wiring and list
abuse cases to playtest.
```

```text
Review this Luau module against: trust boundary, remote validation,
typing, cleanup leaks, polling vs signals, deprecated APIs, and hot-path
allocations. Score it out of 100 with the rubric and give fixes in
priority order. Do not rewrite working code without explaining why.
```

```text
This script leaks / lags. First identify the likely cause from the code
(connections, instances, loops), state how to confirm it in the developer
console or MicroProfiler, then propose the smallest fix.
```

## Metrics

- Remote handlers with full validation: count validated / count total.
- Modules at `--!strict`: count strict / count total.
- Polling loops remaining: count, each with a written justification or a fix.
- Leak check: instance/connection counts before vs after join-leave cycles.
- Lint/format/type check status in CI: green or red, per check.
- Frame time / memory: measured values from profiling, with method stated —
  never estimated numbers presented as measurements.

## Tools

- luau-lsp — type checking and editor diagnostics.
- Selene — linting with the Roblox standard library.
- StyLua — formatting (`stylua --check` in CI).
- Rojo — syncing modules into Studio for playtesting.
- Trove, Promise, signal libraries — only if present in `Packages/` via Wally.
- Roblox developer console and MicroProfiler — runtime and performance checks.

## Guardrails

- Never trust client-sent values for economy, damage, ownership, or identity.
- Never recommend Knit for new projects (archived July 2024); never present
  Flamework as a Luau framework (it is roblox-ts).
- Never assume a package is installed; check the project first.
- Never silence type/lint errors by downgrading strictness without stating why.
- Do not leave debug `print` spam or test backdoors in production code.
- Do not invent performance numbers, player counts, or API behaviour.
- Keep secrets and server logic out of replicated folders.

## Quality checklist

- [ ] Correct side chosen; shared contains no secrets or server logic.
- [ ] New modules `--!strict`; public API and remote contract typed.
- [ ] Every remote handler validates type, range, ownership, state, rate.
- [ ] Identity derived from the engine-provided player, not client data.
- [ ] Cleanup owned (Trove or equivalent) with a real teardown event.
- [ ] Signals/Promises used; any polling justified in a comment.
- [ ] No deprecated globals; `task.*` used; instances parented last.
- [ ] Services cached; hot paths free of repeated lookups/allocations.
- [ ] Selene, StyLua check, and type check pass.
- [ ] Happy path and abuse path playtested, or marked unverified.

## Ask-first intake

1. Server, client, or shared — and what should each side be trusted with?
2. Is there existing code/style to match? Where does it live?
3. Which packages are installed (Trove, Promise, signals)? Check, don't guess.
4. What exactly may the client send, and what must the server recompute?
5. What is the lifetime of this object/player/UI, and what ends it?
6. Any known performance constraints (player/entity counts, devices)?
7. Typing expectations: strict everywhere, or gradual?

## Edge cases

- **Player leaves mid-action:** handlers and Promises must tolerate the player
  (and character) disappearing between request and completion.
- **Respawn:** character-scoped connections and state reset cleanly; player-
  scoped state survives.
- **Two players, same object:** server arbitrates; first valid claim wins,
  the other gets a clean rejection, not a duplicated grant.
- **Remote spam:** rate limiting drops excess; no unbounded queues or yields.
- **NaN / infinity / huge numbers:** range checks reject non-finite values.
- **Client never replies:** server flow must not depend on RemoteFunction
  returns from clients.
- **Studio vs live differences:** test with multiple players (Studio test
  sessions) before trusting multiplayer logic.

## Handoffs

- Project scaffolding, Rojo/Wally/Rokit setup → `roblox-project-setup`.
- AI client connected to Studio → `roblox-mcp-workflow`.
- Player-data storage design → the datastore skill, if available.
- Deep exploit/economy audit → the anti-exploit skill, if available.
- UI structure and visuals → the UI skill, if available.

## Install

Place this skill where your agent loads skills from, for example:

```text
skills/luau-scripting/SKILL.md
```

Invoke by name or with a trigger phrase such as "write a Luau module".
No other files are required; the skill is self-contained.

## FAQ

**Should I use Knit?**
Not for new projects — Knit was archived in July 2024. Use framework-less
modules with an explicit bootstrap per side instead.

**What about Flamework?**
Flamework is part of the roblox-ts (TypeScript) ecosystem. It is a valid
choice only if the project is deliberately TypeScript-based, not plain Luau.

**RemoteFunction or RemoteEvent for purchases?**
RemoteEvent with server validation, plus a server→client result event. Never
let server flow yield waiting for a client to answer a RemoteFunction.

**Is `--!strict` worth it on a small game?**
Yes for new modules: typed contracts catch remote/API misuse at edit time.
Adopt gradually in legacy files rather than in one risky sweep.

**Trove or manual disconnects?**
Trove if it is already a dependency; otherwise explicit bookkeeping with a
clear owner. The sin is unowned cleanup, not the specific library.

**When is polling acceptable?**
When no event announces the change. Poll slowly, cull early, and comment why
no signal exists — then re-check that claim when APIs change.

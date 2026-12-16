---
name: roblox-testing-and-ci
description: "Use when adding tests or CI to a Roblox project: TestEZ and Jest-Lua specs, Lune for engine-free logic, run-in-roblox, Selene and StyLua gates, luau-lsp with a Rojo sourcemap, GitHub Actions that build a place, and what to test versus what to playtest."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox testing and CI

## When to use

- A bug came back after being fixed.
- You want a pull request gate before anything ships.
- Economy or inventory maths keeps breaking.
- A migration needs proving before it touches live data.
- You have no test story beyond "I played it once".

## Three layers

| Layer | Runs in | Catches | Speed |
|---|---|---|---|
| Static | CI, no engine | Syntax, types, lint, format, missing modules | Seconds |
| Unit | TestEZ in Studio, or Lune for pure modules | Rules: economy, validators, migrations | Minutes |
| Playtest | Studio, by hand or MCP | Replication, permissions, touch, camera, timing | Slow |

The mistake is skipping the first two and calling the third "testing".

## Static gate

```bash
rojo sourcemap default.project.json -o sourcemap.json
selene src
stylua --check src
luau-lsp analyze --sourcemap=sourcemap.json src
rojo build default.project.json -o build.rbxlx
```

- `selene` catches unknown globals, shadowing and banned calls if you configure
  the standard library as Roblox.
- `stylua --check` fails on formatting drift, which keeps diffs readable.
- `luau-lsp analyze` needs the sourcemap. Regenerate it after adding files.
- `rojo build` proves the project actually assembles into a place.

This is the cheapest CI you can write and it catches most AI-generated
mistakes: invented globals, missing requires, type mismatches.

## Unit tests with TestEZ

TestEZ runs inside Roblox, usually from a `__tests__` folder.

```lua
-- src/shared/__tests__/Economy.spec.lua
return function()
	local Economy = require(script.Parent.Parent.Economy)

	describe("validateAmount", function()
		it("rejects negative amounts", function()
			expect(Economy.validateAmount(-1)).to.equal(false)
		end)

		it("rejects fractions", function()
			expect(Economy.validateAmount(1.5)).to.equal(false)
		end)

		it("accepts a positive integer", function()
			expect(Economy.validateAmount(5)).to.equal(true)
		end)
	end)
end
```

What earns a test:
- Currency and inventory arithmetic, including zero and overflow.
- Validators: the function deciding whether a remote payload is legal.
- Quest and trade state transitions: can the same reward be granted twice?
- Save migrations: old shape in, new shape out.
- Anything with a rule you had to think about.

What does not: whether a part looks right, whether a button is reachable,
whether the game is fun. Those are playtests.

## Lune for engine-free logic

Lune is a standalone Luau runtime. Any module that does not require `game` can
run in CI, with no Studio.

```lua
-- tests/run.lua, execute with: lune run tests/run
local Config = require("../src/shared/Config")

assert(Config.coinsToWin > 0, "coinsToWin must be positive")
assert(Config.saveIntervalSeconds >= 30, "autosave under 30s risks DataStore limits")
print("config ok")
```

Keep the boundary honest. A module that touches `game`, `workspace` or
`Instance` cannot run in Lune, so do not pretend it can.

## run-in-roblox

`run-in-roblox` launches a real Roblox Studio client, loads a place and runs a
script inside it. Use it when the test needs the engine: replication, physics,
DataStore behaviour against a test store.

It is slower and more fragile than Lune. Run it on a schedule or before a
release, not on every commit.

## CI workflow

`templates/github/ci.yml` builds, lints, formats, type-checks and uploads the
place artifact. The shape:

```yaml
- uses: CompeyDev/setup-rokit@v0.1.2
- run: rokit install
- run: wally install
- run: selene src
- run: stylua --check src
- run: rojo sourcemap default.project.json -o sourcemap.json
- run: luau-lsp analyze --sourcemap=sourcemap.json src
- run: rojo build default.project.json -o build.rbxlx
```

Rules for CI in a Roblox repo:
- Pin tool versions with Rokit. "Latest" breaks builds on a Tuesday.
- Commit the sourcemap or generate it in CI, never rely on a stale one.
- Upload the `.rbxlx` as an artifact so a human can inspect the build.
- Never let CI publish to live. Publishing is a separate, approved job.
- Run the Luau syntax check on example projects too; a broken snippet in docs
  is still a broken build.

## Writing the test before the fix

For a bug:
1. Write a failing test that reproduces the rule, not the symptom.
2. Confirm it fails for the reason you think.
3. Fix.
4. Confirm it passes and nothing else broke.

This is the only reliable way to know a fix is a fix. "It seems fine now" is
how the same bug ships three times.

## Decision table

| Question | Layer |
|---|---|
| Does it compile and type-check? | Static |
| Does the economy allow negative coins? | Unit |
| Does a remote accept a forged payload? | Unit for the validator, playtest for the wiring |
| Does data survive a rejoin? | Playtest against a test store |
| Does it work on a phone? | Playtest on the device preset |
| Is it fun? | Human playtest, no automation |

## Failure modes

- Tests that only cover the happy path.
- A test suite nobody runs because it needs a human to click.
- Mocks that behave nothing like the real service.
- Sourcemap stale, so type errors are noise and get ignored.
- CI green on a build that was never played.
- Publishing from CI without approval.
- Testing balance numbers instead of rules.

## Checklist

- [ ] Static gate passes locally before push
- [ ] Every validator has a unit test
- [ ] Economy arithmetic tested with zero, negative and overflow
- [ ] Migration tested with an old payload
- [ ] Playtest script written with a pass condition
- [ ] One cheat attempt included in the playtest
- [ ] CI uploads the place artifact
- [ ] Publishing is manual and approved

## Handoffs

- Remote validators: `anti-exploit-security`, `luau-scripting`.
- Data migrations: `datastore-profileservice`.
- Release automation: `roblox-open-cloud-automation`.

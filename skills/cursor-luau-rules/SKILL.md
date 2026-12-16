---
name: cursor-luau-rules
description: "Use when setting up Cursor (or Claude Code/other agents) for Roblox Luau development: .cursor/rules/*.mdc files, CLAUDE.md/AGENTS.md, feeding project context, Studio MCP quick connect, Rojo sync workflow, prompt patterns, reviewing AI-generated Luau, deprecated-API guardrails, and agent-friendly repo structure. Trigger on: Cursor rules, .mdc, CLAUDE.md, AGENTS.md, Rojo, Studio MCP, AI coding Luau."
license: MIT
---

# Cursor Rules & Agent Setup for Roblox Luau

Make AI coding tools write Luau that fits your project: server-authoritative,
typed where it helps, synced through Rojo, and reviewed like any other
contributor's code — not pasted blindly into Studio.

> Tool UIs, MCP setup steps, and API deprecations change. Verify menu
> names and connection steps against current Cursor, Roblox Studio, and
> Rojo documentation when you set up; this skill gives structure and
> guardrails, not screenshots. No productivity statistics are claimed.

## When to use

- Setting up a new Roblox repo for Cursor / Claude Code / similar agents.
- AI keeps writing deprecated APIs, client-trusting code, or wrong style.
- Connecting Studio MCP so an agent can inspect (not blindly mutate) a place.
- Adopting Rojo so code lives in git and syncs into Studio.
- Writing prompt patterns and review checklists for AI-generated Luau.

## Do NOT use

- To let an agent publish, monetize, or moderate without human approval.
- As a substitute for reading generated code. Rules reduce errors; they
  do not eliminate review.
- To copy another project's rules/repo wholesale if its licence does not
  allow it. Write your own from the templates here.
- For non-Roblox Lua (different APIs, no DataModel, no replication).

## Inputs to collect first

1. Editor/agent stack: Cursor, Claude Code, other; versions if known.
2. Sync method: Rojo (recommended), Studio-only, or other. Git host.
3. Project shape: places, packages (Wally?), toolchain manager (Rokit?).
4. Luau strictness: `--!strict` everywhere, new files only, or gradual.
5. Architecture: services/controllers, Knit-like framework, or plain modules.
6. Networking: RemoteEvents/Functions layout, any networking library.
7. Data layer: profile/session-locking approach (name it; details live
   in the datastore skill).
8. Style: naming, file layout, comment density, test approach.
9. Hard rules: things AI must never do (publish, delete data, invent IDs).

## Repo structure for agents

Agents do better when the tree explains itself. Suggested layout:

```text
my-game/
  CLAUDE.md                  # agent instructions (also read by some tools)
  AGENTS.md                  # same content or pointer, for other agents
  .cursor/
    rules/
      roblox-luau.mdc        # always-on Luau rules
      server-code.mdc        # glob-scoped: src/server/**
      client-code.mdc        # glob-scoped: src/client/**
      ui.mdc                 # glob-scoped: src/client/ui/**
  default.project.json       # Rojo project (see templates)
  rokit.toml                 # pinned tools: rojo, wally, stylua, selene…
  wally.toml                 # packages (if used)
  src/
    server/                  # ServerScriptService code
    client/                  # StarterPlayerScripts code
    shared/                  # ReplicatedStorage modules
    ui/                      # interface code/components
  docs/
    architecture.md          # services, remotes, data flow (agent context)
    decisions/               # decision log entries
  tests/                     # unit tests if the project has them
```

Rules of thumb:
- One module per file, file name = module name, `init.luau` for folders
  that act as a module (Rojo convention).
- Shared code must not require server-only or client-only services.
- A short `docs/architecture.md` is the highest-value context file:
  services list, remote list, data schema, "where things live".

## Cursor rules: `.cursor/rules/*.mdc`

Cursor project rules live in `.cursor/rules/` as `.mdc` files with
frontmatter controlling when they apply. Verify current frontmatter
fields in Cursor docs; the common shape is:

```mdc
---
description: Roblox Luau core rules
globs: ["**/*.luau", "**/*.lua"]
alwaysApply: true
---
# Rules here, in plain imperative sentences.
```

Design principles:
- **Small and specific beats long and vague.** "Never trust client-sent
  currency amounts; validate on server" outperforms "write secure code".
- Split by scope: core Luau (always), server, client, UI, tests.
  Glob-scope the scoped ones so context stays lean.
- Include 1–2 tiny good/bad examples per rule that AI often breaks.
- State deprecated APIs explicitly (see guardrails below).
- Version rules in git; review rule changes like code changes.

A ready-to-edit rule file ships in `templates/cursor-rules/roblox-luau.mdc`.

## CLAUDE.md / AGENTS.md

One canonical instruction file, mirrored or pointed to by the other so
tools do not diverge. Keep it under a few hundred lines; link to docs.

Must contain:
1. Project summary: genre, places, architecture in 5 lines.
2. Commands: install tools, sync (Rojo serve), lint/format, test, build.
3. Layout map: where server/client/shared/UI code lives.
4. Hard rules: server authority, no invented asset/product IDs, no
   publishing, no deleting data, ask before schema changes.
5. Style + typing expectations; deprecated API list pointer.
6. How to verify work: what to run, what to playtest, what to report.
7. Known traps: project-specific gotchas (remote names, init order).

Template: `templates/CLAUDE.md` in this pack. AGENTS.md can be a short
file saying "Follow CLAUDE.md" plus tool-specific notes, if your tools
read it that way — verify per tool.

## Context feeding

Agents write better code with the right files in context, and worse
with everything dumped in.

- Always: CLAUDE.md/AGENTS.md, architecture doc, the module being edited,
  its callers, and the type definitions it uses.
- For a new service: an existing similar service as the pattern example.
- For remotes: the remotes registry/module, never a guessed remote name.
- For data: schema definition file; never invent fields.
- Exclude: generated files, package internals (`Packages/`), large
  place files, secrets. Use ignore files your tool supports
  (e.g. `.cursorignore` / `.gitignore`) and verify current behaviour.
- Summarize long docs into `docs/` notes instead of pasting wikis.
- Refresh context after big refactors; stale architecture docs actively
  mislead agents. Date the architecture doc.

## Studio MCP in Cursor (quick connect, concept level)

Roblox Studio offers an MCP (Model Context Protocol) server so tools
like Cursor can inspect a place — scripts, hierarchy, properties —
through Studio itself. Exact enablement steps change; follow the
current Studio/Cursor documentation. The safe workflow:

1. In Studio, enable the MCP server option in settings (current docs
   name the exact toggle) and note the connection details it shows.
2. In Cursor, add the MCP server in its MCP settings using those
   details; confirm the server shows as connected with its tools listed.
3. Start read-only: ask the agent to list services, find a script,
   summarize the hierarchy. Verify answers against Studio yourself.
4. Only then allow edits, one small change at a time, with Studio's
   undo/version history as your safety net. Save a place version first.
5. Never connect MCP to a live/production place you cannot afford to
   mutate; use a test place/copy for agent experiments.
6. Disconnect when done if the session is shared; treat MCP access as
   edit access to the place, because it is.

Guardrails: MCP inspection ≠ truth about runtime behaviour; playtest
still decides. If MCP and Rojo both manage scripts, pick one writer
per file — Rojo for code in git, MCP for inspection/place structure.

## Rojo sync workflow

Rojo maps files on disk to the DataModel and syncs them into Studio;
code review and history happen in git.

1. Pin tools with Rokit (`rokit.toml` template): rojo, plus formatter/
   linter (StyLua/Selene) and Wally if used. Everyone installs same versions.
2. `default.project.json` maps `src/server` → ServerScriptService,
   `src/client` → StarterPlayerScripts, `src/shared` → ReplicatedStorage,
   etc. (template provided; adapt names to your tree).
3. Run `rojo serve`, connect from the Studio Rojo plugin, confirm sync.
4. Edit code in Cursor; watch it appear in Studio; playtest in Studio.
5. Commit code + project file together. Build place files with
   `rojo build` only if your pipeline needs them; do not hand-edit
   synced scripts in Studio or the next sync overwrites/conflicts.
6. Assets/models built in Studio: decide what Rojo manages vs what
   lives in the place; document it in architecture.md so agents know
   which files are source of truth.

## Prompt patterns that work

```text
Context: read CLAUDE.md and docs/architecture.md.
Task: add a server service <X> following the pattern of <existing service>.
Constraints: server-authoritative; reuse remote <name>; no new packages;
--!strict; validate all client input (type, range, rate).
Output: files changed, how to playtest, risks. Do not publish anything.
```

```text
Review this diff as a sceptical Luau reviewer. Check: client trust,
deprecated APIs, DataStore safety, remote validation, cleanup of
connections/instances, typing holes. List findings by severity.
```

```text
Explain where <feature> lives: files, remotes, data fields. Cite file
paths. If something does not exist, say so — do not invent it.
```

Pattern rules: name the pattern file to imitate, name constraints,
name the verification step, forbid publishing/inventing IDs, ask for
a file list. Vague prompts ("make a shop") produce vague, unsafe code.

## Reviewing AI-generated Luau

Treat AI output as a junior contributor's PR:

- [ ] Read every line; delete code you do not understand.
- [ ] Server authority: currency, damage, inventory, purchases decided
      on server; client sends intent, not results.
- [ ] Remote validation: argument types, ranges, ownership, rate limits,
      distance checks where relevant.
- [ ] No invented APIs, asset IDs, product IDs, remote names, or fields.
      Verify each against the project/Creator Hub docs.
- [ ] Deprecated APIs absent (list below); modern replacements used.
- [ ] Connections cleaned up; instances destroyed; no memory leaks via
      tables keyed by players who left.
- [ ] DataStore: session locking respected, no direct writes bypassing
      the profile layer, schema changes flagged for migration.
- [ ] Error handling: pcall around DataStore/teleport/purchase calls,
      with player-facing fallback, not silent failure.
- [ ] Typing: `--!strict` passes or holes are explicit and justified.
- [ ] Playtested: fresh account, phone viewport, exploit-minded inputs
      (spam remote, impossible values) via a test script where safe.

## Deprecated-API guardrails

Put this list in your rules file; verify against current Creator Hub
docs, as deprecations evolve. Common traps AI falls into:

| Avoid (deprecated/legacy) | Prefer |
|---|---|
| `wait()`, `spawn()`, `delay()` globals | `task.wait()`, `task.spawn()`, `task.delay()` |
| `Instance.new` + set Parent last is fine; parenting first then many props | create, set properties, parent last |
| `FindFirstChild` chains without nil handling | `WaitForChild` where replication timing matters, with timeout thought |
| `BodyVelocity`/`BodyGyro` etc. legacy movers | constraint-based movers (`LinearVelocity`, `AlignOrientation`, …) |
| `Humanoid:LoadAnimation` legacy patterns | `Animator:LoadAnimation` |
| `game:GetService("Players").LocalPlayer` on server | client-only; guard by RunService context |
| `math.random` unseeded for gameplay-critical rolls | `Random.new()` with explicit handling; server-side rolls |
| String-based `require(assetId)` | module requires in repo / Wally packages |
| `RemoteFunction` for client→server actions needing trust | RemoteEvent + server validation; functions only where return is safe |

Also forbid: `getfenv`/`setfenv` hacks, `loadstring` of untrusted code,
and any "admin script" patterns copied from toolbox models.

## Workflow

1. **Scaffold**: repo layout, CLAUDE.md/AGENTS.md, .cursor/rules, Rojo.
2. **Pin tools** (Rokit), install, verify `rojo serve` syncs a test edit.
3. **Write architecture.md** from the real project, dated.
4. **Connect Studio MCP** read-only; verify inspection accuracy.
5. **Pilot task**: one small feature via prompt pattern; review with checklist.
6. **Tighten rules** from every mistake the pilot made; commit rule changes.
7. **Scale**: larger tasks, still one reviewable diff at a time.
8. **Maintain**: update rules/docs when architecture or APIs change.

## Decision tables

### Rojo vs Studio-only vs MCP edits
| Need | Use |
|---|---|
| Code history, review, team collaboration | Rojo + git |
| Inspect place hierarchy/scripts from agent | Studio MCP (read first) |
| Level building, visual layout | Studio by hand |
| Agent edits a script | Edit file on disk, sync via Rojo |
| Quick throwaway prototype | Studio-only is fine; migrate before it grows |

### How much autonomy?
| Task | Autonomy |
|---|---|
| Explain/find code, draft docs | High; verify citations |
| New module following existing pattern | Medium; full review + playtest |
| Economy, DataStore schema, remotes | Low; human designs, AI drafts, human approves |
| Publishing, monetization, moderation actions | None without explicit human approval |

## 100-point rubric

| Area | Points | Full marks look like |
|---|---:|---|
| Rules files | 20 | Scoped .mdc rules, specific, with examples, in git |
| CLAUDE/AGENTS.md | 15 | Commands, layout, hard rules, verification steps |
| Context hygiene | 15 | Architecture doc current; ignores set; no secrets |
| Rojo workflow | 15 | Pinned tools, sync verified, one writer per file |
| MCP safety | 10 | Read-first, test place, version saved before edits |
| Prompt patterns | 10 | Pattern file + constraints + verification named |
| Review discipline | 15 | Checklist applied; playtest incl. hostile inputs |
| **Total** | **100** | Team-ready ≥80; review discipline never zero |

## Templates

### Short template (.mdc rule skeleton)
```mdc
---
description: <scope> rules
globs: ["src/<scope>/**/*.luau"]
alwaysApply: false
---
- Server decides currency/damage/inventory. Client sends intent only.
- Validate every remote argument: type, range, ownership, rate.
- Use task.* not wait/spawn/delay. No deprecated APIs (see CLAUDE.md).
- Never invent IDs, remotes, or data fields. Ask if missing.
- --!strict on new files; type public function signatures.
```

### Full template
Use the pack templates, then customize:
- `templates/cursor-rules/roblox-luau.mdc` — core always-on rules.
- `templates/CLAUDE.md` — project instruction file (mirror to AGENTS.md).
- `templates/default.project.json` — Rojo mapping for src/ layout.
- `templates/rokit.toml` — pinned toolchain.
- `templates/wally.toml` — packages manifest skeleton.
Fill every `<placeholder>`, delete sections you do not use, and date
the architecture notes. An uncustomized template misleads agents.

## Synthetic examples (labelled, invented for illustration)

### Example A — SYNTHETIC: rules fix a recurring bug
An agent kept granting coins from a client remote argument. Team added
to server rules: "Remote handlers never accept amounts; compute rewards
server-side from game state" plus a bad/good snippet. Next three
features computed rewards on the server; review checklist caught the
fourth. Lesson recorded in decision log; rule kept short and specific.

### Example B — SYNTHETIC: MCP inspection before refactor
Before renaming a remote, the agent used Studio MCP (read-only) to list
scripts referencing it in the test place, cross-checked against grep
in the repo, and found one Studio-only script Rojo did not manage.
Team moved that script into the repo first, then renamed safely.

Both examples are invented illustrations of workflow, not real events.

## Metrics

Track your own process, not invented productivity claims: review
findings per AI diff by category (client trust, deprecated API,
invented ID), lint/type errors caught pre-commit, playtest bugs traced
to generated code, and rule changes made from real mistakes. A falling
repeat-mistake count means the rules are working.

## Failure modes

- **Rules as essay**: 500 vague lines agents ignore. Fix: short, scoped,
  imperative, examples.
- **Two writers**: Rojo and hand-edits/MCP fight over the same script.
- **Stale architecture doc**: agent confidently builds on old design.
- **Invented IDs/APIs**: plausible-looking, completely fake. Verify all.
- **Client-trust by default**: AI optimizes for "works", not "safe".
- **Context dump**: whole repo pasted; signal drowned. Curate files.
- **Unreviewed merges**: "the AI wrote it" is not a review status.
- **Secrets in repo/context**: keys in CLAUDE.md or committed .env files.

## Prompt snippets

See Prompt patterns above; keep a team snippet library in docs/ and
prune prompts that produce unsafe output.

## Tools

- Cursor (rules, MCP settings) or Claude Code / other agents.
- Roblox Studio + Rojo plugin; Studio MCP server (current docs).
- Rokit for pinned tools; Wally for packages; StyLua/Selene for
  format/lint; Luau type checking (`--!strict`, luau-lsp where used).
- Git for code, rules, and docs — one history for all three.

## Guardrails

- Human approves publishing, monetization, data-schema changes, bans.
- No secrets in rules, docs, prompts, or repo. Rotate any that leak.
- MCP = edit access: test places first, save versions, read-first.
- Verify APIs/IDs against project + current Creator Hub documentation.
- Respect licences of code the agent suggests; do not paste proprietary
  code from other games into prompts or repos.
- Keep rules/docs dated and reviewed; stale guidance is a bug.

## Checklist

- [ ] CLAUDE.md + AGENTS.md present, consistent, customized
- [ ] .cursor/rules scoped (.mdc), specific, committed
- [ ] Architecture doc current and dated
- [ ] Rojo sync verified; tools pinned in rokit.toml
- [ ] Studio MCP connected read-first on a test place
- [ ] Deprecated-API list in rules; lint/format configured
- [ ] Prompt patterns + review checklist in docs/
- [ ] Ignore files exclude generated/packages/secrets
- [ ] Pilot task reviewed; rules tightened from mistakes

## Ask first

- Before agent edits outside the agreed folders or place.
- Before schema, remote-protocol, or economy changes.
- Before adding packages or changing pinned tool versions.
- Before any publish/monetization/moderation action — always.
- If MCP and repo disagree about what exists.

## Edge cases

- **Studio-only legacy place**: migrate scripts to Rojo incrementally,
  one system at a time; do not big-bang a live game.
- **Multiple places**: one repo, per-place project files or folders;
  shared code in `src/shared`, place-specific code separated.
- **Team with mixed editors**: CLAUDE.md/AGENTS.md is the common
  denominator; editor rules mirror it, never contradict it.
- **No Wally/Rokit yet**: adopt Rokit first (pin Rojo), packages later.

## Handoffs

- To datastore skill: schema file + profile layer rules for agents.
- To security skill: remote inventory + validation checklist.
- To publishing checklist: who may publish (humans only) + version flow.
- To game-loop-design: architecture doc sections agents must not redesign.

## Install

Copy this folder into your skills directory, e.g.
`.claude/skills/cursor-luau-rules/SKILL.md`, and copy the pack
`templates/` files into your game repo root, customizing placeholders.

## FAQ

**Cursor rules or CLAUDE.md — which matters more?** Both: rules scope
behaviour per file type in Cursor; CLAUDE/AGENTS.md carries project
truth for every tool. Keep them consistent.
**Can the agent just edit in Studio via MCP?** It can, but git+Rojo
gives history and review. Use MCP mainly to inspect; edit files.
**Rules keep being ignored. Why?** Too long, too vague, wrong scope,
or contradicted by context files. Shorten, add examples, glob-scope.
**Strict typing everywhere?** New files yes; migrate old files when
touched. A typed boundary beats an untyped everything.

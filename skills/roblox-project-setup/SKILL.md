---
name: roblox-project-setup
description: "Set up a filesystem-first Roblox project with Rojo, Wally, Rokit, Selene, StyLua, and luau-lsp. Use when the user says 'set up a Roblox project', 'Rojo project', 'default.project.json', 'sync Studio with VS Code', 'pin Roblox tools', 'Wally packages', 'lint Luau', or 'CI for my Roblox game'. Do not use for writing gameplay logic, DataStore design, UI design, or publishing checklists."
license: MIT
---

# Roblox Project Setup

Build a Roblox project where the filesystem is the source of truth, Studio is a
synced view, and every tool version is pinned so a teammate (or a future you)
can clone, install, sync, lint, format, type-check, and build without guessing.

## When to use

- Starting a new Roblox experience and wanting code in Git from day one.
- Migrating an existing place out of Studio-only scripts into files on disk.
- Adding Rojo live sync so an external editor (VS Code, Cursor, etc.) is primary.
- Pinning Rojo, Wally, Selene, StyLua, or luau-lsp so versions do not drift.
- Adding Wally dependencies and mapping them into the place correctly.
- Setting up lint, format, and type checks locally and in CI.
- Diagnosing why Rojo sync, Wally install, or a build produces a broken place.

## Do NOT use

- Writing or reviewing gameplay systems, combat, economy, or game loops.
- Designing DataStore schemas or player-data migration strategy.
- Designing UI screens, icons, or 3D assets.
- Choosing monetisation, game passes, or developer products.
- Publishing, moderation, or launch-readiness decisions.
- Setting up the Studio MCP server (use `roblox-mcp-workflow` for that).
- Writing Luau modules once the project exists (use `luau-scripting`).

## Inputs

Collect or confirm before writing files. Ask first if any item is unknown and
would change the layout.

| Input | Why it matters | Default if unstated |
|---|---|---|
| Project / place name | Names the `.rbxl`, the Rojo tree root, and docs | Ask; do not invent a brand name |
| New place or existing place | Existing places need a migration path, not a blank tree | Assume new only if user says so |
| Editor | VS Code / Cursor affect extension and luau-lsp config | VS Code-compatible config |
| Team size | Solo vs team changes CI strictness and branch rules | Solo, CI still recommended |
| Packages needed | Wally dependencies must be named, not guessed | None until requested |
| Server/client/shared split | Drives folder layout and Rojo mapping | Standard split below |
| CI host | GitHub Actions syntax differs from other hosts | GitHub Actions |
| Windows, macOS, or Linux | Install commands and paths differ | State the assumed OS |

Never invent package names, versions, place IDs, universe IDs, or team names.
If a version must be pinned and the current version is unknown, say so and
tell the user how to check (`rokit list`, tool `--version`) instead of guessing.

## Core principles

1. **Filesystem is the source of truth.** Code lives in `.luau` files in Git.
   Studio reflects the files through Rojo; it is not where code is authored.
2. **Pin every tool.** Rokit is the successor to Aftman and Foreman. Pin tools
   in `rokit.toml` so everyone runs the same Rojo/Wally/Selene/StyLua versions.
3. **One mapping file.** `default.project.json` describes how folders map into
   the DataModel. If it is not in the mapping, it is not in the game.
4. **Separate by trust boundary.** Server code, client code, and shared code
   live in different folders that map to different services.
5. **Checks are runnable offline.** Lint, format-check, and type-check must run
   without opening Studio, so CI can enforce them.
6. **Generated output is not committed.** `Packages/`, built `.rbxl` files,
   and sourcemaps are regenerated, not hand-edited or committed by default.

## Toolchain at a glance

| Tool | Role | Key command |
|---|---|---|
| Rokit | Toolchain manager; successor to Aftman/Foreman; pins tools in `rokit.toml` | `rokit install` |
| Rojo | Syncs filesystem to Studio; builds place files | `rojo serve`, `rojo build` |
| Wally | Package manager for Luau dependencies | `wally install` |
| Selene | Linter for Luau, with a Roblox standard library | `selene src` |
| StyLua | Formatter for Luau | `stylua --check src` |
| luau-lsp | Language server: types, completion, diagnostics in editor | via editor extension |

## Workflow

### Step 1 — Confirm scope and inspect what exists

1. Ask the intake questions (see Ask-first intake) if answers are missing.
2. List the current directory before creating anything.
3. If a `default.project.json`, `rokit.toml`, or `wally.toml` already exists,
   read it and extend it; never overwrite a working config blindly.
4. Note whether this is a blank project or a migration from a Studio place.
5. For a migration, plan to export/sync existing scripts out first and keep
   the original place file as a backup until the file-based build is verified.

### Step 2 — Initialise Rokit and pin tools

1. Initialise Rokit in the project root if `rokit.toml` is absent.
2. Add the tools the project actually uses; do not pin tools nobody runs.
3. A typical set: `rojo`, `wally`, `selene`, `stylua`, and `luau-lsp` if the
   team wants the language server pinned too.
4. Commit `rokit.toml`. Teammates run `rokit install` to get identical tools.
5. Document the one-time Rokit installation step in the README; do not assume
   a fresh machine already has it.
6. When upgrading a tool, bump the pin in its own commit and re-run all checks,
   so a formatter or linter change is reviewable on its own.

Example shape (versions are placeholders — use real, verified versions):

```toml
# rokit.toml — pin exact tool versions for the whole team
[tools]
rojo = "rojo-rbx/rojo@X.Y.Z"
wally = "UpliftGames/wally@X.Y.Z"
selene = "Kampfkarren/selene@X.Y.Z"
stylua = "JohnnyMorganz/StyLua@X.Y.Z"
```

### Step 3 — Lay out folders by trust boundary

Use a layout that mirrors where code runs:

```text
project/
  default.project.json
  rokit.toml
  wally.toml
  selene.toml
  stylua.toml
  .gitignore
  src/
    server/        -> ServerScriptService (server-only)
    client/        -> StarterPlayerScripts (client-only)
    shared/        -> ReplicatedStorage (visible to both)
    serverstorage/ -> ServerStorage (server-only assets/modules, optional)
  Packages/        -> generated by Wally, mapped to ReplicatedStorage
  tests/           -> optional, not mapped into the live place by default
```

Rules for the layout:

1. Server-only logic, secrets, and validation never go in `shared/` or
   `client/`; anything replicated can be read by clients.
2. Shared modules hold types, constants, and pure helpers used by both sides.
3. Client code assumes the server is authoritative; it requests, never decides.
4. Name entry points clearly, e.g. `init.server.luau` and `init.client.luau`,
   so Rojo creates the right script class from the suffix.
5. Keep one responsibility per module; folder-per-system beats giant files.

### Step 4 — Write `default.project.json`

1. Map each folder to its service explicitly.
2. Map `Packages/` into `ReplicatedStorage` so Wally packages are requireable
   from shared and client code (server-only packages need a server mapping).
3. Set `$className` only where Rojo cannot infer it from the filesystem.
4. Keep the tree minimal: map what exists, not hypothetical future folders.
5. Validate by building (Step 7) before declaring the mapping correct.

Illustrative structure — adapt names to the real project:

```json
{
  "name": "MyGame",
  "tree": {
    "$className": "DataModel",
    "ServerScriptService": {
      "$path": "src/server"
    },
    "ReplicatedStorage": {
      "Shared": { "$path": "src/shared" },
      "Packages": { "$path": "Packages" }
    },
    "StarterPlayer": {
      "StarterPlayerScripts": { "$path": "src/client" }
    }
  }
}
```

### Step 5 — Add Wally for dependencies

1. Create `wally.toml` only when the first real dependency is needed, or when
   the user explicitly wants it scaffolded empty.
2. Declare dependencies with explicit versions; avoid floating ranges that
   change behaviour without a commit.
3. Run `wally install`; packages land in `Packages/` on disk.
4. Map `Packages/` in `default.project.json` (Step 4) — installing alone does
   not put packages in the place.
5. Commit `wally.toml` and the lockfile if Wally produces one; do not commit
   the generated `Packages/` contents (see `.gitignore`).
6. After adding a package, require it from a real module and sync/build to
   prove the mapping works, rather than assuming it does.

### Step 6 — Configure Selene, StyLua, and luau-lsp

1. **Selene:** generate the Roblox standard library so Selene knows Roblox
   globals and types: `selene generate-roblox-std`. Commit the generated
   standard-library file and reference it from `selene.toml`.
2. Run `selene src` (adjust the path to the real source folder) and fix or
   explicitly allow-list findings; do not silence the linter wholesale.
3. **StyLua:** add `stylua.toml` with the team's formatting choices, format
   once with `stylua src`, then enforce with `stylua --check src` in CI.
4. Agree formatting settings before mass-formatting an existing codebase;
   a giant reformat commit hides real changes.
5. **luau-lsp:** configure the editor extension to use the project's Rojo
   sourcemap so `require` paths and DataModel types resolve. Generate the
   sourcemap with Rojo (`rojo sourcemap`) and regenerate it when the tree
   changes; do not hand-edit it.
6. Enable strict typing gradually: new modules start with `--!strict`, legacy
   modules migrate deliberately (see `luau-scripting`).

### Step 7 — Sync live and build offline

1. **Live sync:** run `rojo serve`, then connect from the Rojo plugin in
   Studio. Edit files on disk; watch changes appear in Studio.
2. Confirm the plugin connected to the right project if several are running;
   syncing the wrong tree into a place is a classic footgun.
3. **Offline build:** run `rojo build -o MyGame.rbxl` to produce a place file
   without Studio. This proves the mapping is complete and self-contained.
4. Open the built `.rbxl` once and smoke-test: server starts, client starts,
   shared modules require without error.
5. Treat a successful build plus a clean sync as the definition of "setup
   works"; a folder tree alone proves nothing.

### Step 8 — `.gitignore` and repository hygiene

Ignore generated and local-only files, for example:

```gitignore
# Generated by Wally — reinstall with `wally install`
Packages/
ServerPackages/

# Rojo build output and sourcemaps
*.rbxl
*.rbxlx
sourcemap.json

# Editor / OS noise
.vscode/*
!.vscode/extensions.json
.DS_Store
```

Adjust to the project: if the team deliberately commits a built place or a
sourcemap, say so in the README and remove it from the ignore list on purpose,
not by accident. Never commit secrets, API keys, or place-access tokens.

### Step 9 — CI checks

1. CI installs pinned tools (via Rokit) so CI matches local versions.
2. CI runs, in order: `stylua --check`, `selene`, luau-lsp type analysis if
   configured, `wally install`, then `rojo build` to prove the place builds.
3. A red format or lint check blocks merge the same way a failing build does;
   otherwise the checks are decoration.
4. Keep CI fast and deterministic: no Studio, no network calls beyond tool
   and package installation, no manual steps.
5. Cache tool/package downloads only if it does not hide version drift; the
   pins in `rokit.toml` and `wally.toml` remain the source of truth.

Illustrative GitHub Actions shape (adapt action versions; do not invent
credentials or place IDs):

```yaml
name: ci
on: [push, pull_request]
jobs:
  checks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install pinned tools
        run: rokit install
      - name: Format check
        run: stylua --check src
      - name: Lint
        run: selene src
      - name: Install packages
        run: wally install
      - name: Build place
        run: rojo build -o build.rbxl
```

### Step 10 — README and handover

1. Document: prerequisites, `rokit install`, `wally install`, `rojo serve`,
   connecting the Studio plugin, `rojo build`, and the check commands.
2. State the folder-to-service mapping in one table.
3. Note how to add a dependency and how to upgrade a pinned tool.
4. Verify the README by following it from a clean clone mindset: every command
   in order, no unstated assumptions.

## Decision tables

### New project vs migration

| Situation | Approach |
|---|---|
| Brand-new experience | Scaffold folders, mapping, pins, checks; build empty place first |
| Existing Studio place, solo | Back up place, extract scripts to files, map, build, compare behaviour |
| Existing place, team actively editing | Freeze Studio edits during migration; one owner for the mapping |
| Place is mostly building/assets | Keep assets in Studio; sync code only; map narrowly |
| Unsure what exists | Inventory services/scripts first; do not scaffold over unknown state |

### Where does this code live?

| Code | Folder | Maps to |
|---|---|---|
| Authoritative game logic, validation | `src/server` | ServerScriptService |
| Input, camera, local UI behaviour | `src/client` | StarterPlayerScripts |
| Types, constants, pure helpers | `src/shared` | ReplicatedStorage |
| Server-only data/modules | `src/serverstorage` | ServerStorage |
| Third-party dependency | `Packages/` (generated) | ReplicatedStorage |

### Tool problems: first check

| Symptom | First check |
|---|---|
| Rojo plugin will not connect | `rojo serve` running? Right port/project? Plugin version vs CLI pin? |
| Package require fails in Studio | Was `wally install` run? Is `Packages/` mapped in the project file? |
| Selene flags Roblox globals | Was `selene generate-roblox-std` run and referenced in `selene.toml`? |
| StyLua check fails everywhere | Format once, commit separately, then enforce `--check` |
| Types unresolved in editor | Regenerate the Rojo sourcemap; check luau-lsp extension settings |
| Teammate gets different results | Are they on the pinned versions from `rokit.toml`? |

## Scoring rubric (100 points)

Score a setup before calling it done. Below 70 means fix before building on it.

| Criterion | Points | Full marks look like |
|---|---:|---|
| Filesystem is source of truth | 20 | All code in Git; Studio only synced; no Studio-only scripts |
| Tool pinning | 15 | `rokit.toml` committed; every used tool pinned; install documented |
| Rojo mapping correctness | 20 | `default.project.json` maps server/client/shared; build succeeds |
| Trust-boundary layout | 15 | No server secrets/logic in replicated folders |
| Dependencies | 10 | `wally.toml` explicit; `Packages/` generated, mapped, ignored |
| Lint/format/types | 10 | Selene Roblox std generated; StyLua check clean; luau-lsp resolving |
| CI | 5 | Format, lint, install, build run automatically on push/PR |
| Docs & hygiene | 5 | README followed from clean clone; `.gitignore` covers generated files |
| **Total** | **100** | |

## Output templates

### Short output

```markdown
## Project setup: <name>
- Layout: src/server, src/client, src/shared mapped in default.project.json
- Tools pinned in rokit.toml: rojo, wally, selene, stylua
- Checks: stylua --check ✅ / selene ✅ / rojo build ✅ (or state failures)
- Next: rojo serve, connect the Studio plugin, smoke-test the built .rbxl
- Unknowns: <anything not verified, stated plainly>
```

### Full output

```markdown
## Roblox project setup — <name>

### Decisions
- New project / migration: ...
- Editor / OS / CI host: ...
- Packages added (exact names + versions) or none: ...

### Files created or changed
- rokit.toml — pinned tools: ...
- default.project.json — mapping table: ...
- wally.toml / selene.toml / stylua.toml / .gitignore: ...

### Folder → service map
| Folder | Service | Notes |
|---|---|---|

### Verification (commands actually run, with results)
- rokit install: ...
- wally install: ...
- stylua --check src: ...
- selene src: ...
- rojo build -o <name>.rbxl: ...
- rojo serve + plugin sync: verified / not verified (say which)

### Rubric score
- <criterion>: x/points ... Total: xx/100

### Risks and unknowns
- ...

### Next steps
1. ...
```

## Worked examples (synthetic)

### Good example — synthetic

> **Synthetic example.** A solo developer starts "Harbour Tycoon" (fictional).
> The agent confirms it is a new place, scaffolds `src/server`, `src/client`,
> `src/shared`, pins Rojo/Wally/Selene/StyLua in `rokit.toml`, writes a minimal
> `default.project.json`, runs `selene generate-roblox-std`, formats with
> StyLua, builds `HarbourTycoon.rbxl` successfully, and adds CI running
> format-check, lint, `wally install`, and build. No packages are added because
> none were requested. The report lists every command run and notes that live
> plugin sync still needs the developer to click Connect in Studio.
> **Why it is good:** pinned tools, correct trust boundaries, verified build,
> no invented dependencies, unverified steps labelled.

### Bad example — synthetic

> **Synthetic example.** An agent creates folders, invents three Wally package
> names and versions from memory, puts server validation in `src/shared`
> "so the client can reuse it", skips `rokit.toml` ("just install latest"),
> commits `Packages/` and a built `.rbxl`, and reports "setup complete"
> without running `rojo build`, Selene, or StyLua.
> **Why it is bad:** invented dependencies, leaked server logic to clients,
> unpinned drifting tools, generated files in Git, and an unverified claim.

## Failure modes

| Failure | Cause | Fix |
|---|---|---|
| Sync overwrites Studio work | Editing in Studio and on disk at once | Files win; stop editing synced instances in Studio |
| Place builds but scripts missing | Folder not mapped in `default.project.json` | Add mapping; rebuild; check tree in built place |
| Require path breaks after rename | Sourcemap stale | Regenerate sourcemap; update requires; re-run type check |
| Lint noise ignored forever | No Roblox std; rules silenced globally | Generate std; fix findings; allow-list narrowly with comments |
| Formatter war in PRs | No shared `stylua.toml`; check not in CI | Commit config; format once; enforce `--check` |
| Version drift between machines | Tools installed globally, unpinned | Pin in `rokit.toml`; `rokit install` everywhere including CI |
| Packages committed and stale | `Packages/` not ignored | Ignore it; reinstall from `wally.toml` |
| Secrets in shared folder | Convenience over trust boundary | Move to server; rotate anything already replicated |

## Copyable prompt snippets

```text
Set up a new Roblox project called <name>. Filesystem-first with Rojo,
tools pinned via Rokit (rokit.toml), Wally for packages, Selene with the
Roblox std, StyLua, and luau-lsp. Layout: src/server, src/client,
src/shared. Write default.project.json, .gitignore, and CI that runs
stylua --check, selene, wally install, and rojo build. Run every check
you can and report exact results; do not invent package names or versions.
```

```text
Migrate my existing Studio place to files. First inventory what scripts
exist and where, propose a folder-to-service mapping, and wait for my
approval before creating files. Keep a backup of the original place.
```

```text
Rojo sync is broken. Diagnose in order: is rojo serve running, is the
plugin connected to this project, does default.project.json map the
folder, does rojo build succeed? Report each check's result before fixing.
```

## Metrics

Track setup health without inventing benchmarks:

- Build success: `rojo build` passes on a clean clone (yes/no).
- Check pass rate: format, lint, and type checks green in CI (count of red runs).
- Onboarding steps: number of manual steps from clone to synced Studio.
- Drift incidents: times a bug traced back to mismatched tool versions.
- Studio-only scripts: count remaining outside Git (target: zero for code).
- Time to first sync for a new teammate, measured, not estimated.

## Tools

- Rokit — toolchain pinning (`rokit.toml`, `rokit install`).
- Rojo — `rojo serve` for live sync, `rojo build` for `.rbxl` output,
  `rojo sourcemap` for editor type resolution.
- Wally — `wally install` into `Packages/`.
- Selene — `selene generate-roblox-std`, then `selene src`.
- StyLua — `stylua src` to format, `stylua --check src` to enforce.
- luau-lsp — editor language server using the Rojo sourcemap.
- Git + CI host (e.g. GitHub Actions) for checks on every push/PR.

## Guardrails

- Never invent package names, versions, place IDs, or credentials.
- Never put server-only logic or secrets in replicated folders.
- Never overwrite an existing config without reading it first.
- Never claim sync or build works without running it or labelling it unverified.
- Do not commit generated `Packages/`, built places, or sourcemaps by default.
- Do not mass-reformat or mass-lint-fix an existing codebase without agreement.
- Keep the mapping minimal; unmapped folders are invisible to the game.
- Pin tools; "latest" is not a version strategy for a team.

## Quality checklist

- [ ] `rokit.toml` committed; all used tools pinned; `rokit install` documented.
- [ ] `default.project.json` maps server/client/shared (and `Packages/`).
- [ ] No server secrets or authoritative logic in replicated folders.
- [ ] `wally install` run; packages require successfully after sync/build.
- [ ] `selene generate-roblox-std` done; `selene src` clean or allow-listed.
- [ ] `stylua --check src` clean; `stylua.toml` committed.
- [ ] luau-lsp resolves requires via a fresh Rojo sourcemap.
- [ ] `rojo build` produces a place that starts without errors.
- [ ] `rojo serve` + plugin sync verified, or explicitly marked unverified.
- [ ] `.gitignore` covers `Packages/`, `*.rbxl`, sourcemap, editor noise.
- [ ] CI runs format-check, lint, package install, and build.
- [ ] README followed end-to-end from a clean-clone mindset.

## Ask-first intake

Ask before scaffolding if any answer is missing:

1. New place, or migrating an existing one? If existing, where is it?
2. What is the project/place name?
3. Which editor and OS will you develop on?
4. Solo or team? Who else needs to run this setup?
5. Any Wally packages you already know you want (exact names)?
6. CI host preference, or skip CI for now?
7. Anything that must stay in Studio (terrain, built assets) vs in files?

## Edge cases

- **Assets-heavy place:** map code folders only; leave building in Studio and
  document which instances Rojo must never touch.
- **Server-only packages:** map a separate server packages folder into
  ServerStorage/ServerScriptService instead of ReplicatedStorage.
- **Monorepo / multiple places:** one `default.project.json` per place,
  shared `src/shared` only if the sharing is real and versioned together.
- **No Wally yet:** scaffold without it; adding it later is a small, clean step.
- **Windows paths:** use forward slashes in project JSON; test commands in the
  shell the user actually uses.
- **Plugin/CLI version mismatch:** align the Studio Rojo plugin with the pinned
  CLI version before debugging sync mysteries.
- **Team member without Rokit:** README must include the one-time install;
  do not assume global tools exist.

## Handoffs

- Gameplay/module code once setup exists → `luau-scripting`.
- Studio MCP server and AI-in-Studio workflow → `roblox-mcp-workflow`.
- DataStore/player-data design → the datastore skill, if available.
- UI screens and design → the UI skill, if available.
- Publishing and launch checks → the publishing skill, if available.
- Security review of remotes/economy → the anti-exploit skill, if available.

## Install

Place this skill where your agent loads skills from, for example:

```text
skills/roblox-project-setup/SKILL.md
```

Then invoke it by name or with a trigger phrase such as "set up a Rojo
project". No other files are required; the skill is self-contained.

## FAQ

**Rojo or editing in Studio?**
Files plus Rojo, if you want Git history, external editors, lint/format/type
checks, and CI. Studio-only editing cannot provide those.

**Rokit, Aftman, or Foreman?**
Rokit is the successor to Aftman and Foreman; use Rokit for new projects and
pin tools in `rokit.toml`.

**Do I commit `Packages/`?**
No, by default. Commit `wally.toml` (and lockfile); regenerate `Packages/`
with `wally install`. It is mapped into ReplicatedStorage by Rojo.

**`rojo serve` or `rojo build`?**
`rojo serve` for live sync while developing; `rojo build` to produce a
`.rbxl` place file and to prove the project is self-contained in CI.

**Why does Selene flag `game` and other Roblox globals?**
The Roblox standard library is missing. Run `selene generate-roblox-std` and
reference the generated file from `selene.toml`.

**Can I skip CI as a solo developer?**
You can, but format/lint/build checks in CI catch the exact mistakes that
break a place at publish time. The setup cost is one small workflow file.

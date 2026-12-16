---
name: roblox-mcp-workflow
description: "Connect an AI client to Roblox Studio with the official built-in Studio MCP server and run a safe inspect-edit-playtest loop. Use when the user says 'Roblox MCP', 'connect Claude to Studio', 'Enable Studio as MCP server', 'Manage MCP Servers', 'AI edit my place', or 'playtest with MCP'. Do not use for Rojo-only project setup, writing Luau without Studio, or third-party/deprecated MCP servers."
license: MIT
---

# Roblox MCP Workflow

Use the official built-in Roblox Studio MCP server so an AI client (Claude
Code, Cursor, or another MCP-capable tool) can inspect and modify an open
place, then verify changes by playtesting — with guardrails, because a
connected client can change your game.

## When to use

- Connecting Claude Code, Cursor, or another trusted MCP client to Studio.
- Letting an AI inspect a place's hierarchy, scripts, or properties in Studio.
- AI-assisted edits inside Studio: creating instances, adjusting properties,
  fixing a script in context, setting up a test scene.
- Running a playtest / screenshot / console loop to verify an AI-made change.
- Combining MCP (in-Studio actions) with Rojo (filesystem source of truth).
- Troubleshooting why an MCP client cannot see or connect to Studio.

## Do NOT use

- Scaffolding a Rojo/Wally/Rokit project with no Studio AI involved
  (use `roblox-project-setup`).
- Writing or reviewing Luau purely as files (use `luau-scripting`).
- The old community `studio-rust-mcp-server`: it is deprecated. Use the
  official built-in Studio MCP server instead; do not set up new work on the
  deprecated server.
- Connecting untrusted clients, shared/public endpoints, or unknown plugins.
  Only trusted MCP clients should ever be connected.
- Publishing, monetisation, or moderation decisions.
- Bulk destructive edits ("delete everything and rebuild") without a backup
  and explicit, scoped approval.

## Inputs

| Input | Why it matters | Default if unstated |
|---|---|---|
| MCP client (Claude Code, Cursor, other) | Quick-connect vs manual config differs | Ask |
| OS (Windows / macOS) | Manual command paths differ | Ask; do not guess paths |
| Place open in Studio? | MCP acts on the open place | Confirm before any edit |
| Rojo in use? | Decides source of truth and conflict handling | Ask |
| Backup / version history state | MCP can modify the place; undo is not a backup | Require a saved copy for risky edits |
| Task scope | Inspect-only vs edit vs playtest | Start inspect-only |

Never invent menu paths beyond the documented ones, config file locations,
place IDs, or credentials. If a step differs by Studio version, say so and
have the user confirm what they see on screen.

## Core principles

1. **Official built-in server only.** Studio ships its own MCP server. The old
   `studio-rust-mcp-server` is deprecated — do not install or recommend it.
2. **A connected client can modify your place.** Treat MCP access like giving
   someone your Studio mouse and keyboard: trusted clients only, scoped tasks.
3. **Inspect before editing.** Read the hierarchy/scripts first; propose the
   change; then edit; then verify. No blind writes.
4. **Verify in playtest.** An edit that "looks right" in the hierarchy is not
   done until the game runs and the console is clean.
5. **Files stay the source of truth when Rojo is used.** MCP edits to synced
   scripts will be overwritten by Rojo; make code changes in files (see hybrid
   workflow below).
6. **Small, reversible steps.** One scoped change at a time, saved/versioned
   between steps, so a bad edit is easy to back out.

## Enabling the official Studio MCP server

In Roblox Studio:

1. Open the place you intend to work on (MCP acts on the open place).
2. Go to the **Assistant** tab/menu.
3. Open the **...** (more options) menu.
4. Choose **Manage MCP Servers**.
5. Turn on **Enable Studio as MCP server**.

Then connect a client using Quick connect or the manual route below. If the
menus differ in the user's Studio version, ask them to describe or screenshot
what they see rather than guessing alternate paths.

## Connecting clients

### Quick connect

1. In **Manage MCP Servers**, use **Quick connect** for supported clients
   such as **Claude Code** or **Cursor** when offered.
2. Follow the on-screen confirmation in both Studio and the client.
3. Restart or reload the client if it does not pick up the server immediately.
4. Verify with an inspect-only prompt (see Prompt snippets) before any edit.

### Manual connect — Claude Code on Windows

If Quick connect is unavailable, add the server manually. On Windows the
Studio MCP entry point is a batch file under the local app data folder, run
through `cmd.exe`:

```bat
claude mcp add roblox-studio -- cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat
```

Notes:

1. Run this in a terminal where `claude` (Claude Code) is on PATH.
2. `%LOCALAPPDATA%\Roblox\mcp.bat` is the documented Windows path shape; if
   the file is not there, Studio may not have enabled/installed the MCP
   component yet — re-check the Enable step instead of inventing a path.
3. On other operating systems, use Quick connect or the client's documented
   manual method for that OS; do not transplant the Windows command.
4. After adding, restart the client session and verify with an inspect-only
   prompt before requesting edits.

### Official Roblox Studio plugin for Claude Code

1. Claude Code users can also install the official Roblox Studio plugin:
   run `/plugin` in Claude Code and search for the Roblox Studio plugin
   (`/plugin search`), then install the official one.
2. Prefer the official plugin/server over community lookalikes with similar
   names; check the publisher before installing anything.
3. The plugin complements the MCP connection; it does not replace enabling
   **Studio as MCP server** in Studio itself.

## Workflow

### Step 1 — Prepare and protect the place

1. Confirm which place is open and that it is the intended target.
2. Save the place; for anything beyond trivial edits, save a backup copy or
   confirm version history is available.
3. Decide scope in writing: inspect-only, specific edits, or playtest checks.
4. If Rojo is syncing, decide now which changes belong in files vs Studio
   (Step 6) so the two tools do not fight.

### Step 2 — Enable the server and connect one trusted client

1. Assistant > ... > Manage MCP Servers > Enable Studio as MCP server.
2. Quick connect Claude Code/Cursor, or manual `claude mcp add` (Windows
   command above), or install the official Claude Code plugin via
   `/plugin search`.
3. Connect only clients you trust and control. Do not expose the server to
   shared machines, public endpoints, or unknown tools.
4. Disconnect/disable when the session ends if the machine is shared.

### Step 3 — Verify with inspect-only prompts

1. Ask the client to list top-level services or describe a known object.
2. Confirm the answer matches the open place (right game, right state).
3. Ask it to read a specific script or property you can check by eye.
4. Only proceed to edits once inspection is demonstrably accurate; a client
   describing a different place must never be allowed to write.

### Step 4 — Edit in small, scoped steps

1. State the exact change: which instances/scripts, which properties, and
   what must not be touched.
2. Have the client show its plan or diff-like summary before applying, for
   anything non-trivial.
3. Apply one logical change at a time; save between changes.
4. Prefer creating/editing through MCP for scene setup, property tweaks, and
   inspection-driven fixes; prefer files + Rojo for substantial code.
5. Re-inspect after each edit to confirm the actual state, not the intended
   state.

### Step 5 — Playtest, screenshot, console loop

1. Start a playtest (solo first; multiplayer test sessions for replication
   behaviour) after each meaningful change.
2. Use screenshots to verify visuals: spawn, UI, lighting, placement — compare
   against the intended result, not just "it rendered".
3. Read the output/console for errors and warnings; a clean hierarchy with a
   red console is a failed change.
4. Exercise the changed feature the way a player would, including edge cases
   (respawn, leaving, second player) relevant to the change.
5. Loop: fix → re-playtest → re-check console/screenshot until clean, or roll
   back to the saved state and report what failed.

### Step 6 — Rojo + MCP hybrid (recommended for code projects)

| Concern | Owner | Rule |
|---|---|---|
| Script source code | Files via Rojo | Edit `.luau` files; Rojo syncs into Studio |
| Scene/hierarchy inspection | MCP | Read-only inspection is always safe |
| Instance/property setup in Studio | MCP, carefully | Only for things not managed by Rojo mapping |
| Assets, terrain, building | Studio (human or MCP-assisted) | Not synced from files unless mapped |
| Verification | MCP playtest loop | Playtest + screenshot + console after changes |

Conflict rules:

1. If Rojo manages a script, MCP edits to that script in Studio will be
   overwritten on next sync — make the change in the file instead.
2. If MCP creates instances that should persist in the project, either map
   them into the Rojo tree deliberately or document them as Studio-managed.
3. Never run a bulk MCP edit while Rojo is mid-sync; let one system finish,
   verify, then use the other.
4. Commit file changes to Git; save the place after Studio-side changes.
   Both histories matter.

### Step 7 — Close out safely

1. Save the place; note what changed in Studio vs in files.
2. Run project checks for file changes (lint, format, type check, build).
3. Disconnect the MCP client or disable the server if the session/machine is
   shared or the task is done.
4. Summarise: changes made, playtest evidence, console state, anything
   unverified, and how to roll back.

## Safety rules

- **Only trusted clients.** Anyone/anything connected can modify the open
  place. Never connect unknown tools, shared endpoints, or other people's
  sessions.
- **Right place check.** Verify inspection output against the open place
  before the first write, every session.
- **Backups before bulk edits.** Undo history is not a backup strategy.
- **Scope every prompt.** Name what may change and what must not.
- **No secrets via MCP.** Do not paste API keys, tokens, or credentials into
  prompts or place them in replicated instances.
- **Deprecated server stays deprecated.** Do not install
  `studio-rust-mcp-server` for new setups; migrate to the built-in server.
- **Publish is a human decision.** MCP can prepare and playtest; a human
  reviews and publishes.

## Decision tables

### Quick connect vs manual vs plugin

| Situation | Route |
|---|---|
| Claude Code or Cursor offered in Manage MCP Servers | Quick connect |
| Quick connect missing/failing on Windows | Manual `claude mcp add ... cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat` |
| Claude Code user wanting the official integration | `/plugin search` → official Roblox Studio plugin, plus enable server in Studio |
| Unknown/community MCP server suggested | Stop; use the official built-in server only |
| Old `studio-rust-mcp-server` already installed | Migrate to built-in; do not build new workflow on it |

### MCP edit vs file edit

| Change | Do it via |
|---|---|
| Read hierarchy, scripts, properties | MCP inspect |
| Substantial Luau logic | Files + Rojo sync |
| One-off property tweak to test a value | MCP, then persist the value in files/config if kept |
| Scene dressing, test fixtures | MCP or human in Studio; document Studio-managed parts |
| Bulk rename/delete across the place | Plan first, backup, scoped MCP steps with verification |

### Something is wrong: first check

| Symptom | First check |
|---|---|
| Client cannot see Studio | Server enabled in Manage MCP Servers? Studio open with a place? |
| Manual add fails on Windows | Does `%LOCALAPPDATA%\Roblox\mcp.bat` exist? Is `claude` on PATH? |
| Client describes the wrong place | Wrong Studio window/place focused; stop writes, re-verify |
| MCP edit disappeared | Rojo sync overwrote it; make the change in files |
| Playtest errors after edit | Console first; roll back last change; re-apply smaller |
| Plugin not found | `/plugin search` terms; official publisher; Claude Code up to date |

## Scoring rubric (100 points)

| Criterion | Points | Full marks look like |
|---|---:|---|
| Official server used | 15 | Built-in Studio MCP enabled; no deprecated server |
| Client trust & scope | 15 | Only trusted clients; task scope stated; disconnect habit |
| Place protection | 15 | Right place verified; saved/backup before edits |
| Inspect-before-edit | 15 | Accurate inspection confirmed before first write |
| Edit discipline | 15 | Small scoped steps; re-inspected; saved between changes |
| Verification loop | 15 | Playtest + screenshot + clean console for each change |
| Rojo hybrid hygiene | 10 | Code in files; no sync conflicts; both histories kept |
| **Total** | **100** | |

## Output templates

### Short output

```markdown
## MCP session: <place/task>
- Connected: <client> via Quick connect / manual / plugin; server enabled in Studio
- Scope: inspect-only / edits listed
- Changes made: <list, or none>
- Verification: playtest ✅/❌, screenshot checked, console clean/errors listed
- Saved/backup state: ...  Rollback: ...
- Unverified: ...
```

### Full output

```markdown
## Roblox MCP workflow — <task>

### Connection
- Studio place open: ...
- Server enabled via Assistant > ... > Manage MCP Servers: yes/no
- Client and route (Quick connect / manual command / plugin): ...
- Inspection verified against open place: how

### Scope and guardrails
- Allowed to change: ...
- Must not touch: ...
- Backup/save state before edits: ...
- Rojo active? Source-of-truth split: ...

### Changes (one logical step each)
1. ... → re-inspected result: ...

### Verification loop
- Playtest mode (solo/multiplayer): ...
- Screenshot checks: ...
- Console/output: clean, or errors quoted
- Edge cases exercised: ...

### Rubric score
- <criterion>: x/points ... Total: xx/100

### Close-out
- Place saved: ...  Files committed: ...
- Client disconnected / server left enabled (why): ...
- Unverified or follow-ups: ...
```

## Worked examples (synthetic)

### Good example — synthetic

> **Synthetic example.** A developer opens their (fictional) "Harbour Tycoon"
> place, saves a backup, enables Studio as MCP server via Assistant > ... >
> Manage MCP Servers, Quick-connects Claude Code, and first asks it to list
> ServerScriptService contents to confirm it sees the right place. They scope
> one change — add a spawn pad with specific properties — review the plan,
> apply it, re-inspect, then playtest: screenshot shows the pad at spawn,
> console is clean. Script changes for the pad's behaviour are made in files
> and synced with Rojo, not edited in Studio. The session summary lists the
> change, evidence, and rollback (the backup copy).
> **Why it is good:** official server, trusted client, verified target,
> scoped edit, playtest/screenshot/console loop, Rojo owns code.

### Bad example — synthetic

> **Synthetic example.** A user installs the deprecated
> `studio-rust-mcp-server` from an old tutorial, connects an unknown client,
> opens a production place with no backup, and prompts "rebuild the whole
> map and fix all scripts". The AI bulk-deletes instances, edits Rojo-managed
> scripts in Studio (overwritten on next sync), never playtests, and the
> user publishes without checking the console.
> **Why it is bad:** deprecated tooling, untrusted access, no backup or
> scope, sync conflicts, no verification, human review skipped.

## Failure modes

| Failure | Cause | Fix |
|---|---|---|
| Client connects to nothing | Server not enabled; Studio closed | Enable in Manage MCP Servers; open the place; reconnect |
| Manual Windows add fails | `mcp.bat` missing or `claude` not on PATH | Re-enable server in Studio; verify path exists; fix PATH |
| Edits land in wrong place | Multiple Studio windows; no target check | Inspect-only verification before writes, every session |
| MCP code edit vanishes | Rojo sync overwrote Studio-side change | Edit files; use MCP for inspection/scene work |
| Place broken after bulk edit | Unscoped prompt, no backup | Restore backup/version; redo in small scoped steps |
| "Works" but console full of errors | No playtest/console loop | Playtest + screenshot + console before calling it done |
| Security incident via connected client | Untrusted client connected | Disconnect, disable server, audit place changes, rotate secrets |
| Following outdated tutorials | Deprecated server instructions | Use built-in server; treat old guides as historical |

## Copyable prompt snippets

Inspect-only verification (run first, every session):

```text
Using the Roblox Studio MCP connection, inspect only — do not modify
anything. List the top-level services in the open place and the children
of ServerScriptService and ReplicatedStorage. Then stop and report.
```

Scoped edit:

```text
In the open Studio place, make exactly this change: <instances/properties>.
Do not modify scripts managed by Rojo and do not touch <protected areas>.
First tell me your plan, wait for my approval, then apply, re-inspect the
result, and report the actual state.
```

Playtest verification loop:

```text
Playtest the place. Screenshot the spawn area and <feature>. Read the
output/console and quote any errors or warnings. Exercise <feature> as a
player would, including <edge case>. Report pass/fail with evidence;
do not fix anything yet.
```

Hybrid Rojo + MCP task split:

```text
Code changes go in files under src/ and sync via Rojo — do not edit
synced scripts in Studio. Use MCP only to inspect the hierarchy, adjust
<scene/property scope>, and run the playtest/screenshot/console loop.
Summarise Studio-side vs file-side changes separately.
```

## Metrics

- Sessions with inspect-before-edit verification: count / total sessions.
- Changes verified by playtest + clean console before save/publish: count.
- Rollbacks needed, and whether a backup existed when needed.
- Sync conflicts (MCP edits overwritten by Rojo): count, target zero.
- Console errors introduced per session, measured from actual output.
- Time from prompt to verified change, measured per task — not estimated
  productivity claims.

## Tools

- Roblox Studio — Assistant > ... > Manage MCP Servers > Enable Studio as
  MCP server; Quick connect for Claude Code/Cursor.
- Claude Code — Quick connect, manual `claude mcp add` (Windows:
  `cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat`), official plugin via
  `/plugin search`.
- Cursor — Quick connect where offered.
- Rojo — filesystem sync for code; pairs with MCP in the hybrid workflow.
- Studio playtest, screenshot, and output/console — the verification loop.
- Git + place version history/backups — rollback for files and place alike.

## Guardrails

- Official built-in MCP server only; `studio-rust-mcp-server` is deprecated.
- Only trusted clients; a connected client can modify the open place.
- Verify the target place by inspection before the first write, every session.
- Backup/save before bulk or destructive edits; scope every prompt.
- Code managed by Rojo is edited in files, never via MCP in Studio.
- No secrets in prompts or replicated instances.
- Playtest + screenshot + console before calling any change done.
- A human reviews and publishes; MCP prepares and verifies.

## Quality checklist

- [ ] Correct place open; saved, with backup/version history for risky edits.
- [ ] Server enabled via Assistant > ... > Manage MCP Servers.
- [ ] Client connected via Quick connect, manual command, or official plugin.
- [ ] Only trusted clients connected; disconnect plan for shared machines.
- [ ] Inspect-only verification matched the open place before any write.
- [ ] Edits scoped, one logical change at a time, re-inspected after.
- [ ] Rojo-managed code edited in files; no sync conflicts.
- [ ] Playtest run; screenshot checked; console clean or errors quoted.
- [ ] Place saved; file changes committed; Studio vs file changes summarised.
- [ ] Unverified items stated plainly; rollback path known.

## Ask-first intake

1. Which MCP client: Claude Code, Cursor, or something else?
2. Windows or macOS? (Manual command differs.)
3. Which place is open, and is it production or a test copy?
4. Inspect-only, specific edits, or playtest verification?
5. Is Rojo syncing this place? What does Rojo manage?
6. Is there a saved backup or version history before edits?
7. Who else has access to this machine/session?

## Edge cases

- **Multiple Studio windows:** MCP may target the focused/active place;
  verify by inspection and close or clearly separate other windows.
- **Team Create / collaborative editing:** coordinate before AI edits;
  another editor's work can be overwritten by bulk changes.
- **Rojo mid-sync:** wait for sync to settle before MCP edits or playtests.
- **Client updates break connection:** re-run Quick connect or re-add the
  server; re-verify with inspect-only prompts after any reconnect.
- **Huge places:** scope inspection to relevant services/subtrees instead of
  dumping the entire hierarchy into context.
- **Playtest-only needs:** if no edits are required, keep the session
  inspect/playtest-only and say so in the prompt.
- **Studio version differences:** menu labels may vary; confirm on-screen
  labels with the user instead of asserting a path that is not there.

## Handoffs

- Rojo/Wally/Rokit project scaffolding → `roblox-project-setup`.
- Luau module design, remotes, cleanup, performance → `luau-scripting`.
- Player-data/storage design → the datastore skill, if available.
- Exploit/economy audit of AI-made changes → the anti-exploit skill.
- Publishing after verification → the publishing skill, if available.

## Install

Place this skill where your agent loads skills from, for example:

```text
skills/roblox-mcp-workflow/SKILL.md
```

Invoke by name or with a trigger phrase such as "connect Claude to Studio".
No other files are required; the skill is self-contained. Note the skill
itself does not connect anything — enabling the server and connecting a
client are actions the user performs in Studio and their MCP client.

## FAQ

**Is there an official Roblox Studio MCP server?**
Yes — it is built into Studio. Enable it via Assistant > ... > Manage MCP
Servers > Enable Studio as MCP server.

**What about `studio-rust-mcp-server` from older tutorials?**
It is deprecated. Do not set up new workflows on it; use the official
built-in server.

**How do I connect Claude Code?**
Use Quick connect in Manage MCP Servers if offered; on Windows, manually:
`claude mcp add roblox-studio -- cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat`.
There is also an official Roblox Studio plugin for Claude Code — find it via
`/plugin search`.

**Can the AI break my place?**
Yes — a connected client can modify the open place. Use trusted clients
only, verify the target place, back up before bulk edits, scope prompts,
and playtest before publishing.

**MCP or Rojo?**
Both, for different jobs: Rojo keeps code in files as the source of truth;
MCP inspects and adjusts the scene in Studio and runs the
playtest/screenshot/console verification loop.

**Should I leave the server enabled?**
On a private machine with trusted clients, it is a convenience decision. On
shared machines, disable/disconnect when done.

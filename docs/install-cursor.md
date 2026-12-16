# Install Cursor (and set it up for Roblox)

Cursor is a code editor (like VS Code) with AI built in: you write
Luau, it suggests code, and its chat/agent can edit files for you.
This guide sets it up for Roblox development with this repo's rules.

You need: a computer (Windows or Mac), Roblox Studio, and a Cursor
account. Download from https://cursor.com — check there for current
plans (there is usually a free tier; limits change).

## 1. Install Cursor

1. Go to https://cursor.com and download for your system.
2. Install and open it. Sign in when asked.
3. It may offer to import VS Code settings/extensions — fine either way.

## 2. Open your game project

Cursor works best when your game code lives in **files on your
computer** (synced to Studio with Rojo — see the
`roblox-project-setup` skill), not only inside Studio.

1. **File → Open Folder** → pick your game project folder.
2. If you don't have one yet, make an empty folder called
   `my-first-game` and open that. You'll scaffold it on day 1 of
   [First game in 7 days](first-game-in-7-days.md).

## 3. Add the Roblox Luau rules

Rules tell Cursor's AI how to write Luau your way (typed, server
validates remotes, no `wait()`, etc.) so you don't repeat yourself.

From this repo, copy the rules file into your project:

```bash
mkdir -p .cursor/rules
cp path/to/roblox-dev-skills/templates/cursor-rules/roblox-luau.mdc .cursor/rules/
```

Or in Cursor: create the folder `.cursor/rules` in your project and
drag `roblox-luau.mdc` into it. Open the file and tweak anything you
disagree with — it's yours now. Background on the
`cursor-luau-rules` skill in this repo.

Also copy `templates/CLAUDE.md` into your project root if you use
Claude Code too — same idea, different tool.

## 4. Extensions that help (optional but recommended)

In Cursor's Extensions panel (left sidebar), search for and install:
- **Luau Language Server** (luau-lsp) — type checking and autocomplete
  for Roblox APIs.
- **Rojo** — sync files into Studio.
- **Selene / StyLua** — linting and formatting, if you use them
  (the project-setup skill pins them via Rokit).

Only install extensions from their real publishers; check the
publisher name before clicking install.

## 5. Connect Cursor to Roblox Studio (MCP)

This lets Cursor's agent look inside your open Studio place.

1. Update Roblox Studio, open your place.
2. **Assistant → … → Manage MCP Servers** → enable
   **Studio as MCP server**.
3. **Quick connect** → turn on **Cursor**.
4. In Cursor, open the AI chat and ask:
   `What scripts are in my open Studio place?`

Official docs: https://create.roblox.com/docs/studio/mcp

Safety: MCP gives the AI real access to your place. Only connect
tools you trust, keep backups/Git commits, and review changes before
publishing. Never share your Roblox password or cookie with anyone.

## 6. How to actually use it

- **Tab** accepts AI autocomplete suggestions. Read before accepting —
  autocomplete is confident even when wrong.
- **Chat (Ctrl/Cmd+L):** ask questions about your code:
  "why does this remote not fire?"
- **Agent/composer:** ask for edits across files:
  "add a coin pickup: server script + remote + HUD counter, validate
  on the server". Review the diff (the list of changes) before
  accepting all.
- Point it at the skills in this repo: "follow
  skills/datastore-profileservice/SKILL.md and set up saving".

## Troubleshooting

| Problem | Try |
|---|---|
| AI writes plain Lua, not Luau | Rules file missing? Check `.cursor/rules/` |
| No Roblox autocomplete | Install Luau Language Server; regenerate Rojo sourcemap |
| Cursor can't see Studio | Studio open + MCP enabled, then restart Cursor |
| Sync conflicts with Studio | Rojo is source of truth; don't edit the same script in both |
| AI broke something | Undo (Ctrl/Cmd+Z) or revert in Git; ask for smaller steps |

Next: [First game in 7 days](first-game-in-7-days.md) ·
[FAQ](faq.md) · [Install Claude Code instead](install-claude-code.md)

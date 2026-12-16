# Quickstart: ten minutes to a working setup

The shortest path from nothing to a project an AI agent can edit.

## 1. Install (4 minutes)

- Roblox Studio: https://create.roblox.com
- Obsidian: https://obsidian.md
- An AI client: Claude Code (`code.claude.com/docs`) or Cursor
  (`cursor.com`), whichever you already have

## 2. Make the project (3 minutes)

```bash
mkdir my-game && cd my-game
git init
```

Copy from this repo:

```bash
cp -r /path/to/roblox-dev-skills/templates/project/default.project.json .
cp -r /path/to/roblox-dev-skills/templates/toolchain/rokit.toml .
cp -r /path/to/roblox-dev-skills/templates/toolchain/wally.toml .
cp /path/to/roblox-dev-skills/templates/claude/CLAUDE.md .
mkdir -p src/server src/client src/shared
```

Edit `rokit.toml` and replace each `<version>` with the current release, then:

```bash
rokit install
rojo init
rojo serve
```

## 3. Connect Studio (2 minutes)

In Studio: new Baseplate place, then Plugins, Rojo, Connect.
You should see the sync indicator turn green.

Optional but recommended: Assistant, three dots, Manage MCP Servers, enable
Studio as MCP server, then Quick connect and turn on your client.

## 4. Prove the loop (1 minute)

Ask the agent:

```
Read AGENTS.md in this repo and CLAUDE.md in the project. Then list the files
in src/ and tell me what the bootstrap should be. Do not write code yet.
```

If it can read the tree and answer, your setup works. If it invents files,
check that you are in the project folder and that Rojo is serving.

## 5. What next

- A published game in three days: [`docs/first-game-in-3-days.md`](docs/first-game-in-3-days.md)
- The guided course: [`course/README.md`](course/README.md)
- The full manual: [`guide/README.md`](guide/README.md)
- The prompt library: [`prompts/README.md`](prompts/README.md)

## If something fails

| Symptom | Fix |
|---|---|
| `rokit: command not found` | Install Rokit, reopen the terminal |
| `rojo serve` runs but Studio will not connect | Check the port, check the plugin is installed, restart Studio |
| Agent edits files but Studio does not change | Rojo is not serving that folder, or the plugin is disconnected |
| Studio shows unknown globals in selene | Set the Roblox standard library in `selene.toml` |
| DataStore errors in Studio | Enable Studio access to API services for that place |

# Install Claude Code (and connect it to Roblox Studio)

Plain-language guide. Claude Code is an AI assistant that runs in a
terminal (the text window where you type commands) and can read and
edit files in your project. With the Roblox Studio MCP connection it
can also look inside your open Studio place.

You need: a computer (Windows or Mac), Roblox Studio installed, and a
Claude account/plan that includes Claude Code. Check current plans and
install instructions at https://code.claude.com/docs — installers
change, that page is the source of truth.

## 1. Install Claude Code

Follow the official install steps for your system at
https://code.claude.com/docs (there are native installers for Windows
and Mac; older guides using `npm install -g` may be out of date).

Then open a terminal:
- **Windows:** press Start, type `PowerShell`, open it.
- **Mac:** press Cmd+Space, type `Terminal`, open it.

Check it worked:

```bash
claude --version
```

If you see a version number, you're installed. If "command not
found", close and reopen the terminal, then check the official docs
troubleshooting section.

## 2. First run + sign in

Go to your project folder and start it:

```bash
cd path/to/your-game
claude
```

First run asks you to sign in with your Claude account in the
browser. Do that, come back to the terminal. Type a test message like
`hello, what files are in this folder?` — it should list your project.

Useful habits from day one:
- Claude asks permission before editing files or running commands.
  Read what it wants to do before approving. This is your safety net.
- `/help` shows commands. `Esc` stops it mid-task.
- Be specific: "add a coin pickup script in ServerScriptService"
  beats "make my game better".

## 3. Install these Roblox skills

From this repo (see the main README for the clone link):

```bash
git clone https://github.com/MintCodes/roblox-dev-skills
mkdir -p ~/.claude/skills
cp -r roblox-dev-skills/skills/* ~/.claude/skills/
```

(On Windows PowerShell, `~` works too; if `cp` errors, use
`Copy-Item -Recurse roblox-dev-skills\skills\* $HOME\.claude\skills\`.)

Restart Claude Code. Now when you ask about Roblox UI, DataStores,
remotes, etc., it loads the matching skill automatically. Also copy
`templates/CLAUDE.md` from this repo into your game project root and
edit it — that's where you tell Claude your game's rules.

## 4. Connect Claude Code to Roblox Studio (MCP)

MCP is how Claude talks to Studio directly: read your place, create
parts, insert scripts. Roblox builds this into Studio.

1. Update Roblox Studio to the latest version.
2. Open your place in Studio.
3. Go to **Assistant → … (menu) → Manage MCP Servers**.
4. Turn on **Enable Studio as MCP server**.
5. Click **Quick connect** and turn on **Claude Code**.
6. Restart Claude Code in your project and ask:
   `What is in my open Studio place?`

If quick connect isn't available, the manual Windows command is:

```bat
claude mcp add --transport stdio --scope user Roblox_Studio -- cmd.exe /c %LOCALAPPDATA%\Roblox\mcp.bat
```

Roblox also publishes an official Claude Code plugin: inside Claude
Code run `/plugin`, search **Roblox Studio**, install it.

Full official docs: https://create.roblox.com/docs/studio/mcp

## 5. Safety rules (read this part)

- **Only connect tools you trust.** MCP access means the AI can read
  and change your place. Never paste random "MCP server" commands
  from strangers into your terminal.
- **Keep a backup / use version control (Git).** Before a big AI
  session, commit your work or save a copy of the place. AI mistakes
  are easy to undo if you have a backup, painful if you don't.
- **Review changes in Studio** before publishing. Playtest what the
  AI built; don't publish blind.
- Never share your Roblox password or cookie with any AI or "helper".
  Nobody legitimate needs it. Ever.

## Troubleshooting

| Problem | Try |
|---|---|
| `claude: command not found` | Reopen terminal; reinstall per official docs |
| Claude can't see Studio | Studio open? MCP enabled? Restart both |
| Skills not loading | Check `~/.claude/skills/` contains folders with `SKILL.md` |
| It edited the wrong file | Undo in Git / Studio history; be more specific next prompt |
| Sign-in loop | Sign in in browser, then restart `claude` |

Next: [First game in 3 days](first-game-in-3-days.md) ·
[FAQ](faq.md)

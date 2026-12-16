# Templates

Copy these into a real project. Nothing here is a screenshot or a mock: each
file is the shape that works.

## What is here

| Path | Copy to | Purpose |
|---|---|---|
| `cursor-rules/roblox-luau.mdc` | `.cursor/rules/roblox-luau.mdc` | Cursor rules so the agent writes Luau your way |
| `claude/CLAUDE.md` | `CLAUDE.md` at repo root | Repo context for Claude Code and Codex |
| `project/default.project.json` | `default.project.json` | Rojo project mapping `src/` into Studio services |
| `toolchain/rokit.toml` | `rokit.toml` | Pinned Rojo, Wally, Selene, StyLua, luau-lsp |
| `toolchain/wally.toml` | `wally.toml` | Package manifest with the libraries worth starting with |
| `github/ci.yml` | `.github/workflows/ci.yml` | Build, lint, format and type-check on every push |
| `vscode/settings.json` | `.vscode/settings.json` | Editor defaults that match the linter |
| `obsidian-vault/` | your vault | Standalone note templates if you do not want the whole `vault/` |

## Order to apply

1. `rokit.toml`, then `rokit install`.
2. `default.project.json`, then `rojo serve`.
3. `wally.toml`, then `wally install`.
4. `selene.toml` and `stylua.toml` (create from the docs, keep defaults).
5. `CLAUDE.md` and the Cursor rule, so the agent knows the layout.
6. CI last, once a build succeeds locally.

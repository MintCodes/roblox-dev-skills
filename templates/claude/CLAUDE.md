# Project context

Roblox game built with Rojo. Studio is the build target, the filesystem is the
source of truth.

## Layout

```
src/
  server/    server scripts and services
  client/    local scripts and UI controllers
  shared/    modules required by both
assets/      source files for art, not shipped
default.project.json
rokit.toml
wally.toml
```

## Commands

```bash
rokit install          # install pinned tools
rojo serve             # live sync into Studio
rojo build -o build.rbxlx
wally install
selene src
stylua --check src
luau-lsp analyze --sourcemap sourcemap.json src
```

## Rules

- Server authority. The client requests, the server decides.
- Validate every remote on the server: type, range, ownership, cooldown.
- Typed Luau. No globals. `task.wait`, never `wait`.
- Player data only through the profile module.
- Read the matching skill in `skills/` before changing a system.
- Never invent a Roblox API. Use `skills/roblox-docs-retrieval`.
- Tests: `lune run tests/run` when present.

## Definition of done

- [ ] `rojo build` succeeds
- [ ] `selene src` clean
- [ ] `stylua --check src` clean
- [ ] Playtested in Studio, no errors in the output
- [ ] Works on the phone preset

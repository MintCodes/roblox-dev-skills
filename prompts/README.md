# The prompt library

Forty-eight prompts that work for Roblox development, grouped by job. Each one
is a specification, not a wish. Copy it, fill the angle brackets, and give the
agent the files it names.

## How to use a prompt

1. Pick the prompt that matches the job.
2. Replace every `<placeholder>`.
3. Add the constraint that matters most for your project.
4. Ask for the plan before the code, on anything bigger than one file.
5. Review the diff, not the summary.

## The rule behind all of them

An agent does not know your game. Every prompt below either tells it the
relevant facts or tells it where to look. A prompt that does neither produces
plausible code for a different game.

## Files

| File | Prompts | Use for |
|---|---|---|
| `core.md` | P-01 to P-12 | Planning, architecture, Luau, debugging, review |
| `systems.md` | P-13 to P-24 | Data, economy, combat, inventory, quests, trade, NPCs |
| `art-and-feel.md` | P-25 to P-36 | UI, Blender, VFX, animation, audio, lighting |
| `shipping.md` | P-37 to P-48 | Performance, analytics, monetization, publishing, live ops |

## The four prompt shapes

| Shape | Use when | Example |
|---|---|---|
| Implement with a spec | The shape is known | P-05 |
| Diagnose with the error | Something fails | P-09 |
| Review the diff | Before you merge | P-11 |
| Compare options | The decision is architectural | P-03 |

Everything else is a variation. If a prompt does not fit one of these, it is
probably two prompts.

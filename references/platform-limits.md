# Platform limits worth memorising

Every number here was copied from a Roblox documentation page fetched on
**2026-12-16**. Roblox changes limits without much ceremony, so treat this as
a starting point with a date, not scripture. Re-verify with
`skills/roblox-docs-retrieval` before you design against a number.

## Geometry

| Limit | Value | Source |
|---|---|---|
| Triangles per mesh | 20,000 maximum per individual mesh | `art/modeling/specifications` |
| Mesh geometry | Watertight, no exposed holes or backfaces | same |
| Topology | Quads where possible, no N-gons | same |
| Volume | No zero thickness, meshes need volume | same |
| Rig transforms | Bones frozen, scale 1,1,1, rotation 0,0,0 | same |

Practical target is far below 20,000. A prop at 2,000 to 5,000 triangles is
normal; a hero asset at 10,000 is a decision you should be able to defend.

## Particles and effects

| Limit | Value | Source |
|---|---|---|
| Particle lifetime | 20 seconds maximum, higher values are clamped | `effects/particle-emitters` |
| Flipbook layouts | 2x2, 4x4, 8x8, or custom with `FlipbookSizeX` / `FlipbookSizeY` | same |
| Mobile particle counts | Far lower than desktop; distant particles are culled | same |

## Audio

| Limit | Value | Source |
|---|---|---|
| File size | Under 20 MB | `audio/assets` |
| Duration | Under 7 minutes | same |
| Imports per 30 days, ID verified | 2,000 free audio assets | same |
| Imports per 30 days, unverified | 100 free audio assets | same |

## Performance

| Limit | Value | Source |
|---|---|---|
| Server heartbeat | Capped at 60 FPS for all experiences | `performance-optimization/identify` |
| Frame budget at 60 FPS | 16.67 ms per frame | same |
| Client default frame cap | 60 FPS; users can raise to 240 FPS on Windows | same |
| MicroProfiler | `Ctrl+Alt+F6` (`Cmd+Opt+F6`) | same |
| Developer Console | `F9` | same |
| Performance Stats | `Ctrl+Alt+F7` | same |

## Data

Full table in [`datastore-limits.md`](datastore-limits.md). The three that
cause incidents:

| Limit | Value |
|---|---|
| Value per key | 4,194,304 characters, measured as JSON |
| Writes to one key, all servers | 4 MB per minute |
| Requests queued per key | 30, then requests error |

## Documentation for agents

| Thing | Value | Source |
|---|---|---|
| Documentation pages | 2,341 | `docs/llms.txt` |
| Deprecated engine members | 595 | `reference/engine/deprecated.md` |
| Search endpoint | `https://create.roblox.com/docs/api/search?q=` | `docs/llms.txt` |
| Markdown mirror | append `.md` to any docs URL | same |
| Current guidance JSON | `https://create.roblox.com/docs/best-practices.json` | same |

## How to verify a limit

```bash
python3 skills/roblox-docs-retrieval/scripts/roblox_docs.py search "audio asset upload limit"
python3 skills/roblox-docs-retrieval/scripts/roblox_docs.py get audio/assets --grep "20 MB"
```

Quote the page and its `last_updated` date when you put a number in a design
doc, a skill or a pitch. A number without a date is a rumour.

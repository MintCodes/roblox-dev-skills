---
name: obsidian-game-vault
description: Use when setting up or maintaining an Obsidian vault as a Roblox game's design bible — GDD structure, UI reference boards, asset and monetization notes, playtest logs, decision log, devlog, templates, canvas game-loop maps, sync/git, and feeding vault context to Claude or Cursor. Triggers on "Obsidian vault", "GDD", "game design doc", "reference board", "devlog", or "decision log".
license: MIT
---

# Obsidian Game Vault

One vault that answers, months later: what is this game, why did we
decide that, where is that reference image, and what did playtesters
actually say. If it is not in the vault, it is a rumour.

## When to use

- Starting a game and needing a GDD that stays alive, not a dead doc.
- Organising reference images so UI and asset work can find them.
- Recording design decisions, playtests, and monetization plans.
- Preparing context to hand to Claude, Cursor, or a collaborator.
- Reviewing whether a vault is helping or has become a junk drawer.

## Do NOT use

- As a substitute for code comments, issue tracking, or version
  control of the game itself. The vault documents; it does not build.
- To store secrets: API keys, passwords, private player data, or
  unreleased credentials never belong in notes that sync and share.
- For copying other games' design docs or art into your vault as
  if they were yours. References are labelled references.
- To hoard: a vault nobody searches is worse than a smaller one.

## Inputs — collect before structuring

1. **Game concept** — one paragraph: genre, core loop, audience.
2. **Team size** — solo or collaborators; sharing changes sync choices.
3. **Existing material** — scattered docs, screenshots, chat decisions
   worth migrating (and much that is not).
4. **Tools in play** — Studio, Blender, Figma, Cursor/Claude, git host.
5. **Cadence** — how often you will realistically write: daily devlog
   or weekly summary? Design for the honest cadence.
6. **Sharing boundary** — what may leave the vault (public devlog)
   vs what stays private (monetization numbers, unannounced plans).

## Folder structure

```text
Vault/
  00 Inbox/            <- everything lands here first, sorted weekly
  01 Design/           <- GDD core: concept, pillars, game loop
  02 Systems/          <- one note per system (combat, economy...)
  03 UI References/    <- reference images + annotated boards
    images/            <- the actual image files
  04 Assets/           <- asset cards, licence notes, export settings
  05 Monetization/     <- gamepasses, products, pricing reasoning
  06 Playtests/        <- dated sessions, findings, fixes
  07 Launch/           <- checklist, store page copy, update plans
  Templates/           <- note templates (below)
  Devlog/              <- dated entries, public-safe subset marked
  Decisions/           <- decision log, one note per decision
  _attachments/        <- screenshots and files not in 03
```

Rules that keep it alive:

- Numbered prefixes keep order stable in every file browser.
- Inbox is a landing pad, not a home: empty it on a schedule.
- One note, one topic. A 4,000-word "design" note helps no one;
  split and link.
- File names are titles humans search for: `Shop UI References.md`,
  not `notes-final-v2.md`.

## Workflow

### Step 1 — Create and configure the vault

1. New vault inside the project folder (or beside it, if the game
   repo and notes repo sync separately — decide once, write it down).
2. Enable core plugins you will actually use: Templates, Canvas,
   Daily Notes (for devlog), Backlinks, Graph view (occasionally).
3. Set attachment folder to `_attachments` (and `03 UI References/
   images` for reference art) so images stop scattering.
4. Install the templates from this skill into `Templates/`.
5. Write the home note: concept paragraph, links to pillars, loop
   canvas, current milestone, and "start here" for collaborators.

### Step 2 — Write the GDD core (01 Design)

Keep the GDD as linked notes, not one scroll:

- `Concept.md` — genre, audience, fantasy, comparable games
  (labelled as comparisons, with what you take and avoid).
- `Pillars.md` — 3–5 design pillars; every feature must serve one.
- `Game Loop.md` — the loop in words, linking to the canvas.
- `Progression.md` — what grows, in what order, gated by what.
- `Scope.md` — in / out / later lists. The "out" list saves projects.

Update pillars rarely and deliberately; a pillar change is a
decision-log entry, not a quiet edit.

### Step 3 — Systems notes (02 Systems)

One note per system using the system template: purpose, player
experience, rules, numbers (with reasoning), UI needs, asset needs,
open questions, links to decisions and playtests that touched it.

Numbers in the vault are *design intent*. When live game numbers
differ, note both and why — silent drift between doc and game is
how balancing arguments start.

### Step 4 — UI reference board (03 UI References)

This folder feeds the roblox-ui-design skill directly.

1. Save reference images into `03 UI References/images/` with
   descriptive names: `shop-grid-dark-navy.png`, not `IMG_2041.png`.
2. One board note per screen (`Shop References.md`) embedding the
   images with annotations under each: what to take (layout, colour,
   type), what to avoid, source game/site labelled as reference.
3. Add your direction paragraph and token list once decided.
4. Link the board from the system note that needs the screen, and
   from the UI spec when it exists.
5. Screenshot your own UI at each device pass and file beside the
   references — before/after pairs teach faster than memory.

Workflow loop: collect references → annotate → direction paragraph →
Figma/Studio build (roblox-ui-design skill) → device screenshots back
into the board note → rubric score recorded.

### Step 5 — Assets register (04 Assets)

- One asset card per asset (template from blender-to-roblox-assets):
  studs, triangles, textures, collision, licence, asset IDs, files.
- Licence notes filed here, with source links/screenshots.
- Export settings that worked (FBX global_scale etc.) in one
  `Pipeline Settings.md` so the recipe survives a new machine.

### Step 6 — Monetization notes (05 Monetization)

- One note per gamepass/product: what it grants, price reasoning,
  what free players still get, anti-pay-to-win guardrails you set.
- Pricing experiments: date, change, observed result, decision.
  Record observations plainly; do not invent conversion statistics.
- Keep this folder private by default when sharing vault subsets.

### Step 7 — Playtests (06 Playtests)

One dated note per session using the playtest template:

- Build/version, who played (roles, not private personal data),
  tasks given, what they did, where they got stuck, verbatim quotes
  worth keeping, severity, fix decided, link to decision if any.
- Separate observation from interpretation. "Clicked sell three
  times" is data; "UI is confusing" is a hypothesis.
- Weekly: roll repeated findings into system notes; a finding that
  appears in three sessions outranks a loud opinion in one.

### Step 8 — Launch (07 Launch)

- Launch checklist note, store page copy drafts, icon/thumbnail
  iterations with screenshots, update roadmap, post-launch watchlist.
- Link checklist items to the notes that prove them done.

### Step 9 — Canvas for the game loop

1. Create `Game Loop.canvas` in 01 Design.
2. Nodes: each loop beat (spawn → earn → upgrade → unlock → repeat),
   each linking to its system note. Arrows show flow and gating.
3. Add economy sources/sinks as separate coloured nodes; if sinks
   are missing, the canvas shows it before players do.
4. Screenshot the canvas into devlogs and pitch material; keep the
   canvas itself as the editable source.
5. Revisit after every major playtest: does the real loop match?

### Step 10 — Devlog and decision log

**Devlog** (`Devlog/YYYY-MM-DD.md` or weekly): what changed, what
was learned, one screenshot, next step. Mark public-safe entries;
the private vault version can be franker than the public post.

**Decision log** (`Decisions/`): one note per significant decision:

```markdown
# Decision: <title>
Date: <date>   Status: active / superseded by [[...]]
Context: <situation and options considered>
Decision: <what was chosen>
Reasoning: <why, including what was rejected>
Consequences: <what this commits us to>
```

When a decision is reversed, mark it superseded and link forward —
never delete it. Future-you needs the reasoning, not just the result.

### Step 11 — Linking discipline

- Link generously with `[[wikilinks]]`: system ↔ UI board ↔ asset
  cards ↔ playtests ↔ decisions. Backlinks then answer "what
  touches the shop?" without searching.
- Link the first mention in each note; do not link every repetition.
- Broken links are a to-do list: either write the note or remove
  the link during weekly inbox processing.
- Tags for cross-cutting states only: `#needs-playtest`,
  `#blocked`, `#public-safe`. Folders organise; tags flag.

### Step 12 — Sync and git

Choose one primary method; mixing sync systems causes conflicts.

| Method | Fits | Watch out for |
|---|---|---|
| Obsidian Sync (paid) | Multi-device, collaborators | Cost; still back up |
| Git (private repo) | Solo dev, version history, Cursor/Claude access | Merge conflicts on binary images; commit discipline |
| Cloud drive folder | Simple, already paid for | Conflict copies; slow with many images |

- With git: `.gitignore` workspace/cache files, commit at session
  end with plain messages, keep large binaries considered (reference
  images are usually fine; raw video is not).
- Whatever you choose: one backup that is not the sync. Sync
  propagates deletions faithfully.
- Decide the sharing boundary before inviting anyone: whole vault,
  or exported subsets (public devlog, collaborator pack)?

### Step 13 — Feeding vault context to Claude / Cursor

The vault is only useful to AI tools if you hand over the right slice.

1. **Curate a context pack**, do not dump the vault: home note,
   pillars, relevant system note, UI board note, recent decisions,
   latest playtest. Five linked notes beat fifty random ones.
2. In Cursor: open the vault folder (or add it to the workspace)
   and reference notes with @-mentions per task; keep a
   `CONTEXT.md` in the vault root listing the canonical notes.
3. With Claude: paste or attach the context pack, state the task,
   and ask for output in the vault's template format so results
   file cleanly back into the right folder.
4. Tell the assistant the rules: pillars are constraints, decisions
   marked active are settled, numbers are intent unless labelled
   live, references are inspiration not assets to copy.
5. File AI output back as notes with source/date; review before it
   becomes "the design". Unreviewed generated text in the GDD is
   how phantom features are born.
6. Never include secrets, keys, or private player data in context
   packs. Check the pack before sending, every time.

## Decision tables

### Note, canvas, or spreadsheet?

| Content | Home |
|---|---|
| Rules, reasoning, specs | Note (Markdown) |
| Game loop, economy flow, screen map | Canvas |
| Balancing numbers with formulas | Spreadsheet, linked + summarised in note |
| Reference images | Board note with embeds |
| Task tracking | Issue tracker / checklist note, not the GDD |

### Where does this go?

| Item | Folder |
|---|---|
| Screenshot of a shop you like | 03 UI References (+ board note) |
| "Players kept missing the quest button" | 06 Playtests, then system note |
| Gamepass price reasoning | 05 Monetization |
| "We chose Scale-based UI, no Offset" | Decisions |
| Half-formed feature idea | 00 Inbox, sorted weekly |

## 100-point rubric

| Area | Points | Full marks look like |
|---|---:|---|
| Structure | 15 | Folders as above, inbox processed, names searchable |
| GDD core | 15 | Concept, pillars, loop canvas, scope all current |
| Reference boards | 15 | Annotated images feeding UI work, own screenshots filed |
| Systems & assets | 15 | Templated notes, asset cards with licences |
| Playtests & decisions | 15 | Dated, observation separated, superseded marked |
| Linking | 10 | Backlinks answer cross-cutting questions |
| Sync & backup | 10 | One sync method, separate backup, boundary clear |
| AI context readiness | 5 | CONTEXT.md + context-pack habit, no secrets |
| **Total** | **100** | |

## Templates

### Short template — inbox capture

```markdown
# <idea/observation in one line>
Date: <date>  Source: <playtest/chat/shower>
Detail: <2-5 lines>
Next: file to <folder> / decide / discard
```

### Full template — system note

```markdown
# System: <name>
Pillar served: [[Pillars]] — <which>
## Player experience
What the player feels/does, in plain language.
## Rules
Mechanics, states, failure cases.
## Numbers (design intent)
Values + reasoning. Live values if different, with date.
## UI needs
Screens, linking [[... References]] boards.
## Asset needs
Linking asset cards in 04 Assets.
## Open questions
- [ ] ...
## History
Decisions and playtests that changed this system, linked.
```

### Additional templates to keep in Templates/

- **Playtest**: date, build, testers (roles), tasks, observations,
  quotes, severity, fixes, links.
- **Decision**: as in Step 10.
- **Devlog**: changed, learned, screenshot, next.
- **Asset card**: as in blender-to-roblox-assets.
- **UI board**: screen name, embedded references with annotations,
  direction paragraph, tokens, own screenshots, rubric score.
- **Monetization item**: grant, price reasoning, free-player impact,
  experiment log.

## Synthetic examples (labelled — invented for illustration)

### Example A — synthetic: tycoon vault at week 3

A fictional solo tycoon project: inbox emptied Fridays, pillars note
("build visibly, earn often, no pay-to-win"), loop canvas with cash
source/sink nodes, shop reference board with 6 annotated images
feeding a Scale-based shop build, two playtest notes showing players
missed the upgrade button — decision logged to move it into the
thumb zone, system note updated, old decision marked superseded.

### Example B — synthetic: context pack for a UI task

A fictional request to Claude includes: CONTEXT.md, Pillars.md,
Shop system note, Shop References board, latest playtest note.
Prompt states pillars as constraints and asks for a screen spec in
the vault's UI template. Output filed to 03 UI References after
review; two invented prices in the draft caught and corrected
against the monetization note before filing.

## Failure modes

- **Junk-drawer inbox** — capture without weekly sorting; search
  becomes archaeology.
- **One mega-GDD note** — unsearchable, un-linkable, always stale.
- **Unannotated reference dumps** — 200 screenshots, no idea why any
  were saved; UI work starts from zero anyway.
- **Decisions in chat only** — reasoning lost; same argument monthly.
- **Doc/game drift** — vault numbers silently differ from live game.
- **Secrets in notes** — keys sync to every device and collaborator.
- **Sync conflicts** — two sync systems fighting; conflict copies
  treated as current.
- **AI output filed unreviewed** — phantom features enter the GDD.
- **Private data in playtests** — real names/contact details of
  testers stored without need or consent.

## Prompt snippets

```text
"Context pack attached: pillars, shop system, shop references,
latest playtest. Draft the shop screen spec in our UI template.
Pillars and active decisions are constraints; flag conflicts."
```

```text
"Turn these playtest observations into a dated playtest note using
the template. Separate observation from interpretation."
```

```text
"Audit this vault folder listing against the rubric. Score each
area and name the three highest-value fixes."
```

```text
"Summarise active decisions touching [[Economy]] from the decision
log, with dates. Do not summarise superseded ones as current."
```

## Metrics to track

- Inbox age: oldest unsorted item (target: under a week).
- Notes updated in the last 30 days vs total (staleness signal).
- Playtest findings rolled into system notes (count per month).
- Decisions logged vs decisions you remember making (gap = leakage).
- Time to answer "why is it like this?" from the vault alone.

No industry statistics are claimed; measure your own vault.

## Tools

- Obsidian (core plugins: Templates, Canvas, Daily Notes, Backlinks).
- Git + private remote, or Obsidian Sync, or cloud drive — one primary.
- Screenshot tool for device passes and canvas exports.
- Claude / Cursor with the vault as context source (Step 13).
- Image compression for reference boards if the vault grows heavy.

## Guardrails

- No secrets, keys, passwords, or private player data in the vault.
- References labelled with source; never presented as own work.
- Monetization and unannounced plans private by default.
- One sync method + one independent backup.
- AI-generated content reviewed and dated before it becomes design.
- Supersede decisions; do not delete history.

## Checklist

- [ ] Folder structure created; attachment folders set
- [ ] Home note with concept, pillars, loop, milestone links
- [ ] Templates installed (system, playtest, decision, devlog,
      asset card, UI board, monetization)
- [ ] GDD core written: concept, pillars, loop canvas, scope
- [ ] Reference boards annotated, images descriptively named
- [ ] Asset cards with licence notes; pipeline settings recorded
- [ ] Monetization notes private; pricing reasoning written
- [ ] Playtest template in use; observations separated
- [ ] Decision log started; superseding habit agreed
- [ ] Linking: systems ↔ boards ↔ assets ↔ playtests ↔ decisions
- [ ] Sync chosen (one method); backup separate; boundary written
- [ ] CONTEXT.md lists canonical notes for Claude/Cursor packs
- [ ] Weekly inbox processing scheduled

## Ask first

- Before sharing the vault or any subset outside the team.
- Before restructuring folders mid-project (links and habits break).
- Before migrating large existing archives — sample first, migrate
  what earns its place.
- Before putting monetization or launch dates in public devlogs.
- Before letting an AI tool edit vault notes directly vs proposing.

## Edge cases

- **Team growth** — add ownership per folder and a change note habit;
  solo conventions break silently at three people.
- **Vault in the game repo** — convenient for Cursor context; watch
  repo size with images and keep private notes out of public repos.
- **Huge reference collections** — compress, prune quarterly, keep
  annotations; unannotated images are the first to go.
- **Pivoting the game** — archive old pillars/loop with dates, start
  new core notes; do not overwrite history into confusion.
- **Offline work** — sync conflicts on reconnect; resolve by reading
  both versions, never by picking the newer timestamp blindly.

## Handoffs

- To **roblox-ui-design**: reference board note + direction paragraph
  + tokens; receive device screenshots and rubric scores back.
- To **blender-to-roblox-assets**: asset needs from system notes;
  receive asset cards, licence notes, pipeline settings back.
- To monetization work: 05 Monetization notes as the pricing record.
- To launch work: 07 Launch checklist linked to proving notes.
- To Claude/Cursor sessions: curated context pack (Step 13).

## Install

Copy this folder into your skills directory:

```text
skills/obsidian-game-vault/SKILL.md
```

Create the vault itself in your project area using the folder
structure above; the skill is the recipe, not the vault.

## FAQ

**How much writing is enough?**
Enough that a decision can be reconstructed in three months:
context, choice, reasoning. Two honest paragraphs beat two pages.

**Git or Obsidian Sync?**
Git if you want version history and easy AI-tool access and can
commit regularly; Sync if multi-device simplicity matters more.
Either way, keep a separate backup.

**Should the GDD be one document for sharing?**
Keep linked notes as the source; export/concatenate a snapshot when
someone needs one file, and date the snapshot.

**What goes in the inbox vs straight to a folder?**
If you know its home in under five seconds, file it directly.
Everything else: inbox, sorted weekly without mercy.

**Can Claude/Cursor just read the whole vault?**
Technically sometimes; usefully, no. Curated context packs give
better answers and keep private folders private.

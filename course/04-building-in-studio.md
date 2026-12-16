# Module 04 — Building in Studio: Maps That Feel Good to Walk Around

**Zero to Hero · Roblox Dev Skills course** · **You need:** Roblox Studio installed and an account. No scripting yet. · **You will finish with:** a small greybox map you can walk around, with basic terrain, decent lighting, and a playtest checklist you actually used.

> **Honest note before we start:** building is a skill you learn by walking around your own maps and noticing what feels wrong. This module teaches
> you the order of work professionals use, in plain language. It will not make your first map beautiful. It will make your first map *playable* —
> which matters much more.

| ⬅ Previous | Next ➡ |
|---|---|
| [Module 03 — Game Design](03-game-design.md) | [Module 05 — Scripting in Luau](05-scripting-luau.md) |


## 1. The big idea: greybox first, pretty later

New builders open Studio, find a cool free model, and decorate for three hours. Then they press Play and discover the map is boring, confusing, or
impossible to walk through. All that decoration was wasted.

The fix is an order of work:

| Step | What you do | What it looks like |
|---|---|---|
| 1. Layout | Decide where players go and why | Sketch on paper / in your vault |
| 2. Blockout (greybox) | Build the shapes with plain blocks | Ugly grey boxes, correct sizes |
| 3. Playtest the blockout | Walk it. Fix distances and routes | Still ugly, now fun to move in |
| 4. Terrain & shapes | Hills, water, ramps, real geometry | Starting to look like a place |
| 5. Lighting & mood | Sun, sky, fog, colours | It feels like a time of day |
| 6. Assets & detail | Trees, crates, signs, props | It looks finished |
| 7. Sound, animation, VFX | The "alive" layer | It feels finished |
| 8. Performance pass | Make sure phones can run it | It runs for everyone |

Every step in this module follows that order. If you catch yourself choosing a wallpaper texture before you have walked your map, stop and go back a
step.

**Synthetic example (invented for this lesson):** imagine a game called *Coin Caves*. Players spawn in a village, run into a cave, grab coins, and run
back before a timer ends. Everything in this module uses Coin Caves as the example map. It is not a real game; it is a teaching prop.


## 2. Set up your place properly

### 2.1 Create the place

1. Open Roblox Studio. Sign in.
2. Choose **New → Baseplate** (the flat template, not a themed one). Templates with pre-built stuff teach you nothing and hide settings.
3. Immediately save: **File → Save to Roblox** and name it something like `Coin Caves — DEV`. The `DEV` reminds you this is your workshop, not the
   public game.
4. Turn on autosave awareness: Studio saves recovery files, but that is not a backup. Press **Ctrl+S** (Cmd+S on Mac) after every chunk of work you
   would hate to redo.

### 2.2 Learn the five panels you actually need

| Panel | Where | What it is for |
|---|---|---|
| Explorer | Right side (View tab → Explorer) | The list of everything in your game |
| Properties | Right side, under Explorer | Settings of the thing you selected |
| Toolbox | Left side (View → Toolbox) | Free models, meshes, audio, decals |
| Output | Bottom (View → Output) | Error messages. Your best friend later |
| Home / Model tabs | Top ribbon | Move, scale, rotate, insert parts |

If a panel disappears, it is almost always in the **View** tab. Do not panic-delete things to "fix" a missing panel.

### 2.3 The three tools that build everything

- **Move** (arrow keys / drag handles) — position.
- **Scale** — size. Drag the coloured dots on a part.
- **Rotate** — turn. Hold **Shift** while rotating to snap to 15-degree steps, which keeps things tidy.

Two habits that separate tidy builders from messy ones:

1. **Snap to grid.** In the Model tab, keep grid snap ON (1 stud is a good default). Parts that line up exactly look professional; parts off by 0.37
   studs look broken and cause weird collision.
2. **Name and group.** Select related parts → **Ctrl+G** to group into a Model. Rename `Part` to `CaveEntrance`. Future-you, hunting through 400
   objects called `Part`, will be grateful.

> **Checkpoint 1:** You have a saved baseplate place, Explorer and Properties visible, grid snap on, and you can insert a Part (Home tab → Part), move
> it, scale it, rotate it, group it, and rename it. If any of that is fuzzy, spend ten minutes here. It pays for itself all module.


## 3. Think in studs, test by walking

Roblox measures distance in **studs**. A standard character is about 5 studs tall and walks at 16 studs per second by default.

Useful ruler numbers (approximate, for a default character):

| Thing | Size that usually feels right |
|---|---|
| Doorway width | 4–6 studs |
| Doorway height | 7–9 studs |
| Room ceiling | 10–14 studs |
| One floor of a building | 12–16 studs |
| Corridor width (two players passing) | 6–8 studs |
| Jump height reach | ~7 studs up is comfortable; more is a wall |
| Run between "interesting things" | Under ~10 seconds, or it feels empty |

These are starting points, not laws. The real test is always: **press Play (F5) and walk it as a player.** Builders fly around with the camera and
think distances are fine. Players walk, and walking is slower and lower than flying. Every layout decision in this module gets checked on foot.

For the deeper version of this — routes, loops, sightlines — read the skill: [roblox-map-building](../skills/roblox-map-building/SKILL.md).


## 4. Layout: draw the map before you build it

### 4.1 The loop diagram

Before touching Studio, answer three questions on paper or in your vault (see the [obsidian-game-vault](../skills/obsidian-game-vault/SKILL.md) skill
if you use the vault in this repo):

1. **Where do players start?** (spawn)
2. **Where do they want to go?** (the goal: coins, enemies, shop)
3. **How do they get back, and what choices do they make on the way?**

Draw boxes and arrows. That drawing is called a **loop diagram**, because good maps are loops, not straight lines. A straight corridor has one
decision: forward. A loop has choices: left or right, risky shortcut or safe long way.

**Synthetic example — Coin Caves loop diagram (text version):**

```text
[Village spawn] ──► [Bridge] ──► [Cave mouth] ──► [Coin chamber]
       ▲                                                  │
       └──────── [Waterfall slide back down] ◄────────────┘
       └── shortcut: [Cliff path, narrow, faster, fall = restart]
```

Notice the two routes back: the safe slide and the risky cliff. That one choice makes the map replayable. You do not need ten areas; you need one loop
with one interesting choice.

### 4.2 Landmarks

Players navigate by landmarks, not by memory of corridors. Give each area one thing you can see from far away: a tall tower, a glowing cave mouth, a
big tree. Rule of thumb: **from anywhere in your map, a player should be able to see something that tells them where they are.** If every corner looks
the same, players get lost and blame the game, not themselves. They are right to.

### Exercise 1 — Draw before you build (15 minutes)

Draw a loop diagram for a map of your own idea (or copy Coin Caves). It must have: a spawn, a goal, two different routes between them, and one
landmark per area. Keep it to 3–5 areas. If your drawing has twelve areas, you are designing a game you will never finish — cut it down now, while
cutting is free.


## 5. Blockout: build the ugly version on purpose

Now build your diagram with plain parts. Rules for blockout:

- **One colour.** Grey or a single flat colour per area. Colour is decoration; decoration comes later.
- **Big simple shapes.** A house is one box with a wedge roof. A cave is a tunnel of boxes. Detail is banned at this stage.
- **Correct sizes, rough shapes.** Doorways you can walk through, jumps you can actually make, ceilings you do not bonk.
- **SpawnLocation first.** Insert a SpawnLocation where players start, so Play drops you in the right place.
- **Invisible walls are allowed** to block off unfinished edges — but mark them bright red so you remember to remove or replace them. (Later you will
  make them transparent; for now, visible and ugly is honest.)

Step by step for Coin Caves (synthetic example, follow along or adapt to your own diagram):

1. Flatten or keep the baseplate as the village ground. Put the SpawnLocation on it.
2. Build the bridge: one long thin box over a gap. Add two side rails from thin boxes — falling off by accident is frustrating, falling off because
   you took a risk is fun. Rails make the safe route safe.
3. Build the cave mouth: two tall boxes and one box across the top, like a stone doorway. Make it BIG — it is your landmark.
4. Build the coin chamber: a room of boxes with a raised platform in the middle. Put a few glowing yellow cylinders on it as pretend coins. (Real coin
   scripting is Module 05.)
5. Build the slide back: a long wedge (Home → Part → Wedge) angled down toward the village.
6. Build the cliff path: a narrow walkway along a wall, no rails. This is the risky shortcut.

### Playtest the blockout — the most important 10 minutes

Press **F5**. Walk the whole loop. Ask:

- [ ] Can I get from spawn to goal without jumping where I shouldn't have to?
- [ ] Is any walk boring-long? (Count seconds. Over ~10 seconds of nothing = shrink it or add something.)
- [ ] Can I see a landmark from everywhere?
- [ ] Do I ever get stuck on geometry, or fall through a gap?
- [ ] Is the risky route actually faster? If not, nobody will use it.
- [ ] Does the map make sense with zero signs or instructions?

Fix problems by moving boxes. This is why blockout exists: moving a grey box takes five seconds; moving a decorated building takes an hour and breaks
twelve things.

> **Checkpoint 2:** You can walk your full loop in Play mode, both routes work, and you fixed at least one thing you only noticed on foot. Write what
> you changed in your devlog — that habit is worth more than the map.


## 6. Terrain: when the ground should not be flat

Parts are perfect for buildings, bridges, and caves. For hills, valleys, beaches, and islands, use **Terrain** (Home tab → Terrain Editor / Editor
button).

Beginner-safe terrain workflow:

1. **Generate or paint big shapes first.** Use the Fill / Add tools with a large brush to raise a hill or carve a valley. Think "landmass", not
   "detail".
2. **Smooth everything.** The Smooth tool is your eraser for ugly spikes. Real ground is mostly smooth.
3. **Paint materials last.** Grass, rock, sand, snow — paint after the shape is right, with the Paint tool.
4. **Water is terrain too.** Fill a low area with the Water material. Players can swim in it automatically.
5. **Keep terrain under your buildings flat.** A house on a slope looks broken. Flatten a pad first, then build.

Honest warnings:

- Terrain is **heavy**. A giant detailed terrain map can lag on phones. Small and smooth beats huge and spiky.
- Terrain collision can feel bumpy on steep slopes. If players must walk somewhere precisely (a path, an arena), flat parts often feel better.
- Do not use terrain for indoor floors, ever. Parts.

The map-building skill goes deeper on terrain, streaming, and layout: [roblox-map-building](../skills/roblox-map-building/SKILL.md).

### Exercise 2 — One hill, one pond (20 minutes)

On a copy of your place (or a corner of it): raise one smooth hill you can walk up without jumping, carve one pond with water, paint grass on the hill
and sand at the water's edge. Then walk it. If you slide down the hill or get stuck at the pond edge, smooth and retry. That fiddling *is* the skill.


## 7. Lighting: the cheapest way to make a map look good

Lighting changes mood more than any model you can download, and it costs almost no performance if you keep it simple. Summary version here; full
version in [roblox-lighting-atmosphere](../skills/roblox-lighting-atmosphere/SKILL.md).

### 7.1 The beginner recipe

1. Select **Lighting** in Explorer. Look at its Properties.
2. **ClockTime** — time of day. `14` is bright afternoon, `17.5` is golden evening, `0` is midnight. Start at 14 while building so you can see; set
   the real mood later.
3. **Technology** — leave on the default for now. (ShadowMap / Future look better but cost more on weak devices. Learn the trade-off in the lighting
   skill before changing it.)
4. **Ambient / OutdoorAmbient** — the base light colour in shadow. Slightly blue-grey looks natural outdoors; pure black shadows look harsh and hide
   your map.
5. Add an **Atmosphere** object (hover Lighting → + button → Atmosphere) for distance haze. Small Density values (like 0.2–0.35) make far-away things
   fade gently, which makes maps feel bigger.
6. Add a **Sky** if you want a specific skybox, or keep the default while learning.

### 7.2 Light objects

| Object | Use it for | Beginner tip |
|---|---|---|
| PointLight | Lamps, torches, glowing coins | Inside a part; set Range ~12–20 |
| SpotLight | Streetlights, stage lights | Aim it with the part's rotation |
| SurfaceLight | Glowing panels, windows | Emits from one face of a part |

Every light costs performance, especially with shadows on. **Shadows on a few hero lights, off on the rest** is a good rule. A cave lit by three
torches with shadows looks great; forty shadow-casting lights will cook a phone.

**Synthetic example:** Coin Caves at ClockTime 17.5, warm sun, slight haze, dark cave interior with two orange PointLights at the coin chamber. Same
grey boxes, completely different feeling. That is why lighting comes before decoration in the order of work — it might tell you the map already looks
good enough.

> **Checkpoint 3:** Your map has a deliberate time of day, shadows you can still see into, and at most a handful of shadow-casting lights. Take a
> screenshot. Compare it to your grey blockout screenshot. That difference is lighting, and it was nearly free.


## 8. Assets: free models, the Toolbox, and not getting scammed

### 8.1 Using the Toolbox safely

The Toolbox (Creator Store) has free models, meshes, decals, and audio made by other people. Used well, it saves hours. Used badly, it ruins games.
Rules:

1. **Prefer official / verified creators** where you can. Random free models can contain scripts — and scripts can contain backdoors that let
   strangers admin your game. This is a real, common way beginner games get destroyed.
2. **After inserting any model, expand it in Explorer and look for Scripts.** If a decorative tree contains a Script you did not expect, delete the
   script or the model. A tree does not need code.
3. **Check the triangle/part count.** A "free castle" with 30,000 parts will lag everyone. Select it and look at how many children it has. Hundreds of
   parts for one prop is a red flag.
4. **Match your style.** One realistic tree in a blocky map looks like a mistake. Consistency beats detail.
5. **Credit and licences:** free on the Creator Store generally means usable in Roblox games, but do not rip assets from other games or upload other
   people's work as your own. When in doubt, build it yourself from parts — you will learn more anyway.

### 8.2 Building your own props from parts

Most props are 3–10 boxes: a crate is one box with a wood texture; a lamp post is a cylinder, a sphere, and a PointLight; a sign is a thin box with a
SurfaceGui (text on a part — UI skills come in Module 06). Building props yourself keeps your style consistent and your part count low. Set `Anchored`
on for anything that should never fall over — which is almost everything in a map. Unanchored scenery collapses the moment physics touches it, usually
during your best playtest.

Materials (Properties → Material) do a lot of visual work for free: Wood, Brick, Concrete, Grass, Neon (glows — use sparingly, it is the Comic Sans of
Roblox materials), SmoothPlastic for clean blocky style. Colour + material + lighting will carry a map surprisingly far before you need meshes at all.


## 9. The Blender pipeline (summary — when parts are not enough)

Some shapes are painful in parts: a curved sword, a low-poly tree with branches, a character hat, a smooth rock. Those are made in **Blender** (free
3D software) and imported as **meshes**.

The pipeline in one breath:

1. Model it in Blender, keeping it **low-poly** (few triangles). Roblox is not a movie renderer; a 500-triangle tree looks fine.
2. **Apply transforms** and set the origin sensibly, so it imports at the right size and rotation.
3. Export as **FBX** (or OBJ for very simple things).
4. In Studio: **Home → Import 3D**, or upload via the Creator Dashboard / Asset Manager, then insert the MeshPart.
5. Scale it against a character, set collision sensibly (CollisionFidelity), anchor it, and texture it with a simple colour or a UV texture.

Scale is the number one beginner Blender mistake: the model imports the size of a house or the size of an ant. Model with a character reference and
check in Studio early, with an ugly test export, before spending hours detailing.

Full workflow, triangle budgets, UVs, and Blender MCP options: [blender-to-roblox-assets](../skills/blender-to-roblox-assets/SKILL.md). Do not start
Blender until your blockout is fun. A beautiful sword in a boring map is still a boring game.


## 10. The "alive" layer: animation, VFX, sound

Once the map plays well and looks decent, three skills make it feel alive. You do not need them in this module — know they exist and where they live:

| Layer | What it adds | Skill |
|---|---|---|
| Animation | Doors that swing, NPCs that wave, tools that slash | [roblox-animation](../skills/roblox-animation/SKILL.md) |
| VFX / particles | Sparkles on coins, waterfall mist, hit effects | [roblox-vfx-particles](../skills/roblox-vfx-particles/SKILL.md) |
| Sound | Footsteps, cave drips, background music, UI clicks | [roblox-sound-design](../skills/roblox-sound-design/SKILL.md) |

Beginner guidance: **sound first.** One looping ambient track and two or three interaction sounds change how a game feels more than a week of
decorating. Keep volumes low, use only audio you have the rights to (Creator Store audio with clear licensing, or your own), and remember many players
play muted — never hide important information in sound alone.

Particles follow the same rule as lights: a few, placed with intent, beat a fog machine everywhere. Every effect is performance you are spending;
spend it where players look.


## 11. Performance: your map must run on a cheap phone

Most Roblox players are on phones and tablets, not gaming PCs. A map that runs at 60 FPS on your computer and 12 FPS on a phone is a map most players
will leave. Habits that keep you safe:

| Habit | Why |
|---|---|
| Keep total part count modest (aim: thousands, not tens of thousands) | Every part is drawn and collided |
| Anchor scenery; unanchor only what must move | Physics on static stuff is wasted work |
| Turn off `CanCollide` on pure decoration (grass tufts, small stones) | Collision checks cost; decoration rarely needs them |
| Turn off `CastShadow` on small/decorative parts | Shadows are expensive |
| Reuse the same meshes/materials | Shared assets load once |
| Avoid huge transparent parts and stacked glass | Transparency is costly to draw |
| Keep terrain smooth and not gigantic | Terrain detail is heavy on mobile |
| Test on the lowest settings (Studio → graphics quality low) | If it is playable ugly, it is playable pretty |

Studio helps you measure: **View → Stats** (or F9 in Play for the developer console) shows FPS and memory. You do not need to understand every number
yet. Watch FPS while walking your map; if it tanks in one area, that area has too much stuff. The map-building skill covers streaming (loading parts
of big maps only when near) when your maps outgrow one screen: [roblox-map-building](../skills/roblox-map-building/SKILL.md).

> **Checkpoint 4:** Walk your map with graphics quality turned down. Still smooth? Still readable? Then your map is honest. If it only works on max
> settings, it does not work yet.


## 12. Playtesting builds (not just your own walking)

You are the worst judge of your own map: you know where everything is. Playtesting means watching someone who does not.

1. **Solo pass:** walk the loop pretending you have never seen it. Where would a new player go first? Is that where the fun is?
2. **Friend pass:** publish the place as **private** or invite a friend to a test session (Home → Game Settings → Permissions, or use Team Create
   carefully with people you trust). Say nothing. Watch where they go, where they get stuck, what they ignore. Their confusion is data; do not argue
   with it.
3. **Write it down.** One line per problem: "Mia didn't see cave mouth, walked past it twice." Then fix the map, not Mia. The vault playtest template
   in this repo (`vault/06 Playtests/`) is built for exactly this.
4. **Change one thing, retest.** If you change five things and it gets better, you do not know which one mattered.

Common beginner map problems and their real fixes:

| Symptom | Usual cause | Fix |
|---|---|---|
| Players get lost | No landmarks, same-looking areas | One tall/bright landmark per area |
| Players quit early | First fun thing is too far away | Move goal closer; fun in first 30 seconds |
| Players fall off everything | No rails on the *safe* route | Rails where falling is an accident |
| Map feels empty | Long walks between interests | Shrink distances; add a choice or view |
| Map lags on phones | Too many parts/lights/shadows | Performance pass, Section 11 |
| Players clip through walls | Gaps, thin parts at speed | Thicken walls; check corners at a run |


## 13. Mini-project: finish the Coin Caves blockout (or yours)

Put it together. Build (or finish) a map with:

- [ ] A loop diagram you drew before building
- [ ] Spawn, goal, two routes (one safe, one risky), landmarks
- [ ] Greybox walked and fixed at least once
- [ ] One terrain feature (hill, pond, or valley) *or* a reason your map is better all-parts
- [ ] Deliberate lighting: time of day, readable shadows, few shadow lights
- [ ] Props built by you or Toolbox assets you inspected for scripts and part count
- [ ] Anchored scenery, decoration without collision/shadows
- [ ] One friend (or honest solo) playtest, written down
- [ ] Saved, named, and screenshotted for your devlog

If you can tick every box, you build maps the way working devs do: layout, blockout, test, dress, light, optimise. The maps get bigger from here; the
order never changes.


## Where to go deeper

- [roblox-map-building](../skills/roblox-map-building/SKILL.md) — layout, terrain, streaming, performance in full
- [roblox-lighting-atmosphere](../skills/roblox-lighting-atmosphere/SKILL.md) — lighting tech, atmosphere, mood recipes
- [blender-to-roblox-assets](../skills/blender-to-roblox-assets/SKILL.md) — the full Blender → Studio pipeline
- [roblox-animation](../skills/roblox-animation/SKILL.md) · [roblox-vfx-particles](../skills/roblox-vfx-particles/SKILL.md) ·
  [roblox-sound-design](../skills/roblox-sound-design/SKILL.md) — the "alive" layer
- [roblox-project-setup](../skills/roblox-project-setup/SKILL.md) — when your place grows into a real project with files and sync

**Next:** your map is walkable but nothing *happens* in it yet. Module 05 teaches Luau scripting so coins can be collected, doors can open, and the
timer can exist.

| ⬅ Previous | Next ➡ |
|---|---|
| [Module 03 — Game Design](03-game-design.md) | [Module 05 — Scripting in Luau](05-scripting-luau.md) |

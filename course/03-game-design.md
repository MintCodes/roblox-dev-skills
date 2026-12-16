# Module 03 — Game Design: Loops, Progression, and the First 60 Seconds

← Previous: [Module 02 — Market Research](02-market-research.md) · Next: [Module 04 — Building in Studio](04-building-in-studio.md) →

**Goal:** by the end of this module your winning idea from Module 02 will be a real design: three loops, a progression plan, simple economy rules, a first-60-seconds script, and a one-page design doc in your vault — ready to build.

**Game design** is deciding what the player does, what happens when they do it, and why they would do it again. Not art, not code — decisions. Code and art come later and serve these decisions.

Your deep companion for this module is the
[game-loop-design](../skills/game-loop-design/SKILL.md) skill.
Read it alongside this module; it goes further on every topic here.

---

## 1. The core verb: one action to rule the game

Every good small game has a **core verb** — the one action the player repeats most. Jump. Collect. Build. Hide. Stack. Deliver.

Test yours:

- Can a new player do it within 10 seconds of spawning?
- Is it satisfying by itself, with grey boxes and no art?
- Can you say it in one word? If you need five verbs, your game
  is probably five games wearing a trench coat. Pick one; the others can become features later, or seeds for other games.

Write your core verb at the top of your design doc. Every later decision must serve it. A feature that does not serve the core verb is a candidate for cutting, however cool it sounds.

Synthetic example (invented): in "stack wobbly boxes to ring the bell," the verb is *stack*. A shop, pets, and a racing mode do not serve stacking. Taller towers, wobblier boxes, and wind gusts do.

---

## 2. The three loops

A **loop** is a cycle that feeds itself: do → get → want → do again. Games run on three loops at three speeds. Design all three, in this order. Never design the slow loops before the fast one is fun.

### 2.1 Core loop (seconds)

> **Action → immediate feedback → small reward → choice → action again**

- **Action:** the core verb. Press, jump, place, collect.
- **Immediate feedback:** sound, pop, flash, number going up.
  Feedback must be instant. A reward you notice 3 seconds later feels disconnected from your action.
- **Small reward:** points, coins, progress bar movement, a funny
  animation. Small and frequent beats huge and rare, early on.
- **Choice:** where to jump next, what to buy, which path. Even a
  tiny choice makes the player feel in control.

If the core loop is boring, nothing else can save the game. Test it with grey boxes before building anything around it.

### 2.2 Session loop (minutes)

> **Goal for this sitting → progress → a finish line → "one more?"**

A **session** is one play sitting. Design something a player can *finish* in one session: complete a level, fill an order, reach the bell, survive the night. Finishing feels good, and the moment right after finishing is when "one more round?" happens naturally.

Ask: "What can a player complete in 5–15 minutes, and how do they know they completed it?" If the answer is "nothing really, they just grind," your session loop is missing.

### 2.3 Meta loop (days)

> **Long-term progress → unlocks → new goals → reason to return**

The **meta loop** is what changes between sessions: levels, unlocked areas, collections, upgrades, ranks, a base that grows. It answers "why come back tomorrow?" — a new area to explore, a collection almost complete, a friend to beat.

Keep the meta loop honest. Reasons to return should be *fun awaiting*, not *punishment for leaving*. No fake scarcity, no misleading rewards, no timers whose only job is to make players anxious. Players — especially kids — deserve better, and games built on pressure earn dislike votes and quitting, not loyalty.

### Loops at a glance

| Loop | Speed | Player question it answers |
|---|---|---|
| Core | Seconds | "Is this fun right now?" |
| Session | Minutes | "Can I finish something satisfying?" |
| Meta | Days | "Why come back tomorrow?" |

Synthetic example (invented) — haunted bakery:
core = serve a ghost customer (ding! coins!); session = complete tonight's order list before closing; meta = unlock new recipes and rooms across nights, filling a recipe book.

---

## 3. Progression: the feeling of getting somewhere

**Progression** is how the player grows stronger, richer, or more skilled over time. Good progression has three properties:

1. **Visible.** A bar, a number, a new area, a bigger base.
   Players should *see* growth without opening three menus.
2. **Earned at a fair pace.** First upgrade quickly (so players
   learn upgrading exists), later ones slower (so they feel valuable). If everything is instant, nothing feels earned. If the second upgrade takes an hour, players leave before it.
3. **Meaningful.** An upgrade should change what you can do or
   how it feels — faster stacking, a new tool, a new area. "+1 point, forever" alone gets stale.

### A simple progression sketch

Write 5 steps. Synthetic example (invented):

| Step | Player unlocks | How it changes play |
|---|---|---|
| 1 | Wooden boxes | Learn to stack |
| 2 | Sticky tape | Towers wobble less |
| 3 | Taller tower goal | New challenge height |
| 4 | Balloon boxes | Floaty, risky, high reward |
| 5 | Windy rooftop | New area, new skill |

Notice each step adds a *decision*, not just a bigger number. Five steps is enough for a first game. You can extend later, after real players show you where they get bored.

Genre note: simulators and tycoons live on progression (upgrades, bases); obbies live on stage progression; horror lives on story/ area progression. The [game-loop-design](../skills/game-loop-design/SKILL.md) skill has per-genre guidance. Your research teardowns from Module 02 show how competitors pace theirs — study the pacing, design your own numbers.

---

## 4. Economy basics: sources and sinks

An **economy** is just: where currency comes from, and where it goes.

- **Source:** how players earn (collecting, finishing, selling).
- **Sink:** how players spend (upgrades, unlocks, cosmetics).
- **Currency:** coins, gems, stars — start with **one**. Two
  currencies in a first game usually means confusion, not depth.

### Rules that keep a small economy healthy

1. **Every source needs a sink.** If coins only pile up, they
   become meaningless numbers. Give players something worth wanting at every stage.
2. **Price the first sink cheap.** Players should afford their
   first upgrade in the first session — ideally in the first minutes — so they learn the earn→spend loop by doing it.
3. **Grow prices gently.** Each next upgrade costs more, but not
   100× more. Sudden walls feel like the game stopped respecting the player's time.
4. **Never sell confusion.** If real-money items come later
   (Module on monetization), they must be clear and optional. The game must be fun for free players, full stop. The
   [monetization-gamepasses](../skills/monetization-gamepasses/SKILL.md)
   skill covers doing this properly and honestly.
5. **Write your numbers down and test them.** Your first prices
   will be wrong. That is expected. Playtesting tells you which way they are wrong.

Synthetic example (invented): serving a ghost = 5 coins (source). First recipe unlock = 20 coins (sink, ~4 serves — first session ✓). Next = 60, then 150. Gentle growth, always something to want.

Track economy decisions in your vault's
[Monetization Tracker](../vault/05%20Systems/Monetization%20Tracker.md)
and the reasoning in the
[Decision Log](../vault/09%20Decisions/Decision%20Log.md).

---

## 5. Onboarding: the first 60 seconds

**Onboarding** is how a new player learns your game. The first 60 seconds decide whether most players stay or leave. Design them like a script, second by second.

### The golden sequence

| When | What happens | Why |
|---|---|---|
| 0–5s | Player spawns facing the goal/fun, not a wall or menu | Instant orientation |
| 5–15s | One clear prompt: "Tap to stack!" / a glowing path | One instruction, not five |
| 15–30s | Player does the core verb and gets feedback + reward | Fun before explanation |
| 30–60s | A small goal completes; next goal appears | "I get it, and there's more" |

### Onboarding rules

- **Teach by doing.** A glowing arrow beats a paragraph. Players
  skip text walls; everyone follows a bouncing arrow.
- **One new thing at a time.** Verb first. Then currency. Then
  upgrades. Never all three in the first screen.
- **No long cutscene before fun.** Story is welcome *after* the
  player has done something enjoyable.
- **Make the first success almost impossible to miss.** Wide
  platform, generous target, big reward animation. Confidence first, challenge second.
- **Test on a fresh account/friend, silently.** Where they stand
  still, look around, or tap the wrong thing — that is your onboarding failing, not the player failing.

Write your first-60-seconds script in the design doc (section 9). If you cannot describe it, you have not designed it yet.

---

## 6. Session design: respecting the player's time

Design sessions for real life: a player on a phone, maybe with 10 minutes, maybe interrupted by dinner.

- **A finish line within reach.** Something completable every
  few minutes (session loop, section 2.2).
- **Safe stopping points.** Progress saves; leaving never
  destroys work. (Saving is a building topic later:
  [datastore-profileservice](../skills/datastore-profileservice/SKILL.md)
  and the [DataStore limits](../references/datastore-limits.md) reference.)
- **Quick re-entry.** Returning players should be playing again
  in seconds, reminded of their next goal, not re-taught basics.
- **Natural endings.** After a win, offer "next" clearly — and
  let leaving feel fine too. Guilt is not a design tool.

Ask of your design: "If a player has exactly 7 minutes, what satisfying thing happens?" Design that answer on purpose.

---

## 7. Difficulty: challenge without cruelty

**Difficulty** is how hard success is. The sweet spot moves as players improve, so ramp it:

1. **Start easy.** First stage/order/tower: nearly everyone wins.
2. **Add one challenge at a time.** Higher, faster, wobblier —
   not all three at once.
3. **Fail kindly.** Falling costs seconds, not everything.
   Quick respawn, keep collected progress where fair.
4. **Let skill show.** Later stages reward practice: shortcuts,
   perfect-run bonuses, leaderboards for those who want them.
5. **Watch real players.** If everyone fails at stage 3, stage 3
   is wrong — not the players. If nobody ever fails, add spice.

Two failure modes to avoid: the **wall** (sudden impossible spike that makes players quit) and the **flatline** (so easy it is boring). Your playtest notes will show you which one you built.

---

## 8. Rewards: making progress feel good

Rewards are how the game says "well done." Mix the types:

| Type | Examples | Notes |
|---|---|---|
| **Points/currency** | Coins, stars, score | Frequent, small, visible |
| **Unlocks** | New area, tool, recipe | The meta loop's fuel |
| **Cosmetics** | Hats, trails, colours | Self-expression; great for social play |
| **Mastery** | Best time, perfect badge | For players who chase skill |
| **Social** | Showing a base/collection to friends | Design places to show off |

Reward rules:

- **Immediate** for core-loop actions (sound + pop + number).
- **Honest** always: if something is random, say so plainly and
  never lie about odds. Trust is a feature.
- **Varied:** the same "+5 coins" forever goes numb. Occasional
  surprises (a golden customer!) wake the brain up — as long as they are bonuses, not required luck.
- **Earned, not begged:** rewards for playing, not for enduring
  confusion or waiting with nothing to do.

Quests and objectives are one organised way to deliver rewards; see the [roblox-quest-system](../skills/roblox-quest-system/SKILL.md) skill when you build them.

---

## 9. The one-page design doc

Now compress everything into **one page** in your vault:
[Game Design Doc](../vault/01%20Design/Game%20Design%20Doc.md).
One page is a feature — if it does not fit, the game is too big for version one. Use this template:

```markdown
# [Game name] — Design Doc v1 — [date]
- One sentence: A game where you ___ to ___ before/while ___.
- Core verb (one word):
- Player: who is it for? Phone-first? Session length?
- Core loop (seconds): action → feedback → reward → choice
- Session loop (minutes): finishable goal =
- Meta loop (days): return reason =
- Progression: 5 steps (unlock → how play changes)
- Economy: currency / sources / sinks / first prices
- First 60 seconds: 0–5s / 5–15s / 15–30s / 30–60s
- Difficulty ramp: easy start → one challenge at a time
- Rewards: points / unlocks / cosmetics / mastery
- NOT in v1 (cut list): everything you are deliberately skipping
- Biggest risk + how playtesting will check it:
- Research link: [[Research — idea — date]]
```

The **cut list** is the most professional part. Writing "no pets, no trading, no second map in v1" protects your future self from scope creep — the slow growth that kills first games. Parked features go in the vault as seeds, with the
[Mechanics Index](../vault/02%20Mechanics/Mechanics%20Index.md)
tracking each mechanic you do build. The
[obsidian-game-vault](../skills/obsidian-game-vault/SKILL.md)
skill shows how to keep these notes linked and findable.

---

## 10. Playtest questions: learning from real players

Design is a hypothesis. **Playtesting** is the experiment. You do not need many testers — a few friends, watched silently, teach you more than a hundred opinions.

### How to run a tiny playtest

1. Give the tester the game, **no explanation**. Say only:
   "Play like you found this on Discover."
2. **Watch, don't help.** Note every pause, wrong tap, and
   confused face, with timestamps. Helping hides problems.
3. Afterwards, ask the questions below. Write exact words in the
   [Playtest Log](../vault/06%20Playtests/Playtest%20Log.md).
4. Fix the **one biggest confusion** first. Retest. Repeat.

### Questions to ask (after, not during)

- "What were you trying to do?" (Did the goal read clearly?)
- "When did you first feel you understood the game?"
- "What was the most fun moment? The most boring/confusing?"
- "What did you think the coins/points were for?"
- "If you played again tomorrow, what would you aim for?"
- "How would you describe this game to a friend?" (Their sentence
  vs your one sentence — do they match?)

### Questions to ask yourself

- Did they do the core verb within 10 seconds, unaided?
- Did the first reward land within 30 seconds?
- Did they finish a session goal, or drift and quit?
- Where exactly did difficulty spike or flatline?
- What did they ignore that I thought was important?

Honest note: friends are kind and may say "it's great!" to spare your feelings. Trust **behaviour** over compliments: where they paused, what they repeated, whether they asked to play again. Behaviour never lies to be polite.

Later, measuring your own game's retention and funnels with real analytics is covered by
[roblox-analytics-retention](../skills/roblox-analytics-retention/SKILL.md).
For now, eyes and notes beat dashboards.

---

## 11. Exercise — design your game on one page

- [ ] Write your core verb (one word) and test it against
      section 1. Shrink the idea until it passes.
- [ ] Design the three loops in writing (section 2 table).
      Core loop first; if it is not fun on paper, fix it now.
- [ ] Sketch 5 progression steps, each changing how play feels.
- [ ] Define one currency, its sources and sinks, and first
      prices — with the first sink affordable in session one.
- [ ] Script the first 60 seconds in four beats (section 5).
- [ ] Write the difficulty ramp and reward mix (sections 7–8).
- [ ] Fill in the one-page design doc (section 9), including an
      honest cut list and biggest risk.
- [ ] Read the [game-loop-design](../skills/game-loop-design/SKILL.md)
      skill and note one thing it made you change, in the
      [Decision Log](../vault/09%20Decisions/Decision%20Log.md).
- [ ] Tell your one sentence + first-60-seconds script to a real
      person. Note where they look confused or excited.

Synthetic filled fragment (invented): "Core verb: stack. Session goal: ring the bell. Meta: unlock rooftops. First 60s: spawn facing a short tower and a bell; prompt 'Tap to drop a box!'; third box rings a practice bell; confetti; next goal: 'Reach the real bell — 10 boxes high.' Cut list: no pets, no trading."

---

## 12. Checkpoint — Module 03 complete when…

- [ ] Your game has one core verb you can say in one word.
- [ ] Core, session, and meta loops are written down, in order.
- [ ] Progression has 5 steps that change play, not just numbers.
- [ ] Economy has one currency, clear sources and sinks, and a
      first sink affordable in the first session.
- [ ] The first 60 seconds are scripted beat by beat.
- [ ] Difficulty ramps gently and failure is kind.
- [ ] Rewards are immediate, honest, and varied.
- [ ] A one-page design doc exists in your vault, with a cut list.
- [ ] You have playtest questions ready for your first build.

You now have what most abandoned games never had: a researched idea and a design that fits on one page. Next comes building — scripting, UI, maps, and the rest — with the repo's skills as your deep guides and your design doc as the map. When building tempts you to add "just one more feature," re-read your cut list.

---

← Previous: [Module 02 — Market Research](02-market-research.md) · Next: [Module 04 — Building in Studio](04-building-in-studio.md) →

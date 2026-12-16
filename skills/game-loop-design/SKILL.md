---
name: game-loop-design
description: "Use when designing, auditing, or cutting a Roblox game's core loop, session loop, meta loop, first-60-seconds onboarding, progression, economy sources/sinks, or playtest metrics. Trigger on: game loop, core loop, retention, onboarding, simulator/obby/tycoon/battlegrounds design, progression curve, prototype scope."
license: MIT
---

# Game Loop Design for Roblox

Design loops a player can feel in seconds, finish in a session, and
return to tomorrow — without copying another game, inventing metrics,
or building a meta-game before the core verb is fun.

> Original guidance. Genre patterns below describe common structures
> in the abstract; they are not instructions to clone any named game,
> its assets, names, maps, or progression tables.

## When to use

- Starting a new experience and choosing genre, core verb, and scope.
- A prototype is "done" but boring, confusing, or has no reason to return.
- Onboarding loses players before the first reward.
- Progression/economy feels too fast, too slow, inflationary, or dead-end.
- Planning a playtest and deciding what to measure and observe.
- Cutting scope to a shippable prototype without cutting the fun.

## Do NOT use

- For Luau implementation details, DataStore code, or anti-exploit code.
- To copy a successful game's loop 1:1, rename it, and ship it.
- To justify dark patterns: fake scarcity, misleading rewards, forced
  waiting with no gameplay, or retention hooks aimed at compulsion.
- To quote platform benchmarks you have not measured in your own game.
  This skill contains no invented retention/conversion statistics.
- As a substitute for playing your own build on a fresh account.

## Inputs to collect first

Ask or infer-and-label each of these before designing:

1. Genre guess: simulator / obby / tycoon / battlegrounds / other / hybrid.
2. Core verb in one word: collect, jump, build, fight, trade, explore…
3. Target player: age band, session length they likely have, device mix
   (phone-first is the safe default assumption to test, not a fact).
4. Solo, co-op, competitive, or social-hangout emphasis.
5. Session goal: what can a player finish in one sitting?
6. Return reason: what is different tomorrow?
7. Monetization intent, if any — and what must never be sold.
8. Team size, time budget, and what already exists in Studio.
9. One reference game the team likes *mechanically* (not to copy), and
   one sentence on what to do differently.

If inputs 2, 5, or 6 are missing, stop and design those first. Everything
else is decoration until they exist.

## The three loops

### 1. Core loop (seconds)
`Action → immediate feedback → small reward → choice → action again`

- The action must be readable without a tutorial paragraph.
- Feedback is instant: sound, animation, number pop, particle, haptic feel
  via camera/UI motion. Delayed feedback kills the loop.
- The small reward arrives on the first successful action, not the tenth.
- The choice is real: where to go, what to upgrade, who to fight, which
  path — not a single glowing button with no alternative forever.

Test: mute the tutorial. Can a new player do the verb in 10 seconds by
following visual affordances alone? If not, the loop is not legible.

### 2. Session loop (minutes)
`Spawn → goal visible → progress chunk → milestone → natural exit point`

- A session needs a finishable chunk: a level, a quest, a base upgrade,
  a match, a collection set.
- Show progress toward the chunk constantly (bar, counter, checklist).
- End on a high: reward screen, unlock, or a tease of the next chunk —
  then let the player leave without punishment.
- Design the *second* session too: what does a returning player see first?

### 3. Meta loop (days/weeks)
`Return → new goal → long-term progression → identity/status → return`

- Long-term axes: collection, mastery, base/world building, rank,
  story chapters, seasonal events (only if the team can sustain them).
- Identity matters: cosmetics, titles, displayed creations, friends
  seeing progress. Status must be earnable, not only purchasable.
- Meta progression must feed back into the core loop (new areas, verbs,
  tools), not sit beside it as a separate spreadsheet.

Rule: meta without core is a grind; core without session goals is a toy;
session without meta is a one-visit novelty. You need all three, in
that build order.

## Onboarding: the first 60 seconds

Design this as a timed script, then playtest it with a stopwatch.

| Window | Player should… | Design moves |
|---|---|---|
| 0–5s | Know where they are and what moves | Spawn facing the first objective; no camera fight; no modal wall |
| 5–15s | Do the core verb once | One obvious target; generous hitbox/timing; instant feedback |
| 15–30s | Get first reward + see a counter move | Currency/XP/item pop; progress bar visibly advances |
| 30–45s | Make one real choice | Two paths, two upgrades, or spend-vs-save |
| 45–60s | See the session goal and want it | Goal UI, next unlock preview, distance/step count to it |

Rules:
- No text wall before first action. Teach by doing; one short prompt max.
- No shop, settings, or social modal before first reward.
- First failure must be cheap and instructive, never a respawn punishment.
- If a step needs explaining twice, redesign the step, not the text.
- Test on a fresh account, phone-sized viewport, sound off, and with a
  player who has never seen the game. Watch silently; do not coach.

## Honest retention hooks

Allowed and effective:
- Unfinished-but-close progress ("2 of 3 collected") shown truthfully.
- New content cadence the team can actually keep.
- Social reasons: friends' bases, co-op goals, visiting, gifting earned items.
- Mastery: skill ceiling, personal bests, harder variants.
- Collection with visible gaps and earnable completion.
- Daily/weekly goals that reward playing, sized to one normal session.

Not allowed in this skill's output:
- Fake countdowns, fake "other players bought this", rigged near-misses.
- Punishing absence (decay that deletes progress for not logging in).
- Streaks designed so a child fears losing them; if streaks exist, add
  freezes/grace and never tie core progression to them.
- Notifications/loops that misrepresent rewards.
- Hiding odds or costs where random rewards are involved; follow current
  platform policy for paid random items and check it before designing any.

Ask of every hook: "Would this still feel fair if explained plainly on
the store page?" If no, cut it.

## Progression and economy: sources and sinks

List every currency/resource in a table before tuning numbers.

| Resource | Sources (earn) | Sinks (spend/remove) | Cap? | Tradeable? |
|---|---|---|---|---|
| Soft currency | core verb, quests | upgrades, unlocks | soft/hard/none | yes/no |
| Premium currency | purchases, rare rewards | cosmetics, convenience | — | no (default) |
| XP / level | milestones | gates content | level cap | no |
| Items/materials | drops, crafting | crafting, quests | stack cap | maybe |

Design checks:
- Every source needs a sink; every sink needs a reachable source.
- Early game: generous sources, cheap first sink within the first session.
- Mid game: choices compete for the same currency (that tension is fun).
- Late game: sinks shift to identity, collection, and optional mastery —
  not ever-larger mandatory grind walls.
- Inflation test: simulate an efficient player for 10 sessions on paper.
  If currency piles up with nothing to buy, add sinks or slow sources.
- Dead-end test: simulate a casual player. If the next unlock is more
  than a few sessions away with nothing in between, add stepping stones.
- Rebirth/prestige (simulator pattern): only if resetting creates new
  decisions, not just bigger numbers. State exactly what is kept/lost.
- Never tune by copying another game's numbers; tune from your playtests.

## Genre patterns (abstract, do not copy games)

### Simulator
Core: repeat verb → currency → multiplier/area unlock → faster verb.
Watch: number growth must unlock *new decisions/places*, not only zeros.
Failure: AFK-optimal design; add active-play bonuses and varied verbs.

### Obby (obstacle course)
Core: jump/avoid → checkpoint → next stage, rising difficulty.
Watch: stage length short early; checkpoints frequent; skip must be
optional and never required to finish. Failure: one hard jump early
with no alternate path; add difficulty ramp + practice/visual cues.

### Tycoon
Core: earn → buy dropper/plot item → earn faster → expand base.
Watch: first purchase in under a minute; visible base growth is the
reward; offline/away earnings capped and explained. Failure: long
idle waits with nothing to do; add active tasks while income ticks.

### Battlegrounds / arena fighter
Core: fight → score/KO → unlock move/character variant → fight better.
Watch: time-to-first-fight in seconds; matchmaking/skill spread;
respawn fast; losing still progresses something small. Failure:
spawn-camping and one dominant move; add spawn protection, counters,
and per-move cooldown/readability tuning.

Hybrid rule: pick one primary pattern. A second pattern is a feature,
not a second game, until the first loop playtests well.

## Workflow

1. **State the fantasy** in one sentence: "You are a ___ who ___ to ___."
2. **Pick the core verb** and prototype only that, grey-boxed.
3. **Script the first 60 seconds** (table above) before building menus.
4. **Define the session chunk** and its completion reward.
5. **Sketch the meta axes** (max 2 for v1) and how they feed the core.
6. **Table sources/sinks**; paper-simulate casual and efficient players.
7. **Scope-cut to prototype** (see below); write the cut list down.
8. **Playtest** with the metrics sheet; watch, don't coach.
9. **Tune one variable at a time**; re-test the same script.
10. **Decide**: ship wider, iterate loop, or pivot verb. Record why.

## Prototype scope cut

Keep (must prove the loop):
- One verb, one area/stage set, one currency, one upgrade path.
- First-60s onboarding, session goal UI, save of core progress.
- Placeholder art with final readability (contrast, scale, affordances).

Cut until loop is proven:
- Trading, guilds/clans, multiple currencies, seasons, story cutscenes.
- More than one meta axis; crafting trees; player housing depth.
- Monetization beyond, at most, one clearly optional cosmetic test.

Cut test: "If we remove this, can a player still do the verb, finish a
session chunk, and want to return?" If yes, it is not prototype scope.

## Decision tables

### Which loop is broken?
| Symptom in playtest | Likely loop | First fix to try |
|---|---|---|
| Players wander, ask "what do I do?" | Core/onboarding | Spawn facing objective; one target; remove modals |
| Fun for 2 min, then leave satisfied, never return | Meta | Add collection/mastery axis feeding core |
| Grind feels endless, no milestone | Session | Smaller chunks; visible progress; earlier reward |
| Rich players bored, currency useless | Economy sinks | Identity/collection sinks; optional prestige |
| New players quit at first hard step | Onboarding ramp | Cheaper failure; alternate path; checkpoint |
| Only efficient/AFK play is rewarded | Core incentives | Active-play bonus; varied verbs; caps |

### Add a feature or tune?
| Question | If yes | If no |
|---|---|---|
| Does it create a new decision in the core loop? | Candidate feature | Probably decoration; defer |
| Can it be grey-boxed in a day? | Prototype it | Scope it down or cut |
| Does it need new currency/UI/save data? | Justify against meta axes | Prefer tuning existing numbers |
| Would removing it change return reason? | Keep in roadmap | Cut from v1 |

## 100-point rubric

Score honestly from playtest observation, not intention.

| Area | Points | Full marks look like |
|---|---:|---|
| Core verb legibility | 15 | New player acts within 10s, no coaching |
| Feedback & juice | 10 | Instant, readable, satisfying on every action |
| First 60 seconds | 15 | Reward + choice + session goal inside a minute |
| Session chunk | 15 | Finishable goal, progress always visible |
| Meta / return reason | 15 | Clear tomorrow-goal feeding back into core |
| Economy sources/sinks | 10 | No inflation or dead-end in paper sim + playtest |
| Honest retention | 10 | Hooks pass the plain-explanation test |
| Scope discipline | 10 | Prototype cut list exists and was honoured |
| **Total** | **100** | Ship wider ≥75 with no zero in first-60s |

## Templates

### Short template (one page)
```markdown
# <Game> — Loop Sheet
Fantasy: You are a ___ who ___ to ___.
Core verb: ___  Feedback: ___  First reward at: ___s
Session chunk: ___ (est. ___ min)  Completion reward: ___
Meta axes (max 2): ___ / ___  Tomorrow-goal: ___
Currencies: sources ___ → sinks ___
First 60s script: 0-5 ___ 5-15 ___ 15-30 ___ 30-45 ___ 45-60 ___
Cut from v1: ___
Playtest question this build must answer: ___
```

### Full template
```markdown
# <Game> — Game Loop Design
## Fantasy & audience
## Core loop (action/feedback/reward/choice)
## First 60 seconds (timed script + failure handling)
## Session loop (chunk, progress UI, exit point, second session)
## Meta loop (axes, identity, cadence the team can sustain)
## Progression table (unlock, cost, sessions-to-reach casual/efficient)
## Economy table (resource, sources, sinks, caps, tradeable)
## Honest retention hooks (and rejected hooks, with reasons)
## Genre pattern chosen + what we deliberately do differently
## Prototype scope: keep / cut / later
## Playtest plan (who, tasks, metrics, observation notes)
## Risks & open questions
## Decision log link
```

## Synthetic examples (labelled, invented for illustration)

### Example A — SYNTHETIC: "Lantern Keeper" (co-op collection)
Fantasy: keepers relight a dark island, one lantern at a time.
Core: carry light → reach lantern → relight (burst + chime) → choose next.
First 60s: spawn facing a dim lantern 10 studs away; relight by ~15s;
counter 1/12; choice: near easy lantern or far bright one. Session:
relight a district (12 lanterns). Meta: island districts + keeper
cosmetics earned per district. Economy: embers (source: relighting;
sink: lantern upgrades, cosmetics). Cut from v1: trading, weather system.
Playtest question: do pairs split up or stick together, and is either fun?

### Example B — SYNTHETIC: "Rooftop Runners" (obby hybrid)
Fantasy: couriers race across rooftops delivering parcels.
Core: run/jump → checkpoint → parcel delivered (stamp + coins).
First 60s: flat roof, one gap, first delivery by ~30s, coins buy a
trail. Session: 5-delivery route with personal-best timer. Meta: route
mastery medals + courier outfits. Watch-out: early hard jump replaced
with ramp + optional shortcut for skilled players. Cut: PvP tackling.

Both examples are invented; any resemblance to a real game is generic
genre structure only.

## Playtest metrics (measure your own; no benchmarks supplied)

Observe and record, per tester, on a fresh account:
- Time to first core action; time to first reward.
- Where they hesitated, misclicked, or asked a question (timestamp it).
- Did they finish the session chunk? Time taken; where they stopped.
- Could they state the goal and the return reason unprompted afterwards?
- Currency earned/spent; first purchase time; leftover balance.
- Voluntary replay: did they start another chunk without being asked?

Qualitative beats vanity: five watched sessions teach more than a
dashboard you do not yet have. When analytics exist, define events
(first_action, first_reward, chunk_complete, purchase) before launch
and compare cohorts of *your* updates against each other — never
against invented industry numbers.

## Failure modes

- **Menu-first game**: shop/settings/lore before the verb. Fix: reorder.
- **Number-only simulator**: growth with no new decisions. Fix: unlocks
  that change play, areas with different verbs.
- **Tutorial as essay**: text explains what design should show.
- **Meta sprawl**: five progression systems, none feeding the core.
- **Economy leak**: source with no sink (inflation) or sink with no
  reachable source (dead end).
- **Copycat loop**: same structure, names, and tables as a hit game.
  Fix: change fantasy, verb twist, and session shape; keep only genre
  grammar.
- **Retention by guilt**: absence punishment, fear-based streaks.
- **Scope by wishlist**: prototype contains the roadmap. Fix: cut list.

## Prompt snippets

```text
Audit this loop sheet against the three-loops model. Name the weakest
loop, cite the exact symptom, and propose one grey-box fix testable in
a day. Do not invent metrics or copy a named game.
```
```text
Write the first-60-seconds script for <verb/genre>. Timed windows,
one prompt max, first reward by 30s, one real choice by 45s.
```
```text
Given this sources/sinks table, paper-simulate a casual and an
efficient player for 10 sessions. Flag inflation and dead-ends.
```

## Tools

- Roblox Studio playtest (fresh account, device emulation, sound off).
- A stopwatch and observation sheet (see templates folder: playtest).
- Paper/spreadsheet economy simulation before coding numbers.
- Analytics events defined pre-launch; compare your own versions.
- Obsidian GDD + decision-log templates for recording loop decisions.

## Guardrails

- No copied assets, names, maps, UI, or progression tables from other games.
- No dark-pattern retention; no misleading rewards or fake scarcity.
- Check current platform policy before designing paid random items,
  trading, or anything aimed at younger players; policy changes.
- Label every number as measured, simulated, or guessed. Guessed numbers
  never leave the team as claims.
- Accessibility is loop design: readable contrast, remappable/simple
  inputs where feasible, no colour-only signalling.

## Checklist

- [ ] Fantasy sentence written; core verb is one word
- [ ] First action <10s, first reward <30s in observed playtest
- [ ] Session chunk finishable; progress always visible
- [ ] Meta axes ≤2 for v1, feeding back into core
- [ ] Sources/sinks tabled; casual + efficient sims run
- [ ] Retention hooks pass plain-explanation test
- [ ] Genre pattern chosen; deliberate differences listed
- [ ] Prototype keep/cut list written and honoured
- [ ] Playtest sheet ready; events defined if analytics used
- [ ] Rubric scored from observation, weakest loop named

## Ask first

- Before changing genre, core verb, or target age band mid-project.
- Before adding a currency, trading, or paid random items.
- Before designing streaks, absence mechanics, or notifications.
- Before expanding scope beyond the agreed prototype cut list.
- If the only fix proposed is "copy what <hit game> does".

## Edge cases

- **Social/hangout games**: core loop may be expression/visiting; still
  needs first-60s action and a session goal (event, build, photo spot).
- **Very young audience**: shorter sessions, no trading pressure, reading
  load near zero; verify current age/maturity guidance before design locks.
- **Competitive**: skill spread is a loop problem; plan onboarding matches
  or bots/co-op ramp rather than feeding new players to veterans.
- **Live updates**: new content must extend a loop, not reset trust in
  earned progress; announce economy changes before they land.

## Handoffs

- To monetization skill: economy table + what must never be sold.
- To datastore skill: what progress persists (currencies, unlocks, meta).
- To publishing checklist: session/meta promises the store page may claim.
- To UI work: progress surfaces needed (counters, bars, goal checklist).

## Install

Copy this folder into your skills directory, e.g.
`.claude/skills/game-loop-design/SKILL.md` (Claude Code) or your
agent's equivalent skills path. Keep the folder name equal to `name`.

## FAQ

**How long should a session be?** As long as one satisfying chunk —
measure yours; do not import a number from another genre.
**Do we need daily rewards?** No. A return reason can be mastery,
collection, friends, or new content. Add dailies only if they reward
normal play without punishing absence.
**Our verb is fun but nobody returns. Now what?** That is a meta-loop
gap: add one axis that feeds the core, not five systems beside it.
**Can we use a genre pattern from a hit game?** Genre grammar yes;
their expression (names, art, maps, tables, UI) no. Document your
deliberate differences.

---
name: roblox-analytics-retention
description: "Use when adding Roblox analytics and retention work: AnalyticsService custom/economy/funnel/progression events, event taxonomy, Creator Dashboard metrics, D1/D7 retention cohorts, onboarding funnels, session length, economy sources/sinks, and A/B test design without invented benchmarks. Triggers: 'retention', 'AnalyticsService', 'custom events', 'funnel', 'D1 retention', 'why are players leaving', 'economy logging'."
license: MIT
---

# Roblox Analytics & Retention (measure, then decide)

## Purpose

Instrument a Roblox experience so design decisions come from player
behaviour instead of vibes: where new players drop off, whether they
return tomorrow, which systems earn or burn currency, and whether a
change actually helped.

The core mental model, in one sentence: **define the question first,
log the smallest server-side event set that answers it, and never quote
a benchmark you did not measure in your own game.**

## When to use

- Adding AnalyticsService events to a game with none.
- Diagnosing retention: new players not returning, tutorial drop-off.
- Building funnels: join → tutorial step → first quest → first purchase.
- Economy balancing: currency sources vs sinks per item/system.
- Evaluating an update or A/B variant with before/after cohorts.
- Reviewing an event schema for cardinality, privacy, or client forgery.

## When NOT to use

- Crash/error logging — that is error reporting, not product analytics.
- Anti-cheat detection — overlapping data, different discipline; see
  `anti-exploit-security`. Do not punish players from analytics events.
- Player support lookups ("where are my items") — use trade/inventory
  logs keyed by UserId, not aggregate analytics.
- Marketing attribution outside Roblox — Creator Dashboard covers
  in-platform discovery; off-platform campaigns need their own tooling.
- Collecting personal data. Analytics events carry gameplay facts, never
  chat content, real names, or anything a player typed free-form.

## Inputs to gather first

Ask or inspect before writing code:

1. **Questions**: the 3–5 decisions this data must inform (e.g. "does the
   tutorial lose players at step 3?"). No question, no event.
2. **Current state**: Creator Dashboard numbers already available
   (visits, retention, session time) and any existing events.
3. **Core loop milestones**: first meaningful actions — tutorial done,
   first quest, first level-up, first purchase, first trade.
4. **Economy map**: every currency source and sink, item grants/removals.
5. **Cohort definition**: new players by join date; returning definition
   (any session on day N? minimum session length?).
6. **Release cadence**: how updates ship, so before/after windows are
   clean and version-tagged.
7. **Privacy posture**: age-appropriate design, no PII, custom field
   values from fixed enums only.
8. **Who reads this**: dashboard owner, review cadence, decision log.

If input 1 is unknown, stop and ask. Logging everything "just in case"
produces an unqueryable swamp and real privacy risk.

## Core rules (non-negotiable)

1. **Server-side events.** Log from the server where the fact happened
   (quest completed, purchase granted, currency moved). Client-logged
   events can be forged and inflate funnels; if a client event is
   unavoidable (UI click), treat it as directional, never as truth.
2. **No invented stats.** Do not cite retention, conversion, or session
   benchmarks from memory, blog posts, or other games as targets.
   Baselines come from your own Creator Dashboard and events, with the
   window and cohort stated. If you have no baseline, say so and
   measure one.
3. **Fixed taxonomy.** Event names and custom-field values come from a
   written schema with enums. Free-form strings (player names, item
   display names that change, error messages) explode cardinality and
   leak PII.
4. **One event, one fact.** `quest_completed` with fields, not
   `quest_completed_goblin_menace_v2_final`. Version the schema when
   meanings change; never silently redefine an event mid-series.
5. **Economy events reconcile.** Every currency source/sink logs flow,
   amount, and ending balance so totals can be audited against design.
   Unlogged grants are invisible inflation.
6. **Cohorts over snapshots.** Retention is "of players who first joined
   on day X, what fraction returned on day X+1/X+7" — not "DAU went up".
   DAU mixes acquisition and retention; cohorts separate them.
7. **Respect platform limits.** AnalyticsService custom events and
   custom fields have documented limits (names, field counts, value
   types); check current Creator Hub docs before designing the schema,
   and stay well inside them.
8. **Decisions get logged.** Each analysis ends with: question, cohort,
   window, result, decision. Otherwise the same argument recurs monthly.

## Workflow

### 1. Start with Creator Dashboard

Before custom events, read what Roblox already gives: visits, unique
players, retention (D1/D7-style returning-player measures), average
session time, revenue, and discovery sources. Note exact definitions
and date ranges from the dashboard; do not paraphrase definitions from
memory when quoting them to the team.

### 2. Write the event schema

A table in version control: event name, when fired (server system),
fields with enum values, question it answers. Starter set:

| Event | Fired when | Fields |
|---|---|---|
| `tutorial_step` | Step completed (server-validated) | step index |
| `quest_accepted/completed` | Quest service transitions | quest id |
| `level_up` | Level changes | new level |
| `currency_flow` | Economy event API | source/sink, currency |
| `purchase_granted` | Receipt processed + grant done | product id |
| `session_milestone` | First quest/kill/trade of session | milestone enum |

### 3. Implement with AnalyticsService

Use the purpose-built APIs where they fit:
`LogOnboardingFunnelStepEvent` for tutorial steps,
`LogFunnelStepEvent` for named funnels,
`LogProgressionEvent` for level/world progression,
`LogEconomyEvent` for currency flows, and `LogCustomEvent` for the
rest. Verify exact signatures in current Creator Hub documentation —
APIs evolve, and this skill does not freeze them. Wrap calls in one
server module (`Analytics.Log...`) so schema, sampling, and kill-switch
live in one place.

### 4. Funnel analysis

For each funnel: players entering step 1, completing each step, drop-off
per step, time per step. Biggest absolute drop first — a step losing
half of new players outranks a late step losing half of survivors.
Segment by device/platform class if the dashboard/events support it;
mobile tutorial friction hides inside blended numbers.

### 5. Retention cohorts

Define: cohort = first-join date; retained on day N = played on
cohort day + N (state any minimum-session rule). Track D1, D7, D30 if
volume supports it. Small cohorts swing wildly — report cohort size
next to every percentage, and avoid decisions on tiny samples. Compare
cohorts before/after a change with equal windows; a launch spike or
weekend effect is not a retention improvement.

### 6. Economy reconciliation

Sum sources and sinks per currency per day from economy events; compare
against design intent (quest rewards, shop prices). Investigate sources
with no design owner (that is how dupes first appear in data) and sinks
nobody uses. Item grant/removal counts per item id complement currency
flows (see inventory/trading metrics).

### 7. Experiments (A/B) honestly

- One variable, pre-registered metric and minimum runtime, random
  assignment stored server-side per player.
- Roblox does not give every game a built-in experiment platform for
  gameplay variants; if you roll your own assignment, keep it simple
  and log variant on every relevant event.
- No peeking-and-stopping: decide the window before launch. Report
  effect with cohort sizes; "variant B won" on 40 players is noise.
- Never experiment on prices/rewards in ways that deceive players or
  violate platform policy; check current rules.

### 8. Review cadence

Weekly: dashboard retention/session/revenue, funnel drop-offs, economy
totals, event-volume sanity (a silent event usually means a broken
deploy). Monthly: cohort trends, decision log review, schema cleanup.
Every release: tag the version, watch the first cohorts separately.

## Decision tables

### Question → measurement

| Question | Measure |
|---|---|
| Do new players finish onboarding? | Onboarding funnel step completion |
| Do they come back tomorrow? | D1 cohort retention (state cohort size) |
| Is the core loop sticky? | D7 retention + sessions per player |
| Where does currency inflate? | Economy sources vs sinks by system |
| Did the update help? | Equal-window cohorts before/after, version-tagged |
| Which quest stalls players? | Accept→complete funnel + time-to-complete |
| Is monetization healthy? | Payer conversion + revenue per payer (own data) |

### Event placement

| Fact | Log from | Why |
|---|---|---|
| Quest completed | Server quest service | Client can forge |
| Purchase granted | Server receipt handler | Money truth |
| Tutorial step done | Server validation of step | Funnel integrity |
| UI button clicked | Client, directional only | No server fact exists |
| Currency moved | Server mutator / economy API | Reconciliation |

### Retention signal → first hypothesis to test

| Signal | Check first |
|---|---|
| D1 low, tutorial completion low | Onboarding friction/drop step |
| D1 fine, D7 falls off a cliff | Content exhaustion / no goals left |
| Session time short, retention fine | Loop works in bursts; add depth carefully |
| Retention drops after update | Version-tagged cohorts; recent change list |
| New cohort worse than old at same age | Acquisition source mix changed |

Hypotheses, not conclusions — each row needs its funnel/cohort check.

## 100-point quality rubric

Score an analytics setup; below 80 = decisions are guesses.

| Area | Points | Full marks look like |
|---|---|---|
| Question-first schema | 20 | Every event maps to a written decision |
| Server-side integrity | 20 | Facts logged server-side; client events labelled directional |
| Taxonomy discipline | 15 | Enums, no PII/free-form, schema versioned in repo |
| Funnels | 15 | Onboarding + core funnels with per-step drop-off |
| Retention cohorts | 15 | D1/D7 by first-join cohort, sizes reported |
| Economy reconciliation | 10 | Sources/sinks sum to design; anomalies investigated |
| Decision log | 5 | Question/cohort/window/result/decision recorded |
| **Total** | **100** | |

## Short template (skeleton)

```lua
-- ServerScriptService/Analytics.lua (skeleton)
local AnalyticsService = game:GetService("AnalyticsService")

local Analytics = {}

function Analytics.QuestCompleted(player, questId)
	AnalyticsService:LogCustomEvent(player, "quest_completed", 1, {
		quest_id = questId, -- enum-like: ids from catalogue only
	})
end

return Analytics
```

## Full template (production-shaped)

```lua
-- ServerScriptService/Analytics.lua (ModuleScript, server only)
-- Schema: docs/analytics-schema.md is the contract; this module is the
-- only caller of AnalyticsService so names/fields cannot drift.
local AnalyticsService = game:GetService("AnalyticsService")

local Analytics = {}
local ENABLED = true -- kill switch for incident response

-- Fixed enums: extend deliberately, never pass free-form strings.
local MILESTONES = { first_quest = true, first_kill = true,
	first_trade = true, first_purchase = true }

local function safe(fn)
	if not ENABLED then return end
	-- Analytics must never break gameplay: isolate failures.
	local ok, err = pcall(fn)
	if not ok then warn("[Analytics]", err) end
end

function Analytics.TutorialStep(player, stepIndex, stepName)
	safe(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(
			player, stepIndex, stepName)
	end)
end

function Analytics.QuestEvent(player, kind, questId)
	-- kind: "accepted" | "completed" (validated by callers in quest svc)
	safe(function()
		AnalyticsService:LogCustomEvent(player, "quest_" .. kind, 1, {
			quest_id = questId,
		})
	end)
end

function Analytics.CurrencyFlow(player, flowType, currency, amount,
		endingBalance, transactionType, itemSku)
	safe(function()
		AnalyticsService:LogEconomyEvent(player, flowType, currency,
			amount, endingBalance, transactionType, itemSku)
	end)
end

function Analytics.Progression(player, status, progressionPath, level)
	safe(function()
		AnalyticsService:LogProgressionEvent(player, status,
			progressionPath, level)
	end)
end

function Analytics.Milestone(player, milestone)
	if not MILESTONES[milestone] then return end
	safe(function()
		AnalyticsService:LogCustomEvent(player, "session_milestone", 1, {
			milestone = milestone,
		})
	end)
end

return Analytics
```

Notes: verify each AnalyticsService method signature and enum type
(e.g. `Enum.AnalyticsEconomyFlowType`) against current Creator Hub docs
before shipping; pass enums where the API expects them. Call sites live
in quest/inventory/monetization services at the moment the server fact
occurs — never in client scripts for outcome events.

## Synthetic examples (labelled)

### Synthetic example A — the benchmark mirage

*Synthetic, invented for illustration; numbers are illustrative only.*
A team reads that "good games have X% D1 retention" on a blog and
rebuilds onboarding chasing it, without measuring their own cohort.
Their actual drop was a broken mobile button at tutorial step 2.
Lesson: funnel first, external benchmarks never.

### Synthetic example B — client-logged funnel

*Synthetic, invented for illustration.*
Tutorial completion is logged by the client when the final UI closes.
Exploiters and a UI bug inflate completion; the team concludes
onboarding is fine while real completion is far lower. Fix: server
validates the final tutorial objective and logs from there.

## Failure modes

- **Invented benchmarks** → chasing other games' numbers, wrong fixes.
- **Client-logged outcomes** → forged/inflated funnels.
- **Free-form field values** → cardinality explosion, PII leakage.
- **Redefining events silently** → trend lines that lie.
- **DAU as retention** → acquisition spikes mask churn.
- **Tiny-cohort decisions** → noise shipped as strategy.
- **Unlogged currency sources** → invisible inflation/dupes.
- **Analytics errors breaking gameplay** → wrap calls, kill switch.
- **Logging everything** → unqueryable swamp, privacy risk, cost.
- **No decision log** → same debate every month, no learning.

## Prompt snippets

- "Design an event schema for these questions: {list}. Server-side only,
  enum fields, mapped to AnalyticsService APIs. Flag anything that
  needs client logging and label it directional."
- "Our D1 cohort retention fell after the update. List checks in order:
  cohort sizes, acquisition mix, version tagging, funnel changes.
  Do not cite external benchmarks."
- "Audit this analytics module for PII, free-form values, client-forged
  outcomes, and events with no decision attached."
- "Plan an A/B test for tutorial length: assignment, metric, window,
  stopping rule, and how we report it honestly."

## Metrics to watch

The metrics *are* the product here; watch their integrity too:

- Event volume per event per day (silence = broken instrumentation).
- Funnel step completion and drop-off, by platform class.
- D1/D7 cohort retention with cohort sizes, equal-window comparisons.
- Session length distribution (median, not only mean).
- Currency sources vs sinks per system per day.
- Payer conversion and repeat-purchase rate from own data.
- Schema version in force per release.

## Tools

- Creator Dashboard analytics (retention, engagement, revenue) — read
  definitions there, quote with date ranges.
- AnalyticsService custom/economy/funnel/progression events.
- Schema doc in version control next to the Analytics module.
- Decision log (doc or issue tracker) linked from schema.
- Spreadsheet/notebook for cohort tables when dashboard views are thin.

## Guardrails

- Never log chat, free-form player text, or personal data.
- Never quote external retention/conversion benchmarks as targets.
- Never punish or reward individual players from analytics events.
- Never let analytics calls yield or error into gameplay paths.
- Never change an event's meaning without a schema version bump.

## Checklist

- [ ] 3–5 written questions; every event maps to one
- [ ] Creator Dashboard baselines recorded with definitions + windows
- [ ] Schema in repo: names, fields, enums, server call sites
- [ ] Outcome events server-side; client events labelled directional
- [ ] Onboarding + core funnels instrumented per step
- [ ] D1/D7 cohorts defined; sizes reported with percentages
- [ ] Economy sources/sinks logged and reconciled
- [ ] Analytics wrapped (pcall + kill switch); volume sanity checked
- [ ] Decision log started; review cadence owned by a named person

## Ask first

- Before adding events with new field types or anything player-typed.
- Before price/reward experiments affecting real purchases.
- Before sharing analytics exports outside the team.
- Before deleting historical event data or schema versions.

## Edge cases

- **Launch/feature spikes**: cohorts from spike days behave differently;
  segment them instead of averaging them away.
- **Bots/alt accounts**: inflate new-player cohorts; watch completion
  funnels for impossible patterns before trusting retention.
- **Returning-player definition**: a 10-second rejoin counts or not —
  state the rule and keep it constant across comparisons.
- **Multi-place experiences**: log place id as an enum field or funnels
  blend lobby and gameplay.
- **Schema change mid-experiment**: freeze schema during test windows.

## Handoffs

- To **roblox-quest-system**: accept/complete funnel events.
- To **monetization-gamepasses**: purchase-granted events, payer metrics.
- To **game-loop-design**: retention hypotheses become loop changes.
- To **roblox-community-discord**: qualitative feedback to explain the
  quantitative drops (surveys, bug reports) — never as a substitute.

## Install

Copy this folder into your skills directory (e.g.
`.claude/skills/roblox-analytics-retention/SKILL.md`) or reference it
from your project instructions. Keep the schema doc with the code.

## FAQ

**What D1 retention should we aim for?** Your own baseline, improved.
External numbers come from different genres, audiences, and definitions;
this skill deliberately does not supply a target.

**Custom events or dashboard only?** Dashboard for platform-level
retention/engagement; custom events for *why* — funnels, quests,
economy. You need both to act.

**How many events is too many?** When an event has no decision attached
or nobody has looked at it in a month, remove it from the schema.

**Can we log from the client for UI funnels?** Yes, labelled directional.
Never mix client UI clicks into server outcome funnels.

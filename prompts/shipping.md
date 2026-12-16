# Shipping prompts: performance, analytics, money, launch, live ops

## P-37 Set a performance budget

**Use when** the game stutters or before adding content.
**Prompt**

```
Set a performance budget for <game> on <target device>. Give: frame time
target, max parts in view, max NPCs, max particles on screen, max remotes per
second, memory ceiling. Then list what to measure first and with which tool.
```

**Reject if** the budget has no numbers.

## P-38 Profile a stutter

**Use when** frame time spikes.
**Prompt**

```
The game stutters when <situation>. Here is the MicroProfiler description and
the scripts that run on that event: <paste>.
Rank likely causes by cost, name the measurement that confirms each, and give
the smallest change that would move the bar.
```

**Reject if** it guesses without naming a measurement.

## P-39 Analytics plan

**Use when** the game is about to have real players.
**Prompt**

```
Design the analytics plan for <game>: the three questions I need answered in
week one, the events that answer them, where each fires, and what decision each
result would change. No vanity metrics.
```

**Reject if** the plan logs everything and answers nothing.

## P-40 Read a retention chart

**Use when** players are not coming back.
**Prompt**

```
My D1 is <x> and D7 is <y>, session length <z>, with <n> new players.
Explain what this pattern usually means, list three candidate causes in the
game, and the cheapest test for each. Do not quote benchmarks you cannot source.
```

**Reject if** it invents industry averages.

## P-41 Price a gamepass

**Use when** adding a first paid item.
**Prompt**

```
I am adding <what the gamepass does> to <game> with <audience>.
Suggest three price points with reasoning based on what the item saves or
unlocks, not on "what other games charge". Say what it must never do to keep
the free path fair.
```

**Reject if** the answer is pay-to-win by design.

## P-42 Receipt handler review

**Use when** selling developer products.
**Prompt**

```
Review this ProcessReceipt handler: <paste>. Check idempotency by PurchaseId,
grant before granting the purchase, save before returning granted, error
handling, and what happens on a duplicate receipt.
```

**Reject if** it grants twice on retry.

## P-43 Launch checklist

**Use when** publishing.
**Prompt**

```
Build the launch checklist for <game>: dashboard fields, icon and thumbnail
specs, age questionnaire answers, licence audit, private test plan, analytics,
rollback plan, and the first-hour monitoring list. Number the steps.
```

**Reject if** it skips the age questionnaire.

## P-44 Thumbnail concepts

**Use when** the icon is not working.
**Prompt**

```
Give five thumbnail concepts for <game> at 1920x1080. Each: the action shown,
the text (max four words), the focal point, and why it reads at 25 percent
size. No fake gameplay, no borrowed art.
```

**Reject if** a concept needs art the game does not have.

## P-45 Patch notes

**Use when** shipping an update.
**Prompt**

```
Write patch notes for <update> in four sections: new, fixed, changed, known.
Plain language, no marketing, no numbers I did not give you. Under 150 words.
```

**Reject if** it hides a nerf.

## P-46 Incident response

**Use when** something breaks live.
**Prompt**

```
Live incident: <symptom>. Players affected: <scope>.
Give me: the first three checks, the fastest mitigation, whether to roll back,
what to post in Discord now, and what to fix before republishing.
```

**Reject if** the first step is "rewrite the system".

## P-47 Post-mortem

**Use when** the incident is over.
**Prompt**

```
Write a blameless post-mortem for <incident>. Timeline from evidence, root
cause, why it was not caught, the one change that prevents recurrence, and the
test that proves the change works. No speculation presented as fact.
```

**Reject if** the cause is "human error" with no mechanism.

## P-48 What to build next

**Use when** the game is stable and you need direction.
**Prompt**

```
Here are my numbers: <retention, session length, top drop-off, revenue>.
Here is player feedback: <quotes>.
Rank the next three things to build by expected effect on retention, with the
reasoning and the smallest version of each.
```

**Reject if** the answer is a new feature with no link to the numbers.

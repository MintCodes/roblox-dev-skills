# Module 11 — Analytics & Iteration: Let Your Numbers Teach You

**Zero to Hero: Roblox Game Development** ← Previous: [Module 10 — Growth & Marketing](10-growth-marketing.md) · [Next: Module 12 — Scaling to Income →](12-scaling-to-income.md)

Your game is live. You are posting clips. Some players show up. Now the question that separates guessing from
improving:

**What are players actually doing in my game?**

Analytics is just counting things carefully: how many players came, how long they stayed, where they got stuck,
whether they returned. This module teaches you to read those numbers in plain language and turn them into fixes.

This module covers:

1. The five numbers that matter most.
2. D1 and D7 retention, explained simply.
3. Session length and what it tells you.
4. Funnels: finding where players drop off.
5. Reading the Creator Dashboard analytics.
6. Fixing onboarding (the first minutes).
7. Running small update experiments.
8. Knowing when to pivot or stop.

> Honest note: numbers describe what happened; they do not tell you
> why. You still need to watch players and ask questions. And with very
> few players, numbers jump around wildly — 3 players returning out of
> 10 is not a trend, it is Tuesday. Small numbers need patience.

**Companion skill:**
[`../skills/roblox-analytics-retention/SKILL.md`](../skills/roblox-analytics-retention/SKILL.md) has the deeper
version of everything here. For the community side of feedback, see
[`../skills/roblox-community-discord/SKILL.md`](../skills/roblox-community-discord/SKILL.md).

---

## 1. The five numbers that matter

You could track fifty things. Start with five:

| Number | Plain meaning | Question it answers |
|---|---|---|
| Visits / plays | How many times the game was joined | Is anyone finding it? |
| Unique players | How many different people played | How many humans, not just joins? |
| Session length | How long a typical visit lasts | Is it fun once they are in? |
| Retention (D1, D7) | % who come back after 1 day / 7 days | Is it worth returning to? |
| Conversion (if monetized) | % of players who buy something | Does anyone value it enough to pay? |

Everything else is detail. If visits are low but session length and retention are healthy, your problem is
marketing (Module 10). If visits are fine but people leave in a minute and never return, your problem is the
game itself — usually the first minutes.

That one distinction will save you months of fixing the wrong thing.

---

## 2. Retention: D1 and D7, explained

**Retention** asks: of the players who played for the first time on a given day, how many came back later?

- **D1 retention:** percentage who returned the next day (day 1 after their first play).
- **D7 retention:** percentage who returned a week later (day 7).

**Synthetic example** (made up numbers for learning — not real data and not a benchmark): imagine 100 new
players try your game on Monday.

- 25 of them play again on Tuesday → D1 retention is 25%.
- 10 of them play again the next Monday → D7 retention is 10%.

That is all it is. No magic.

### Why retention matters more than visits

Visits can be bought with ads or luck. Retention cannot be faked for long, because it means real people chose to
come back. It is also a key signal for recommendations (Module 10): games players return to get shown to more
players.

### What affects retention

- **First impression:** did the first session make sense and feel fun?
- **Goals:** is there something to work toward tomorrow (unlocks, levels, a streak, a half-finished build)?
- **Friends:** playing with friends is a reason to return.
- **Updates:** new content gives regulars a reason to check in.
- **Respect for time:** progress that saves, no punishing resets.

### Reading retention without fooling yourself

- Compare your game to **its own past**, not to giant hit games. Is your D1 better this month than last month?
  That is the question.
- Wait for enough players. With 20 new players, one person is 5%. Percentages will swing. Look at trends over
  weeks.
- A video going viral can *lower* retention percentage while bringing more total returning players — because the
  new crowd is less targeted. Look at both the % and the actual counts.

---

## 3. Session length: how long they stay

**Session length** is how long one visit lasts. Dashboards usually show an average or median. The median (the
middle value) is often more honest, because a few players AFK-ing for hours can drag an average up.

What session length can tell you:

| Pattern | Possible meaning | What to check |
|---|---|---|
| Very short (under a minute) | Confusion, slow loading, wrong audience, instant boredom | Watch a new player; check load time; check your icon/title honesty |
| Short but returning often | Quick fun loop — can be fine for mini-games | Is one loop satisfying? Is there a reason for "one more round"? |
| Long sessions, low retention | Fun once, nothing to return for | Add goals, unlocks, daily reasons |
| Long sessions, good retention | Healthy game | Keep updating; market more |

There is no universal "good" session length. A one-minute racing game and a building game are different animals.
Judge against your game's design: if one race takes a minute, a 6-minute session means ~6 races — that is a
player having fun.

**Synthetic example:** our made-up cart game. If the median session is 90 seconds, most players do one race and
leave. If it is 8 minutes, they are racing again and again. Same game, very different health — and the fix is
different (better first race vs more tracks).

---

## 4. Funnels: where players drop off

A **funnel** is a series of steps players take, with counts at each step. Players "drop off" between steps. The
biggest drop is usually your biggest fix.

Example funnel for a new player:

```
Joined the game            100 players   (synthetic example)
Finished the tutorial       70
Played one full round       55
Earned first reward         40
Came back next day          25
```

Reading it: the tutorial loses 30 people — the biggest single drop. Before adding new content, fix the tutorial.
Maybe it is too long, boring, or confusing. Watching two new players will usually show you exactly where.

### Building your own funnel

1. List the 4–6 steps a new player should take in your game.
2. Count how many reach each step. Use dashboard analytics where available, and/or add your own simple tracking
   events (the analytics skill shows how) — counts only, no personal data.
3. Find the biggest percentage drop between two steps.
4. Fix that one thing. Then measure again.

Common drop-off points and usual causes:

| Drop-off point | Usual causes |
|---|---|
| Join → spawn loaded | Slow loading, huge map, too many assets |
| Spawn → first action | Confusing spawn, no clear goal, walls of text |
| Tutorial start → finish | Too long, unskippable, boring, buggy |
| First round → second round | First round not fun, unfair matchmaking, long waits |
| Play → purchase (if monetized) | Price, unclear value, pay-to-win feeling |
| Session → next day | No goals left, progress lost, nothing new |

### Checkpoint 1

- [ ] I can explain D1 and D7 retention in my own words.
- [ ] I know my game's rough session length and what it means for my genre.
- [ ] I wrote my new-player funnel steps and found the biggest drop.

---

## 5. Reading the Creator Dashboard analytics

Roblox gives you analytics in the Creator Dashboard for your experience. Menu names change over time, so treat
this as a map, not turn-by-turn directions — and check the Creator Docs (create.roblox.com/docs) for current
details.

What to look at, in order:

1. **Overview / plays:** visits and unique players over time. Look at the shape: spikes (a video? an update?),
   steady growth, or decline?
2. **Retention:** D1/D7 (and longer) for new players. Compare weeks, not days.
3. **Session length / play time:** median if available.
4. **Monetization (if any):** revenue, paying users, top products. Module 12 covers money honestly; here just
   learn where it lives.
5. **Acquisition / traffic sources (if shown):** where players came from — search, recommendations, external.
   This tells you which marketing is working.

### A weekly analytics routine (15 minutes)

Pick one day a week. Same day, same questions:

1. Visits and unique players this week vs last week?
2. D1 retention trend — up, down, flat?
3. Median session length — changed?
4. Biggest funnel drop right now?
5. What did I change last week, and did numbers move after it?
6. One fix or experiment for next week. Just one.

Write the answers in a notebook or your vault. A simple table you keep yourself beats a fancy dashboard you
never open:

| Week | Visits | New players | D1 | Median session | Change I made | Result |
|---|---|---|---|---|---|---|
| (synthetic) W1 | 300 | 180 | 15% | 2 min | Shortened tutorial | — |
| (synthetic) W2 | 340 | 200 | 22% | 3.5 min | Added daily reward | D1 up |

Those rows are invented to show the format. Your real numbers will be smaller or bigger — what matters is the
trend and the notes.

### Traps when reading numbers

- **Checking hourly.** Numbers need days to mean anything. Hourly checking is just anxiety with charts.
- **One spike = success.** A spike that vanishes means a video or shout-out, not a healthy game. Retention is
  the health check.
- **Comparing to mega-games.** They have huge teams and years of updates. Compare to last month's you.
- **Changing five things at once.** Then you cannot tell what worked.
- **Ignoring players' words.** If numbers say "fine" but every comment says "confusing," believe the comments
  and go watch someone play.

---

## 6. Fixing onboarding: the first minutes decide

**Onboarding** is everything from joining to understanding the fun. Most games lose most players here. It is the
highest-value fix in almost every beginner game.

### The first-minute checklist

- [ ] Player spawns somewhere safe and interesting, not staring at a wall.
- [ ] One clear goal is visible immediately ("Race!", an arrow, a glowing door).
- [ ] Controls are shown in context, briefly — not a 10-page manual.
- [ ] The first fun thing happens within ~30 seconds.
- [ ] First reward comes quickly (coins, a win, an unlock, a funny moment).
- [ ] Tutorial is short, skippable, and teaches by doing.
- [ ] No forced waiting: no long queues or timers before first play.
- [ ] Works on a phone: big buttons, readable text, joystick-friendly.

### How to find onboarding problems

1. **Watch silently.** Get a friend (or a kind stranger from your community) to play first-time while you watch
   without helping. Every place they hesitate is a bug in your communication.
2. **Record your own first minute** and watch it as a stranger. Where would you click? What is unclear?
3. **Read the funnel.** Join→first action and tutorial drops point straight at onboarding.
4. **Ask one question:** "What did you think you were supposed to do?" The gap between their answer and your
   intention is your fix list.

### Common onboarding fixes

| Problem | Fix |
|---|---|
| Players wander at spawn | Arrow/sign to the goal; spawn facing the action |
| Tutorial skipped or hated | Shorten to essentials; teach during play; make skippable |
| Too much text | One line at a time, big font, only when needed |
| First round too hard | Gentle first level; bots/easy mode; quick first win |
| Nothing to do while waiting | Practice area, mini-challenge, spectate mode |
| Players do not know rewards exist | Show the unlock screen early; first reward fast |

Fix onboarding before adding content. New content helps players who stay; onboarding decides how many stay at
all.

---

## 7. Update experiments: change one thing, measure

An **experiment** is a deliberate change with a prediction, so you learn instead of guessing.

### The experiment loop

1. **Observe:** "Tutorial drop is our biggest funnel loss."
2. **Hypothesise:** "If the tutorial is half as long, more players will finish it and D1 will rise."
3. **Change one thing:** shorten the tutorial. Only that.
4. **Wait:** give it enough days and players to compare fairly — usually at least a week for small games.
5. **Compare:** funnel + D1 before vs after. Keep, revert, or adjust.
6. **Write it down:** what you changed, what happened, what you learned.

**Synthetic example:** cart game again. Hypothesis: "Players leave after one race because the next race takes
too long to start. If we cut the wait from 30s to 10s, median session length will rise." Change only the wait.
Measure a week. Whatever the result, you learned something real about your players.

### Experiment ideas for beginners

- Shorten or skip-ify the tutorial.
- Move the spawn to face the main activity.
- Give the first reward sooner.
- Add a daily reward or streak.
- Add one new goal/unlock for returning players.
- Change the icon (clearer subject) and watch CTR/visits.
- Reduce waiting time between rounds.
- Make the first level easier.

### Rules for honest experiments

- One change at a time, or you learn nothing.
- Decide what "worked" means before you look (which number, how much).
- Do not stop early because day one looks good or bad. Small numbers lie.
- A failed experiment is not wasted time — it is a map of what your players do not want. Write it down and move
  on.
- Never experiment with dark patterns: fake buttons, trick purchases, hiding prices. That is not iteration, that
  is scamming your players.

---

## 8. When to pivot, and when to stop

Not every game should live forever. Knowing when to change direction (**pivot**) or stop is a pro skill, not
giving up.

### Signs to pivot (change the game, keep going)

- Players enjoy one part and ignore the rest → build around the fun part.
- Retention is okay for a small loyal group, but nobody new converts → onboarding or icon/title problem; fix the
  doorway.
- Your genre is crowded but a twist is working → lean into the twist.
- Feedback keeps asking for the same thing → that is your roadmap.

### Signs to stop and start something new

- After honest fixes and several updates over weeks/months, almost nobody returns, and you cannot find why.
- You dread opening the project. Burnout kills more dev careers than bad numbers. A fresh small game often
  teaches more than month six of forcing a dead one.
- The idea needs skills/budget you do not have yet. Park it, build smaller, come back stronger.
- It depends on copied IP or assets you cannot legally use. Stop now, before it grows.

### How to stop well

1. Tell your players honestly: "I'm pausing updates to build something new. The game stays up. Thank you for
   playing."
2. Keep the game playable if you can; do not delete people's progress out of frustration.
3. Write a post-mortem: what worked, what did not, what you learned. This page is worth more than the game was.
4. Carry the good parts — code, systems, community, lessons — into the next game. Nothing is wasted if you wrote
   it down.

Many successful devs have a folder of small finished games behind them. Each one was tuition. Finishing and
learning beats endlessly polishing one game nobody plays.

---

## 9. Exercises

**Exercise 1 — Explain it back (10 min).** Without looking, write what D1 retention, D7 retention, session
length, and funnel drop-off mean, in your own words, with a made-up example each. Check against Sections 2–4.

**Exercise 2 — Dashboard tour (20 min).** Open your Creator Dashboard analytics. Find visits, unique players,
retention, and session length. Write this week's numbers in a table like the one in Section 5. This is your
baseline.

**Exercise 3 — Funnel sketch (20 min).** List your new-player steps. Estimate or measure counts at each step.
Circle the biggest drop and write two possible causes.

**Exercise 4 — Silent watch (30 min).** Watch one first-time player without helping. Write down every
hesitation. Fix the top one this week.

**Exercise 5 — One experiment (1 week).** Pick one change from Section 7. Write the hypothesis and the number
you will watch. Ship it, wait a week, compare, write the result — whatever it is.

**Exercise 6 — Keep/pivot/stop review (20 min).** Answer honestly: Are players returning? Am I still learning?
Do I still enjoy opening this project? Decide: keep iterating, pivot, or park it — and write why.

---

## 10. Module checkpoint

- [ ] I can explain retention, session length, and funnels in plain words.
- [ ] I found my analytics in the Creator Dashboard and recorded a baseline.
- [ ] I know my biggest funnel drop-off and a likely cause.
- [ ] I watched a new player and fixed an onboarding problem.
- [ ] I ran (or planned) one single-change experiment with a hypothesis.
- [ ] I have a weekly 15-minute analytics routine.
- [ ] I know my keep / pivot / stop criteria — and that stopping well is allowed.

You now improve based on evidence instead of vibes. Final module: what happens if the game grows — teams, money,
DevEx, and staying safe and sane for the long run.

---

**Zero to Hero: Roblox Game Development** ← Previous: [Module 10 — Growth & Marketing](10-growth-marketing.md) · [Next: Module 12 — Scaling to Income →](12-scaling-to-income.md)

**Related skills:** [roblox-analytics-retention](../skills/roblox-analytics-retention/SKILL.md) ·
[roblox-community-discord](../skills/roblox-community-discord/SKILL.md) ·
[monetization-gamepasses](../skills/monetization-gamepasses/SKILL.md)

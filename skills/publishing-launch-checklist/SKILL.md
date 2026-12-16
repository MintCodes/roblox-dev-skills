---
name: publishing-launch-checklist
description: "Use when preparing a Roblox experience for private testing, public launch, or a major update: Creator Dashboard setup, honest icon/thumbnail/description, age guidelines and maturity questionnaire, servers, analytics, DMCA/asset licence audit, moderation, launch-day and rollback plans. Trigger on: publish, launch, go public, Creator Dashboard, thumbnail, age rating, DMCA audit."
license: MIT
---

# Publishing & Launch Checklist for Roblox

Take an experience from private prototype to public launch without
misleading players, breaking platform rules, or discovering on launch
day that nobody can join, save, or be moderated.

> Platform UI, policy names, and questionnaire wording change. Verify
> every step against the current Creator Dashboard and Creator Hub
> documentation at launch time; this skill is a checklist, not a
> substitute for current policy. No launch statistics are supplied —
> measure your own.

## When to use

- First public launch of an experience.
- Moving private → friends/testers → public in stages.
- A major update, rebrand, or new monetization going live.
- Auditing icon, thumbnails, title, and description for honesty.
- Preparing moderation, analytics, and rollback before traffic arrives.

## Do NOT use

- To evade moderation, age/maturity classification, or DMCA takedowns.
- To write clickbait thumbnails/descriptions that misrepresent gameplay.
- As legal advice. Licence and IP questions beyond a basic audit need
  qualified advice; when unsure, remove or replace the asset.
- To promise launch outcomes (players, revenue, featuring). None are
  predictable from a checklist.

## Inputs to collect first

1. Experience name, genre, one-sentence honest pitch.
2. Owner: personal account or group; who has edit/publish permissions.
3. Current state: private/public, places included, version history.
4. Target audience and intended maturity level (to verify, not assume).
5. Monetization present: passes, products, subscriptions, paid random
   items — each with its policy check status.
6. Asset inventory: models, audio, images, fonts, plugins, code libraries,
   with source and licence for each.
7. Data persistence: what saves, tested how, migration plan if changed.
8. Team roles on launch day: publisher, moderator, comms, rollback owner.
9. Support route: where players report bugs/abuse; who reads it, how often.
10. Definition of "launch worked" for *this* team (stability, feedback,
    retention of your own testers) — written before launch day.

## Creator Dashboard setup

Work through the dashboard deliberately; screenshot/record settings so
changes are auditable.

- [ ] Experience created under the correct owner (group vs personal —
      moving ownership later is painful; decide now).
- [ ] Name final-checked for trademark/confusion with existing games
      and brands; no borrowed IP in the name.
- [ ] Places list reviewed: start place correct, unused places removed
      or private, teleport destinations tested end-to-end.
- [ ] Permissions: only trusted accounts can edit/publish; remove
      ex-collaborators; two-factor authentication on owner accounts.
- [ ] Version history understood: how to view and revert a published
      version (test the revert path in private before launch).
- [ ] Developer products / passes created in the dashboard match the
      IDs in code; test purchases in a test environment where available.
- [ ] Badges, if any, are earnable as described; no impossible badges.
- [ ] Social links, if used, point to accounts the team controls and
      comply with current platform rules for off-platform links.

## Icon, thumbnails, description — honest packaging

The store page is a promise. Every element must be true of the game
a player joins today, not the roadmap.

### Icon
- Readable at small size: one subject, high contrast, minimal text.
- Shows actual game art/characters, not stock or another game's style
  copied closely enough to confuse.
- No fake UI buttons ("PLAY", fake notifications), no misleading
  arrows/circles implying content that does not exist.

### Thumbnails
- Real gameplay captures or faithful renders of real content.
- Show the core verb and variety that exists now (areas, modes).
- No staged features, items, or player counts that are not in game.
- Check text legibility on phone; avoid tiny paragraphs on images.
- Alt consideration: colour-blind-safe contrast for key elements.

### Title & description
- Title: searchable genre words are fine; keyword stuffing and
  impersonation are not.
- Description structure: hook sentence → what you do → key features
  that exist → controls → update note → credits/support route.
- Controls listed for keyboard, gamepad, and touch as applicable.
- No fake update claims ("NEW!" for old content), no invented player
  counts, awards, or endorsements.
- Credits for licensed assets where the licence requires attribution.
- Language: plain, age-appropriate, no contact info that policy forbids.

Honesty test: a player who joins from this page should say "this is
what was shown" within the first minute.

## Age guidelines, questionnaire, maturity

- Complete the maturity/age questionnaire in the Creator Dashboard
  truthfully for the content actually present: violence, fear, humour,
  gambling-like mechanics, user-generated content, chat, etc.
- Re-answer it whenever content changes materially (new combat, horror
  elements, paid random items, UGC features).
- Design to the classification you claim: if content would push the
  rating up, either change the content or accept the higher rating.
- Check current guidance on: paid random items and odds disclosure,
  trading, off-platform links, and advertising to younger players.
  These areas change; verify at launch, do not rely on memory.
- If the game includes voice/text chat, confirm current chat settings,
  filtering, and age-gating behaviour in a test account.
- Keep a dated record of questionnaire answers and who submitted them.

Never under-declare to reach a larger audience. Misclassification
risks moderation action and, worse, exposes younger players to content
their guardians did not agree to.

## Private → public staging

1. **Private**: team only. Fix save/load, join flow, core loop.
2. **Closed test**: named testers / group members. Fresh accounts,
   phone + desktop, sound off. Collect structured feedback.
3. **Soft public** (optional): public but unpromoted; watch errors,
   server behaviour, and first-session completion quietly.
4. **Public launch**: packaging final, moderation staffed, rollback ready.
5. **Post-launch**: daily checks for the first week (errors, reports,
   economy, save failures), then settle into update cadence.

Gate each stage on exit criteria written in advance, e.g. "no known
save-loss bug; first-60s completion observed on 5 fresh testers;
moderation rota staffed for launch weekend." Do not promote a stage
because a date arrived.

## Servers & performance readiness

- [ ] Max players per server set deliberately for the genre and tested
      at that count (or simulated load), not left at a default.
- [ ] Reserved/private servers: decide if offered; test join/owner flow.
- [ ] Server age/version behaviour understood: how updates roll to new
      servers, and what happens to players in old servers.
- [ ] Join flow tested: full server, teleport failure, shutdown message.
- [ ] Performance on low-end phone: frame rate, memory, load time;
      streaming settings reviewed for large maps.
- [ ] Error logging visible to the team (developer console / analytics
      errors) and someone actually watches it on launch day.
- [ ] DataStore/session-locking behaviour tested under join-leave-join
      and server shutdown; no duplication or loss in tests.
- [ ] Exploit surface sanity-checked (server authority on currency,
      damage, purchases) — deep work belongs to the security skill.

## Analytics readiness

Define events before launch; you cannot retroactively measure week one.

Minimum useful set (adapt names to your system):
- `join`, `first_action`, `first_reward`, `session_chunk_complete`
- `tutorial_step` (per step, to find drop-off)
- `purchase_attempt`, `purchase_success`, `purchase_fail`
- `error` (grouped, with place/version), `save_fail`
- `return_day_1` style cohort markers computed from your own data

Rules:
- Compare your versions/cohorts against each other; do not benchmark
  against invented industry figures.
- Dashboards answer decisions: "which tutorial step loses people?",
  not vanity totals.
- Respect privacy rules and platform analytics terms; collect the
  minimum needed, no personal data in custom event payloads.

## DMCA & asset licence audit

Build the inventory before launch, not after a takedown notice.

| Asset | Type | Source | Licence / permission | Attribution needed? | Verified by/date |
|---|---|---|---|---|---|
|  | model/audio/image/font/code | self-made / marketplace / library / commissioned |  |  |  |

Audit steps:
1. List everything not made by the team, including "free" toolbox items.
2. For each: who made it, what licence, does it allow commercial use
   in a monetized game, is attribution required, is resale/redistribution
   restricted?
3. Commissioned work: written agreement covering ownership/licence,
   payment, and use in marketing. Chat messages are weak evidence;
   get it in writing.
4. Music/audio: highest-risk category. Only use audio you made, licensed
   for this use, or from libraries whose terms you have read. A song
   being "royalty-free" somewhere does not clear it everywhere.
5. Fonts and icons: check embedding/commercial terms.
6. Code libraries/packages: record licence (e.g. MIT) and keep notices.
7. Remove anything with unknown provenance. "Everyone uses it" is not
   a licence.
8. Know the takedown process: where notices arrive, who responds, how
   fast you can replace an asset, and never re-upload removed content
   to evade a strike.

## Moderation readiness

- [ ] In-game report route works and reaches a human queue.
- [ ] Team roles/permissions for kick/ban tooling tested; abuse of
      admin powers is itself a moderation risk — least privilege.
- [ ] Chat filtering behaviour verified; custom chat systems checked
      against current policy requirements.
- [ ] Rules posted in-game/description in plain language.
- [ ] Ban/appeal process written: evidence kept, appeal route, who decides.
- [ ] UGC surfaces (building, drawing, naming) reviewed for abuse
      vectors and filtering before they go public.
- [ ] Launch-week rota: who is online when, escalation path, and a
      "pause promotion / make private" decision-maker named.
- [ ] No team member moderates while exhausted at 3am; rota beats heroics.

## Update cadence

- Publish on a cadence the team can sustain (weekly/biweekly/monthly —
  your choice, kept honestly), not a launch-week sprint then silence.
- Patch notes: what changed, what was fixed, known issues. No fake
  "massive update" language for a bugfix.
- Economy/progression changes announced before they land; never
  silently devalue earned items.
- Version every release; keep the previous known-good version
  identifiable for rollback.
- Test updates in private/closed first; ship to public in a low-risk
  window for your audience, with staff online afterwards.

## Launch day checklist

Before flipping public:
- [ ] Final build published; version number/place IDs recorded
- [ ] Fresh-account join test on phone + desktop, sound off
- [ ] Save/load, purchase test, teleport, report route all verified
- [ ] Icon/thumbnails/description pass honesty test; questionnaire current
- [ ] Analytics events firing in test; error log being watched
- [ ] Moderation rota staffed; rollback owner named and reachable
- [ ] Support route open; known-issues note drafted
- [ ] Announcement posts drafted, truthful, scheduled after go-live check

First hours:
- [ ] Watch errors, server counts, save failures, reports
- [ ] Reply to early bug reports; log every issue with version
- [ ] Fix-forward only for small safe fixes; otherwise rollback decision

First week:
- [ ] Daily review: errors, moderation queue, economy, tutorial drop-off
- [ ] One honest update post: what you heard, what changes next
- [ ] Retro: what surprised you; update this checklist for next launch

## Rollback plan

Write it before launch; decide triggers in advance.

- Triggers: save loss/duplication, purchase failures, join failures,
  severe exploit, moderation emergency, wrong build published.
- Steps: who decides → revert to last known-good version in dashboard
  (path tested in private) → players in old servers handled → comms
  post (what happened, what players lost/kept, compensation if any) →
  fix in private → re-stage through closed test.
- Data: know whether rollback affects saved data; never roll back code
  in a way that corrupts newer save schemas without a migration plan.
- Making the experience private temporarily is a valid rollback step;
  a short honest closure beats a broken public game.

## Workflow

1. Audit packaging, questionnaire, and asset licences (tables above).
2. Stage private → closed → soft public → public, gated on exit criteria.
3. Define analytics events and staff moderation before promotion.
4. Rehearse rollback; name owners for publish, moderation, comms.
5. Launch, watch first hours, review daily for a week, write the retro.

## Metrics

Measure your own launch; no benchmarks are supplied or implied.
Track join success, first-action/first-reward completion, tutorial
step drop-off, error and save-failure counts by version, report queue
age, and purchase success/failure — each tied to a decision it informs.

## Decision tables

### Ready to go public?
| Question | If no |
|---|---|
| Fresh tester completes first 60s unaided? | Fix onboarding, stay closed |
| Save/load tested under shutdown + rejoin? | Stay private; data bugs are launch-killers |
| Every asset's licence verified in table? | Remove/replace unverified assets |
| Questionnaire matches actual content? | Re-answer truthfully before launch |
| Moderation staffed for launch window? | Delay promotion or launch |
| Rollback path tested? | Test revert in private first |

### Fix-forward vs rollback
| Situation | Move |
|---|---|
| Cosmetic bug, no data/economy impact | Fix-forward in next patch |
| Save loss, duplication, purchase failure | Rollback / private, then fix |
| Exploit printing currency | Private or disable system, then fix |
| Thumbnail/description mismatch found | Fix packaging immediately; note in update post |

## 100-point rubric

| Area | Points | Full marks look like |
|---|---:|---|
| Dashboard & permissions | 10 | Correct owner, least-privilege, 2FA, revert tested |
| Honest packaging | 15 | Page promise matches first minute of play |
| Age/maturity accuracy | 10 | Questionnaire truthful, dated, re-checked on change |
| Staged rollout | 10 | Exit criteria per stage, gates honoured |
| Servers & performance | 15 | Tested at max players + low-end phone |
| Analytics | 10 | Events defined pre-launch, decision-oriented |
| Licence audit | 15 | Every asset tabled, unknowns removed |
| Moderation | 10 | Report route, rota, appeal process live |
| Rollback & comms | 5 | Triggers, owner, draft post ready |
| **Total** | **100** | Launch ≥85, zero tolerance on licence/maturity gaps |

## Templates

### Short template
```markdown
# <Game> Launch — <date>
Owner/group: ___  Version: ___  Stage: private/closed/public
Pitch (honest, one sentence): ___
Packaging checked: icon ☐ thumbs ☐ description ☐ questionnaire ☐
Licence audit complete: ☐  Moderation rota: ___  Rollback owner: ___
Exit criteria for this stage: ___
Known issues: ___  Support route: ___
```

### Full template
```markdown
# <Game> — Launch Plan
## Ownership, places, permissions
## Packaging (icon/thumbnails/title/description + honesty test result)
## Age/maturity questionnaire (answers, date, submitter)
## Staging plan + exit criteria per stage
## Servers/performance test results
## Analytics events + dashboards + decisions they inform
## Asset licence audit table
## Moderation plan (tools, rota, rules, appeals)
## Update cadence + patch-note format
## Launch day runbook (hour by hour, owners)
## Rollback triggers, steps, comms draft
## Post-launch retro (filled after week one)
```

## Synthetic examples (labelled, invented for illustration)

### Example A — SYNTHETIC: "Lantern Keeper" soft launch
Closed test with 8 fresh testers found tutorial step 3 drop-off;
team stayed closed one extra week, fixed signage, re-tested. Licence
audit caught a marketplace audio loop with unclear terms — replaced
with a self-recorded chime. Soft public with no promotion for three
days; error log clean; then announced. Rollback never needed, but the
revert path had been rehearsed in private.

### Example B — SYNTHETIC: "Rooftop Runners" rollback
Launch build shipped a save-schema change that wiped personal-best
times on rejoin. Trigger met (data loss) → experience made private,
comms post within the hour explaining times would be restored from
the prior schema, fix tested closed, relaunched next day. Lesson
recorded: schema changes always ship with a migration test.

Both examples are invented; they illustrate process, not real events
or expected outcomes.

## Failure modes

- **Clickbait packaging**: joins spike, trust and ratings crater.
- **Questionnaire drift**: content grew scarier/more violent; rating stale.
- **Toolbox roulette**: unlicensed models/audio → takedown mid-launch.
- **Unstaffed launch**: reports pile up while the team sleeps.
- **Big-bang release**: no closed stage; first real test is the public.
- **Silent economy change**: earned items devalued without notice.
- **No rollback rehearsal**: revert path discovered during the incident.
- **Analytics afterthought**: week-one questions unanswerable forever.

## Prompt snippets

```text
Audit this store page text against the feature list. Flag every claim
not true of the current build. Rewrite honestly, same length.
```
```text
Turn this asset list into a licence audit table. Mark unknown
provenance as REMOVE until verified. Do not assume licences.
```
```text
Write a launch-day runbook from this checklist with owners and
rollback triggers. No invented metrics or promises.
```

## Tools

- Creator Dashboard (settings, questionnaire, versions, products).
- Creator Hub documentation — verify current policy/UI wording there.
- Fresh test accounts; phone + desktop; device emulation in Studio.
- Asset audit spreadsheet (template above); decision log for launch calls.
- Error/analytics dashboards defined before launch day.

## Guardrails

- Truthful packaging and questionnaire answers, always.
- No unlicensed assets; unknown provenance means remove.
- Least-privilege permissions; 2FA on owner/publisher accounts.
- Verify current policy for paid random items, trading, links, chat,
  and advertising before launch — do not rely on this file's memory.
- Player data: collect minimum, never put personal data in analytics.
- Compensation/communication honesty after incidents; no silent fixes
  to data loss.

## Checklist

- [ ] Owner, places, permissions, 2FA verified
- [ ] Icon/thumbnails/description pass honesty test
- [ ] Questionnaire truthful and dated
- [ ] Stages + exit criteria written; current stage gate met
- [ ] Servers/performance tested at realistic load + low-end device
- [ ] Analytics events firing; error log watched
- [ ] Licence audit table complete; unknowns removed
- [ ] Moderation tools, rota, rules, appeals ready
- [ ] Update cadence chosen and sustainable
- [ ] Rollback triggers/owner/comms drafted; revert rehearsed

## Ask first

- Before flipping public, changing owner/group, or deleting places.
- Before changing maturity-relevant content or monetization type.
- Before using any asset whose licence is unclear.
- Before announcing dates publicly.
- Before compensating players or rolling back data-affecting builds.

## Edge cases

- **Group-owned games**: revenue/payout and permission roles need
  explicit agreement among members before launch.
- **UGC-heavy games**: filtering/moderation design is a launch blocker,
  not a post-launch feature.
- **Re-launch/rebrand**: re-run questionnaire + licence audit; old
  packaging claims must be re-verified, not inherited.
- **Solo dev**: shrink launch scope, staff fewer hours honestly, and
  lean on soft-public staging instead of a big announcement.

## Handoffs

- From game-loop-design: promises the page may honestly make.
- To monetization skill: product/pass list + policy checks outstanding.
- To security skill: exploit surface + admin tooling permissions.
- To community/comms: announcement drafts, known-issues, retro post.

## Install

Copy this folder into your skills directory, e.g.
`.claude/skills/publishing-launch-checklist/SKILL.md` (Claude Code)
or your agent's equivalent skills path. Folder name = `name`.

## FAQ

**Private or public first?** Always staged: private → closed →
(optional soft public) → public, gated on written exit criteria.
**Can thumbnails be renders, not screenshots?** Yes if they faithfully
show real content; no if they stage features that do not exist.
**What if an asset's licence is probably fine?** "Probably" = remove
or replace until verified in the audit table.
**Launch went badly; hide it?** No. Roll back if triggers are met,
communicate plainly, fix in closed, relaunch. Trust compounds.

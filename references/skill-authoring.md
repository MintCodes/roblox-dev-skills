# Skill authoring rules for this repo

Read this before adding or rewriting a skill. The validator enforces part of
it; the rest is craft.

## File layout

```
skills/<slug>/SKILL.md          the skill, under 600 lines
skills/<slug>/references/*.md   optional deep detail, loaded on demand
skills/<slug>/scripts/*         optional runnable helpers
skills/<slug>/assets/*          optional templates the skill copies
```

One folder per skill. The folder name must equal the frontmatter `name`.
Lowercase, hyphens, no version suffix.

## Frontmatter

```yaml
---
name: roblox-something
description: "Use when <situation the user is in>. <What it does, in one clause>. Triggers on \"phrase\", \"phrase\"."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---
```

Rules:
- `description` under 1,024 characters, and it must start with a trigger.
  This is the only text an agent sees before deciding to load the skill, so
  it carries the whole routing decision.
- Put the user's own words in it. "particles lag", "my data got wiped",
  "AnimationTrack not playing" are the phrases people actually type.
- `last_verified` is the date you last checked the facts against live docs.
  If you cannot date it, you cannot claim it.

## Body shape

Drop any section that does not earn its place. Order:

1. `When to use` and `When NOT to use`. Negative routing prevents the skill
   from being loaded for the wrong problem.
2. `Inputs to collect first`, so the agent asks before it writes.
3. `Core principles`, five to seven non-negotiables.
4. `Workflow`, numbered, with an exit test per step where possible.
5. `Decision tables`, the option, the condition, the reason.
6. `Templates`, real code with a comment saying where it runs.
7. `Failure modes`, including the ones AI code causes.
8. `Checklist`, something a human can tick before shipping.
9. `Handoffs`, the neighbouring skills.
10. `FAQ`, only for questions that keep coming back.

## Writing rules

- Concrete over abstract. "Validate `RemoteEvent` arguments: type, range,
  ownership, cooldown" beats "validate input".
- Every number gets a unit and a source. 20,000 triangles, 16.67 ms, 7
  minutes.
- Code must be runnable. Mark placeholder asset ids as `<your_id>`. Say
  whether a snippet is server, client or Studio.
- Label invented scenarios as synthetic.
- Plain voice. No hype, no em dashes, no emoji, no "revolutionary".
- Never invent a tool, a benchmark, a student count or a revenue figure. If
  you cannot verify it, write that you could not verify it.
- Do not copy another game's code, art or UI, and do not describe how to.

## Service-side facts

An engine API claim needs a doc page fetched this session. A platform rule
(age guidelines, paid random items, asset licensing) needs the policy page.
A performance number needs the page that states it. The date goes in
`last_verified`.

## Before you commit

```bash
python3 scripts/validate_skills.py
python3 scripts/check_links.py --quick
./scripts/build_zip.sh
```

Then confirm the README table, the intro count, `SKILL_INDEX.md` and the
tree all agree. The validator fails the build when they do not, which is the
point.

## Review rubric

Score each out of 5. Under 35 out of 50, do not merge.

| Dimension | Question |
|---|---|
| Trigger | Would an agent load this for the right request, and skip it for the wrong one? |
| Specificity | Are the steps concrete enough to follow without interpretation? |
| Correctness | Is every API name and number verified and dated? |
| Code | Would the template run as written, in the stated context? |
| Failure coverage | Does it name how the thing breaks, including AI-specific failure? |
| Routing | Do the handoffs point at the right neighbours? |
| Honesty | Are the limits and unknowns stated plainly? |
| Length | Is it under 600 lines, with detail pushed to references/? |
| Voice | Plain, no hype, no emoji, no em dashes? |
| Maintenance | Can the next person update it without reading the whole repo? |

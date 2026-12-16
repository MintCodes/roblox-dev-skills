# Core prompts: planning, architecture, Luau, debugging

## P-01 Scope a first build

**Use when** the idea is bigger than a week.
**Prompt**

```
My idea: <one sentence>. I have <hours per week> and <skill level>.
Cut it to the smallest version that is still fun: one mechanic, one goal, one
screen, one save. List what you removed and why. Do not write code yet.
```

**Reject if** the answer keeps more than one mechanic or adds a shop.

## P-02 Choose the architecture

**Use when** starting a project or refactoring a pile of scripts.
**Prompt**

```
Design the module layout for <game> in Roblox. Constraints: Rojo, Luau,
server authority, no framework, one bootstrap, modules under 200 lines.
Give me the folder tree, the responsibility of each module, and the dependency
direction. Call out anywhere a circular require could appear.
```

**Reject if** it introduces a framework, a service locator, or `_G`.

## P-03 Compare two approaches

**Use when** the decision is expensive to reverse.
**Prompt**

```
Compare <approach A> and <approach B> for <feature> in Roblox.
For each: data model, save impact, server authority, UI binding, migration
pain, failure modes. Recommend one for <scale>. Do not write code.
```

**Reject if** the answer recommends both.

## P-04 Plan a feature before editing

**Use when** the change touches more than one file.
**Prompt**

```
Feature: <behaviour the player sees>.
Files you may change: <list>.
Constraints: <the one that matters>.
Give me: the plan in five bullets, the exact validation rules, and the test I
should run before you write anything.
```

**Reject if** the plan edits files outside the list.

## P-05 Implement one module

**Use when** the shape is agreed.
**Prompt**

```
Implement <module path> in typed Luau.
Public API: <signatures>.
Rules: <validation, defaults, what it must never do>.
Runs on: server.
Return the full file. No placeholder comments, no TODOs.
```

**Reject if** the file invents a service, a remote, or an asset id.

## P-06 Write a remote pair

**Use when** adding client-server communication.
**Prompt**

```
Add a remote for <action>.
Client sends: <fields and types>.
Server validates: player state, type, range, ownership, cooldown.
Server replies: <result shape>.
Name it after the action. Show the server handler first, then the client call.
```

**Reject if** the client decides any outcome.

## P-07 Review a script for Roblox pitfalls

**Use when** you inherited code or an agent wrote something large.
**Prompt**

```
Review <file> for Roblox-specific problems: client authority, unvalidated
remotes, missing pcall, per-frame work, connection leaks, instance leaks,
deprecated APIs, hardcoded numbers, respawn handling.
Quote the line for each finding. Rank by severity. Do not rewrite yet.
```

**Reject if** the review has no quoted lines.

## P-08 Explain code you did not write

**Use when** you need to own a file.
**Prompt**

```
Explain <file> line by line for someone who knows Lua but not this codebase.
Mark anything you infer rather than read. End with the three riskiest lines
and why.
```

**Reject if** it claims behaviour it cannot see in the file.

## P-09 Diagnose from the error

**Use when** something fails and you have the message.
**Prompt**

```
This errors: "<exact error>".
File: <path>, line <n>.
Relevant code: <paste>.
Tell me the cause before changing anything. If the cause is uncertain, list the
two most likely and the check that separates them.
```

**Reject if** it edits without naming a cause.

## P-10 Find the leak

**Use when** memory or frame time climbs over a session.
**Prompt**

```
Frame time climbs from <x> to <y> over <minutes>. Here is the module that runs
on Heartbeat and the one that creates effects: <paste>.
List every connection, instance and table that is created but never released,
with the line. Then propose the smallest fix.
```

**Reject if** the fix is "cap the frame rate".

## P-11 Review the diff before merge

**Use when** an agent says it is done.
**Prompt**

```
Review this diff as a Roblox reviewer, not a code stylist. Check server
authority, remote validation, pcall coverage, respawn handling, per-frame work,
cleanup, mobile cost. Findings by severity, quoted lines, no rewrite.
```

**Reject if** it comments on formatting only.

## P-12 Turn a bug into a test

**Use when** a bug came back twice.
**Prompt**

```
Bug: <what happens>. Expected: <what should happen>.
Write the smallest TestEZ spec that fails for the rule, not the symptom.
Show the spec, then fix the code, then confirm the spec passes.
```

**Reject if** the test asserts on implementation details instead of behaviour.

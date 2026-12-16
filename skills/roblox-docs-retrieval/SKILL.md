---
name: roblox-docs-retrieval
description: "Use before writing any Roblox API code, when an API might have changed, or when you need to prove a limit or a deprecation. Fetches live Roblox docs through the search endpoint and Markdown pages instead of guessing from training data."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox docs retrieval

## When to use

- Before writing Luau that touches an engine API you have not used in this session.
- When the user says "is this still how you do it", "the API changed", "why does this error".
- When you need a hard number: triangle limits, audio duration, particle lifetime, asset sizes.
- When a tutorial or a model suggests a class you suspect is deprecated.
- Whenever a skill in this repo states a fact that matters to shipping. Verify it here first.

## Why this exists

Roblox ships weekly. Training data lags. Two failure modes cost real time:

1. Confident code against an API that was renamed or deprecated (for example `Attachment.Rotation` vs `Orientation`, or `AudioPlayer.AssetId` vs `Asset`).
2. Guessed documentation URLs. Roblox publishes 2,341 doc pages with no public URL pattern, so a plausible path usually 404s and wastes a request.

Roblox now ships a machine-readable layer for exactly this. Use it.

## The retrieval ladder

Work down this list and stop at the first rung that answers the question.

### 1. Semantic search (fastest, start here)

```
GET https://create.roblox.com/docs/api/search?q=<plain%20language%20question>
```

Returns JSON. Each result carries `title`, `summary`, and a `url` that already points at the Markdown version. Fetch that URL exactly as given.

```bash
curl -s 'https://create.roblox.com/docs/api/search?q=how%20do%20i%20make%20a%20particle%20fade%20out' | jq '.results[:3]'
```

Rules:
- Ask a whole question, not keywords. The endpoint matches on meaning.
- Percent-encode. A raw space is illegal in a URL, and `&`, `#`, `+` truncate the query.
- An `error` field means your request was malformed, not that nothing matched. An empty `results` array is a real no-match.
- A 404 means the path is wrong, not that the topic is undocumented. Search, do not retry variations of a path that just failed.

### 2. Fetch the page as Markdown

Every documentation page is served twice. Add `.md` to the URL and the navigation, scripts and page furniture disappear:

```bash
curl -sL https://create.roblox.com/docs/en-us/effects/particle-emitters.md
```

The Markdown carries front matter with `last_updated`, which is your citation date.

### 3. Check current guidance before you trust your memory

```
GET https://create.roblox.com/docs/best-practices.json
```

A JSON feature list with `id`, `name`, `status` (`stable`, `beta`, `deprecated`), `area`, `releasedAt`, `summary`, and a `guidance` field. Fetch it when the task touches a platform system (players, data, audio, ads, input, avatar). It is updated as features ship, so it is the closest thing to "what Roblox wants you to use this month".

- `beta`: the user may need to enable it, and it may not work in a published experience. Say so instead of shipping it silently.
- `deprecated`: never write new code against it.

### 4. Confirm an API exists, and its exact signature

- Engine API index (Luau, inside an experience): `https://create.roblox.com/docs/reference/engine/llms.txt`
- Open Cloud API index (HTTP, from outside Roblox): `https://create.roblox.com/docs/cloud/llms.txt`
- These are separate systems. Engine classes come from `game:GetService()`. Open Cloud endpoints take an `x-api-key` and live under `apis.roblox.com`. Mixing the two produces code that cannot run.

### 5. Check the deprecation inventory before recommending an API

```
GET https://create.roblox.com/docs/reference/engine/deprecated.md
```

A table of 595 deprecated members with the replacement for each. Read it whenever you are about to write a property or method you learned before this year. If the member is listed, use the replacement named in the table, or say there is none.

### 6. Never do this

- Do not fetch `/docs/llms-full.txt`. It inlines every page and runs to tens of megabytes. It will blow up your context and answer nothing.
- Do not extrapolate a doc path from another path. There is no pattern to learn.
- Do not cite a doc page you did not fetch in this session.

## Helper script

`scripts/roblox_docs.py` wraps the whole ladder in one file with no dependencies:

```bash
python3 scripts/roblox_docs.py search "how do i save player data between sessions"
python3 scripts/roblox_docs.py get effects/particle-emitters --grep "Lifetime"
python3 scripts/roblox_docs.py best-practices --grep "audio"
python3 scripts/roblox_docs.py deprecated --grep "Attachment"
```

It prints the source URL and `last_updated` so the answer can be cited. Copy it into any project or call it from an agent's tool loop.

## Workflow

1. Restate the technical question as one sentence in plain language.
2. `search` it. Open the top result as Markdown.
3. If the page mentions a limit, a class or a "see also", follow that link. Limits usually live on the concept page, not the class page.
4. If the answer is a status question ("is this still current"), check `best-practices.json` and `deprecated.md`.
5. Write the code, then re-read the exact property names against the page. Typos here are the most common cause of "attempt to index nil".
6. Cite the page and its `last_updated` date in your summary to the user.

## Decision table

| Question | Go to |
|---|---|
| How do I do X? | `/docs/api/search?q=...` |
| What are the exact limits? | Search "specifications" or the concept page, not the class page |
| Is this API current? | `best-practices.json`, then `deprecated.md` |
| What are the class members? | `/docs/reference/engine/classes/<Class>.md` |
| How do I call this from a server? | `/docs/cloud/llms.txt`, not the engine index |
| Why did my fetch 404? | Wrong path. Search instead of guessing |
| What changed recently? | `best-practices.json` `updatedAt` plus the page `last_updated` |

## Failure modes

- **Guessing a URL from a pattern.** 404, wasted request, wasted context. Search.
- **Trusting a summary of a page you did not read.** Search snippets omit conditions such as "server only" or "Studio only".
- **Using a beta feature in published code without telling the user.** Check `status` and say it out loud.
- **Citing an old tutorial instead of the docs.** Tutorials age badly; the docs page has a date.
- **Reading the HTML page.** It is ten times the size and includes navigation. Always append `.md`.
- **Mixing engine and cloud APIs.** `DataStoreService` is Luau. `apis.roblox.com/cloud/v2/...` is HTTP with a key. They are not interchangeable.

## Verification checklist

- [ ] The doc page was fetched in this session and its URL is quoted
- [ ] The page `last_updated` date is known
- [ ] Every class, property and method name was copied from the page, not typed from memory
- [ ] Anything marked beta or deprecated is called out to the user
- [ ] Limits are quoted with units (studs, triangles, seconds, MB)
- [ ] No documentation URL in the answer was constructed by pattern

## Handoffs

- Turning a doc answer into a whole feature: `luau-scripting`.
- Limits that affect art: `blender-to-roblox-assets`, `roblox-vfx-and-particles`.
- Limits that affect saving: `datastore-profileservice`.
- Limits that affect launch: `publishing-launch-checklist`.

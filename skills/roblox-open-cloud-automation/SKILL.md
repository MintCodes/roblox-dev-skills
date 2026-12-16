---
name: roblox-open-cloud-automation
description: "Use when automating Roblox outside Studio: API keys and scopes, publishing a place from CI, reading or writing DataStores over HTTP, MessagingService for cross-server commands, asset uploads, rate limits, key rotation, and keeping the key off the client."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox Open Cloud automation

## When to use

- You want CI to publish a place, not a human clicking Publish.
- A dashboard or Discord bot needs live game stats.
- You need to backfill or migrate DataStore data from outside Roblox.
- You want to broadcast an event to every server.
- You are uploading meshes or images in a loop.

## The key rules

1. **Open Cloud is HTTP, not Luau.** It is called from a server, CI runner or
   local script, with an `x-api-key` header. It is a different system from
   `game:GetService()`.
2. **The key never ships to a client.** Not in `ReplicatedStorage`, not in a
   `LocalScript`, not in a place file.
3. **Scope it to one game and one job.** A key that publishes places should
   not also read DataStores.
4. **Set an expiry and rotate.** Long-lived keys without rotation break
   silently when they expire, or leak forever.
5. **Expect rate limits and handle 429** with backoff. A retry storm is worse
   than a failed job.
6. **Test against a test universe**, never live player data.

## Creating a key

Creator Dashboard, **Open Cloud**, **API Keys**, **Create API Key**:

1. Name it for its job, for example `PLACE_PUBLISHING_KEY`.
2. Add the API systems it needs, one at a time.
3. Restrict to the specific experience where the option exists.
4. Set an expiry date and put the rotation on a calendar.
5. Optionally restrict by IP address.

Store it as an environment variable in CI, never in the repo.

## Publishing a place from CI

Verified flow: upload the place file as an asset, then poll the operation.

```bash
# build first
rojo build default.project.json -o build.rbxlx

# upload: POST the file as multipart to the assets endpoint
curl -sS -X POST \
  "https://apis.roblox.com/assets/v1/assets?assetType=Place&displayName=ci-build&creationContext.universeId=$UNIVERSE_ID" \
  -H "x-api-key: $ROBLOX_API_KEY" \
  -F "file=@build.rbxlx" \
  -o upload.json

# the response contains an operation; poll it until done
curl -sS "https://apis.roblox.com/assets/v1/operations/$OPERATION_ID" \
  -H "x-api-key: $ROBLOX_API_KEY"
```

Rules for this job:
- The exact query parameters and body shape are on the place publishing guide
  page. Re-read it when the call fails; do not guess field names.
- A publish is a real release. Gate it behind a manual approval in CI, or a
  tag, never on every push to main.
- Keep the previous build artifact. Rolling back means publishing the old file.

## DataStores over HTTP

The v2 API lives under `https://apis.roblox.com/cloud/v2/`. Use it for:

- Reading a player's profile for support ("did they really lose their coins").
- Backfilling a new field across existing keys.
- Exporting data before a risky migration.

Rules:
- Back up first: export to a file, then run the migration, then verify counts.
- A write from outside bypasses your in-game validation. Re-implement the same
  rules or you will corrupt data that the game then trusts.
- Respect per-key write budgets. Batch and sleep; do not loop at full speed.

## MessagingService and MemoryStore

- `MessagingService` publishes a message to all servers in the universe.
  Use it for "restart round", "new event live", "shutdown in 60 seconds".
  It is at-most-once per server and can arrive out of order, so make handlers
  idempotent.
- `MemoryStoreService` holds short-lived shared state: queues, sorted maps.
  Use it for matchmaking and cross-server coordination, not for anything that
  must survive a shutdown.

From Luau, both are engine services. From outside, they are Open Cloud
endpoints. Same concepts, different transport.

## Asset uploads

- Meshes, images and audio can be uploaded over Open Cloud, which turns a
  fifty-file import into a loop.
- Uploads go through moderation, so an asset id can exist and still fail to
  render until approved.
- Record every returned asset id in `vault/04 Art/Asset Tracker.md` with its
  source and licence. An untracked id is an untraceable asset.

## Security

| Risk | Control |
|---|---|
| Key leaked in a repo | Environment variables, secret scanning, rotate immediately |
| Key over-scoped | One key per job, restricted to one universe |
| Key never rotated | Expiry date plus a calendar reminder |
| Key used from a client | Never. There is no safe client use |
| Live data touched by a test | Separate universe and store name for tests |
| Automation publishes broken build | Manual approval gate, artifact retained |

## Decision table

| Task | Tool |
|---|---|
| Publish on version tag | CI plus Open Cloud place publishing |
| Nightly backup of player data | Open Cloud DataStore read, written to storage |
| Live event across servers | `MessagingService` from Luau |
| Matchmaking queue | `MemoryStoreService` |
| Bulk mesh upload | Open Cloud assets API |
| One-off data fix | A reviewed script, run once, with a backup first |
| Anything a player triggers | Server Luau, not Open Cloud |

## Failure modes

- Key in a `LocalScript`, found in five minutes by anyone.
- Publishing on every commit, so a broken build is live before CI finishes.
- Polling an operation and treating "pending" as failure.
- No 429 backoff, so a migration trips throttling halfway.
- Writing data that skips schema versioning, so the game reads a shape it does
  not understand.
- Testing against the live universe because it was the one already open.

## Checklist

- [ ] Key created for one job, one universe, with an expiry
- [ ] Key stored in CI secrets, never in the repo
- [ ] Publish gated by manual approval
- [ ] Previous artifact retained for rollback
- [ ] 429 and 5xx handled with backoff
- [ ] Test universe used for every dry run
- [ ] Data export taken before any write
- [ ] Asset ids recorded with licence and source

## Handoffs

- Key handling and Git auth habits: `github-auth`.
- Data shape and migration rules: `datastore-profileservice`.
- CI build steps: `roblox-testing-and-ci` when present, otherwise chapter 11.
- Verifying endpoints: `roblox-docs-retrieval`.

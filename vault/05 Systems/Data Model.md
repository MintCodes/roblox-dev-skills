# Data Model

## What is saved

| Key | Type | Default | Written when | Read when |
|---|---|---|---|---|
| coins | number | 0 | on earn and on leave | on join |
| bestTime | number | 0 | on new best | on join |
| inventory | table | {} | on change | on join |

## Rules

- The server owns every value. The client only displays.
- One save session per player, locked. See `datastore-profileservice`.
- Save on a timer and on leave, not on every coin.
- Schema version stored with the data, so migrations are possible.
- Nothing the client sends is trusted as a value. It is a request.

## Test plan

- [ ] Earn, leave, rejoin: value persists
- [ ] Two servers at once: no dupe, no wipe
- [ ] Studio with API access off: game still runs, warns clearly
- [ ] Failed save: player is told, data not silently dropped

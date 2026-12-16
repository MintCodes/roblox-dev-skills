# Module 08 — Monetization & Pricing (Without Ruining Your Game)

**Zero to Hero: Roblox Game Development** ← Previous: [Module 07 — Thumbnails & Icons](07-thumbnails-and-icons.md) · [Next: Module 09 — Publishing →](09-publishing.md)

> Players will happily pay for things that make a fun game more fun.
> They will not forgive a game that holds fun hostage. This module
> teaches you to price the first kind and avoid the second.

**You will learn:**

- The difference between gamepasses and developer products, and when to use each
- What players actually pay for: convenience, cosmetics, and (carefully) power
- How to pick starting Robux prices and test them like an experiment, not a guess
- Honest price psychology: anchoring, bundles, and first-purchase design that doesn't trick anyone
- Sales, discounts, regional pricing, and paid random items
- Why pay-to-win quietly kills the retention your income depends on

**You need:** a game people can already enjoy for free. If the free game isn't fun yet, go back and fix that first — pricing cannot save a game nobody
wants to play, and this module will keep reminding you why.

**Honesty note:** nobody can promise you income. Every price, product, and result in this module is a **synthetic example** (made up for teaching)
unless it describes a Roblox rule — and even rules change, so check the Creator Docs before you launch. Prices below are *starting points to test*,
not guarantees, not "what top games charge," and not a promise that anyone will buy. Your real prices come from your own tests with your own players.

Companion reading: the [monetization-gamepasses skill](../skills/monetization-gamepasses/SKILL.md) covers the code side — ownership checks, receipt
handling, granting purchases exactly once. This module covers the *decisions*: what to sell, for how much, and how to stay fair. Read both.

---

## Part 1 — The two tools: gamepasses vs developer products

Roblox gives you two main ways to sell things inside an experience. Choosing the wrong one causes bugs and angry players, so learn the difference
cold.

| | **Gamepass** | **Developer product** |
|---|---|---|
| What it is | A permanent unlock the player owns forever | A consumable: bought, used, gone — can be bought again |
| Mental model | "Do you own it?" — a yes/no check | "A receipt arrived" — grant the thing, every time |
| Good for | VIP, 2x rewards, extra slots, permanent tools, game modes | Coins, gems, revives, skips, boosts with a timer, crate keys |
| Bought | Once per player | Many times per player |
| If it breaks | Player owns it but can't use it → check your ownership code | Player paid but got nothing → check your receipt code |
| Example (synthetic) | "VIP" pass: golden name tag + VIP area, forever | "100 Coins" product: +100 coins, every purchase |

Rules of thumb:

- **Permanent benefit → gamepass.** If a player would say "I bought this, I should have it forever," it's a pass.
- **Repeatable benefit → developer product.** Currency, consumables, one-time skips and revives.
- **Never sell a consumable as a gamepass** (players can only buy it once — they'll feel cheated) and **never sell a permanent unlock as a developer
  product** (you'd have to track ownership yourself, forever, perfectly — the pass system already does this).
- A player can own a pass and still buy products. VIP (pass) + coin packs (products) is a normal, healthy combination.

The code for both — `UserOwnsGamePassAsync`, one `ProcessReceipt` handler, granting exactly once even if servers crash — is in the [monetization
skill](../skills/monetization-gamepasses/SKILL.md). Pricing decisions in this module assume that code is correct. A perfect price on a broken grant
system earns you refunds and one-star reviews, not Robux.

**Exercise 1.1 — Sort your shop.** List everything you might sell. Mark each **P** (permanent → pass) or **C** (consumable → product). If something is
hard to mark, it's probably two products wearing a trench coat — split it. (Synthetic example: "VIP + 500 coins" = VIP pass + a one-time coin grant
handled carefully, or just sell them separately.)

**Checkpoint:** every item on your list is clearly P or C, and you can explain why in one sentence each.

---

## Part 2 — What players actually pay for

Players don't buy "monetization." They buy feelings and shortcuts inside a game they already like. Almost everything that sells fits three buckets:

### 1. Convenience — "save me time or effort"

Extra inventory slots, faster travel, auto-collect, skip a level they're stuck on, a second save slot. Convenience sells because the player already
values the game; they're buying *more of it, with less friction*.

Fairness line: convenience must be a shortcut through a game that is already reasonable without it. If the free version is deliberately miserable —
walking is painfully slow so you'll buy the speed pass — players smell it instantly and leave. Make the free game good; sell "even better."

### 2. Cosmetics — "let me look like me"

Skins, trails, pets that don't affect stats, name colours, emotes, base decorations. Cosmetics are the fairest thing you can sell: the buyer feels
special, nobody else's game gets worse.

Fairness line: almost none — which is why cosmetics are a great first product. Just make sure free players still get *some* ways to express
themselves, or your game looks like a shop with a lobby.

### 3. Power — "make me stronger" (handle with care)

2x damage, better weapons, stat boosts, exclusive strong pets. Power sells fast and damages slowly: every power purchase makes free players weaker *by
comparison*, and in competitive games that comparison is the whole game.

Fairness lines for power:

- **Earnable beats exclusive.** If paying players can get it now and free players can earn it through play, it's a shortcut. If only money can ever
  get it, it's a wall.
- **Cap the gap.** A small boost is a nudge; double damage is a different game for everyone who didn't pay.
- **Never sell wins directly** in skill-based competition (aim assist, invincibility in PvP). You are selling your other players' losses, and they
  will stop showing up to lose.
- **Co-op and single-player are more forgiving** than PvP: a stronger teammate helps everyone; a stronger opponent hurts everyone.

### What players do *not* pay for (for long)

- Fixing problems you created on purpose (artificially slow, artificially hard, artificially ugly free version).
- Things they can't understand: if the shop button needs a paragraph to explain, simplify the product.
- Promises: "buy now, feature coming soon." Sell what exists.
- Pressure: fake countdowns, fake "only 3 left!", prices that were never real. Apart from being dishonest, this is exactly the kind of dark pattern
  that gets experiences in trouble — and your audience includes kids, which raises the bar, not lowers it.

**Exercise 2.1 — Bucket check.** Take your Exercise 1.1 list. Mark each item **Convenience / Cosmetic / Power**. If everything is Power, redesign:
turn at least half into convenience or cosmetics. If an item's honest description is "removes an annoyance I added," delete the annoyance instead and
sell something better.

---

## Part 3 — How to price: starting tiers to test

There is no magic price list. There *is* a sensible way to start: price by the size of the benefit and how permanent it is, keep the first purchase
cheap and easy, and then test. The tiers below are **synthetic starting points for a small new game** — a place to begin experiments, not market
research and not a guarantee anyone buys at these numbers. Your genre, audience, and game quality move the right answer a lot.

| Tier | Synthetic starting range | What usually lives here | Why |
|---|---|---|---|
| **First-purchase / impulse** | ~25–99 Robux | Small coin pack, one revive bundle, a fun cosmetic, "starter pack" | Low enough that a player with a little Robux can say yes without thinking hard |
| **Small permanent** | ~99–249 Robux | Extra slots, a useful tool, a cosmetic set, skip-one-stage-forever style perks | Permanent value, still an easy decision |
| **Core pass** | ~249–499 Robux | VIP, 2x currency/XP, auto-collect, private areas | The "I play this game a lot" purchase; must feel worth it every session |
| **Premium pass** | ~499–999 Robux | Big bundles, all-areas access, strongest convenience | For your most committed players; few will buy, and that's fine |
| **Whale / supporter** | 999+ Robux | Supporter titles, golden cosmetics, "buy us a coffee" style thanks | Exists so superfans *can* support you; never required, never power-gated |
| **Consumable packs** | Small / medium / large steps | Coins, gems, keys, boosts | Three sizes, each clearly better value per Robux than the last (see bundles) |

How to use this table without fooling yourself:

1. **Start at the low end** of a tier for a new game with no audience yet. You are buying information: does anyone buy at all? You can raise prices
  later for new buyers; you cannot un-disappoint early players who felt ripped off.
2. **Price the benefit, not your effort.** "This took me a week to build" doesn't make a hat worth 800 Robux. "Players use this every session" might.
3. **Permanent > temporary.** A forever unlock justifies more than a 15-minute boost. If your boost costs nearly as much as your pass, one of them is
  mispriced.
4. **Check the Robux a player actually has.** Many players, especially younger ones, have small balances from gift cards or Premium stipends. A shop
  where *everything* costs 400+ Robux is a shop most visitors can only look at. Always have something genuinely good at the first-purchase tier.
5. **Remember your cut.** You don't receive the full price of a sale; Roblox takes a share, and the exact split and rules are in the Creator Docs
  (they can change — check there, not here). Price with the real payout in mind, not the sticker.

**Synthetic example — a made-up obby, *Lava Tower Escape*:**

| Product | Type | Synthetic price | Reasoning |
|---|---|---|---|
| Skip Stage (one use) | Product | 25 Robux | Stuck-player rescue; cheap, repeatable |
| Rainbow Trail | Pass (cosmetic) | 99 Robux | First-purchase friendly, zero fairness risk |
| 2x Coins | Pass (convenience/power-lite) | 299 Robux | Used every run; coins also earnable free |
| VIP (tag + lounge + trail) | Pass (cosmetic/convenience) | 399 Robux | Status + comfort, no gameplay advantage |
| 1,000 Coins | Product | 149 Robux | Mid pack; small and large packs either side |

Notice: nothing here is required to finish the game, the cheapest item solves a real moment of frustration, and the most expensive item is mostly
status. That's the shape you're aiming for.

**Checkpoint:** your shop has at least one first-purchase item, no item is required to enjoy the game, and every price has a one-sentence reason that
isn't "because I want Robux."

---

## Part 4 — Price psychology, honestly

Psychology in pricing means understanding how people *perceive* prices. Used honestly, it helps players find the right product. Used dishonestly, it's
manipulation — and with a young audience, manipulation is off the table. Here is the honest version of each classic technique.

### Anchoring — show the range, fairly

Players judge a price against nearby prices. If your shop shows a 999-Robux supporter pass next to a 299-Robux VIP, VIP feels reasonable. That's
anchoring, and it's fine **if every price is real**: the 999 pass must be a genuine product someone might buy, not a fake decoy invented to make other
prices look small.

Honest anchor: a real premium tier for superfans. Dishonest anchor: a useless 5,000-Robux item nobody should buy, placed there only to warp judgement.
Don't.

### Bundles — more value, clearly shown

A bundle combines items for less than buying them separately: "VIP + Trail + 500 coins" for less than the three prices added up. Bundles work because
the player gets more of what they already wanted in one decision.

Rules: show what's inside, show the separate prices honestly (they must be real prices you actually charge), and make the saving real. A bundle whose
"discount" is invented is a fake sale (see Part 6).

### 99-style pricing — a nudge, not a trick

Prices like 99, 149, 299 *feel* smaller than 100, 150, 300 because our brains read the first digit hardest. This is normal everywhere and harmless at
this scale — the player still sees the exact price before confirming. Use it if you like the look; don't expect it to save a product nobody wants. And
never use pricing display tricks that hide the real total — the confirm screen must match the shop button.

### The decoy — where we draw the line

A classic trick: add a deliberately bad option so the option you want people to pick looks great by comparison ("Small: 100 coins for 99 Robux;
Medium: 110 coins for 199; Large: 500 coins for 249"). The medium exists only to push people to large.

Our rule: **every option in your shop should be a fair choice for somebody.** Three pack sizes where bigger = better value per Robux is honest and
normal. A trap option designed to be a bad deal is not — especially when the person falling for it might be nine. Design packs you'd be happy for your
own little cousin to buy.

### First purchase: low friction wins

The hardest sale is the first one. Before it, the player is deciding "am I the kind of person who spends Robux here?" After it, they're deciding "is
this next thing worth it?" — a much easier question. So design the first purchase to be:

- **Cheap** (first-purchase tier, Part 3)
- **Instantly satisfying** — they see/feel it immediately: the trail appears, the coins land, the skip works.
- **Useful or delightful, not essential** — a treat, not a toll.
- **Offered at the right moment** — after a win, when stuck, when admiring a cosmetic — not as a pop-up wall before they've played for 30 seconds. Let
  them fall in love first; then show the shop.

A "starter pack" (synthetic example: a cosmetic + small currency + a convenience perk, priced at the first-purchase tier, offered once per player) is
the classic honest version of this. One offer, clear contents, no fake countdown, gone quietly if ignored.

### Naming and shop presentation

- Name products by benefit: "2x Coins," "Skip Stage," "Rainbow Trail" — not "Mega Ultra Pack!!!" with no information.
- One line under each product: exactly what you get, permanent or one-time, in plain words.
- Show prices on the buttons. No "click to see price" games.
- Keep the shop reachable but not pushy: a clear shop button beats pop-ups that interrupt gameplay. Interrupted players don't buy; they leave.

**Exercise 4.1 — Honest shop audit.** Read your shop like a parent. For each product ask: Is the price real? Is the contents list complete? Would I be
fine if a kid bought the "wrong" option? Is anything pressuring rather than informing? Fix every "no."

---

## Part 5 — The classic products, priced and fenced

### VIP

What it usually is: name tag/colour, VIP area, a cosmetic or two, maybe a small convenience. Price it as a core pass (Part 3). VIP works because it's
identity and comfort, not power. Keep it that way: the moment VIP means "wins fights," you've sold your free players' fun. Also make the VIP area a
*nice place*, not the only place with content — locking real gameplay behind VIP shrinks your game for everyone else.

### 2x (currency / XP / rewards)

The workhorse pass of simulator and tycoon games. It must pass one test: **the free earning rate is already fair.** If free players earn at a pace
that feels rewarding, 2x feels like a boost. If free earning is a slog designed to sell 2x, players feel extorted and your retention pays for it.
Price as a core pass; never stack so many multipliers (2x, then 4x, then 8x…) that free progress becomes meaningless by comparison.

### Skip

Skip-a-stage / skip-a-wait products rescue a stuck, frustrated player at the exact moment they'd otherwise quit. Priced small and consumable, a skip
can *save* retention. Fences: the stage must be beatable for free (skipping is a choice, not a toll), and don't design one deliberately impossible
stage as a skip-selling machine. Players compare notes; they will find it and name it.

### Cosmetics

Your safest income. Price by rarity of *look*, not power (there is none): common colours cheap, animated/rare looks premium. Limited cosmetics are
fine if the limit is real (a seasonal item that genuinely leaves) — fake scarcity ("only today!" every day) is a lie that trains players to distrust
every future sale.

### Currency packs

Three sizes, better value per Robux as size grows, amounts that map to real things players want ("enough for the mid-tier pet") rather than random
numbers. Watch your economy: if coins can be bought, everything priced in coins is indirectly priced in Robux — check that no free-earned item becomes
absurd, and that bought currency can't buy competitive power you promised to keep earnable.

**Checkpoint:** each classic product in your shop has a fence written down — the line it will not cross — before it goes on sale.

---

## Part 6 — Experiments, sales, and discounts

### Pricing experiments (change one thing, watch what happens)

Pricing is a hypothesis. Test it like Module 07's thumbnails:

1. **Change one price at a time.** If you reprice everything and sales move, you learned nothing.
2. **Give it time and traffic.** A price seen by 30 players proves nothing either way. Small numbers swing by luck — treat results as hints until
  volume grows.
3. **Watch more than sales:** joins, session length, return rate, and *who* stopped playing. A price rise that doubles revenue per buyer but halves
  your player count is usually a loss — fewer players means fewer future buyers and a deader game.
4. **Grandfather fairly.** If you raise a pass price, existing owners keep what they bought — obviously — and you never take away a purchased benefit
  to sell it back. If you must change what a pass does, make it *more* generous, not less.
5. **Write it down:** date, old price, new price, result, verdict. Your vault's monetization tracker is built for exactly this.

What to test first, in order: (1) Does the first-purchase item sell at all? (2) Is the core pass priced where committed players say yes? (3) Pack
sizes — do players pick small, medium, or large? Each answer tells you which knob to turn next.

### Sales and discounts

A real sale: a real product, at a genuinely lower price, for a stated period, then back to the normal price. Sales work for updates, seasonal events,
and thanking your community.

- **Never fake the "before" price.** Raising a price on Monday to "discount" it on Friday is fraud with extra steps, and players screenshot
  everything.
- **Don't run permanent sales.** If it's always 50% off, the sale price is the price and your shop is lying the rest of the time.
- **Announce honestly:** what, how much, until when. Then end it when you said you would.
- **Respect recent buyers.** Someone who bought yesterday at full price and sees 70% off today feels punished for supporting you early. Short,
  moderate sales sting less than huge surprise ones.

### Regional pricing

Robux prices are set by you, but what Robux *costs* players — and what players can afford — varies around the world. Roblox has offered regional
pricing features for some products at various times, letting prices adjust by region; availability and rules change, so check the Creator Docs for
what currently exists and whether it fits your game. The beginner-safe version of this idea: keep a genuinely cheap first-purchase item so players
with small balances everywhere can join in, and don't price your whole shop for the richest region on Earth.

---

## Part 7 — Paid random items: odds, disclosure, restraint

Crates, gacha, mystery eggs, spin wheels — if a player pays Robux (or currency bought with Robux) for a *random* result, you have extra duties. This
is the most regulated corner of Roblox monetization, and the rules differ by region.

Non-negotiables:

- **Disclose the odds.** Players must be able to see the real probability of each possible result before paying — clearly, in the game, not buried.
  "Rare!" is not an odds disclosure; "2%" is. (Use your real numbers, obviously — any percentages in examples here would be synthetic.)
- **Check policy restrictions.** Some regions restrict or ban paid random items for some or all players. Roblox provides policy tools (see
  PolicyService in the [monetization skill](../skills/monetization-gamepasses/SKILL.md)) to detect restrictions — use them, and design a fair fallback
  (for example, direct purchase or earn-only) for restricted players instead of just blocking them from fun.
- **Never hide the pity/duplicate rules.** If duplicates convert to currency, say so. If there's a guaranteed rare after N tries, say so. Surprises in
  gambling-like systems are not delightful.
- **Ask whether you need randomness at all.** Selling the exact cosmetic the player wants is simpler, fairer, and often sells fine. Randomness should
  add excitement, not manufacture disappointment you then sell relief from.
- **No paid random power walls.** A crate that is the only source of competitive strength combines every fairness problem in this module at once.
  Don't.

When in doubt, check the current Creator Docs and Community Standards for paid random items before building the system — this area changes, and "a
course told me" is not a defence.

---

## Part 8 — Pay-to-win kills the thing that pays you

Here is the business logic underneath all the fairness talk, so it never sounds like just being nice:

```text
Free players are not freeloaders. They are:
  → the opponents, teammates, and audience that make the game alive
  → the friends who invite more friends
  → tomorrow's buyers, once they love the game
Pay-to-win trades all three for a few fast sales.
Then the game empties, and there is nobody left to sell to.
```

Retention — players coming back tomorrow and next week — is the engine under every Robux you will ever earn. A player who stays a month might buy
three small things and bring two friends. A player who feels cheated on day one buys nothing, ever, and tells people why. So the pricing question is
never just "will this sell?" It is "will this sell *without making the free game worse?*"

Quick fairness test for any product — answer honestly:

1. Can a free player still reach everything that matters, in reasonable time, through play?
2. In competition, does skill still beat spending?
3. Would I still enjoy this game if I never spent a single Robux?
4. If every player bought this, would the game get better or break?

Four yeses: ship it. Any no: redesign before you price it.

---

## Part 9 — Refunds, chargebacks, and support

Sometimes a purchase goes wrong: a kid buys without permission, a grant fails, a player regrets a misclick. Handle it like a professional, because how
you treat one unhappy player is visible to everyone watching.

- **Grant failures are your bug, not their problem.** Correct receipt handling (monetization skill) prevents most of them: grant exactly once,
  durably, then acknowledge. Log purchases so you can investigate "I paid but got nothing" with facts.
- **Know the platform process.** Roblox has its own refund and chargeback systems; purchases reversed through payment providers can claw back Robux
  and, if abused or mishandled, cause account consequences. Read the current Creator Docs on refunds and chargebacks so you know what happens and what
  you control.
- **Don't punish players for chargebacks you can't verify**, and don't design systems that delete a player's whole progress over one reversed
  purchase. Removing the specific unpaid benefit is proportionate; nuking their save is revenge.
- **Make support reachable:** a clear place (game description, group, Discord) where players can report purchase problems, and actually answer.
  "Contact us" with no answer is worse than no promise at all.
- **Never sell outside Roblox systems** — no off-platform payments, no "DM me to buy Robux/items cheaper." That's against the rules and a classic scam
  shape. Platform monetization only.

### A brief word on DevEx

DevEx (Developer Exchange) is Roblox's programme for exchanging earned Robux for real money, for eligible creators who meet its requirements (age,
account standing, minimum balances, and other conditions that change over time). Two beginner truths: (1) most new games earn little or nothing for a
long while, and that is normal — build for players first; (2) because DevEx has real-world tax and identity requirements, read the official DevEx
pages in the Creator Docs when you get near eligibility, and involve a parent/guardian if you're under 18. This module deliberately doesn't quote
rates or thresholds — they change, and the official docs are the only safe source.

---

## Part 10 — Pricing worksheet (do this now)

Copy this table into your notes or vault and fill one row per product. If a cell is hard to fill, the product isn't ready.

```text
Product name (benefit-first):
Type:            Pass (permanent) / Product (consumable)
Bucket:          Convenience / Cosmetic / Power
Exact contents:  (everything the buyer gets, plain words)
Free alternative:(how free players get this or equivalent, if any)
Fairness fence:  (the line this product will not cross)
Starting price:  ___ Robux  (tier: first / small / core / premium)
Why this price:  (one sentence, about the benefit — not your effort)
Test plan:       (what I'll change, when, what result keeps it)
```

**Worked synthetic example** (the made-up *Lava Tower Escape* from Part 3):

```text
Product name:    2x Coins
Type:            Pass (permanent)
Bucket:          Convenience (mild power — coins buy cosmetics only)
Exact contents:  Double coins from every run, forever. Stacks with
                 nothing else; no other multipliers exist.
Free alternative:Normal coin earning, tuned to feel rewarding;
                 everything coins buy is cosmetic.
Fairness fence:  Coins never buy skips, speed, or wins.
Starting price:  299 Robux (core pass tier)
Why this price:  Used every session by committed players; cheap
                 enough to be a second purchase after the trail.
Test plan:       After 2 weeks, if almost nobody buys but trail
                 sells well, test 199 for 2 weeks; keep whichever
                 earns more WITHOUT hurting return rate.
```

**Exercise 10.1 — Full worksheet.** Complete one block per product in your shop. Then run the Part 8 fairness test on the whole shop at once. Then do
the Part 4 parent audit. Only then build the shop UI and wire up the code from the monetization skill.

**Exercise 10.2 — The free-player playthrough.** Play your own game for 20 minutes spending nothing, as if you'd never seen it. Write down every
moment you felt pushed, blocked, or bored-by-design. Each note is either a game-design fix or a product that needs a fence. Fix the game first;
reprice second.

---

## Common beginner mistakes (and the one-line fix)

| Mistake | Fix |
|---|---|
| Everything priced 400+ Robux | Add a genuine first-purchase item (Part 3) |
| Consumable sold as a gamepass | Permanent → pass, repeatable → product (Part 1) |
| Free game deliberately miserable | Make free fun; sell "even better" (Part 2) |
| Fake anchor / trap decoy option | Every option a fair choice for somebody (Part 4) |
| Permanent "50% OFF!!!" | Real sales, real before-price, real end date (Part 6) |
| Paid crate with hidden odds | Disclose real odds; check regional policy (Part 7) |
| Selling PvP wins | Sell cosmetics/convenience; skill beats spending (Part 8) |
| Repricing everything at once | One change, real time, written notes (Part 6) |
| Shop pop-up before first gameplay | Let them fall in love first (Part 4) |
| Promising DevEx income to yourself/friends | Build for players; read official DevEx docs later (Part 9) |

---

## Module checkpoint — are you done?

- [ ] Every product sorted: pass vs product, convenience/cosmetic/power
- [ ] Free game is fun with zero spending (20-minute test passed)
- [ ] At least one first-purchase item; nothing essential is paywalled
- [ ] Every price has a tier and a one-sentence benefit reason
- [ ] Shop passes the parent audit: real prices, clear contents, no pressure tricks, no trap options
- [ ] Paid random items (if any): odds disclosed, policy checked, fallback for restricted players
- [ ] Pricing worksheet completed; first experiment planned in writing
- [ ] Receipt/grant code follows the monetization skill; support route for purchase problems exists

**Keep going:**

- [Monetization skill](../skills/monetization-gamepasses/SKILL.md) — the code: ownership checks, `ProcessReceipt`, granting exactly once
- [Module 07 — Thumbnails & Icons](07-thumbnails-and-icons.md) — getting the click that brings buyers in the first place
- [Analytics & retention skill](../skills/roblox-analytics-retention/SKILL.md) — measuring whether a price change helped or hurt
- [Game loop design skill](../skills/game-loop-design/SKILL.md) — building the fun that monetization is allowed to decorate
- [Thumbnail & Icon Guide](../references/thumbnail-icon-guide.md) — pass/product icon sizes (circle-cropped — keep art centred)

← Previous: [Module 07 — Thumbnails & Icons](07-thumbnails-and-icons.md) · [Next: Module 09 — Publishing →](09-publishing.md)

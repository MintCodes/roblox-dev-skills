# Quiz bank

Forty questions across the thirteen modules. Answers are at the bottom, with the
module that teaches each one. Use it as a checkpoint, not a test: if an answer
surprises you, reread that module before moving on.

## Module 00 to 03: setup, ideas, research, design

1. What are the three free tools this course assumes, and what does each do?
2. What belongs in a one-sentence game pitch?
3. Name two genres that are a bad first project, and why.
4. What does a "core loop" mean in one sentence?
5. Why is "collect 20 coins" a better first goal than "reach level 50"?
6. What is the difference between a source and a sink in an economy?
7. Why should a first upgrade be affordable in the first session?
8. What is the first-60-seconds problem?
9. Why is "market research" reading charts and reviews rather than copying a game?
10. What makes a thumbnail honest?

## Module 04 to 06: building, scripting, UI

11. What does the server own, and what may the client do?
12. Why is a RemoteEvent a security boundary?
13. What are the four things to validate on every remote?
14. What does `task.wait` replace, and why does it matter?
15. What is the difference between `Scale` and `Offset` in UI?
16. Why must UI be tested at phone size?
17. Where should player data live: client, server, or both?
18. What is a hitbox and why is it server-side?
19. What does a debounce prevent on a `Touched` handler?
20. Why is `Touched` a poor detector for fast projectiles?

## Module 07 to 09: thumbnails, pricing, publishing

21. What are the icon and thumbnail pixel sizes?
22. Why must a thumbnail show the real game?
23. Name the difference between a gamepass and a developer product.
24. What must a `ProcessReceipt` handler guarantee?
25. What should a paid item never do to the free path?
26. What does the age questionnaire change?
27. What does "private test, then public" protect against?
28. Why should you keep the previous place version?

## Module 10 to 12: growth, analytics, scaling

29. What is D1 retention?
30. Why is a small sample dangerous for retention conclusions?
31. Name one metric that tells you the tutorial is broken.
32. What is the cheapest content to post for a Roblox game?
33. Why is a patch note with "known issues" better than one without?
34. What does a "sink" do for inflation?
35. Why is pay-to-win bad for retention, not just for ethics?
36. What is the first thing to check when revenue drops but players stay?
37. When should you hire or collaborate rather than solo?
38. What does a rollback plan need besides the old file?
39. Why is a migration the riskiest part of an update?
40. What is the honest answer to "how much will I earn"?

## Answers

1. Roblox Studio (build and publish), an AI client such as Claude Code or Cursor
   (writing code), Obsidian (planning). Module 00.
2. Who the player is, what they do repeatedly, and what they are trying to
   achieve. Module 01.
3. Open world and battle royale: too much content, too many systems, nothing
   playable for weeks. Module 01.
4. The action a player repeats, the feedback it gives, and the reward that
   makes them repeat it. Module 03.
5. It is reachable in one session, so the player learns the earn/spend loop
   before deciding whether to stay. Module 03.
6. A source adds currency to the game; a sink removes it. Without sinks,
   prices inflate and rewards stop feeling meaningful. Module 03.
7. So the player experiences the reward loop inside the first session. Module 03.
8. Most players decide whether to stay in the first minute; if they do not
   understand the goal, nothing later matters. Module 03.
9. Because copying a game copies its audience assumptions; reading charts and
   reviews tells you why players stay or leave. Module 02.
10. It shows something the game actually contains, at a size a player can read.
    Module 07.
11. The server owns state and outcomes; the client may request, predict
    cosmetics, and display. Module 05.
12. It is the only door between untrusted client code and server truth. Module 05.
13. Type, range, ownership, cooldown. Module 05.
14. The deprecated global `wait`; `task.wait` is schedulable, accurate enough
    for gameplay, and does not freeze the scheduler. Module 05.
15. Scale is a fraction of the parent; Offset is pixels. Scale survives device
    size changes, Offset does not. Module 06.
16. Most players are on phones, and a layout that fits a monitor can overlap or
    vanish at 720p. Module 06.
17. Server only. The client receives a projection. Module 05 and 11.
18. The volume used to decide a hit; server-side because the client can lie.
    Module 05.
19. Repeated triggers from one contact, which would grant rewards many times.
    Module 05.
20. It fires on contact points, and a fast projectile can pass through a thin
    wall between frames. Raycast instead. Module 05.
21. Icon 512x512, thumbnails 1920x1080. Module 07.
22. Fake thumbnails buy clicks and lose retention, and can breach platform
    rules. Module 07.
23. A gamepass is a permanent entitlement; a developer product is a consumable
    purchase. Module 08.
24. Grant exactly once per PurchaseId, and save before returning granted.
    Module 08.
25. Make the free path hopeless. Paid items should save time or add expression.
    Module 08.
26. Which audiences can discover the experience, based on maturity. Module 09.
27. Shipping a broken build straight to every player, with no test window.
    Module 09.
28. Rolling back is republishing it; without a copy there is no rollback.
    Module 09.
29. The share of new players who return the next day. Module 11.
30. One player is a large percentage; small samples swing wildly and invite
    wrong conclusions. Module 11.
31. Drop-off in the first minutes, or session length collapsing at one step.
    Module 11.
32. Short clips of real gameplay, posted where the audience already is.
    Module 10.
33. It tells players you know, which is better than them discovering it and
    assuming you do not. Module 10.
34. It removes currency so prices stay meaningful and rewards keep value.
    Module 03 and 12.
35. Players who feel forced out leave, and leaving players do not spend.
    Module 08 and 12.
36. Whether the paying players changed, not the game: price, item, or a receipt
    bug. Module 11.
37. When the bottleneck is a skill you do not have and cannot learn in the time
    available. Module 12.
38. The data state that matches it, and a tested migration path. Module 09.
39. It touches every player's saved data at once, and mistakes are not
    reversible for players. Module 11.
40. It depends on retention, genre and monetisation, and anyone who gives a
    number without those is guessing. Module 12.

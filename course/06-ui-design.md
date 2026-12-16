# Module 06 — UI Design: Menus and HUDs That Work on Phones

**Zero to Hero · Roblox Dev Skills course** · **You need:** a map (Module 04) and basic Luau events/remotes (Module 05). A coin counter worth displaying helps. · **You will finish with:** a mobile-safe HUD (coin counter + button), a reference board in your vault, and a style you can reuse on every screen.

> **Honest note:** UI is where beginner games look beginner, even when the gameplay is good. The good news: UI quality is mostly a few learnable rules
> (scale, spacing, contrast, consistency), not artistic talent. This module teaches the rules and the workflow. Your first HUD will still look plain.
> Plain and usable beats fancy and broken on every phone in the world.

| ⬅ Previous | Next ➡ |
|---|---|
| [Module 05 — Scripting in Luau](05-scripting-luau.md) | [Module 07 — Thumbnails and Icons](07-thumbnails-and-icons.md) |

---

## 1. The vocabulary (60 seconds)

| Term | Means |
|---|---|
| **HUD** | Always-on display during gameplay: coins, health, buttons |
| **Menu** | A screen you open/close: shop, settings, inventory |
| **ScreenGui** | The container object for UI; lives in `StarterGui` |
| **Frame** | A rectangle panel; the building block of everything |
| **TextLabel / TextButton** | Text, or text you can click/tap |
| **ImageLabel / ImageButton** | Same, with a picture |
| **AnchorPoint** | Which point of the element sits at its Position |
| **Scale vs Offset** | Size/position as % of screen vs fixed pixels (Section 4) |
| **Safe area / insets** | Screen edges eaten by notches and Roblox's own UI |

UI lives on the **client** (Module 05, Section 1): each player's device draws their own copy. UI *asks* the server to do things via RemoteEvents; it
never decides coins or damage itself.

Deep version of everything here: [roblox-ui-design](../skills/roblox-ui-design/SKILL.md) and the [UI reference
guide](../references/ui-reference-guide.md).

---

## 2. Step 1: Collect reference images (before designing anything)

Designing from a blank screen is how you get a grey box with default font. Professionals start from **references**: screenshots of UI that already
works, studied for structure.

### 2.1 The workflow (30–45 minutes)

1. **Play games with good UI** — on Roblox and elsewhere. When a screen feels clear, screenshot it. Especially screenshot: a HUD, a shop, a main menu,
   a settings screen. Phone screenshots are gold, because phones are your hardest case.
2. **Save them into your vault board.** This repo ships one: `vault/03 UI References/UI Reference Board.md`, with sections for HUD / Shop / Menu.
   Paste each screenshot under the right heading. (Vault workflow: [obsidian-game-vault](../skills/obsidian-game-vault/SKILL.md); per-image note
   template: [`templates/obsidian-vault/ui-reference.md`](../templates/obsidian-vault/ui-reference.md).)
3. **Annotate every image with three lines:**
   - What do I like? ("Big coin counter, top-left, readable at a glance")
   - What is the *structure*? ("Counter = icon + number in a pill-shaped frame")
   - Phone or PC? (Would this survive a small screen?)
4. **Pick ONE main reference** for your game's style. Mixing five styles gives you a Frankenstein UI. Others are for details only.

### 2.2 The legal / honest rules

- **Steal structure, not art.** Layout ideas ("icon left, number right, top corner") are fine to learn from. Copying another game's actual icons,
  artwork, logos, or exact screen to pass off as yours is not — it can get your game moderated and it teaches you nothing.
- **Don't upload other people's images into your game** as decals or icons. Reference board = private study. Game assets = yours or properly licensed
  (Creator Store assets with clear terms, your own drawings, or icon packs you have rights to).
- **Log where references came from.** The vault has `vault/04 Assets/Reference Images Log.md` for this. Future-you (or a teammate) may need to prove
  what was inspiration vs asset.
- Screenshots for private study in your own notes are normal practice. Publishing them as your own work is not. Keep the board private.

The full method — reading a reference like a designer, turning it into a palette, feeding references to an AI agent — is in the [UI reference
guide](../references/ui-reference-guide.md). Read it once; it will save you from a hundred blank-screen hours.

### Exercise 1 — Build your board (30 minutes)

Collect 6–9 screenshots: at least 2 HUDs, 2 shops, 2 menus, at least half from phone-sized screens. Annotate each with the three lines. Circle (in
writing) your one main style reference. Checkpoint: you can describe your target style in one sentence, e.g. "chunky rounded panels, dark blue, gold
coins, big bold text." If you can't, collect more or choose harder.

---

## 3. Step 2: Layout — where things go, and why

### 3.1 The screen map

Players' eyes and thumbs have habits. Design with them:

```text
┌─────────────────────────────────────────────┐
│ [Coins] [Level]        (Roblox menu/chat)   │  top: status
│                                             │
│                                             │  middle: keep CLEAR
│              (game happens here)            │  (that's the game!)
│                                             │
│ [Menu]                          [Jump/Action]│  bottom: thumbs
└─────────────────────────────────────────────┘
```

- **Top corners:** status (coins, health, level). Glanced at, rarely tapped.
- **Bottom corners:** big tap targets (buttons your thumbs reach). On phones, the bottom third is prime real estate; the top corners are a stretch.
- **Middle:** sacred. The game is there. Menus may cover it *when opened on purpose*; HUD elements may not live there.
- **Roblox's own UI** (menu, chat, player list) sits top-left / top-right. Do not put your buttons underneath it. In Studio, enable **UI insets / safe
  area** preview and test with the device emulator (Section 5).

### 3.2 Spacing and alignment

Amateur UI is usually just *unaligned* UI:

- Line edges up. If two panels are near each other, their edges should match exactly. Use the grid and snap in Studio's UI editor; eyeballing is how
  you get 3-pixel wobble everywhere.
- **Padding:** text should never touch the edge of its panel. Use `UIPadding`, or leave a visible margin. Cramped = cheap.
- **Consistent gaps:** pick one gap size (e.g. 8–12 px at design size, or a Scale fraction) and reuse it. Random gaps look random.
- **Group with Frames:** a shop card = one Frame containing icon, name, price, buy button. Move the card, everything moves. Use `UIListLayout` /
  `UIGridLayout` inside containers so items arrange themselves instead of you dragging 40 buttons by hand.

---

## 4. Step 3: Scale vs Offset (the most important rule)

Every UI element has `Size` and `Position`, each made of **Scale** (fraction of the parent/screen, 0–1) and **Offset** (fixed pixels):

```text
Size = {0.2, 0}, {0.08, 0}     → 20% of screen wide, 8% tall (Scale)
Size = {0, 200}, {0, 48}       → exactly 200×48 pixels (Offset)
```

| | Scale | Offset |
|---|---|---|
| On a big monitor | Grows with screen | Stays same pixels (looks tiny) |
| On a small phone | Shrinks with screen | Stays same pixels (may overflow!) |
| Good for | Panels, HUD layout, almost everything | Thin borders, small fixed icons, gaps |

**The beginner rule: design in Scale.** A HUD built in Offset on your monitor will be microscopic on a TV and gigantic (or cut off) on a phone. This
single mistake causes most "my UI broke" posts.

Two helpers make Scale behave:

1. **AnchorPoint 0.5, 0.5** — position refers to the element's *centre*. A centred panel stays centred at any screen size: `AnchorPoint = (0.5, 0.5)`,
   `Position = {0.5,0},{0.5,0}`. For a top-left HUD element, AnchorPoint (0,0) at Position near (0,0) is natural. Pick the anchor that matches the
   corner the element "belongs" to.
2. **UIAspectRatioConstraint** — keeps a button's shape (e.g. square icon buttons stay square) while Scale sizes it. Add one to icon buttons and
   cards; set `AspectRatio = 1` for squares.

And text: turn on **TextScaled** so text grows/shrinks with its label — then set a `UITextSizeConstraint` max so it doesn't become absurd on huge
screens. Fixed `TextSize` with Scale-sized labels means text overflowing on phones or rattling around on monitors.

> **Checkpoint 1:** Make one Frame, centred, 40% wide × 30% tall, with a TextLabel inside ("Hello"). Resize the Studio window small and large. If the
> panel stays centred and proportional and the text fits both times, you understand Scale. If it breaks, fix it now — everything else builds on this.

---

## 5. Step 4: Mobile-first testing

Most of your players are on phones. Design for the phone, and PC will be fine. The reverse is false.

In Studio: **Test tab → Device** emulator. Test at minimum:

| Test | Looking for |
|---|---|
| Small phone (portrait-ish / small landscape) | Overflow, tiny text, buttons under Roblox UI |
| Large phone | Same, plus notch/safe-area overlap |
| Tablet | Layout stretching weirdly |
| Desktop window, narrow + wide | Panels floating oddly, giant text |

Mobile rules of thumb:

- **Tap targets at least ~44×44 pixels** at phone size. Smaller buttons get mis-tapped, and mis-taps feel like *your* bug.
- **No hover.** Phones have no mouse-over. Anything important must work with a tap (`MouseButton1Click` fires for taps too).
- **No tiny text.** If you must squint in the emulator, players on a bus definitely can't read it.
- **Thumb zones:** frequent buttons bottom-left/right; destructive buttons (delete, spend) away from frequent ones, with a confirm step.
- **Test with your actual phone** before publishing, if you can. The emulator is good; a real thumb is truth.

---

## 6. Step 5: Style — colours, fonts, shapes (one system)

Consistency is what "professional" actually means. Define your style once, reuse it everywhere:

### 6.1 Colour palette (3–5 colours, written down)

**Synthetic example palette** (invented for Coin Caves — make your own from your reference board):

| Role | Colour | Used for |
|---|---|---|
| Panel | Dark navy `#1B2A4A` | Menu/HUD backgrounds |
| Accent | Gold `#FFC93C` | Coins, prices, highlights |
| Action | Green `#3ECF6E` | Buy / Play / confirm buttons |
| Danger | Red `#E5484D` | Close, delete, warnings |
| Text | White `#FFFFFF` on dark | Almost all text |

Rules: text must **contrast** with its background (white on gold is unreadable; dark text on gold works). One accent colour, used sparingly, guides
the eye. Rainbow UI guides it nowhere. Write your palette in your vault/GDD so every new screen matches. The [UI reference
guide](../references/ui-reference-guide.md) shows how to pull a palette from your references.

### 6.2 Fonts

Roblox offers built-in font families (in Properties → FontFace / Font). Pick **one** family for headings and maybe one for body — more looks chaotic.
Chunky rounded fonts suit playful games; clean sans suits serious ones. Whatever you pick: bold for numbers and buttons, regular for descriptions,
never all-caps paragraphs. (Uploading custom fonts has licensing rules — check before using a font you downloaded; built-ins are safe.)

### 6.3 Shapes and polish, cheap edition

- **UICorner** on panels/buttons (radius ~8–16) = instantly friendlier. Same radius everywhere.
- **UIStroke** for a subtle border (1–2 px, slightly darker or lighter than the panel) makes panels pop from the game world.
- **Slight transparency** on HUD panels (BackgroundTransparency ~0.1–0.3) feels modern — but keep text fully opaque and readable over bright sky and
  dark caves alike. Test both.
- **One icon style:** all flat, or all chunky 3D-ish. Mixed icon styles are the fastest way to look amateur.

---

## 7. Step 6: Build the three screens every game needs

### 7.1 HUD (always on)

Synthetic example — Coin Caves HUD:

- Top-left: coin pill (Frame + coin ImageLabel + count TextLabel).
- Top-left under it: timer bar (Frame with a fill Frame whose Scale X shrinks — set from a LocalScript).
- Bottom-right: big "Shop" button (thumb zone).
- Bottom-left: "Menu" button.

Wire the coin count with a RemoteEvent or a value the server updates (Module 05): server changes coins → client label updates. The label *displays*;
it never *decides*.

### 7.2 Menu (open/close)

- One centred panel (AnchorPoint 0.5, Scale size ~50% × 60% max, with a max-size constraint so it isn't huge on monitors).
- Title bar + close (X) button top-right of the panel. Big enough to tap. Always. Players hunt for the X; make it findable.
- A dim background Frame behind it (black, Transparency ~0.5) so the game world stops competing for attention.
- Toggle with `Visible = true/false` from a LocalScript; also close on the same button that opened it.

### 7.3 Shop UI

- Grid of cards (`UIGridLayout`): icon, name, price, Buy button.
- Price shows currency icon + number. Buy button fires the RemoteEvent from Module 05 — server checks coins (never trust the price the client sends;
  it shouldn't send one at all).
- States: affordable (green button), can't afford (greyed, price in red), owned (button says "Owned", disabled). Players should never tap Buy and get
  silence — every tap gets feedback: sound, animation, or a message. (Sounds: [roblox-sound-design](../skills/roblox-sound-design/SKILL.md).)

### Exercise 2 — Build the HUD (45–60 minutes)

Build the Coin Caves HUD (or your game's equivalent): coin pill top-left, one bottom-corner button, all in Scale, UICorner on everything, your
palette, TextScaled with a max size. Then test in the device emulator at small-phone and desktop sizes and fix what breaks. Checkpoint: readable and
tappable at both sizes, nothing under Roblox's own UI, middle of the screen clear.

### Exercise 3 — Shop that talks to the server (45 minutes)

Add a shop menu with two items. Buy buttons fire your Module 05 RemoteEvent; server validates and replies; UI shows the result ("Bought!" / "Not
enough coins"). This is the full loop: reference → layout → style → code → server truth. If you can do this, you can build most UI in most games.

---

## 8. Figma (optional, genuinely useful)

**Figma** is a free design tool where many devs mock up UI before building it in Studio: drag rectangles, try colours, show friends, *then* rebuild in
Studio with correct Scale/anchors. Plugins exist to import Figma designs into Roblox (the UI skill covers FigBloxUI / RoImport and their limits:
[roblox-ui-design](../skills/roblox-ui-design/SKILL.md)).

Honest guidance:

- **Beginners:** Studio-first is fine. Learn Scale/AnchorPoint by doing; Figma adds a second tool to learn.
- **When Figma earns its place:** designing many screens, working with a teammate/artist, or iterating on style quickly without touching the game.
- Imported UI still needs the mobile pass (Section 5). An import plugin does not know what a thumb is. Check Scale, anchors, and tap targets after
  every import.
- There is no magic "AI makes perfect UI" button — if a tool promises one, verify it exists and test its output like any other asset. (This repo's
  README notes one such name we could not verify.) Reference board + rules + iteration is the reliable path, with or without AI help. If you do use an
  AI agent, feed it your reference board and palette — the [UI reference guide](../references/ui-reference-guide.md) explains how, and what to check
  in its output.

---

## 9. Common beginner UI mistakes (and fixes)

| Mistake | What players see | Fix |
|---|---|---|
| Built in Offset on a monitor | UI tiny/huge/cut off on phones | Scale + AnchorPoint (Section 4) |
| Buttons under Roblox menu/chat | Unclickable buttons | Safe-area preview; move inward |
| Text touching panel edges | Cramped, cheap look | UIPadding / margins |
| Five fonts, nine colours | Chaotic, untrustworthy | One font family, 3–5 colour palette |
| White text on light background | Unreadable | Contrast check over sky *and* cave |
| Tiny tap targets | Mis-taps, rage-quits | ≥ ~44px, thumb zones |
| HUD covering screen centre | Can't see the game | Edges for HUD, centre is sacred |
| No feedback on tap | "Is it broken?" double-taps | Sound/animation/message every tap |
| Client decides prices/coins | Exploiters buy everything free | Server validates (Module 05 §8) |
| Copying another game's art/icons | Moderation risk, no learning | Steal structure, make your own art |
| Designing only at desktop size | Phone players (most!) suffer | Device emulator, mobile-first |
| Every screen a different style | Looks like five games glued | One style system, reused |

---

## 10. Final checkpoint for this module

- [ ] Reference board in your vault: 6–9 annotated screenshots, one main style, sources logged, structure-not-art respected
- [ ] One-sentence style + written palette (3–5 colours) + one font family
- [ ] HUD built in Scale, correct anchors, tested small-phone and desktop in the emulator
- [ ] One menu with a findable close button and dim background
- [ ] Shop (or equivalent) wired through a RemoteEvent with server validation and tap feedback
- [ ] No UI under Roblox's own interface; screen centre clear; tap targets thumb-sized

Tick those, and your game will *look* like it was made on purpose — which, combined with a walkable map (Module 04) and honest scripting (Module 05),
is the whole foundation. Later modules build systems, monetisation, and launch on top of it.

---

## Where to go deeper

- [roblox-ui-design](../skills/roblox-ui-design/SKILL.md) — the full UI skill: references, Figma → Roblox, mobile-safe patterns
- [UI reference guide](../references/ui-reference-guide.md) — collecting, reading, and using references; palettes; fonts
- [obsidian-game-vault](../skills/obsidian-game-vault/SKILL.md) — keeping your reference board and design docs organised
- [luau-scripting](../skills/luau-scripting/SKILL.md) — the client code behind buttons and labels
- [thumbnail-icon-guide](../references/thumbnail-icon-guide.md) — when your UI style should match your game's icon/thumbnail

| ⬅ Previous | Next ➡ |
|---|---|
| [Module 05 — Scripting in Luau](05-scripting-luau.md) | [Module 07 — Thumbnails and Icons](07-thumbnails-and-icons.md) |

---
name: roblox-input-and-controls
description: "Use when making a Roblox game playable on phone, keyboard, gamepad and console: the Input Action System, InputContext and InputAction, ContextActionService fallback, gamepad menu focus, touch buttons, haptics, and input that works when a player switches device mid-session."
license: MIT
version: 1.0.0
metadata:
  last_verified: 2026-12-16
---

# Roblox input and controls

## When to use

- The game works with a mouse and breaks on a phone.
- A console player cannot reach a menu button.
- You need an action with several bindings (tap, key, gamepad button).
- A player switches from touch to gamepad and the prompts do not change.
- You want haptics on supported controllers.

## The three input systems

| System | Use it for | Status |
|---|---|---|
| Input Action System (`InputContext`, `InputAction`, `InputBinding`) | Everything new | Current, recommended |
| `ContextActionService` | Existing code, dynamic binding at runtime | Older, still supported |
| `UserInputService` raw events | Raw device state, mouse position, gesture detail | Always needed as the source of truth |

The Input Action System is defined at edit time: you create `InputContext`,
`InputAction` and `InputBinding` instances and the engine maps hardware to
actions. That is the opposite of a `while true do` loop reading keys.

## Plan the actions, not the keys

Name actions after what the player does, and let bindings carry the hardware:

- `Fire`, `Jump`, `Interact`, `Sprint`, `OpenInventory`, `Confirm`, `Cancel`.
- One action, many bindings: `Fire` on left click, `ButtonR2`, touch tap.
- Contexts decide which actions are live: `PlayContext` during play,
  `NavContext` while a menu is open.

```lua
-- client, edit-time structure in StarterPlayerScripts
-- Build once, keep a reference, toggle context.Enabled instead of rebinding.
local player = game:GetService("Players").LocalPlayer
local playerScripts = player:WaitForChild("PlayerScripts")

local playContext = playerScripts:FindFirstChild("PlayContext")
if not playContext then
	warn("PlayContext missing: create InputContext in StarterPlayerScripts")
	return
end

local fireAction = playContext:FindFirstChild("Fire")
if fireAction then
	fireAction.Pressed:Connect(function()
		-- request permission, never the result
	end)
end
```

Rules:
- `InputContext.Enabled` switches modes. Disable `PlayContext` while a menu is
  open so movement does not fight the UI.
- One action per player intent, not per key.
- Do not put a payout in an input handler. Send a request to the server.

## Fallback: ContextActionService

Verified methods: `BindAction`, `BindActionAtPriority`,
`BindActionToInputTypes`, `UnbindAction`, `UnbindAllActions`,
`GetAllBoundActionInfo`, `SetTitle`, `SetImage`, and
`Enum.ContextActionResult` for sinking or passing input.

```lua
-- client
local ContextActionService = game:GetService("ContextActionService")

local function onInteract(_name, state)
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	-- request interaction
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction(
	"Interact",
	onInteract,
	true, -- creates a touch button
	Enum.KeyCode.E,
	Enum.KeyCode.ButtonX
)
```

`BindAction` with `createTouchButton = true` is the fastest way to get a phone
button. `BindActionAtPriority` wins over a lower-priority binding when two
systems want the same key. Unbind when the mode ends.

## Detecting the device

```lua
local UserInputService = game:GetService("UserInputService")

local function deviceLabel(): string
	if UserInputService.GamepadEnabled then
		return "gamepad"
	elseif UserInputService.TouchEnabled then
		return "touch"
	elseif UserInputService.KeyboardEnabled then
		return "keyboard"
	end
	return "unknown"
end

UserInputService.LastInputTypeChanged:Connect(function(inputType)
	-- swap prompts when the player switches mid-session
	print(inputType)
end)
```

`GamepadEnabled`, `TouchEnabled` and `KeyboardEnabled` describe what is
connected, not what the player is using right now. Use `LastInputTypeChanged`
for prompt switching, or you will show gamepad prompts to someone on a phone.

## Console and gamepad menus

Console players navigate with focus, not a mouse.

- `GuiService.SelectedObject` is the focused `GuiObject`. Set it when a menu
  opens, and it must never point at a hidden or disabled button.
- Every `TextButton` needs a sensible `NextSelection*` / `SelectionOrder` path,
  or the D-pad walks somewhere confusing.
- `GuiObject.SelectionImageObject` controls the highlight. If it is invisible,
  console players are lost.
- Set `GuiService.AutoSelectGuiEnabled` deliberately. Automatic selection
  jumping to the wrong button is a common console complaint.
- A `TextButton` reachable by mouse but not by focus is unreachable for a
  console player.

Checklist for every screen:
- [ ] Focus is set on open
- [ ] Focus is cleared on close
- [ ] Every button reachable by D-pad
- [ ] Back and cancel map to `ButtonB` / `Escape`
- [ ] Highlight visible at TV distance

## Touch

- Minimum tap target: about 44 by 44 pixels at the target resolution.
- Keep primary actions in the lower third, where thumbs reach.
- Respect `GuiService:GetGuiInset()` and device notches.
- Never rely on precision: a drag on a small element is a lost input.
- Test on a small phone preset, not a tablet.

## Haptics

`HapticEffect` drives vibration on supported controllers. Use it for impacts
and confirmations, keep it short, and make it optional in settings. A game
that vibrates constantly gets muted or refunded.

## Decision table

| Need | Use |
|---|---|
| New action with several bindings | Input Action System |
| Dynamic rebinding at runtime | `ContextActionService:BindAction` |
| Touch button in five minutes | `BindAction` with `createTouchButton` |
| Raw mouse delta or gesture | `UserInputService.InputChanged` |
| Console menu navigation | `GuiService.SelectedObject` plus selection order |
| Prompt text that matches the device | `LastInputTypeChanged` |
| Player switched from pad to touch | Re-render prompts, keep the same action |

## Failure modes

- Bindings created per respawn and never unbound: five handlers fire at once.
- `PlayContext` still enabled behind a menu, so movement continues while typing.
- Showing "Press E" to a phone player.
- Focus left on a destroyed button, so the D-pad does nothing.
- Touch buttons under the notch or the chat bar.
- Input handler grants currency client-side.
- Testing only with a mouse.

## Checklist

- [ ] Actions named by intent, not by key
- [ ] One context per mode, `Enabled` toggled
- [ ] Touch button present for every essential action
- [ ] Focus path works on console for every screen
- [ ] Prompts change with `LastInputTypeChanged`
- [ ] Haptics optional and short
- [ ] Tested on phone, keyboard and gamepad
- [ ] No payout in an input handler

## Handoffs

- UI that must survive all of this: `roblox-ui-design`.
- Server validation of the action: `anti-exploit-security`.
- Verifying input APIs: `roblox-docs-retrieval`.

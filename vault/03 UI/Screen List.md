# Screen List

One row per screen. If a screen has no job, cut it.

| Screen | Job | Shown when | Must show | Must allow | Skill |
|---|---|---|---|---|---|
| HUD | always-on status | in game | score, timer, health | nothing | roblox-ui-design |
| Shop | spend currency | button | prices, owned state | buy, close | monetization-gamepasses |
| Settings | comfort | menu | audio, graphics | toggle, close | roblox-ui-design |
| Result | end of run | run ends | score, best, reward | retry, exit | roblox-ui-design |

## Phone rules

- Everything Scale, Offset 0, except one pixel border if needed.
- Minimum tap target: 44 by 44 pixels at the target resolution.
- Text minimum readable size at 720p phone: check in the device emulator.
- One hand reach: primary buttons in the lower third.
- Safe area: respect `GuiService:GetGuiInset()` and device notches.

## Reference board

Put screenshots in `03 UI/Refs/` and name them by what you like:
`shop-card-layout.png`, `hud-minimal.png`. Copy the idea, never the art.

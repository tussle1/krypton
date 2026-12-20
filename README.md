# Krypton — Roblox Lua Interface Recreation

A single-file Roblox Lua recreation inspired by the supplied Matcha interface screenshots.

## Download

[Download Krypton.lua](https://raw.githubusercontent.com/tussle1/krypton/main/Krypton.lua)

Execute the file in a Roblox Lua executor that supports standard Roblox UI APIs.

## Visual tabs

### Combat
Aimbot, Silent Aim, Trigger Bot, Misc, keybind labels, local toggles, sliders, and dropdowns.

### Visuals
Recreated two-column module layout with:
- ESP: Enabled, Team Check, Visible Check, Team Based Color, Text Gradient, Text Background, Outline, Glow, Self ESP, Sizing Type, Render Distance.
- Box: Enabled, Fill Box, Box Type.
- Name: Enabled, Type.
- Indicators: Distance, Equipped Item, Skeleton, Head Dot, Head Dot Glow, Profile Picture.
- Health: Health Bar, Health Based, Health Text, Text Pos.
- Chams: Mode, Enabled, Filled, Rendering Type.
- Tracer: Enabled, Origin.
- Separate 326 × 298 ESP preview window with ESP / Preview / 3D tabs and a locally drawn block-avatar preview.

### Other tabs
World, Character, Options, Configs, NPC, and Teams have their own structured preview layouts.

## Interface details

- 520 × 835 panel positioned to match the reference at 1920 × 1080.
- Dark translucent card surfaces, rounded corners, fine borders, and compact Gotham typography.
- Eight navigation tabs and two-column card layout.
- Local state for toggles, sliders, dropdowns, module subtabs, color swatches, and key labels.
- Draggable window, RightControl visibility toggle, responsive scaling, popup edge positioning, and cleanup on re-execution.
- Screenshot-inspired HUD details and status notice.

## Scope

**All modules are visual-only placeholders.** Controls update local UI state or visual presentation only. The script does not target players, highlight live characters, alter the world, automate inputs, access game memory, or invoke remotes.

The game world and main game avatar remain provided by Roblox/the game. The separate ESP preview is a decorative local mockup, not a live player visualizer.

## Verification

The source has been checked for the presence of each requested Visuals card and for obvious game-automation / remote-call APIs. It has not been executed inside a live Roblox client in this environment, so runtime layout verification remains outstanding.

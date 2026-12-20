# Krypton — Roblox Lua Interface Recreation

Krypton is a single-file Roblox Lua interface recreation inspired by the supplied Matcha reference screenshot.

## Download

[Download Krypton.lua](https://raw.githubusercontent.com/tussle1/krypton/main/Krypton.lua)

Execute the file from a Roblox client Lua executor. The script uses Roblox UI instances and built-in services only.

## Visual implementation

- 520 × 835 reference-sized panel, positioned to match the screenshot at 1920 × 1080.
- Compact header, Standard profile chip, eight navigation tabs, two-column combat layout, and bottom footer.
- Aimbot, Silent Aim, Trigger Bot, and Misc module cards with matching spacing and control rows.
- Module sub-tabs, rounded key chips, checkbox toggles, thin-track sliders, dropdown selectors, and subtle hover/selection transitions.
- Additional tab-specific preview layouts for Visuals, World, Character, Options, Configs, NPC, and Teams.
- Draggable panel, RightControl visibility toggle, editable key labels, and responsive UIScale.
- Top HUD details and session notice styled after the supplied screenshot.
- Re-execution cleanup to replace the previous Krypton UI instead of stacking duplicates.

## Scope and safety

**All modules are interface-only placeholders.** Toggling controls, adjusting sliders, selecting dropdown entries, or changing key labels only updates local UI state. No combat logic is implemented. The script does not target players, alter character or world state, automate inputs, access game memory, or invoke remotes.

The in-game world, avatar, and game-provided Roblox HUD remain supplied by the game itself; this script recreates the Krypton overlay and its decorative status chrome.

## Compatibility and verification

The script is self-contained and has no external module or asset dependency beyond a standard Roblox UI shadow image asset. It has been statically reviewed, but it has not been executed inside a live Roblox client in this environment.

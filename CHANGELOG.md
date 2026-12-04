# NorskenUI v12.1.7 alpha

## Big changes
- NorskenUI now needs NorskenCore, which the CurseForge and Wago apps install for you
- Modules are split into their own addons (Unit Frames, Skinning, QoL, Interface, Combat), so you can turn off
  whole parts. The options window only loads when you open it
- The Auras module is now its own addon, NorskenAuras. Old trackers aren't carried over
- Removed because NorskenAuras can track them now: Combat Message, Durability and Pet Texts.

## New
- Role settings: separate Tank, Healer and DPS settings per module inside one profile, currently only for unitframes.
- Missing Buffs module
- Vendor module with item filters and a wider merchant window
- Action Bars rework, with desaturating spells while they're on cooldown
- Automation: skip gossip when there's only one quest option, auto-accept group and guild invites
- Unit Frames: heal prediction, temporary health, a focus indicator
- NSRT nickname support in tags
- BigWigs Timers: sound channel per trigger
- Keybinds for Reload UI and action bar mouseover
- NorskenUI button in the game menu
- Venomforged items and armor kits in the enchant helper, glow on Reroll Keystone

## Changes
- Reworked settings window. Every module has its own header with reset, anchors and preview buttons
- Settings changes now only update what changed
- German translation

## Fixes
- Minimap error on 12.1.7
- Tooltip unit coloring
- Portrait spec icon going stale after swapping spec with the talents window closed
- LFG filter syncing and the current expansion filter getting cleared
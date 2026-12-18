# Boz Uy (Yurt)

## Game concept

Boz Uy is a 2D/3D survival and life-simulation game set in a traditional nomadic yurt camp and mountain meadow. The player manages resources, chops wood, cares for sheep, and plays crafting mini-games to maintain and upgrade their yurt.

## Current progress

- [x] Yurt camp and meadow environment setup with interactive objects
- [x] Sheep behavior and movement logic (`scripts/sheep.gd`)
- [x] Hotbar UI for selecting and using tools like the axe (`scripts/hotbar_ui.gd`)
- [x] Interactive peeling/crafting mini-game interface (`scripts/peel_minigame_ui.gd`)
- [ ] Full day-night cycle and dynamic weather system
- [ ] Expanded crafting recipes, trading, and NPC interactions
- [ ] Sound effects, background music, and main menu polish

## Prototype screenshots

![Gameplay View 1](screen1.png)
*Main gameplay view showing the player character, yurt camp environment, and active hotbar UI.*

![Gameplay View 2](screen2.png)
*Meadow exploration and resource interaction view with sheep and world tools.*

## How one feature works

The hotbar tool selection feature is controlled by `scripts/hotbar_ui.gd`. It is triggered when the player presses number keys (`1`–`9`) or scrolls the mouse wheel to switch slots. Under the hood, the script updates the currently selected slot index, highlights the active icon in the UI, and equips the corresponding tool (such as the axe), which the player immediately sees in the bottom hotbar and in their character's actions. If we increase the number of available hotbar slots in `scripts/hotbar_ui.gd`, the player will be able to carry more tools and resources without opening a separate inventory screen.

## Semester 2 roadmap

| Feature | Description | Priority |
| :--- | :--- | :--- |
| **Day-Night & Weather System** | Add dynamic lighting, temperature changes, and weather effects that impact yurt survival. | High |
| **Expanded Crafting & Upgrades** | Allow players to build new yurt furniture, fences, and tools using gathered resources. | High |
| **Animal Husbandry Mechanics** | Add feeding, shearing, and breeding systems for the sheep flock on the meadow. | Medium |
| **NPCs & Trading** | Introduce nomadic neighbors and merchants to trade wool, milk, and crafted items. | Medium |
| **Audio & Main Menu** | Add ambient steppe sounds, music, settings, and a save/load menu. | Low |

# Qhodam Legend

Isometric 3D Action RPG inspired by *Battleheart Legacy*, set in a colorful, mystical **Majapahit** fantasy world. Built with **Godot 4.3+ (Mobile Renderer)** for **Android Portrait (9:16)**.

## Features Implemented (Vertical Slice v0.1.0)
- **Playable Hero — Arya:** Procedural chibi Javanese warrior with blangkon, black surjan outfit, batik waist sash, and sacred keris.
- **Isometric Camera & Touch Controls:** Orthographic ~45° tilted follow camera, tap-ground-to-move (`NavigationAgent3D` with safe direct-steering fallback), tap-enemy-to-target, raycast detection, and HUD input exclusion.
- **Combat & Enemies:** Auto-attack, crit/damage calculation, overhead 3D HP bars + HUD target bar, enemy death, EXP & gold rewards, level-up progression. Includes **Skeleton**, **Goblin**, and **Spirit Monster**.
- **6 Reusable Skills:** Whirlwind, Dash Strike, Fireball, Frost Nova, Heal Prayer, and Meteor with configurable cooldowns and procedural 3D VFX.
- **Khodam Spirit Companion:** Summonable/dismissible **Macan Putih** spirit orb that orbits Arya and fires spirit bolts at nearby foes.
- **Majapahit Village Arena:** Terracotta red brick buildings, Candi Bentar split gate, ancient stepped Candi temple, stone crossway paths, trees, flickering torches, **Resi Elder NPC**, and a mystical **Dungeon Entrance** portal.
- **Mobile Portrait HUD:** HP, EXP, Level, Gold, Target HP, 6 skill buttons with cooldown timers, Khodam toggle button, Pause menu (Resume / Save / Reset Save), floating combat numbers, and toast messages.
- **Local Save System:** Persists level, EXP, gold, kills, and player attributes to `user://qhodam_legend_save.json`.

## Quick Start (Godot 4 Android Editor)
1. Clone or download this repository (or pull `main` from GitHub).
2. Open **Godot 4.3+ Editor** (Desktop or Android).
3. Tap **Import** and select `project.godot` inside `qhodam-legend/`.
4. Wait for the first resource scan to finish, then press **Play (▶)**.

See [docs/ANDROID_SETUP.md](docs/ANDROID_SETUP.md) for detailed Android import & export instructions.

## Documentation
- [Game Design Document](docs/GDD.md)
- [Architecture Overview](docs/ARCHITECTURE.md)
- [Android Setup & Import Guide](docs/ANDROID_SETUP.md)
- [Development Status & Known Issues](docs/DEVELOPMENT_STATUS.md)

## Static Validation
```bash
python3 tools/validate_project.py
```
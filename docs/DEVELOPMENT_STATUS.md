# Development Status — Qhodam Legend

## Version: 0.1.0 (Playable Vertical Slice)

### Completed Features
- [x] Valid Godot 4.x `project.godot` (Mobile renderer, Portrait 9:16, Android settings)
- [x] Organized modular folder structure (`scenes/`, `scripts/`, `docs/`, `tools/`)
- [x] Procedural chibi hero **Arya** (blangkon, black warrior outfit, batik sash, glowing keris)
- [x] Idle, walking, rotation, attack slash, dash, and whirlwind animations
- [x] Isometric orthographic 3D camera (~45° tilt) with smooth follow and raycast helper
- [x] Tap-ground-to-move with `NavigationAgent3D` + safe direct-steering fallback
- [x] Tap-enemy-to-select with HUD input exclusion
- [x] Auto-attack combat, crit/damage calculation, overhead 3D HP bars, death, EXP & gold rewards
- [x] 3 enemy types: **Skeleton**, **Goblin**, **Spirit Monster**
- [x] 6 reusable skills with configurable cooldowns & procedural VFX (Whirlwind, Dash Strike, Fireball, Frost Nova, Heal Prayer, Meteor)
- [x] **Khodam** spirit companion (summon/dismiss, follow/orbit, autonomous spirit bolt attacks, halo VFX)
- [x] **Majapahit Village Arena** (red brick buildings, Candi Bentar gate, stepped Candi temple, stone paths, trees, flickering torches, Resi NPC, Dungeon Entrance portal)
- [x] Portrait Mobile HUD (HP, EXP, Level, Gold, Target HP, 6 skill buttons, Khodam toggle, Pause menu, floating combat numbers)
- [x] Local JSON Save System (`user://qhodam_legend_save.json`)
- [x] Static project validation script (`tools/validate_project.py`)
- [x] Documentation (`README.md`, `GDD.md`, `ARCHITECTURE.md`, `ANDROID_SETUP.md`, `DEVELOPMENT_STATUS.md`)

### Verification Status
- **Static validation:** Executed via `python3 tools/validate_project.py` (checks `project.godot`, resource paths, `.tscn` headers/IDs/`load_steps`, and GDScript syntax heuristics).
- **Godot headless validation:** **Pending** — Godot executable is not installed in the build environment.
- **Android device testing:** **Pending** — Not tested on a physical Android phone.

### Known Issues / Limitations
1. `NavigationAgent3D` relies on a safe direct-steering fallback until a `NavigationRegion3D` + baked `NavigationMesh` is added inside the Godot editor.
2. All 3D models and VFX are procedural low-poly primitives; custom Blender `.glb` assets, animations, and SFX/music are not yet included.
3. Dungeon Entrance portal currently displays an informational toast; the actual dungeon floor scene is planned for the next milestone.
4. No audio assets or equipment/inventory UI yet.
5. HUD button/panel safe-area margins for Android camera cutouts may need slight tuning on specific phones.

### Next Recommended Milestone (v0.2.0)
- Bake a `NavigationRegion3D` mesh in Godot Editor for obstacle-aware pathfinding.
- Build the first playable Dungeon Floor behind the Dungeon Gate with a Boss fight.
- Add basic audio (keris slash, skill SFX, gamelan-inspired ambient loop).
- Add Android safe-area inset handling and a simple Equipment/Stats panel.
- Run Godot Android Editor smoke test and fix any runtime/UI issues.

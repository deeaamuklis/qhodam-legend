# Architecture Overview — Qhodam Legend

## Tech Stack
- **Engine:** Godot 4.3+
- **Language:** GDScript 2.0
- **Renderer:** Mobile (`rendering_method="mobile"`, ETC2/ASTC ready)
- **Viewport:** Portrait 720×1280 (9:16), `canvas_items` stretch, `expand` aspect
- **Assets:** 100% procedural low-poly 3D geometry via `MeshBuilder` (zero fragile external imports)

## Folder Structure
```text
├── project.godot
├── icon.svg
├── scenes/
│   ├── main/main.tscn
│   ├── player/player.tscn
│   ├── enemies/{enemy_base,skeleton,goblin,spirit_monster}.tscn
│   ├── khodam/khodam.tscn
│   ├── world/majapahit_village.tscn
│   └── ui/hud.tscn
├── scripts/
│   ├── core/{game_manager,save_manager,skill_data,mesh_builder}.gd
│   ├── player/{player_controller,isometric_camera}.gd
│   ├── enemies/{enemy_base,skeleton,goblin,spirit_monster}.gd
│   ├── khodam/khodam_companion.gd
│   ├── skills/{skill_manager,skill_vfx,projectile}.gd
│   ├── world/{majapahit_village,torch_flicker,npc_sage}.gd
│   ├── ui/{hud,floating_text}.gd
│   └── main/main.gd
├── tools/validate_project.py
└── docs/
```

## Autoloads
- **`GameManager`:** Single source of truth for player progression (Level, EXP, Gold, stats), active target, Khodam state, pause state, combat calculations, and UI event signals.
- **`SaveManager`:** JSON persistence to `user://qhodam_legend_save.json` with auto-save (every 30s, on level up, on pause) and manual Save / Reset buttons.

## Collision Layers
| Bit | Value | Usage |
| --- | --- | --- |
| 1 | `1` | Ground (raycast tap-to-move) |
| 2 | `2` | Player (Arya) |
| 3 | `4` | Enemies |
| 4 | `8` | NPCs (Resi Elder) |
| 5 | `16` | World geometry / perimeter walls |

## Input Flow
1. Screen touch or left mouse press enters `main.gd::_unhandled_input`.
2. `hud.is_point_on_ui(screen_pos)` excludes touches over panels, skill grid, Khodam toggle, pause menu, or target bar.
3. `IsometricCamera.raycast_from_screen` queries layers `Enemy | NPC | Ground`.
4. Enemies trigger `player.select_enemy()`, NPCs trigger `interact()`, and Ground triggers `player.move_to()`.

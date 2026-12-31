class_name SkillData
extends Resource
## Configurable skill definition used by SkillManager and HUD.

@export var id: String = ""
@export var display_name: String = ""
@export var short_label: String = ""
@export var cooldown: float = 4.0
@export var power_multiplier: float = 1.5
@export var range_distance: float = 5.0
@export var aoe_radius: float = 3.0
@export var accent_color: Color = Color(1.0, 0.7, 0.25)
@export var description: String = ""

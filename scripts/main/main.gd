extends Node3D
## Root gameplay coordinator for Qhodam Legend vertical slice.
## Handles touch/mouse raycasting with HUD exclusion, enemy wave spawning,
## player/camera/khodam/skill wiring, and initial save loading.

const SKELETON_SCENE: PackedScene = preload("res://scenes/enemies/skeleton.tscn")
const GOBLIN_SCENE: PackedScene = preload("res://scenes/enemies/goblin.tscn")
const SPIRIT_SCENE: PackedScene = preload("res://scenes/enemies/spirit_monster.tscn")

@onready var world: Node3D = $MajapahitVillage
@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $IsometricCamera
@onready var khodam: Node3D = $Khodam
@onready var skill_manager: SkillManager = $SkillManager
@onready var enemies_container: Node3D = $Enemies
@onready var hud: CanvasLayer = $HUD

var _respawn_timer: float = 0.0
var _max_enemies: int = 5


func _ready() -> void:
	randomize()
	SaveManager.load_game()

	skill_manager.player = player
	hud.bind_skill_manager(skill_manager)
	hud.skill_pressed.connect(_on_hud_skill_pressed)
	hud.khodam_pressed.connect(_on_hud_khodam_pressed)
	player.destination_marker_requested.connect(_on_destination_marker)

	if camera.has_method("_snap_to_target"):
		camera.target_node = player

	_spawn_initial_enemies()
	GameManager.post_message("Tap ground to move • Tap enemies to attack!")


func _process(delta: float) -> void:
	if GameManager.is_paused:
		return
	var alive_count: int = get_tree().get_nodes_in_group("enemies").size()
	if alive_count < _max_enemies:
		_respawn_timer += delta
		if _respawn_timer >= 3.2:
			_respawn_timer = 0.0
			_spawn_random_enemy()


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.is_paused:
		return

	var screen_pos: Vector2 = Vector2.ZERO
	var is_tap: bool = false

	if event is InputEventScreenTouch and event.pressed:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		screen_pos = event.position
		is_tap = true
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		screen_pos = event.position
		is_tap = true

	if not is_tap:
		return

	# Exclude taps inside HUD elements
	if hud.has_method("is_point_on_ui") and hud.is_point_on_ui(screen_pos):
		return

	_handle_world_tap(screen_pos)


func _handle_world_tap(screen_pos: Vector2) -> void:
	var mask: int = GameManager.COLLISION_ENEMY | GameManager.COLLISION_NPC | GameManager.COLLISION_GROUND
	var hit: Dictionary = camera.raycast_from_screen(screen_pos, mask)
	if hit.is_empty():
		return

	var collider: Object = hit.get("collider")
	if collider == null:
		return

	if collider is Node and (collider as Node).is_in_group("enemies"):
		player.select_enemy(collider as Node3D)
		return

	if collider is Node and (collider as Node).is_in_group("npcs"):
		if collider.has_method("interact"):
			collider.interact()
		return

	if hit.has("position"):
		var pos: Vector3 = hit["position"]
		# Check if user tapped near the dungeon portal gate
		if world.get("dungeon_portal_pos") != null and pos.distance_to(world.dungeon_portal_pos) < 3.4:
			GameManager.post_message("Dungeon Gate: Ancient Ruins coming in the next milestone!")
		player.move_to(pos)


func _spawn_initial_enemies() -> void:
	_spawn_enemy_at(SKELETON_SCENE, Vector3(-6.0, 0.0, -7.5))
	_spawn_enemy_at(GOBLIN_SCENE, Vector3(5.5, 0.0, -6.5))
	_spawn_enemy_at(SPIRIT_SCENE, Vector3(0.0, 0.0, -11.5))
	_spawn_enemy_at(GOBLIN_SCENE, Vector3(-10.5, 0.0, -2.5))
	_spawn_enemy_at(SKELETON_SCENE, Vector3(10.0, 0.0, -3.5))


func _spawn_random_enemy() -> void:
	var scenes: Array[PackedScene] = [SKELETON_SCENE, GOBLIN_SCENE, SPIRIT_SCENE]
	var chosen: PackedScene = scenes[randi() % scenes.size()]
	var pts: Array[Vector3] = world.spawn_points
	if pts.is_empty():
		_spawn_enemy_at(chosen, Vector3(randf_range(-10.0, 10.0), 0.0, randf_range(-12.0, -5.0)))
		return
	var pos: Vector3 = pts[randi() % pts.size()] + Vector3(randf_range(-1.4, 1.4), 0.0, randf_range(-1.4, 1.4))
	_spawn_enemy_at(chosen, pos)


func _spawn_enemy_at(scene: PackedScene, pos: Vector3) -> void:
	var enemy := scene.instantiate() as Node3D
	enemy.position = pos
	enemies_container.add_child(enemy)


func _on_destination_marker(world_pos: Vector3) -> void:
	SkillVFX.spawn_move_marker(self, world_pos)


func _on_hud_skill_pressed(skill_id: String) -> void:
	skill_manager.cast_skill(skill_id)


func _on_hud_khodam_pressed() -> void:
	if khodam.has_method("toggle_summon"):
		khodam.toggle_summon()

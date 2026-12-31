class_name EnemyBase
extends CharacterBody3D
## Base enemy AI with selection highlight, overhead 3D HP bar, chase/attack/death loop,
## slow status support (for Frost Nova), and EXP/gold rewards.

signal died(enemy: EnemyBase)

@export var enemy_name: String = "Monster"
@export var max_hp: float = 75.0
@export var attack_damage: float = 10.0
@export var move_speed: float = 2.9
@export var attack_range: float = 1.9
@export var attack_cooldown: float = 1.4
@export var aggro_range: float = 11.5
@export var exp_reward: int = 30
@export var gold_reward: int = 12

@onready var visual_root: Node3D = $VisualRoot

var current_hp: float = 75.0
var is_dead: bool = false
var is_selected: bool = false
var attack_timer: float = 0.0
var slow_timer: float = 0.0
var anim_time: float = 0.0
var hit_flash_timer: float = 0.0

var _hp_bar_data: Dictionary = {}
var _selection_ring: MeshInstance3D = null


func _ready() -> void:
	collision_layer = GameManager.COLLISION_ENEMY
	collision_mask = GameManager.COLLISION_WORLD | GameManager.COLLISION_PLAYER | GameManager.COLLISION_ENEMY
	add_to_group("enemies")
	current_hp = max_hp

	_build_visual()
	_hp_bar_data = MeshBuilder.build_overhead_bar(self, _get_hp_bar_height(), 1.25, 0.14)
	_build_selection_ring()
	_update_hp_bar()


func _build_visual() -> void:
	# Override in subclasses
	var mat := MeshBuilder.make_material(Color(0.8, 0.3, 0.3))
	MeshBuilder.add_capsule(visual_root, 0.4, 1.2, Vector3(0.0, 0.7, 0.0), mat)


func _get_hp_bar_height() -> float:
	return 2.1


func _build_selection_ring() -> void:
	var ring_mat := MeshBuilder.make_material(Color(1.0, 0.85, 0.25), 1.0, 0.0, Color(1.0, 0.75, 0.15), 1.2, true)
	_selection_ring = MeshBuilder.add_ring(self, 0.65, 0.82, Vector3(0.0, 0.06, 0.0), ring_mat, "SelectRing")
	_selection_ring.visible = false


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if attack_timer > 0.0:
		attack_timer -= delta
	if slow_timer > 0.0:
		slow_timer -= delta
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		visual_root.scale = Vector3.ONE * (1.0 + hit_flash_timer * 0.5)
	else:
		visual_root.scale = Vector3.ONE

	_billboard_hp_bar()

	var player: Node3D = GameManager.player
	if not is_instance_valid(player) or (player.get("is_dead") == true):
		_update_idle_anim(delta)
		return

	var to_player: Vector3 = player.global_position - global_position
	to_player.y = 0.0
	var dist: float = to_player.length()

	if dist <= aggro_range:
		var dir: Vector3 = to_player.normalized() if dist > 0.001 else Vector3.ZERO
		if dir.length_squared() > 0.001:
			visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(dir.x, dir.z), clampf(8.0 * delta, 0.0, 1.0))

		if dist > attack_range:
			var speed_mult: float = 0.45 if slow_timer > 0.0 else 1.0
			velocity.x = dir.x * move_speed * speed_mult
			velocity.z = dir.z * move_speed * speed_mult
			velocity.y = 0.0
			move_and_slide()
			_update_walk_anim(delta)
		else:
			velocity = Vector3.ZERO
			_update_idle_anim(delta)
			if attack_timer <= 0.0:
				attack_timer = attack_cooldown
				GameManager.apply_damage_to_player(attack_damage)
	else:
		_update_idle_anim(delta)

	if _selection_ring != null and _selection_ring.visible:
		var s: float = 1.0 + sin(Time.get_ticks_msec() * 0.008) * 0.07
		_selection_ring.scale = Vector3(s, 1.0, s)


func _update_idle_anim(delta: float) -> void:
	anim_time += delta * 2.8
	visual_root.position.y = sin(anim_time) * 0.05


func _update_walk_anim(delta: float) -> void:
	anim_time += delta * 8.5
	visual_root.position.y = absf(sin(anim_time)) * 0.1


func _billboard_hp_bar() -> void:
	if _hp_bar_data.is_empty():
		return
	var root: Node3D = _hp_bar_data["root"]
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam != null:
		root.global_basis = cam.global_basis


func _update_hp_bar() -> void:
	if _hp_bar_data.is_empty():
		return
	var fill: MeshInstance3D = _hp_bar_data["fill"]
	var width: float = float(_hp_bar_data["width"])
	var ratio: float = clampf(current_hp / maxf(1.0, max_hp), 0.0, 1.0)
	fill.scale.x = maxf(0.001, ratio)
	fill.position.x = -width * 0.5 * (1.0 - ratio)


func is_alive() -> bool:
	return not is_dead and current_hp > 0.0


func set_selected(selected: bool) -> void:
	is_selected = selected
	if _selection_ring != null:
		_selection_ring.visible = selected


func apply_slow(duration: float) -> void:
	slow_timer = maxf(slow_timer, duration)
	GameManager.request_floating_text(global_position + Vector3(0.0, 2.2, 0.0), "SLOWED", Color(0.45, 0.85, 1.0), 0.85)


func take_damage(amount: float, is_crit: bool = false, _source: String = "") -> void:
	if is_dead:
		return
	var final_dmg: float = maxf(1.0, amount)
	current_hp = maxf(0.0, current_hp - final_dmg)
	hit_flash_timer = 0.16
	_update_hp_bar()

	var color: Color = Color(1.0, 0.9, 0.25) if is_crit else Color(1.0, 1.0, 1.0)
	var label: String = "%d!" % int(round(final_dmg)) if is_crit else "%d" % int(round(final_dmg))
	var scale_mult: float = 1.32 if is_crit else 1.0
	GameManager.request_floating_text(global_position + Vector3(0.0, _get_hp_bar_height() + 0.1, 0.0), label, color, scale_mult)

	if GameManager.current_target == self:
		GameManager.target_changed.emit(self)

	if current_hp <= 0.0:
		_die()


func _die() -> void:
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	set_selected(false)
	if GameManager.current_target == self:
		GameManager.set_target(null)
	GameManager.add_rewards(exp_reward, gold_reward, enemy_name)
	GameManager.request_floating_text(global_position + Vector3(0.0, 2.3, 0.0), "+%d EXP  +%dG" % [exp_reward, gold_reward], Color(1.0, 0.84, 0.28), 0.95)
	died.emit(self)
	var tw := create_tween()
	tw.tween_property(visual_root, "scale", Vector3(0.05, 0.05, 0.05), 0.28)
	tw.tween_callback(queue_free)

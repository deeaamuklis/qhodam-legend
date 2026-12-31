extends Node3D
## Mystical Khodam spirit companion (Macan Putih / White Spirit Tiger orb form).
## Follows Arya, can be summoned/dismissed, orbits mystically, and fires spirit bolts.

@export var follow_distance: float = 2.1
@export var attack_range: float = 9.5
@export var attack_cooldown: float = 1.65
@export var spirit_damage_multiplier: float = 0.72

@onready var visual_root: Node3D = $VisualRoot

var is_summoned: bool = false
var _orbit_time: float = 0.0
var _attack_timer: float = 0.0
var _halo_ring: MeshInstance3D = null


func _ready() -> void:
	_build_spirit_visual()
	visible = false
	GameManager.set_khodam_active(false)


func _build_spirit_visual() -> void:
	for child in visual_root.get_children():
		child.queue_free()

	var spirit_mat := MeshBuilder.make_material(Color(0.55, 0.92, 1.0, 0.88), 0.2, 0.1, Color(0.28, 0.82, 1.0), 2.0, false, 0.88)
	var gold_mat := MeshBuilder.make_material(Color(1.0, 0.84, 0.35), 0.25, 0.4, Color(1.0, 0.75, 0.2), 1.4, true)
	var core_mat := MeshBuilder.make_material(Color(0.95, 1.0, 1.0), 0.1, 0.0, Color(0.55, 0.95, 1.0), 2.8, true)

	# Stylized hovering chibi spirit tiger / wisp body
	MeshBuilder.add_sphere(visual_root, 0.38, 0.68, Vector3(0.0, 0.0, 0.0), spirit_mat, 12, 8, "SpiritBody")
	# Tiger spirit ears
	MeshBuilder.add_box(visual_root, Vector3(0.14, 0.22, 0.1), Vector3(-0.2, 0.32, 0.0), spirit_mat, Vector3(0, 0, 22), "EarL")
	MeshBuilder.add_box(visual_root, Vector3(0.14, 0.22, 0.1), Vector3(0.2, 0.32, 0.0), spirit_mat, Vector3(0, 0, -22), "EarR")
	# Glowing eyes
	MeshBuilder.add_sphere(visual_root, 0.055, 0.1, Vector3(-0.12, 0.04, 0.32), core_mat, 8, 6, "EyeL")
	MeshBuilder.add_sphere(visual_root, 0.055, 0.1, Vector3(0.12, 0.04, 0.32), core_mat, 8, 6, "EyeR")
	# Spirit tail wisp
	MeshBuilder.add_cylinder(visual_root, 0.08, 0.02, 0.62, Vector3(0.0, -0.1, -0.45), spirit_mat, 8, Vector3(-68, 0, 0), "Tail")
	# Mystical golden halo ring
	_halo_ring = MeshBuilder.add_ring(visual_root, 0.56, 0.64, Vector3(0.0, 0.0, 0.0), gold_mat, "SpiritHalo")
	_halo_ring.rotation_degrees = Vector3(65, 0, 0)

	var light := OmniLight3D.new()
	light.light_color = Color(0.45, 0.88, 1.0)
	light.light_energy = 1.4
	light.omni_range = 4.2
	visual_root.add_child(light)


func toggle_summon() -> void:
	if is_summoned:
		dismiss()
	else:
		summon()


func summon() -> void:
	if not is_instance_valid(GameManager.player):
		return
	is_summoned = true
	global_position = GameManager.player.global_position + Vector3(-1.8, 1.6, 1.2)
	visible = true
	GameManager.set_khodam_active(true)
	SkillVFX.spawn_ring_wave(get_tree().current_scene, global_position - Vector3(0.0, 1.5, 0.0), 2.4, Color(0.4, 0.9, 1.0), 0.5)
	SkillVFX.spawn_burst_sphere(get_tree().current_scene, global_position, 1.2, Color(0.4, 0.9, 1.0), 0.35)
	GameManager.post_message("Khodam Macan Putih summoned!")


func dismiss() -> void:
	is_summoned = false
	SkillVFX.spawn_burst_sphere(get_tree().current_scene, global_position, 0.9, Color(0.4, 0.9, 1.0), 0.25)
	visible = false
	GameManager.set_khodam_active(false)
	GameManager.post_message("Khodam returned to the spirit realm.")


func _process(delta: float) -> void:
	if not is_summoned or not is_instance_valid(GameManager.player):
		return

	_orbit_time += delta * 2.2
	var hover_offset := Vector3(cos(_orbit_time) * follow_distance, 1.7 + sin(_orbit_time * 1.8) * 0.24, sin(_orbit_time) * follow_distance)
	var desired: Vector3 = GameManager.player.global_position + hover_offset
	global_position = global_position.lerp(desired, clampf(5.5 * delta, 0.0, 1.0))

	if _halo_ring != null:
		_halo_ring.rotation.y += delta * 2.4
		_halo_ring.rotation.z += delta * 1.1

	_attack_timer -= delta
	if _attack_timer <= 0.0:
		var enemy: Node3D = _find_target()
		if enemy != null:
			_fire_spirit_bolt(enemy)
			_attack_timer = attack_cooldown


func _find_target() -> Node3D:
	if is_instance_valid(GameManager.current_target) and GameManager.current_target.has_method("is_alive") and GameManager.current_target.is_alive():
		if global_position.distance_to(GameManager.current_target.global_position) <= attack_range:
			return GameManager.current_target
	var best: Node3D = null
	var best_d: float = attack_range
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
			continue
		var d: float = global_position.distance_to(enemy.global_position)
		if d < best_d:
			best_d = d
			best = enemy
	return best


func _fire_spirit_bolt(enemy: Node3D) -> void:
	var aim_pos: Vector3 = enemy.global_position + Vector3(0.0, 1.0, 0.0)
	var look_dir: Vector3 = aim_pos - global_position
	if look_dir.length_squared() > 0.01 and absf(look_dir.normalized().dot(Vector3.UP)) < 0.99:
		visual_root.look_at(aim_pos, Vector3.UP)
	var proj := Projectile.new()
	get_tree().current_scene.add_child(proj)
	proj.global_position = global_position
	proj.setup_visual(Color(0.38, 0.92, 1.0), 0.22, 2.5)
	proj.target_node = enemy
	proj.direction = (enemy.global_position - global_position).normalized()
	proj.speed = 16.5
	var dmg_info: Dictionary = GameManager.calculate_player_damage(spirit_damage_multiplier)
	proj.damage = float(dmg_info["damage"])
	proj.is_crit = bool(dmg_info["is_crit"])
	proj.source_name = "Khodam"

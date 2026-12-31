extends EnemyBase
## Mystical Spirit Monster (Buto/Wisp spirit) hovering above the ground.


func _init() -> void:
	enemy_name = "Spirit Monster"
	max_hp = 96.0
	attack_damage = 13.5
	move_speed = 3.1
	attack_range = 2.2
	attack_cooldown = 1.5
	exp_reward = 45
	gold_reward = 22


func _build_visual() -> void:
	var spirit_mat := MeshBuilder.make_material(Color(0.56, 0.25, 0.88, 0.88), 0.35, 0.1, Color(0.65, 0.25, 1.0), 1.3, false, 0.88)
	var core_mat := MeshBuilder.make_material(Color(0.92, 0.45, 1.0), 0.2, 0.0, Color(0.9, 0.35, 1.0), 2.0, true)
	var mask_mat := MeshBuilder.make_material(Color(0.95, 0.88, 0.72), 0.6, 0.1)

	# Floating ghostly body
	MeshBuilder.add_cylinder(visual_root, 0.38, 0.1, 1.05, Vector3(0.0, 1.0, 0.0), spirit_mat, 12)
	MeshBuilder.add_sphere(visual_root, 0.4, 0.78, Vector3(0.0, 1.55, 0.0), spirit_mat, 12, 8)
	# Floating mask face + glowing eyes
	MeshBuilder.add_box(visual_root, Vector3(0.46, 0.42, 0.12), Vector3(0.0, 1.52, 0.34), mask_mat)
	MeshBuilder.add_sphere(visual_root, 0.06, 0.1, Vector3(-0.12, 1.56, 0.42), core_mat, 8, 6)
	MeshBuilder.add_sphere(visual_root, 0.06, 0.1, Vector3(0.12, 1.56, 0.42), core_mat, 8, 6)
	# Mystical orbiting ring
	MeshBuilder.add_ring(visual_root, 0.56, 0.63, Vector3(0.0, 1.05, 0.0), core_mat)


func _update_idle_anim(delta: float) -> void:
	anim_time += delta * 3.4
	visual_root.position.y = 0.2 + sin(anim_time) * 0.18


func _update_walk_anim(delta: float) -> void:
	anim_time += delta * 5.0
	visual_root.position.y = 0.2 + sin(anim_time) * 0.18


func _get_hp_bar_height() -> float:
	return 2.45

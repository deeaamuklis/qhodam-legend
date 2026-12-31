extends EnemyBase
## Goblin raider enemy: small, fast, green chibi monster with wooden club.


func _init() -> void:
	enemy_name = "Goblin"
	max_hp = 58.0
	attack_damage = 8.5
	move_speed = 3.6
	attack_range = 1.7
	attack_cooldown = 1.15
	exp_reward = 24
	gold_reward = 16


func _build_visual() -> void:
	var skin_mat := MeshBuilder.make_material(Color(0.32, 0.68, 0.26), 0.75, 0.0)
	var cloth_mat := MeshBuilder.make_material(Color(0.46, 0.28, 0.14), 0.85, 0.0)
	var eye_mat := MeshBuilder.make_material(Color(1.0, 0.85, 0.15), 0.4, 0.0, Color(1.0, 0.7, 0.1), 1.3, true)
	var wood_mat := MeshBuilder.make_material(Color(0.38, 0.22, 0.1), 0.9, 0.0)

	# Short chibi legs
	MeshBuilder.add_capsule(visual_root, 0.1, 0.34, Vector3(-0.15, 0.22, 0.0), skin_mat)
	MeshBuilder.add_capsule(visual_root, 0.1, 0.34, Vector3(0.15, 0.22, 0.0), skin_mat)
	# Loincloth / vest
	MeshBuilder.add_box(visual_root, Vector3(0.52, 0.46, 0.38), Vector3(0.0, 0.62, 0.0), cloth_mat)
	# Big goblin head & pointy ears
	MeshBuilder.add_sphere(visual_root, 0.36, 0.62, Vector3(0.0, 1.12, 0.0), skin_mat, 12, 8)
	MeshBuilder.add_box(visual_root, Vector3(0.32, 0.1, 0.1), Vector3(-0.4, 1.14, 0.0), skin_mat, Vector3(0, 0, 22))
	MeshBuilder.add_box(visual_root, Vector3(0.32, 0.1, 0.1), Vector3(0.4, 1.14, 0.0), skin_mat, Vector3(0, 0, -22))
	MeshBuilder.add_sphere(visual_root, 0.055, 0.11, Vector3(-0.13, 1.14, 0.31), eye_mat, 8, 6)
	MeshBuilder.add_sphere(visual_root, 0.055, 0.11, Vector3(0.13, 1.14, 0.31), eye_mat, 8, 6)
	# Wooden club
	MeshBuilder.add_cylinder(visual_root, 0.11, 0.05, 0.68, Vector3(0.38, 0.72, 0.22), wood_mat, 8, Vector3(50, 0, -12))


func _get_hp_bar_height() -> float:
	return 1.85

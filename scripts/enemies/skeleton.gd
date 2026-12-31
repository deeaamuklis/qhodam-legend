extends EnemyBase
## Skeleton warrior enemy with procedural low-poly bones and ancient blade.


func _init() -> void:
	enemy_name = "Skeleton"
	max_hp = 80.0
	attack_damage = 11.0
	move_speed = 2.8
	attack_range = 1.95
	attack_cooldown = 1.35
	exp_reward = 32
	gold_reward = 14


func _build_visual() -> void:
	var bone_mat := MeshBuilder.make_material(Color(0.88, 0.85, 0.76), 0.82, 0.0)
	var dark_mat := MeshBuilder.make_material(Color(0.14, 0.14, 0.18), 0.8, 0.05)
	var eye_mat := MeshBuilder.make_material(Color(0.95, 0.25, 0.2), 0.4, 0.0, Color(1.0, 0.2, 0.15), 1.6, true)
	var rusty_mat := MeshBuilder.make_material(Color(0.55, 0.48, 0.44), 0.5, 0.6)

	# Legs
	MeshBuilder.add_cylinder(visual_root, 0.09, 0.09, 0.52, Vector3(-0.16, 0.26, 0.0), bone_mat)
	MeshBuilder.add_cylinder(visual_root, 0.09, 0.09, 0.52, Vector3(0.16, 0.26, 0.0), bone_mat)
	# Ribcage torso
	MeshBuilder.add_box(visual_root, Vector3(0.52, 0.56, 0.34), Vector3(0.0, 0.82, 0.0), bone_mat)
	MeshBuilder.add_box(visual_root, Vector3(0.4, 0.1, 0.36), Vector3(0.0, 0.88, 0.0), dark_mat)
	MeshBuilder.add_box(visual_root, Vector3(0.4, 0.1, 0.36), Vector3(0.0, 0.72, 0.0), dark_mat)
	# Skull head
	MeshBuilder.add_sphere(visual_root, 0.36, 0.66, Vector3(0.0, 1.4, 0.0), bone_mat, 12, 8)
	MeshBuilder.add_sphere(visual_root, 0.06, 0.12, Vector3(-0.12, 1.42, 0.3), eye_mat, 8, 6)
	MeshBuilder.add_sphere(visual_root, 0.06, 0.12, Vector3(0.12, 1.42, 0.3), eye_mat, 8, 6)
	# Ancient curved blade
	MeshBuilder.add_box(visual_root, Vector3(0.08, 0.75, 0.04), Vector3(0.42, 0.92, 0.22), rusty_mat, Vector3(45, 0, -10))


func _get_hp_bar_height() -> float:
	return 2.15

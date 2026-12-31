extends Node3D
## Procedural Majapahit village arena featuring:
## - Terracotta red brick buildings & Candi Bentar split gate
## - Ancient stepped Candi temple sanctuary
## - Stone path crossway leading to the Dungeon Entrance
## - Tropical trees, flickering torches, perimeter walls
## - Interactive Resi NPC and enemy spawn markers.

var spawn_points: Array[Vector3] = []
var dungeon_portal_pos: Vector3 = Vector3(0.0, 0.0, -17.5)


func _ready() -> void:
	spawn_points = [
		Vector3(-9.5, 0.0, -9.5),
		Vector3(9.5, 0.0, -9.5),
		Vector3(-12.0, 0.0, -1.5),
		Vector3(12.0, 0.0, -1.5),
		Vector3(-7.0, 0.0, -13.5),
		Vector3(7.0, 0.0, -13.5),
	]
	_build_ground_and_paths()
	_build_perimeter_walls()
	_build_ancient_temple()
	_build_red_brick_buildings()
	_build_dungeon_entrance()
	_build_trees()
	_build_torches()
	_build_npc()


func _add_static_box(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, layer: int = GameManager.COLLISION_WORLD) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = layer
	body.collision_mask = GameManager.COLLISION_PLAYER | GameManager.COLLISION_ENEMY
	body.position = pos
	body.rotation_degrees = rot_deg
	add_child(body)

	var col := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	col.shape = box_shape
	body.add_child(col)

	MeshBuilder.add_box(body, size, Vector3.ZERO, mat)
	return body


func _build_ground_and_paths() -> void:
	var grass_mat := MeshBuilder.make_material(Color(0.28, 0.48, 0.24), 0.92, 0.0)
	var stone_mat := MeshBuilder.make_material(Color(0.56, 0.52, 0.46), 0.88, 0.02)
	var warm_stone_mat := MeshBuilder.make_material(Color(0.64, 0.58, 0.49), 0.86, 0.02)

	# Main grass ground plane with CollisionShape3D on Ground layer
	var ground := StaticBody3D.new()
	ground.name = "Ground"
	ground.collision_layer = GameManager.COLLISION_GROUND
	ground.collision_mask = 0
	ground.add_to_group("ground")
	add_child(ground)

	var col := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(48.0, 1.0, 48.0)
	col.shape = box_shape
	col.position = Vector3(0.0, -0.5, 0.0)
	ground.add_child(col)

	MeshBuilder.add_box(ground, Vector3(48.0, 1.0, 48.0), Vector3(0.0, -0.5, 0.0), grass_mat, Vector3.ZERO, "GrassFloor")

	# Central plaza & stone paths (visual only, flush slightly above grass)
	MeshBuilder.add_cylinder(self, 5.2, 5.4, 0.08, Vector3(0.0, 0.04, 1.0), warm_stone_mat, 16, Vector3.ZERO, "CentralPlaza")
	MeshBuilder.add_box(self, Vector3(4.2, 0.07, 34.0), Vector3(0.0, 0.035, -1.0), stone_mat, Vector3.ZERO, "PathNorthSouth")
	MeshBuilder.add_box(self, Vector3(28.0, 0.07, 3.6), Vector3(0.0, 0.035, 1.0), stone_mat, Vector3.ZERO, "PathEastWest")


func _build_perimeter_walls() -> void:
	var brick_mat := MeshBuilder.make_material(Color(0.68, 0.27, 0.18), 0.86, 0.02)
	var cap_mat := MeshBuilder.make_material(Color(0.52, 0.21, 0.14), 0.88, 0.02)

	# Low terracotta walls around the 44x44 village arena
	_add_static_box(Vector3(44.0, 2.0, 1.2), Vector3(0.0, 1.0, 22.0), brick_mat)
	_add_static_box(Vector3(44.0, 2.0, 1.2), Vector3(0.0, 1.0, -22.0), brick_mat)
	_add_static_box(Vector3(1.2, 2.0, 44.0), Vector3(-22.0, 1.0, 0.0), brick_mat)
	_add_static_box(Vector3(1.2, 2.0, 44.0), Vector3(22.0, 1.0, 0.0), brick_mat)

	# Decorative wall caps
	MeshBuilder.add_box(self, Vector3(44.4, 0.35, 1.5), Vector3(0.0, 2.1, 22.0), cap_mat)
	MeshBuilder.add_box(self, Vector3(44.4, 0.35, 1.5), Vector3(0.0, 2.1, -22.0), cap_mat)
	MeshBuilder.add_box(self, Vector3(1.5, 0.35, 44.4), Vector3(-22.0, 2.1, 0.0), cap_mat)
	MeshBuilder.add_box(self, Vector3(1.5, 0.35, 44.4), Vector3(22.0, 2.1, 0.0), cap_mat)


func _build_ancient_temple() -> void:
	# Ancient Javanese stepped Candi temple on the West Sanctuary side
	var stone_mat := MeshBuilder.make_material(Color(0.36, 0.34, 0.33), 0.9, 0.04)
	var moss_mat := MeshBuilder.make_material(Color(0.28, 0.38, 0.24), 0.92, 0.0)
	var gold_mat := MeshBuilder.make_material(Color(0.92, 0.72, 0.24), 0.45, 0.48)

	var base_pos := Vector3(-14.5, 0.0, 11.5)
	_add_static_box(Vector3(6.8, 1.0, 6.8), base_pos + Vector3(0.0, 0.5, 0.0), stone_mat)
	MeshBuilder.add_box(self, Vector3(5.2, 1.2, 5.2), base_pos + Vector3(0.0, 1.6, 0.0), stone_mat)
	MeshBuilder.add_box(self, Vector3(3.8, 1.5, 3.8), base_pos + Vector3(0.0, 2.95, 0.0), stone_mat)
	MeshBuilder.add_box(self, Vector3(2.6, 1.2, 2.6), base_pos + Vector3(0.0, 4.3, 0.0), stone_mat)
	MeshBuilder.add_box(self, Vector3(1.5, 1.2, 1.5), base_pos + Vector3(0.0, 5.5, 0.0), stone_mat)
	MeshBuilder.add_cylinder(self, 0.12, 0.55, 1.35, base_pos + Vector3(0.0, 6.75, 0.0), gold_mat, 8)
	# Mossy trim details
	MeshBuilder.add_box(self, Vector3(5.4, 0.22, 5.4), base_pos + Vector3(0.0, 2.2, 0.0), moss_mat)
	# Temple stairs facing plaza
	MeshBuilder.add_box(self, Vector3(2.2, 0.45, 1.4), base_pos + Vector3(3.6, 0.22, 0.0), stone_mat)


func _build_red_brick_buildings() -> void:
	var brick_mat := MeshBuilder.make_material(Color(0.72, 0.28, 0.17), 0.86, 0.02)
	var roof_mat := MeshBuilder.make_material(Color(0.45, 0.2, 0.12), 0.88, 0.02)
	var wood_mat := MeshBuilder.make_material(Color(0.36, 0.22, 0.12), 0.88, 0.0)
	var gold_mat := MeshBuilder.make_material(Color(0.92, 0.72, 0.22), 0.42, 0.42)

	# East Majapahit Pendopo House 1
	var h1 := Vector3(14.5, 0.0, 10.5)
	_add_static_box(Vector3(6.2, 0.7, 5.0), h1 + Vector3(0.0, 0.35, 0.0), brick_mat)
	MeshBuilder.add_cylinder(self, 0.18, 0.18, 2.8, h1 + Vector3(-2.4, 2.1, -1.8), wood_mat)
	MeshBuilder.add_cylinder(self, 0.18, 0.18, 2.8, h1 + Vector3(2.4, 2.1, -1.8), wood_mat)
	MeshBuilder.add_cylinder(self, 0.18, 0.18, 2.8, h1 + Vector3(-2.4, 2.1, 1.8), wood_mat)
	MeshBuilder.add_cylinder(self, 0.18, 0.18, 2.8, h1 + Vector3(2.4, 2.1, 1.8), wood_mat)
	MeshBuilder.add_cylinder(self, 0.6, 4.4, 2.1, h1 + Vector3(0.0, 4.2, 0.0), roof_mat, 4, Vector3(0, 45, 0))
	MeshBuilder.add_sphere(self, 0.25, 0.5, h1 + Vector3(0.0, 5.35, 0.0), gold_mat, 8, 6)

	# West Red Brick Gatehouse / Building 2
	var h2 := Vector3(-15.5, 0.0, -14.5)
	_add_static_box(Vector3(5.4, 3.2, 4.2), h2 + Vector3(0.0, 1.6, 0.0), brick_mat)
	MeshBuilder.add_cylinder(self, 0.4, 4.0, 1.8, h2 + Vector3(0.0, 4.0, 0.0), roof_mat, 4, Vector3(0, 45, 0))

	# East Red Brick Tower / Building 3
	var h3 := Vector3(15.5, 0.0, -14.5)
	_add_static_box(Vector3(4.8, 3.8, 4.4), h3 + Vector3(0.0, 1.9, 0.0), brick_mat)
	MeshBuilder.add_cylinder(self, 0.35, 3.6, 1.9, h3 + Vector3(0.0, 4.7, 0.0), roof_mat, 4, Vector3(0, 45, 0))

	# Candi Bentar (Classic Majapahit Split Gate) framing the southern entrance
	_add_static_box(Vector3(2.0, 4.2, 2.0), Vector3(-4.0, 2.1, 13.0), brick_mat)
	MeshBuilder.add_box(self, Vector3(1.5, 1.8, 1.5), Vector3(-4.0, 4.8, 13.0), brick_mat)
	_add_static_box(Vector3(2.0, 4.2, 2.0), Vector3(4.0, 2.1, 13.0), brick_mat)
	MeshBuilder.add_box(self, Vector3(1.5, 1.8, 1.5), Vector3(4.0, 4.8, 13.0), brick_mat)


func _build_dungeon_entrance() -> void:
	# Mystical Dungeon Portal Gate at the northern edge
	var stone_mat := MeshBuilder.make_material(Color(0.28, 0.25, 0.3), 0.9, 0.06)
	var portal_mat := MeshBuilder.make_material(Color(0.45, 0.18, 0.85, 0.82), 0.2, 0.0, Color(0.55, 0.22, 1.0), 2.4, true, 0.82)

	var p := dungeon_portal_pos
	_add_static_box(Vector3(1.8, 5.2, 1.8), p + Vector3(-2.6, 2.6, 0.0), stone_mat)
	_add_static_box(Vector3(1.8, 5.2, 1.8), p + Vector3(2.6, 2.6, 0.0), stone_mat)
	MeshBuilder.add_box(self, Vector3(7.4, 1.4, 2.2), p + Vector3(0.0, 5.6, 0.0), stone_mat)
	# Glowing portal surface
	MeshBuilder.add_box(self, Vector3(3.6, 4.6, 0.22), p + Vector3(0.0, 2.3, 0.0), portal_mat)

	var light := OmniLight3D.new()
	light.position = p + Vector3(0.0, 2.5, 1.4)
	light.light_color = Color(0.68, 0.35, 1.0)
	light.light_energy = 2.0
	light.omni_range = 8.5
	add_child(light)


func _build_trees() -> void:
	var trunk_mat := MeshBuilder.make_material(Color(0.38, 0.24, 0.14), 0.9, 0.0)
	var leaf_dark := MeshBuilder.make_material(Color(0.18, 0.44, 0.2), 0.85, 0.0)
	var leaf_light := MeshBuilder.make_material(Color(0.28, 0.58, 0.24), 0.82, 0.0)

	var tree_positions: Array[Vector3] = [
		Vector3(-17.5, 0.0, 2.0),
		Vector3(17.5, 0.0, 2.0),
		Vector3(-18.5, 0.0, -7.5),
		Vector3(18.5, 0.0, -7.5),
		Vector3(-9.5, 0.0, 17.5),
		Vector3(9.5, 0.0, 17.5),
	]
	for tp in tree_positions:
		var tree := Node3D.new()
		tree.position = tp
		add_child(tree)
		MeshBuilder.add_cylinder(tree, 0.28, 0.42, 2.8, Vector3(0.0, 1.4, 0.0), trunk_mat)
		MeshBuilder.add_sphere(tree, 1.65, 2.4, Vector3(0.0, 3.2, 0.0), leaf_dark, 10, 7)
		MeshBuilder.add_sphere(tree, 1.15, 1.8, Vector3(0.55, 3.85, -0.35), leaf_light, 10, 6)
		MeshBuilder.add_sphere(tree, 1.05, 1.6, Vector3(-0.5, 3.6, 0.45), leaf_light, 10, 6)


func _build_torches() -> void:
	var pole_mat := MeshBuilder.make_material(Color(0.32, 0.2, 0.12), 0.88, 0.0)
	var flame_mat := MeshBuilder.make_material(Color(1.0, 0.62, 0.16), 0.2, 0.0, Color(1.0, 0.52, 0.1), 2.8, true)

	var positions: Array[Vector3] = [
		Vector3(-2.8, 0.0, 6.2),
		Vector3(2.8, 0.0, 6.2),
		Vector3(-2.8, 0.0, -5.0),
		Vector3(2.8, 0.0, -5.0),
		Vector3(-5.2, 0.0, -15.5),
		Vector3(5.2, 0.0, -15.5),
	]
	for pos in positions:
		var torch := Node3D.new()
		torch.position = pos
		add_child(torch)
		MeshBuilder.add_cylinder(torch, 0.1, 0.14, 2.0, Vector3(0.0, 1.0, 0.0), pole_mat, 8)
		var flame := MeshBuilder.add_sphere(torch, 0.24, 0.46, Vector3(0.0, 2.22, 0.0), flame_mat, 8, 6, "Flame")

		var light := OmniLight3D.new()
		light.position = Vector3(0.0, 2.45, 0.0)
		light.light_color = Color(1.0, 0.68, 0.3)
		light.light_energy = 1.65
		light.omni_range = 7.2
		torch.add_child(light)

		var flicker := TorchFlicker.new()
		torch.add_child(flicker)
		flicker.setup(light, flame)


func _build_npc() -> void:
	var sage := NpcSage.new()
	sage.name = "ResiElder"
	sage.position = Vector3(-5.6, 0.0, 5.2)
	add_child(sage)

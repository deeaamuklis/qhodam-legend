class_name SkillVFX
extends RefCounted
## Lightweight procedural 3D VFX factory tailored for Mobile renderer performance.


static func spawn_ring_wave(parent: Node, pos: Vector3, max_radius: float, color: Color, duration: float = 0.45) -> void:
	if parent == null:
		return
	var ring := Node3D.new()
	ring.position = Vector3(pos.x, 0.15, pos.z)
	parent.add_child(ring)

	var mat := MeshBuilder.make_material(Color(color.r, color.g, color.b, 0.85), 0.2, 0.0, color, 2.2, true, 0.85)
	MeshBuilder.add_ring(ring, 0.72, 1.0, Vector3.ZERO, mat)
	ring.scale = Vector3(0.3, 1.0, 0.3)

	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(max_radius, 1.0, max_radius), duration)
	tw.tween_property(mat, "albedo_color:a", 0.0, duration)
	tw.chain().tween_callback(ring.queue_free)


static func spawn_burst_sphere(parent: Node, pos: Vector3, max_radius: float, color: Color, duration: float = 0.35) -> void:
	if parent == null:
		return
	var mat := MeshBuilder.make_material(Color(color.r, color.g, color.b, 0.78), 0.2, 0.0, color, 2.5, true, 0.78)
	var mesh_inst := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 10
	sphere.rings = 6
	mesh_inst.mesh = sphere
	mesh_inst.material_override = mat
	mesh_inst.position = pos
	mesh_inst.scale = Vector3(0.25, 0.25, 0.25)
	mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_inst)

	var target_scale: float = max_radius * 2.0
	var tw := mesh_inst.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mesh_inst, "scale", Vector3(target_scale, target_scale, target_scale), duration)
	tw.tween_property(mat, "albedo_color:a", 0.0, duration)
	tw.chain().tween_callback(mesh_inst.queue_free)


static func spawn_heal_aura(parent: Node, pos: Vector3, duration: float = 0.7) -> void:
	if parent == null:
		return
	var root := Node3D.new()
	root.position = Vector3(pos.x, 0.12, pos.z)
	parent.add_child(root)

	var mat := MeshBuilder.make_material(Color(0.32, 1.0, 0.58, 0.65), 0.2, 0.0, Color(0.25, 1.0, 0.5), 2.0, true, 0.65)
	MeshBuilder.add_cylinder(root, 1.25, 1.0, 2.6, Vector3(0.0, 1.3, 0.0), mat, 14)

	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(root, "scale", Vector3(1.35, 1.15, 1.35), duration)
	tw.tween_property(mat, "albedo_color:a", 0.0, duration)
	tw.chain().tween_callback(root.queue_free)


static func spawn_meteor(parent: Node, impact_pos: Vector3, radius: float, on_impact: Callable) -> void:
	if parent == null:
		on_impact.call()
		return
	# Ground telegraph warning ring
	spawn_ring_wave(parent, impact_pos, radius, Color(1.0, 0.35, 0.1), 0.55)

	var meteor := Node3D.new()
	meteor.position = impact_pos + Vector3(2.8, 12.0, -2.2)
	parent.add_child(meteor)

	var rock_mat := MeshBuilder.make_material(Color(0.32, 0.16, 0.12), 0.8, 0.1, Color(1.0, 0.32, 0.06), 1.8)
	var glow_mat := MeshBuilder.make_material(Color(1.0, 0.5, 0.12, 0.72), 0.2, 0.0, Color(1.0, 0.42, 0.08), 2.5, true, 0.72)
	MeshBuilder.add_sphere(meteor, 0.85, 1.6, Vector3.ZERO, rock_mat, 10, 6)
	MeshBuilder.add_sphere(meteor, 1.05, 2.0, Vector3.ZERO, glow_mat, 10, 6)

	var tw := meteor.create_tween()
	tw.tween_property(meteor, "position", impact_pos + Vector3(0.0, 0.6, 0.0), 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		spawn_burst_sphere(parent, impact_pos + Vector3(0.0, 0.8, 0.0), radius, Color(1.0, 0.38, 0.08), 0.45)
		spawn_ring_wave(parent, impact_pos, radius * 1.15, Color(1.0, 0.65, 0.18), 0.45)
		on_impact.call()
		meteor.queue_free()
	)


static func spawn_move_marker(parent: Node, pos: Vector3) -> void:
	if parent == null:
		return
	var ring := Node3D.new()
	ring.position = Vector3(pos.x, 0.07, pos.z)
	parent.add_child(ring)
	var mat := MeshBuilder.make_material(Color(0.35, 0.95, 1.0, 0.85), 0.2, 0.0, Color(0.25, 0.85, 1.0), 1.8, true, 0.85)
	MeshBuilder.add_ring(ring, 0.25, 0.42, Vector3.ZERO, mat)
	ring.scale = Vector3(1.2, 1.0, 1.2)
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(0.25, 1.0, 0.25), 0.38)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.38)
	tw.chain().tween_callback(ring.queue_free)

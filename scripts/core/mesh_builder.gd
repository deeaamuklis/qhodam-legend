class_name MeshBuilder
extends RefCounted
## Procedural low-poly 3D mesh and material helper for stylized chibi fantasy assets.


static func make_material(
	color: Color,
	roughness: float = 0.72,
	metallic: float = 0.05,
	emission_color: Color = Color.BLACK,
	emission_energy: float = 0.0,
	unshaded: bool = false,
	transparency_alpha: float = 1.0
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, transparency_alpha)
	mat.roughness = roughness
	mat.metallic = metallic
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission_color
		mat.emission_energy_multiplier = emission_energy
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if transparency_alpha < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


static func add_box(
	parent: Node3D,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	node_name: String = "Box"
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func add_sphere(
	parent: Node3D,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	radial_segments: int = 12,
	rings: int = 8,
	node_name: String = "Sphere"
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	mesh.rings = rings
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


static func add_cylinder(
	parent: Node3D,
	top_radius: float,
	bottom_radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	radial_segments: int = 10,
	rot_deg: Vector3 = Vector3.ZERO,
	node_name: String = "Cylinder"
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = radial_segments
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func add_capsule(
	parent: Node3D,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	node_name: String = "Capsule"
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 4
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func add_ring(
	parent: Node3D,
	inner_radius: float,
	outer_radius: float,
	pos: Vector3,
	mat: Material,
	node_name: String = "Ring"
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = 24
	mesh.ring_segments = 8
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func build_overhead_bar(parent: Node3D, y_offset: float, width: float = 1.25, height: float = 0.14) -> Dictionary:
	var root := Node3D.new()
	root.name = "HealthBar3D"
	root.position = Vector3(0.0, y_offset, 0.0)
	parent.add_child(root)

	var bg_mat := make_material(Color(0.08, 0.08, 0.1, 0.92), 1.0, 0.0, Color.BLACK, 0.0, true, 0.88)
	var bg := MeshInstance3D.new()
	var bg_mesh := QuadMesh.new()
	bg_mesh.size = Vector2(width + 0.08, height + 0.06)
	bg.mesh = bg_mesh
	bg.material_override = bg_mat
	bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bg)

	var fill_mat := make_material(Color(0.92, 0.25, 0.22), 1.0, 0.0, Color.BLACK, 0.0, true)
	var fill := MeshInstance3D.new()
	var fill_mesh := QuadMesh.new()
	fill_mesh.size = Vector2(width, height)
	fill.mesh = fill_mesh
	fill.material_override = fill_mat
	fill.position = Vector3(0.0, 0.0, 0.01)
	fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fill)

	return {"root": root, "fill": fill, "fill_mat": fill_mat, "width": width}

extends Camera3D
## Isometric orthographic 3D camera (~45 degree tilt) following Arya smoothly
## and providing touch/mouse raycasting into the 3D world.

@export var target_path: NodePath
@export var ortho_size: float = 16.5
@export var follow_speed: float = 6.5
@export var camera_offset: Vector3 = Vector3(14.0, 14.5, 14.0)

var target_node: Node3D = null


func _ready() -> void:
	projection = Camera3D.PROJECTION_ORTHOGONAL
	size = ortho_size
	near = 0.1
	far = 140.0
	if not target_path.is_empty():
		target_node = get_node_or_null(target_path) as Node3D
	_snap_to_target()


func _snap_to_target() -> void:
	var focus: Node3D = _resolve_target()
	if focus == null:
		return
	global_position = focus.global_position + camera_offset
	look_at(focus.global_position + Vector3(0.0, 0.8, 0.0), Vector3.UP)


func _process(delta: float) -> void:
	var focus: Node3D = _resolve_target()
	if focus == null:
		return
	var desired: Vector3 = focus.global_position + camera_offset
	global_position = global_position.lerp(desired, clampf(follow_speed * delta, 0.0, 1.0))
	look_at(focus.global_position + Vector3(0.0, 0.8, 0.0), Vector3.UP)


func _resolve_target() -> Node3D:
	if is_instance_valid(target_node):
		return target_node
	if is_instance_valid(GameManager.player):
		target_node = GameManager.player
		return target_node
	return null


func raycast_from_screen(screen_pos: Vector2, collision_mask: int = 0xFFFFFFFF) -> Dictionary:
	var from: Vector3 = project_ray_origin(screen_pos)
	var dir: Vector3 = project_ray_normal(screen_pos)
	var to: Vector3 = from + dir * 120.0
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space_state == null:
		return {}
	var query := PhysicsRayQueryParameters3D.create(from, to, collision_mask)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	return space_state.intersect_ray(query)

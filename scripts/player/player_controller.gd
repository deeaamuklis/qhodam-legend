extends CharacterBody3D
## Playable hero: Arya, a chibi Javanese warrior wielding a sacred keris.
## Supports tap-to-move via NavigationAgent3D (with safe direct steering fallback),
## enemy targeting, auto-attack, procedural idle/walk/attack animations, and skill hooks.

signal destination_marker_requested(world_pos: Vector3)

@export var attack_range: float = 2.15
@export var arena_limit: float = 20.5

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var visual_root: Node3D = $VisualRoot

var target_position: Vector3 = Vector3.ZERO
var has_move_destination: bool = false
var attack_cooldown_timer: float = 0.0
var anim_time: float = 0.0
var attack_anim_timer: float = 0.0
var dash_timer: float = 0.0
var dash_velocity: Vector3 = Vector3.ZERO
var spin_timer: float = 0.0
var hurt_flash_timer: float = 0.0
var respawn_position: Vector3 = Vector3(0.0, 0.0, 5.0)
var is_dead: bool = false

var _left_arm: Node3D = null
var _right_arm: Node3D = null
var _left_leg: Node3D = null
var _right_leg: Node3D = null
var _body_pivot: Node3D = null
var _selection_ring: MeshInstance3D = null
var _keris_mat: StandardMaterial3D = null


func _ready() -> void:
	collision_layer = GameManager.COLLISION_PLAYER
	collision_mask = GameManager.COLLISION_WORLD | GameManager.COLLISION_ENEMY | GameManager.COLLISION_NPC
	add_to_group("player")
	GameManager.player = self
	respawn_position = global_position
	target_position = global_position

	if nav_agent != null:
		nav_agent.path_desired_distance = 0.45
		nav_agent.target_desired_distance = 0.45
		nav_agent.avoidance_enabled = false

	_build_arya_mesh()
	GameManager.player_died.connect(_on_player_died)


func _build_arya_mesh() -> void:
	for child in visual_root.get_children():
		child.queue_free()

	_body_pivot = Node3D.new()
	_body_pivot.name = "BodyPivot"
	visual_root.add_child(_body_pivot)

	var skin_mat := MeshBuilder.make_material(Color(0.82, 0.62, 0.45), 0.72, 0.0)
	var black_cloth_mat := MeshBuilder.make_material(Color(0.11, 0.11, 0.14), 0.85, 0.05)
	var dark_trim_mat := MeshBuilder.make_material(Color(0.18, 0.16, 0.2), 0.8, 0.08)
	var batik_sash_mat := MeshBuilder.make_material(Color(0.68, 0.36, 0.12), 0.78, 0.06)
	var batik_gold_mat := MeshBuilder.make_material(Color(0.92, 0.72, 0.22), 0.45, 0.48)
	var blangkon_mat := MeshBuilder.make_material(Color(0.32, 0.18, 0.09), 0.82, 0.04)
	var eye_mat := MeshBuilder.make_material(Color(0.08, 0.06, 0.06), 0.3, 0.0)
	var hair_mat := MeshBuilder.make_material(Color(0.1, 0.08, 0.08), 0.8, 0.0)
	_keris_mat = MeshBuilder.make_material(Color(0.76, 0.84, 0.92), 0.28, 0.75, Color(0.28, 0.72, 1.0), 0.45)

	# Ground aura ring under Arya
	var ring_mat := MeshBuilder.make_material(Color(0.35, 0.85, 1.0, 0.45), 1.0, 0.0, Color(0.25, 0.75, 1.0), 0.8, true, 0.38)
	_selection_ring = MeshBuilder.add_ring(visual_root, 0.56, 0.68, Vector3(0.0, 0.04, 0.0), ring_mat, "HeroRing")

	# Legs (Chibi short legs in black pants)
	_left_leg = Node3D.new()
	_left_leg.position = Vector3(-0.19, 0.48, 0.0)
	_body_pivot.add_child(_left_leg)
	MeshBuilder.add_capsule(_left_leg, 0.13, 0.44, Vector3(0.0, -0.22, 0.0), black_cloth_mat, Vector3.ZERO, "LeftLeg")
	MeshBuilder.add_box(_left_leg, Vector3(0.22, 0.14, 0.3), Vector3(0.0, -0.42, 0.06), blangkon_mat, Vector3.ZERO, "LeftBoot")

	_right_leg = Node3D.new()
	_right_leg.position = Vector3(0.19, 0.48, 0.0)
	_body_pivot.add_child(_right_leg)
	MeshBuilder.add_capsule(_right_leg, 0.13, 0.44, Vector3(0.0, -0.22, 0.0), black_cloth_mat, Vector3.ZERO, "RightLeg")
	MeshBuilder.add_box(_right_leg, Vector3(0.22, 0.14, 0.3), Vector3(0.0, -0.42, 0.06), blangkon_mat, Vector3.ZERO, "RightBoot")

	# Torso (Black Javanese warrior surjan outfit)
	MeshBuilder.add_box(_body_pivot, Vector3(0.68, 0.66, 0.44), Vector3(0.0, 0.82, 0.0), black_cloth_mat, Vector3.ZERO, "Torso")
	# Gold chest trim
	MeshBuilder.add_box(_body_pivot, Vector3(0.12, 0.56, 0.46), Vector3(0.0, 0.83, 0.0), batik_gold_mat, Vector3.ZERO, "ChestTrim")
	# Shoulder pads
	MeshBuilder.add_sphere(_body_pivot, 0.18, 0.22, Vector3(-0.38, 1.06, 0.0), dark_trim_mat, 8, 6, "ShoulderL")
	MeshBuilder.add_sphere(_body_pivot, 0.18, 0.22, Vector3(0.38, 1.06, 0.0), dark_trim_mat, 8, 6, "ShoulderR")

	# Batik Waist Sash (jarik + draped tails)
	MeshBuilder.add_box(_body_pivot, Vector3(0.74, 0.22, 0.5), Vector3(0.0, 0.55, 0.0), batik_sash_mat, Vector3.ZERO, "BatikBelt")
	MeshBuilder.add_box(_body_pivot, Vector3(0.76, 0.06, 0.52), Vector3(0.0, 0.63, 0.0), batik_gold_mat, Vector3.ZERO, "BatikGoldTrim")
	MeshBuilder.add_box(_body_pivot, Vector3(0.22, 0.34, 0.06), Vector3(-0.12, 0.36, 0.25), batik_sash_mat, Vector3(8, 0, -10), "SashTailL")
	MeshBuilder.add_box(_body_pivot, Vector3(0.22, 0.28, 0.06), Vector3(0.14, 0.38, 0.24), batik_gold_mat, Vector3(10, 0, 12), "SashTailR")

	# Chibi Head (slightly oversized for cute heroic silhouette)
	MeshBuilder.add_sphere(_body_pivot, 0.42, 0.78, Vector3(0.0, 1.52, 0.0), skin_mat, 14, 10, "Head")
	# Eyes (facing +Z forward)
	MeshBuilder.add_sphere(_body_pivot, 0.055, 0.12, Vector3(-0.14, 1.52, 0.36), eye_mat, 8, 6, "EyeL")
	MeshBuilder.add_sphere(_body_pivot, 0.055, 0.12, Vector3(0.14, 1.52, 0.36), eye_mat, 8, 6, "EyeR")
	# Determined eyebrows
	MeshBuilder.add_box(_body_pivot, Vector3(0.14, 0.035, 0.04), Vector3(-0.14, 1.62, 0.36), hair_mat, Vector3(0, 0, -12), "BrowL")
	MeshBuilder.add_box(_body_pivot, Vector3(0.14, 0.035, 0.04), Vector3(0.14, 1.62, 0.36), hair_mat, Vector3(0, 0, 12), "BrowR")

	# Blangkon (Traditional Javanese warrior headdress)
	MeshBuilder.add_cylinder(_body_pivot, 0.41, 0.45, 0.24, Vector3(0.0, 1.78, -0.02), blangkon_mat, 14, Vector3(-5, 0, 0), "BlangkonCrown")
	MeshBuilder.add_cylinder(_body_pivot, 0.46, 0.47, 0.08, Vector3(0.0, 1.68, -0.01), batik_sash_mat, 14, Vector3(-5, 0, 0), "BlangkonBand")
	# Signature blangkon mondolan / knot at the back
	MeshBuilder.add_sphere(_body_pivot, 0.14, 0.24, Vector3(0.0, 1.73, -0.43), blangkon_mat, 8, 6, "BlangkonKnot")
	# Small golden crest ornament at front
	MeshBuilder.add_box(_body_pivot, Vector3(0.12, 0.14, 0.05), Vector3(0.0, 1.78, 0.41), batik_gold_mat, Vector3(0, 0, 45), "BlangkonCrest")

	# Left Arm
	_left_arm = Node3D.new()
	_left_arm.position = Vector3(-0.44, 1.04, 0.0)
	_body_pivot.add_child(_left_arm)
	MeshBuilder.add_capsule(_left_arm, 0.11, 0.44, Vector3(0.0, -0.18, 0.0), black_cloth_mat, Vector3.ZERO, "LeftArm")
	MeshBuilder.add_sphere(_left_arm, 0.1, 0.18, Vector3(0.0, -0.38, 0.0), skin_mat, 8, 6, "LeftHand")

	# Right Arm + Sacred Keris
	_right_arm = Node3D.new()
	_right_arm.position = Vector3(0.44, 1.04, 0.0)
	_body_pivot.add_child(_right_arm)
	MeshBuilder.add_capsule(_right_arm, 0.11, 0.44, Vector3(0.0, -0.18, 0.0), black_cloth_mat, Vector3.ZERO, "RightArm")
	MeshBuilder.add_sphere(_right_arm, 0.1, 0.18, Vector3(0.0, -0.38, 0.0), skin_mat, 8, 6, "RightHand")

	# Keris (Golden hilt + curved wavy blade built from 3 angled segments)
	var keris_root := Node3D.new()
	keris_root.name = "Keris"
	keris_root.position = Vector3(0.02, -0.38, 0.12)
	keris_root.rotation_degrees = Vector3(68, 0, 0)
	_right_arm.add_child(keris_root)
	MeshBuilder.add_cylinder(keris_root, 0.055, 0.055, 0.2, Vector3(0.0, 0.0, 0.0), batik_gold_mat, 8, Vector3.ZERO, "KerisHilt")
	MeshBuilder.add_box(keris_root, Vector3(0.24, 0.05, 0.09), Vector3(0.0, 0.12, 0.0), batik_gold_mat, Vector3.ZERO, "KerisGuard")
	MeshBuilder.add_box(keris_root, Vector3(0.075, 0.34, 0.028), Vector3(0.02, 0.3, 0.0), _keris_mat, Vector3(0, 0, -10), "KerisWave1")
	MeshBuilder.add_box(keris_root, Vector3(0.065, 0.32, 0.025), Vector3(-0.02, 0.58, 0.0), _keris_mat, Vector3(0, 0, 12), "KerisWave2")
	MeshBuilder.add_box(keris_root, Vector3(0.048, 0.28, 0.022), Vector3(0.015, 0.84, 0.0), _keris_mat, Vector3(0, 0, -14), "KerisTip")


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if attack_cooldown_timer > 0.0:
		attack_cooldown_timer -= delta
	if attack_anim_timer > 0.0:
		attack_anim_timer -= delta
	if spin_timer > 0.0:
		spin_timer -= delta
	if hurt_flash_timer > 0.0:
		hurt_flash_timer -= delta

	# Handle Dash Strike velocity burst
	if dash_timer > 0.0:
		dash_timer -= delta
		velocity = dash_velocity
		move_and_slide()
		_clamp_to_arena()
		_update_animation(delta, true)
		return

	var move_dir: Vector3 = Vector3.ZERO
	var target: Node3D = GameManager.current_target

	# Validate target
	if target != null and (not is_instance_valid(target) or (target.has_method("is_alive") and not target.is_alive())):
		GameManager.set_target(null)
		target = null

	if target != null:
		var to_target: Vector3 = target.global_position - global_position
		to_target.y = 0.0
		var dist: float = to_target.length()
		if dist > attack_range:
			move_dir = _steer_toward(target.global_position)
		else:
			has_move_destination = false
			_face_direction(to_target.normalized(), delta)
			if attack_cooldown_timer <= 0.0:
				_perform_auto_attack(target)
	elif has_move_destination:
		var to_dest: Vector3 = target_position - global_position
		to_dest.y = 0.0
		if to_dest.length() <= 0.35:
			has_move_destination = false
		else:
			move_dir = _steer_toward(target_position)

	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()
		velocity.x = move_dir.x * GameManager.move_speed
		velocity.z = move_dir.z * GameManager.move_speed
		_face_direction(move_dir, delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, GameManager.move_speed * 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, GameManager.move_speed * 10.0 * delta)

	velocity.y = 0.0
	move_and_slide()
	_clamp_to_arena()

	var is_moving: bool = Vector2(velocity.x, velocity.z).length() > 0.25
	_update_animation(delta, is_moving)


func _steer_toward(dest: Vector3) -> Vector3:
	if nav_agent != null:
		nav_agent.target_position = dest
		if not nav_agent.is_navigation_finished():
			var next_pt: Vector3 = nav_agent.get_next_path_position()
			var dir: Vector3 = next_pt - global_position
			dir.y = 0.0
			if dir.length_squared() > 0.01:
				return dir.normalized()
	# Safe fallback steering when no navmesh is baked
	var fallback: Vector3 = dest - global_position
	fallback.y = 0.0
	return fallback.normalized() if fallback.length_squared() > 0.001 else Vector3.ZERO


func _clamp_to_arena() -> void:
	global_position.x = clampf(global_position.x, -arena_limit, arena_limit)
	global_position.z = clampf(global_position.z, -arena_limit, arena_limit)
	global_position.y = 0.0


func _face_direction(dir: Vector3, delta: float) -> void:
	if dir.length_squared() < 0.001 or spin_timer > 0.0:
		return
	var target_yaw: float = atan2(dir.x, dir.z)
	visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, clampf(12.0 * delta, 0.0, 1.0))


func _update_animation(delta: float, is_moving: bool) -> void:
	anim_time += delta * (10.0 if is_moving else 3.0)

	if spin_timer > 0.0:
		visual_root.rotation.y += delta * 22.0

	if _body_pivot != null:
		if is_moving:
			_body_pivot.position.y = absf(sin(anim_time)) * 0.1
		else:
			_body_pivot.position.y = sin(anim_time) * 0.035

	if _left_leg != null and _right_leg != null:
		var leg_swing: float = sin(anim_time) * 0.55 if is_moving else 0.0
		_left_leg.rotation.x = leg_swing
		_right_leg.rotation.x = -leg_swing

	if _left_arm != null:
		_left_arm.rotation.x = -sin(anim_time) * 0.45 if is_moving else 0.0

	if _right_arm != null:
		if attack_anim_timer > 0.0:
			var t: float = 1.0 - (attack_anim_timer / 0.28)
			_right_arm.rotation.x = lerpf(-1.6, 0.65, t)
			_right_arm.rotation.z = lerpf(-0.4, 0.2, t)
		elif is_moving:
			_right_arm.rotation.x = sin(anim_time) * 0.35
			_right_arm.rotation.z = 0.0
		else:
			_right_arm.rotation.x = sin(anim_time) * 0.08
			_right_arm.rotation.z = 0.0

	if _selection_ring != null:
		var s: float = 1.0 + sin(Time.get_ticks_msec() * 0.005) * 0.04
		_selection_ring.scale = Vector3(s, 1.0, s)


func move_to(world_pos: Vector3) -> void:
	if is_dead:
		return
	GameManager.set_target(null)
	target_position = Vector3(
		clampf(world_pos.x, -arena_limit, arena_limit),
		0.0,
		clampf(world_pos.z, -arena_limit, arena_limit)
	)
	has_move_destination = true
	destination_marker_requested.emit(target_position)


func select_enemy(enemy: Node3D) -> void:
	if is_dead:
		return
	GameManager.set_target(enemy)
	has_move_destination = false


func _perform_auto_attack(target: Node3D) -> void:
	attack_cooldown_timer = 1.0 / maxf(0.2, GameManager.attack_speed)
	attack_anim_timer = 0.28
	var result: Dictionary = GameManager.calculate_player_damage(1.0)
	if target.has_method("take_damage"):
		target.take_damage(float(result["damage"]), bool(result["is_crit"]), "Arya")


func trigger_whirlwind_anim(duration: float = 0.65) -> void:
	spin_timer = duration
	attack_anim_timer = duration


func trigger_dash(direction: Vector3, speed: float = 18.0, duration: float = 0.22) -> void:
	var dir := direction
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		dir = Vector3(sin(visual_root.rotation.y), 0.0, cos(visual_root.rotation.y))
	dir = dir.normalized()
	visual_root.rotation.y = atan2(dir.x, dir.z)
	dash_velocity = dir * speed
	dash_timer = duration
	attack_anim_timer = 0.28


func get_facing_direction() -> Vector3:
	return Vector3(sin(visual_root.rotation.y), 0.0, cos(visual_root.rotation.y)).normalized()


func _on_player_died() -> void:
	is_dead = true
	has_move_destination = false
	GameManager.set_target(null)
	await get_tree().create_timer(2.0, false).timeout
	if not is_instance_valid(self):
		return
	global_position = respawn_position
	target_position = respawn_position
	is_dead = false
	GameManager.respawn_player()
	GameManager.post_message("Arya revived at the village sanctuary!")

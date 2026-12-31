class_name Projectile
extends Node3D
## Reusable 3D projectile used by Fireball and Khodam spirit bolts.

var target_node: Node3D = null
var direction: Vector3 = Vector3.FORWARD
var speed: float = 14.0
var damage: float = 25.0
var is_crit: bool = false
var aoe_radius: float = 0.0
var hit_color: Color = Color(1.0, 0.55, 0.15)
var source_name: String = "Skill"
var max_lifetime: float = 3.0
var _life: float = 0.0
var _has_hit: bool = false


func setup_visual(color: Color, radius: float = 0.3, glow_energy: float = 2.4) -> void:
	hit_color = color
	var core_mat := MeshBuilder.make_material(color, 0.2, 0.0, color, glow_energy, true)
	MeshBuilder.add_sphere(self, radius, radius * 2.0, Vector3.ZERO, core_mat, 10, 8, "ProjectileCore")
	var halo_mat := MeshBuilder.make_material(Color(color.r, color.g, color.b, 0.45), 0.3, 0.0, color, glow_energy * 0.6, true, 0.45)
	MeshBuilder.add_sphere(self, radius * 1.45, radius * 2.9, Vector3.ZERO, halo_mat, 10, 8, "ProjectileHalo")


func _process(delta: float) -> void:
	if _has_hit:
		return
	_life += delta
	if _life >= max_lifetime:
		queue_free()
		return

	if is_instance_valid(target_node) and target_node.has_method("is_alive") and target_node.is_alive():
		var target_pos: Vector3 = target_node.global_position + Vector3(0.0, 1.0, 0.0)
		var to_target: Vector3 = target_pos - global_position
		if to_target.length() <= 0.75:
			_impact(target_pos)
			return
		direction = to_target.normalized()

	global_position += direction * speed * delta

	# Check proximity hit against any enemy
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
			continue
		var enemy_pos: Vector3 = enemy.global_position + Vector3(0.0, 1.0, 0.0)
		if global_position.distance_to(enemy_pos) <= 0.9:
			_impact(enemy_pos)
			return


func _impact(impact_pos: Vector3) -> void:
	if _has_hit:
		return
	_has_hit = true
	if aoe_radius > 0.1:
		SkillVFX.spawn_burst_sphere(get_tree().current_scene, impact_pos, aoe_radius, hit_color, 0.35)
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
				continue
			if enemy.global_position.distance_to(Vector3(impact_pos.x, 0.0, impact_pos.z)) <= aoe_radius:
				enemy.take_damage(damage, is_crit, source_name)
	elif is_instance_valid(target_node) and target_node.has_method("take_damage") and target_node.has_method("is_alive") and target_node.is_alive():
		SkillVFX.spawn_burst_sphere(get_tree().current_scene, impact_pos, 0.85, hit_color, 0.22)
		target_node.take_damage(damage, is_crit, source_name)
	else:
		SkillVFX.spawn_burst_sphere(get_tree().current_scene, impact_pos, 0.85, hit_color, 0.22)
	queue_free()

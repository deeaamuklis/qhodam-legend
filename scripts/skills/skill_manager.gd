class_name SkillManager
extends Node
## Reusable skill manager housing Arya's 6 signature skills with configurable cooldowns.

signal cooldown_updated(skill_id: String, remaining: float, total: float)
signal skill_cast(skill_id: String, display_name: String)

var skills: Array[SkillData] = []
var cooldowns: Dictionary = {}
var player: Node3D = null


func _ready() -> void:
	_init_default_skills()


func _init_default_skills() -> void:
	skills = [
		_make_skill("whirlwind", "Whirlwind", "WHIRL", 4.5, 1.75, 0.0, 3.6, Color(0.95, 0.72, 0.22), "Spinning keris slash hitting all nearby foes."),
		_make_skill("dash_strike", "Dash Strike", "DASH", 3.5, 2.0, 7.5, 2.6, Color(0.35, 0.85, 1.0), "Dash toward target and unleash a heavy strike."),
		_make_skill("fireball", "Fireball", "FIRE", 4.0, 2.35, 12.0, 2.2, Color(1.0, 0.42, 0.12), "Launch an exploding sacred flame orb."),
		_make_skill("frost_nova", "Frost Nova", "FROST", 6.5, 1.45, 0.0, 4.8, Color(0.42, 0.86, 1.0), "Freeze and slow all enemies around Arya."),
		_make_skill("heal_prayer", "Heal Prayer", "HEAL", 8.0, 0.45, 0.0, 0.0, Color(0.35, 1.0, 0.56), "Invoke Javanese prayer to restore HP."),
		_make_skill("meteor", "Meteor", "METEOR", 10.0, 3.4, 14.0, 4.4, Color(1.0, 0.28, 0.12), "Call down a blazing meteor from the heavens."),
	]
	for s in skills:
		cooldowns[s.id] = 0.0


func _make_skill(
	id: String,
	display_name: String,
	short_label: String,
	cd: float,
	power: float,
	rng: float,
	aoe: float,
	color: Color,
	desc: String
) -> SkillData:
	var s := SkillData.new()
	s.id = id
	s.display_name = display_name
	s.short_label = short_label
	s.cooldown = cd
	s.power_multiplier = power
	s.range_distance = rng
	s.aoe_radius = aoe
	s.accent_color = color
	s.description = desc
	return s


func _process(delta: float) -> void:
	for s in skills:
		var rem: float = float(cooldowns.get(s.id, 0.0))
		if rem > 0.0:
			rem = maxf(0.0, rem - delta)
			cooldowns[s.id] = rem
			cooldown_updated.emit(s.id, rem, s.cooldown)


func get_skill(skill_id: String) -> SkillData:
	for s in skills:
		if s.id == skill_id:
			return s
	return null


func cast_skill(skill_id: String) -> bool:
	if player == null or not is_instance_valid(player):
		player = GameManager.player
	if player == null or (player.get("is_dead") == true):
		return false

	var s: SkillData = get_skill(skill_id)
	if s == null:
		return false
	if float(cooldowns.get(skill_id, 0.0)) > 0.0:
		return false

	cooldowns[skill_id] = s.cooldown
	cooldown_updated.emit(skill_id, s.cooldown, s.cooldown)
	skill_cast.emit(s.id, s.display_name)

	match skill_id:
		"whirlwind":
			_cast_whirlwind(s)
		"dash_strike":
			_cast_dash_strike(s)
		"fireball":
			_cast_fireball(s)
		"frost_nova":
			_cast_frost_nova(s)
		"heal_prayer":
			_cast_heal_prayer(s)
		"meteor":
			_cast_meteor(s)

	return true


func _find_target_or_nearest(max_dist: float) -> Node3D:
	if is_instance_valid(GameManager.current_target) and GameManager.current_target.has_method("is_alive") and GameManager.current_target.is_alive():
		return GameManager.current_target
	var best: Node3D = null
	var best_d: float = max_dist
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
			continue
		var d: float = player.global_position.distance_to(enemy.global_position)
		if d < best_d:
			best_d = d
			best = enemy
	return best


func _cast_whirlwind(s: SkillData) -> void:
	if player.has_method("trigger_whirlwind_anim"):
		player.trigger_whirlwind_anim(0.65)
	SkillVFX.spawn_ring_wave(get_tree().current_scene, player.global_position, s.aoe_radius, s.accent_color, 0.45)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
			continue
		if player.global_position.distance_to(enemy.global_position) <= s.aoe_radius:
			var dmg_info: Dictionary = GameManager.calculate_player_damage(s.power_multiplier)
			enemy.take_damage(float(dmg_info["damage"]), bool(dmg_info["is_crit"]), s.display_name)
	GameManager.post_message("Whirlwind!")


func _cast_dash_strike(s: SkillData) -> void:
	var target: Node3D = _find_target_or_nearest(s.range_distance + 4.0)
	var dir: Vector3 = player.get_facing_direction() if player.has_method("get_facing_direction") else Vector3.FORWARD
	if target != null:
		dir = (target.global_position - player.global_position).normalized()
		dir.y = 0.0
	if player.has_method("trigger_dash"):
		player.trigger_dash(dir, 20.0, 0.22)
	SkillVFX.spawn_ring_wave(get_tree().current_scene, player.global_position, 2.0, s.accent_color, 0.35)
	await get_tree().create_timer(0.18, false).timeout
	if not is_instance_valid(player):
		return
	SkillVFX.spawn_burst_sphere(get_tree().current_scene, player.global_position + dir * 1.1 + Vector3(0.0, 1.0, 0.0), 1.4, s.accent_color, 0.25)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
			continue
		if player.global_position.distance_to(enemy.global_position) <= s.aoe_radius + 0.5:
			var dmg_info: Dictionary = GameManager.calculate_player_damage(s.power_multiplier)
			enemy.take_damage(float(dmg_info["damage"]), bool(dmg_info["is_crit"]), s.display_name)


func _cast_fireball(s: SkillData) -> void:
	var target: Node3D = _find_target_or_nearest(s.range_distance + 3.0)
	var proj := Projectile.new()
	get_tree().current_scene.add_child(proj)
	proj.global_position = player.global_position + Vector3(0.0, 1.25, 0.0)
	proj.setup_visual(s.accent_color, 0.34, 2.6)
	proj.target_node = target
	if target != null:
		proj.direction = (target.global_position - player.global_position).normalized()
	elif player.has_method("get_facing_direction"):
		proj.direction = player.get_facing_direction()
	proj.speed = 15.0
	var dmg_info: Dictionary = GameManager.calculate_player_damage(s.power_multiplier)
	proj.damage = float(dmg_info["damage"])
	proj.is_crit = bool(dmg_info["is_crit"])
	proj.aoe_radius = s.aoe_radius
	proj.source_name = s.display_name


func _cast_frost_nova(s: SkillData) -> void:
	SkillVFX.spawn_ring_wave(get_tree().current_scene, player.global_position, s.aoe_radius, s.accent_color, 0.52)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
			continue
		if player.global_position.distance_to(enemy.global_position) <= s.aoe_radius:
			var dmg_info: Dictionary = GameManager.calculate_player_damage(s.power_multiplier)
			enemy.take_damage(float(dmg_info["damage"]), bool(dmg_info["is_crit"]), s.display_name)
			if enemy.has_method("apply_slow"):
				enemy.apply_slow(4.0)
	GameManager.post_message("Frost Nova chills nearby enemies!")


func _cast_heal_prayer(s: SkillData) -> void:
	var amount: float = GameManager.max_hp * s.power_multiplier
	GameManager.heal_player(amount)
	SkillVFX.spawn_heal_aura(get_tree().current_scene, player.global_position, 0.72)
	GameManager.post_message("Heal Prayer restores %d HP." % int(round(amount)))


func _cast_meteor(s: SkillData) -> void:
	var target: Node3D = _find_target_or_nearest(s.range_distance + 4.0)
	var impact_pos: Vector3 = player.global_position + (player.get_facing_direction() * 4.5 if player.has_method("get_facing_direction") else Vector3(0.0, 0.0, 4.5))
	if target != null:
		impact_pos = target.global_position
	impact_pos.y = 0.0
	var dmg_multiplier: float = s.power_multiplier
	var radius: float = s.aoe_radius
	var skill_name: String = s.display_name
	SkillVFX.spawn_meteor(get_tree().current_scene, impact_pos, radius, func() -> void:
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(enemy) or not enemy.has_method("is_alive") or not enemy.is_alive():
				continue
			if enemy.global_position.distance_to(impact_pos) <= radius:
				var dmg_info: Dictionary = GameManager.calculate_player_damage(dmg_multiplier)
				enemy.take_damage(float(dmg_info["damage"]), bool(dmg_info["is_crit"]), skill_name)
	)
	GameManager.post_message("Meteor descending!")

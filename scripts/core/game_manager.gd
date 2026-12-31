extends Node
## Central game state, progression, combat signals, and pause management.

signal player_stats_changed(stats: Dictionary)
signal target_changed(target: Node3D)
signal khodam_state_changed(active: bool)
signal floating_text_requested(world_pos: Vector3, text: String, color: Color, scale_mult: float)
signal message_posted(text: String)
signal enemy_defeated(enemy_name: String, exp_reward: int, gold_reward: int)
signal game_paused_changed(paused: bool)
signal player_died()
signal player_respawned()

const COLLISION_GROUND: int = 1
const COLLISION_PLAYER: int = 2
const COLLISION_ENEMY: int = 4
const COLLISION_NPC: int = 8
const COLLISION_WORLD: int = 16

var player: Node3D = null
var current_target: Node3D = null
var khodam_active: bool = false
var is_paused: bool = false
var is_ui_blocking_input: bool = false

var level: int = 1
var current_exp: int = 0
var exp_to_next: int = 100
var gold: int = 0

var base_max_hp: float = 160.0
var base_attack: float = 22.0
var base_defense: float = 4.0
var base_move_speed: float = 6.2
var base_attack_speed: float = 1.15
var crit_chance: float = 0.15

var max_hp: float = 160.0
var current_hp: float = 160.0
var attack_power: float = 22.0
var defense: float = 4.0
var move_speed: float = 6.2
var attack_speed: float = 1.15

var kills_total: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	recalculate_stats(true)


func recalculate_stats(heal_full: bool = false) -> void:
	max_hp = base_max_hp + float(level - 1) * 32.0
	attack_power = base_attack + float(level - 1) * 6.5
	defense = base_defense + float(level - 1) * 1.5
	move_speed = base_move_speed + min(float(level - 1) * 0.08, 1.5)
	attack_speed = base_attack_speed + min(float(level - 1) * 0.04, 0.8)
	exp_to_next = int(100.0 * pow(1.32, float(level - 1)))
	if heal_full:
		current_hp = max_hp
	else:
		current_hp = clampf(current_hp, 0.0, max_hp)
	emit_stats()


func emit_stats() -> void:
	player_stats_changed.emit(get_stats_snapshot())


func get_stats_snapshot() -> Dictionary:
	return {
		"level": level,
		"exp": current_exp,
		"exp_to_next": exp_to_next,
		"gold": gold,
		"current_hp": current_hp,
		"max_hp": max_hp,
		"attack_power": attack_power,
		"defense": defense,
		"move_speed": move_speed,
		"attack_speed": attack_speed,
		"crit_chance": crit_chance,
		"kills_total": kills_total,
	}


func get_save_data() -> Dictionary:
	return {
		"version": 1,
		"level": level,
		"exp": current_exp,
		"gold": gold,
		"kills_total": kills_total,
		"base_max_hp": base_max_hp,
		"base_attack": base_attack,
		"base_defense": base_defense,
		"base_move_speed": base_move_speed,
		"base_attack_speed": base_attack_speed,
		"crit_chance": crit_chance,
		"current_hp": current_hp,
	}


func apply_save_data(data: Dictionary) -> void:
	level = maxi(1, int(data.get("level", 1)))
	current_exp = maxi(0, int(data.get("exp", 0)))
	gold = maxi(0, int(data.get("gold", 0)))
	kills_total = maxi(0, int(data.get("kills_total", 0)))
	base_max_hp = float(data.get("base_max_hp", 160.0))
	base_attack = float(data.get("base_attack", 22.0))
	base_defense = float(data.get("base_defense", 4.0))
	base_move_speed = float(data.get("base_move_speed", 6.2))
	base_attack_speed = float(data.get("base_attack_speed", 1.15))
	crit_chance = float(data.get("crit_chance", 0.15))
	recalculate_stats(false)
	var saved_hp: float = float(data.get("current_hp", max_hp))
	current_hp = clampf(saved_hp, max_hp * 0.25, max_hp)
	emit_stats()


func reset_progression() -> void:
	level = 1
	current_exp = 0
	gold = 0
	kills_total = 0
	base_max_hp = 160.0
	base_attack = 22.0
	base_defense = 4.0
	base_move_speed = 6.2
	base_attack_speed = 1.15
	crit_chance = 0.15
	recalculate_stats(true)
	set_target(null)
	post_message("Progress reset to Level 1.")


func add_rewards(exp_amount: int, gold_amount: int, enemy_name: String = "") -> void:
	current_exp += exp_amount
	gold += gold_amount
	kills_total += 1
	var leveled_up: bool = false
	while current_exp >= exp_to_next:
		current_exp -= exp_to_next
		level += 1
		leveled_up = true
		recalculate_stats(true)
		if is_instance_valid(player):
			request_floating_text(player.global_position + Vector3(0.0, 2.5, 0.0), "LEVEL UP! Lv.%d" % level, Color(1.0, 0.9, 0.25), 1.45)
		post_message("Arya reached Level %d! HP fully restored." % level)
	emit_stats()
	if not enemy_name.is_empty():
		enemy_defeated.emit(enemy_name, exp_amount, gold_amount)
	if leveled_up and SaveManager != null:
		SaveManager.save_game()


func apply_damage_to_player(raw_damage: float) -> float:
	if current_hp <= 0.0:
		return 0.0
	var reduced: float = maxf(1.0, raw_damage - defense * 0.55)
	current_hp = maxf(0.0, current_hp - reduced)
	emit_stats()
	if is_instance_valid(player):
		request_floating_text(player.global_position + Vector3(0.0, 2.0, 0.0), "-%d" % int(round(reduced)), Color(1.0, 0.35, 0.3), 1.0)
	if current_hp <= 0.0:
		player_died.emit()
		post_message("Arya has fallen! Returning to the temple sanctuary...")
	return reduced


func heal_player(amount: float) -> float:
	if current_hp <= 0.0:
		return 0.0
	var prev: float = current_hp
	current_hp = minf(max_hp, current_hp + amount)
	var gained: float = current_hp - prev
	emit_stats()
	if gained > 0.5 and is_instance_valid(player):
		request_floating_text(player.global_position + Vector3(0.0, 2.1, 0.0), "+%d" % int(round(gained)), Color(0.4, 1.0, 0.55), 1.15)
	return gained


func respawn_player() -> void:
	current_hp = max_hp
	emit_stats()
	player_respawned.emit()


func calculate_player_damage(multiplier: float = 1.0) -> Dictionary:
	var variance: float = randf_range(0.9, 1.12)
	var is_crit: bool = randf() < crit_chance
	var dmg: float = attack_power * multiplier * variance
	if is_crit:
		dmg *= 1.65
	return {"damage": dmg, "is_crit": is_crit}


func set_target(target: Node3D) -> void:
	if is_instance_valid(current_target) and current_target != target and current_target.has_method("set_selected"):
		current_target.set_selected(false)
	if target != null and is_instance_valid(target) and target.has_method("is_alive") and not target.is_alive():
		target = null
	current_target = target
	if is_instance_valid(current_target) and current_target.has_method("set_selected"):
		current_target.set_selected(true)
	target_changed.emit(current_target)


func set_khodam_active(active: bool) -> void:
	khodam_active = active
	khodam_state_changed.emit(khodam_active)


func toggle_pause() -> void:
	set_paused(not is_paused)


func set_paused(paused: bool) -> void:
	is_paused = paused
	get_tree().paused = is_paused
	game_paused_changed.emit(is_paused)


func request_floating_text(world_pos: Vector3, text: String, color: Color = Color.WHITE, scale_mult: float = 1.0) -> void:
	floating_text_requested.emit(world_pos, text, color, scale_mult)


func post_message(text: String) -> void:
	message_posted.emit(text)

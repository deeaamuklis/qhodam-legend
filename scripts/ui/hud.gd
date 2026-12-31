extends CanvasLayer
## Mobile Portrait (9:16) HUD with:
## - HP, EXP, Level, Gold
## - Target Health bar
## - 6 Skill buttons with live cooldown overlays
## - Khodam summon/dismiss toggle button
## - Pause menu (Resume, Save, Reset Save)
## - Floating combat numbers & toast messages.

signal skill_pressed(skill_id: String)
signal khodam_pressed()

@onready var root_control: Control = $Root
@onready var hp_bar: ProgressBar = $Root/TopLeftPanel/VBox/HPBar
@onready var hp_label: Label = $Root/TopLeftPanel/VBox/HPBar/HPLabel
@onready var exp_bar: ProgressBar = $Root/TopLeftPanel/VBox/EXPBar
@onready var exp_label: Label = $Root/TopLeftPanel/VBox/EXPBar/EXPLabel
@onready var level_label: Label = $Root/TopLeftPanel/VBox/HeaderRow/LevelLabel
@onready var gold_label: Label = $Root/TopLeftPanel/VBox/HeaderRow/GoldLabel
@onready var pause_button: Button = $Root/TopRightRow/PauseButton
@onready var target_panel: PanelContainer = $Root/TargetPanel
@onready var target_name_label: Label = $Root/TargetPanel/VBox/TargetName
@onready var target_hp_bar: ProgressBar = $Root/TargetPanel/VBox/TargetHPBar
@onready var target_hp_label: Label = $Root/TargetPanel/VBox/TargetHPBar/TargetHPLabel
@onready var toast_label: Label = $Root/ToastLabel
@onready var khodam_button: Button = $Root/BottomBar/KhodamButton
@onready var skills_grid: GridContainer = $Root/BottomBar/SkillsGrid
@onready var pause_overlay: ColorRect = $Root/PauseOverlay
@onready var resume_button: Button = $Root/PauseOverlay/MenuCard/VBox/ResumeButton
@onready var save_button: Button = $Root/PauseOverlay/MenuCard/VBox/SaveButton
@onready var reset_button: Button = $Root/PauseOverlay/MenuCard/VBox/ResetButton
@onready var floating_layer: Control = $Root/FloatingLayer

var _skill_buttons: Dictionary = {}
var _skill_cd_labels: Dictionary = {}
var _toast_timer: float = 0.0
var _skill_manager: SkillManager = null


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	target_panel.visible = false
	pause_overlay.visible = false
	toast_label.visible = false

	pause_button.pressed.connect(func() -> void: GameManager.toggle_pause())
	resume_button.pressed.connect(func() -> void: GameManager.set_paused(false))
	save_button.pressed.connect(func() -> void: SaveManager.save_game(false))
	reset_button.pressed.connect(func() -> void:
		SaveManager.delete_save()
		GameManager.set_paused(false)
	)
	khodam_button.pressed.connect(func() -> void: khodam_pressed.emit())

	GameManager.player_stats_changed.connect(_on_stats_changed)
	GameManager.target_changed.connect(_on_target_changed)
	GameManager.khodam_state_changed.connect(_on_khodam_state_changed)
	GameManager.message_posted.connect(_on_message_posted)
	GameManager.floating_text_requested.connect(_on_floating_text_requested)
	GameManager.game_paused_changed.connect(_on_paused_changed)

	_on_stats_changed(GameManager.get_stats_snapshot())
	_on_khodam_state_changed(GameManager.khodam_active)


func bind_skill_manager(manager: SkillManager) -> void:
	_skill_manager = manager
	_build_skill_buttons()
	if _skill_manager != null:
		_skill_manager.cooldown_updated.connect(_on_skill_cooldown_updated)


func _build_skill_buttons() -> void:
	for child in skills_grid.get_children():
		child.queue_free()
	_skill_buttons.clear()
	_skill_cd_labels.clear()

	if _skill_manager == null:
		return

	for s in _skill_manager.skills:
		var btn := Button.new()
		btn.name = "Skill_" + s.id
		btn.custom_minimum_size = Vector2(148, 76)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = s.short_label
		btn.add_theme_font_size_override("font_size", 18)

		var style := StyleBoxFlat.new()
		style.bg_color = Color(s.accent_color.r * 0.28, s.accent_color.g * 0.28, s.accent_color.b * 0.28, 0.94)
		style.border_width_left = 3
		style.border_width_right = 3
		style.border_width_top = 3
		style.border_width_bottom = 3
		style.border_color = s.accent_color
		style.corner_radius_top_left = 12
		style.corner_radius_top_right = 12
		style.corner_radius_bottom_left = 12
		style.corner_radius_bottom_right = 12
		btn.add_theme_stylebox_override("normal", style)

		var pressed_style := style.duplicate() as StyleBoxFlat
		pressed_style.bg_color = Color(s.accent_color.r * 0.55, s.accent_color.g * 0.55, s.accent_color.b * 0.55, 0.98)
		btn.add_theme_stylebox_override("pressed", pressed_style)
		btn.add_theme_stylebox_override("hover", pressed_style)

		var cd_label := Label.new()
		cd_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		cd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cd_label.add_theme_font_size_override("font_size", 22)
		cd_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.7))
		cd_label.add_theme_color_override("font_outline_color", Color.BLACK)
		cd_label.add_theme_constant_override("outline_size", 4)
		cd_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cd_label.visible = false
		btn.add_child(cd_label)

		var skill_id: String = s.id
		btn.pressed.connect(func() -> void: skill_pressed.emit(skill_id))
		skills_grid.add_child(btn)
		_skill_buttons[skill_id] = btn
		_skill_cd_labels[skill_id] = cd_label


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_label.visible = false

	# Keep target HP bar updated smoothly
	var t: Node3D = GameManager.current_target
	if is_instance_valid(t) and t.has_method("is_alive") and t.is_alive():
		target_panel.visible = true
		target_name_label.text = str(t.get("enemy_name"))
		var max_v: float = maxf(1.0, float(t.get("max_hp")))
		var cur_v: float = clampf(float(t.get("current_hp")), 0.0, max_v)
		target_hp_bar.max_value = max_v
		target_hp_bar.value = cur_v
		target_hp_label.text = "%d / %d" % [int(round(cur_v)), int(round(max_v))]
	else:
		target_panel.visible = false


func is_point_on_ui(screen_pos: Vector2) -> bool:
	if pause_overlay.visible:
		return true
	var top_left: Control = $Root/TopLeftPanel
	var top_right: Control = $Root/TopRightRow
	var bottom_bar: Control = $Root/BottomBar
	if top_left.get_global_rect().has_point(screen_pos):
		return true
	if top_right.get_global_rect().has_point(screen_pos):
		return true
	if bottom_bar.get_global_rect().has_point(screen_pos):
		return true
	if target_panel.visible and target_panel.get_global_rect().has_point(screen_pos):
		return true
	return false


func _on_stats_changed(stats: Dictionary) -> void:
	level_label.text = "LV %d  ARYA" % int(stats["level"])
	gold_label.text = "%d G" % int(stats["gold"])

	var max_hp: float = maxf(1.0, float(stats["max_hp"]))
	var cur_hp: float = clampf(float(stats["current_hp"]), 0.0, max_hp)
	hp_bar.max_value = max_hp
	hp_bar.value = cur_hp
	hp_label.text = "HP %d / %d" % [int(round(cur_hp)), int(round(max_hp))]

	var exp_max: float = maxf(1.0, float(stats["exp_to_next"]))
	var exp_cur: float = clampf(float(stats["exp"]), 0.0, exp_max)
	exp_bar.max_value = exp_max
	exp_bar.value = exp_cur
	exp_label.text = "EXP %d / %d" % [int(round(exp_cur)), int(round(exp_max))]


func _on_target_changed(target: Node3D) -> void:
	target_panel.visible = is_instance_valid(target) and target.has_method("is_alive") and target.is_alive()


func _on_khodam_state_changed(active: bool) -> void:
	if active:
		khodam_button.text = "DISMISS\nKHODAM"
		khodam_button.modulate = Color(0.65, 1.0, 1.0)
	else:
		khodam_button.text = "SUMMON\nKHODAM"
		khodam_button.modulate = Color(1.0, 1.0, 1.0)


func _on_skill_cooldown_updated(skill_id: String, remaining: float, _total: float) -> void:
	if not _skill_buttons.has(skill_id):
		return
	var btn: Button = _skill_buttons[skill_id]
	var cd_label: Label = _skill_cd_labels[skill_id]
	var base_label: String = ""
	if _skill_manager != null:
		var s: SkillData = _skill_manager.get_skill(skill_id)
		if s != null:
			base_label = s.short_label
	if remaining > 0.05:
		btn.disabled = true
		btn.text = ""
		cd_label.visible = true
		cd_label.text = "%.1f" % remaining
	else:
		btn.disabled = false
		btn.text = base_label
		cd_label.visible = false


func _on_message_posted(text: String) -> void:
	toast_label.text = text
	toast_label.visible = true
	_toast_timer = 3.0


func _on_floating_text_requested(world_pos: Vector3, text: String, color: Color, scale_mult: float) -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return
	if cam.is_position_behind(world_pos):
		return
	var screen_pos: Vector2 = cam.unproject_position(world_pos)
	var popup := FloatingText.new()
	floating_layer.add_child(popup)
	popup.position = screen_pos - Vector2(28.0, 12.0)
	popup.setup(text, color, scale_mult)


func _on_paused_changed(paused: bool) -> void:
	pause_overlay.visible = paused
	if paused:
		SaveManager.save_game(true)

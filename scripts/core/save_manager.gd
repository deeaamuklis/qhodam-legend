extends Node
## Local JSON save/load system for player progression and attributes.

const SAVE_PATH: String = "user://qhodam_legend_save.json"

var auto_save_timer: float = 0.0
const AUTO_SAVE_INTERVAL: float = 30.0


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	auto_save_timer += delta
	if auto_save_timer >= AUTO_SAVE_INTERVAL:
		auto_save_timer = 0.0
		save_game(true)


func save_game(silent: bool = false) -> bool:
	var data: Dictionary = GameManager.get_save_data()
	var json_text: String = JSON.stringify(data, "\t")
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		if not silent:
			GameManager.post_message("Failed to save game data.")
		return false
	file.store_string(json_text)
	file.close()
	if not silent:
		GameManager.post_message("Game saved successfully.")
	return true


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var raw_text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	GameManager.apply_save_data(parsed as Dictionary)
	GameManager.post_message("Save loaded (Lv.%d Arya)." % GameManager.level)
	return true


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	GameManager.reset_progression()
	save_game(true)

extends Node
## Auto Save Manager
##
## Handles automatic game saving and loading.
## Saves after every floor, combat, and important event.

signal save_completed()
signal load_completed()

var current_save: Dictionary = {}
var auto_save_enabled: bool = true


func _ready() -> void:
	print("Auto Save Manager: Ready")


func save_run(run_data: Dictionary) -> bool:
	if not auto_save_enabled:
		return false

	var save_path = "user://current_run.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to create save file")
		return false

	current_save = run_data.duplicate(true)
	current_save["timestamp"] = Time.get_unix_time_from_system()
	current_save["version"] = "0.8.0"

	file.store_string(JSON.stringify(current_save, "\t"))
	file.close()

	save_completed.emit()
	print("Auto Save: Run saved successfully")
	return true


func load_run() -> Dictionary:
	var save_path = "user://current_run.save"
	if not FileAccess.file_exists(save_path):
		print("Auto Save: No save file found")
		return {}

	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		push_error("Failed to open save file")
		return {}

	var json = JSON.new()
	var error = json.parse(file.get_as_text())
	file.close()

	if error != OK:
		push_error("Failed to parse save file")
		return {}

	current_save = json.data
	load_completed.emit()
	print("Auto Save: Run loaded successfully")
	return current_save


func has_save() -> bool:
	return FileAccess.file_exists("user://current_run.save")


func delete_save() -> void:
	var save_path = "user://current_run.save"
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
		current_save = {}
		print("Auto Save: Save file deleted")


func get_save_info() -> Dictionary:
	if not has_save():
		return {}

	var save = load_run()
	if save.is_empty():
		return {}

	return {
		"character": save.get("character", "Unknown"),
		"floor": save.get("floor", 0),
		"act": save.get("act", 1),
		"hp": save.get("hp", 0),
		"max_hp": save.get("max_hp", 0),
		"gold": save.get("gold", 0),
		"timestamp": save.get("timestamp", 0)
	}


func enable_auto_save(enabled: bool) -> void:
	auto_save_enabled = enabled
	print("Auto Save: ", "Enabled" if enabled else "Disabled")


func is_auto_save_enabled() -> bool:
	return auto_save_enabled

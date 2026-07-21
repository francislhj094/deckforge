extends Node
## Global game state manager and event bus
##
## Manages high-level game state, scene transitions, and global events.
## Use this for cross-scene communication and state persistence.

signal game_started
signal game_paused(paused: bool)
signal scene_transition_started(scene_path: String)
signal scene_transition_finished

enum GameState {
	MAIN_MENU,
	RUN_ACTIVE,
	COMBAT,
	MAP,
	SHOP,
	EVENT,
	REST,
	GAME_OVER,
	VICTORY
}

var current_state: GameState = GameState.MAIN_MENU
var is_paused: bool = false

# Settings
var master_volume: float = 1.0
var sfx_volume: float = 1.0
var music_volume: float = 0.7
var screen_shake_enabled: bool = true
var particle_quality: int = 2  # 0=low, 1=medium, 2=high

# Stats tracking
var total_runs_started: int = 0
var total_runs_won: int = 0
var total_runs_lost: int = 0


func _ready() -> void:
	print("╔════════════════════════════════════════╗")
	print("║      DECK FORGE - Game Manager        ║")
	print("║      Premium Deck-Builder Roguelike   ║")
	print("╚════════════════════════════════════════╝")
	print("")
	print("Godot Version: ", Engine.get_version_info().string)
	print("Game Manager: Initialized")

	_load_settings()
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_menu") and current_state != GameState.MAIN_MENU:
		toggle_pause()


func toggle_pause() -> void:
	is_paused = !is_paused
	get_tree().paused = is_paused
	game_paused.emit(is_paused)


func change_scene(scene_path: String) -> void:
	scene_transition_started.emit(scene_path)
	# Add fade transition here later
	await get_tree().create_timer(0.3).timeout
	get_tree().change_scene_to_file(scene_path)
	scene_transition_finished.emit()


func start_new_run(character_id: String) -> void:
	total_runs_started += 1
	RunManager.start_new_run(character_id)
	current_state = GameState.MAP
	change_scene("res://scenes/map/map_scene.tscn")
	game_started.emit()


func end_run(victory: bool) -> void:
	if victory:
		total_runs_won += 1
		current_state = GameState.VICTORY
	else:
		total_runs_lost += 1
		current_state = GameState.GAME_OVER

	_save_stats()


func return_to_main_menu() -> void:
	current_state = GameState.MAIN_MENU
	get_tree().paused = false
	is_paused = false
	change_scene("res://scenes/main_menu.tscn")


func quit_game() -> void:
	_save_settings()
	_save_stats()
	get_tree().quit()


func _load_settings() -> void:
	# Load from user://settings.json
	var file = FileAccess.open("user://settings.json", FileAccess.READ)
	if file:
		var json = JSON.new()
		var parse_result = json.parse(file.get_as_text())
		if parse_result == OK:
			var data = json.data
			master_volume = data.get("master_volume", 1.0)
			sfx_volume = data.get("sfx_volume", 1.0)
			music_volume = data.get("music_volume", 0.7)
			screen_shake_enabled = data.get("screen_shake_enabled", true)
			particle_quality = data.get("particle_quality", 2)
		file.close()


func _save_settings() -> void:
	var data = {
		"master_volume": master_volume,
		"sfx_volume": sfx_volume,
		"music_volume": music_volume,
		"screen_shake_enabled": screen_shake_enabled,
		"particle_quality": particle_quality
	}

	var file = FileAccess.open("user://settings.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func _save_stats() -> void:
	var data = {
		"total_runs_started": total_runs_started,
		"total_runs_won": total_runs_won,
		"total_runs_lost": total_runs_lost
	}

	var file = FileAccess.open("user://stats.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

extends Control
## Premium main menu with animated background
##
## Entry point for the game with polished UI and smooth transitions.

@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var start_button: Button = $CenterContainer/VBoxContainer/MenuButtons/StartButton
@onready var continue_button: Button = $CenterContainer/VBoxContainer/MenuButtons/ContinueButton
@onready var settings_button: Button = $CenterContainer/VBoxContainer/MenuButtons/SettingsButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/MenuButtons/QuitButton
@onready var version_label: Label = $VersionLabel
@onready var stats_label: Label = $StatsLabel

const VERSION: String = "v0.1.0 - Pre-Alpha"


func _ready() -> void:
	version_label.text = VERSION
	_update_stats()
	_connect_signals()
	_animate_entrance()

	# Check for save game
	continue_button.disabled = not _has_save_game()

	AudioManager.play_music("menu_theme", false)


func _connect_signals() -> void:
	start_button.pressed.connect(_on_start_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	# UI sounds
	for button in [start_button, continue_button, settings_button, quit_button]:
		button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
		button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.8)


func _update_stats() -> void:
	var wins = GameManager.total_runs_won
	var losses = GameManager.total_runs_lost
	var total = wins + losses
	var win_rate = 0.0 if total == 0 else (float(wins) / float(total)) * 100.0

	stats_label.text = "Runs: %d | Wins: %d | Win Rate: %.1f%%" % [total, wins, win_rate]


func _has_save_game() -> bool:
	return FileAccess.file_exists("user://current_run.save")


func _on_start_pressed() -> void:
	_fade_to_scene("res://scenes/character_select.tscn")


func _on_continue_pressed() -> void:
	# Load saved run
	_fade_to_scene("res://scenes/map/map_scene.tscn")


func _on_settings_pressed() -> void:
	# Open settings overlay
	var settings_scene = load("res://scenes/ui/settings_menu.tscn")
	if settings_scene:
		var settings_instance = settings_scene.instantiate()
		add_child(settings_instance)


func _on_quit_pressed() -> void:
	GameManager.quit_game()


func _fade_to_scene(scene_path: String) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(func(): GameManager.change_scene(scene_path))

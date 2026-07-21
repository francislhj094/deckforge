extends Control
## Settings Menu
##
## Comprehensive settings UI for player customization.

signal settings_changed()

@onready var master_volume_slider: HSlider = $Panel/VBox/MasterVolume/Slider
@onready var music_volume_slider: HSlider = $Panel/VBox/MusicVolume/Slider
@onready var sfx_volume_slider: HSlider = $Panel/VBox/SFXVolume/Slider
@onready var fullscreen_check: CheckBox = $Panel/VBox/Fullscreen/Check
@onready var vsync_check: CheckBox = $Panel/VBox/VSync/Check
@onready var fps_label: Label = $Panel/VBox/FPS/Label
@onready var tutorial_check: CheckBox = $Panel/VBox/Tutorial/Check
@onready var screen_shake_check: CheckBox = $Panel/VBox/ScreenShake/Check
@onready var damage_numbers_check: CheckBox = $Panel/VBox/DamageNumbers/Check

var settings: Dictionary = {
	"master_volume": 1.0,
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"fullscreen": false,
	"vsync": true,
	"tutorial_enabled": true,
	"screen_shake": true,
	"damage_numbers": true,
	"fast_mode": false
}


func _ready() -> void:
	_load_settings()
	_apply_settings_to_ui()
	_connect_signals()


func _load_settings() -> void:
	var save_path = "user://settings.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var loaded = json.data
				for key in loaded:
					if settings.has(key):
						settings[key] = loaded[key]


func _save_settings() -> void:
	var save_path = "user://settings.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(settings, "\t"))
		file.close()
		settings_changed.emit()


func _apply_settings_to_ui() -> void:
	if master_volume_slider:
		master_volume_slider.value = settings.master_volume
	if music_volume_slider:
		music_volume_slider.value = settings.music_volume
	if sfx_volume_slider:
		sfx_volume_slider.value = settings.sfx_volume
	if fullscreen_check:
		fullscreen_check.button_pressed = settings.fullscreen
	if vsync_check:
		vsync_check.button_pressed = settings.vsync
	if tutorial_check:
		tutorial_check.button_pressed = settings.tutorial_enabled
	if screen_shake_check:
		screen_shake_check.button_pressed = settings.screen_shake
	if damage_numbers_check:
		damage_numbers_check.button_pressed = settings.damage_numbers


func _connect_signals() -> void:
	if master_volume_slider:
		master_volume_slider.value_changed.connect(_on_master_volume_changed)
	if music_volume_slider:
		music_volume_slider.value_changed.connect(_on_music_volume_changed)
	if sfx_volume_slider:
		sfx_volume_slider.value_changed.connect(_on_sfx_volume_changed)
	if fullscreen_check:
		fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	if vsync_check:
		vsync_check.toggled.connect(_on_vsync_toggled)
	if tutorial_check:
		tutorial_check.toggled.connect(_on_tutorial_toggled)
	if screen_shake_check:
		screen_shake_check.toggled.connect(_on_screen_shake_toggled)
	if damage_numbers_check:
		damage_numbers_check.toggled.connect(_on_damage_numbers_toggled)


func _on_master_volume_changed(value: float) -> void:
	settings.master_volume = value
	AudioManager.set_master_volume(value)
	_save_settings()


func _on_music_volume_changed(value: float) -> void:
	settings.music_volume = value
	AudioManager.set_music_volume(value)
	_save_settings()


func _on_sfx_volume_changed(value: float) -> void:
	settings.sfx_volume = value
	AudioManager.set_sfx_volume(value)
	_save_settings()


func _on_fullscreen_toggled(pressed: bool) -> void:
	settings.fullscreen = pressed
	if pressed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_save_settings()


func _on_vsync_toggled(pressed: bool) -> void:
	settings.vsync = pressed
	if pressed:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_save_settings()


func _on_tutorial_toggled(pressed: bool) -> void:
	settings.tutorial_enabled = pressed
	TutorialManager.set_tutorial_enabled(pressed)
	_save_settings()


func _on_screen_shake_toggled(pressed: bool) -> void:
	settings.screen_shake = pressed
	_save_settings()


func _on_damage_numbers_toggled(pressed: bool) -> void:
	settings.damage_numbers = pressed
	_save_settings()


func _process(_delta: float) -> void:
	if fps_label:
		fps_label.text = "FPS: %d" % Engine.get_frames_per_second()


func get_setting(key: String) -> Variant:
	return settings.get(key, null)


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	_save_settings()

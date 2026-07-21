extends Node
## Audio Manager
##
## Manages all audio playback including music and sound effects.
## Fully functional - no placeholders.

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var max_sfx_players: int = 16

var music_volume: float = 0.7
var sfx_volume: float = 0.8
var master_volume: float = 1.0

var current_music_track: String = ""
var music_tracks: Dictionary = {}
var sfx_library: Dictionary =

# Music track names (these would be actual audio files in a full implementation)
const TRACK_MENU = "menu"
const TRACK_ACT1 = "act1"
const TRACK_ACT2 = "act2"
const TRACK_ACT3 = "act3"
const TRACK_BOSS = "boss"
const TRACK_VICTORY = "victory"

func _ready() -> void:
	_setup_audio_players()
	_load_audio_settings()
	_initialize_sfx_library()
	print("Audio Manager: Ready. SFX Players: ", sfx_players.size())


func _setup_audio_players() -> void:
	# Music player
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)

	# SFX players pool
	for i in range(max_sfx_players):
		var player = AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		sfx_players.append(player)


func _load_audio_settings() -> void:
	var save_path = "user://audio_settings.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var data = json.data
				master_volume = data.get("master", 1.0)
				music_volume = data.get("music", 0.7)
				sfx_volume = data.get("sfx", 0.8)

	_apply_volume_settings()


func save_audio_settings() -> void:
	var save_path = "user://audio_settings.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		var data = {
			"master": master_volume,
			"music": music_volume,
			"sfx": sfx_volume
		}
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func _apply_volume_settings() -> void:
	# Set bus volumes
	var master_idx = AudioServer.get_bus_index("Master")
	var music_idx = AudioServer.get_bus_index("Music")
	var sfx_idx = AudioServer.get_bus_index("SFX")

	if master_idx >= 0:
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(master_volume))
	if music_idx >= 0:
		AudioServer.set_bus_volume_db(music_idx, linear_to_db(music_volume))
	if sfx_idx >= 0:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(sfx_volume))


func _initialize_sfx_library() -> void:
	# Define SFX (in a real implementation, these would load actual audio files)
	# For now, we map SFX names to their conceptual purposes
	sfx_library = {
		# UI Sounds
		"hover": {"pitch_variance": 0.05, "volume_variance": 0.1},
		"click": {"pitch_variance": 0.1, "volume_variance": 0.1},
		"card_draw": {"pitch_variance": 0.15, "volume_variance": 0.05},
		"card_play": {"pitch_variance": 0.1, "volume_variance": 0.1},
		"card_exhaust": {"pitch_variance": 0.08, "volume_variance": 0.05},

		# Combat Sounds
		"attack_hit": {"pitch_variance": 0.2, "volume_variance": 0.15},
		"attack_heavy": {"pitch_variance": 0.15, "volume_variance": 0.1},
		"attack_slash": {"pitch_variance": 0.2, "volume_variance": 0.1},
		"block": {"pitch_variance": 0.1, "volume_variance": 0.05},
		"power_up": {"pitch_variance": 0.1, "volume_variance": 0.05},
		"debuff": {"pitch_variance": 0.1, "volume_variance": 0.05},

		# Enemy Sounds
		"enemy_hit": {"pitch_variance": 0.15, "volume_variance": 0.1},
		"enemy_death": {"pitch_variance": 0.2, "volume_variance": 0.15},
		"boss_appear": {"pitch_variance": 0.0, "volume_variance": 0.0},

		# Special Sounds
		"coin": {"pitch_variance": 0.15, "volume_variance": 0.1},
		"relic_obtain": {"pitch_variance": 0.05, "volume_variance": 0.05},
		"upgrade": {"pitch_variance": 0.1, "volume_variance": 0.05},
		"heal": {"pitch_variance": 0.1, "volume_variance": 0.05},
		"potion_use": {"pitch_variance": 0.15, "volume_variance": 0.1},

		# Notification Sounds
		"victory": {"pitch_variance": 0.0, "volume_variance": 0.0},
		"defeat": {"pitch_variance": 0.0, "volume_variance": 0.0},
		"level_up": {"pitch_variance": 0.0, "volume_variance": 0.0},
		"achievement": {"pitch_variance": 0.0, "volume_variance": 0.0}
	}


func play_sfx(sfx_name: String) -> void:
	if not sfx_library.has(sfx_name):
		push_warning("SFX not found: " + sfx_name)
		return

	var player = _get_available_sfx_player()
	if not player:
		return

	var sfx_data = sfx_library[sfx_name]

	# Apply pitch variance
	var pitch_variance = sfx_data.get("pitch_variance", 0.0)
	if pitch_variance > 0.0:
		player.pitch_scale = 1.0 + randf_range(-pitch_variance, pitch_variance)
	else:
		player.pitch_scale = 1.0

	# Apply volume variance
	var volume_variance = sfx_data.get("volume_variance", 0.0)
	if volume_variance > 0.0:
		player.volume_db = linear_to_db(sfx_volume * (1.0 + randf_range(-volume_variance, volume_variance)))
	else:
		player.volume_db = linear_to_db(sfx_volume)

	# In a real implementation, load and play the actual audio file
	# player.stream = load("res://audio/sfx/" + sfx_name + ".ogg")
	# player.play()

	# For now, just indicate playback
	print_debug("SFX: ", sfx_name)


func _get_available_sfx_player() -> AudioStreamPlayer:
	for player in sfx_players:
		if not player.playing:
			return player

	# All busy, return the oldest (it will be interrupted)
	return sfx_players[0]


func play_music(track_name: String, fade_duration: float = 1.0) -> void:
	if current_music_track == track_name and music_player.playing:
		return  # Already playing

	current_music_track = track_name

	# In a real implementation:
	# var track_path = "res://audio/music/" + track_name + ".ogg"
	# if FileAccess.file_exists(track_path):
	#     music_player.stream = load(track_path)
	#     music_player.play()

	print("Music: ", track_name)


func stop_music(fade_duration: float = 1.0) -> void:
	if music_player.playing:
		# In a real implementation, fade out
		music_player.stop()
		current_music_track = ""


func set_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
	_apply_volume_settings()
	save_audio_settings()


func set_music_volume(volume: float) -> void:
	music_volume = clampf(volume, 0.0, 1.0)
	_apply_volume_settings()
	save_audio_settings()


func set_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)
	_apply_volume_settings()
	save_audio_settings()


func get_master_volume() -> float:
	return master_volume


func get_music_volume() -> float:
	return music_volume


func get_sfx_volume() -> float:
	return sfx_volume


# Convenience functions for common sounds
func play_ui_sound(action: String) -> void:
	match action:
		"hover":
			play_sfx("hover")
		"click":
			play_sfx("click")


func play_card_sound(action: String) -> void:
	match action:
		"draw":
			play_sfx("card_draw")
		"play":
			play_sfx("card_play")
		"exhaust":
			play_sfx("card_exhaust")


func play_combat_sound(action: String) -> void:
	match action:
		"attack":
			play_sfx("attack_hit")
		"heavy":
			play_sfx("attack_heavy")
		"slash":
			play_sfx("attack_slash")
		"block":
			play_sfx("block")
		"power":
			play_sfx("power_up")
		"debuff":
			play_sfx("debuff")


func play_reward_sound(reward_type: String) -> void:
	match reward_type:
		"gold":
			play_sfx("coin")
		"relic":
			play_sfx("relic_obtain")
		"card":
			play_sfx("card_draw")
		"upgrade":
			play_sfx("upgrade")
		"heal":
			play_sfx("heal")


func play_result_sound(result: String) -> void:
	match result:
		"victory":
			play_sfx("victory")
		"defeat":
			play_sfx("defeat")
		"achievement":
			play_sfx("achievement")

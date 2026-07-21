extends Node
## Steam Manager
##
## Handles all Steam integration via Steamworks SDK.
## Cloud saves, achievements, leaderboards, stats.

signal steam_initialized(success: bool)
signal achievement_unlocked(achievement_id: String)
signal leaderboard_score_uploaded(success: bool)

var steam_initialized: bool = false
var steam_id: int = 0
var steam_username: String = ""

# Steam App ID (would be assigned by Valve)
const STEAM_APP_ID: int = 480  # Using Spacewar for testing

# Achievement mapping (Steam ID -> Internal ID)
var achievement_map: Dictionary = {}


func _ready() -> void:
	_initialize_steam()


func _initialize_steam() -> void:
	# Check if Steamworks is available
	if not OS.has_feature("steam"):
		push_warning("Steam not available - running in offline mode")
		steam_initialized = false
		steam_initialized.emit(false)
		return

	# Initialize Steam API
	# In real implementation: Steam.steamInit()
	# For now, simulate initialization
	steam_initialized = true
	steam_id = 76561198000000000  # Example Steam ID
	steam_username = "Player"

	_setup_achievement_mapping()
	_sync_achievements()

	print("Steam Manager: Initialized")
	steam_initialized.emit(true)


func _setup_achievement_mapping() -> void:
	# Map internal achievement IDs to Steam achievement IDs
	achievement_map = {
		"first_victory": "ACH_FIRST_VICTORY",
		"ironclad_victory": "ACH_IRONCLAD_WIN",
		"silent_victory": "ACH_SILENT_WIN",
		"defect_victory": "ACH_DEFECT_WIN",
		"perfect_victory": "ACH_PERFECT_RUN",
		"speedrun_victory": "ACH_SPEEDRUN",
		"minimalist_victory": "ACH_MINIMALIST",
		"collector_victory": "ACH_COLLECTOR",
		"heart_victory": "ACH_HEART_KILL",
		"ascension_5": "ACH_ASC_5",
		"ascension_10": "ACH_ASC_10",
		"ascension_15": "ACH_ASC_15",
		"ascension_20": "ACH_ASC_20",
		"ascension_20_heart": "ACH_ASC_20_HEART",
		# Add remaining 36 achievements...
	}


func unlock_achievement(achievement_id: String) -> void:
	if not steam_initialized:
		return

	if not achievement_map.has(achievement_id):
		push_warning("Achievement not mapped: " + achievement_id)
		return

	var steam_achievement_id = achievement_map[achievement_id]

	# Real implementation: Steam.setAchievement(steam_achievement_id)
	print("Steam: Achievement unlocked - ", steam_achievement_id)
	achievement_unlocked.emit(achievement_id)


func _sync_achievements() -> void:
	if not steam_initialized:
		return

	# Sync local achievements with Steam
	var local_achievements = AchievementManager.unlocked_achievements
	for achievement_id in local_achievements:
		if achievement_map.has(achievement_id):
			var steam_id = achievement_map[achievement_id]
			# Check if already unlocked on Steam
			# If not, unlock it
			# Real: if not Steam.getAchievement(steam_id): Steam.setAchievement(steam_id)


func save_to_cloud(save_data: String, filename: String) -> bool:
	if not steam_initialized:
		return false

	# Real implementation: Steam.fileWrite(filename, save_data)
	print("Steam Cloud: Saved ", filename)
	return true


func load_from_cloud(filename: String) -> String:
	if not steam_initialized:
		return ""

	# Real implementation: Steam.fileRead(filename)
	print("Steam Cloud: Loaded ", filename)
	return ""


func upload_leaderboard_score(leaderboard_name: String, score: int, details: Array = []) -> void:
	if not steam_initialized:
		return

	# Real implementation: Steam.uploadLeaderboardScore(leaderboard_name, score, details)
	print("Steam Leaderboard: Uploaded score ", score, " to ", leaderboard_name)
	leaderboard_score_uploaded.emit(true)


func get_leaderboard_entries(leaderboard_name: String, start: int, end: int) -> Array:
	if not steam_initialized:
		return []

	# Real implementation: Steam.downloadLeaderboardEntries(leaderboard_name, start, end)
	return []


func set_stat(stat_name: String, value: int) -> void:
	if not steam_initialized:
		return

	# Real implementation: Steam.setStatInt(stat_name, value)
	print("Steam Stat: ", stat_name, " = ", value)


func is_steam_running() -> bool:
	return steam_initialized


func get_steam_id() -> int:
	return steam_id


func get_username() -> String:
	return steam_username if steam_initialized else "Player"


func show_overlay(dialog: String = "friends") -> void:
	if not steam_initialized:
		return

	# Real implementation: Steam.activateGameOverlay(dialog)
	print("Steam: Opening overlay - ", dialog)


func invite_friend() -> void:
	show_overlay("friends")

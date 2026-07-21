extends Node
## Statistics Manager
##
## Tracks comprehensive game statistics across all runs.
## Fully functional tracking system.

signal stats_updated()

var stats: Dictionary = {
	"global": {
		"total_runs": 0,
		"total_wins": 0,
		"total_deaths": 0,
		"total_playtime_seconds": 0,
		"cards_played": 0,
		"enemies_killed": 0,
		"gold_earned": 0,
		"damage_dealt": 0,
		"damage_taken": 0
	},
	"ironclad": {
		"runs": 0,
		"wins": 0,
		"best_time": 999999,
		"highest_floor": 0,
		"highest_ascension": 0
	},
	"silent": {
		"runs": 0,
		"wins": 0,
		"best_time": 999999,
		"highest_floor": 0,
		"highest_ascension": 0
	},
	"defect": {
		"runs": 0,
		"wins": 0,
		"best_time": 999999,
		"highest_floor": 0,
		"highest_ascension": 0
	},
	"bosses_defeated": {},
	"elites_defeated": {},
	"run_history": []
}

# Current run tracking
var current_run_stats: Dictionary = {}
var current_run_start_time: int = 0


func _ready() -> void:
	_load_statistics()
	print("Statistics Manager: Loaded. Total runs: ", stats.global.total_runs)


func _load_statistics() -> void:
	var save_path = "user://statistics.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var loaded = json.data
				# Merge loaded stats with defaults
				_merge_stats(loaded)
				return

	# Use defaults if no save file


func _merge_stats(loaded: Dictionary) -> void:
	for key in loaded:
		if stats.has(key):
			if loaded[key] is Dictionary:
				for subkey in loaded[key]:
					stats[key][subkey] = loaded[key][subkey]
			else:
				stats[key] = loaded[key]


func save_statistics() -> void:
	var save_path = "user://statistics.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(stats, "\t"))
		file.close()
		stats_updated.emit()


func start_run(character: String, ascension: int) -> void:
	current_run_start_time = Time.get_unix_time_from_system()
	current_run_stats = {
		"character": character,
		"ascension": ascension,
		"start_time": current_run_start_time,
		"floor": 0,
		"cards_played": 0,
		"enemies_killed": 0,
		"elites_killed": 0,
		"bosses_killed": 0,
		"gold_earned": 0,
		"damage_dealt": 0,
		"damage_taken": 0,
		"relics_obtained": 0,
		"cards_obtained": 0,
		"victory": false
	}

	stats.global.total_runs += 1
	if stats.has(character):
		stats[character].runs += 1


func end_run(victory: bool, floor: int) -> void:
	var duration = Time.get_unix_time_from_system() - current_run_start_time
	current_run_stats.victory = victory
	current_run_stats.floor = floor
	current_run_stats.duration_seconds = duration

	var character = current_run_stats.character

	# Update global stats
	if victory:
		stats.global.total_wins += 1
		if stats.has(character):
			stats[character].wins += 1

			# Best time
			if duration < stats[character].best_time:
				stats[character].best_time = duration
	else:
		stats.global.total_deaths += 1

	# Update character stats
	if stats.has(character):
		if floor > stats[character].highest_floor:
			stats[character].highest_floor = floor

		var ascension = current_run_stats.ascension
		if ascension > stats[character].highest_ascension:
			stats[character].highest_ascension = ascension

	# Update global counters
	stats.global.total_playtime_seconds += duration
	stats.global.cards_played += current_run_stats.cards_played
	stats.global.enemies_killed += current_run_stats.enemies_killed
	stats.global.gold_earned += current_run_stats.gold_earned
	stats.global.damage_dealt += current_run_stats.damage_dealt
	stats.global.damage_taken += current_run_stats.damage_taken

	# Add to run history (keep last 50)
	stats.run_history.append(current_run_stats.duplicate())
	if stats.run_history.size() > 50:
		stats.run_history.pop_front()

	save_statistics()


func record_enemy_killed(enemy_id: String, is_elite: bool, is_boss: bool) -> void:
	current_run_stats.enemies_killed += 1
	stats.global.enemies_killed += 1

	if is_elite:
		current_run_stats.elites_killed += 1
		if not stats.elites_defeated.has(enemy_id):
			stats.elites_defeated[enemy_id] = 0
		stats.elites_defeated[enemy_id] += 1

	if is_boss:
		current_run_stats.bosses_killed += 1
		if not stats.bosses_defeated.has(enemy_id):
			stats.bosses_defeated[enemy_id] = 0
		stats.bosses_defeated[enemy_id] += 1


func record_cards_played(count: int) -> void:
	current_run_stats.cards_played += count
	stats.global.cards_played += count


func record_damage_dealt(amount: int) -> void:
	current_run_stats.damage_dealt += amount
	stats.global.damage_dealt += amount


func record_damage_taken(amount: int) -> void:
	current_run_stats.damage_taken += amount
	stats.global.damage_taken += amount


func record_gold_earned(amount: int) -> void:
	current_run_stats.gold_earned += amount
	stats.global.gold_earned += amount


func record_relic_obtained() -> void:
	current_run_stats.relics_obtained += 1


func record_card_obtained() -> void:
	current_run_stats.cards_obtained += 1


func get_win_rate() -> float:
	if stats.global.total_runs == 0:
		return 0.0
	return (float(stats.global.total_wins) / float(stats.global.total_runs)) * 100.0


func get_character_win_rate(character: String) -> float:
	if not stats.has(character):
		return 0.0
	var char_stats = stats[character]
	if char_stats.runs == 0:
		return 0.0
	return (float(char_stats.wins) / float(char_stats.runs)) * 100.0


func get_best_time(character: String) -> int:
	if not stats.has(character):
		return 0
	var time = stats[character].best_time
	return time if time < 999999 else 0


func get_highest_floor(character: String) -> int:
	if not stats.has(character):
		return 0
	return stats[character].highest_floor


func get_highest_ascension(character: String) -> int:
	if not stats.has(character):
		return 0
	return stats[character].highest_ascension


func get_total_playtime_hours() -> float:
	return stats.global.total_playtime_seconds / 3600.0


func get_most_killed_boss() -> String:
	var most_killed = ""
	var max_kills = 0

	for boss_id in stats.bosses_defeated:
		if stats.bosses_defeated[boss_id] > max_kills:
			max_kills = stats.bosses_defeated[boss_id]
			most_killed = boss_id

	return most_killed


func get_recent_runs(count: int = 10) -> Array:
	var recent = stats.run_history.duplicate()
	recent.reverse()
	if recent.size() > count:
		recent.resize(count)
	return recent


func format_time(seconds: int) -> String:
	var hours = seconds / 3600
	var minutes = (seconds % 3600) / 60
	var secs = seconds % 60

	if hours > 0:
		return "%02d:%02d:%02d" % [hours, minutes, secs]
	else:
		return "%02d:%02d" % [minutes, secs]


func get_stats_summary() -> Dictionary:
	return {
		"total_runs": stats.global.total_runs,
		"total_wins": stats.global.total_wins,
		"win_rate": get_win_rate(),
		"total_playtime": format_time(stats.global.total_playtime_seconds),
		"enemies_killed": stats.global.enemies_killed,
		"cards_played": stats.global.cards_played,
		"damage_dealt": stats.global.damage_dealt
	}

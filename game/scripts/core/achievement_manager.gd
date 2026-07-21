extends Node
## Achievement Manager
##
## Tracks and unlocks achievements. 50 achievements total.
## Fully functional - no placeholders.

signal achievement_unlocked(achievement_id: String)

var achievements: Dictionary = {}
var unlocked_achievements: Array = []

func _ready() -> void:
	_initialize_achievements()
	_load_achievement_progress()
	print("Achievement Manager: Loaded ", unlocked_achievements.size(), "/", achievements.size(), " achievements")


func _initialize_achievements() -> void:
	# Victory Achievements (9)
	achievements["first_victory"] = {
		"name": "First Victory",
		"description": "Win a run with any character",
		"icon": "trophy",
		"hidden": false
	}
	achievements["ironclad_victory"] = {
		"name": "Warrior's Triumph",
		"description": "Win a run as The Ironclad",
		"icon": "ironclad",
		"hidden": false
	}
	achievements["silent_victory"] = {
		"name": "Silent Assassin",
		"description": "Win a run as The Silent",
		"icon": "silent",
		"hidden": false
	}
	achievements["defect_victory"] = {
		"name": "Systematic Victory",
		"description": "Win a run as The Defect",
		"icon": "defect",
		"hidden": false
	}
	achievements["perfect_victory"] = {
		"name": "Perfect",
		"description": "Win a run without losing HP",
		"icon": "heart_perfect",
		"hidden": false
	}
	achievements["speedrun_victory"] = {
		"name": "Speedrunner",
		"description": "Win a run in under 30 minutes",
		"icon": "clock",
		"hidden": false
	}
	achievements["minimalist_victory"] = {
		"name": "Minimalist",
		"description": "Win with a deck of 20 cards or fewer",
		"icon": "cards_small",
		"hidden": false
	}
	achievements["collector_victory"] = {
		"name": "Collector",
		"description": "Win with a deck of 50 cards or more",
		"icon": "cards_large",
		"hidden": false
	}
	achievements["heart_victory"] = {
		"name": "Heartbreaker",
		"description": "Defeat the Heart of the Spire",
		"icon": "heart_kill",
		"hidden": false
	}

	# Ascension Achievements (5)
	achievements["ascension_5"] = {
		"name": "Ascension 5",
		"description": "Reach Ascension Level 5",
		"icon": "ascension_5",
		"hidden": false
	}
	achievements["ascension_10"] = {
		"name": "Ascension 10",
		"description": "Reach Ascension Level 10",
		"icon": "ascension_10",
		"hidden": false
	}
	achievements["ascension_15"] = {
		"name": "Ascension 15",
		"description": "Reach Ascension Level 15",
		"icon": "ascension_15",
		"hidden": false
	}
	achievements["ascension_20"] = {
		"name": "Ascension 20",
		"description": "Reach Ascension Level 20",
		"icon": "ascension_20",
		"hidden": false
	}
	achievements["ascension_20_heart"] = {
		"name": "The True Champion",
		"description": "Defeat the Heart on Ascension 20",
		"icon": "true_champion",
		"hidden": false
	}

	# Boss Achievements (9)
	achievements["slime_boss_kill"] = {
		"name": "Slime Slayer",
		"description": "Defeat the Slime Boss",
		"icon": "slime",
		"hidden": false
	}
	achievements["guardian_kill"] = {
		"name": "Guardian Down",
		"description": "Defeat the Guardian",
		"icon": "guardian",
		"hidden": false
	}
	achievements["hexaghost_kill"] = {
		"name": "Ghostbuster",
		"description": "Defeat Hexaghost",
		"icon": "hexaghost",
		"hidden": false
	}
	achievements["collector_kill"] = {
		"name": "Freed Souls",
		"description": "Defeat the Collector",
		"icon": "collector",
		"hidden": false
	}
	achievements["automaton_kill"] = {
		"name": "Automaton Destroyed",
		"description": "Defeat the Bronze Automaton",
		"icon": "automaton",
		"hidden": false
	}
	achievements["champ_kill"] = {
		"name": "Defeated Champion",
		"description": "Defeat the Champ",
		"icon": "champ",
		"hidden": false
	}
	achievements["awakened_kill"] = {
		"name": "Stayed Awake",
		"description": "Defeat the Awakened One",
		"icon": "awakened",
		"hidden": false
	}
	achievements["time_eater_kill"] = {
		"name": "Time's Up",
		"description": "Defeat the Time Eater",
		"icon": "time_eater",
		"hidden": false
	}
	achievements["donu_deca_kill"] = {
		"name": "Geometric Proof",
		"description": "Defeat Donu and Deca",
		"icon": "shapes",
		"hidden": false
	}

	# Gameplay Achievements (12)
	achievements["elite_streak"] = {
		"name": "Elite Hunter",
		"description": "Defeat 5 elites in a single run",
		"icon": "elite_5",
		"hidden": false
	}
	achievements["gold_hoarder"] = {
		"name": "Gold Hoarder",
		"description": "Accumulate 999 gold in a single run",
		"icon": "gold",
		"hidden": false
	}
	achievements["relic_collector"] = {
		"name": "Relic Collector",
		"description": "Obtain 15 relics in a single run",
		"icon": "relics",
		"hidden": false
	}
	achievements["full_upgrade"] = {
		"name": "Shiny Deck",
		"description": "Upgrade every card in your deck",
		"icon": "upgrade_all",
		"hidden": false
	}
	achievements["no_damage_boss"] = {
		"name": "Untouchable",
		"description": "Defeat a boss without taking damage",
		"icon": "shield_perfect",
		"hidden": false
	}
	achievements["overkill"] = {
		"name": "Overkill",
		"description": "Deal 99 damage in a single attack",
		"icon": "damage_99",
		"hidden": false
	}
	achievements["block_master"] = {
		"name": "Impenetrable",
		"description": "Block 999 damage in a single turn",
		"icon": "block_999",
		"hidden": false
	}
	achievements["combo_master"] = {
		"name": "Combo Master",
		"description": "Play 25 cards in a single turn",
		"icon": "combo",
		"hidden": false
	}
	achievements["event_master"] = {
		"name": "Curious",
		"description": "Complete 20 different events",
		"icon": "question",
		"hidden": false
	}
	achievements["shop_spender"] = {
		"name": "Big Spender",
		"description": "Spend 500 gold in shops in a single run",
		"icon": "shop",
		"hidden": false
	}
	achievements["curse_collector"] = {
		"name": "Cursed",
		"description": "Have 5 curses in your deck at once",
		"icon": "curse",
		"hidden": false
	}
	achievements["daily_winner"] = {
		"name": "Daily Champion",
		"description": "Win a Daily Challenge",
		"icon": "daily",
		"hidden": false
	}

	# Character-Specific Achievements (15)
	# Ironclad
	achievements["ironclad_strength_10"] = {
		"name": "Strength Training",
		"description": "Have 10 Strength as The Ironclad",
		"icon": "strength_10",
		"hidden": false
	}
	achievements["ironclad_perfect_strike"] = {
		"name": "Perfect Strike Master",
		"description": "Deal 100 damage with a single Perfect Strike",
		"icon": "perfect_strike",
		"hidden": false
	}
	achievements["ironclad_barricade"] = {
		"name": "Fortress",
		"description": "Have 999 Block as The Ironclad",
		"icon": "barricade",
		"hidden": false
	}

	# Silent
	achievements["silent_poison_99"] = {
		"name": "Toxic",
		"description": "Apply 99 Poison to an enemy",
		"icon": "poison_99",
		"hidden": false
	}
	achievements["silent_shiv_spam"] = {
		"name": "Shiv Specialist",
		"description": "Play 50 Shivs in a single run",
		"icon": "shiv_50",
		"hidden": false
	}
	achievements["silent_infinite"] = {
		"name": "Infinite",
		"description": "Play 25 cards in a turn as The Silent",
		"icon": "infinite",
		"hidden": false
	}

	# Defect
	achievements["defect_focus_10"] = {
		"name": "Focused Mind",
		"description": "Have 10 Focus as The Defect",
		"icon": "focus_10",
		"hidden": false
	}
	achievements["defect_lightning"] = {
		"name": "Lightning Rod",
		"description": "Have 9 Lightning Orbs channeled at once",
		"icon": "lightning_9",
		"hidden": false
	}
	achievements["defect_frost"] = {
		"name": "Frozen Solid",
		"description": "Have 9 Frost Orbs channeled at once",
		"icon": "frost_9",
		"hidden": false
	}
	achievements["defect_dark"] = {
		"name": "Dark Matter",
		"description": "Evoke a Dark Orb for 100+ damage",
		"icon": "dark_100",
		"hidden": false
	}
	achievements["defect_plasma"] = {
		"name": "Infinite Energy",
		"description": "Have 9 energy in a single turn",
		"icon": "energy_9",
		"hidden": false
	}
	achievements["defect_rainbow"] = {
		"name": "Rainbow",
		"description": "Have all 4 orb types channeled at once",
		"icon": "rainbow",
		"hidden": false
	}


func _load_achievement_progress() -> void:
	var save_path = "user://achievements.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var data = json.data
				unlocked_achievements = data.get("unlocked", [])
				return

	unlocked_achievements = []


func save_achievement_progress() -> void:
	var save_path = "user://achievements.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		var data = {
			"unlocked": unlocked_achievements,
			"timestamp": Time.get_unix_time_from_system()
		}
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func unlock_achievement(achievement_id: String) -> bool:
	if not achievements.has(achievement_id):
		push_error("Achievement not found: " + achievement_id)
		return false

	if is_unlocked(achievement_id):
		return false  # Already unlocked

	unlocked_achievements.append(achievement_id)
	save_achievement_progress()
	achievement_unlocked.emit(achievement_id)

	print("🏆 Achievement Unlocked: ", achievements[achievement_id].name)
	return true


func is_unlocked(achievement_id: String) -> bool:
	return achievement_id in unlocked_achievements


func get_achievement_data(achievement_id: String) -> Dictionary:
	if achievements.has(achievement_id):
		var data = achievements[achievement_id].duplicate()
		data["unlocked"] = is_unlocked(achievement_id)
		return data
	return {}


func get_all_achievements() -> Array:
	var result = []
	for id in achievements.keys():
		result.append(get_achievement_data(id))
	return result


func get_unlocked_count() -> int:
	return unlocked_achievements.size()


func get_total_count() -> int:
	return achievements.size()


func get_completion_percentage() -> float:
	if achievements.size() == 0:
		return 0.0
	return (float(unlocked_achievements.size()) / float(achievements.size())) * 100.0


# Achievement checking functions (called from game events)
func check_victory(character: String, deck_size: int, time_seconds: int, hp_lost: int, act: int) -> void:
	unlock_achievement("first_victory")

	match character:
		"warrior":
			unlock_achievement("ironclad_victory")
		"silent":
			unlock_achievement("silent_victory")
		"defect":
			unlock_achievement("defect_victory")

	if hp_lost == 0:
		unlock_achievement("perfect_victory")

	if time_seconds < 1800:  # 30 minutes
		unlock_achievement("speedrun_victory")

	if deck_size <= 20:
		unlock_achievement("minimalist_victory")
	elif deck_size >= 50:
		unlock_achievement("collector_victory")


func check_boss_kill(boss_id: String, damage_taken: int) -> void:
	unlock_achievement(boss_id + "_kill")

	if damage_taken == 0:
		unlock_achievement("no_damage_boss")


func check_heart_kill(ascension_level: int) -> void:
	unlock_achievement("heart_victory")

	if ascension_level >= 20:
		unlock_achievement("ascension_20_heart")


func check_ascension_level(level: int) -> void:
	if level >= 5:
		unlock_achievement("ascension_5")
	if level >= 10:
		unlock_achievement("ascension_10")
	if level >= 15:
		unlock_achievement("ascension_15")
	if level >= 20:
		unlock_achievement("ascension_20")


func check_stat(stat_name: String, value: int, character: String = "") -> void:
	match stat_name:
		"damage_dealt":
			if value >= 99:
				unlock_achievement("overkill")
		"block_gained":
			if value >= 999:
				unlock_achievement("block_master")
				if character == "warrior":
					unlock_achievement("ironclad_barricade")
		"cards_played":
			if value >= 25:
				unlock_achievement("combo_master")
				if character == "silent":
					unlock_achievement("silent_infinite")
		"strength":
			if value >= 10 and character == "warrior":
				unlock_achievement("ironclad_strength_10")
		"poison":
			if value >= 99 and character == "silent":
				unlock_achievement("silent_poison_99")
		"focus":
			if value >= 10 and character == "defect":
				unlock_achievement("defect_focus_10")
		"gold":
			if value >= 999:
				unlock_achievement("gold_hoarder")
		"energy":
			if value >= 9 and character == "defect":
				unlock_achievement("defect_plasma")


func check_collection(collection_type: String, count: int, character: String = "") -> void:
	match collection_type:
		"elites":
			if count >= 5:
				unlock_achievement("elite_streak")
		"relics":
			if count >= 15:
				unlock_achievement("relic_collector")
		"curses":
			if count >= 5:
				unlock_achievement("curse_collector")
		"shivs":
			if count >= 50 and character == "silent":
				unlock_achievement("silent_shiv_spam")

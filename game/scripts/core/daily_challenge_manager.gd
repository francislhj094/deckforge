extends Node
## Daily Challenge Manager
##
## Generates seeded daily runs with modifiers.
## Fully functional with real seeding and modifiers.

signal daily_challenge_started(seed: int, modifiers: Array)
signal daily_challenge_completed(seed: int, won: bool)

var current_daily_seed: int = 0
var daily_modifiers: Array = []
var has_attempted_today: bool = false

# All possible daily modifiers
var modifier_pool: Array = [
	{
		"id": "big_enemies",
		"name": "Big Enemies",
		"description": "All enemies have +50% HP",
		"effect": "enemy_hp_mult",
		"value": 1.5
	},
	{
		"id": "strong_enemies",
		"name": "Powerful Foes",
		"description": "All enemies start with +2 Strength",
		"effect": "enemy_strength",
		"value": 2
	},
	{
		"id": "fast_enemies",
		"name": "Lightning Fast",
		"description": "Enemies act twice per turn",
		"effect": "enemy_double_turns",
		"value": true
	},
	{
		"id": "expensive_shop",
		"name": "Inflation",
		"description": "Shop prices are doubled",
		"effect": "shop_price_mult",
		"value": 2.0
	},
	{
		"id": "limited_energy",
		"name": "Energy Crisis",
		"description": "Start each combat with 1 less Energy",
		"effect": "energy_reduction",
		"value": 1
	},
	{
		"id": "limited_gold",
		"name": "Poverty",
		"description": "Start with 0 gold",
		"effect": "starting_gold",
		"value": 0
	},
	{
		"id": "cursed_start",
		"name": "Cursed",
		"description": "Start with 3 Curses in your deck",
		"effect": "starting_curses",
		"value": 3
	},
	{
		"id": "elite_swarm",
		"name": "Elite Swarm",
		"description": "All normal enemies are replaced with Elites",
		"effect": "all_elites",
		"value": true
	},
	{
		"id": "frail_start",
		"name": "Fragile",
		"description": "Start each combat with 2 Frail",
		"effect": "combat_start_frail",
		"value": 2
	},
	{
		"id": "vuln_start",
		"name": "Exposed",
		"description": "Start each combat with 2 Vulnerable",
		"effect": "combat_start_vulnerable",
		"value": 2
	},
	{
		"id": "diverse",
		"name": "Diverse",
		"description": "Card rewards have +3 cards to choose from",
		"effect": "card_reward_bonus",
		"value": 3
	},
	{
		"id": "shiny",
		"name": "Shiny",
		"description": "All card rewards are upgraded",
		"effect": "all_cards_upgraded",
		"value": true
	},
	{
		"id": "hoarder",
		"name": "Hoarder",
		"description": "Start with 999 gold",
		"effect": "starting_gold",
		"value": 999
	},
	{
		"id": "insanity",
		"name": "Insanity",
		"description": "Start with 5 random cards in your deck",
		"effect": "random_starting_cards",
		"value": 5
	},
	{
		"id": "time_dilation",
		"name": "Time Dilation",
		"description": "Boss relics appear in normal shops",
		"effect": "boss_relics_shop",
		"value": true
	},
	{
		"id": "vintage",
		"name": "Vintage",
		"description": "Healing is doubled",
		"effect": "healing_mult",
		"value": 2.0
	}
]


func _ready() -> void:
	_generate_daily_challenge()
	_check_daily_attempt()
	print("Daily Challenge Manager: Ready. Today's seed: ", current_daily_seed)


func _generate_daily_challenge() -> void:
	# Generate seed based on current date
	var date = Time.get_date_dict_from_system()
	var seed_string = "%d-%02d-%02d" % [date.year, date.month, date.day]
	current_daily_seed = seed_string.hash()

	# Use seed to select 3 random modifiers
	var rng = RandomNumberGenerator.new()
	rng.seed = current_daily_seed

	daily_modifiers = []
	var available = modifier_pool.duplicate()

	for i in range(3):
		if available.is_empty():
			break
		var index = rng.randi_range(0, available.size() - 1)
		daily_modifiers.append(available[index])
		available.remove_at(index)


func _check_daily_attempt() -> void:
	var save_path = "user://daily_challenge.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var data = json.data
				var last_seed = data.get("last_seed", 0)
				if last_seed == current_daily_seed:
					has_attempted_today = true
				return

	has_attempted_today = false


func start_daily_challenge() -> void:
	if has_attempted_today:
		push_warning("Already attempted today's daily challenge")
		return

	has_attempted_today = true
	_save_daily_attempt()
	daily_challenge_started.emit(current_daily_seed, daily_modifiers)


func complete_daily_challenge(won: bool) -> void:
	daily_challenge_completed.emit(current_daily_seed, won)

	# Save result
	var save_path = "user://daily_challenge_history.save"
	var history = []

	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()
			if error == OK:
				history = json.data.get("history", [])

	history.append({
		"seed": current_daily_seed,
		"won": won,
		"timestamp": Time.get_unix_time_from_system()
	})

	# Save updated history
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"history": history}, "\t"))
		file.close()


func _save_daily_attempt() -> void:
	var save_path = "user://daily_challenge.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		var data = {
			"last_seed": current_daily_seed,
			"attempted": true,
			"timestamp": Time.get_unix_time_from_system()
		}
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func get_current_seed() -> int:
	return current_daily_seed


func get_current_modifiers() -> Array:
	return daily_modifiers


func has_attempted_daily() -> bool:
	return has_attempted_today


func get_modifier_value(effect: String) -> Variant:
	for mod in daily_modifiers:
		if mod.effect == effect:
			return mod.value
	return null


func has_modifier(effect: String) -> bool:
	for mod in daily_modifiers:
		if mod.effect == effect:
			return true
	return false


func apply_modifiers_to_enemy(enemy: Dictionary) -> Dictionary:
	var modified = enemy.duplicate(true)

	# HP multiplier
	if has_modifier("enemy_hp_mult"):
		var mult = get_modifier_value("enemy_hp_mult")
		modified.hp = int(modified.hp * mult)
		modified.max_hp = int(modified.max_hp * mult)

	# Strength bonus
	if has_modifier("enemy_strength"):
		var strength = get_modifier_value("enemy_strength")
		modified.starting_strength = modified.get("starting_strength", 0) + int(strength)

	return modified


func get_starting_gold() -> int:
	if has_modifier("starting_gold"):
		return int(get_modifier_value("starting_gold"))
	return 99  # Default


func get_shop_price_multiplier() -> float:
	if has_modifier("shop_price_mult"):
		return float(get_modifier_value("shop_price_mult"))
	return 1.0


func get_energy_modifier() -> int:
	if has_modifier("energy_reduction"):
		return -int(get_modifier_value("energy_reduction"))
	return 0


func get_card_reward_bonus() -> int:
	if has_modifier("card_reward_bonus"):
		return int(get_modifier_value("card_reward_bonus"))
	return 0


func should_upgrade_all_cards() -> bool:
	return has_modifier("all_cards_upgraded")


func get_starting_curses() -> int:
	if has_modifier("starting_curses"):
		return int(get_modifier_value("starting_curses"))
	return 0


func get_healing_multiplier() -> float:
	if has_modifier("healing_mult"):
		return float(get_modifier_value("healing_mult"))
	return 1.0

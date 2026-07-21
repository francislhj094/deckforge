extends Node
## Ascension Manager
##
## Handles Ascension mode - increasing difficulty levels that modify the game.
## 20 Ascension levels with unique modifiers per level.

signal ascension_level_changed(level: int)

var current_ascension_level: int = 0
var max_ascension_level: int = 20

# Ascension modifiers database
var ascension_modifiers: Dictionary =


func _ready() -> void:
	_load_ascension_data()
	_load_player_ascension_progress()
	print("Ascension Manager: Loaded, Current Level: ", current_ascension_level)


func _load_ascension_data() -> void:
	# Define all 20 ascension levels with specific modifiers
	ascension_modifiers = {
		1: {
			"name": "Elite HP Increase",
			"description": "Elite enemies have +10% HP.",
			"effect": "elite_hp_multiplier",
			"value": 1.1
		},
		2: {
			"name": "Boss HP Increase",
			"description": "Boss enemies have +10% HP.",
			"effect": "boss_hp_multiplier",
			"value": 1.1
		},
		3: {
			"name": "Elite Extra Strength",
			"description": "Elite enemies start combat with +1 Strength.",
			"effect": "elite_start_strength",
			"value": 1
		},
		4: {
			"name": "Enemy Extra Strength",
			"description": "Normal enemies have +1 Strength.",
			"effect": "enemy_strength",
			"value": 1
		},
		5: {
			"name": "Healing Reduction",
			"description": "Rest sites heal 25% less HP.",
			"effect": "rest_heal_multiplier",
			"value": 0.75
		},
		6: {
			"name": "Starting Damage",
			"description": "Start each combat with 1 Vulnerable.",
			"effect": "combat_start_vulnerable",
			"value": 1
		},
		7: {
			"name": "Elite Extra HP",
			"description": "Elite enemies have +25% HP.",
			"effect": "elite_hp_multiplier",
			"value": 1.35  # Stacks with Asc 1
		},
		8: {
			"name": "Shop Price Increase",
			"description": "Shop prices are 10% higher.",
			"effect": "shop_price_multiplier",
			"value": 1.1
		},
		9: {
			"name": "Boss Extra Strength",
			"description": "Bosses start combat with +1 Strength.",
			"effect": "boss_start_strength",
			"value": 1
		},
		10: {
			"name": "Card Reward Reduction",
			"description": "Card rewards contain 1 fewer card.",
			"effect": "card_reward_reduction",
			"value": 1
		},
		11: {
			"name": "No Starting Relic",
			"description": "Your starting relic is replaced with Cursed Key, Darkstone Periapt, or Busted Crown.",
			"effect": "boss_relic_start",
			"value": true
		},
		12: {
			"name": "Enemy Extra HP",
			"description": "Normal enemies have +15% HP.",
			"effect": "enemy_hp_multiplier",
			"value": 1.15
		},
		13: {
			"name": "Enemy More Strength",
			"description": "Normal enemies have +50% more Strength.",
			"effect": "enemy_strength",
			"value": 2  # Total +2 Strength
		},
		14: {
			"name": "Elite Curse",
			"description": "Defeating elites adds a Curse to your deck.",
			"effect": "elite_curse",
			"value": true
		},
		15: {
			"name": "Healing Further Reduced",
			"description": "Rest sites heal 50% less HP total.",
			"effect": "rest_heal_multiplier",
			"value": 0.5  # Replaces Asc 5
		},
		16: {
			"name": "Starting Wounds",
			"description": "Start with 2 Wounds in your deck.",
			"effect": "starting_curses",
			"curses": ["wound", "wound"]
		},
		17: {
			"name": "Enemy Artifact",
			"description": "Normal enemies start with 1 Artifact.",
			"effect": "enemy_start_artifact",
			"value": 1
		},
		18: {
			"name": "Elite More HP",
			"description": "Elite enemies have +50% HP total.",
			"effect": "elite_hp_multiplier",
			"value": 1.5  # Replaces Asc 7
		},
		19: {
			"name": "Boss More HP",
			"description": "Boss enemies have +25% HP total.",
			"effect": "boss_hp_multiplier",
			"value": 1.35  # Stacks with Asc 2
		},
		20: {
			"name": "Perfect",
			"description": "Enemies start with 2 Strength. You take 5 damage at the end of each turn where you did not play any Skills.",
			"effect": "perfect_mode",
			"enemy_strength": 2,
			"skill_punishment": 5
		}
	}


func _load_player_ascension_progress() -> void:
	# Load from save file
	var save_path = "user://ascension_progress.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var data = json.data
				current_ascension_level = data.get("current_level", 0)
				return

	# Default: no ascension
	current_ascension_level = 0


func save_ascension_progress() -> void:
	var save_path = "user://ascension_progress.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		var data = {
			"current_level": current_ascension_level,
			"timestamp": Time.get_unix_time_from_system()
		}
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func set_ascension_level(level: int) -> void:
	current_ascension_level = clampi(level, 0, max_ascension_level)
	ascension_level_changed.emit(current_ascension_level)
	save_ascension_progress()


func get_ascension_level() -> int:
	return current_ascension_level


func unlock_next_ascension() -> bool:
	if current_ascension_level < max_ascension_level:
		current_ascension_level += 1
		save_ascension_progress()
		ascension_level_changed.emit(current_ascension_level)
		return true
	return false


func get_active_modifiers() -> Array:
	var active = []
	for i in range(1, current_ascension_level + 1):
		if ascension_modifiers.has(i):
			active.append(ascension_modifiers[i])
	return active


func get_modifier_value(effect: String) -> float:
	var value = 1.0
	for i in range(1, current_ascension_level + 1):
		if ascension_modifiers.has(i):
			var mod = ascension_modifiers[i]
			if mod.effect == effect:
				# Stack multipliers multiplicatively
				if effect.ends_with("_multiplier"):
					value *= mod.value
				else:
					value = mod.value
	return value


func has_modifier(effect: String) -> bool:
	for i in range(1, current_ascension_level + 1):
		if ascension_modifiers.has(i):
			var mod = ascension_modifiers[i]
			if mod.effect == effect:
				return true
	return false


func get_modifier_description(level: int) -> String:
	if ascension_modifiers.has(level):
		return ascension_modifiers[level].description
	return "Unknown modifier"


func apply_combat_start_modifiers(player: Node) -> void:
	# Apply modifiers at combat start
	if has_modifier("combat_start_vulnerable"):
		var amount = get_modifier_value("combat_start_vulnerable")
		# Apply vulnerable to player (implementation depends on combat system)
		pass


func apply_enemy_modifiers(enemy: Dictionary) -> Dictionary:
	var modified = enemy.duplicate(true)

	# HP modifiers
	if enemy.type == "elite":
		var mult = get_modifier_value("elite_hp_multiplier")
		modified.hp = int(modified.hp * mult)
		modified.max_hp = int(modified.max_hp * mult)
	elif enemy.type == "boss":
		var mult = get_modifier_value("boss_hp_multiplier")
		modified.hp = int(modified.hp * mult)
		modified.max_hp = int(modified.max_hp * mult)
	else:
		var mult = get_modifier_value("enemy_hp_multiplier")
		if mult != 1.0:
			modified.hp = int(modified.hp * mult)
			modified.max_hp = int(modified.max_hp * mult)

	# Strength modifiers
	var base_strength = 0
	if has_modifier("enemy_strength"):
		base_strength += int(get_modifier_value("enemy_strength"))

	if enemy.type == "elite" and has_modifier("elite_start_strength"):
		base_strength += int(get_modifier_value("elite_start_strength"))

	if enemy.type == "boss" and has_modifier("boss_start_strength"):
		base_strength += int(get_modifier_value("boss_start_strength"))

	if base_strength > 0:
		modified.starting_strength = base_strength

	# Artifact
	if enemy.type == "normal" and has_modifier("enemy_start_artifact"):
		modified.starting_artifact = int(get_modifier_value("enemy_start_artifact"))

	return modified


func get_rest_heal_amount(base_heal: int) -> int:
	var mult = get_modifier_value("rest_heal_multiplier")
	return int(base_heal * mult)


func get_shop_price(base_price: int) -> int:
	var mult = get_modifier_value("shop_price_multiplier")
	return int(base_price * mult)


func get_card_reward_count(base_count: int) -> int:
	if has_modifier("card_reward_reduction"):
		var reduction = int(get_modifier_value("card_reward_reduction"))
		return max(1, base_count - reduction)
	return base_count


func should_add_elite_curse() -> bool:
	return has_modifier("elite_curse")


func get_starting_curses() -> Array:
	if has_modifier("starting_curses"):
		for i in range(1, current_ascension_level + 1):
			if ascension_modifiers.has(i) and ascension_modifiers[i].effect == "starting_curses":
				return ascension_modifiers[i].curses
	return []


func should_replace_starting_relic() -> bool:
	return has_modifier("boss_relic_start")

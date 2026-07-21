extends Node
## Run state manager
##
## Manages the current run state: character, deck, relics, health, gold, map progress.
## Persists between scenes during a run, cleared on run end.

signal health_changed(current: int, maximum: int)
signal gold_changed(amount: int)
signal card_added_to_deck(card_id: String)
signal card_removed_from_deck(card_id: String)
signal card_upgraded(card_id: String)
signal relic_acquired(relic_id: String)
signal floor_advanced(floor: int)

# Character data
var character_id: String = ""
var character_name: String = ""
var max_hp: int = 80
var current_hp: int = 80

# Resources
var gold: int = 99
var current_floor: int = 1
var current_act: int = 1

# Deck (array of card IDs)
var deck: Array[String] = []
var master_deck: Array[String] = []  # Original deck for reference

# Relics (array of relic IDs)
var relics: Array[String] = []

# Map progress
var visited_nodes: Array[String] = []
var available_paths: Array = []

# Run stats
var enemies_defeated: int = 0
var elites_defeated: int = 0
var bosses_defeated: int = 0
var cards_played: int = 0
var damage_dealt: int = 0
var damage_taken: int = 0
var gold_earned: int = 0
var gold_spent: int = 0


func _ready() -> void:
	print("Run Manager: Initialized")


func start_new_run(char_id: String) -> void:
	_reset_run_state()
	character_id = char_id
	_initialize_character()
	print("Run Manager: Started new run with character '", character_name, "'")


func _reset_run_state() -> void:
	character_id = ""
	character_name = ""
	max_hp = 80
	current_hp = 80
	gold = 99
	current_floor = 1
	current_act = 1
	deck.clear()
	master_deck.clear()
	relics.clear()
	visited_nodes.clear()
	available_paths.clear()

	enemies_defeated = 0
	elites_defeated = 0
	bosses_defeated = 0
	cards_played = 0
	damage_dealt = 0
	damage_taken = 0
	gold_earned = 0
	gold_spent = 0


func _initialize_character() -> void:
	match character_id:
		"warrior":
			character_name = "The Ironclad"
			max_hp = 80
			current_hp = 80
			deck = ["strike", "strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend", "bash"]
			relics = ["burning_blood"]

		"rogue":
			character_name = "The Silent"
			max_hp = 70
			current_hp = 70
			deck = ["strike", "strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend", "defend",
					"survivor", "neutralize"]
			relics = ["ring_of_the_snake"]

		"mage":
			character_name = "The Defect"
			max_hp = 75
			current_hp = 75
			deck = ["strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend",
					"zap", "dualcast"]
			relics = ["cracked_core"]

		_:
			push_warning("Unknown character: ", character_id, ", using default warrior")
			character_id = "warrior"
			_initialize_character()
			return

	master_deck = deck.duplicate()
	health_changed.emit(current_hp, max_hp)
	gold_changed.emit(gold)


func modify_hp(amount: int) -> void:
	current_hp = clampi(current_hp + amount, 0, max_hp)

	if amount < 0:
		damage_taken += abs(amount)

	health_changed.emit(current_hp, max_hp)

	if current_hp <= 0:
		_handle_death()


func modify_max_hp(amount: int) -> void:
	max_hp += amount
	current_hp = mini(current_hp, max_hp)
	health_changed.emit(current_hp, max_hp)


func heal(amount: int) -> void:
	modify_hp(amount)


func modify_gold(amount: int) -> void:
	gold += amount

	if amount > 0:
		gold_earned += amount
	else:
		gold_spent += abs(amount)

	gold_changed.emit(gold)


func add_card_to_deck(card_id: String) -> void:
	deck.append(card_id)
	card_added_to_deck.emit(card_id)


func remove_card_from_deck(card_id: String) -> void:
	var index = deck.find(card_id)
	if index >= 0:
		deck.remove_at(index)
		card_removed_from_deck.emit(card_id)


func upgrade_card(card_id: String) -> void:
	var index = deck.find(card_id)
	if index >= 0:
		var upgraded_id = card_id + "_plus"
		deck[index] = upgraded_id
		card_upgraded.emit(upgraded_id)


func add_relic(relic_id: String) -> void:
	if not relics.has(relic_id):
		relics.append(relic_id)
		relic_acquired.emit(relic_id)
		_apply_relic_effect(relic_id)


func has_relic(relic_id: String) -> bool:
	return relics.has(relic_id)


func advance_floor() -> void:
	current_floor += 1
	floor_advanced.emit(current_floor)

	# Check for act transition (every 17 floors = 3 acts of ~15-20 nodes + boss)
	if current_floor % 17 == 0:
		current_act += 1


func _apply_relic_effect(relic_id: String) -> void:
	# Relics are now handled by RelicDatabase
	RelicDatabase.apply_relic_effect(relic_id, "on_pickup")


func _handle_death() -> void:
	print("Run Manager: Player defeated")
	GameManager.end_run(false)


func get_run_summary() -> Dictionary:
	return {
		"character": character_name,
		"floor": current_floor,
		"act": current_act,
		"gold": gold,
		"deck_size": deck.size(),
		"relics": relics.size(),
		"enemies_defeated": enemies_defeated,
		"elites_defeated": elites_defeated,
		"bosses_defeated": bosses_defeated,
		"damage_dealt": damage_dealt,
		"damage_taken": damage_taken
	}

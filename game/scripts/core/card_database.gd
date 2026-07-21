extends Node
## Card database and registry
##
## Loads all card definitions from JSON and provides lookup functionality.
## Cards are defined data-driven for rapid iteration.

var cards: Dictionary = {}
var cards_by_character: Dictionary = {}
var cards_by_rarity: Dictionary = {
	"common": [],
	"uncommon": [],
	"rare": [],
	"special": []
}


func _ready() -> void:
	_load_card_database()
	print("Card Database: Loaded ", cards.size(), " cards")


func _load_card_database() -> void:
	# Load starter cards
	_load_cards_from_file("res://data/cards/starter_cards.json")

	# Load character-specific cards
	_load_cards_from_file("res://data/cards/warrior_cards.json")
	_load_cards_from_file("res://data/cards/warrior_cards_expansion.json")
	_load_cards_from_file("res://data/cards/silent_cards.json")
	_load_cards_from_file("res://data/cards/silent_cards_expansion.json")
	_load_cards_from_file("res://data/cards/defect_cards.json")
	_load_cards_from_file("res://data/cards/defect_cards_expansion.json")

	# Future: load more card sets
	# _load_cards_from_file("res://data/cards/rogue_cards.json")
	# _load_cards_from_file("res://data/cards/mage_cards.json")


func _load_cards_from_file(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		push_warning("Card file not found: ", file_path)
		return

	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Failed to open card file: ", file_path)
		return

	var json = JSON.new()
	var parse_result = json.parse(file.get_as_text())
	file.close()

	if parse_result != OK:
		push_error("Failed to parse JSON in: ", file_path)
		return

	var data = json.data
	if not data.has("cards"):
		push_error("No 'cards' array in: ", file_path)
		return

	for card_data in data.cards:
		_register_card(card_data)


func _register_card(card_data: Dictionary) -> void:
	var card_id = card_data.get("id", "")
	if card_id == "":
		push_error("Card missing ID: ", card_data)
		return

	cards[card_id] = card_data

	# Index by character
	var character = card_data.get("character", "neutral")
	if not cards_by_character.has(character):
		cards_by_character[character] = []
	cards_by_character[character].append(card_id)

	# Index by rarity
	var rarity = card_data.get("rarity", "common")
	if cards_by_rarity.has(rarity):
		cards_by_rarity[rarity].append(card_id)


func get_card(card_id: String) -> Dictionary:
	if cards.has(card_id):
		return cards[card_id].duplicate(true)
	push_error("Card not found: ", card_id)
	return {}


func get_cards_for_character(character: String, rarity: String = "") -> Array:
	var result: Array = []
	var character_cards = cards_by_character.get(character, [])

	for card_id in character_cards:
		var card = cards[card_id]
		if rarity == "" or card.get("rarity", "") == rarity:
			result.append(card_id)

	return result


func get_random_card(character: String, rarity: String = "") -> Dictionary:
	var available_cards = get_cards_for_character(character, rarity)

	if available_cards.is_empty():
		# Fallback to neutral cards
		available_cards = cards_by_character.get("neutral", [])

	if available_cards.is_empty():
		push_error("No cards available for character: ", character, " rarity: ", rarity)
		return {}

	var random_id = available_cards[randi() % available_cards.size()]
	return get_card(random_id)


func get_card_rewards(character: String, count: int = 3) -> Array:
	var rewards: Array = []
	var rarity_roll = randf()
	var target_rarity = "common"

	# Rarity distribution: 70% common, 25% uncommon, 5% rare
	if rarity_roll > 0.95:
		target_rarity = "rare"
	elif rarity_roll > 0.70:
		target_rarity = "uncommon"

	for i in range(count):
		var card = get_random_card(character, target_rarity)
		if not card.is_empty():
			rewards.append(card)

	return rewards

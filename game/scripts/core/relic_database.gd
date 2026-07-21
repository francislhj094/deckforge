extends Node
## Relic database and effects manager
##
## Loads relic definitions and manages relic effects during gameplay.

var relics: Dictionary = {}
var relics_by_rarity: Dictionary = {
	"starter": [],
	"common": [],
	"uncommon": [],
	"rare": []
}


func _ready() -> void:
	_load_relic_database()
	print("Relic Database: Loaded ", relics.size(), " relics")


func _load_relic_database() -> void:
	_load_relics_from_file("res://data/relics/relics.json")
	_load_relics_from_file("res://data/relics/relics_expansion.json")
	_load_relics_from_file("res://data/relics/silent_relics.json")
	_load_relics_from_file("res://data/relics/defect_relics.json")


func _load_relics_from_file(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		push_warning("Relic file not found: ", file_path)
		return

	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		push_error("Failed to open relic file: ", file_path)
		return

	var json = JSON.new()
	var parse_result = json.parse(file.get_as_text())
	file.close()

	if parse_result != OK:
		push_error("Failed to parse JSON in: ", file_path)
		return

	var data = json.data
	if not data.has("relics"):
		push_error("No 'relics' array in: ", file_path)
		return

	for relic_data in data.relics:
		_register_relic(relic_data)


func _register_relic(relic_data: Dictionary) -> void:
	var relic_id = relic_data.get("id", "")
	if relic_id == "":
		push_error("Relic missing ID: ", relic_data)
		return

	relics[relic_id] = relic_data

	var rarity = relic_data.get("rarity", "common")
	if relics_by_rarity.has(rarity):
		relics_by_rarity[rarity].append(relic_id)


func get_relic(relic_id: String) -> Dictionary:
	if relics.has(relic_id):
		return relics[relic_id].duplicate(true)
	push_error("Relic not found: ", relic_id)
	return {}


func get_random_relic(rarity: String = "") -> Dictionary:
	if rarity == "":
		# Random rarity: 70% common, 25% uncommon, 5% rare
		var roll = randf()
		if roll > 0.95:
			rarity = "rare"
		elif roll > 0.70:
			rarity = "uncommon"
		else:
			rarity = "common"

	var available = relics_by_rarity.get(rarity, [])
	if available.is_empty():
		push_warning("No relics available for rarity: ", rarity)
		return {}

	var random_id = available[randi() % available.size()]
	return get_relic(random_id)


func apply_relic_effect(relic_id: String, context: String, params: Dictionary = {}) -> void:
	var relic = relics.get(relic_id, {})
	if relic.is_empty():
		return

	var effect_type = relic.get("effect_type", "")

	if effect_type == context:
		var value = relic.get("effect_value", 0)

		match context:
			"end_combat":
				# Heal HP after combat
				RunManager.heal(value)
				print("Relic ", relic.name, ": Healed ", value, " HP")

			"start_combat":
				# Apply block or HP at start of combat
				if params.has("combat_manager"):
					var combat = params.combat_manager
					if relic.get("effect_type") == "start_combat":
						combat.player_block += value
						print("Relic ", relic.name, ": Started with ", value, " block")

			"first_turn":
				# Draw extra cards
				if params.has("combat_manager"):
					var combat = params.combat_manager
					for i in range(value):
						combat._draw_card()
					print("Relic ", relic.name, ": Drew ", value, " extra cards")

			"first_turn_energy":
				# Gain energy on first turn
				if params.has("combat_manager"):
					var combat = params.combat_manager
					combat.current_energy += value
					print("Relic ", relic.name, ": Gained ", value, " energy")

			"on_pickup":
				# Special pickup effects
				_apply_pickup_effect(relic)


func _apply_pickup_effect(relic: Dictionary) -> void:
	match relic.get("target", ""):
		"strike":
			# Upgrade random Strike cards
			var strikes = []
			for i in range(RunManager.deck.size()):
				if RunManager.deck[i].begins_with("strike"):
					strikes.append(i)

			strikes.shuffle()
			var upgrade_count = mini(relic.get("effect_value", 0), strikes.size())

			for i in range(upgrade_count):
				var index = strikes[i]
				if not RunManager.deck[index].ends_with("_plus"):
					RunManager.deck[index] = RunManager.deck[index] + "_plus"

			print("Relic ", relic.name, ": Upgraded ", upgrade_count, " Strike cards")

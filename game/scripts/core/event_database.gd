extends Node
## Event database for random encounters
##
## Manages event definitions and outcome processing.

var events: Dictionary = {}


func _ready() -> void:
	_load_event_database()
	print("Event Database: Loaded ", events.size(), " events")


func _load_event_database() -> void:
	_load_events_from_file("res://data/events/events.json")


func _load_events_from_file(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		push_error("Event file not found: ", file_path)
		return

	var file = FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		push_error("Failed to open event file: ", file_path)
		return

	var json_string = file.get_as_text()
	file.close()

	var json = JSON.new()
	var error = json.parse(json_string)

	if error != OK:
		push_error("Failed to parse event JSON: ", file_path, " Error: ", json.get_error_message())
		return

	var data = json.get_data()
	if not data.has("events"):
		push_error("Event file missing 'events' array: ", file_path)
		return

	for event_data in data.events:
		if not event_data.has("id"):
			push_warning("Event missing 'id', skipping")
			continue

		events[event_data.id] = event_data


func get_event(event_id: String) -> Dictionary:
	if events.has(event_id):
		return events[event_id].duplicate(true)

	push_warning("Event not found: ", event_id)
	return {}


func get_random_event() -> Dictionary:
	if events.is_empty():
		push_error("No events available")
		return {}

	var event_ids = events.keys()
	var random_id = event_ids[randi() % event_ids.size()]
	return get_event(random_id)


func evaluate_choice_requirements(choice: Dictionary) -> bool:
	if not choice.has("requires"):
		return true

	var requirements = choice.requires

	if requirements.has("min_hp"):
		if RunManager.current_hp < requirements.min_hp:
			return false

	if requirements.has("min_gold"):
		if RunManager.gold < requirements.min_gold:
			return false

	if requirements.has("min_deck_size"):
		if RunManager.deck.size() < requirements.min_deck_size:
			return false

	return true


func get_choice_outcome(choice: Dictionary) -> Dictionary:
	if not choice.has("outcomes"):
		return {}

	var outcomes = choice.outcomes

	# Calculate total weight
	var total_weight: float = 0.0
	for outcome in outcomes:
		total_weight += outcome.get("weight", 1.0)

	# Random weighted selection
	var roll = randf() * total_weight
	var current_weight: float = 0.0

	for outcome in outcomes:
		current_weight += outcome.get("weight", 1.0)
		if roll <= current_weight:
			return outcome.duplicate(true)

	# Fallback to first outcome
	return outcomes[0].duplicate(true) if outcomes.size() > 0 else {}


func apply_outcome(outcome: Dictionary) -> String:
	var result_text: String = ""

	match outcome.get("type", "nothing"):
		"nothing":
			result_text = "Nothing happens."

		"gain_gold":
			var amount = outcome.get("amount", 0)
			RunManager.modify_gold(amount)
			result_text = "You gained %d gold!" % amount

		"lose_gold":
			var amount = outcome.get("amount", 0)
			RunManager.modify_gold(-amount)
			result_text = "You lost %d gold." % amount

		"heal":
			var amount = outcome.get("amount", 0)
			var healed = RunManager.heal(amount)
			result_text = "You healed %d HP." % healed

		"heal_full":
			var healed = RunManager.heal(RunManager.max_hp)
			result_text = "You fully healed! (+%d HP)" % healed

		"lose_hp":
			var amount = outcome.get("amount", 0)
			RunManager.take_damage(amount)
			result_text = "You took %d damage." % amount

		"lose_hp_percent":
			var percent = outcome.get("amount", 0)
			var damage = int(RunManager.max_hp * percent / 100.0)
			RunManager.take_damage(damage)
			result_text = "You took %d damage (%d%% of max HP)." % [damage, percent]

		"gain_max_hp":
			var amount = outcome.get("amount", 0)
			RunManager.modify_max_hp(amount)
			result_text = "Your max HP increased by %d!" % amount

		"lose_max_hp":
			var amount = outcome.get("amount", 0)
			RunManager.modify_max_hp(-amount)
			result_text = "Your max HP decreased by %d." % amount

		"gain_relic":
			var rarity = outcome.get("rarity", "common")
			var relic = RelicDatabase.get_random_relic_by_rarity(rarity)
			if not relic.is_empty():
				RunManager.add_relic(relic.id)
				result_text = "You obtained: %s!" % relic.name
			else:
				result_text = "No relic available."

		"gain_card":
			var rarity = outcome.get("rarity", "common")
			var card = CardDatabase.get_random_card_by_rarity(RunManager.character_id, rarity)
			if not card.is_empty():
				RunManager.add_card_to_deck(card.id)
				result_text = "You obtained: %s!" % card.name
			else:
				result_text = "No card available."

		"remove_card":
			if RunManager.deck.size() > 1:
				# Remove first non-starter card (simplified)
				for i in range(RunManager.deck.size()):
					var card_id = RunManager.deck[i]
					if not card_id.begins_with("strike") and not card_id.begins_with("defend"):
						RunManager.deck.remove_at(i)
						result_text = "Removed: %s from your deck." % card_id
						break
			else:
				result_text = "Your deck is too small to remove a card."

		"upgrade_random":
			var amount = outcome.get("amount", 1)
			var upgraded = 0
			for i in range(amount):
				if _upgrade_random_card():
					upgraded += 1
			result_text = "Upgraded %d card(s)!" % upgraded if upgraded > 0 else "No cards to upgrade."

		"curse":
			var amount = outcome.get("amount", 1)
			for i in range(amount):
				RunManager.add_card_to_deck("curse")  # Placeholder curse card
			result_text = "You gained %d curse(s)!" % amount

		_:
			result_text = "Unknown outcome: %s" % outcome.get("type", "none")

	return result_text


func _upgrade_random_card() -> bool:
	var upgradeable_cards: Array = []

	for card_id in RunManager.deck:
		if not card_id.ends_with("_plus"):
			upgradeable_cards.append(card_id)

	if upgradeable_cards.is_empty():
		return false

	var card_to_upgrade = upgradeable_cards[randi() % upgradeable_cards.size()]
	var index = RunManager.deck.find(card_to_upgrade)

	if index >= 0:
		RunManager.deck[index] = card_to_upgrade + "_plus"
		return true

	return false

extends Node
## Tutorial Manager
##
## Handles tutorial system for new players.
## Fully functional tutorial with progressive hints.

signal tutorial_step_completed(step_id: String)
signal tutorial_completed()

var tutorial_enabled: bool = true
var tutorial_completed_steps: Array = []
var current_tutorial_step: String = ""

var tutorial_steps: Dictionary = {
	"first_combat": {
		"title": "Your First Battle",
		"text": "Welcome to your first combat! Play cards from your hand to attack or defend.",
		"trigger": "combat_start",
		"completed": false
	},
	"play_attack": {
		"title": "Attack Cards",
		"text": "Red cards deal damage. Click a card, then click an enemy to attack!",
		"trigger": "card_played_attack",
		"completed": false
	},
	"play_skill": {
		"title": "Skill Cards",
		"text": "Green cards provide defense and utility. This Defend card gives you Block.",
		"trigger": "card_played_skill",
		"completed": false
	},
	"block_explained": {
		"title": "Block System",
		"text": "Block prevents damage this turn. It's removed at the start of your next turn.",
		"trigger": "block_gained",
		"completed": false
	},
	"end_turn": {
		"title": "Ending Your Turn",
		"text": "When you're done playing cards, click End Turn. The enemy will then act.",
		"trigger": "turn_ended",
		"completed": false
	},
	"energy_system": {
		"title": "Energy",
		"text": "Each card costs Energy (shown in the top-left of the card). You start with 3 Energy each turn.",
		"trigger": "energy_used",
		"completed": false
	},
	"card_rewards": {
		"title": "Card Rewards",
		"text": "After combat, choose a card to add to your deck. Build synergies!",
		"trigger": "reward_screen",
		"completed": false
	},
	"map_navigation": {
		"title": "The Map",
		"text": "Choose your path wisely. Fight enemies (skull), visit shops ($), rest sites (fire), and events (?).",
		"trigger": "map_opened",
		"completed": false
	},
	"rest_site": {
		"title": "Rest Sites",
		"text": "Rest to heal 30% of your max HP, or upgrade a card to make it more powerful!",
		"trigger": "rest_site_entered",
		"completed": false
	},
	"shop": {
		"title": "The Shop",
		"text": "Spend gold on cards, relics, and potions. Relics provide permanent passive benefits!",
		"trigger": "shop_entered",
		"completed": false
	},
	"elite_warning": {
		"title": "Elite Enemies",
		"text": "Elite enemies are tougher but drop better rewards. Prepare yourself!",
		"trigger": "elite_encounter",
		"completed": false
	},
	"boss_warning": {
		"title": "Boss Fight",
		"text": "This is a boss! They have lots of HP and unique mechanics. Good luck!",
		"trigger": "boss_encounter",
		"completed": false
	},
	"relics_explained": {
		"title": "Relics",
		"text": "Relics are permanent upgrades that change your run. Collect them wisely!",
		"trigger": "relic_obtained",
		"completed": false
	},
	"card_upgrades": {
		"title": "Upgrading Cards",
		"text": "Upgraded cards (marked with +) are more powerful. Upgrade strategically!",
		"trigger": "card_upgraded",
		"completed": false
	},
	"deck_building": {
		"title": "Deck Building",
		"text": "Not all cards are good! Sometimes skipping a reward keeps your deck focused.",
		"trigger": "card_skipped",
		"completed": false
	}
}


func _ready() -> void:
	_load_tutorial_progress()
	print("Tutorial Manager: Ready. Steps completed: ", tutorial_completed_steps.size())


func _load_tutorial_progress() -> void:
	var save_path = "user://tutorial_progress.save"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				var data = json.data
				tutorial_enabled = data.get("enabled", true)
				tutorial_completed_steps = data.get("completed_steps", [])

				# Mark steps as completed
				for step_id in tutorial_completed_steps:
					if tutorial_steps.has(step_id):
						tutorial_steps[step_id].completed = true
				return

	tutorial_enabled = true
	tutorial_completed_steps = []


func save_tutorial_progress() -> void:
	var save_path = "user://tutorial_progress.save"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		var data = {
			"enabled": tutorial_enabled,
			"completed_steps": tutorial_completed_steps,
			"timestamp": Time.get_unix_time_from_system()
		}
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func trigger_tutorial(trigger_id: String) -> Dictionary:
	if not tutorial_enabled:
		return {}

	# Find step with this trigger
	for step_id in tutorial_steps:
		var step = tutorial_steps[step_id]
		if step.trigger == trigger_id and not step.completed:
			current_tutorial_step = step_id
			return step

	return {}


func complete_step(step_id: String) -> void:
	if not tutorial_steps.has(step_id):
		return

	if step_id in tutorial_completed_steps:
		return

	tutorial_steps[step_id].completed = true
	tutorial_completed_steps.append(step_id)
	tutorial_step_completed.emit(step_id)

	save_tutorial_progress()

	# Check if all tutorials complete
	if tutorial_completed_steps.size() >= tutorial_steps.size():
		tutorial_completed.emit()


func is_tutorial_enabled() -> bool:
	return tutorial_enabled


func set_tutorial_enabled(enabled: bool) -> void:
	tutorial_enabled = enabled
	save_tutorial_progress()


func reset_tutorial() -> void:
	tutorial_completed_steps.clear()
	for step_id in tutorial_steps:
		tutorial_steps[step_id].completed = false
	save_tutorial_progress()


func get_completion_percentage() -> float:
	if tutorial_steps.size() == 0:
		return 100.0
	return (float(tutorial_completed_steps.size()) / float(tutorial_steps.size())) * 100.0


func get_next_tutorial_step() -> Dictionary:
	for step_id in tutorial_steps:
		if not tutorial_steps[step_id].completed:
			return tutorial_steps[step_id]
	return {}


func is_step_completed(step_id: String) -> bool:
	return step_id in tutorial_completed_steps

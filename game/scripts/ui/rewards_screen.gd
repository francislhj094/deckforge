extends Control
## Rewards screen after combat victory
##
## Displays earned gold and offers card selection.

@onready var gold_label: Label = $CenterContainer/VBoxContainer/GoldLabel
@onready var card_grid: HBoxContainer = $CenterContainer/VBoxContainer/CardGrid
@onready var skip_button: Button = $CenterContainer/VBoxContainer/ButtonContainer/SkipButton
@onready var continue_button: Button = $CenterContainer/VBoxContainer/ButtonContainer/ContinueButton

const CARD_SCENE = preload("res://scenes/ui/card.tscn")

var gold_earned: int = 0
var card_rewards: Array = []
var selected_card: Dictionary = {}
var relic_reward: Dictionary =


func _ready() -> void:
	_connect_signals()
	_animate_entrance()


func setup(gold: int) -> void:
	gold_earned = gold
	gold_label.text = "Earned %d Gold" % gold

	# Generate 3 card rewards
	card_rewards = CardDatabase.get_card_rewards(RunManager.character_id, 3)
	_display_card_rewards()

	# 10% chance for relic reward
	if randf() < 0.10:
		relic_reward = RelicDatabase.get_random_relic()
		if not relic_reward.is_empty():
			print("Relic reward: ", relic_reward.name)


func _connect_signals() -> void:
	skip_button.pressed.connect(_on_skip_pressed)
	continue_button.pressed.connect(_on_continue_pressed)

	skip_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	skip_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))
	continue_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	continue_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _display_card_rewards() -> void:
	for i in range(card_rewards.size()):
		var card_data = card_rewards[i]
		var card_instance = CARD_SCENE.instantiate()
		card_grid.add_child(card_instance)
		card_instance.setup(card_data, i)

		# Make cards selectable
		card_instance.card_played.connect(_on_card_selected.bind(card_data))


func _on_card_selected(card_index: int, card_data: Dictionary) -> void:
	selected_card = card_data
	continue_button.disabled = false

	AudioManager.play_ui_sound("click")
	print("Selected card: ", card_data.name)


func _on_skip_pressed() -> void:
	print("Skipped card rewards")
	_finish_rewards()


func _on_continue_pressed() -> void:
	if not selected_card.is_empty():
		RunManager.add_card_to_deck(selected_card.id)
		print("Added card to deck: ", selected_card.name)

	# Grant relic if present
	if not relic_reward.is_empty():
		RunManager.add_relic(relic_reward.id)
		print("Obtained relic: ", relic_reward.name)

	_finish_rewards()


func _finish_rewards() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(_return_to_map)


func _return_to_map() -> void:
	RunManager.advance_floor()
	GameManager.change_scene("res://scenes/map/map_scene.tscn")

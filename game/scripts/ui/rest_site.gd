extends Control
## Rest site scene for healing or upgrading cards
##
## Players choose between healing HP or upgrading a card.

@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var heal_button: Button = $CenterContainer/VBoxContainer/ButtonContainer/HealButton
@onready var upgrade_button: Button = $CenterContainer/VBoxContainer/ButtonContainer/UpgradeButton
@onready var card_selection_container: VBoxContainer = $CenterContainer/VBoxContainer/CardSelectionContainer
@onready var card_grid: GridContainer = $CenterContainer/VBoxContainer/CardSelectionContainer/CardGrid
@onready var back_button: Button = $CenterContainer/VBoxContainer/CardSelectionContainer/BackButton

const CARD_SCENE = preload("res://scenes/ui/card.tscn")

enum State {
	CHOOSING_ACTION,
	SELECTING_CARD
}

var current_state: State = State.CHOOSING_ACTION
var upgradeable_cards: Array[Dictionary] = []


func _ready() -> void:
	_connect_signals()
	_animate_entrance()
	_update_ui()


func _connect_signals() -> void:
	heal_button.pressed.connect(_on_heal_pressed)
	upgrade_button.pressed.connect(_on_upgrade_pressed)
	back_button.pressed.connect(_on_back_pressed)

	heal_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	heal_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))
	upgrade_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	upgrade_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))
	back_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	back_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _update_ui() -> void:
	match current_state:
		State.CHOOSING_ACTION:
			card_selection_container.hide()
			heal_button.show()
			upgrade_button.show()

			# Update heal button text
			var heal_amount = int(RunManager.max_hp * 0.30)
			heal_button.text = "REST\nHeal %d HP" % heal_amount

			# Disable heal if at full HP
			if RunManager.current_hp >= RunManager.max_hp:
				heal_button.disabled = true
				heal_button.text = "REST\n(Already at full HP)"

		State.SELECTING_CARD:
			heal_button.hide()
			upgrade_button.hide()
			card_selection_container.show()
			title_label.text = "Choose a card to upgrade"


func _on_heal_pressed() -> void:
	var heal_amount = int(RunManager.max_hp * 0.30)
	RunManager.heal(heal_amount)
	print("Healed ", heal_amount, " HP at rest site")
	_finish_rest()


func _on_upgrade_pressed() -> void:
	# Get upgradeable cards from deck
	upgradeable_cards.clear()

	for i in range(RunManager.deck.size()):
		var card_id = RunManager.deck[i]

		# Skip if already upgraded
		if card_id.ends_with("_plus"):
			continue

		# Check if upgrade exists
		var upgrade_id = card_id + "_plus"
		var upgrade_data = CardDatabase.get_card(upgrade_id)

		if not upgrade_data.is_empty():
			var card_data = CardDatabase.get_card(card_id)
			card_data["deck_index"] = i  # Store index for upgrade
			upgradeable_cards.append(card_data)

	if upgradeable_cards.is_empty():
		print("No upgradeable cards in deck")
		_finish_rest()
		return

	current_state = State.SELECTING_CARD
	_update_ui()
	_display_upgradeable_cards()


func _display_upgradeable_cards() -> void:
	# Clear existing cards
	for child in card_grid.get_children():
		child.queue_free()

	# Display upgradeable cards
	for i in range(upgradeable_cards.size()):
		var card_data = upgradeable_cards[i]
		var card_instance = CARD_SCENE.instantiate()
		card_grid.add_child(card_instance)
		card_instance.setup(card_data, i)

		# Connect to selection
		card_instance.card_played.connect(_on_card_selected.bind(card_data))


func _on_card_selected(card_index: int, card_data: Dictionary) -> void:
	var deck_index = card_data.get("deck_index", -1)
	if deck_index == -1:
		push_error("Card missing deck_index")
		return

	# Upgrade the card in the deck
	var old_id = RunManager.deck[deck_index]
	var new_id = old_id + "_plus"

	RunManager.deck[deck_index] = new_id
	print("Upgraded card: ", old_id, " → ", new_id)

	AudioManager.play_ui_sound("click")
	_finish_rest()


func _on_back_pressed() -> void:
	current_state = State.CHOOSING_ACTION
	_update_ui()


func _finish_rest() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(_return_to_map)


func _return_to_map() -> void:
	RunManager.advance_floor()
	GameManager.change_scene("res://scenes/map/map_scene.tscn")

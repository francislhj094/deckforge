extends Control
## Map scene - choose your path through the act
##
## Player selects which node to visit next in their run.

@onready var act_label: Label = $CenterContainer/VBoxContainer/ActLabel
@onready var combat_button: Button = $CenterContainer/VBoxContainer/NodeGrid/CombatButton
@onready var elite_button: Button = $CenterContainer/VBoxContainer/NodeGrid/EliteButton
@onready var shop_button: Button = $CenterContainer/VBoxContainer/NodeGrid/ShopButton
@onready var rest_button: Button = $CenterContainer/VBoxContainer/NodeGrid/RestButton
@onready var event_button: Button = $CenterContainer/VBoxContainer/NodeGrid/EventButton

@onready var hp_label: Label = $StatusBar/HPLabel
@onready var gold_label: Label = $StatusBar/GoldLabel
@onready var floor_label: Label = $StatusBar/FloorLabel
@onready var map_button: Button = $StatusBar/MapButton
@onready var deck_button: Button = $StatusBar/DeckButton


func _ready() -> void:
	_update_ui()
	_connect_signals()
	_animate_entrance()

	AudioManager.play_music("map_theme")


func _connect_signals() -> void:
	combat_button.pressed.connect(_on_combat_selected)
	elite_button.pressed.connect(_on_elite_selected)
	shop_button.pressed.connect(_on_shop_selected)
	rest_button.pressed.connect(_on_rest_selected)
	event_button.pressed.connect(_on_event_selected)
	deck_button.pressed.connect(_show_deck)
	map_button.pressed.connect(_show_map)

	# UI sounds
	for button in [combat_button, elite_button, shop_button, rest_button, event_button, deck_button, map_button]:
		if not button.disabled:
			button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
			button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _update_ui() -> void:
	act_label.text = "Act %d - Floor %d" % [RunManager.current_act, RunManager.current_floor]
	hp_label.text = "HP: %d/%d" % [RunManager.current_hp, RunManager.max_hp]
	gold_label.text = "GOLD: %d" % RunManager.gold
	floor_label.text = "Floor: %d / 51" % RunManager.current_floor


func _on_combat_selected() -> void:
	print("Entering combat encounter")
	_fade_to_scene("res://scenes/combat/combat_scene.tscn")


func _on_elite_selected() -> void:
	AudioManager.play_ui_sound("click")
	# Elite encounters use the same combat scene but with elite enemies
	GameManager.change_scene("res://scenes/combat/combat_scene.tscn")


func _on_shop_selected() -> void:
	AudioManager.play_ui_sound("click")
	GameManager.change_scene("res://scenes/ui/shop_scene.tscn")


func _on_rest_selected() -> void:
	AudioManager.play_ui_sound("click")
	GameManager.change_scene("res://scenes/ui/rest_site.tscn")


func _on_combat_selected() -> void:
	AudioManager.play_ui_sound("click")

	# Every 5 floors, offer rest site instead of combat
	if RunManager.current_floor > 0 and RunManager.current_floor % 5 == 0:
		GameManager.change_scene("res://scenes/ui/rest_site.tscn")
	else:
		GameManager.change_scene("res://scenes/combat/combat_scene.tscn")


func _show_deck() -> void:
	print("\n=== DECK VIEW ===")
	print("Total cards: ", RunManager.deck.size())

	var card_counts: Dictionary = {}
	for card_id in RunManager.deck:
		card_counts[card_id] = card_counts.get(card_id, 0) + 1

	for card_id in card_counts.keys():
		var card_data = CardDatabase.get_card(card_id)
		print("  %dx %s" % [card_counts[card_id], card_data.get("name", card_id)])

	print("================\n")


func _show_map() -> void:
	print("Map view (not yet implemented)")


func _fade_to_scene(scene_path: String) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(func(): GameManager.change_scene(scene_path))

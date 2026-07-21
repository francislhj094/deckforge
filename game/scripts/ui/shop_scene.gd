extends Control
## Shop scene for buying cards, relics, and removing cards
##
## Players spend gold to improve their deck.

@onready var gold_label: Label = $StatusBar/GoldLabel
@onlyc var shop_grid: GridContainer = $CenterContainer/VBoxContainer/ShopGrid
@onready var leave_button: Button = $CenterContainer/VBoxContainer/LeaveButton

const CARD_SCENE = preload("res://scenes/ui/card.tscn")

const CARD_PRICE: int = 50
const REMOVE_PRICE: int = 75
const RELIC_PRICE_COMMON: int = 150
const RELIC_PRICE_UNCOMMON: int = 250

var shop_items: Array[Dictionary] = []


func _ready() -> void:
	_generate_shop_inventory()
	_update_ui()
	_connect_signals()
	_animate_entrance()


func _connect_signals() -> void:
	leave_button.pressed.connect(_on_leave_pressed)
	leave_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	leave_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _generate_shop_inventory() -> void:
	# 5 random cards for sale
	for i in range(5):
		var card = CardDatabase.get_random_card(RunManager.character_id)
		if not card.is_empty():
			shop_items.append({
				"type": "card",
				"data": card,
				"price": CARD_PRICE,
				"sold": false
			})

	# 2 relics for sale
	for i in range(2):
		var relic = RelicDatabase.get_random_relic()
		if not relic.is_empty():
			var price = RELIC_PRICE_COMMON if relic.get("rarity") == "common" else RELIC_PRICE_UNCOMMON
			shop_items.append({
				"type": "relic",
				"data": relic,
				"price": price,
				"sold": false
			})

	# Card removal service
	shop_items.append({
		"type": "remove",
		"data": {"name": "Remove Card", "description": "Permanently remove a card from your deck"},
		"price": REMOVE_PRICE,
		"sold": false
	})

	_display_shop_items()


func _display_shop_items() -> void:
	# Clear existing items
	for child in shop_grid.get_children():
		child.queue_free()

	# Display shop items
	for i in range(shop_items.size()):
		var item = shop_items[i]

		var container = VBoxContainer.new()
		shop_grid.add_child(container)

		match item.type:
			"card":
				var card_instance = CARD_SCENE.instantiate()
				container.add_child(card_instance)
				card_instance.setup(item.data, i)

				if not item.sold:
					card_instance.card_played.connect(_on_card_purchase.bind(i))

			"relic":
				var relic_label = Label.new()
				relic_label.text = item.data.name
				relic_label.custom_minimum_size = Vector2(150, 100)
				relic_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				relic_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				container.add_child(relic_label)

				var relic_button = Button.new()
				relic_button.text = "Buy - %d G" % item.price
				relic_button.custom_minimum_size = Vector2(150, 40)
				container.add_child(relic_button)

				if not item.sold and RunManager.gold >= item.price:
					relic_button.pressed.connect(_on_relic_purchase.bind(i))
				else:
					relic_button.disabled = true

			"remove":
				var remove_label = Label.new()
				remove_label.text = "Card Removal\nService"
				remove_label.custom_minimum_size = Vector2(150, 100)
				remove_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				remove_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				container.add_child(remove_label)

				var remove_button = Button.new()
				remove_button.text = "Remove - %d G" % item.price
				remove_button.custom_minimum_size = Vector2(150, 40)
				container.add_child(remove_button)

				if not item.sold and RunManager.gold >= item.price:
					remove_button.pressed.connect(_on_remove_service.bind(i))
				else:
					remove_button.disabled = true

		# Price label
		var price_label = Label.new()
		if item.sold:
			price_label.text = "SOLD"
		else:
			price_label.text = "%d Gold" % item.price
		price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		container.add_child(price_label)


func _on_card_purchase(card_index: int, item_index: int) -> void:
	var item = shop_items[item_index]

	if item.sold or RunManager.gold < item.price:
		return

	# Purchase card
	RunManager.modify_gold(-item.price)
	RunManager.add_card_to_deck(item.data.id)
	item.sold = true

	print("Purchased card: ", item.data.name, " for ", item.price, " gold")

	_update_ui()
	_display_shop_items()


func _on_relic_purchase(item_index: int) -> void:
	var item = shop_items[item_index]

	if item.sold or RunManager.gold < item.price:
		return

	# Purchase relic
	RunManager.modify_gold(-item.price)
	RunManager.add_relic(item.data.id)
	item.sold = true

	print("Purchased relic: ", item.data.name, " for ", item.price, " gold")

	_update_ui()
	_display_shop_items()


func _on_remove_service(item_index: int) -> void:
	var item = shop_items[item_index]

	if item.sold or RunManager.gold < item.price:
		return

	if RunManager.deck.size() <= 1:
		print("Cannot remove cards - deck too small")
		return

	# Show deck for removal (simplified - just remove first non-starter card)
	for i in range(RunManager.deck.size()):
		var card_id = RunManager.deck[i]
		if not card_id.begins_with("strike") and not card_id.begins_with("defend"):
			RunManager.modify_gold(-item.price)
			RunManager.deck.remove_at(i)
			item.sold = true
			print("Removed card: ", card_id, " for ", item.price, " gold")
			break

	_update_ui()
	_display_shop_items()


func _update_ui() -> void:
	gold_label.text = "Gold: %d" % RunManager.gold


func _on_leave_pressed() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(_return_to_map)


func _return_to_map() -> void:
	RunManager.advance_floor()
	GameManager.change_scene("res://scenes/map/map_scene.tscn")

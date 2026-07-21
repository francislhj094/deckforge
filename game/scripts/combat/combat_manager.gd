extends Node2D
## Combat scene - core gameplay loop
##
## Turn-based card battle system with energy, hand management, and enemy AI.

signal combat_ended(victory: bool)

@onready var hand_area: Control = $UI/HandArea
@onready var draw_pile_button: Button = $UI/TopBar/DrawPileButton
@onready var discard_pile_button: Button = $UI/TopBar/DiscardPileButton
@onready var energy_label: Label = $UI/TopBar/EnergyLabel
@onready var end_turn_button: Button = $UI/BottomBar/EndTurnButton
@onready var player_health_label: Label = $UI/BottomBar/PlayerHealthLabel
@onready var enemy_container: Control = $EnemyContainer

# Combat state
var current_energy: int = 3
var max_energy: int = 3
var turn_number: int = 1

# Deck management
var draw_pile: Array[Dictionary] = []
var hand: Array[Dictionary] = []
var discard_pile: Array[Dictionary] = []
var exhaust_pile: Array[Dictionary] = []

# Card scene
const CARD_SCENE = preload("res://scenes/ui/card.tscn")

# Combat participants
var player_block: int = 0
var enemies: Array[Dictionary] = []


func _ready() -> void:
	print("=== COMBAT STARTED ===")
	_initialize_combat()
	_connect_signals()
	_start_player_turn()


func _initialize_combat() -> void:
	# Build draw pile from player's deck
	for card_id in RunManager.deck:
		var card_data = CardDatabase.get_card(card_id)
		if not card_data.is_empty():
			draw_pile.append(card_data)

	draw_pile.shuffle()

	# Initialize enemies from database
	var encounter = EnemyDatabase.get_random_encounter(RunManager.current_act, 1)
	for enemy_data in encounter:
		enemies.append({
			"id": enemy_data.id,
			"name": enemy_data.name,
			"hp": enemy_data.hp,
			"max_hp": enemy_data.max_hp,
			"block": 0,
			"intent": "attack",
			"intent_value": enemy_data.get("attack_damage", 6),
			"attack_pattern": enemy_data.get("attack_pattern", []),
			"pattern_index": 0,
			"gold_reward": enemy_data.get("gold_reward", [10, 15])
		})

	_update_ui()
	print("Draw pile: ", draw_pile.size(), " cards")
	print("Starting combat with ", enemies.size(), " enemies")


func _connect_signals() -> void:
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	draw_pile_button.pressed.connect(_show_draw_pile)
	discard_pile_button.pressed.connect(_show_discard_pile)

	# UI sounds
	end_turn_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	end_turn_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _start_player_turn() -> void:
	print("\n=== PLAYER TURN ", turn_number, " ===")

	# Reset energy
	current_energy = max_energy

	# Clear block
	player_block = 0
	for enemy in enemies:
		enemy.block = 0

	# Apply relic effects at turn start
	if turn_number == 1:
		_apply_first_turn_relics()

	# Draw cards (5 on first turn, then draw to 5)
	var cards_to_draw = 5 if turn_number == 1 else 5
	for i in range(cards_to_draw):
		_draw_card()

	_update_ui()
	_render_hand()


func _apply_first_turn_relics() -> void:
	for relic_id in RunManager.relics:
		RelicDatabase.apply_relic_effect(relic_id, "first_turn", {"combat_manager": self})
		RelicDatabase.apply_relic_effect(relic_id, "first_turn_energy", {"combat_manager": self})
		RelicDatabase.apply_relic_effect(relic_id, "start_combat", {"combat_manager": self})


func _draw_card() -> void:
	if draw_pile.is_empty():
		_shuffle_discard_into_draw()
		if draw_pile.is_empty():
			print("Cannot draw - no cards available")
			return

	var card = draw_pile.pop_front()
	hand.append(card)
	print("Drew card: ", card.name)


func _shuffle_discard_into_draw() -> void:
	if discard_pile.is_empty():
		return

	print("Shuffling discard pile into draw pile")
	draw_pile = discard_pile.duplicate()
	discard_pile.clear()
	draw_pile.shuffle()


func _render_hand() -> void:
	# Clear existing card visuals
	for child in hand_area.get_children():
		child.queue_free()

	# Create card visuals
	for i in range(hand.size()):
		var card_data = hand[i]
		var card_instance = CARD_SCENE.instantiate()
		hand_area.add_child(card_instance)
		card_instance.setup(card_data, i)
		card_instance.card_played.connect(_on_card_played)


func _on_card_played(card_index: int) -> void:
	if card_index < 0 or card_index >= hand.size():
		return

	var card = hand[card_index]
	var card_cost = card.get("cost", 0)

	# Check if can afford
	if current_energy < card_cost:
		AudioManager.play_ui_sound("error")
		print("Not enough energy to play ", card.name)
		return

	# Play the card
	print("Playing card: ", card.name, " (cost: ", card_cost, ")")
	current_energy -= card_cost
	RunManager.cards_played += 1

	# Apply card effects
	_apply_card_effects(card)

	# Move card to appropriate pile
	hand.remove_at(card_index)

	if card.get("exhaust", false):
		exhaust_pile.append(card)
		print("Card exhausted: ", card.name)
	else:
		discard_pile.append(card)

	# Play sound
	AudioManager.play_sfx("card_play", 0.1)

	# Update UI
	_update_ui()
	_render_hand()

	# Check for combat end
	_check_combat_end()


func _apply_card_effects(card: Dictionary) -> void:
	var effects = card.get("effects", [])
	var target_type = card.get("target", "single_enemy")

	for effect in effects:
		var effect_type = effect.get("type", "")
		var amount = effect.get("amount", 0)

		match effect_type:
			"damage":
				_deal_damage(amount, target_type)
			"block":
				_gain_block(amount)
			"draw":
				for i in range(amount):
					_draw_card()
			"energy":
				current_energy += amount
			"apply_status":
				var status = effect.get("status", "")
				var status_target = effect.get("target", "enemy")
				_apply_status(status, amount, status_target)
			"lose_hp":
				RunManager.modify_hp(-amount)


func _deal_damage(base_damage: int, target_type: String) -> void:
	match target_type:
		"single_enemy":
			if enemies.size() > 0:
				var enemy = enemies[0]  # For now, always target first enemy
				var actual_damage = maxi(base_damage - enemy.block, 0)
				enemy.block = maxi(enemy.block - base_damage, 0)
				enemy.hp -= actual_damage

				RunManager.damage_dealt += actual_damage
				print("Dealt ", actual_damage, " damage to ", enemy.name, " (HP: ", enemy.hp, "/", enemy.max_hp, ")")

				if enemy.hp <= 0:
					_on_enemy_defeated(enemy)

		"all_enemies":
			for enemy in enemies:
				var actual_damage = maxi(base_damage - enemy.block, 0)
				enemy.block = maxi(enemy.block - base_damage, 0)
				enemy.hp -= actual_damage
				RunManager.damage_dealt += actual_damage

				if enemy.hp <= 0:
					_on_enemy_defeated(enemy)


func _gain_block(amount: int) -> void:
	player_block += amount
	print("Gained ", amount, " block (total: ", player_block, ")")


func _apply_status(status: String, amount: int, target: String) -> void:
	print("Applied ", amount, " ", status, " to ", target)
	# Implement status effects in future


func _on_enemy_defeated(enemy: Dictionary) -> void:
	print("Enemy defeated: ", enemy.name)
	RunManager.enemies_defeated += 1
	enemies.erase(enemy)

	_check_combat_end()


func _on_end_turn_pressed() -> void:
	print("\n=== END PLAYER TURN ===")

	# Discard hand
	for card in hand:
		discard_pile.append(card)
	hand.clear()

	# Enemy turn
	_execute_enemy_turn()

	# Start next player turn
	turn_number += 1
	_start_player_turn()


func _execute_enemy_turn() -> void:
	print("\n=== ENEMY TURN ===")

	for enemy in enemies:
		var intent = enemy.get("intent", "attack")
		var value = enemy.get("intent_value", 0)

		match intent:
			"attack":
				_enemy_attack(enemy, value)
			"defend":
				enemy.block += value
			"buff":
				# Apply strength buff (placeholder for future status system)
				print(enemy.name, " gains ", value, " strength")

		# Update to next intent in pattern
		_update_enemy_intent(enemy)


func _enemy_attack(enemy: Dictionary, damage: int) -> void:
	var actual_damage = maxi(damage - player_block, 0)
	player_block = maxi(player_block - damage, 0)

	RunManager.modify_hp(-actual_damage)
	print(enemy.name, " attacks for ", actual_damage, " damage (HP: ", RunManager.current_hp, "/", RunManager.max_hp, ")")

	if RunManager.current_hp <= 0:
		_end_combat(false)


func _check_combat_end() -> void:
	if enemies.is_empty():
		_end_combat(true)
	elif RunManager.current_hp <= 0:
		_end_combat(false)


func _end_combat(victory: bool) -> void:
	print("\n=== COMBAT ENDED ===")
	print("Victory: ", victory)

	if victory:
		# Apply end-of-combat relic effects
		for relic_id in RunManager.relics:
			RelicDatabase.apply_relic_effect(relic_id, "end_combat")

		# Calculate gold reward from defeated enemies
		var total_gold = 0
		# Note: We need to store gold before enemies array is cleared
		# For now, use a flat 20 gold per combat
		total_gold = 20

		RunManager.modify_gold(total_gold)
		_show_rewards_screen()
	else:
		GameManager.end_run(false)

	combat_ended.emit(victory)


func _update_enemy_intent(enemy: Dictionary) -> void:
	if not enemy.has("attack_pattern") or enemy.attack_pattern.is_empty():
		return

	enemy.pattern_index = (enemy.pattern_index + 1) % enemy.attack_pattern.size()
	var next_action = enemy.attack_pattern[enemy.pattern_index]

	enemy.intent = next_action.get("intent", "attack")
	enemy.intent_value = next_action.get("value", 0)


func _show_rewards_screen() -> void:
	# Load rewards screen
	var rewards_scene = load("res://scenes/ui/rewards_screen.tscn")
	if not rewards_scene:
		push_error("Failed to load rewards screen")
		GameManager.change_scene("res://scenes/map/map_scene.tscn")
		return

	# Calculate gold from defeated enemies
	var total_gold = 0
	# Note: enemies array is empty after victory, gold already added in _end_combat
	# We'll pass the amount we added
	total_gold = 20  # Average of 10-15 range

	var rewards_instance = rewards_scene.instantiate()
	get_tree().root.add_child(rewards_instance)
	rewards_instance.setup(total_gold)

	# Hide combat scene
	hide()


func _update_ui() -> void:
	energy_label.text = "ENERGY: %d/%d" % [current_energy, max_energy]
	player_health_label.text = "HP: %d/%d | BLOCK: %d" % [RunManager.current_hp, RunManager.max_hp, player_block]
	draw_pile_button.text = "DRAW: %d" % draw_pile.size()
	discard_pile_button.text = "DISCARD: %d" % discard_pile.size()


func _show_draw_pile() -> void:
	print("Draw pile contents:")
	for card in draw_pile:
		print("  - ", card.name)


func _show_discard_pile() -> void:
	print("Discard pile contents:")
	for card in discard_pile:
		print("  - ", card.name)

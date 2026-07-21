extends Node
## Balance Manager
##
## Centralized balance values for easy tuning.
## All game balance in one place.

# Player Stats
var player_starting_hp: Dictionary = {
	"warrior": 80,
	"silent": 70,
	"defect": 75
}

var player_starting_gold: int = 99
var player_starting_energy: int = 3
var player_max_hand_size: int = 10

# Combat Balance
var draw_per_turn: int = 5
var energy_per_turn: int = 3

# Card Costs (average)
var card_cost_ranges: Dictionary = {
	"starter": [0, 1],
	"common": [0, 2],
	"uncommon": [1, 3],
	"rare": [2, 4]
}

# Damage Scaling
var base_attack_damage: Dictionary = {
	"common": 6,
	"uncommon": 10,
	"rare": 15
}

var base_block_amount: Dictionary = {
	"common": 5,
	"uncommon": 8,
	"rare": 12
}

# Enemy Stats
var enemy_hp_scaling: Dictionary = {
	"act1_normal": 1.0,
	"act1_elite": 3.5,
	"act1_boss": 8.0,
	"act2_normal": 1.5,
	"act2_elite": 4.5,
	"act2_boss": 11.0,
	"act3_normal": 2.5,
	"act3_elite": 6.0,
	"act3_boss": 15.0
}

var enemy_damage_scaling: Dictionary = {
	"act1": 1.0,
	"act2": 1.4,
	"act3": 1.8
}

# Gold Economy
var gold_rewards: Dictionary = {
	"normal_enemy": [10, 20],
	"elite_enemy": [25, 35],
	"boss": [95, 105]
}

var shop_prices: Dictionary = {
	"common_card": 50,
	"uncommon_card": 75,
	"rare_card": 150,
	"common_relic": 150,
	"uncommon_relic": 250,
	"rare_relic": 300,
	"potion": 50,
	"card_removal": 75
}

# Rest Site
var rest_heal_percentage: float = 0.3  # 30% of max HP

# Card Upgrade Scaling
var upgrade_damage_bonus: Dictionary = {
	"low": 2,
	"medium": 3,
	"high": 5
}

var upgrade_block_bonus: Dictionary = {
	"low": 2,
	"medium": 3,
	"high": 5
}

var upgrade_cost_reduction: int = 1

# Potion Balance
var max_potion_slots: int = 3
var potion_drop_chance: float = 0.40  # 40% from normal enemies

# Relic Drop Rates
var elite_relic_guaranteed: bool = true
var boss_relic_count: int = 3  # Choose 1 of 3

# Map Generation
var floors_per_act: int = 15
var elite_floors: Array = [6, 12]  # Floors where elites can appear
var boss_floor: int = 15

var campfire_frequency: float = 0.12
var shop_frequency: float = 0.03
var treasure_frequency: float = 0.02

# Status Effects
var vulnerable_multiplier: float = 1.5  # Take 50% more damage
var weak_multiplier: float = 0.75  # Deal 25% less damage
var frail_multiplier: float = 0.75  # Gain 25% less block

var strength_per_stack: int = 1  # +1 damage per Strength
var dexterity_per_stack: int = 1  # +1 block per Dexterity

# Poison
var poison_damage_per_turn: int = 1  # Per stack
var poison_decay: int = 1  # Loses 1 stack per turn

# Card Draw Limits
var max_cards_in_hand: int = 10
var hand_full_discard: bool = true

# Energy Limits
var max_energy: int = 10

# Ascension Scaling (already defined in AscensionManager, but reference values here)
var ascension_hp_scaling: Array = [1.0, 1.1, 1.1, 1.1, 1.1, 1.1, 1.35, 1.35, 1.35, 1.35, 1.35, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.15, 1.5, 1.35]
var ascension_enemy_strength: Array = [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2]


func _ready() -> void:
	print("Balance Manager: Loaded")


# Helper functions for balance lookups

func get_player_starting_hp(character: String) -> int:
	return player_starting_hp.get(character, 70)


func get_enemy_hp_multiplier(act: int, enemy_type: String) -> float:
	var key = "act%d_%s" % [act, enemy_type]
	return enemy_hp_scaling.get(key, 1.0)


func get_enemy_damage_multiplier(act: int) -> float:
	var key = "act%d" % act
	return enemy_damage_scaling.get(key, 1.0)


func get_gold_reward(enemy_type: String) -> int:
	if not gold_rewards.has(enemy_type):
		return 15

	var range_array = gold_rewards[enemy_type]
	return randi_range(range_array[0], range_array[1])


func get_shop_price(item_type: String) -> int:
	return shop_prices.get(item_type, 100)


func get_rest_heal_amount(max_hp: int) -> int:
	return int(max_hp * rest_heal_percentage)


func calculate_vulnerable_damage(base_damage: int) -> int:
	return int(base_damage * vulnerable_multiplier)


func calculate_weak_damage(base_damage: int) -> int:
	return int(base_damage * weak_multiplier)


func calculate_frail_block(base_block: int) -> int:
	return int(base_block * frail_multiplier)


func get_upgrade_damage_bonus(tier: String = "medium") -> int:
	return upgrade_damage_bonus.get(tier, 3)


func get_upgrade_block_bonus(tier: String = "medium") -> int:
	return upgrade_block_bonus.get(tier, 3)


func should_drop_potion() -> bool:
	return randf() < potion_drop_chance

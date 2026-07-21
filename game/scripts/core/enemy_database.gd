extends Node
## Enemy Database
##
## Loads and provides access to all enemy definitions.
## Enemies are defined in JSON for rapid iteration.

var enemies: Dictionary = {}
var enemies_by_act: Dictionary = {
	1: [],
	2: []
}
var enemies_by_type: Dictionary = {
	"normal": [],
	"elite": [],
	"boss": []
}


func _ready() -> void:
	_load_enemy_database()
	print("Enemy Database: Loaded ", enemies.size(), " enemies")


func _load_enemy_database() -> void:
	# Act 1 enemies
	_load_enemies_from_file("res://data/enemies/enemies.json")
	_load_enemies_from_file("res://data/enemies/elite_enemies.json")
	_load_enemies_from_file("res://data/enemies/bosses.json")

	# Act 2 enemies
	_load_enemies_from_file("res://data/enemies/act2_enemies.json")
	_load_enemies_from_file("res://data/enemies/act2_elites.json")
	_load_enemies_from_file("res://data/enemies/act2_bosses.json")

	# Act 3 enemies
	_load_enemies_from_file("res://data/enemies/act3_enemies.json")
	_load_enemies_from_file("res://data/enemies/act3_elites.json")
	_load_enemies_from_file("res://data/enemies/act3_bosses.json")


func _load_enemies_from_file(path: String) -> void:
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Failed to load enemy file: " + path)
		return

	var json_string = file.get_as_text()
	file.close()

	var json = JSON.new()
	var error = json.parse(json_string)
	if error != OK:
		push_error("Failed to parse enemy JSON: " + path)
		return

	var data = json.data
	if not data.has("enemies"):
		push_error("Enemy file missing 'enemies' key: " + path)
		return

	for enemy_data in data.enemies:
		var enemy_id = enemy_data.id
		enemies[enemy_id] = enemy_data

		# Categorize by act
		var act = enemy_data.get("act", 1)
		if not enemies_by_act.has(act):
			enemies_by_act[act] = []
		enemies_by_act[act].append(enemy_id)

		# Categorize by type
		var type = enemy_data.get("type", "normal")
		if not enemies_by_type.has(type):
			enemies_by_type[type] = []
		enemies_by_type[type].append(enemy_id)


func get_enemy(enemy_id: String) -> Dictionary:
	if enemies.has(enemy_id):
		return enemies[enemy_id]
	push_error("Enemy not found: " + enemy_id)
	return {}


func get_random_enemy(act: int, type: String = "normal") -> Dictionary:
	var pool = []

	# Filter by act and type
	if enemies_by_act.has(act):
		for enemy_id in enemies_by_act[act]:
			var enemy = enemies[enemy_id]
			if enemy.get("type", "normal") == type:
				pool.append(enemy)

	if pool.is_empty():
		push_error("No enemies found for act %d, type %s" % [act, type])
		return {}

	return pool[randi() % pool.size()]


func get_enemies_for_act(act: int, type: String = "normal") -> Array:
	var result = []

	if enemies_by_act.has(act):
		for enemy_id in enemies_by_act[act]:
			var enemy = enemies[enemy_id]
			if enemy.get("type", "normal") == type:
				result.append(enemy)

	return result


func get_boss_pool(act: int) -> Array:
	return get_enemies_for_act(act, "boss")

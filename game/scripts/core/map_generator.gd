extends Node
## Map Generator - Procedural path generation
##
## Creates branching paths through acts with varied node types.

const MAP_WIDTH: int = 7
const MAP_HEIGHT: int = 15
const NODE_TYPES = ["combat", "elite", "shop", "rest", "event", "boss"]

# Node type weights per floor tier
const EARLY_WEIGHTS = {
	"combat": 70,
	"elite": 0,
	"shop": 10,
	"rest": 10,
	"event": 10,
	"boss": 0
}

const MID_WEIGHTS = {
	"combat": 60,
	"elite": 15,
	"shop": 10,
	"rest": 5,
	"event": 10,
	"boss": 0
}

const LATE_WEIGHTS = {
	"combat": 50,
	"elite": 25,
	"shop": 10,
	"rest": 5,
	"event": 10,
	"boss": 0
}


class MapNode:
	var x: int
	var y: int
	var node_type: String
	var connections: Array[MapNode] = []
	var id: String

	func _init(px: int, py: int, ptype: String) -> void:
		x = px
		y = py
		node_type = ptype
		id = "%d_%d" % [x, y]


var current_map: Array[Array] = []
var all_nodes: Dictionary = {}


func generate_map(floors: int = 15) -> Array[Array]:
	current_map.clear()
	all_nodes.clear()

	# Initialize grid
	for y in range(floors):
		var row: Array = []
		for x in range(MAP_WIDTH):
			row.append(null)
		current_map.append(row)

	# Generate path
	_generate_starting_nodes()
	_generate_middle_nodes()
	_generate_boss_node()
	_create_connections()

	return current_map


func _generate_starting_nodes() -> void:
	# Start with 3-4 nodes in bottom row
	var start_count = randi_range(3, 4)
	var spacing = MAP_WIDTH / (start_count + 1)

	for i in range(start_count):
		var x = (i + 1) * spacing
		var node = MapNode.new(x, 0, "combat")
		current_map[0][x] = node
		all_nodes[node.id] = node


func _generate_middle_nodes() -> void:
	for y in range(1, current_map.size() - 1):
		# Determine weights based on floor tier
		var weights = EARLY_WEIGHTS
		if y > 10:
			weights = LATE_WEIGHTS
		elif y > 5:
			weights = MID_WEIGHTS

		# Force rest every 5 floors
		if y % 5 == 0:
			_generate_row(y, "rest", 2)
		# Force shop every 7 floors
		elif y % 7 == 0:
			_generate_row(y, "shop", 2)
		else:
			# Generate 2-4 nodes per row
			var node_count = randi_range(2, 4)
			_generate_row_with_weights(y, weights, node_count)


func _generate_row(y: int, forced_type: String, count: int) -> void:
	var spacing = MAP_WIDTH / (count + 1)

	for i in range(count):
		var x = (i + 1) * spacing + randi_range(-1, 1)
		x = clampi(x, 0, MAP_WIDTH - 1)

		if current_map[y][x] == null:
			var node = MapNode.new(x, y, forced_type)
			current_map[y][x] = node
			all_nodes[node.id] = node


func _generate_row_with_weights(y: int, weights: Dictionary, count: int) -> void:
	var spacing = MAP_WIDTH / (count + 1)

	for i in range(count):
		var x = (i + 1) * spacing + randi_range(-1, 1)
		x = clampi(x, 0, MAP_WIDTH - 1)

		if current_map[y][x] == null:
			var node_type = _weighted_random_type(weights)
			var node = MapNode.new(x, y, node_type)
			current_map[y][x] = node
			all_nodes[node.id] = node


func _generate_boss_node() -> void:
	# Single boss node at top center
	var x = MAP_WIDTH / 2
	var y = current_map.size() - 1
	var node = MapNode.new(x, y, "boss")
	current_map[y][x] = node
	all_nodes[node.id] = node


func _create_connections() -> void:
	# Connect nodes: each node connects to 1-3 nodes in next row
	for y in range(current_map.size() - 1):
		var row = current_map[y]
		var next_row = current_map[y + 1]

		for x in range(MAP_WIDTH):
			var node = row[x]
			if node == null:
				continue

			# Find valid connections in next row
			var valid_targets: Array[MapNode] = []
			for nx in range(max(0, x - 2), min(MAP_WIDTH, x + 3)):
				var target = next_row[nx]
				if target != null:
					valid_targets.append(target)

			# Connect to 1-2 random targets
			if not valid_targets.is_empty():
				var connection_count = randi_range(1, min(2, valid_targets.size()))
				valid_targets.shuffle()

				for i in range(connection_count):
					node.connections.append(valid_targets[i])


func _weighted_random_type(weights: Dictionary) -> String:
	var total_weight = 0
	for weight in weights.values():
		total_weight += weight

	var roll = randi() % total_weight
	var current_weight = 0

	for type in weights.keys():
		current_weight += weights[type]
		if roll < current_weight:
			return type

	return "combat"


func get_available_paths(from_node_id: String) -> Array[MapNode]:
	if not all_nodes.has(from_node_id):
		return []

	var node = all_nodes[from_node_id]
	return node.connections


func get_node_at(x: int, y: int) -> MapNode:
	if y < 0 or y >= current_map.size():
		return null
	if x < 0 or x >= MAP_WIDTH:
		return null

	return current_map[y][x]


func get_starting_nodes() -> Array[MapNode]:
	var starting: Array[MapNode] = []
	for x in range(MAP_WIDTH):
		var node = current_map[0][x]
		if node != null:
			starting.append(node)
	return starting

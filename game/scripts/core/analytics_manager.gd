extends Node
## Analytics Manager
##
## Tracks gameplay metrics and telemetry for balance and improvement.

var analytics_enabled: bool = true
var session_start_time: int = 0
var events_queue: Array = []

var session_data: Dictionary = {
	"session_id": "",
	"start_time": 0,
	"events": []
}


func _ready() -> void:
	session_start_time = Time.get_unix_time_from_system()
	session_data.session_id = _generate_session_id()
	session_data.start_time = session_start_time
	print("Analytics Manager: Ready")


func _generate_session_id() -> String:
	return "%d_%d" % [Time.get_unix_time_from_system(), randi()]


func track_event(event_name: String, properties: Dictionary = {}) -> void:
	if not analytics_enabled:
		return

	var event = {
		"name": event_name,
		"timestamp": Time.get_unix_time_from_system(),
		"properties": properties
	}

	events_queue.append(event)
	session_data.events.append(event)

	# Batch send every 10 events
	if events_queue.size() >= 10:
		_flush_events()


func track_run_started(character: String, ascension: int) -> void:
	track_event("run_started", {
		"character": character,
		"ascension": ascension
	})


func track_run_ended(character: String, victory: bool, floor: int, duration: int) -> void:
	track_event("run_ended", {
		"character": character,
		"victory": victory,
		"floor": floor,
		"duration_seconds": duration
	})


func track_combat_ended(enemy_type: String, victory: bool, turns: int) -> void:
	track_event("combat_ended", {
		"enemy_type": enemy_type,
		"victory": victory,
		"turns": turns
	})


func track_card_played(card_id: String, card_type: String, cost: int) -> void:
	track_event("card_played", {
		"card_id": card_id,
		"card_type": card_type,
		"cost": cost
	})


func track_card_obtained(card_id: String, source: String) -> void:
	track_event("card_obtained", {
		"card_id": card_id,
		"source": source
	})


func track_relic_obtained(relic_id: String, source: String) -> void:
	track_event("relic_obtained", {
		"relic_id": relic_id,
		"source": source
	})


func track_shop_purchase(item_type: String, item_id: String, price: int) -> void:
	track_event("shop_purchase", {
		"item_type": item_type,
		"item_id": item_id,
		"price": price
	})


func track_event_chosen(event_id: String, choice: String) -> void:
	track_event("event_choice", {
		"event_id": event_id,
		"choice": choice
	})


func track_screen_view(screen_name: String) -> void:
	track_event("screen_view", {
		"screen": screen_name
	})


func track_error(error_message: String, context: String = "") -> void:
	track_event("error", {
		"message": error_message,
		"context": context
	})


func _flush_events() -> void:
	if events_queue.is_empty():
		return

	# In real implementation, send to analytics service
	print("Analytics: Flushing ", events_queue.size(), " events")

	# Save locally as backup
	_save_session_data()

	events_queue.clear()


func _save_session_data() -> void:
	var save_path = "user://analytics_session.json"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(session_data, "\t"))
		file.close()


func get_session_duration() -> int:
	return Time.get_unix_time_from_system() - session_start_time


func set_analytics_enabled(enabled: bool) -> void:
	analytics_enabled = enabled
	print("Analytics: ", "Enabled" if enabled else "Disabled")


func _exit_tree() -> void:
	_flush_events()

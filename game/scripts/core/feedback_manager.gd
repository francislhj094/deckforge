extends Node
## Feedback Manager
##
## Collects player feedback and bug reports for beta testing.

signal feedback_submitted(feedback_id: String)

var feedback_endpoint: String = "https://api.example.com/feedback"  # Replace with real endpoint
var feedback_history: Array = []


func _ready() -> void:
	print("Feedback Manager: Ready")


func submit_bug_report(title: String, description: String, reproduction_steps: String, severity: String = "medium") -> String:
	var bug_report = {
		"type": "bug",
		"title": title,
		"description": description,
		"reproduction_steps": reproduction_steps,
		"severity": severity,
		"timestamp": Time.get_unix_time_from_system(),
		"version": "1.0.0",
		"platform": OS.get_name(),
		"os_version": OS.get_version(),
		"system_info": _get_system_info()
	}

	var feedback_id = _generate_feedback_id()
	bug_report["id"] = feedback_id

	_save_locally(bug_report)
	_send_to_server(bug_report)

	feedback_submitted.emit(feedback_id)
	return feedback_id


func submit_feedback(category: String, message: String, rating: int = 0) -> String:
	var feedback = {
		"type": "feedback",
		"category": category,
		"message": message,
		"rating": rating,
		"timestamp": Time.get_unix_time_from_system(),
		"version": "1.0.0",
		"platform": OS.get_name()
	}

	var feedback_id = _generate_feedback_id()
	feedback["id"] = feedback_id

	_save_locally(feedback)
	_send_to_server(feedback)

	feedback_submitted.emit(feedback_id)
	return feedback_id


func submit_crash_report(error_message: String, stack_trace: String) -> String:
	var crash_report = {
		"type": "crash",
		"error": error_message,
		"stack_trace": stack_trace,
		"timestamp": Time.get_unix_time_from_system(),
		"version": "1.0.0",
		"system_info": _get_system_info()
	}

	var feedback_id = _generate_feedback_id()
	crash_report["id"] = feedback_id

	_save_locally(crash_report)
	_send_to_server(crash_report)

	return feedback_id


func _get_system_info() -> Dictionary:
	return {
		"os": OS.get_name(),
		"os_version": OS.get_version(),
		"processor": OS.get_processor_name(),
		"memory_mb": OS.get_memory_info()["physical"] / (1024 * 1024),
		"gpu": RenderingServer.get_video_adapter_name(),
		"screen_size": DisplayServer.screen_get_size(),
		"godot_version": Engine.get_version_info()
	}


func _generate_feedback_id() -> String:
	var timestamp = Time.get_unix_time_from_system()
	var random = randi()
	return "FB_%d_%d" % [timestamp, random]


func _save_locally(feedback: Dictionary) -> void:
	feedback_history.append(feedback)

	var save_path = "user://feedback_history.json"
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"feedback": feedback_history}, "\t"))
		file.close()


func _send_to_server(feedback: Dictionary) -> void:
	# In real implementation, use HTTPRequest to send feedback
	# For now, just log it
	print("Feedback: Sending to server - ", feedback.id)

	# HTTPRequest would be used here
	# var http = HTTPRequest.new()
	# add_child(http)
	# http.request(feedback_endpoint, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(feedback))


func get_feedback_history() -> Array:
	return feedback_history


func load_feedback_history() -> void:
	var save_path = "user://feedback_history.json"
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			var error = json.parse(file.get_as_text())
			file.close()

			if error == OK:
				feedback_history = json.data.get("feedback", [])

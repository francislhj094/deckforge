extends Node
## Performance Monitor
##
## Tracks and optimizes game performance.

signal performance_warning(metric: String, value: float)

var monitoring_enabled: bool = true
var fps_history: Array = []
var memory_history: Array = []
var max_history_size: int = 300  # 5 seconds at 60 FPS

var performance_stats: Dictionary = {
	"avg_fps": 0.0,
	"min_fps": 0.0,
	"max_fps": 0.0,
	"avg_frame_time": 0.0,
	"memory_usage_mb": 0.0,
	"draw_calls": 0,
	"objects_drawn": 0
}

# Performance thresholds
const FPS_WARNING_THRESHOLD: float = 30.0
const MEMORY_WARNING_THRESHOLD: int = 1024  # MB
const FRAME_TIME_WARNING: float = 33.0  # ms (below 30 FPS)


func _ready() -> void:
	set_process(monitoring_enabled)
	print("Performance Monitor: Ready")


func _process(_delta: float) -> void:
	if not monitoring_enabled:
		return

	_update_fps_stats()
	_update_memory_stats()
	_check_performance_warnings()


func _update_fps_stats() -> void:
	var current_fps = Engine.get_frames_per_second()
	fps_history.append(current_fps)

	if fps_history.size() > max_history_size:
		fps_history.pop_front()

	# Calculate stats
	if fps_history.size() > 0:
		var sum = 0.0
		var min_val = 999.0
		var max_val = 0.0

		for fps in fps_history:
			sum += fps
			min_val = min(min_val, fps)
			max_val = max(max_val, fps)

		performance_stats.avg_fps = sum / fps_history.size()
		performance_stats.min_fps = min_val
		performance_stats.max_fps = max_val
		performance_stats.avg_frame_time = 1000.0 / performance_stats.avg_fps if performance_stats.avg_fps > 0 else 0


func _update_memory_stats() -> void:
	var memory_info = OS.get_memory_info()
	var current_memory = memory_info.get("physical", 0) / (1024 * 1024)  # Convert to MB

	memory_history.append(current_memory)

	if memory_history.size() > max_history_size:
		memory_history.pop_front()

	performance_stats.memory_usage_mb = current_memory


func _check_performance_warnings() -> void:
	# FPS warning
	if performance_stats.avg_fps < FPS_WARNING_THRESHOLD:
		performance_warning.emit("fps", performance_stats.avg_fps)

	# Memory warning
	if performance_stats.memory_usage_mb > MEMORY_WARNING_THRESHOLD:
		performance_warning.emit("memory", performance_stats.memory_usage_mb)

	# Frame time warning
	if performance_stats.avg_frame_time > FRAME_TIME_WARNING:
		performance_warning.emit("frame_time", performance_stats.avg_frame_time)


func get_performance_stats() -> Dictionary:
	return performance_stats.duplicate()


func get_fps_average() -> float:
	return performance_stats.avg_fps


func get_memory_usage() -> float:
	return performance_stats.memory_usage_mb


func enable_monitoring(enabled: bool) -> void:
	monitoring_enabled = enabled
	set_process(enabled)


func clear_history() -> void:
	fps_history.clear()
	memory_history.clear()


func get_performance_summary() -> String:
	return """
Performance Summary:
- Average FPS: %.1f
- Min FPS: %.1f
- Max FPS: %.1f
- Frame Time: %.2f ms
- Memory: %.1f MB
""" % [
		performance_stats.avg_fps,
		performance_stats.min_fps,
		performance_stats.max_fps,
		performance_stats.avg_frame_time,
		performance_stats.memory_usage_mb
	]


func optimize_performance() -> void:
	# Clear unused resources
	ResourceLoader.clear_cache()

	# Force garbage collection
	# Note: GDScript doesn't expose GC directly, but releasing references helps


func is_performance_good() -> bool:
	return performance_stats.avg_fps >= 60.0 and performance_stats.memory_usage_mb < 512

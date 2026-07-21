extends Node
## Animation Manager
##
## Handles UI animations and transitions.
## Fully functional animation system.

var active_tweens: Dictionary = {}


func _ready() -> void:
	print("Animation Manager: Ready")


func fade_in(node: Node, duration: float = 0.3) -> void:
	if not node:
		return

	node.modulate = Color(1, 1, 1, 0)

	var tween = create_tween()
	tween.tween_property(node, "modulate:a", 1.0, duration).set_ease(Tween.EASE_OUT)

	_track_tween(node, tween)


func fade_out(node: Node, duration: float = 0.3) -> void:
	if not node:
		return

	var tween = create_tween()
	tween.tween_property(node, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)

	_track_tween(node, tween)


func slide_in_from_left(node: Control, duration: float = 0.4) -> void:
	if not node:
		return

	var original_x = node.position.x
	node.position.x = -node.size.x

	var tween = create_tween()
	tween.tween_property(node, "position:x", original_x, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	_track_tween(node, tween)


func slide_in_from_right(node: Control, duration: float = 0.4) -> void:
	if not node:
		return

	var original_x = node.position.x
	var screen_width = get_viewport().size.x
	node.position.x = screen_width

	var tween = create_tween()
	tween.tween_property(node, "position:x", original_x, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	_track_tween(node, tween)


func scale_popup(node: Control, duration: float = 0.3) -> void:
	if not node:
		return

	node.scale = Vector2(0.5, 0.5)
	node.modulate = Color(1, 1, 1, 0)

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector2(1.0, 1.0), duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(node, "modulate:a", 1.0, duration).set_ease(Tween.EASE_OUT)

	_track_tween(node, tween)


func bounce(node: Node, intensity: float = 1.1, duration: float = 0.3) -> void:
	if not node:
		return

	var original_scale = node.scale

	var tween = create_tween()
	tween.tween_property(node, "scale", original_scale * intensity, duration * 0.4).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", original_scale, duration * 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_ELASTIC)

	_track_tween(node, tween)


func shake(node: Node, intensity: float = 10.0, duration: float = 0.3) -> void:
	if not node:
		return

	var original_position = node.position
	var tween = create_tween()

	var shake_count = 8
	var shake_duration = duration / shake_count

	for i in range(shake_count):
		var shake_amount = intensity * (1.0 - float(i) / shake_count)
		var offset = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
		tween.tween_property(node, "position", original_position + offset, shake_duration)

	tween.tween_property(node, "position", original_position, shake_duration)

	_track_tween(node, tween)


func pulse(node: Node, scale_to: float = 1.1, duration: float = 0.5, loops: int = -1) -> void:
	if not node:
		return

	var original_scale = node.scale

	var tween = create_tween()
	if loops != -1:
		tween.set_loops(loops)
	else:
		tween.set_loops()

	tween.tween_property(node, "scale", original_scale * scale_to, duration * 0.5).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(node, "scale", original_scale, duration * 0.5).set_ease(Tween.EASE_IN_OUT)

	_track_tween(node, tween)


func card_hover(card: Control) -> void:
	if not card:
		return

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(card, "position:y", card.position.y - 20, 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.05, 1.05), 0.2).set_ease(Tween.EASE_OUT)

	_track_tween(card, tween)


func card_unhover(card: Control, original_y: float) -> void:
	if not card:
		return

	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(card, "position:y", original_y, 0.2).set_ease(Tween.EASE_IN)
	tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_IN)

	_track_tween(card, tween)


func card_play(card: Control, target_position: Vector2, duration: float = 0.5) -> void:
	if not card:
		return

	var tween = create_tween()
	tween.set_parallel(true)

	# Move to target
	tween.tween_property(card, "position", target_position, duration).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_CUBIC)

	# Rotate slightly
	tween.tween_property(card, "rotation_degrees", randf_range(-15, 15), duration * 0.3).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(card, "rotation_degrees", 0, duration * 0.2).set_ease(Tween.EASE_IN)

	# Fade out at the end
	tween.tween_property(card, "modulate:a", 0.0, duration * 0.3).set_delay(duration * 0.7)

	_track_tween(card, tween)


func health_change(health_bar: Node, duration: float = 0.3) -> void:
	if not health_bar:
		return

	bounce(health_bar, 1.05, duration)


func screen_transition_fade(from_scene: Control, to_scene: Control, duration: float = 0.5) -> void:
	if from_scene:
		fade_out(from_scene, duration * 0.4)

	if to_scene:
		to_scene.modulate = Color(1, 1, 1, 0)
		await get_tree().create_timer(duration * 0.3).timeout
		fade_in(to_scene, duration * 0.6)


func button_press(button: Control) -> void:
	if not button:
		return

	var tween = create_tween()
	tween.tween_property(button, "scale", Vector2(0.95, 0.95), 0.05)
	tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.05)

	_track_tween(button, tween)


func _track_tween(node: Node, tween: Tween) -> void:
	var node_id = node.get_instance_id()

	# Cancel existing tween for this node
	if active_tweens.has(node_id) and is_instance_valid(active_tweens[node_id]):
		active_tweens[node_id].kill()

	active_tweens[node_id] = tween

	tween.finished.connect(func(): _cleanup_tween(node_id))


func _cleanup_tween(node_id: int) -> void:
	active_tweens.erase(node_id)


func stop_animation(node: Node) -> void:
	if not node:
		return

	var node_id = node.get_instance_id()
	if active_tweens.has(node_id) and is_instance_valid(active_tweens[node_id]):
		active_tweens[node_id].kill()
		active_tweens.erase(node_id)


func stop_all_animations() -> void:
	for tween in active_tweens.values():
		if is_instance_valid(tween):
			tween.kill()
	active_tweens.clear()

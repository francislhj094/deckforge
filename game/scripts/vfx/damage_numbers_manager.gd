extends Node2D
## Damage Numbers Manager
##
## Creates and animates floating damage numbers.
## Fully functional damage number system.

var damage_number_scene: PackedScene
var active_numbers: Array = []


func _ready() -> void:
	print("Damage Numbers Manager: Ready")


func show_damage(position: Vector2, amount: int, is_player: bool = false) -> void:
	var number = _create_damage_number(position, amount, is_player)
	add_child(number)
	active_numbers.append(number)
	_animate_damage_number(number)


func show_block(position: Vector2, amount: int) -> void:
	var number = _create_block_number(position, amount)
	add_child(number)
	active_numbers.append(number)
	_animate_block_number(number)


func show_heal(position: Vector2, amount: int) -> void:
	var number = _create_heal_number(position, amount)
	add_child(number)
	active_numbers.append(number)
	_animate_heal_number(number)


func _create_damage_number(position: Vector2, amount: int, is_player: bool) -> Label:
	var label = Label.new()
	label.text = str(amount)
	label.position = position

	# Style
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", Color.RED if is_player else Color.ORANGE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)

	label.set_meta("lifetime", 1.2)
	label.set_meta("elapsed", 0.0)
	label.set_meta("type", "damage")

	return label


func _create_block_number(position: Vector2, amount: int) -> Label:
	var label = Label.new()
	label.text = str(amount)
	label.position = position

	# Style
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 3)

	label.set_meta("lifetime", 1.0)
	label.set_meta("elapsed", 0.0)
	label.set_meta("type", "block")

	return label


func _create_heal_number(position: Vector2, amount: int) -> Label:
	var label = Label.new()
	label.text = "+" + str(amount)
	label.position = position

	# Style
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 3)

	label.set_meta("lifetime", 1.0)
	label.set_meta("elapsed", 0.0)
	label.set_meta("type", "heal")

	return label


func _animate_damage_number(number: Label) -> void:
	var tween = create_tween()
	tween.set_parallel(true)

	# Move upward
	tween.tween_property(number, "position:y", number.position.y - 80, 1.2).set_ease(Tween.EASE_OUT)

	# Fade out
	tween.tween_property(number, "modulate:a", 0.0, 1.2).set_ease(Tween.EASE_IN)

	# Scale up then down
	tween.tween_property(number, "scale", Vector2(1.5, 1.5), 0.15).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(number, "scale", Vector2(1.0, 1.0), 0.15).set_ease(Tween.EASE_IN)

	tween.finished.connect(func(): _cleanup_number(number))


func _animate_block_number(number: Label) -> void:
	var tween = create_tween()
	tween.set_parallel(true)

	# Move upward slightly
	tween.tween_property(number, "position:y", number.position.y - 50, 1.0).set_ease(Tween.EASE_OUT)

	# Fade out
	tween.tween_property(number, "modulate:a", 0.0, 1.0).set_ease(Tween.EASE_IN)

	tween.finished.connect(func(): _cleanup_number(number))


func _animate_heal_number(number: Label) -> void:
	var tween = create_tween()
	tween.set_parallel(true)

	# Move upward
	tween.tween_property(number, "position:y", number.position.y - 60, 1.0).set_ease(Tween.EASE_OUT)

	# Fade out
	tween.tween_property(number, "modulate:a", 0.0, 1.0).set_ease(Tween.EASE_IN)

	# Pulse
	tween.tween_property(number, "scale", Vector2(1.3, 1.3), 0.2).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(number, "scale", Vector2(1.0, 1.0), 0.2).set_ease(Tween.EASE_IN)

	tween.finished.connect(func(): _cleanup_number(number))


func _cleanup_number(number: Label) -> void:
	if number in active_numbers:
		active_numbers.erase(number)
	number.queue_free()


func clear_all_numbers() -> void:
	for number in active_numbers:
		number.queue_free()
	active_numbers.clear()

extends Control
## Event scene for random encounters
##
## Players make choices that affect their run.

@onready var event_name_label: Label = $CenterContainer/VBoxContainer/EventName
@onready var event_description_label: Label = $CenterContainer/VBoxContainer/EventDescription
@onready var choices_container: VBoxContainer = $CenterContainer/VBoxContainer/ChoicesContainer
@onready var result_label: Label = $CenterContainer/VBoxContainer/ResultLabel
@onready var continue_button: Button = $CenterContainer/VBoxContainer/ContinueButton

var current_event: Dictionary = {}
var outcome_applied: bool = false


func _ready() -> void:
	_load_random_event()
	_connect_signals()
	_animate_entrance()

	continue_button.visible = false
	result_label.text = ""


func _connect_signals() -> void:
	continue_button.pressed.connect(_on_continue_pressed)
	continue_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
	continue_button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _load_random_event() -> void:
	current_event = EventDatabase.get_random_event()

	if current_event.is_empty():
		push_error("Failed to load event")
		_return_to_map()
		return

	event_name_label.text = current_event.get("name", "Unknown Event")
	event_description_label.text = current_event.get("description", "Something happens.")

	_display_choices()


func _display_choices() -> void:
	# Clear existing choices
	for child in choices_container.get_children():
		child.queue_free()

	if not current_event.has("choices"):
		push_error("Event has no choices")
		return

	for i in range(current_event.choices.size()):
		var choice = current_event.choices[i]

		var choice_button = Button.new()
		choice_button.text = choice.get("text", "Choice %d" % (i + 1))
		choice_button.custom_minimum_size = Vector2(700, 50)
		choice_button.add_theme_font_size_override("font_size", 20)

		# Check if choice requirements are met
		if EventDatabase.evaluate_choice_requirements(choice):
			choice_button.pressed.connect(_on_choice_selected.bind(i))
			choice_button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
		else:
			choice_button.disabled = true
			choice_button.text += " (Requirements not met)"

		choices_container.add_child(choice_button)


func _on_choice_selected(choice_index: int) -> void:
	if outcome_applied:
		return

	if choice_index < 0 or choice_index >= current_event.choices.size():
		push_error("Invalid choice index: ", choice_index)
		return

	var choice = current_event.choices[choice_index]

	# Get weighted outcome
	var outcome = EventDatabase.get_choice_outcome(choice)

	# Apply outcome
	var result_text = EventDatabase.apply_outcome(outcome)

	# Display result
	result_label.text = result_text
	outcome_applied = true

	# Hide choices, show continue button
	choices_container.visible = false
	continue_button.visible = true

	AudioManager.play_ui_sound("click")


func _on_continue_pressed() -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(_return_to_map)


func _return_to_map() -> void:
	RunManager.advance_floor()
	GameManager.change_scene("res://scenes/map/map_scene.tscn")

extends Control
## Interactive card UI element
##
## Displays card information and handles player interaction.

signal card_played(card_index: int)

@onready var panel: PanelContainer = $PanelContainer
@onready var name_label: Label = $PanelContainer/VBox/NameLabel
@onready var cost_label: Label = $PanelContainer/CostLabel
@onready var desc_label: RichTextLabel = $PanelContainer/VBox/DescLabel
@onready var art_rect: ColorRect = $PanelContainer/VBox/ArtRect
@onready var type_label: Label = $PanelContainer/VBox/TypeLabel

var card_data: Dictionary = {}
var card_index: int = -1
var is_hovered: bool = false
var can_afford: bool = true

const HOVER_OFFSET = Vector2(0, -40)
const HOVER_SCALE = Vector2(1.15, 1.15)


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

	# Make clickable
	gui_input.connect(_on_gui_input)


func setup(data: Dictionary, index: int) -> void:
	card_data = data
	card_index = index

	_update_display()


func _update_display() -> void:
	name_label.text = card_data.get("name", "Unknown")
	cost_label.text = str(card_data.get("cost", 0))
	type_label.text = card_data.get("type", "").capitalize()

	# Parse description (replace {damage}, {block}, etc with actual values)
	var description = card_data.get("description", "")
	description = _parse_description(description)
	desc_label.text = description

	# Color by rarity
	var rarity = card_data.get("rarity", "common")
	_set_card_color(rarity)


func _parse_description(desc: String) -> String:
	# Extract values from effects
	var effects = card_data.get("effects", [])

	for effect in effects:
		var effect_type = effect.get("type", "")
		var amount = effect.get("amount", 0)

		match effect_type:
			"damage":
				desc = desc.replace("{damage}", "[color=#C4612F]" + str(amount) + "[/color]")
			"block":
				desc = desc.replace("{block}", "[color=#5C8A7A]" + str(amount) + "[/color]")
			"draw":
				desc = desc.replace("{draw}", "[color=#4A7BA7]" + str(amount) + "[/color]")
			"energy":
				desc = desc.replace("{energy}", "[color=#C4612F]" + str(amount) + "[/color]")
			"apply_status":
				var status = effect.get("status", "")
				desc = desc.replace("{" + status + "}", "[color=#B565A7]" + str(amount) + "[/color]")

	return desc


func _set_card_color(rarity: String) -> void:
	match rarity:
		"common":
			art_rect.color = Color(0.6, 0.6, 0.6, 0.3)
		"uncommon":
			art_rect.color = Color(0.4, 0.6, 0.8, 0.3)
		"rare":
			art_rect.color = Color(0.8, 0.6, 0.2, 0.3)


func _on_mouse_entered() -> void:
	is_hovered = true
	_animate_hover(true)
	AudioManager.play_ui_sound("hover")


func _on_mouse_exited() -> void:
	is_hovered = false
	_animate_hover(false)


func _animate_hover(hover: bool) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_parallel(true)

	if hover:
		tween.tween_property(self, "position", position + HOVER_OFFSET, 0.2)
		tween.tween_property(self, "scale", HOVER_SCALE, 0.2)
		z_index = 10
	else:
		tween.tween_property(self, "position", position - HOVER_OFFSET, 0.2)
		tween.tween_property(self, "scale", Vector2.ONE, 0.2)
		z_index = 0


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if can_afford:
				card_played.emit(card_index)
			else:
				AudioManager.play_ui_sound("error")


func set_affordability(affordable: bool) -> void:
	can_afford = affordable

	if not affordable:
		modulate = Color(0.7, 0.7, 0.7)
	else:
		modulate = Color.WHITE

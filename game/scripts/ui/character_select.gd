extends Control
## Character selection screen
##
## Let players choose their character before starting a run.

@onready var warrior_button: Button = $CenterContainer/VBoxContainer/CharacterGrid/WarriorCard/SelectButton
@onready var rogue_button: Button = $CenterContainer/VBoxContainer/CharacterGrid/RogueCard/SelectButton
@onready var mage_button: Button = $CenterContainer/VBoxContainer/CharacterGrid/MageCard/SelectButton
@onready var back_button: Button = $BackButton

@onready var warrior_name: Label = $CenterContainer/VBoxContainer/CharacterGrid/WarriorCard/NameLabel
@onready var warrior_desc: Label = $CenterContainer/VBoxContainer/CharacterGrid/WarriorCard/DescLabel
@onready var warrior_hp: Label = $CenterContainer/VBoxContainer/CharacterGrid/WarriorCard/HPLabel

@onready var rogue_name: Label = $CenterContainer/VBoxContainer/CharacterGrid/RogueCard/NameLabel
@onready var rogue_desc: Label = $CenterContainer/VBoxContainer/CharacterGrid/RogueCard/DescLabel
@onready var rogue_hp: Label = $CenterContainer/VBoxContainer/CharacterGrid/RogueCard/HPLabel

@onready var mage_name: Label = $CenterContainer/VBoxContainer/CharacterGrid/MageCard/NameLabel
@onready var mage_desc: Label = $CenterContainer/VBoxContainer/CharacterGrid/MageCard/DescLabel
@onready var mage_hp: Label = $CenterContainer/VBoxContainer/CharacterGrid/MageCard/HPLabel


func _ready() -> void:
	_setup_character_cards()
	_connect_signals()
	_animate_entrance()


func _setup_character_cards() -> void:
	# Warrior
	warrior_name.text = "THE IRONCLAD"
	warrior_desc.text = "A balanced fighter with strong attacks and defenses."
	warrior_hp.text = "Starting HP: 80"

	# Rogue / Silent
	rogue_name.text = "THE SILENT"
	rogue_desc.text = "A cunning assassin specializing in poison and card draw."
	rogue_hp.text = "Starting HP: 70"
	rogue_button.disabled = false  # NOW AVAILABLE!

	# Mage / Defect
	mage_name.text = "THE DEFECT"
	mage_desc.text = "An automaton that channels powerful elemental orbs."
	mage_hp.text = "Starting HP: 75"
	mage_button.disabled = false  # NOW AVAILABLE!


func _connect_signals() -> void:
	warrior_button.pressed.connect(func(): _on_character_selected("warrior"))
	rogue_button.pressed.connect(func(): _on_character_selected("silent"))
	mage_button.pressed.connect(func(): _on_character_selected("defect"))
	back_button.pressed.connect(_on_back_pressed)

	# UI sounds
	for button in [warrior_button, rogue_button, mage_button, back_button]:
		if not button.disabled:
			button.mouse_entered.connect(func(): AudioManager.play_ui_sound("hover"))
			button.pressed.connect(func(): AudioManager.play_ui_sound("click"))


func _animate_entrance() -> void:
	modulate.a = 0.0
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 1.0, 0.6)


func _on_character_selected(character_id: String) -> void:
	print("Character selected: ", character_id)

	# Fade out and start run
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.finished.connect(func(): GameManager.start_new_run(character_id))


func _on_back_pressed() -> void:
	GameManager.return_to_main_menu()

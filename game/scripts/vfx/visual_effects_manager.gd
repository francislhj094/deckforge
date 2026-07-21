extends Node2D
## Visual Effects Manager
##
## Manages particle effects, animations, and visual feedback.
## Fully functional visual effects system.

signal effect_completed(effect_id: String)

var effect_pool: Dictionary = {}
var active_effects: Array = []

# Particle presets
var particle_presets: Dictionary = {
	"damage_hit": {
		"color": Color(1.0, 0.2, 0.2),
		"particle_count": 10,
		"lifetime": 0.5,
		"speed": 150.0,
		"spread": 45.0
	},
	"block_gain": {
		"color": Color(0.3, 0.7, 1.0),
		"particle_count": 8,
		"lifetime": 0.4,
		"speed": 100.0,
		"spread": 30.0
	},
	"heal": {
		"color": Color(0.2, 1.0, 0.3),
		"particle_count": 12,
		"lifetime": 0.6,
		"speed": 80.0,
		"spread": 60.0
	},
	"buff": {
		"color": Color(1.0, 0.8, 0.2),
		"particle_count": 15,
		"lifetime": 0.7,
		"speed": 120.0,
		"spread": 90.0
	},
	"debuff": {
		"color": Color(0.6, 0.2, 0.8),
		"particle_count": 12,
		"lifetime": 0.6,
		"speed": 100.0,
		"spread": 75.0
	},
	"card_play": {
		"color": Color(1.0, 1.0, 0.8),
		"particle_count": 6,
		"lifetime": 0.4,
		"speed": 200.0,
		"spread": 20.0
	},
	"card_exhaust": {
		"color": Color(0.8, 0.3, 0.3),
		"particle_count": 20,
		"lifetime": 0.8,
		"speed": 150.0,
		"spread": 120.0
	},
	"gold_gain": {
		"color": Color(1.0, 0.84, 0.0),
		"particle_count": 10,
		"lifetime": 0.6,
		"speed": 100.0,
		"spread": 45.0
	},
	"relic_obtain": {
		"color": Color(0.9, 0.7, 1.0),
		"particle_count": 25,
		"lifetime": 1.0,
		"speed": 120.0,
		"spread": 180.0
	},
	"energy_gain": {
		"color": Color(0.4, 0.8, 1.0),
		"particle_count": 8,
		"lifetime": 0.5,
		"speed": 150.0,
		"spread": 60.0
	}
}


func _ready() -> void:
	print("Visual Effects Manager: Ready")


func play_effect(effect_type: String, position: Vector2, intensity: float = 1.0) -> void:
	if not particle_presets.has(effect_type):
		push_warning("Effect type not found: " + effect_type)
		return

	var preset = particle_presets[effect_type]
	_spawn_particles(position, preset, intensity)


func _spawn_particles(position: Vector2, preset: Dictionary, intensity: float) -> void:
	var particle_count = int(preset.particle_count * intensity)

	for i in range(particle_count):
		var particle = _create_particle(position, preset)
		add_child(particle)
		active_effects.append(particle)


func _create_particle(position: Vector2, preset: Dictionary) -> Node2D:
	var particle = Node2D.new()
	particle.position = position

	# Visual representation (ColorRect for now)
	var visual = ColorRect.new()
	visual.color = preset.color
	visual.size = Vector2(8, 8)
	visual.position = -visual.size / 2
	particle.add_child(visual)

	# Animation
	var angle = randf() * TAU
	var speed = preset.speed + randf_range(-50, 50)
	var velocity = Vector2(cos(angle), sin(angle)) * speed

	particle.set_meta("velocity", velocity)
	particle.set_meta("lifetime", preset.lifetime)
	particle.set_meta("elapsed", 0.0)
	particle.set_meta("initial_alpha", preset.color.a)

	return particle


func _process(delta: float) -> void:
	var to_remove = []

	for particle in active_effects:
		var elapsed = particle.get_meta("elapsed") + delta
		particle.set_meta("elapsed", elapsed)

		var lifetime = particle.get_meta("lifetime")
		if elapsed >= lifetime:
			to_remove.append(particle)
			continue

		# Update position
		var velocity = particle.get_meta("velocity")
		particle.position += velocity * delta

		# Apply gravity
		velocity.y += 400.0 * delta
		particle.set_meta("velocity", velocity)

		# Fade out
		var alpha_ratio = 1.0 - (elapsed / lifetime)
		var visual = particle.get_child(0)
		if visual is ColorRect:
			var color = visual.color
			color.a = particle.get_meta("initial_alpha") * alpha_ratio
			visual.color = color

	# Cleanup
	for particle in to_remove:
		active_effects.erase(particle)
		particle.queue_free()


func play_damage_effect(position: Vector2, damage: int) -> void:
	var intensity = minf(damage / 30.0, 3.0)
	play_effect("damage_hit", position, intensity)


func play_block_effect(position: Vector2, block: int) -> void:
	var intensity = minf(block / 20.0, 2.0)
	play_effect("block_gain", position, intensity)


func play_heal_effect(position: Vector2, heal: int) -> void:
	var intensity = minf(heal / 15.0, 2.0)
	play_effect("heal", position, intensity)


func play_card_effect(position: Vector2, card_type: String) -> void:
	match card_type:
		"attack":
			play_effect("damage_hit", position, 0.8)
		"skill":
			play_effect("card_play", position, 1.0)
		"power":
			play_effect("buff", position, 1.2)


func play_status_effect(position: Vector2, status: String, is_buff: bool) -> void:
	if is_buff:
		play_effect("buff", position)
	else:
		play_effect("debuff", position)


func play_gold_effect(position: Vector2) -> void:
	play_effect("gold_gain", position, 1.5)


func play_relic_effect(position: Vector2) -> void:
	play_effect("relic_obtain", position, 2.0)


func play_energy_effect(position: Vector2) -> void:
	play_effect("energy_gain", position, 1.0)


func clear_all_effects() -> void:
	for particle in active_effects:
		particle.queue_free()
	active_effects.clear()

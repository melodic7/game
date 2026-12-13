# damage_number.gd
class_name DamageNumber
extends Node2D

@export var rise_distance: float = 40.0  # How far the number floats up
@export var lifetime: float = 0.6        # Seconds until it disappears
@export var pixel_font: Font = preload("res://Fonts/daydream_3/Daydream DEMO.otf")

var label: Label

# Call this from anywhere to spawn a number at a world position
static func spawn(parent: Node, pos: Vector2, amount: float) -> void:
	var n := DamageNumber.new()
	# Random offset so overlapping numbers don't stack exactly
	n.position = pos + Vector2(randf_range(-25.0, 25.0), randf_range(-35.0, -15.0))
	parent.add_child(n)
	n.show_amount(amount)

func show_amount(amount: float) -> void:
	label = Label.new()
	label.text = str(int(round(amount)))
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color.YELLOW)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 3)
	if pixel_font:
		label.add_theme_font_override("font", pixel_font)
	add_child(label)

	# Float upward and fade out at the same time
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - rise_distance, lifetime)
	tween.tween_property(label, "modulate:a", 0.0, lifetime)
	tween.finished.connect(queue_free)

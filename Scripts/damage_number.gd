# damage_number.gd
class_name DamageNumber
extends Node2D

@export var rise_distance: float = 40.0  # How far the number floats up
@export var lifetime: float = 0.6        # Seconds until it disappears
@export var pixel_font: Font = preload("res://Fonts/daydream_3/Daydream DEMO.otf")

const BIG_HIT := 20.0  # Hits at or above this damage get a bigger, orange number

var label: Label

# Call from anywhere to spawn a number at a world position.
# `amount` must be the damage actually dealt (see Enemy.take_damage).
static func spawn(parent: Node, world_pos: Vector2, amount: float) -> void:
	var n := DamageNumber.new()
	parent.add_child(n)  # add first so global_position is valid
	# Random offset so overlapping numbers don't stack exactly
	n.global_position = world_pos + Vector2(randf_range(-25.0, 25.0), randf_range(-35.0, -15.0))
	n.show_amount(amount)

func show_amount(amount: float) -> void:
	var shown := maxi(1, roundi(amount))  # never show 0 for a real hit
	var is_big := amount >= BIG_HIT

	label = Label.new()
	label.text = str(shown)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(60.0, 0.0)
	label.position = Vector2(-30.0, -10.0)  # center the text on this node
	label.add_theme_font_size_override("font_size", 22 if is_big else 14)
	label.add_theme_color_override("font_color", Color.ORANGE if is_big else Color.YELLOW)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 3)
	if pixel_font:
		label.add_theme_font_override("font", pixel_font)
	add_child(label)

	# Pop in: start small, overshoot, then settle
	scale = Vector2.ONE * 0.5
	var pop := create_tween()
	pop.tween_property(self, "scale", Vector2.ONE * 1.3, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(self, "scale", Vector2.ONE, 0.06)

	# Float up, and fade out over the second half of the lifetime
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - rise_distance, lifetime).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, lifetime * 0.6).set_delay(lifetime * 0.4)
	tween.finished.connect(queue_free)

# wepon.gd  (filename kept as-is so existing scene references still work)
class_name Weapon
extends Area2D

@export var damage: float = 10.0
@export var knockback_force: float = 400.0

var power := 1.0             # set by Player from upgrades
var knockback_scale := 1.0   # set by Player from upgrades

func _ready() -> void:
	# Connect in code only if the scene didn't already connect it
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is Enemy:
		var enemy := body as Enemy
		var push_dir := (enemy.global_position - global_position).normalized()
		enemy.take_damage(damage * power, push_dir, knockback_force * knockback_scale)

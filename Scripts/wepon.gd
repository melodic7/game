#wepon.gd
extends Area2D

var damage = 10.0
var power = 1.0

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies") and body.has_method("AmIDead"):
		body.position.y -= randf_range(25.0,50.0)
		var dealt: float = damage * power
		body.hp -= dealt
		DamageNumber.spawn(get_tree().current_scene, body.global_position, dealt)
		body.AmIDead()

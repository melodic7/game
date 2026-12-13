# Enemy.gd
extends CharacterBody2D

signal YouKilledABadGuy(exp_amount)

const SPEED = 300.0
var hp: float = 23.0
var dead: bool = false

@onready var player = get_tree().get_first_node_in_group("Player")

func _ready() -> void:
	# Enemies are spawned as children of the World node, so the parent holds wave_count
	var world = get_parent()
	if world and "wave_count" in world:
		hp = 23.0 * (1.0 + (world.wave_count / 10.0))

	# Ignore physical collisions with the player so enemies don't stick to them
	if player:
		add_collision_exception_with(player)
		player.add_collision_exception_with(self)

func _physics_process(_delta: float) -> void:
	if dead or player == null:
		return
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * SPEED
	move_and_slide()

func AmIDead() -> void:
	# Guard so an enemy hit by two weapon hits in the same frame only pays out XP once
	if dead or hp > 0:
		return
	dead = true
	YouKilledABadGuy.emit(25)
	queue_free()

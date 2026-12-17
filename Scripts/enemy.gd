class_name Enemy
extends CharacterBody2D

signal died(exp_amount: int)

const SPEED := 300.0
const BASE_HP := 23.0
const EXP_REWARD := 25
const KNOCKBACK_DECAY := 1800.0

var hp: float
var dead := false
var knockback := Vector2.ZERO
var player: Player

func _ready() -> void:
	add_to_group("Enemies")
	hp = BASE_HP
	var world = get_parent()  # untyped so wave_count resolves at runtime
	if world and "wave_count" in world:
		hp = BASE_HP * (1.0 + world.wave_count / 10.0)

	player = get_tree().get_first_node_in_group("Player") as Player
	if player:
		add_collision_exception_with(player)
		player.add_collision_exception_with(self)

func _physics_process(delta: float) -> void:
	if dead:
		return
	knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
	if is_instance_valid(player):
		velocity = global_position.direction_to(player.global_position) * SPEED + knockback
	else:
		velocity = knockback
	move_and_slide()

func take_damage(amount: float, push_dir: Vector2 = Vector2.ZERO, push_force: float = 0.0) -> void:
	if dead:
		return
	hp -= amount
	knockback = push_dir * push_force
	DamageNumber.spawn(get_tree().current_scene, global_position, amount)
	if hp <= 0.0:
		_die()

func _die() -> void:
	dead = true
	died.emit(EXP_REWARD)
	queue_free()

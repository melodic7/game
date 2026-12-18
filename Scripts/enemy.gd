# enemy.gd
class_name Enemy
extends CharacterBody2D

signal died(exp_amount: int)

const SPEED := 300.0
const BASE_HP := 23.0
const BASE_DMG := 40.0
const EXP_REWARD := 25
const KNOCKBACK_DECAY := 1800.0
const SHAKE_ON_HIT := 2.0
const SHAKE_ON_DEATH := 6.0

var hp: float
var dmg: float = BASE_DMG
var dead := false
var knockback := Vector2.ZERO
var player: Player

var _base_modulate: Color = Color.WHITE
var _flash_tween: Tween

func _ready() -> void:
	add_to_group("Enemies")
	_base_modulate = modulate
	hp = BASE_HP
	var world = get_parent()  # untyped so wave_count resolves at runtime
	if world and "wave_count" in world:
		hp = BASE_HP * (1.0 + world.wave_count / 10.0)

	player = get_tree().get_first_node_in_group("Player") as Player
	if player:
		dmg = BASE_DMG * (1.0 + (float(player.level) + 3.0) / 100.0)
		add_collision_exception_with(player)
		player.add_collision_exception_with(self)

func _physics_process(delta: float) -> void:
	if dead:
		return
	knockback = knockback.move_toward(Vector2.ZERO, KNOCKBACK_DECAY * delta)
	var chase := Vector2.ZERO
	if is_instance_valid(player):
		chase = global_position.direction_to(player.global_position) * SPEED
	velocity = chase + knockback
	move_and_slide()

func take_damage(amount: float, push_dir: Vector2 = Vector2.ZERO, push_force: float = 0.0) -> void:
	if dead:
		return
	var dealt := minf(amount, hp)  # can't deal more damage than the HP left
	hp -= amount
	knockback = push_dir * push_force
	DamageNumber.spawn(get_tree().current_scene, global_position, dealt)
	_hit_feedback()
	if hp <= 0.0:
		_die()

func _hit_feedback() -> void:
	if _flash_tween:
		_flash_tween.kill()
	modulate = Color(3.0, 3.0, 3.0)  # over-bright white flash
	_flash_tween = create_tween()
	_flash_tween.tween_property(self, "modulate", _base_modulate, 0.1)
	_shake_camera(SHAKE_ON_HIT)

func _die() -> void:
	dead = true
	remove_from_group("Enemies")
	# Deferred because this can run inside a physics callback
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	died.emit(EXP_REWARD)
	_shake_camera(SHAKE_ON_DEATH)
	if _flash_tween:
		_flash_tween.kill()
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2.ONE * 1.4, 0.15)
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.finished.connect(queue_free)

func _shake_camera(amount: float) -> void:
	var cam = get_viewport().get_camera_2d()  # untyped: the camera may not have add_shake
	if cam and cam.has_method("add_shake"):
		cam.add_shake(amount)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.HP -= dmg

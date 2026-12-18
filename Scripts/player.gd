class_name Player extends CharacterBody2D

signal leveled_up(new_level: int)
signal progress_changed(level: int, exp_points: int, exp_needed: int)
signal damaged(current_hp: float, max_hp: float) # Renamed for clarity

const BASE_SPEED := 900.0
@export var weapon_scene: PackedScene
@export var orbit_radius: float = 80.0
@export var punch_distance: float = 40.0
@export var punch_duration: float = 0.10
@export var punch_rest: float = 0.05

var level := 0
var exp_points := 0
var max_hp: float = 120.0

# This setter triggers ONLY when HP decreases
var HP: float = 120.0:
	set(value):
		var clamped := clampf(value, 0.0, max_hp)
		var took_damage := clamped < HP
		HP = clamped
		if took_damage:
			damaged.emit(HP, max_hp)

var move_speed := BASE_SPEED
var weapon_power := 1.0
var knockback_scale := 1.0
var current_weapon: Weapon = null
var punching := false
var punch_time := 0.0

func _ready() -> void:
	max_hp = calculate_max_hp()
	HP = max_hp # Increases/matches HP, so 'damaged' will NOT fire here

func calculate_max_hp() -> float:
	return 120.0 * (1.0 + float((level + 1.0 / 20.0)) / 100.0)

func take_damage(amount: float) -> void:
	HP -= amount # Automatically triggers the setter above

func heal(amount: float) -> void:
	HP += amount # Increases HP, so 'damaged' will NOT fire

func exp_needed() -> int:
	return 125 * (level + 1)

func _physics_process(delta: float) -> void:
	velocity = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * move_speed
	move_and_slide()
	if Input.is_action_just_pressed("Clicked"):
		punching = true
		punch_time = 0.0
	if Input.is_action_pressed("Clicked"):
		_ensure_weapon()
		_aim_weapon(delta)
	else:
		_release_weapon()

func add_exp(amount: int) -> void:
	exp_points += amount
	while exp_points >= exp_needed():
		exp_points -= exp_needed()
		level += 1
		max_hp = calculate_max_hp()
		leveled_up.emit(level)
	progress_changed.emit(level, exp_points, exp_needed())

func _ensure_weapon() -> void:
	if current_weapon != null or weapon_scene == null:
		return
	current_weapon = weapon_scene.instantiate() as Weapon
	current_weapon.power = weapon_power
	current_weapon.knockback_scale = knockback_scale
	add_child(current_weapon)

func _release_weapon() -> void:
	if current_weapon != null:
		current_weapon.queue_free()
		current_weapon = null
	punching = false

func _aim_weapon(delta: float) -> void:
	if current_weapon == null:
		return
	var dir := global_position.direction_to(get_global_mouse_position())
	var extend := 0.0
	if punching:
		var cycle := punch_duration + punch_rest
		punch_time = fmod(punch_time + delta, cycle)
		if punch_time < punch_duration:
			extend = sin(punch_time / punch_duration * PI) * punch_distance
	current_weapon.position = dir * (orbit_radius + extend)
	current_weapon.rotation = dir.angle()

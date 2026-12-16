# Player.gd
extends CharacterBody2D
signal UpgradeNow()


const SPEED = 900.0
@export var level: int = 0
@export var Exp: int = 0
@export var weapon_scene: PackedScene
@export var orbit_radius: float = 80.0   # Resting distance from the player
@export var punch_distance: float = 40.0 # How far each jab lunges out
@export var punch_duration: float = 0.10 # Seconds for one out-and-back jab
@export var punch_rest: float = 0.05     # Seconds between jabs

var ExpNeeded: int = 125
var current_weapon: Node2D = null
var punching: bool = false
var punch_time: float = 0.0

func _ready() -> void:
	ExpNeeded = 125 * (level + 1)

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	move_and_slide()

	if Input.is_action_pressed("Clicked"):
		if current_weapon == null and weapon_scene != null:
			current_weapon = weapon_scene.instantiate()
			add_child(current_weapon)

		# Begin the barrage on the first frame of the click
		if Input.is_action_just_pressed("Clicked"):
			punching = true
			punch_time = 0.0

		if current_weapon != null:
			aim_weapon(delta)
	elif current_weapon != null:
		current_weapon.queue_free()
		current_weapon = null
		punching = false

func aim_weapon(delta: float) -> void:
	var dir := (get_global_mouse_position() - global_position).normalized()

	var extend: float = 0.0
	if punching:
		punch_time += delta
		var cycle: float = punch_duration + punch_rest
		# Loop the timer so jabs keep repeating while the button is held
		if punch_time >= cycle:
			punch_time -= cycle
		# Only lunge during the jab part of each cycle, not the rest
		if punch_time < punch_duration:
			var t := clampf(punch_time / punch_duration, 0.0, 1.0)
			extend = sin(t * PI) * punch_distance

	current_weapon.position = dir * (orbit_radius + extend)
	current_weapon.rotation = dir.angle()

func _DidIKillSomeone(exp_gained: int) -> void:
	Exp += exp_gained

	while Exp >= ExpNeeded:
		Exp -= ExpNeeded
		level += 1
		ExpNeeded = 125 * (level + 1)
		print("Level Up! Now level: ", level)
		UpgradeNow.emit()

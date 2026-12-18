# player_camera.gd
extends Camera2D

const SHAKE_DECAY := 12.0

var shake_strength := 0.0

func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 5.0
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS

# Keeps the strongest shake requested so far; it decays on its own
func add_shake(amount: float) -> void:
	shake_strength = maxf(shake_strength, amount)

func _physics_process(delta: float) -> void:
	if shake_strength > 0.0:
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_strength
		shake_strength = move_toward(shake_strength, 0.0, SHAKE_DECAY * delta)
	else:
		offset = Vector2.ZERO

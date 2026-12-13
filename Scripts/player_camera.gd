#player_camera.gd
extends Camera2D

func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed  = 5.0
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	

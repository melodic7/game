extends CanvasLayer

@onready var status_label: Label = $Control/Label
@onready var level_label: Label = $Level
@onready var xp_bar: ProgressBar = $"Level Bar/XPNeeded/CurrentXp"

func _ready() -> void:
	var world = get_tree().current_scene  # untyped so the signal lookup works
	if world and world.has_signal("status_changed"):
		world.status_changed.connect(_on_status_changed)
	else:
		push_warning("HUD: no world with a status_changed signal found.")

	var player = get_tree().get_first_node_in_group("Player")
	if player:
		player.progress_changed.connect(_on_progress_changed)
		_on_progress_changed(player.level, player.exp_points, player.exp_needed())
	else:
		push_warning("HUD: no node in group 'Player'.")

func _on_status_changed(wave: int, alive: int, total: int) -> void:
	status_label.text = "Wave: %d | Enemies: %d / %d" % [wave, alive, total]

func _on_progress_changed(level: int, exp_points: int, exp_needed: int) -> void:
	print("XP: ", exp_points, "/", exp_needed, " bar class: ", xp_bar.get_class(), " size: ", xp_bar.size)
	level_label.text = "Level : " + str(level)
	xp_bar.max_value = exp_needed
	xp_bar.value = exp_points

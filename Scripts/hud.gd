extends CanvasLayer

@onready var text_label: Label = $Control/Label
var wave_controller: Node

func _ready() -> void:
	var spawner = get_tree().get_first_node_in_group("spawn")
	if spawner:
		wave_controller = spawner.get_parent()

func _process(_delta: float) -> void:
	if wave_controller:
		text_label.text = "Wave: %d | Enemies: %d / %d" % [
			wave_controller.wave_count,
			wave_controller.enemies_alive,
			wave_controller.enemies_to_spawn
		]

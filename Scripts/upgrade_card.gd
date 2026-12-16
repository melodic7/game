extends Node2D

@onready var player := get_tree().get_first_node_in_group("Player")

func _ready() -> void:
	if player:
		# Connect the player's signal to a function on THIS node
		player.UpgradeNow.connect(OnNewWave)

# This function runs when the player emits UpgradeNow
func OnNewWave() -> void:
	print("Player leveled up! Open upgrade menu here.")

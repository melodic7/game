extends Node2D

const POWER_GAIN_PER_LEVEL := 1.15

var player: Player

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player") as Player
	if player:
		player.leveled_up.connect(_on_level_up)
	else:
		push_warning("UpgradeMenu: no node in group 'Player'.")

# Placeholder upgrade: swap this body for a real menu (pause, buttons, pick one).
func _on_level_up(new_level: int) -> void:
	player.weapon_power *= POWER_GAIN_PER_LEVEL
	if player.current_weapon:
		player.current_weapon.power = player.weapon_power
	print("Level %d: weapon power is now %.2f" % [new_level, player.weapon_power])

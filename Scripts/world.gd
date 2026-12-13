#world.gd
extends Node2D

@export var Enemy: PackedScene = preload("res://Scenes/Enemy.tscn")

var wave_count: int = 1
var enemies_to_spawn: int = 0
var enemies_alive: int = 0
var wave_active: bool = false
var MaxCount : int = 0

func _ready() -> void:
	if Enemy == null:
		Enemy = load("res://Scenes/Enemy.tscn")
	if Enemy == null:
		push_error("Enemy scene not found. Check the path or assign it in the Inspector.")
		return
	start_wave()

func start_wave() -> int:
	enemies_to_spawn = randi_range(4, 10) * wave_count
	enemies_alive = enemies_to_spawn
	MaxCount = enemies_to_spawn
	wave_active = true
	$SpawnTimer.start()
	print("Wave ", wave_count, " started! Enemies to spawn: ", enemies_to_spawn)
	return MaxCount

func _on_spawn_timer_timeout() -> void:
	# Stop spawning if we hit the limit for this wave
	if enemies_to_spawn <= 0:
		$SpawnTimer.stop()
		return

	var nodes = get_tree().get_nodes_in_group("spawn")
	if nodes.is_empty():
		push_warning("No nodes found in group 'spawn'")
		return

	var player = get_tree().get_first_node_in_group("Player")
	if player == null:
		push_warning("No node found in group 'Player'")
		return

	# Pick a random spawn point and spawn 1 enemy there
	var node = nodes.pick_random()
	var enemy_instance = Enemy.instantiate()
	enemy_instance.global_position = node.global_position

	# Track deaths: tree_exited fires when the enemy is queue_freed
	enemy_instance.tree_exited.connect(_on_enemy_defeated)
	enemy_instance.YouKilledABadGuy.connect(player._DidIKillSomeone)

	add_child(enemy_instance)
	enemies_to_spawn -= 1

func _on_enemy_defeated() -> void:
	enemies_alive -= 1

	# Wave is over when everything has spawned and everything is dead
	if wave_active and enemies_to_spawn <= 0 and enemies_alive <= 0:
		wave_active = false
		wave_count += 1
		print("Wave cleared! Next wave: ", wave_count)
		await get_tree().create_timer(2.0).timeout
		start_wave()
		
	

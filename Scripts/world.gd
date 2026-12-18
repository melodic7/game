# world.gd
extends Node2D

signal status_changed(wave: int, alive: int, total: int)

const WAVE_MIN_ENEMIES := 4
const WAVE_MAX_ENEMIES := 10

@export var enemy_scene: PackedScene = preload("res://Scenes/Enemy.tscn")
@export var wave_break_time: float = 2.0

var wave_count := 1
var enemies_to_spawn := 0
var enemies_alive := 0
var wave_total := 0
var wave_active := false

var spawn_points: Array[Node2D] = []
var player: Player

@onready var spawn_timer: Timer = $SpawnTimer

func _ready() -> void:
	spawn_points.assign(get_tree().get_nodes_in_group("spawn"))
	player = get_tree().get_first_node_in_group("Player") as Player
	if spawn_points.is_empty():
		push_error("World: no nodes in group 'spawn'.")
		return
	if player == null:
		push_error("World: no node in group 'Player'.")
		return
	start_wave()

func start_wave() -> void:
	wave_total = randi_range(WAVE_MIN_ENEMIES, WAVE_MAX_ENEMIES) * wave_count
	enemies_to_spawn = wave_total
	enemies_alive = wave_total
	wave_active = true
	spawn_timer.start()
	print("Wave %d started: %d enemies" % [wave_count, wave_total])
	_emit_status()

func _on_spawn_timer_timeout() -> void:
	if enemies_to_spawn <= 0:
		spawn_timer.stop()
		return
	_spawn_enemy()

func _spawn_enemy() -> void:
	var enemy: Enemy = enemy_scene.instantiate()
	add_child(enemy)  # add to the tree before positioning
	enemy.global_position = spawn_points.pick_random().global_position
	enemy.died.connect(_on_enemy_died)
	enemy.died.connect(player.add_exp)
	enemies_to_spawn -= 1

func _on_enemy_died(_exp_amount: int) -> void:
	enemies_alive -= 1
	_emit_status()
	if wave_active and enemies_to_spawn <= 0 and enemies_alive <= 0:
		_finish_wave()

func _finish_wave() -> void:
	wave_active = false
	wave_count += 1
	print("Wave cleared. Next wave: ", wave_count)
	await get_tree().create_timer(wave_break_time).timeout
	start_wave()

func _emit_status() -> void:
	status_changed.emit(wave_count, enemies_alive, wave_total)

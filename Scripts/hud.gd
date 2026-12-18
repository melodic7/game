extends CanvasLayer

@onready var status_label: Label = $Control/Label
@onready var level_label: Label = $Level
@onready var xp_bar: ProgressBar = $"Level Bar/XPNeeded/CurrentXp"
@onready var vignette: ColorRect = $ColorRect

# Tweak these to match the look you want at 100% HP vs 0% HP
const FULL_HP_INNER := 0.75
const FULL_HP_OUTER := 1.2
const FULL_HP_ALPHA := 0.2

# Critical health pulse settings
const CRITICAL_THRESHOLD := 0.75 # Starts pulsing at or below 25% HP
const PULSE_SQUEEZE := 0.12     # How far inward the vignette tightens per beat
const BEAT_SPEED := 0.12         # Fast duration for each beat (rushed heartbeat)

var _xp_tween: Tween
var _vignette_tween: Tween
var _pulse_tween: Tween

func _ready() -> void:
	var world = get_tree().current_scene
	if world and world.has_signal("status_changed"):
		world.status_changed.connect(_on_status_changed)
	else:
		push_warning("HUD: no world with a status_changed signal found.")

	var player := get_tree().get_first_node_in_group("Player") as Player
	if player:
		player.progress_changed.connect(_on_progress_changed)
		_on_progress_changed(player.level, player.exp_points, player.exp_needed())
		
		# Updates the vignette only when the player takes damage
		player.damaged.connect(_on_player_damaged)
	else:
		push_warning("HUD: no node in group 'Player'.")

func _on_status_changed(wave: int, alive: int, total: int) -> void:
	status_label.text = "Wave: %d | Enemies: %d / %d" % [wave, alive, total]

func _on_progress_changed(level: int, exp_points: int, exp_needed: int) -> void:
	level_label.text = "Level: %d" % level
	xp_bar.max_value = exp_needed
	if _xp_tween:
		_xp_tween.kill()
	_xp_tween = create_tween()
	_xp_tween.tween_property(xp_bar, "value", exp_points, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _on_player_damaged(current_hp: float, max_hp: float) -> void:
	var mat := vignette.material as ShaderMaterial
	if not mat or max_hp <= 0.0:
		return
	
	# Stop any active pulse while we update to the new damage level
	if _pulse_tween:
		_pulse_tween.kill()
	
	var hp_ratio := clampf(current_hp / max_hp, 0.0, 1.0)
	
	var target_inner := lerpf(0.0, FULL_HP_INNER, hp_ratio)
	var target_outer := lerpf(0.0, FULL_HP_OUTER, hp_ratio)
	var target_alpha := lerpf(1.0, FULL_HP_ALPHA, hp_ratio)
	
	if _vignette_tween:
		_vignette_tween.kill()
	
	_vignette_tween = create_tween().set_parallel(true)
	_vignette_tween.tween_method(func(val): mat.set_shader_parameter("inner_radius", val), mat.get_shader_parameter("inner_radius"), target_inner, 0.2)
	_vignette_tween.tween_method(func(val): mat.set_shader_parameter("outer_radius", val), mat.get_shader_parameter("outer_radius"), target_outer, 0.2)
	_vignette_tween.tween_method(func(val): mat.set_shader_parameter("alpha", val), mat.get_shader_parameter("alpha"), target_alpha, 0.2)

	# Start the frantic heartbeat if critically low, unless dead (0 HP)
	if hp_ratio > 0.0 and hp_ratio <= CRITICAL_THRESHOLD:
		_vignette_tween.finished.connect(func(): _start_heartbeat_pulse(mat, target_inner, target_outer, target_alpha))

func _start_heartbeat_pulse(mat: ShaderMaterial, base_inner: float, base_outer: float, base_alpha: float) -> void:
	if _pulse_tween:
		_pulse_tween.kill()
	
	# Clamp so the pulse never goes below 0
	var tight_inner := maxf(base_inner - PULSE_SQUEEZE, 0.0)
	var tight_outer := maxf(base_outer - PULSE_SQUEEZE, 0.0)
	var tight_alpha := minf(base_alpha + 0.12, 1.0)
	
	# Loop infinitely until the player takes damage again or dies
	_pulse_tween = create_tween().set_loops()
	
	# 1. "Lub" (first sharp squeeze inward)
	_pulse_tween.set_parallel(true)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("inner_radius", v), base_inner, tight_inner, BEAT_SPEED).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("outer_radius", v), base_outer, tight_outer, BEAT_SPEED).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("alpha", v), base_alpha, tight_alpha, BEAT_SPEED)
	
	# Release slightly
	_pulse_tween.chain().set_parallel(true)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("inner_radius", v), tight_inner, base_inner, BEAT_SPEED * 0.8)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("outer_radius", v), tight_outer, base_outer, BEAT_SPEED * 0.8)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("alpha", v), tight_alpha, base_alpha, BEAT_SPEED * 0.8)
	
	# 2. "Dub" (second quick beat right after)
	_pulse_tween.chain().set_parallel(true)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("inner_radius", v), base_inner, tight_inner * 0.9, BEAT_SPEED * 0.9).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("outer_radius", v), base_outer, tight_outer * 0.9, BEAT_SPEED * 0.9).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("alpha", v), base_alpha, tight_alpha, BEAT_SPEED * 0.9)
	
	# Relax back to base with a short pause before the next heartbeat cycle
	_pulse_tween.chain().set_parallel(true)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("inner_radius", v), tight_inner * 0.9, base_inner, BEAT_SPEED * 2.2).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("outer_radius", v), tight_outer * 0.9, base_outer, BEAT_SPEED * 2.2).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.tween_method(func(v): mat.set_shader_parameter("alpha", v), tight_alpha, base_alpha, BEAT_SPEED * 2.2)

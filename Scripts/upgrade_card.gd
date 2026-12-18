# upgrade_card.gd
# Level-up menu: pauses the game, offers 3 random upgrades, applies the one picked.
# Still extends Node2D so the existing scene node type keeps matching; the UI is built in code.
extends Node2D

const UPGRADES := [
	{"id": "power", "text": "Weapon Power +15%"},
	{"id": "speed", "text": "Move Speed +10%"},
	{"id": "knockback", "text": "Knockback +25%"},
]
const POWER_GAIN := 0.15
const SPEED_GAIN := 0.10
const KNOCKBACK_GAIN := 0.25

var player: Player
var menu: CanvasLayer
var buttons: Array[Button] = []
var offered: Array = []
var pending_picks := 0  # level-ups not yet spent (one kill can grant several)

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player") as Player
	if player == null:
		push_warning("UpgradeMenu: no node in group 'Player'.")
		return
	player.leveled_up.connect(_on_level_up)
	_build_menu()

func _build_menu() -> void:
	menu = CanvasLayer.new()
	menu.layer = 10
	menu.process_mode = Node.PROCESS_MODE_ALWAYS  # keeps working while the game is paused
	menu.visible = false
	add_child(menu)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	var title := Label.new()
	title.text = "LEVEL UP!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	for i in UPGRADES.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(280.0, 56.0)
		b.pressed.connect(_pick.bind(i))
		box.add_child(b)
		buttons.append(b)

func _on_level_up(_new_level: int) -> void:
	pending_picks += 1
	_open_menu.call_deferred()  # deferred: this can fire in the middle of a physics callback

func _open_menu() -> void:
	if pending_picks <= 0 or menu.visible:
		return
	offered = UPGRADES.duplicate()
	offered.shuffle()
	offered = offered.slice(0, buttons.size())
	for i in buttons.size():
		buttons[i].text = offered[i]["text"]
	menu.visible = true
	get_tree().paused = true

func _pick(index: int) -> void:
	_apply(offered[index]["id"])
	pending_picks -= 1
	menu.visible = false
	if pending_picks > 0:
		_open_menu()  # another level-up is waiting, so offer a new choice
	else:
		get_tree().paused = false

func _apply(id: String) -> void:
	match id:
		"power":
			player.weapon_power *= 1.0 + POWER_GAIN
			if player.current_weapon:
				player.current_weapon.power = player.weapon_power
		"speed":
			player.move_speed *= 1.0 + SPEED_GAIN
		"knockback":
			player.knockback_scale *= 1.0 + KNOCKBACK_GAIN
			if player.current_weapon:
				player.current_weapon.knockback_scale = player.knockback_scale

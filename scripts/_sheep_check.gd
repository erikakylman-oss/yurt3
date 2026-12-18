extends Node3D

var meadow: Node3D
var _done: bool = false

func _ready() -> void:
	var ps: PackedScene = load("res://scenes/meadow.tscn") as PackedScene
	meadow = ps.instantiate() as Node3D
	add_child(meadow)

func _process(_delta: float) -> void:
	if _done or meadow == null:
		return
	var riv: Node3D = meadow.get_node_or_null("MountainRiver") as Node3D
	if riv == null:
		return
	_done = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var pivot: Node3D = meadow.get_node("CameraPivot") as Node3D
	meadow.set("_user_controlling", true)
	var rcx: float = meadow.call("_river_center_x", -22.0)
	pivot.global_position = Vector3(rcx - 3.6, 1.35, -18.5)
	pivot.look_at(Vector3( meadow.call("_river_center_x", -45.0), 1.8, -45.0), Vector3.UP)
	var cam: Camera3D = meadow.get_node("CameraPivot/Camera3D") as Camera3D
	cam.rotation_degrees = Vector3.ZERO
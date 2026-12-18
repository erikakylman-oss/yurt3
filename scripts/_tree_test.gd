extends Node3D

var meadow: Node3D
var _tree: Dictionary = {}
var _dir: Vector3 = Vector3.FORWARD
var _t: float = 0.0
var _done: int = 0
var _planned: int = 5

func _ready() -> void:
	meadow = load("res://scenes/meadow.tscn").instantiate()
	add_child(meadow)
	await get_tree().process_frame
	await get_tree().process_frame
	var trees: Array = meadow._trees
	for tdata: Dictionary in trees:
		var n: Node3D = tdata["node"]
		if n.name == "EditorOakLeft":
			_tree = tdata
			break
	if _tree.is_empty():
		_tree = trees[0]
	var node: Node3D = _tree["node"]
	var tp: Vector3 = node.global_position
	var pp: Vector3 = tp + Vector3(2.8, 0.0, 2.2)
	pp.y = 1.65
	var pivot: CharacterBody3D = meadow.get_node("CameraPivot")
	pivot.global_position = pp
	var to_tree: Vector3 = tp - pp
	to_tree.y = 0.0
	_dir = to_tree.normalized()
	# Deal all 5 hits so the bare log falls onto its side
	for i: int in range(5):
		meadow._damage_tree(_tree, _dir)
	_done = 5
	# Look toward the fallen log on the ground
	var log_mid: Vector3 = tp + _dir * 1.6 + Vector3(0.0, 0.35, 0.0)
	var to_log: Vector3 = log_mid - pp
	var yaw: float = atan2(-to_log.x, -to_log.z)
	meadow._yaw = rad_to_deg(yaw)
	meadow._user_controlling = true
	pivot.rotation_degrees.y = rad_to_deg(yaw)
	meadow._pitch = -18.0
	(meadow.get_node("CameraPivot/Camera3D") as Camera3D).rotation_degrees.x = -18.0

func _process(delta: float) -> void:
	if _tree.is_empty():
		return
	_t += delta
	if _done < _planned and _t >= 0.20 + float(_done) * 0.35:
		_done += 1
		meadow._swinging = true
		meadow._swing_t = 0.0
		meadow._damage_tree(_tree, _dir)
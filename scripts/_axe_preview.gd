@tool
extends Node3D

var _added: bool = false

func _ready() -> void:
	set_process(true)

func _process(_delta: float) -> void:
	if _added:
		return
	_added = true
	set_process(false)
	for c: Node in get_children():
		if c.name.begins_with("AxeRuntime"):
			c.queue_free()
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file("res://assets/models/axe.gltf", state) == OK:
		var s: Node3D = doc.generate_scene(state) as Node3D
		s.name = "AxeRuntime"
		s.scale = Vector3(1, 1, 1)
		s.position = Vector3(0, 0, 0)
		s.rotation_degrees = Vector3(0, -90, 0)
		add_child(s)
		print("AXE_RUNTIME_LOADED")
		var cam := get_node_or_null("Camera3D") as Camera3D
		if cam != null:
			cam.position = Vector3(0.95, 0.34, 1.25)
			cam.look_at(Vector3(0, 0.02, -0.02), Vector3.UP)
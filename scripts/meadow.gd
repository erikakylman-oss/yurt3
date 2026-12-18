class_name MeadowScene
extends Node3D

const OAK_SCENE: PackedScene = preload("res://assets/models/oak_tree.gltf")
const PINE_SCENE: PackedScene = preload("res://assets/models/pine_tree.gltf")
const BIRCH_SCENE: PackedScene = preload("res://assets/models/birch_tree.gltf")
const BUSH_SCENE: PackedScene = preload("res://assets/models/bush.gltf")
const GRASS_TEX: Texture2D = preload("res://assets/generated/bright_grass_tile.png")
const YURT_WALL_PATTERN_TEX: Texture2D = preload("res://assets/generated/yurt_exterior_wall_tile.png")
const YURT_BASKUR_FRIEZE_TEX: Texture2D = preload("res://assets/generated/yurt_baskur_frieze_tile.png")
const KAZAKH_CARPET_TEX: Texture2D = preload("res://assets/generated/kazakh_carpet_tile.png")
const SIGNBOARD_CANVAS_SCRIPT: GDScript = preload("res://scripts/signboard_canvas.gd")
const SHEEP_SCENE: PackedScene = preload("res://assets/models/sheep.gltf")
const BANDSAW_MILL_PATH: String = "res://assets/models/bandsaw_mill.gltf"
const GLOW_RECT_PATH: String = "res://assets/models/glow_rect.gltf"
const WOOD_CHEST_PATH: String = "res://assets/models/wood_chest.gltf"
const TUNDUK_TABLE_PATH: String = "res://assets/models/tunduk_table.gltf"
const CHEST_FRONT_CANVAS_SCRIPT: GDScript = preload("res://scripts/chest_front_canvas.gd")
const PEEL_MINIGAME_UI_SCRIPT: GDScript = preload("res://scripts/peel_minigame_ui.gd")
const MAIN_MENU_UI_SCRIPT: GDScript = preload("res://scripts/main_menu_ui.gd")
const SHEEP_SCRIPT: GDScript = preload("res://scripts/sheep.gd")

const PLAYER_RADIUS: float = 0.36
const YURT_WALL_RADIUS: float = 3.56
const YURT_WALL_THICKNESS: float = 0.14
const YURT_DOOR_HALF_WIDTH: float = 0.72
const HAND_BASE_ROT := Vector3(12.0, 72.0, 8.0)
const HAND_BASE_POS := Vector3(0.50, -0.50, -0.92)
const TREE_MAX_HP := 10
const SWING_DURATION := 0.88
const MILL_STRIP_DURATION := 5.0
const SWING_KEYS: Array = [
	{"t": 0.00, "pos": Vector3(0.50, -0.50, -0.92), "rot": Vector3(12.0, 72.0, 8.0)},
	{"t": 0.20, "pos": Vector3(0.72, -0.32, -0.98), "rot": Vector3(6.0, 64.0, -60.0)},
	{"t": 0.38, "pos": Vector3(0.32, -0.60, -1.04), "rot": Vector3(-2.0, 76.0, 26.0)},
	{"t": 0.56, "pos": Vector3(0.10, -0.64, -0.96), "rot": Vector3(-8.0, 84.0, 76.0)},
	{"t": 1.00, "pos": Vector3(0.50, -0.50, -0.92), "rot": Vector3(12.0, 72.0, 8.0)},
]

static var _skip_menu_on_load: bool = false
static var _pending_difficulty: String = "normal"
static var _pending_map_id: int = 0
static var _reopen_maps_modal: bool = false

@export var map_id: int = 0
@export var map_title: String = "Джайлоо Ала-Тоо"

@onready var mountains_container: Node3D = $SurroundingMountains
@onready var yurt_node: Node3D = $Yurt
@onready var trees_container: Node3D = $Trees
@onready var clouds_container: Node3D = $Clouds
@onready var sheep_container: Node3D = $Sheep
@onready var mill_container: Node3D = $BandsawMill
@onready var grass_multimesh: MultiMeshInstance3D = $GrassBlades
@onready var camera_pivot: CharacterBody3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
@onready var hotbar_ui: HotbarUI = $HUD/Hotbar

var _time: float = 0.0
var _trees: Array[Dictionary] = []
var _wood_chips: Array[Dictionary] = []
var _falling_branches: Array[Dictionary] = []
var _oak_template: Node3D
var _pine_template: Node3D
var _birch_template: Node3D
var _river_water_mat: StandardMaterial3D
var _waterfall_mat: StandardMaterial3D
var _hovered_log_tree: Dictionary = {}
var _last_pickup_time: float = -10.0
var _cloud_nodes: Array[Node3D] = []
var _yaw: float = 0.0
var _pitch: float = -4.0
var _user_controlling: bool = true
var _vertical_velocity: float = 0.0
var _jump_offset_y: float = 0.0
var _is_grounded: bool = true
var _space_was_pressed: bool = false
var _horiz_vel: Vector2 = Vector2.ZERO
var _is_sprinting: bool = false
const WALK_SPEED: float = 5.6
const SPRINT_SPEED: float = 9.4
const JUMP_VELOCITY: float = 6.2
const PLAYER_GRAVITY: float = 16.5
var _hand_holder: Node3D
var _current_hand_model: Node3D
var _swing_t: float = 1.0
var _swinging: bool = false
var _swoosh: MeshInstance3D
var _swoosh_mat: StandardMaterial3D
var _camera_shake_timer: float = 0.0
var _carried_logs_holder: Node3D
var _carried_logs_stack: Node3D
var _carried_log_count: int = 0
var _carried_peeled_count: int = 0
var _carried_plank_count: int = 0
var _carried_raw_branch_count: int = 0
var _carried_clean_pole_count: int = 0
var _carried_red_pole_count: int = 0
var _carried_giant_raw_count: int = 0
var _carried_giant_peeled_count: int = 0
var _carried_tunduk_count: int = 0
var _carried_painted_tunduk_count: int = 0
var _carried_wool_count: int = 0
var _carried_felt_count: int = 0
var _carried_patterned_felt_count: int = 0
var _carried_multicolor_felt_count: int = 0
var _carried_raw_reed_count: int = 0
var _carried_clean_reed_count: int = 0
var _reed_patches: Array[Dictionary] = []
const REED_WALL_TOTAL_STEPS: int = 8
var _reed_wall_filled_count: int = 0
var _reed_wall_installed: bool = false
const WALL_FELT_TOTAL: int = 3
const CEILING_FELT_TOTAL: int = 3
var _yurt_wall_felt_count: int = 0
var _yurt_ceiling_felt_count: int = 0
var _yurt_floor_carpet_installed: bool = false
var _pattern_canvas_node: Node3D
var _pattern_canvas_sheet_mi: MeshInstance3D
var _pattern_canvas_ornaments: Node3D
var _pattern_canvas_multicolor_ornaments: Node3D
var _pattern_canvas_label: Label3D
var _pattern_canvas_has_felt: bool = false
var _pattern_canvas_decorated: bool = false
var _pattern_canvas_is_multicolor: bool = false
var _white_wall_pattern_tex: ImageTexture
var _white_baskur_frieze_tex: ImageTexture
var _snow_white_felt_tex: ImageTexture

func _make_snow_white_felt_tex() -> ImageTexture:
	if _snow_white_felt_tex != null:
		return _snow_white_felt_tex
	var w: int = 256
	var h: int = 256
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fn := FastNoiseLite.new()
	fn.seed = 9182
	fn.frequency = 0.18
	for y: int in range(h):
		for x: int in range(w):
			var fiber: float = fn.get_noise_2d(float(x) * 1.6, float(y) * 1.6) * 0.028
			var v: float = clampf(0.965 + fiber, 0.92, 1.0)
			img.set_pixel(x, y, Color(v, v, clampf(v + 0.008, 0.93, 1.0), 1.0))
	_snow_white_felt_tex = ImageTexture.create_from_image(img)
	return _snow_white_felt_tex

func _make_pure_white_and_black_tex(src: Texture2D) -> ImageTexture:
	if src == null:
		return null
	var img: Image = src.get_image()
	if img == null:
		return null
	img = img.duplicate() as Image
	if img.is_compressed():
		img.decompress()
	var w: int = img.get_width()
	var h: int = img.get_height()
	var fn := FastNoiseLite.new()
	fn.seed = 8421
	fn.frequency = 0.22
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			var lum: float = c.r * 0.299 + c.g * 0.587 + c.b * 0.114
			var fiber: float = fn.get_noise_2d(float(x) * 1.8, float(y) * 1.8)
			# Snow-white fibrous wool felt (matching photo 1)
			var w_val: float = clampf(0.968 + fiber * 0.025, 0.92, 1.0)
			var white_felt := Color(w_val, w_val, clampf(w_val + 0.008, 0.93, 1.0), 1.0)
			# Deep charcoal-black fibrous wool felt (matching photo 2)
			var b_val: float = clampf(0.055 + fiber * 0.022, 0.025, 0.095)
			var black_felt := Color(b_val * 0.92, b_val, b_val * 0.96, 1.0)
			var t: float = smoothstep(0.44, 0.56, lum)
			var out_c: Color = black_felt.lerp(white_felt, t)
			img.set_pixel(x, y, out_c)
	return ImageTexture.create_from_image(img)

func _get_white_wall_pattern_tex() -> Texture2D:
	if _white_wall_pattern_tex == null:
		_white_wall_pattern_tex = _make_pure_white_and_black_tex(YURT_WALL_PATTERN_TEX)
	return _white_wall_pattern_tex if _white_wall_pattern_tex != null else YURT_WALL_PATTERN_TEX

func _get_white_baskur_frieze_tex() -> Texture2D:
	if _white_baskur_frieze_tex == null:
		_white_baskur_frieze_tex = _make_pure_white_and_black_tex(YURT_BASKUR_FRIEZE_TEX)
	return _white_baskur_frieze_tex if _white_baskur_frieze_tex != null else YURT_BASKUR_FRIEZE_TEX
var _trimming_is_reed: bool = false
var _trim_hand_node: Node3D
var _dropped_wool: Array[Dictionary] = []
var _hovered_wool: Dictionary = {}
var _player_coins: int = 0
var _grip_level: int = 1
var _tool_speed_level: int = 1
var _craft_speed_level: int = 1
var _upgrade_table_node: Node3D
var _grindstone_wheel_mi: Node3D
var _dropped_coins: Array[Dictionary] = []
var _main_menu_ui: Control
var _current_difficulty: String = "normal"
var _day_clock: float = 10.5
var _weather_mode: int = 0
var _weather_timer: float = 85.0
var _rain_root: Node3D
var _sun_light: DirectionalLight3D
var _world_env: WorldEnvironment
var _tunduk_paint_color: Color = Color(0.88, 0.15, 0.12)
var _mill_log_is_giant: bool = false
var _hovered_branch: Dictionary = {}
var _mill_has_raw_log: bool = false
var _mill_strip_timer: float = 0.0
var _mill_work_log: Node3D
var _mill_bark_shell: MeshInstance3D
var _mill_peeled_stack: Node3D
var _mill_peeled_count: int = 0
var _mill_timer_sprite: Sprite3D
var _mill_chip_accum: float = 0.0
var _saw_stump_node: Node3D
var _chest_node: Node3D
var _chest_items_root: Node3D
var _chest_stored_count: int = 0
var _chest_label: Label3D
var _yurt_floor_root: Node3D
var _yurt_floor_plank_slots: Array[Dictionary] = []
var _yurt_floor_filled_count: int = 0
var _yurt_floor_completed: bool = false
var _yurt_floor_label: Label3D
var _kerege_blueprint_root: Node3D
var _kerege_pole_slots: Array[Dictionary] = []
var _kerege_filled_count: int = 0
var _kerege_completed: bool = false
var _uuk_blueprint_root: Node3D
var _uuk_pole_slots: Array[Dictionary] = []
var _uuk_filled_count: int = 0
var _uuk_completed: bool = false
var _giant_tree_node: Node3D
var _giant_tree_arrows_root: Node3D

# Interactive Lathe / Chisel Wood-Peeling & Stump Sawing Minigame state
const PEEL_SLICE_COUNT: int = 44
const PEEL_R_BARK: float = 0.285
const PEEL_R_WOOD: float = 0.215
const PEEL_R_MIN: float = 0.215
var _peeling_active: bool = false
var _sawing_active: bool = false
var _peel_ui: Control
var _peel_stage_root: Node3D
var _peel_log_spinner: Node3D
var _peel_log_mesh_inst: MeshInstance3D
var _peel_chisel_node: Node3D
var _peel_chisel_blade_mi: MeshInstance3D
var _peel_chisel_type: int = 0
var _peel_radii: Array[float] = []
var _peel_bark_mat: StandardMaterial3D
var _peel_wood_mat: StandardMaterial3D
var _peel_shaving_accum: float = 0.0
var _saw_stage_root: Node3D
var _saw_log_holder: Node3D
var _saw_round_log_mi: MeshInstance3D
var _saw_rect_beam_l: MeshInstance3D
var _saw_rect_beam_r: MeshInstance3D
var _saw_line_0_node: Node3D
var _saw_active_tool: Node3D
var _saw_current_line: int = 0
var _saw_line_progress: float = 0.0
var _saw_cur_rot_deg: float = 0.0
var _saw_rot_target_deg: float = 0.0
var _saw_prev_mouse_pos: Vector2 = Vector2.ZERO
var _branch_trim_active: bool = false
var _branch_trim_stage_root: Node3D
var _trim_twigs: Array[Node3D] = []
var _trim_cut_line_node: Node3D
var _trim_active_tool: Node3D
var _trim_current_twig: int = 0
var _trim_twig_progress: float = 0.0
var _tunduk_table_node: Node3D
var _tunduk_bending_active: bool = false
var _tunduk_stage_root: Node3D
var _tunduk_bend_mesh_inst: MeshInstance3D
var _tunduk_bend_progress: float = 0.0
var _tunduk_installed: bool = false

# Felt-Making Station (Большое полотно + 2 длинные палки сабау для взбивания шерсти 3 овец в течение 10 секунд)
const WOOL_BEAT_DURATION: float = 10.0
var _felt_canvas_node: Node3D
var _felt_canvas_wool_mound: Node3D
var _felt_canvas_sheet_mi: MeshInstance3D
var _felt_canvas_resting_sticks: Node3D
var _felt_canvas_label: Label3D
var _felt_canvas_wool_count: int = 0
var _wool_beating_active: bool = false
var _wool_beat_timer: float = 0.0
var _felt_ready_to_pickup: bool = false
var _beating_sticks_holder: Node3D
var _beating_stick_left: Node3D
var _beating_stick_right: Node3D
var _wool_puff_accum: float = 0.0

var _circle_obstacles: Array[Dictionary] = []
var _box_obstacles: Array[Dictionary] = []

func _exit_tree() -> void:
	if _oak_template != null and is_instance_valid(_oak_template):
		_oak_template.free()
		_oak_template = null
	if _pine_template != null and is_instance_valid(_pine_template):
		_pine_template.free()
		_pine_template = null
	if _birch_template != null and is_instance_valid(_birch_template):
		_birch_template.free()
		_birch_template = null

func _ready() -> void:
	if _pending_map_id >= 1 and _pending_map_id <= 10:
		map_id = _pending_map_id
		_pending_map_id = 0
	elif scene_file_path.ends_with("yssyk-kul.tscn"):
		map_id = 2
		map_title = "2. Берег Иссык-Куля"
	elif map_id <= 0:
		map_id = 1
		map_title = "1. Озеро Сон-Куль"
	_setup_aaa_ground_and_lighting()
	_setup_yurt_and_editor_collisions()
	_setup_signboard()
	_setup_bandsaw_mill()
	_setup_upgrade_table()
	_setup_chest()
	_setup_yurt_plank_floor_blueprint()
	_setup_mountain_river()
	_setup_surrounding_mountains()
	_setup_grass_blades()
	_spawn_meadow_trees()
	_spawn_sheep()
	_spawn_clouds()
	_setup_hand_item_holder()
	_spawn_initial_ground_branches()
	_setup_main_menu_ui()
	_user_controlling = true

func _setup_main_menu_ui() -> void:
	var menu_layer := CanvasLayer.new()
	menu_layer.name = "MainMenuCanvasLayer"
	menu_layer.layer = 100
	add_child(menu_layer)
	
	_main_menu_ui = Control.new()
	_main_menu_ui.name = "MainMenuUI"
	_main_menu_ui.set_script(MAIN_MENU_UI_SCRIPT)
	menu_layer.add_child(_main_menu_ui)
	_main_menu_ui.connect("start_game_requested", _on_start_game_with_difficulty)
	_main_menu_ui.connect("resume_game_requested", _on_resume_from_pause_menu)
	_main_menu_ui.connect("map_selected", _on_map_selected)
	_main_menu_ui.connect("inspect_yurt_outside_requested", _on_inspect_yurt_outside)
	_main_menu_ui.connect("inspect_yurt_inside_requested", _on_inspect_yurt_inside)
	if map_id >= 1 and map_id <= 10:
		_main_menu_ui.set("selected_map_index", map_id)
	if _reopen_maps_modal:
		_reopen_maps_modal = false
		_main_menu_ui.set("active_modal", "maps")
	if hotbar_ui != null:
		hotbar_ui.visible = false
		if hotbar_ui.take_button != null:
			hotbar_ui.take_button.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _skip_menu_on_load:
		_skip_menu_on_load = false
		call_deferred("_on_start_game_with_difficulty", _pending_difficulty)

func _on_map_selected(selected_idx: int) -> void:
	map_id = clampi(selected_idx, 1, 10)
	if map_id == 2 and not scene_file_path.ends_with("yssyk-kul.tscn") and ResourceLoader.exists("res://scenes/yssyk-kul.tscn"):
		_pending_map_id = 2
		if _main_menu_ui != null and bool(_main_menu_ui.get("is_pause_menu")):
			_skip_menu_on_load = true
			_pending_difficulty = _current_difficulty
		elif _main_menu_ui != null and str(_main_menu_ui.get("active_modal")) == "maps":
			_reopen_maps_modal = true
		get_tree().change_scene_to_file("res://scenes/yssyk-kul.tscn")
		return
	elif map_id != 2 and scene_file_path.ends_with("yssyk-kul.tscn") and ResourceLoader.exists("res://scenes/meadow.tscn"):
		_pending_map_id = map_id
		if _main_menu_ui != null and bool(_main_menu_ui.get("is_pause_menu")):
			_skip_menu_on_load = true
			_pending_difficulty = _current_difficulty
		elif _main_menu_ui != null and str(_main_menu_ui.get("active_modal")) == "maps":
			_reopen_maps_modal = true
		get_tree().change_scene_to_file("res://scenes/meadow.tscn")
		return
	_setup_aaa_ground_and_lighting()
	_setup_mountain_river()
	if mountains_container != null:
		_setup_surrounding_mountains()
	_setup_grass_blades()
	_spawn_meadow_trees()
	_spawn_sheep()
	_update_day_night_and_weather(0.0)

func _is_any_ui_menu_open() -> bool:
	if _main_menu_ui != null and _main_menu_ui.visible:
		return true
	if hotbar_ui != null and (hotbar_ui.chest_ui_open or hotbar_ui.inventory_open or hotbar_ui.upgrade_ui_open):
		return true
	if _peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active:
		return true
	return false

func _open_pause_menu() -> void:
	if _main_menu_ui == null:
		return
	_main_menu_ui.set("is_pause_menu", true)
	_main_menu_ui.set("active_modal", "")
	_main_menu_ui.visible = true
	_main_menu_ui.queue_redraw()
	if hotbar_ui != null:
		hotbar_ui.visible = false
		if hotbar_ui.take_button != null:
			hotbar_ui.take_button.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_resume_from_pause_menu() -> void:
	if _main_menu_ui != null:
		_main_menu_ui.visible = false
		_main_menu_ui.call("_hide_all_real_buttons")
	if hotbar_ui != null:
		hotbar_ui.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
var _speedrun_timer: float = 0.0
var _speedrun_active: bool = false
var _speedrun_finished: bool = false
const LEADERBOARD_PATH := "user://leaderboard.save"

func _load_leaderboard() -> Dictionary:
	var default_data := {"easy": [], "medium": [], "hard": []}
	if not FileAccess.file_exists(LEADERBOARD_PATH):
		return default_data
	var file := FileAccess.open(LEADERBOARD_PATH, FileAccess.READ)
	if file == null:
		return default_data
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		for k in ["easy", "medium", "hard"]:
			if not parsed.has(k) or typeof(parsed[k]) != TYPE_ARRAY:
				parsed[k] = []
		return parsed
	return default_data

func _save_leaderboard_record(difficulty: String, time_sec: float) -> void:
	var diff_key: String = difficulty if difficulty in ["easy", "medium", "hard"] else "medium"
	var data: Dictionary = _load_leaderboard()
	var list: Array = data[diff_key]
	var dt := Time.get_datetime_dict_from_system()
	var date_str := "%02d.%02d.%04d" % [dt["day"], dt["month"], dt["year"]]
	list.append({"time": snappedf(time_sec, 0.01), "date": date_str})
	list.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))
	if list.size() > 10:
		list.resize(10)
	data[diff_key] = list
	var file := FileAccess.open(LEADERBOARD_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data, "\t"))
func _on_start_game_with_difficulty(difficulty: String) -> void:
	_current_difficulty = difficulty
	_speedrun_timer = 0.0
	_speedrun_active = true
	_speedrun_finished = false

	if _main_menu_ui != null:
		var sel_m: int = int(_main_menu_ui.get("selected_map_index"))
		if sel_m == 2 and not scene_file_path.ends_with("yssyk-kul.tscn") and ResourceLoader.exists("res://scenes/yssyk-kul.tscn"):
			_skip_menu_on_load = true
			_pending_difficulty = difficulty
			get_tree().change_scene_to_file("res://scenes/yssyk-kul.tscn")
			return
		elif sel_m >= 1 and sel_m <= 10 and sel_m != map_id:
			_on_map_selected(sel_m)
	var target_tree_hp: int = 4 if difficulty == "easy" else (16 if difficulty == "hard" else 10)
	for tree: Dictionary in _trees:
		if not bool(tree.get("falling", false)):
			tree["hp"] = target_tree_hp
			tree["max_hp"] = target_tree_hp
	if _main_menu_ui != null:
		_main_menu_ui.set("is_pause_menu", true)
		_main_menu_ui.visible = false
		_main_menu_ui.call("_hide_all_real_buttons")
	if hotbar_ui != null:
		hotbar_ui.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_inspect_yurt_outside() -> void:
	if _main_menu_ui != null:
		_main_menu_ui.set("is_pause_menu", true)
		_main_menu_ui.visible = false
		_main_menu_ui.call("_hide_all_real_buttons")
	if hotbar_ui != null:
		hotbar_ui.visible = true
	camera_pivot.global_position = Vector3(-7.5, 1.65, 10.5)
	_yaw = 0.0
	_pitch = -4.0
	camera_pivot.rotation_degrees.y = _yaw
	camera.rotation_degrees.x = _pitch
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_inspect_yurt_inside() -> void:
	if _main_menu_ui != null:
		_main_menu_ui.set("is_pause_menu", true)
		_main_menu_ui.visible = false
		_main_menu_ui.call("_hide_all_real_buttons")
	if hotbar_ui != null:
		hotbar_ui.visible = true
	camera_pivot.global_position = Vector3(0.0, 0.95, 1.4)
	_yaw = 0.0
	_pitch = 0.0
	camera_pivot.rotation_degrees.y = _yaw
	camera.rotation_degrees.x = _pitch
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _toggle_main_menu_ui() -> void:
	if _main_menu_ui == null:
		return
	if _main_menu_ui.visible:
		_on_resume_from_pause_menu()
	else:
		_open_pause_menu()

func _unhandled_input(event: InputEvent) -> void:
	if _main_menu_ui != null and _main_menu_ui.visible:
		if event is InputEventKey:
			var mk: InputEventKey = event as InputEventKey
			if mk.pressed and not mk.echo and mk.keycode == KEY_ESCAPE:
				if str(_main_menu_ui.get("active_modal")) != "":
					_main_menu_ui.set("active_modal", "")
					_main_menu_ui.queue_redraw()
					get_viewport().set_input_as_handled()
				elif bool(_main_menu_ui.get("is_pause_menu")):
					_on_resume_from_pause_menu()
					get_viewport().set_input_as_handled()
		return
	if event is InputEventKey:
		var esc_check: InputEventKey = event as InputEventKey
		if esc_check.pressed and not esc_check.echo and esc_check.keycode == KEY_ESCAPE:
			if _peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active:
				_on_peel_ui_next_pressed()
				get_viewport().set_input_as_handled()
				return
			if hotbar_ui != null and (hotbar_ui.chest_ui_open or hotbar_ui.inventory_open or hotbar_ui.upgrade_ui_open):
				hotbar_ui.inventory_open = false
				_set_chest_inventory_open(false)
				_set_upgrade_ui_open(false)
				get_viewport().set_input_as_handled()
				return
			# Open Pause Menu & unlock cursor when pressing ESC during gameplay!
			_open_pause_menu()
			get_viewport().set_input_as_handled()
			return
	
	if _peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active:
		if event is InputEventKey:
			var pk: InputEventKey = event as InputEventKey
			if pk.pressed and not pk.echo and pk.keycode == KEY_ENTER:
				_on_peel_ui_next_pressed()
				get_viewport().set_input_as_handled()
		return
	
	if hotbar_ui != null and (hotbar_ui.chest_ui_open or hotbar_ui.inventory_open or hotbar_ui.upgrade_ui_open):
		if event is InputEventKey:
			var ck: InputEventKey = event as InputEventKey
			var c_code: Key = ck.physical_keycode if ck.physical_keycode != KEY_NONE else ck.keycode
			if ck.pressed and not ck.echo and (c_code == KEY_F or c_code == KEY_E or c_code == KEY_TAB or c_code == KEY_I):
				hotbar_ui.inventory_open = false
				_set_chest_inventory_open(false)
				_set_upgrade_ui_open(false)
				get_viewport().set_input_as_handled()
		return
	
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not _is_any_ui_menu_open():
			_user_controlling = true
			var motion: InputEventMouseMotion = event as InputEventMouseMotion
			_yaw -= motion.relative.x * 0.18
			_pitch = clampf(_pitch - motion.relative.y * 0.18, -80.0, 80.0)
			camera_pivot.rotation_degrees.y = _yaw
			camera.rotation_degrees.x = _pitch
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and not _is_any_ui_menu_open():
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and mb.button_index == MOUSE_BUTTON_LEFT:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			elif mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
				_use_equipped_item()
	elif event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		var k_code: Key = ke.physical_keycode if ke.physical_keycode != KEY_NONE else ke.keycode
		if ke.pressed and not ke.echo:
			if k_code == KEY_F:
				_toggle_chest_inventory_ui()
				get_viewport().set_input_as_handled()
			elif k_code == KEY_M:
				_toggle_main_menu_ui()
				get_viewport().set_input_as_handled()
			elif k_code == KEY_T:
				_day_clock = fmod(_day_clock + 3.0, 24.0)
				_update_day_night_and_weather(0.0)
				get_viewport().set_input_as_handled()
			elif k_code == KEY_P:
				_weather_mode = (_weather_mode + 1) % 3
				_weather_timer = 85.0
				_update_day_night_and_weather(0.0)
				get_viewport().set_input_as_handled()
			elif k_code == KEY_SPACE:
				if _is_grounded:
					_vertical_velocity = JUMP_VELOCITY
					_is_grounded = false
					_space_was_pressed = true
				get_viewport().set_input_as_handled()
			elif k_code == KEY_E:
				_on_take_log_pressed()
				get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	if _is_any_ui_menu_open():
		camera_pivot.velocity = Vector3.ZERO
		_horiz_vel = Vector2.ZERO
		return
	var move_dir := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		move_dir.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		move_dir.z += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		move_dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		move_dir.x += 1.0
	
	_is_sprinting = (Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_SHIFT)) and move_dir.length_squared() > 0.0
	var target_speed: float = SPRINT_SPEED if _is_sprinting else WALK_SPEED
	
	if (Input.is_physical_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_SPACE)) and _jump_offset_y <= 0.02 and _vertical_velocity <= 0.0:
		_vertical_velocity = JUMP_VELOCITY
		_jump_offset_y = 0.03
	
	if _jump_offset_y > 0.0 or _vertical_velocity > 0.0:
		_vertical_velocity -= PLAYER_GRAVITY * delta
		_jump_offset_y += _vertical_velocity * delta
		if _jump_offset_y <= 0.0:
			_jump_offset_y = 0.0
			_vertical_velocity = 0.0
	
	var target_vel_2d := Vector2.ZERO
	if move_dir.length_squared() > 0.0:
		_user_controlling = true
		move_dir = move_dir.normalized()
		var forward: Vector3 = camera_pivot.global_transform.basis.z
		var right: Vector3 = camera_pivot.global_transform.basis.x
		var flat_move: Vector3 = (right * move_dir.x + forward * move_dir.z)
		flat_move.y = 0.0
		if flat_move.length_squared() > 0.0001:
			flat_move = flat_move.normalized()
		target_vel_2d = Vector2(flat_move.x, flat_move.z) * target_speed
	
	var accel_rate: float = 16.0 if target_vel_2d.length_squared() > 0.01 else 14.0
	_horiz_vel = _horiz_vel.lerp(target_vel_2d, clampf(accel_rate * delta, 0.0, 1.0))
	camera_pivot.velocity = Vector3(_horiz_vel.x, _vertical_velocity, _horiz_vel.y)
	
	var next_pos_2d := Vector2(camera_pivot.global_position.x, camera_pivot.global_position.z) + _horiz_vel * delta
	var resolved_2d: Vector2 = _resolve_solid_collisions(next_pos_2d)
	camera_pivot.global_position.x = resolved_2d.x
	camera_pivot.global_position.z = resolved_2d.y
	camera_pivot.global_position.y = _get_terrain_height(resolved_2d.x, resolved_2d.y) + 1.65 + _jump_offset_y
	
	if camera != null:
		var target_fov: float = 68.5 if _is_sprinting else 62.0
		camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 8.0, 0.0, 1.0))


func _process(delta: float) -> void:
	_time += delta
	if _speedrun_active and not _speedrun_finished and not _is_any_ui_menu_open():
		_speedrun_timer += delta
	if _is_any_ui_menu_open() and Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _main_menu_ui != null and _main_menu_ui.visible:
		if camera != null:
			for child in camera.get_children():
				if child is Node3D:
					child.visible = false
		if yurt_node != null:
			for child in yurt_node.get_children():
				if child is Label3D:
					child.visible = false
		# Плавный кинематографичный облёт юрты в главном меню
		var orbit_angle: float = sin(_time * 0.28) * 0.55
		var cam_radius: float = 11.2 + cos(_time * 0.22) * 0.8
		var cam_x: float = sin(orbit_angle) * cam_radius
		var cam_z: float = cos(orbit_angle) * cam_radius
		var cam_y: float = 2.35 + sin(_time * 0.45) * 0.22
		camera_pivot.global_position = Vector3(cam_x, cam_y, cam_z)
		camera_pivot.look_at(Vector3(0.0, 1.55, 0.0), Vector3.UP)
		if camera != null:
			camera.rotation = Vector3.ZERO
			camera.fov = 58.0 + sin(_time * 0.3) * 1.2
		# Живое мерцание очага внутри юрты и лёгкое покачивание юрты на ветру
		if yurt_node != null:
			yurt_node.rotation.z = sin(_time * 1.1) * 0.008
			yurt_node.rotation.x = cos(_time * 0.85) * 0.006
			var yurt_light := yurt_node.get_node_or_null("YurtInteriorLight") as OmniLight3D
			if yurt_light != null:
				yurt_light.light_energy = 2.4 + sin(_time * 3.7) * 0.35 + cos(_time * 6.3) * 0.15
		return
	else:
		if camera != null:
			for child in camera.get_children():
				if child is Node3D and child != _peel_stage_root and child != _saw_stage_root and child != _branch_trim_stage_root:
					child.visible = true
		if _peel_stage_root != null:
			_peel_stage_root.visible = _peeling_active
		if _saw_stage_root != null:
			_saw_stage_root.visible = _sawing_active
		if _branch_trim_stage_root != null:
			_branch_trim_stage_root.visible = _branch_trim_active
		if yurt_node != null:
			for child in yurt_node.get_children():
				if child is Label3D and not child.visible:
					child.visible = true
			if yurt_node.rotation != Vector3.ZERO:
				yurt_node.rotation = Vector3.ZERO
	
	# Animate held item in first-person right hand (or both-hands carried logs/planks/branches/poles/tunduk/wool/felt/reeds)
	var total_carried: int = _carried_log_count + _carried_peeled_count + _carried_plank_count + _carried_raw_branch_count + _carried_clean_pole_count + _carried_red_pole_count + _carried_giant_raw_count + _carried_giant_peeled_count + _carried_tunduk_count + _carried_painted_tunduk_count + _carried_wool_count + _carried_felt_count + _carried_patterned_felt_count + _carried_multicolor_felt_count + _carried_raw_reed_count + _carried_clean_reed_count
	var in_minigame: bool = (_peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active or _wool_beating_active)
	var holding_paint: bool = false
	if hotbar_ui != null:
		var sel_it: Dictionary = hotbar_ui.get_selected_item()
		holding_paint = str(sel_it.get("id", "")).begins_with("paint_")
	var walk_bob: float = sin(_time * 9.0) * 0.025 if camera_pivot.velocity.length_squared() > 0.1 else sin(_time * 2.2) * 0.008
	if _hand_holder != null:
		_hand_holder.visible = ((total_carried <= 0 or (holding_paint and (_carried_clean_pole_count > 0 or _carried_tunduk_count > 0))) and not in_minigame)
		if _swinging:
			var speed_mult: float = 1.0 + float(_tool_speed_level - 1) * 0.25
			_swing_t = minf(1.0, _swing_t + (delta * speed_mult) / SWING_DURATION)
			if _swing_t >= 1.0:
				_swinging = false
		var pose: Array = _sample_swing(_swing_t)
		_hand_holder.position = (pose[0] as Vector3) + Vector3(0, walk_bob, 0)
		_hand_holder.rotation_degrees = pose[1] as Vector3
		_update_swoosh(_swing_t)
	if _carried_logs_holder != null:
		_carried_logs_holder.visible = (total_carried > 0 and not in_minigame)
		_carried_logs_holder.position = Vector3(0.0, -0.42 + walk_bob * 1.15, -0.76)
	if _beating_sticks_holder != null:
		_beating_sticks_holder.visible = _wool_beating_active
	if _peeling_active:
		_update_interactive_peeling(delta)
	elif _sawing_active:
		_update_interactive_sawing(delta)
	elif _branch_trim_active:
		_update_interactive_branch_trimming(delta)
	elif _tunduk_bending_active:
		_update_interactive_tunduk_bending(delta)
	elif _wool_beating_active:
		_update_wool_beating(delta)
	
	# Gentle breeze on trees + falling animation + split into 3-4 parts + earthquake shake on landing
	var newly_landed: Array[Dictionary] = []
	for tree: Dictionary in _trees:
		if not is_instance_valid(tree.get("node")):
			continue
		var t_node: Node3D = tree["node"]
		if bool(tree["falling"]):
			if bool(tree.get("is_log_piece", false)):
				continue
			var prev_ft: float = float(tree["fall_t"])
			var ft: float = minf(1.0, prev_ft + delta / 0.95)
			tree["fall_t"] = ft
			var e: float = 1.0 - pow(1.0 - ft, 3.0)
			var ang: float = e * PI * 0.5
			var fb: Basis = Basis(tree["fall_axis"] as Vector3, ang) * (tree["base_basis"] as Basis)
			var base_orig: Vector3 = tree["base_origin"] as Vector3
			var start_y: float = float(tree.get("fall_start_y", base_orig.y + 0.72))
			var log_orig := Vector3(base_orig.x, lerpf(start_y, 0.32, e), base_orig.z)
			t_node.global_transform = Transform3D(fb, log_orig)
			if ft >= 1.0 and not bool(tree.get("landed", false)):
				tree["landed"] = true
				_camera_shake_timer = 1.0
				newly_landed.append(tree)
		else:
			var phase: float = float(tree["phase"])
			t_node.rotation_degrees.z = sin(_time * 1.4 + phase) * 1.2
			t_node.rotation_degrees.x = cos(_time * 1.1 + phase) * 0.8
	
	for landed_tree: Dictionary in newly_landed:
		if bool(landed_tree.get("is_giant_tree", false)):
			# The Giant Tall Tree does NOT split into 3-4 parts — it stays in ONE whole intact trunk!
			landed_tree["is_log_piece"] = true
			landed_tree["piece_len"] = maxf(2.5, float(landed_tree.get("orig_trunk_h", 3.3)) - 0.72)
		else:
			_split_fallen_tree_into_logs(landed_tree)
	
	if _giant_tree_arrows_root != null and _giant_tree_arrows_root.visible:
		var ch_cnt: int = _giant_tree_arrows_root.get_child_count()
		for a_i: int in range(ch_cnt):
			var a_node: Node3D = _giant_tree_arrows_root.get_child(a_i) as Node3D
			if a_node != null:
				a_node.position.y = float(a_node.get_meta("base_y", 0.28)) + sin(_time * 4.5 - float(a_i) * 0.6) * 0.09
	
	# 1-second earthquake camera shake after a tree slams into the ground
	if _camera_shake_timer > 0.0:
		_camera_shake_timer = maxf(0.0, _camera_shake_timer - delta)
		var env: float = _camera_shake_timer / 1.0
		camera.position = Vector3(
			(sin(_time * 52.0) * 0.09 + cos(_time * 79.0) * 0.05) * env,
			(cos(_time * 61.0) * 0.11 + sin(_time * 88.0) * 0.04) * env,
			0.0
		)
		camera.rotation_degrees = Vector3(
			_pitch + sin(_time * 44.0) * 1.8 * env,
			0.0,
			sin(_time * 39.0) * 2.4 * env
		)
	else:
		camera.position = Vector3.ZERO
		camera.rotation_degrees = Vector3(_pitch, 0.0, 0.0)
	
	_update_wood_chips(delta)
	_update_falling_branches(delta)
	_update_dropped_coins(delta)
	_update_day_night_and_weather(delta)
	if _grindstone_wheel_mi != null:
		_grindstone_wheel_mi.rotation_degrees.x += delta * 140.0
	_update_mill_processing(delta)
	if not (_main_menu_ui != null and _main_menu_ui.visible):
		_update_fallen_log_hover()
	if _river_water_mat != null:
		_river_water_mat.uv1_offset.y -= delta * 0.42
	if _waterfall_mat != null:
		_waterfall_mat.uv1_offset.y -= delta * 1.35
	
	# Drift clouds slowly across the blue sky
	var wind_speed_mult: float = 2.6 if _weather_mode == 2 else (1.5 if _weather_mode == 1 else 1.0)
	for c_node: Node3D in _cloud_nodes:
		c_node.position.x += delta * 0.8 * wind_speed_mult
		if c_node.position.x > 140.0:
			c_node.position.x = -140.0

func _setup_aaa_ground_and_lighting() -> void:
	_sun_light = get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	_world_env = get_node_or_null("WorldEnvironment") as WorldEnvironment
	if _sun_light != null:
		_sun_light.shadow_enabled = true
		_sun_light.shadow_blur = 1.2
		_sun_light.directional_shadow_max_distance = 220.0
	if _world_env != null and _world_env.environment != null:
		var env: Environment = _world_env.environment
		env.ssao_enabled = true
		env.ssao_radius = 1.2
		env.ssao_intensity = 1.5
		env.ssil_enabled = true
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = 0.0032
		env.volumetric_fog_albedo = Color(0.90, 0.95, 1.0)
		env.glow_enabled = true
		env.glow_bloom = 0.07
	
	var ground_mi: MeshInstance3D = get_node_or_null("Ground") as MeshInstance3D
	if ground_mi != null:
		var g_sh := Shader.new()
		g_sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 biome_grass_tint = vec3(0.55, 0.88, 0.38);
uniform float is_issyk_kul = 0.0;
varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1,0)), f.x),
			   mix(hash21(i + vec2(0,1)), hash21(i + vec2(1,1)), f.x), f.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 xz = v_world_pos.xz;
	vec3 tex_near = texture(grass_tex, xz * 0.28).rgb;
	vec3 tex_far = texture(grass_tex, xz * 0.065 + vec2(0.37, 0.71)).rgb;
	float macro_n = noise2d(xz * 0.08);
	float micro_n = noise2d(xz * 1.4);
	
	// Rich alpine grass with biome tint, sunlit clover & deep emerald moss variation
	vec3 lush_grass = mix(tex_near * biome_grass_tint, tex_far * (biome_grass_tint * 0.78), 0.42);
	lush_grass = mix(lush_grass * vec3(0.82, 0.92, 0.75), lush_grass * vec3(1.12, 1.15, 0.88), macro_n);
	
	// Natural trampled earth & pebble footpaths around the yurts and workshops
	float d_yurt1 = length(xz - vec2(0.0, 0.0));
	float d_yurt2 = length(xz - vec2(8.35, 2.25));
	float d_mill = length(xz - vec2(-8.5, 0.8));
	float path_mask = smoothstep(5.4, 3.8, d_yurt1) * 0.55
					+ smoothstep(5.2, 3.6, d_yurt2) * 0.55
					+ smoothstep(6.2, 3.8, d_mill) * 0.45;
	path_mask = clamp(path_mask, 0.0, 0.78);
	vec3 dirt_col = mix(vec3(0.42, 0.33, 0.22), vec3(0.54, 0.44, 0.30), micro_n);
	vec3 surface_albedo = mix(lush_grass, dirt_col, path_mask);
	float surface_rough = mix(0.86 - macro_n * 0.12, 0.92, path_mask);
	float surface_spec = 0.22;
	
	if (is_issyk_kul > 0.5) {
		float shore_x = 18.0 + sin(xz.y * 0.042) * 3.8 + cos(xz.y * 0.021) * 2.2;
		float sand_blend = smoothstep(shore_x - 3.5, shore_x + 4.5, xz.x);
		float wet_blend = smoothstep(shore_x + 3.2, shore_x + 8.5, xz.x);
		float ripple = sin(xz.x * 4.5 + sin(xz.y * 0.6) * 2.5) * 0.5 + 0.5;
		vec3 dry_sand = mix(vec3(0.92, 0.78, 0.52), vec3(0.98, 0.86, 0.62), micro_n * 0.6 + ripple * 0.4);
		vec3 wet_sand = mix(vec3(0.58, 0.44, 0.28), vec3(0.46, 0.35, 0.22), micro_n);
		vec3 beach_col = mix(dry_sand, wet_sand, wet_blend);
		surface_albedo = mix(surface_albedo, beach_col, sand_blend);
		surface_rough = mix(surface_rough, mix(0.76, 0.18, wet_blend), sand_blend);
		surface_spec = mix(surface_spec, mix(0.30, 0.82, wet_blend), sand_blend);
	}
	
	ALBEDO = surface_albedo;
	ROUGHNESS = surface_rough;
	SPECULAR = surface_spec;
}
"""
		var g_mat := ShaderMaterial.new()
		g_mat.shader = g_sh
		g_mat.set_shader_parameter("grass_tex", GRASS_TEX)
		var biome_tints: Array[Vector3] = [
			Vector3(0.55, 0.88, 0.38), # 0: Джайлоо Ала-Тоо
			Vector3(0.42, 0.82, 0.48), # 1: Озеро Сон-Куль (альпийское плато)
			Vector3(0.72, 0.84, 0.36), # 2: Берег Иссык-Куля (золотой закат)
			Vector3(0.52, 0.80, 0.34), # 3: Ущелье Джети-Огуз (красные скалы)
			Vector3(0.36, 0.78, 0.32), # 4: Ореховый лес Арсланбоб
			Vector3(0.84, 0.72, 0.28), # 5: Заповедник Сары-Челек (золотая осень)
			Vector3(0.48, 0.92, 0.36), # 6: Долина Суусамыр
			Vector3(0.40, 0.76, 0.44), # 7: Алтын-Арашан (горные источники)
			Vector3(0.68, 0.86, 0.38), # 8: Джайлоо Каркара
			Vector3(0.46, 0.78, 0.38), # 9: Ущелье Чычкан
			Vector3(0.58, 0.85, 0.46), # 10: Алайская долина (Памир-Алай)
		]
		var b_idx: int = clampi(map_id, 0, biome_tints.size() - 1)
		g_mat.set_shader_parameter("biome_grass_tint", biome_tints[b_idx])
		g_mat.set_shader_parameter("is_issyk_kul", 1.0 if map_id == 2 else 0.0)
		ground_mi.material_override = g_mat
		var start_clocks: Array[float] = [10.5, 9.2, 18.35, 11.5, 13.0, 16.5, 10.0, 8.5, 15.0, 12.0, 11.0]
		_day_clock = start_clocks[b_idx]
	
	# Setup 3D Rain streaks holder attached to camera for dynamic rain weather
	if camera != null and _rain_root == null:
		_rain_root = Node3D.new()
		_rain_root.name = "DynamicRainDrops"
		_rain_root.visible = false
		camera.add_child(_rain_root)
		var rain_mat := StandardMaterial3D.new()
		rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rain_mat.albedo_color = Color(0.78, 0.88, 1.0, 0.42)
		var r_cyl := CylinderMesh.new()
		r_cyl.top_radius = 0.004
		r_cyl.bottom_radius = 0.004
		r_cyl.height = 0.65
		r_cyl.material = rain_mat
		for r_i: int in range(70):
			var drop := MeshInstance3D.new()
			drop.mesh = r_cyl
			drop.position = Vector3(randf_range(-6.0, 6.0), randf_range(-2.5, 4.0), randf_range(-8.0, -1.2))
			_rain_root.add_child(drop)

func _update_day_night_and_weather(delta: float) -> void:
	_day_clock = fmod(_day_clock + delta * 0.06, 24.0)
	_weather_timer -= delta
	if _weather_timer <= 0.0:
		_weather_timer = randf_range(75.0, 120.0)
		_weather_mode = (_weather_mode + 1) % 3
	
	# Compute sun altitude angle from _day_clock (6:00 sunrise, 12:00 zenith, 19:30 sunset)
	var day_frac: float = (_day_clock - 6.0) / 13.5
	var is_day: bool = (_day_clock >= 5.5 and _day_clock <= 20.2)
	var sun_elev: float = sin(clampf(day_frac, 0.0, 1.0) * PI) if is_day else -0.25
	var golden_factor: float = clampf(1.0 - absf(sun_elev) * 1.8, 0.0, 1.0) if is_day else 0.0
	if map_id == 2 and is_day:
		golden_factor = maxf(golden_factor, 0.88)
	var rain_dim: float = 0.62 if _weather_mode == 1 else 1.0
	
	if _sun_light != null:
		var pitch_deg: float = lerpf(-14.0, -62.0, clampf(sun_elev, 0.0, 1.0)) if is_day else -28.0
		var yaw_deg: float = lerpf(-55.0, 55.0, clampf(day_frac, 0.0, 1.0))
		if map_id == 2 and is_day:
			pitch_deg = -16.0
			yaw_deg = 82.0
		_sun_light.rotation_degrees = Vector3(pitch_deg, yaw_deg, 0.0)
		var noon_col := Color(1.0, 0.98, 0.92)
		if map_id == 4:
			noon_col = Color(0.92, 1.0, 0.84)
		var sunset_col := Color(1.0, 0.54, 0.18) if map_id == 2 else Color(1.0, 0.62, 0.30)
		var night_col := Color(0.36, 0.48, 0.78)
		_sun_light.light_color = (noon_col.lerp(sunset_col, golden_factor)) if is_day else night_col
		var max_e: float = 1.08 if map_id == 4 else 1.45
		_sun_light.light_energy = (lerpf(0.85 if map_id == 2 else 0.55, max_e, clampf(sun_elev, 0.0, 1.0)) * rain_dim) if is_day else 0.28
		if map_id == 4:
			_sun_light.shadow_opacity = 0.62
			_sun_light.shadow_blur = 2.2
		else:
			_sun_light.shadow_opacity = 0.75
			_sun_light.shadow_blur = 1.2
	
	if _world_env != null and _world_env.environment != null:
		var env: Environment = _world_env.environment
		var sky_res: Sky = env.sky
		if sky_res != null and sky_res.sky_material is ProceduralSkyMaterial:
			var psm: ProceduralSkyMaterial = sky_res.sky_material as ProceduralSkyMaterial
			if is_day:
				var top_day := Color(0.12, 0.48, 0.95).lerp(Color(0.24, 0.22, 0.48), golden_factor)
				var hor_day := Color(0.52, 0.80, 0.98).lerp(Color(0.98, 0.56, 0.28), golden_factor)
				if map_id == 2:
					top_day = Color(0.18, 0.24, 0.52)
					hor_day = Color(1.0, 0.52, 0.18)
					psm.ground_horizon_color = Color(0.98, 0.54, 0.22)
				if _weather_mode == 1:
					top_day = top_day.lerp(Color(0.32, 0.38, 0.46), 0.65)
					hor_day = hor_day.lerp(Color(0.48, 0.54, 0.60), 0.65)
				psm.sky_top_color = top_day
				psm.sky_horizon_color = hor_day
			else:
				psm.sky_top_color = Color(0.03, 0.05, 0.12)
				psm.sky_horizon_color = Color(0.08, 0.12, 0.24)
		if map_id == 2 and is_day:
			env.fog_light_color = Color(0.98, 0.62, 0.32)
			env.volumetric_fog_albedo = Color(1.0, 0.78, 0.48)
		elif map_id == 4 and is_day:
			env.fog_light_color = Color(0.68, 0.88, 0.66)
			env.volumetric_fog_albedo = Color(0.76, 0.94, 0.72)
			env.volumetric_fog_density = 0.0046
		else:
			env.fog_light_color = Color(0.58, 0.82, 0.98)
			env.volumetric_fog_albedo = Color(0.90, 0.95, 1.0)
			env.volumetric_fog_density = 0.0032
	
	if _rain_root != null:
		_rain_root.visible = (_weather_mode == 1)
		if _weather_mode == 1:
			for ch: Node in _rain_root.get_children():
				var d_node: Node3D = ch as Node3D
				d_node.position.y -= delta * 14.0
				if d_node.position.y < -2.6:
					d_node.position.y = 3.8
	
	if hotbar_ui != null:
		var hr: int = int(floor(_day_clock))
		var mn: int = int(floor((_day_clock - float(hr)) * 60.0))
		var phase_name: String = "Ночь" if not is_day else ("Закат" if _day_clock >= 17.5 else ("Утро" if _day_clock < 9.5 else "День"))
		var w_name: String = "Ясно" if _weather_mode == 0 else ("Дождь" if _weather_mode == 1 else "Ветер")
		hotbar_ui.time_of_day_label = "%02d:%02d %s | %s (T/P)" % [hr, mn, phase_name, w_name]
		hotbar_ui.queue_redraw()

func _setup_signboard() -> void:
	var sb_node: Node3D = get_node_or_null("Signboard") as Node3D
	if sb_node == null:
		sb_node = Node3D.new()
		sb_node.name = "Signboard"
		sb_node.position = Vector3(3.65, 0.0, 3.1)
		sb_node.rotation_degrees = Vector3(0.0, -10.0, 0.0)
		sb_node.scale = Vector3.ONE * 0.94
		add_child(sb_node)
	
	if sb_node.get_child_count() == 0:
		var gltf_inst: Node3D = _load_gltf_model("res://assets/models/signboard.gltf")
		if gltf_inst != null:
			sb_node.add_child(gltf_inst)
	
	# Add solid collision so the player cannot walk through the signboard
	_add_box_collider(sb_node, Vector3(0.0, 2.0, 0.0), Vector3(3.65, 4.0, 0.42), sb_node.rotation_degrees.y, true)
	
	# Create high-resolution SubViewport to render the Kyrgyz text & illustrated steps onto the board
	var vp := SubViewport.new()
	vp.name = "SignboardViewport"
	vp.size = Vector2i(900, 940)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sb_node.add_child(vp)
	
	var canvas_ctrl := Control.new()
	canvas_ctrl.set_script(SIGNBOARD_CANVAS_SCRIPT)
	vp.add_child(canvas_ctrl)
	
	var quad_mi := MeshInstance3D.new()
	quad_mi.name = "SignboardTextQuad"
	var qm := QuadMesh.new()
	qm.size = Vector2(3.14, 3.26)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = vp.get_texture()
	mat.roughness = 0.82
	mat.metallic = 0.0
	qm.material = mat
	quad_mi.mesh = qm
	quad_mi.position = Vector3(0.0, 2.12, 0.068)
	sb_node.add_child(quad_mi)

func _setup_bandsaw_mill() -> void:
	if mill_container == null:
		return
	if mill_container.get_child_count() > 0:
		return
	var mill: Node3D = _load_gltf_model(BANDSAW_MILL_PATH)
	if mill == null:
		return
	mill_container.add_child(mill)
	mill_container.position = Vector3(-6.25, 0.0, 2.15)
	mill_container.rotation_degrees.y = 30.0
	# Solid collider matching the log trough dimensions
	_add_box_collider(self, Vector3(-6.25, 0.28, 2.15), Vector3(0.80, 0.56, 3.48), 30.0, true)
	
	# Glowing yellow neon rectangle on the grass right next to the sawmill
	var glow_rect: Node3D = _load_gltf_model(GLOW_RECT_PATH)
	if glow_rect != null:
		glow_rect.name = "MillGlowRect"
		glow_rect.position = Vector3(1.72, 0.0, 0.45)
		glow_rect.rotation_degrees.y = 90.0
		mill_container.add_child(glow_rect)
		
		var glow_light := OmniLight3D.new()
		glow_light.name = "GlowRectLight"
		glow_light.position = Vector3(0.0, 0.38, 0.0)
		glow_light.light_color = Color(1.0, 0.82, 0.20)
		glow_light.light_energy = 1.65
		glow_light.omni_range = 2.9
		glow_light.omni_attenuation = 1.1
		glow_rect.add_child(glow_light)
	
	_setup_mill_work_nodes()

func _setup_upgrade_table() -> void:
	if _upgrade_table_node != null:
		return
	_upgrade_table_node = Node3D.new()
	_upgrade_table_node.name = "ToolUpgradeTable"
	_upgrade_table_node.position = Vector3(3.8, 0.0, -3.2)
	add_child(_upgrade_table_node)
	
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_texture = _make_peel_wood_grain_texture()
	wood_mat.albedo_color = Color(0.68, 0.46, 0.24)
	wood_mat.roughness = 0.72
	wood_mat.uv1_triplanar = true
	wood_mat.uv1_scale = Vector3(2.0, 2.0, 2.0)
	
	var dark_wood_mat := StandardMaterial3D.new()
	dark_wood_mat.albedo_color = Color(0.36, 0.22, 0.10)
	dark_wood_mat.roughness = 0.84
	
	var iron_mat := StandardMaterial3D.new()
	iron_mat.albedo_color = Color(0.22, 0.24, 0.28)
	iron_mat.metallic = 0.86
	iron_mat.roughness = 0.30
	
	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.78, 0.82, 0.88)
	steel_mat.metallic = 0.88
	steel_mat.roughness = 0.22
	
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(1.0, 0.82, 0.14)
	gold_mat.metallic = 0.84
	gold_mat.roughness = 0.20
	gold_mat.emission_enabled = true
	gold_mat.emission = Color(1.0, 0.76, 0.08)
	gold_mat.emission_energy_multiplier = 0.45
	
	var ember_mat := StandardMaterial3D.new()
	ember_mat.albedo_color = Color(1.0, 0.38, 0.06)
	ember_mat.emission_enabled = true
	ember_mat.emission = Color(1.0, 0.32, 0.04)
	ember_mat.emission_energy_multiplier = 3.2
	
	# 1. Heavy Master Craftsman Oak Tabletop (with planked bevel & lower storage shelf)
	var top_mi := MeshInstance3D.new()
	var top_box := BoxMesh.new()
	top_box.size = Vector3(2.10, 0.11, 1.12)
	top_box.material = wood_mat
	top_mi.mesh = top_box
	top_mi.position = Vector3(0.0, 0.84, 0.0)
	_upgrade_table_node.add_child(top_mi)
	
	var shelf_mi := MeshInstance3D.new()
	var sh_box := BoxMesh.new()
	sh_box.size = Vector3(1.86, 0.06, 0.88)
	sh_box.material = dark_wood_mat
	shelf_mi.mesh = sh_box
	shelf_mi.position = Vector3(0.0, 0.26, 0.0)
	_upgrade_table_node.add_child(shelf_mi)
	
	# 4 Sturdy Timber Legs + Iron Corner Brackets
	for lx: float in [-0.88, 0.88]:
		for lz: float in [-0.42, 0.42]:
			var leg_mi := MeshInstance3D.new()
			var leg_box := BoxMesh.new()
			leg_box.size = Vector3(0.13, 0.82, 0.13)
			leg_box.material = dark_wood_mat
			leg_mi.mesh = leg_box
			leg_mi.position = Vector3(lx, 0.41, lz)
			_upgrade_table_node.add_child(leg_mi)
			
			var brk_mi := MeshInstance3D.new()
			var brk_box := BoxMesh.new()
			brk_box.size = Vector3(0.15, 0.14, 0.15)
			brk_box.material = iron_mat
			brk_mi.mesh = brk_box
			brk_mi.position = Vector3(lx, 0.76, lz)
			_upgrade_table_node.add_child(brk_mi)
	
	# 2. Back Tool Display Rack with Hanging Forged Blades (Axe, Scythe, Shears)
	for rx: float in [-0.82, 0.82]:
		var post_mi := MeshInstance3D.new()
		var p_box := BoxMesh.new()
		p_box.size = Vector3(0.08, 0.92, 0.08)
		p_box.material = dark_wood_mat
		post_mi.mesh = p_box
		post_mi.position = Vector3(rx, 1.32, -0.46)
		_upgrade_table_node.add_child(post_mi)
	var crossbar_mi := MeshInstance3D.new()
	var cb_box := BoxMesh.new()
	cb_box.size = Vector3(1.82, 0.09, 0.07)
	cb_box.material = wood_mat
	crossbar_mi.mesh = cb_box
	crossbar_mi.position = Vector3(0.0, 1.72, -0.46)
	_upgrade_table_node.add_child(crossbar_mi)
	
	# 3. Sculpted Horned Blacksmith Anvil (Base, Waist, Face, Conical Horn, Heel + Forging Hammer & Red-Hot Bar)
	var anvil_root := Node3D.new()
	anvil_root.name = "BlacksmithHornedAnvil"
	anvil_root.position = Vector3(-0.56, 0.895, 0.04)
	_upgrade_table_node.add_child(anvil_root)
	
	var a_foot := MeshInstance3D.new(); var af_b := BoxMesh.new(); af_b.size = Vector3(0.44, 0.08, 0.28); af_b.material = iron_mat; a_foot.mesh = af_b; a_foot.position = Vector3(0, 0.04, 0); anvil_root.add_child(a_foot)
	var a_waist := MeshInstance3D.new(); var aw_b := BoxMesh.new(); aw_b.size = Vector3(0.30, 0.14, 0.18); aw_b.material = iron_mat; a_waist.mesh = aw_b; a_waist.position = Vector3(0, 0.15, 0); anvil_root.add_child(a_waist)
	var a_face := MeshInstance3D.new(); var afa_b := BoxMesh.new(); afa_b.size = Vector3(0.48, 0.10, 0.22); afa_b.material = steel_mat; a_face.mesh = afa_b; a_face.position = Vector3(-0.02, 0.27, 0); anvil_root.add_child(a_face)
	var a_horn := MeshInstance3D.new(); var ah_c := CylinderMesh.new(); ah_c.top_radius = 0.015; ah_c.bottom_radius = 0.095; ah_c.height = 0.28; ah_c.material = steel_mat; a_horn.mesh = ah_c; a_horn.position = Vector3(0.34, 0.26, 0); a_horn.rotation_degrees = Vector3(0, 0, -86); anvil_root.add_child(a_horn)
	
	# Red-hot glowing steel bar + Blacksmith Hammer resting on the anvil
	var hot_bar := MeshInstance3D.new(); var hb_b := BoxMesh.new(); hb_b.size = Vector3(0.26, 0.028, 0.05); hb_b.material = ember_mat; hot_bar.mesh = hb_b; hot_bar.position = Vector3(-0.04, 0.335, 0.02); hot_bar.rotation_degrees = Vector3(0, 18, 0); anvil_root.add_child(hot_bar)
	var ham_h := MeshInstance3D.new(); var hh_c := CylinderMesh.new(); hh_c.top_radius = 0.02; hh_c.bottom_radius = 0.024; hh_c.height = 0.36; hh_c.material = wood_mat; ham_h.mesh = hh_c; ham_h.position = Vector3(-0.10, 0.36, -0.05); ham_h.rotation_degrees = Vector3(75, 25, 0); anvil_root.add_child(ham_h)
	var ham_hd := MeshInstance3D.new(); var hhd_b := BoxMesh.new(); hhd_b.size = Vector3(0.14, 0.07, 0.07); hhd_b.material = iron_mat; ham_hd.mesh = hhd_b; ham_hd.position = Vector3(-0.03, 0.38, 0.09); ham_hd.rotation_degrees = Vector3(0, 25, 0); anvil_root.add_child(ham_hd)
	
	# 4. Spinning Sandstone Grindstone Wheel with Water Trough & Iron Crank
	var trough_mi := MeshInstance3D.new()
	var tr_box := BoxMesh.new()
	tr_box.size = Vector3(0.24, 0.14, 0.56)
	tr_box.material = dark_wood_mat
	trough_mi.mesh = tr_box
	trough_mi.position = Vector3(0.08, 0.96, 0.0)
	_upgrade_table_node.add_child(trough_mi)
	
	_grindstone_wheel_mi = Node3D.new()
	_grindstone_wheel_mi.name = "SpinningGrindstoneWheel"
	_grindstone_wheel_mi.position = Vector3(0.08, 1.14, 0.0)
	_upgrade_table_node.add_child(_grindstone_wheel_mi)
	
	var wheel_mi := MeshInstance3D.new()
	var wheel_cyl := CylinderMesh.new()
	wheel_cyl.top_radius = 0.25
	wheel_cyl.bottom_radius = 0.25
	wheel_cyl.height = 0.09
	wheel_cyl.radial_segments = 24
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.68, 0.66, 0.60)
	stone_mat.roughness = 0.88
	wheel_cyl.material = stone_mat
	wheel_mi.mesh = wheel_cyl
	wheel_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	_grindstone_wheel_mi.add_child(wheel_mi)
	
	var axle_mi := MeshInstance3D.new()
	var ax_cyl := CylinderMesh.new()
	ax_cyl.top_radius = 0.025
	ax_cyl.bottom_radius = 0.025
	ax_cyl.height = 0.26
	ax_cyl.material = iron_mat
	axle_mi.mesh = ax_cyl
	axle_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	_grindstone_wheel_mi.add_child(axle_mi)
	
	# 5. Ornate Treasure Coffer overflowing with Golden Coins on the right
	var coffer_mi := MeshInstance3D.new()
	var cf_box := BoxMesh.new()
	cf_box.size = Vector3(0.42, 0.16, 0.32)
	cf_box.material = dark_wood_mat
	coffer_mi.mesh = cf_box
	coffer_mi.position = Vector3(0.62, 0.97, 0.06)
	_upgrade_table_node.add_child(coffer_mi)
	
	for c_i: int in range(9):
		var c_mi := MeshInstance3D.new()
		var c_cyl := CylinderMesh.new()
		c_cyl.top_radius = 0.085
		c_cyl.bottom_radius = 0.085
		c_cyl.height = 0.024
		c_cyl.material = gold_mat
		c_mi.mesh = c_cyl
		var cx_off: float = float((c_i % 3) - 1) * 0.09
		var cz_off: float = float(int(floor(float(c_i) / 3.0)) - 1) * 0.07
		c_mi.position = Vector3(0.62 + cx_off, 1.06 + float(c_i % 4) * 0.022, 0.06 + cz_off)
		_upgrade_table_node.add_child(c_mi)
	
	# Warm Forge & Gold Lantern Light above the workbench
	var forge_light := OmniLight3D.new()
	forge_light.position = Vector3(-0.2, 1.55, 0.25)
	forge_light.light_color = Color(1.0, 0.78, 0.36)
	forge_light.light_energy = 1.45
	forge_light.omni_range = 4.2
	_upgrade_table_node.add_child(forge_light)
	
	var u_lbl := Label3D.new()
	u_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	u_lbl.position = Vector3(0.0, 2.05, 0.0)
	u_lbl.font_size = 38
	u_lbl.outline_size = 10
	u_lbl.modulate = Color(1.0, 0.92, 0.38, 1.0)
	u_lbl.text = "Стол улучшения инструментов (E)"
	_upgrade_table_node.add_child(u_lbl)
	
	_add_box_collider(self, Vector3(3.8, 0.45, -3.2), Vector3(2.14, 0.95, 1.16), 0.0, true)

func _set_upgrade_ui_open(open: bool) -> void:
	if hotbar_ui == null:
		return
	hotbar_ui.set_upgrade_stats(_player_coins, _grip_level, _tool_speed_level, _craft_speed_level)
	hotbar_ui.set_upgrade_ui_open(open)
	if open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_upgrade_requested(upgrade_id: String) -> void:
	if hotbar_ui == null:
		return
	var cur_lvl: int = 1
	if upgrade_id == "grip":
		cur_lvl = _grip_level
	elif upgrade_id == "tool_speed":
		cur_lvl = _tool_speed_level
	elif upgrade_id == "craft_speed":
		cur_lvl = _craft_speed_level
	if cur_lvl >= 5:
		return
	var cost: int = hotbar_ui.get_upgrade_cost(cur_lvl)
	if _player_coins < cost:
		return
	_player_coins -= cost
	if upgrade_id == "grip":
		_grip_level += 1
	elif upgrade_id == "tool_speed":
		_tool_speed_level += 1
	elif upgrade_id == "craft_speed":
		_craft_speed_level += 1
	hotbar_ui.set_upgrade_stats(_player_coins, _grip_level, _tool_speed_level, _craft_speed_level)

func _spawn_dropped_coins(center_pos: Vector3, count: int) -> void:
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(1.0, 0.84, 0.12)
	gold_mat.metallic = 0.82
	gold_mat.roughness = 0.22
	gold_mat.emission_enabled = true
	gold_mat.emission = Color(1.0, 0.78, 0.08)
	gold_mat.emission_energy_multiplier = 0.85
	
	for i: int in range(count):
		var c_node := Node3D.new()
		c_node.name = "DroppedGoldCoin_" + str(_dropped_coins.size())
		trees_container.add_child(c_node)
		var ang: float = float(i) * (TAU / float(max(1, count))) + randf_range(-0.25, 0.25)
		var start_p: Vector3 = center_pos + Vector3(cos(ang) * 0.45, 0.55, sin(ang) * 0.45)
		c_node.global_position = start_p
		
		var c_mi := MeshInstance3D.new()
		var c_cyl := CylinderMesh.new()
		c_cyl.top_radius = 0.16
		c_cyl.bottom_radius = 0.16
		c_cyl.height = 0.045
		c_cyl.radial_segments = 16
		c_cyl.material = gold_mat
		c_mi.mesh = c_cyl
		c_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		c_node.add_child(c_mi)
		
		_dropped_coins.append({
			"node": c_node,
			"vel": Vector3(cos(ang) * 1.8, 3.2 + randf() * 0.8, sin(ang) * 1.8),
			"picked_up": false,
		})
	# Also award the coins directly & update HUD so the player immediately receives the reward!
	_player_coins += count
	if hotbar_ui != null:
		hotbar_ui.set_upgrade_stats(_player_coins, _grip_level, _tool_speed_level, _craft_speed_level)

func _update_dropped_coins(delta: float) -> void:
	var p_pos: Vector3 = camera_pivot.global_position
	for c_dict: Dictionary in _dropped_coins:
		if bool(c_dict.get("picked_up", false)) or not is_instance_valid(c_dict.get("node")):
			continue
		var c_node: Node3D = c_dict["node"]
		c_node.rotation_degrees.y += delta * 220.0
		var v: Vector3 = c_dict["vel"]
		v.y -= 9.8 * delta
		c_node.global_position += v * delta
		var gy: float = _get_terrain_height(c_node.global_position.x, c_node.global_position.z) + 0.22
		if c_node.global_position.y < gy:
			c_node.global_position.y = gy
			v = Vector3.ZERO
		c_dict["vel"] = v
		if _flat_distance(p_pos, c_node.global_position) <= 2.9:
			c_dict["picked_up"] = true
			c_node.queue_free()

func _spawn_sheep() -> void:
	if sheep_container == null:
		return
	for ch: Node in sheep_container.get_children():
		ch.queue_free()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7361 + map_id * 19
	var flocks: Array[Vector3] = [
		Vector3(-7.8, 0.0, -6.0),
		Vector3(7.2, 0.0, -4.0),
		Vector3(0.5, 0.0, -11.0),
		Vector3(-12.5, 0.0, 7.2),
	]
	if map_id == 1:
		flocks.append(Vector3(-16.0, 0.0, -13.5))
		flocks.append(Vector3(11.5, 0.0, -14.0))
		flocks.append(Vector3(-4.5, 0.0, -18.5))
	for f_idx: int in range(flocks.size()):
		var flock_home: Vector3 = flocks[f_idx]
		var count: int = (4 if map_id == 1 else 3) if f_idx == 3 else rng.randi_range(3 if map_id == 1 else 2, 4 if map_id == 1 else 3)
		for i: int in range(count):
			var inst: Node3D = SHEEP_SCENE.instantiate() as Node3D
			if inst == null:
				continue
			inst.set_script(SHEEP_SCRIPT)
			var ang: float = rng.randf_range(0.0, TAU)
			var rad: float = rng.randf_range(0.8, 3.2)
			var px: float = flock_home.x + cos(ang) * rad
			var pz: float = flock_home.z + sin(ang) * rad
			inst.position = Vector3(px, _get_terrain_height(px, pz), pz)
			inst.rotation.y = rng.randf_range(0.0, TAU)
			inst.scale = Vector3.ONE * rng.randf_range(1.0, 1.15)
			sheep_container.add_child(inst)
			inst.call("setup", flock_home, inst.rotation.y)

func _setup_hand_item_holder() -> void:
	_hand_holder = Node3D.new()
	_hand_holder.name = "HandItemHolder"
	_hand_holder.position = HAND_BASE_POS
	_hand_holder.rotation_degrees = HAND_BASE_ROT
	camera.add_child(_hand_holder)
	
	_swoosh_mat = StandardMaterial3D.new()
	_swoosh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_swoosh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_swoosh_mat.vertex_color_use_as_albedo = true
	_swoosh_mat.albedo_color = Color(1, 1, 1, 0)
	_swoosh_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_swoosh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_swoosh = MeshInstance3D.new()
	_swoosh.name = "SwingSwoosh"
	_swoosh.mesh = _build_swoosh_mesh()
	_swoosh.material_override = _swoosh_mat
	_swoosh.visible = false
	camera.add_child(_swoosh)
	
	if hotbar_ui != null:
		hotbar_ui.slot_selected.connect(_on_hotbar_slot_selected)
		hotbar_ui.take_log_pressed.connect(_on_take_log_pressed)
		hotbar_ui.transfer_to_chest_requested.connect(_on_transfer_to_chest_requested)
		hotbar_ui.transfer_from_chest_requested.connect(_on_transfer_from_chest_requested)
		hotbar_ui.upgrade_requested.connect(_on_upgrade_requested)
		hotbar_ui.set_upgrade_stats(_player_coins, _grip_level, _tool_speed_level, _craft_speed_level)
		_on_hotbar_slot_selected(hotbar_ui.selected_slot)
	_setup_carried_logs_holder()
	_setup_interactive_peeling_stage()

func _sample_swing(t: float) -> Array:
	var n: int = SWING_KEYS.size()
	for i: int in range(n - 1):
		var a: Dictionary = SWING_KEYS[i]
		var b: Dictionary = SWING_KEYS[i + 1]
		if t >= float(a["t"]) and t <= float(b["t"]):
			var span: float = float(b["t"]) - float(a["t"])
			var f: float = 0.0 if span <= 0.0 else (t - float(a["t"])) / span
			f = f * f * (3.0 - 2.0 * f)
			var pos: Vector3 = (a["pos"] as Vector3).lerp(b["pos"] as Vector3, f)
			var rot: Vector3 = (a["rot"] as Vector3).lerp(b["rot"] as Vector3, f)
			return [pos, rot]
	var last: Dictionary = SWING_KEYS[n - 1]
	return [last["pos"], last["rot"]]

func _build_swoosh_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 26
	var pts: Array[Vector3] = []
	var halfw: Array[float] = []
	var alphas: Array[float] = []
	for i: int in range(n + 1):
		var t: float = float(i) / float(n)
		var x: float = lerpf(0.72, -0.60, t)
		var y: float = -0.12 - 0.26 * sin(PI * t)
		pts.append(Vector3(x, y, -0.98))
		halfw.append(0.003 + 0.070 * pow(sin(PI * t), 0.55))
		alphas.append(pow(sin(PI * t), 0.8))
	var up := Vector3(0, 1, 0)
	for i: int in range(n):
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var h0: float = halfw[i]
		var h1: float = halfw[i + 1]
		var a0: float = alphas[i]
		var a1: float = alphas[i + 1]
		st.set_normal(Vector3(0, 0, 1)); st.set_color(Color(1, 1, 1, a0)); st.add_vertex(p0 + up * h0)
		st.set_normal(Vector3(0, 0, 1)); st.set_color(Color(1, 1, 1, a0)); st.add_vertex(p0 - up * h0)
		st.set_normal(Vector3(0, 0, 1)); st.set_color(Color(1, 1, 1, a1)); st.add_vertex(p1 - up * h1)
		st.set_normal(Vector3(0, 0, 1)); st.set_color(Color(1, 1, 1, a0)); st.add_vertex(p0 + up * h0)
		st.set_normal(Vector3(0, 0, 1)); st.set_color(Color(1, 1, 1, a1)); st.add_vertex(p1 - up * h1)
		st.set_normal(Vector3(0, 0, 1)); st.set_color(Color(1, 1, 1, a1)); st.add_vertex(p1 + up * h1)
	return st.commit()

func _update_swoosh(t: float) -> void:
	if _swoosh == null or _swoosh_mat == null:
		return
	var fade: float = 0.0
	if _swinging:
		var phase: float = clampf((t - 0.10) / 0.72, 0.0, 1.0)
		fade = sin(phase * PI)
	_swoosh_mat.albedo_color = Color(0.92, 0.96, 1.0, fade * 0.85)
	_swoosh.visible = fade > 0.015

func _load_gltf_model(res_path: String) -> Node3D:
	# Load fresh from disk via GLTFDocument first so the newest exported model is
	# always used, then fall back to the imported resource.
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(res_path, state) == OK:
		var generated: Node3D = doc.generate_scene(state) as Node3D
		if generated != null:
			return generated
	if ResourceLoader.exists(res_path):
		var packed: PackedScene = load(res_path) as PackedScene
		if packed != null:
			return packed.instantiate() as Node3D
	return null

func _on_hotbar_slot_selected(_slot_idx: int) -> void:
	if _current_hand_model != null:
		_current_hand_model.queue_free()
		_current_hand_model = null
	
	if hotbar_ui == null:
		return
	var item: Dictionary = hotbar_ui.get_selected_item()
	if item.is_empty():
		return
	
	var item_id: String = str(item.get("id", ""))
	var model_path: String = ""
	if item_id == "axe":
		model_path = "res://assets/models/axe.gltf"
	elif item_id == "scissors":
		model_path = "res://assets/models/scissors.gltf"
	elif item_id == "paint_red":
		model_path = "res://assets/models/paint_red.gltf"
	elif item_id == "paint_black":
		model_path = "res://assets/models/paint_black.gltf"
	elif item_id == "paint_yellow":
		model_path = "res://assets/models/paint_yellow.gltf"
	elif item_id == "scythe":
		model_path = "res://assets/models/scythe.gltf"
	elif item_id == "log":
		model_path = "res://assets/models/wood_log.gltf"
	
	if model_path != "":
		_current_hand_model = _load_gltf_model(model_path)
		if _current_hand_model != null:
			_hand_holder.add_child(_current_hand_model)

func _use_equipped_item() -> void:
	if hotbar_ui == null:
		return
	if _swinging:
		return
	var item: Dictionary = hotbar_ui.get_selected_item()
	if item.is_empty():
		return
	
	_swinging = true
	_swing_t = 0.0
	var item_id: String = str(item.get("id", ""))
	var cam_pos: Vector3 = camera.global_position
	var cam_forward: Vector3 = -camera.global_transform.basis.z.normalized()
	
	if item_id.begins_with("paint_"):
		var paint_col: Color = item.get("color", Color.RED)
		if _carried_tunduk_count > 0:
			_paint_carried_tunduk(paint_col)
			return
		if item_id == "paint_red" and _carried_clean_pole_count > 0:
			_paint_carried_pole_red()
			return
		_apply_paint_in_front(cam_pos, cam_forward, paint_col)
	elif item_id == "axe":
		_chop_tree_in_front(cam_pos, cam_forward)
	elif item_id == "scissors":
		if not _shear_sheep_in_front(cam_pos, cam_forward):
			_trim_bush_in_front(cam_pos, cam_forward)
	elif item_id == "scythe":
		_harvest_reed_patch_in_front(cam_pos)

func _apply_paint_in_front(origin: Vector3, forward: Vector3, paint_col: Color) -> void:
	var best_mi: MeshInstance3D = null
	var best_dist: float = 4.8
	var all_meshes: Array[MeshInstance3D] = []
	_collect_meshes(yurt_node, all_meshes)
	_collect_meshes(trees_container, all_meshes)
	if _yurt_floor_root != null:
		_collect_meshes(_yurt_floor_root, all_meshes)
	
	for mi: MeshInstance3D in all_meshes:
		var center: Vector3 = mi.global_Transform.origin if "global_Transform" in mi else mi.global_position
		var to_mi: Vector3 = center - origin
		var dist: float = to_mi.length()
		if dist < best_dist and dist > 0.1:
			var dot_val: float = forward.dot(to_mi / dist)
			if dot_val > 0.65:
				best_dist = dist
				best_mi = mi
	
	if best_mi != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = paint_col
		mat.roughness = 0.65
		best_mi.material_override = mat

func _collect_meshes(node: Node, out_list: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out_list.append(node as MeshInstance3D)
	for child: Node in node.get_children():
		_collect_meshes(child, out_list)

func _chop_tree_in_front(origin: Vector3, forward: Vector3) -> void:
	var best: Dictionary = {}
	var best_score: float = 1e9
	for tree: Dictionary in _trees:
		if bool(tree["falling"]) or not is_instance_valid(tree.get("node")):
			continue
		if _uuk_completed and not bool(tree.get("is_giant_tree", false)):
			continue
		var node: Node3D = tree["node"]
		var trunk_r: float = float(tree.get("trunk_r", 0.42)) * node.scale.x
		var p_bot: Vector3 = node.global_position
		var p_top: Vector3 = node.global_position + Vector3(0.0, 2.6, 0.0)
		var ray_dist: float = _ray_segment_distance(origin, forward, p_bot, p_top)
		var player_dist: float = _flat_distance(origin, p_bot)
		if player_dist <= (3.4 + trunk_r) and ray_dist <= (trunk_r + 0.32):
			var score: float = ray_dist * 2.0 + player_dist * 0.25
			if score < best_score:
				best_score = score
				best = tree
	if not best.is_empty():
		_damage_tree(best, forward)


func _harvest_reed_patch_in_front(origin: Vector3) -> bool:
	if not _can_pickup_carried_type("raw_reed"):
		return false
	var best_rp: Dictionary = {}
	var best_d: float = 3.5
	for rp: Dictionary in _reed_patches:
		if bool(rp.get("cut", false)) or not is_instance_valid(rp.get("node")):
			continue
		var r_node: Node3D = rp["node"]
		var d: float = _flat_distance(origin, r_node.global_position)
		if d < best_d:
			best_d = d
			best_rp = rp
	if best_rp.is_empty():
		return false
	best_rp["cut"] = true
	var cut_node: Node3D = best_rp["node"]
	if is_instance_valid(cut_node):
		cut_node.scale = Vector3(1.0, 0.16, 1.0)
	_carried_raw_reed_count += 1
	_rebuild_carried_logs_visual()
	return true

func _shear_sheep_in_front(origin: Vector3, _forward: Vector3) -> bool:
	# Sheep can ONLY be sheared when Scissors ("scissors") are used!
	if sheep_container == null:
		return false
	var best_sheep: Node3D = null
	var best_d: float = 3.5
	for ch: Node in sheep_container.get_children():
		var sh: Node3D = ch as Node3D
		if sh == null or bool(sh.get_meta("sheared", false)):
			continue
		var d: float = _flat_distance(origin, sh.global_position)
		if d < best_d:
			best_d = d
			best_sheep = sh
	if best_sheep == null:
		return false
	
	best_sheep.set_meta("sheared", true)
	if best_sheep.has_method("play_bleat"):
		best_sheep.call("play_bleat")
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.86, 0.64, 0.56, 1.0)
	skin_mat.roughness = 0.88
	for node in best_sheep.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var n_low := mi.name.to_lower()
		if "wool" in n_low or "fleece" in n_low or "tail" in n_low:
			mi.visible = false
		elif "body" in n_low or "torso" in n_low or mi.get_parent() == best_sheep:
			# Не трогаем голову, глаза, уши и ноги
			if not ("head" in n_low or "leg" in n_low or "eye" in n_low or "ear" in n_low or "nose" in n_low or "hoof" in n_low):
				mi.visible = true
				mi.scale = Vector3(0.86, 0.70, 0.64)
				mi.material_override = skin_mat
				for s_idx in range(mi.get_surface_override_material_count()):
					mi.set_surface_override_material(s_idx, skin_mat)
				if mi.get_surface_override_material_count() > 0:
					mi.set_surface_override_material(0, skin_mat)
	
	_spawn_dropped_wool_clumps(best_sheep.global_position)
	_spawn_dropped_coins(best_sheep.global_position, 3)
	return true

func _spawn_dropped_wool_clumps(center_pos: Vector3) -> void:
	var wool_mat := StandardMaterial3D.new()
	wool_mat.albedo_color = Color(0.97, 0.96, 0.92)
	wool_mat.roughness = 0.95
	
	var out_mat := StandardMaterial3D.new()
	out_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	out_mat.cull_mode = BaseMaterial3D.CULL_FRONT
	out_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	
	for i: int in range(2):
		var w_node := Node3D.new()
		w_node.name = "DroppedWoolClump_" + str(_dropped_wool.size())
		trees_container.add_child(w_node)
		var ang: float = randf_range(0.0, TAU)
		var dist: float = randf_range(0.55, 1.05)
		w_node.global_position = Vector3(center_pos.x + cos(ang) * dist, 0.18, center_pos.z + sin(ang) * dist)
		
		for puff_off: Vector3 in [Vector3(0, 0, 0), Vector3(-0.11, -0.02, 0.08), Vector3(0.11, -0.02, -0.06), Vector3(0.02, 0.06, 0.05)]:
			var pm := MeshInstance3D.new()
			var ps := SphereMesh.new()
			ps.radius = 0.16
			ps.height = 0.26
			ps.radial_segments = 10
			ps.rings = 7
			ps.material = wool_mat
			pm.mesh = ps
			pm.position = puff_off
			w_node.add_child(pm)
		
		var out_mi := MeshInstance3D.new()
		out_mi.name = "WoolWhiteOutline"
		var os := SphereMesh.new()
		os.radius = 0.28
		os.height = 0.42
		os.radial_segments = 12
		os.rings = 8
		os.material = out_mat
		out_mi.mesh = os
		out_mi.visible = false
		w_node.add_child(out_mi)
		
		_dropped_wool.append({
			"node": w_node,
			"outline_mesh": out_mi,
			"picked_up": false,
		})

func _pickup_dropped_wool(w_dict: Dictionary) -> void:
	if w_dict.is_empty() or bool(w_dict.get("picked_up", false)):
		return
	if not _can_pickup_carried_type("wool"):
		return
	w_dict["picked_up"] = true
	if is_instance_valid(w_dict.get("node")):
		var wn: Node3D = w_dict["node"]
		w_dict["node"] = null
		w_dict["outline_mesh"] = null
		wn.queue_free()
	_dropped_wool.erase(w_dict)
	_hovered_wool = {}
	_carried_wool_count += 1
	_rebuild_carried_logs_visual()
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)

func _trim_bush_in_front(origin: Vector3, forward: Vector3) -> void:
	for child: Node in trees_container.get_children():
		var n3d: Node3D = child as Node3D
		if n3d == null or not n3d.visible:
			continue
		if not (n3d.name.begins_with("EditorBush") or n3d.name.begins_with("Bush")):
			continue
		var to_bush: Vector3 = (n3d.global_position + Vector3(0, 0.5, 0)) - origin
		var dist: float = to_bush.length()
		if dist < 3.4 and forward.dot(to_bush.normalized()) > 0.65:
			var bush_pos_2d := Vector2(n3d.global_position.x, n3d.global_position.z)
			n3d.scale *= 0.78
			if n3d.scale.x < 0.35:
				_remove_circle_obstacle(bush_pos_2d)
				for sub: Node in n3d.get_children():
					if sub is StaticBody3D:
						sub.queue_free()
				n3d.queue_free()
			else:
				for obs: Dictionary in _circle_obstacles:
					if (obs["pos"] as Vector2).distance_to(bush_pos_2d) < 0.35:
						obs["radius"] = 0.72 * n3d.scale.x
			break

func _register_tree(node: Node3D, collider: StaticBody3D) -> void:
	var top: float = _compute_local_top(node)
	var trunk_r: float = 0.40
	if collider != null:
		var cs: Node = collider.get_child(0)
		if cs is CollisionShape3D:
			var shp: Shape3D = (cs as CollisionShape3D).shape
			if shp is CylinderShape3D:
				trunk_r = (shp as CylinderShape3D).radius
	var bar := Sprite3D.new()
	bar.name = "TreeHealthBar"
	bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bar.pixel_size = 0.011
	bar.no_depth_test = false
	bar.position = Vector3(0, top + 0.9, 0)
	bar.texture = _make_health_texture(TREE_MAX_HP, TREE_MAX_HP)
	bar.visible = false
	node.add_child(bar)
	_trees.append({
		"node": node,
		"hp": TREE_MAX_HP,
		"max_hp": TREE_MAX_HP,
		"phase": randf() * TAU,
		"bar": bar,
		"falling": false,
		"fall_t": 0.0,
		"fall_axis": Vector3.RIGHT,
		"base_basis": node.transform.basis,
		"base_origin": node.transform.origin,
		"collider": collider,
		"hits": 0,
		"trunk_r": trunk_r,
	})

func _compute_local_top(node: Node3D) -> float:
	return _collect_top(node, node, 0.0)

func _collect_top(root: Node3D, n: Node, top: float) -> float:
	if n is MeshInstance3D:
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi.mesh != null:
			var aabb: AABB = mi.mesh.get_aabb()
			var xf: Transform3D = root.global_transform.affine_inverse() * mi.global_transform
			for i: int in range(8):
				var p: Vector3 = xf * aabb.get_endpoint(i)
				top = maxf(top, p.y)
	for c: Node in n.get_children():
		top = _collect_top(root, c, top)
	return top

func _make_health_texture(hp: int, max_hp: int) -> ImageTexture:
	var w: int = 120
	var h: int = 16
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(0, 0, w, h), Color(0.06, 0.06, 0.06, 0.92))
	img.fill_rect(Rect2i(2, 2, w - 4, h - 4), Color(0.18, 0.18, 0.20, 0.96))
	var ratio: float = clampf(float(hp) / float(max_hp), 0.0, 1.0)
	var fw: int = int(round(float(w - 4) * ratio))
	if fw > 0:
		var col := Color(0.32, 0.82, 0.24)
		if ratio <= 0.2:
			col = Color(0.86, 0.22, 0.16)
		elif ratio <= 0.6:
			col = Color(0.93, 0.76, 0.18)
		img.fill_rect(Rect2i(2, 2, fw, h - 4), col)
	return ImageTexture.create_from_image(img)

func _damage_tree(tree: Dictionary, dir: Vector3) -> void:
	if tree.is_empty() or bool(tree.get("falling", false)):
		return
	if _uuk_completed and not bool(tree.get("is_giant_tree", false)):
		return
	var dmg: int = 1 + (_tool_speed_level - 1)
	tree["hp"] = maxi(0, int(tree["hp"]) - dmg)
	tree["hits"] = int(tree["hits"]) + dmg
	var hp: int = int(tree["hp"])
	var max_hp: int = int(tree["max_hp"])
	var node: Node3D = tree["node"]
	if is_instance_valid(node):
		_carve_trunk_inward(node, tree, dir)
		_spawn_wood_chips(node.global_position + Vector3(0.0, 1.02, 0.0), -dir)
	
	if hotbar_ui != null:
		hotbar_ui.show_tree_health(hp, max_hp)
	
	var bar: Sprite3D = tree["bar"]
	if is_instance_valid(bar):
		bar.visible = false
	
	if hp <= 0:
		if is_instance_valid(node):
			_spawn_dropped_coins(node.global_position, 4)
		if _main_menu_ui != null:
			_main_menu_ui.call("unlock_achievement", "first_tree")
		_start_tree_fall(tree, dir)

func _ensure_tree_trunk_meta(node: Node3D, tree: Dictionary) -> void:
	if tree.has("orig_trunk_h"):
		return
	var trunk_mi: MeshInstance3D = node.get_node_or_null("Trunk") as MeshInstance3D
	var h: float = 3.2
	var r_top: float = 0.30
	var r_bot: float = 0.44
	var t_pos := Vector3(0.0, 1.6, 0.0)
	var bark_mat: Material = null
	if trunk_mi != null and trunk_mi.mesh != null:
		t_pos = trunk_mi.position
		bark_mat = trunk_mi.get_active_material(0)
		if trunk_mi.mesh is CylinderMesh:
			var cm: CylinderMesh = trunk_mi.mesh as CylinderMesh
			h = cm.height
			r_top = cm.top_radius
			r_bot = cm.bottom_radius
		else:
			var aabb: AABB = trunk_mi.mesh.get_aabb()
			h = aabb.size.y
			r_bot = maxf(aabb.size.x, aabb.size.z) * 0.5
			r_top = r_bot * 0.74
	if bark_mat == null:
		var bm := StandardMaterial3D.new()
		bm.albedo_color = Color(0.46, 0.28, 0.14)
		bm.roughness = 0.88
		bark_mat = bm
	tree["orig_trunk_h"] = h
	tree["orig_r_top"] = r_top
	tree["orig_r_bot"] = r_bot
	tree["orig_trunk_pos"] = t_pos
	tree["orig_bark_mat"] = bark_mat

func _carve_trunk_inward(node: Node3D, tree: Dictionary, dir: Vector3) -> void:
	_ensure_tree_trunk_meta(node, tree)
	var trunk_mi: MeshInstance3D = node.get_node_or_null("Trunk") as MeshInstance3D
	if trunk_mi == null:
		return
	
	# Direction from tree center toward the chopping player in tree-local space
	var flat_dir := Vector3(-dir.x, 0.0, -dir.z)
	if flat_dir.length_squared() < 0.0001:
		flat_dir = Vector3.BACK
	flat_dir = flat_dir.normalized()
	var local_dir: Vector3 = (node.global_transform.basis.inverse() * flat_dir).normalized()
	var player_yaw: float = atan2(local_dir.x, local_dir.z)
	# Center the V-notch on the front-right silhouette edge (+0.78 rad from player view) where the axe strikes!
	var chop_yaw: float = player_yaw + 0.78
	tree["last_chop_yaw"] = chop_yaw
	
	var hits: int = int(tree["hits"])
	var max_hp: int = int(tree["max_hp"])
	var progress: float = clampf(float(hits) / float(max(1, max_hp - 1)), 0.14, 1.0)
	
	var h: float = float(tree["orig_trunk_h"])
	var r_top: float = float(tree["orig_r_top"])
	var r_bot: float = float(tree["orig_r_bot"])
	var bark_mat: Material = tree["orig_bark_mat"] as Material
	
	var inner_wood_mat := StandardMaterial3D.new()
	inner_wood_mat.albedo_color = Color(0.84, 0.61, 0.36)
	inner_wood_mat.roughness = 0.86
	inner_wood_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var segs: int = 24
	var y_levels: Array[float] = [
		0.0, 0.38, 0.64,
		0.72, 0.78, 0.84, 0.90, 0.96, 1.02, 1.08, 1.14, 1.20, 1.26, 1.34,
		1.58, 2.05, 2.55, h
	]
	if h < 2.6:
		y_levels = [0.0, 0.38, 0.66, 0.78, 0.88, 0.98, 1.08, 1.18, 1.28, 1.38, h * 0.75, h]
	
	var notch_base_y: float = 1.00
	var notch_half_h: float = 0.22 + progress * 0.12
	var max_ang: float = 1.55 + progress * 0.25
	
	var rings_pts: Array = []
	var rings_carved: Array = []
	for r_idx: int in range(y_levels.size()):
		var y_from_base: float = clampf(y_levels[r_idx], 0.0, h)
		var t_y: float = y_from_base / maxf(0.01, h)
		var r_here: float = lerpf(r_bot, r_top, t_y)
		var local_y: float = y_from_base - h * 0.5
		var ring_p: Array[Vector3] = []
		var ring_c: Array[bool] = []
		for s: int in range(segs):
			var ang: float = float(s) * TAU / float(segs)
			var signed_da: float = wrapf(ang - chop_yaw, -PI, PI)
			var da: float = absf(signed_da)
			var local_notch_y: float = notch_base_y + signed_da * 0.11
			var dy: float = absf(y_from_base - local_notch_y)
			var r_final: float = r_here
			var is_carved: bool = false
			if da < max_ang:
				var a_prof: float = cos((da / max_ang) * PI * 0.5)
				var v_limit: float = notch_half_h * (0.40 + 0.60 * a_prof)
				if dy < v_limit:
					var v_prof: float = 1.0 - (dy / maxf(0.01, v_limit))
					# Stepped diagonal axe-cut ridges inside the V-notch
					var step_ridge: float = sin((y_from_base - local_notch_y) * 32.0) * 0.045 * v_prof
					var indent_frac: float = clampf((0.25 + progress * 0.52) * v_prof * a_prof + step_ridge, 0.0, 0.76)
					r_final = r_here * (1.0 - indent_frac)
					is_carved = (indent_frac > 0.07)
			var base_xz := Vector2(sin(ang), cos(ang)) * r_final
			ring_p.append(Vector3(base_xz.x, local_y, base_xz.y))
			ring_c.append(is_carved)
		rings_pts.append(ring_p)
		rings_carved.append(ring_c)
	
	var st_bark := SurfaceTool.new()
	st_bark.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_bark.set_material(bark_mat)
	
	var st_wood := SurfaceTool.new()
	st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_wood.set_material(inner_wood_mat)
	var has_wood_tris: bool = false
	
	for r_idx: int in range(rings_pts.size() - 1):
		var p_bot: Array = rings_pts[r_idx]
		var p_top: Array = rings_pts[r_idx + 1]
		var c_bot: Array = rings_carved[r_idx]
		var c_top: Array = rings_carved[r_idx + 1]
		for s: int in range(segs):
			var sn: int = (s + 1) % segs
			var v00: Vector3 = p_bot[s]
			var v10: Vector3 = p_bot[sn]
			var v11: Vector3 = p_top[sn]
			var v01: Vector3 = p_top[s]
			
			var c_count_1: int = int(bool(c_bot[s])) + int(bool(c_bot[sn])) + int(bool(c_top[sn]))
			var st1: SurfaceTool = st_wood if c_count_1 >= 2 else st_bark
			if c_count_1 >= 2:
				has_wood_tris = true
			var n1: Vector3 = (v10 - v00).cross(v11 - v00).normalized()
			if c_count_1 >= 2:
				n1 = Vector3(n1.x, maxf(absf(n1.y) * 0.45, 0.22), n1.z).normalized()
			st1.set_normal(n1); st1.add_vertex(v00)
			st1.set_normal(n1); st1.add_vertex(v11)
			st1.set_normal(n1); st1.add_vertex(v10)
			
			var c_count_2: int = int(bool(c_bot[s])) + int(bool(c_top[s])) + int(bool(c_top[sn]))
			var st2: SurfaceTool = st_wood if c_count_2 >= 2 else st_bark
			if c_count_2 >= 2:
				has_wood_tris = true
			var n2: Vector3 = (v11 - v00).cross(v01 - v00).normalized()
			if c_count_2 >= 2:
				n2 = Vector3(n2.x, maxf(absf(n2.y) * 0.45, -0.15), n2.z).normalized()
			st2.set_normal(n2); st2.add_vertex(v00)
			st2.set_normal(n2); st2.add_vertex(v01)
			st2.set_normal(n2); st2.add_vertex(v11)
	
	var arr_mesh: ArrayMesh = st_bark.commit()
	if has_wood_tris:
		st_wood.commit(arr_mesh)
	trunk_mi.mesh = arr_mesh

func _spawn_wood_chips(origin: Vector3, out_dir: Vector3) -> void:
	var right_dir := Vector3(-out_dir.z, 0.0, out_dir.x).normalized()
	var base_dir := (Vector3(out_dir.x, 0.18, out_dir.z).normalized() * 0.65 + right_dir * 0.45).normalized()
	var chip_mat := StandardMaterial3D.new()
	chip_mat.albedo_color = Color(0.85, 0.62, 0.36)
	chip_mat.roughness = 0.82
	
	for i: int in range(6):
		var chip := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(randf_range(0.07, 0.13), randf_range(0.025, 0.045), randf_range(0.05, 0.09))
		prism.material = chip_mat
		chip.mesh = prism
		var spread := Vector3(randf_range(-0.28, 0.28), randf_range(-0.18, 0.24), randf_range(-0.28, 0.28))
		chip.position = origin + base_dir * 0.38 + spread * 0.25
		chip.rotation_degrees = Vector3(randf_range(0, 360), randf_range(0, 360), randf_range(0, 360))
		add_child(chip)
		var vel: Vector3 = (base_dir + spread * 0.7).normalized() * randf_range(1.8, 3.4) + Vector3(0.0, randf_range(1.0, 2.1), 0.0)
		_wood_chips.append({
			"node": chip,
			"vel": vel,
			"rot_vel": Vector3(randf_range(-360, 360), randf_range(-360, 360), randf_range(-360, 360)),
			"life": 0.65
		})

func _update_wood_chips(delta: float) -> void:
	for i: int in range(_wood_chips.size() - 1, -1, -1):
		var c: Dictionary = _wood_chips[i]
		if not is_instance_valid(c.get("node")):
			_wood_chips.remove_at(i)
			continue
		var n: MeshInstance3D = c["node"]
		var life: float = float(c["life"]) - delta
		if life <= 0.0:
			n.queue_free()
			c["node"] = null
			_wood_chips.remove_at(i)
			continue
		c["life"] = life
		var vel: Vector3 = c["vel"]
		vel.y -= 9.5 * delta
		c["vel"] = vel
		n.global_position += vel * delta
		n.rotation_degrees += (c["rot_vel"] as Vector3) * delta

func _start_tree_fall(tree: Dictionary, dir: Vector3) -> void:
	_ensure_tree_trunk_meta(tree["node"] as Node3D, tree)
	var fall_dir := Vector3(dir.x, 0.0, dir.z)
	if fall_dir.length_squared() < 0.0001:
		fall_dir = Vector3.FORWARD
	fall_dir = fall_dir.normalized()
	var axis: Vector3 = Vector3.UP.cross(fall_dir)
	if axis.length_squared() < 0.0001:
		axis = Vector3.RIGHT
	tree["fall_axis"] = axis.normalized()
	tree["falling"] = true
	tree["fall_t"] = 0.0
	tree["landed"] = false
	tree["picked_up"] = false
	var col: Node = tree["collider"]
	if col != null and is_instance_valid(col):
		col.queue_free()
	var node: Node3D = tree["node"]
	if is_instance_valid(node):
		if bool(tree.get("is_giant_tree", false)) and _giant_tree_arrows_root != null:
			_giant_tree_arrows_root.visible = false
		_remove_circle_obstacle(Vector2(node.global_position.x, node.global_position.z))
		for ch_sb: Node in node.get_children():
			if ch_sb is StaticBody3D:
				ch_sb.queue_free()
		_spawn_tree_stump(node, tree)
		_spawn_falling_tree_branches(node, tree, fall_dir)
		tree["fall_start_y"] = node.global_position.y + 0.74 * node.scale.y
		var outline_mi: MeshInstance3D = _strip_leaves_and_prepare_log(node, tree)
		tree["outline_mesh"] = outline_mi

func _spawn_falling_tree_branches(node: Node3D, tree: Dictionary, fall_dir: Vector3) -> void:
	# Spawn 5 to 8 realistic leafy wooden branches falling from the chopped tree!
	var branch_count: int = randi_range(5, 8)
	var bark_mat: Material = tree.get("orig_bark_mat") as Material
	if bark_mat == null:
		var bm := StandardMaterial3D.new()
		bm.albedo_color = Color(0.42, 0.26, 0.14)
		bm.roughness = 0.88
		bark_mat = bm
	
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.24, 0.66, 0.17)
	leaf_mat.roughness = 0.80
	
	var base_pos: Vector3 = node.global_position
	var sc: float = node.scale.x
	
	for i: int in range(branch_count):
		var br := Node3D.new()
		br.name = "FallenBranch_" + str(i)
		trees_container.add_child(br)
		
		var b_len: float = randf_range(0.85, 1.35) * sc
		var main_mi := MeshInstance3D.new()
		var main_cyl := CylinderMesh.new()
		main_cyl.top_radius = 0.022 * sc
		main_cyl.bottom_radius = 0.052 * sc
		main_cyl.height = b_len
		main_cyl.radial_segments = 8
		main_cyl.material = bark_mat
		main_mi.mesh = main_cyl
		main_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		br.add_child(main_mi)
		
		# 2 forked sub-twigs + small leaf clusters on each falling branch
		for side_s: float in [-1.0, 1.0]:
			var twig_mi := MeshInstance3D.new()
			var t_cyl := CylinderMesh.new()
			t_cyl.top_radius = 0.012 * sc
			t_cyl.bottom_radius = 0.024 * sc
			t_cyl.height = b_len * 0.46
			t_cyl.radial_segments = 6
			t_cyl.material = bark_mat
			twig_mi.mesh = t_cyl
			twig_mi.position = Vector3(side_s * 0.14 * sc, 0.0, b_len * 0.12 * side_s)
			twig_mi.rotation_degrees = Vector3(72.0, side_s * 38.0, 0.0)
			br.add_child(twig_mi)
			
			var leaf_mi := MeshInstance3D.new()
			var l_sph := SphereMesh.new()
			l_sph.radius = 0.18 * sc
			l_sph.height = 0.24 * sc
			l_sph.radial_segments = 8
			l_sph.rings = 6
			l_sph.material = leaf_mat
			leaf_mi.mesh = l_sph
			leaf_mi.position = Vector3(side_s * 0.24 * sc, 0.04 * sc, b_len * 0.26 * side_s)
			br.add_child(leaf_mi)
		
		var out_mi := MeshInstance3D.new()
		out_mi.name = "BranchWhiteOutline"
		var out_cyl := CylinderMesh.new()
		out_cyl.top_radius = 0.045 * sc
		out_cyl.bottom_radius = 0.075 * sc
		out_cyl.height = b_len + 0.06
		out_cyl.radial_segments = 8
		var out_mat := StandardMaterial3D.new()
		out_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		out_mat.cull_mode = BaseMaterial3D.CULL_FRONT
		out_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		out_cyl.material = out_mat
		out_mi.mesh = out_cyl
		out_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		out_mi.visible = false
		br.add_child(out_mi)
		
		var ang: float = float(i) * TAU / float(branch_count) + randf_range(-0.25, 0.25)
		var rad_off: float = randf_range(0.65, 1.45) * sc
		var start_h: float = randf_range(2.4, 4.1) * sc
		br.global_position = base_pos + Vector3(cos(ang) * rad_off, start_h, sin(ang) * rad_off) + fall_dir * randf_range(0.4, 1.8)
		br.rotation_degrees = Vector3(randf_range(-35, 35), randf_range(0, 360), randf_range(-35, 35))
		
		var out_vel := Vector3(cos(ang), 0.0, sin(ang)) * randf_range(1.1, 2.4) + fall_dir * randf_range(1.2, 2.8)
		out_vel.y = randf_range(0.6, 2.2)
		_falling_branches.append({
			"node": br,
			"outline_mesh": out_mi,
			"vel": out_vel,
			"rot_vel": Vector3(randf_range(-220, 220), randf_range(-180, 180), randf_range(-220, 220)),
			"bounces": 0,
			"landed": false,
			"picked_up": false,
		})

func _spawn_initial_ground_branches() -> void:
	# Spawn a few fallen branches near the sawing stump so the player can collect & trim branches right away too!
	if _saw_stump_node == null:
		return
	var stump_w: Vector3 = _saw_stump_node.global_position
	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.42, 0.26, 0.14)
	bark_mat.roughness = 0.88
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.24, 0.66, 0.17)
	leaf_mat.roughness = 0.80
	
	var offsets: Array[Vector3] = [
		Vector3(-1.35, 0.07, -0.55),
		Vector3(-1.65, 0.07, 0.35),
		Vector3(-1.15, 0.07, 0.95),
	]
	for i: int in range(offsets.size()):
		var br := Node3D.new()
		br.name = "InitialGroundBranch_" + str(i)
		trees_container.add_child(br)
		br.global_position = stump_w + offsets[i]
		br.rotation_degrees = Vector3(0.0, float(i) * 48.0 - 25.0, 0.0)
		var b_len: float = 1.15
		
		var main_mi := MeshInstance3D.new()
		var main_cyl := CylinderMesh.new()
		main_cyl.top_radius = 0.026
		main_cyl.bottom_radius = 0.052
		main_cyl.height = b_len
		main_cyl.radial_segments = 8
		main_cyl.material = bark_mat
		main_mi.mesh = main_cyl
		main_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		br.add_child(main_mi)
		
		for side_s: float in [-1.0, 1.0]:
			var twig_mi := MeshInstance3D.new()
			var t_cyl := CylinderMesh.new()
			t_cyl.top_radius = 0.012
			t_cyl.bottom_radius = 0.024
			t_cyl.height = 0.50
			t_cyl.radial_segments = 6
			t_cyl.material = bark_mat
			twig_mi.mesh = t_cyl
			twig_mi.position = Vector3(side_s * 0.14, 0.0, 0.14 * side_s)
			twig_mi.rotation_degrees = Vector3(72.0, side_s * 38.0, 0.0)
			br.add_child(twig_mi)
			
			var leaf_mi := MeshInstance3D.new()
			var l_sph := SphereMesh.new()
			l_sph.radius = 0.17
			l_sph.height = 0.22
			l_sph.material = leaf_mat
			leaf_mi.mesh = l_sph
			leaf_mi.position = Vector3(side_s * 0.24, 0.04, 0.28 * side_s)
			br.add_child(leaf_mi)
		
		var out_mi := MeshInstance3D.new()
		out_mi.name = "BranchWhiteOutline"
		var out_cyl := CylinderMesh.new()
		out_cyl.top_radius = 0.048
		out_cyl.bottom_radius = 0.075
		out_cyl.height = b_len + 0.06
		out_cyl.radial_segments = 8
		var out_mat := StandardMaterial3D.new()
		out_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		out_mat.cull_mode = BaseMaterial3D.CULL_FRONT
		out_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		out_cyl.material = out_mat
		out_mi.mesh = out_cyl
		out_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		out_mi.visible = false
		br.add_child(out_mi)
		
		_falling_branches.append({
			"node": br,
			"outline_mesh": out_mi,
			"vel": Vector3.ZERO,
			"rot_vel": Vector3.ZERO,
			"bounces": 1,
			"landed": true,
			"picked_up": false,
		})

func _get_active_carried_type() -> String:
	if _carried_log_count > 0:
		return "raw_log"
	if _carried_giant_raw_count > 0:
		return "giant_raw_log"
	if _carried_peeled_count > 0:
		return "peeled_log"
	if _carried_giant_peeled_count > 0:
		return "giant_peeled_log"
	if _carried_plank_count > 0:
		return "plank"
	if _carried_raw_branch_count > 0:
		return "raw_branch"
	if _carried_clean_pole_count > 0:
		return "clean_pole"
	if _carried_red_pole_count > 0:
		return "red_pole"
	if _carried_tunduk_count > 0:
		return "tunduk"
	if _carried_painted_tunduk_count > 0:
		return "painted_tunduk"
	if _carried_wool_count > 0:
		return "wool"
	if _carried_felt_count > 0:
		return "felt"
	if _carried_patterned_felt_count > 0:
		return "patterned_felt"
	if _carried_multicolor_felt_count > 0:
		return "multicolor_felt"
	if _carried_raw_reed_count > 0:
		return "raw_reed"
	if _carried_clean_reed_count > 0:
		return "clean_reed"
	return ""

func _can_pickup_carried_type(target_type: String) -> bool:
	# Player cannot hold more than (3 + grip upgrade bonus) wool in hands at a time!
	var max_wool_cap: int = 3 + (_grip_level - 1)
	if target_type == "wool" and _carried_wool_count >= max_wool_cap:
		return false
	var cur: String = _get_active_carried_type()
	return cur == "" or cur == target_type

func _pickup_fallen_branch(b: Dictionary) -> void:
	if b.is_empty() or bool(b.get("picked_up", false)):
		return
	# Cannot pick up branches if hands are already holding another item type (e.g. raw log or peeled log)!
	if not _can_pickup_carried_type("raw_branch"):
		return
	b["picked_up"] = true
	if is_instance_valid(b.get("node")):
		var n: Node3D = b["node"]
		b["node"] = null
		b["outline_mesh"] = null
		n.queue_free()
	_falling_branches.erase(b)
	_hovered_branch = {}
	_carried_raw_branch_count += 1
	_rebuild_carried_logs_visual()
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)

func _update_falling_branches(delta: float) -> void:
	for i: int in range(_falling_branches.size() - 1, -1, -1):
		var b: Dictionary = _falling_branches[i]
		if not is_instance_valid(b.get("node")):
			_falling_branches.remove_at(i)
			continue
		if bool(b["landed"]):
			continue
		var br_node: Node3D = b["node"]
		var vel: Vector3 = b["vel"]
		vel.y -= 9.8 * delta
		b["vel"] = vel
		br_node.global_position += vel * delta
		br_node.rotation_degrees += (b["rot_vel"] as Vector3) * delta
		
		if br_node.global_position.y <= 0.09:
			if int(b["bounces"]) == 0 and absf(vel.y) > 1.4:
				br_node.global_position.y = 0.09
				vel.y = absf(vel.y) * 0.26
				vel.x *= 0.45
				vel.z *= 0.45
				b["vel"] = vel
				b["bounces"] = 1
			else:
				br_node.global_position.y = 0.07
				br_node.rotation_degrees = Vector3(randf_range(-8, 8), br_node.rotation_degrees.y, randf_range(-8, 8))
				b["landed"] = true

func _spawn_tree_stump(node: Node3D, tree: Dictionary) -> void:
	var stump := Node3D.new()
	stump.name = "TreeStump"
	trees_container.add_child(stump)
	stump.global_position = node.global_position
	stump.rotation = node.rotation
	stump.scale = node.scale
	
	var r_bot: float = float(tree.get("orig_r_bot", 0.42))
	var bark_mat: Material = tree.get("orig_bark_mat") as Material
	var stump_h: float = 0.72
	
	# Outer bark cylinder of the stump
	var base_mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.bottom_radius = r_bot * 1.06
	cyl.top_radius = r_bot * 0.95
	cyl.height = stump_h
	cyl.radial_segments = 14
	cyl.material = bark_mat
	base_mi.mesh = cyl
	base_mi.position = Vector3(0.0, stump_h * 0.5, 0.0)
	stump.add_child(base_mi)
	
	# Fresh light-tan cut wood top surface + heartwood ring
	var inner_mat := StandardMaterial3D.new()
	inner_mat.albedo_color = Color(0.92, 0.74, 0.46)
	inner_mat.roughness = 0.76
	
	var top_mi := MeshInstance3D.new()
	var top_cyl := CylinderMesh.new()
	top_cyl.top_radius = r_bot * 0.89
	top_cyl.bottom_radius = r_bot * 0.89
	top_cyl.height = 0.025
	top_cyl.radial_segments = 14
	top_cyl.material = inner_mat
	top_mi.mesh = top_cyl
	top_mi.position = Vector3(0.0, stump_h + 0.005, 0.0)
	stump.add_child(top_mi)
	
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.76, 0.55, 0.30)
	ring_mat.roughness = 0.80
	var ring_mi := MeshInstance3D.new()
	var ring_cyl := CylinderMesh.new()
	ring_cyl.top_radius = r_bot * 0.48
	ring_cyl.bottom_radius = r_bot * 0.48
	ring_cyl.height = 0.03
	ring_cyl.radial_segments = 12
	ring_cyl.material = ring_mat
	ring_mi.mesh = ring_cyl
	ring_mi.position = Vector3(0.0, stump_h + 0.008, 0.0)
	stump.add_child(ring_mi)
	
	_add_cylinder_collider(stump, Vector3.ZERO, r_bot * node.scale.x * 0.95, stump_h, false)

func _strip_leaves_and_prepare_log(node: Node3D, tree: Dictionary = {}) -> MeshInstance3D:
	var trunk_mi: MeshInstance3D = null
	var all_mi: Array[MeshInstance3D] = []
	_collect_meshes(node, all_mi)
	for mi: MeshInstance3D in all_mi:
		if mi.name == "Trunk":
			trunk_mi = mi
		else:
			# Hide all leaves, canopy spheres, pine cones, and branches so only the bare log falls!
			mi.visible = false
	
	var orig_h: float = float(tree.get("orig_trunk_h", 3.2))
	var stump_h: float = 0.72
	var log_h: float = maxf(1.6, orig_h - stump_h)
	var r_top: float = float(tree.get("orig_r_top", 0.30))
	var r_bot: float = lerpf(float(tree.get("orig_r_bot", 0.44)), r_top, stump_h / maxf(0.1, orig_h))
	var bark_mat: Material = tree.get("orig_bark_mat") as Material
	
	if trunk_mi != null:
		var clean_cyl := CylinderMesh.new()
		clean_cyl.top_radius = r_top
		clean_cyl.bottom_radius = r_bot
		clean_cyl.height = log_h
		clean_cyl.radial_segments = 14
		clean_cyl.material = bark_mat
		trunk_mi.mesh = clean_cyl
		trunk_mi.position = Vector3(0.0, log_h * 0.5, 0.0)
	
	# Create inverted-hull white edge outline around the trunk (hidden until mouse points at it)
	var outline_mi := MeshInstance3D.new()
	outline_mi.name = "LogWhiteOutline"
	var out_cyl := CylinderMesh.new()
	out_cyl.top_radius = r_top + 0.055
	out_cyl.bottom_radius = r_bot + 0.055
	out_cyl.height = log_h + 0.08
	out_cyl.radial_segments = 14
	var out_mat := StandardMaterial3D.new()
	out_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	out_mat.cull_mode = BaseMaterial3D.CULL_FRONT
	out_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	out_cyl.material = out_mat
	outline_mi.mesh = out_cyl
	outline_mi.position = Vector3(0.0, log_h * 0.5, 0.0)
	outline_mi.visible = false
	node.add_child(outline_mi)
	tree_log_caps(node, outline_mi.position, r_top, r_bot, log_h)
	return outline_mi

func tree_log_caps(node: Node3D, trunk_pos: Vector3, r_top: float, r_bot: float, h: float) -> void:
	var inner_mat := StandardMaterial3D.new()
	inner_mat.albedo_color = Color(0.88, 0.72, 0.45)
	inner_mat.roughness = 0.78
	
	var top_cap := MeshInstance3D.new()
	var tc_mesh := CylinderMesh.new()
	tc_mesh.top_radius = r_top * 0.86
	tc_mesh.bottom_radius = r_top * 0.86
	tc_mesh.height = 0.02
	tc_mesh.material = inner_mat
	top_cap.mesh = tc_mesh
	top_cap.position = trunk_pos + Vector3(0.0, h * 0.5, 0.0)
	node.add_child(top_cap)
	
	var bot_cap := MeshInstance3D.new()
	var bc_mesh := CylinderMesh.new()
	bc_mesh.top_radius = r_bot * 0.86
	bc_mesh.bottom_radius = r_bot * 0.86
	bc_mesh.height = 0.02
	bc_mesh.material = inner_mat
	bot_cap.mesh = bc_mesh
	bot_cap.position = trunk_pos - Vector3(0.0, h * 0.5, 0.0)
	node.add_child(bot_cap)

func _split_fallen_tree_into_logs(tree: Dictionary) -> void:
	if not is_instance_valid(tree.get("node")):
		return
	var node: Node3D = tree["node"]
	var orig_h: float = float(tree.get("orig_trunk_h", 3.2))
	var stump_h: float = 0.72
	var log_h: float = maxf(1.8, orig_h - stump_h)
	var sc: float = node.scale.x
	# 3 or 4 parts depending on the tree's size!
	var part_count: int = 4 if (sc >= 1.15 or orig_h * sc >= 3.45) else 3
	
	var r_top_all: float = float(tree.get("orig_r_top", 0.30))
	var r_bot_all: float = lerpf(float(tree.get("orig_r_bot", 0.44)), r_top_all, stump_h / maxf(0.1, orig_h))
	var bark_mat: Material = tree.get("orig_bark_mat") as Material
	
	var gap: float = 0.18
	var piece_h: float = (log_h - gap * float(part_count - 1)) / float(part_count)
	var basis_fallen: Basis = node.global_transform.basis
	var start_origin: Vector3 = node.global_position
	var log_dir: Vector3 = basis_fallen.y.normalized()
	
	for i: int in range(part_count):
		var t0: float = float(i) / float(part_count)
		var t1: float = float(i + 1) / float(part_count)
		var rp_bot: float = lerpf(r_bot_all, r_top_all, t0)
		var rp_top: float = lerpf(r_bot_all, r_top_all, t1)
		var offset_along: float = float(i) * (piece_h + gap) * sc
		var piece_pos: Vector3 = start_origin + log_dir * offset_along
		
		var piece_node := Node3D.new()
		piece_node.name = "FallenLogPiece_" + str(i)
		trees_container.add_child(piece_node)
		piece_node.global_transform = Transform3D(basis_fallen, piece_pos)
		
		var trunk_mi := MeshInstance3D.new()
		trunk_mi.name = "Trunk"
		var cyl := CylinderMesh.new()
		cyl.bottom_radius = rp_bot
		cyl.top_radius = rp_top
		cyl.height = piece_h
		cyl.radial_segments = 14
		cyl.material = bark_mat
		trunk_mi.mesh = cyl
		trunk_mi.position = Vector3(0.0, piece_h * 0.5, 0.0)
		piece_node.add_child(trunk_mi)
		
		var outline_mi := MeshInstance3D.new()
		outline_mi.name = "LogWhiteOutline"
		var out_cyl := CylinderMesh.new()
		out_cyl.bottom_radius = rp_bot + 0.05
		out_cyl.top_radius = rp_top + 0.05
		out_cyl.height = piece_h + 0.06
		out_cyl.radial_segments = 14
		var out_mat := StandardMaterial3D.new()
		out_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		out_mat.cull_mode = BaseMaterial3D.CULL_FRONT
		out_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
		out_cyl.material = out_mat
		outline_mi.mesh = out_cyl
		outline_mi.position = Vector3(0.0, piece_h * 0.5, 0.0)
		outline_mi.visible = false
		piece_node.add_child(outline_mi)
		
		tree_log_caps(piece_node, outline_mi.position, rp_top, rp_bot, piece_h)
		if i > 0:
			_spawn_wood_chips(piece_pos, Vector3.UP)
		
		_trees.append({
			"node": piece_node,
			"hp": 0,
			"max_hp": 1,
			"phase": 0.0,
			"bar": null,
			"falling": true,
			"fall_t": 1.0,
			"landed": true,
			"is_log_piece": true,
			"piece_len": piece_h,
			"fall_axis": tree["fall_axis"],
			"base_basis": basis_fallen,
			"base_origin": piece_pos,
			"collider": null,
			"hits": 0,
			"trunk_r": rp_bot,
			"picked_up": false,
			"outline_mesh": outline_mi,
		})
	
	tree["picked_up"] = true
	tree["node"] = null
	tree["outline_mesh"] = null
	node.queue_free()
	_trees.erase(tree)

func _setup_carried_logs_holder() -> void:
	_carried_logs_holder = Node3D.new()
	_carried_logs_holder.name = "CarriedLogsHolder"
	_carried_logs_holder.position = Vector3(0.0, -0.42, -0.76)
	_carried_logs_holder.visible = false
	camera.add_child(_carried_logs_holder)
	
	# First-person Left & Right Arms (green plaid sleeves + dark work gloves cradling the logs, matching photo!)
	var sleeve_mat := StandardMaterial3D.new()
	sleeve_mat.albedo_color = Color(0.14, 0.34, 0.20)
	sleeve_mat.roughness = 0.86
	
	var cuff_mat := StandardMaterial3D.new()
	cuff_mat.albedo_color = Color(0.10, 0.24, 0.15)
	cuff_mat.roughness = 0.88
	
	var glove_mat := StandardMaterial3D.new()
	glove_mat.albedo_color = Color(0.16, 0.17, 0.19)
	glove_mat.roughness = 0.78
	
	for sx: float in [-1.0, 1.0]:
		var arm_root := Node3D.new()
		arm_root.name = "LeftArm" if sx < 0.0 else "RightArm"
		arm_root.position = Vector3(sx * 0.31, -0.14, 0.16)
		arm_root.rotation_degrees = Vector3(58.0, sx * -22.0, sx * -18.0)
		_carried_logs_holder.add_child(arm_root)
		
		var forearm_mi := MeshInstance3D.new()
		var fa_cyl := CylinderMesh.new()
		fa_cyl.top_radius = 0.068
		fa_cyl.bottom_radius = 0.082
		fa_cyl.height = 0.46
		fa_cyl.radial_segments = 12
		fa_cyl.material = sleeve_mat
		forearm_mi.mesh = fa_cyl
		arm_root.add_child(forearm_mi)
		
		var cuff_mi := MeshInstance3D.new()
		var cf_cyl := CylinderMesh.new()
		cf_cyl.top_radius = 0.072
		cf_cyl.bottom_radius = 0.072
		cf_cyl.height = 0.06
		cf_cyl.radial_segments = 12
		cf_cyl.material = cuff_mat
		cuff_mi.mesh = cf_cyl
		cuff_mi.position = Vector3(0.0, 0.21, 0.0)
		arm_root.add_child(cuff_mi)
		
		# Gloved hand cupped upward under the logs
		var palm_mi := MeshInstance3D.new()
		var palm_box := BoxMesh.new()
		palm_box.size = Vector3(0.11, 0.13, 0.08)
		palm_box.material = glove_mat
		palm_mi.mesh = palm_box
		palm_mi.position = Vector3(0.0, 0.29, -0.02)
		palm_mi.rotation_degrees = Vector3(-28.0, 0.0, 0.0)
		arm_root.add_child(palm_mi)
		
		var fingers_mi := MeshInstance3D.new()
		var f_box := BoxMesh.new()
		f_box.size = Vector3(0.105, 0.10, 0.055)
		f_box.material = glove_mat
		fingers_mi.mesh = f_box
		fingers_mi.position = Vector3(0.0, 0.36, -0.08)
		fingers_mi.rotation_degrees = Vector3(-68.0, 0.0, 0.0)
		arm_root.add_child(fingers_mi)
	
	_carried_logs_stack = Node3D.new()
	_carried_logs_stack.name = "CarriedLogsStack"
	_carried_logs_holder.add_child(_carried_logs_stack)

func _rebuild_carried_logs_visual() -> void:
	if _carried_logs_stack == null:
		return
	for ch: Node in _carried_logs_stack.get_children():
		ch.queue_free()
	
	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.45, 0.27, 0.13)
	bark_mat.roughness = 0.88
	
	var split_wood_mat := StandardMaterial3D.new()
	split_wood_mat.albedo_color = Color(0.90, 0.72, 0.44)
	split_wood_mat.roughness = 0.78
	
	var peeled_wood_mat := StandardMaterial3D.new()
	peeled_wood_mat.albedo_color = Color(0.95, 0.81, 0.53)
	peeled_wood_mat.roughness = 0.70
	
	var red_pole_mat := StandardMaterial3D.new()
	red_pole_mat.albedo_color = Color(0.88, 0.14, 0.12)
	red_pole_mat.roughness = 0.55
	
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.24, 0.68, 0.18)
	leaf_mat.roughness = 0.80
	
	var slots_offsets: Array[Dictionary] = [
		{"pos": Vector3(0.0, 0.02, -0.02), "rot": Vector3(6.0, 8.0, 88.0)},
		{"pos": Vector3(0.02, 0.13, 0.05), "rot": Vector3(-5.0, -6.0, 92.0)},
		{"pos": Vector3(-0.03, 0.16, -0.09), "rot": Vector3(8.0, 12.0, 86.0)},
		{"pos": Vector3(0.01, 0.25, -0.01), "rot": Vector3(-4.0, 5.0, 90.0)},
	]
	var item_types: Array[String] = []
	for _i in range(_carried_log_count): item_types.append("raw_log")
	for _i in range(_carried_giant_raw_count): item_types.append("giant_raw_log")
	for _i in range(_carried_peeled_count): item_types.append("peeled_log")
	for _i in range(_carried_giant_peeled_count): item_types.append("giant_peeled_log")
	for _i in range(_carried_plank_count): item_types.append("plank")
	for _i in range(_carried_raw_branch_count): item_types.append("raw_branch")
	for _i in range(_carried_clean_pole_count): item_types.append("clean_pole")
	for _i in range(_carried_red_pole_count): item_types.append("red_pole")
	for _i in range(_carried_tunduk_count): item_types.append("tunduk")
	for _i in range(_carried_painted_tunduk_count): item_types.append("painted_tunduk")
	for _i in range(_carried_wool_count): item_types.append("wool")
	for _i in range(_carried_felt_count): item_types.append("felt")
	for _i in range(_carried_patterned_felt_count): item_types.append("patterned_felt")
	for _i in range(_carried_multicolor_felt_count): item_types.append("multicolor_felt")
	for _i in range(_carried_raw_reed_count): item_types.append("raw_reed")
	for _i in range(_carried_clean_reed_count): item_types.append("clean_reed")
	
	if hotbar_ui != null:
		hotbar_ui.sync_player_carried_items(_carried_log_count + _carried_giant_raw_count, _carried_peeled_count + _carried_giant_peeled_count, _carried_plank_count, _carried_raw_branch_count, _carried_clean_pole_count, _carried_red_pole_count, _carried_wool_count, _carried_felt_count, _carried_raw_reed_count, _carried_clean_reed_count, _carried_patterned_felt_count, _carried_multicolor_felt_count)
	
	var show_count: int = mini(item_types.size(), slots_offsets.size())
	for i: int in range(show_count):
		var kind: String = item_types[i]
		var slot: Dictionary = slots_offsets[i]
		var log_piece := Node3D.new()
		log_piece.position = slot["pos"] as Vector3
		log_piece.rotation_degrees = slot["rot"] as Vector3
		_carried_logs_stack.add_child(log_piece)
		
		if kind == "raw_reed" or kind == "clean_reed":
			var reed_mat := StandardMaterial3D.new()
			reed_mat.albedo_color = Color(0.86, 0.75, 0.42)
			reed_mat.roughness = 0.76
			for r_off: float in [-0.04, 0.0, 0.04]:
				var rm := MeshInstance3D.new()
				var rc := CylinderMesh.new()
				rc.top_radius = 0.015
				rc.bottom_radius = 0.018
				rc.height = 0.88
				rc.material = reed_mat
				rm.mesh = rc
				rm.position = Vector3(0.0, 0.0, r_off)
				log_piece.add_child(rm)
				if kind == "raw_reed":
					var rl_mi := MeshInstance3D.new()
					var rl_box := BoxMesh.new()
					rl_box.size = Vector3(0.18, 0.02, 0.04)
					rl_box.material = leaf_mat
					rl_mi.mesh = rl_box
					rl_mi.position = Vector3(0.08, 0.12, r_off)
					rl_mi.rotation_degrees = Vector3(0, 0, -28)
					log_piece.add_child(rl_mi)
			continue
		elif kind == "felt" or kind == "patterned_felt" or kind == "multicolor_felt":
			var felt_mat := StandardMaterial3D.new()
			if kind == "patterned_felt":
				var wb_tex: Texture2D = _get_white_wall_pattern_tex()
				felt_mat.albedo_texture = wb_tex
				felt_mat.albedo_color = Color(1.0, 1.0, 1.0)
				felt_mat.emission_enabled = true
				felt_mat.emission = Color(0.0, 0.0, 0.0)
				felt_mat.emission_texture = wb_tex
				felt_mat.emission_energy_multiplier = 0.22
			elif kind == "multicolor_felt":
				felt_mat.albedo_texture = KAZAKH_CARPET_TEX
				felt_mat.albedo_color = Color(1.0, 1.0, 1.0)
			else:
				var sw_tex: Texture2D = _make_snow_white_felt_tex()
				felt_mat.albedo_texture = sw_tex
				felt_mat.albedo_color = Color(1.0, 1.0, 1.0)
				felt_mat.emission_enabled = true
				felt_mat.emission = Color(0.0, 0.0, 0.0)
				felt_mat.emission_texture = sw_tex
				felt_mat.emission_energy_multiplier = 0.22
			felt_mat.roughness = 0.82
			var f_mi := MeshInstance3D.new()
			var f_cyl := CylinderMesh.new()
			f_cyl.top_radius = 0.14
			f_cyl.bottom_radius = 0.14
			f_cyl.height = 0.86
			f_cyl.radial_segments = 14
			f_cyl.material = felt_mat
			f_mi.mesh = f_cyl
			log_piece.add_child(f_mi)
			if kind == "patterned_felt" or kind == "multicolor_felt":
				var stripe_cols: Array = [Color(0.10, 0.10, 0.12), Color(0.95, 0.93, 0.86), Color(0.10, 0.10, 0.12)] if kind == "patterned_felt" else [Color(0.84, 0.16, 0.14), Color(0.98, 0.82, 0.18), Color(0.16, 0.44, 0.92)]
				for st_i: int in range(3):
					var band_mat := StandardMaterial3D.new()
					band_mat.albedo_color = stripe_cols[st_i] as Color
					band_mat.roughness = 0.75
					var b_mi := MeshInstance3D.new()
					var b_cyl := CylinderMesh.new()
					b_cyl.top_radius = 0.146
					b_cyl.bottom_radius = 0.146
					b_cyl.height = 0.11
					b_cyl.radial_segments = 14
					b_cyl.material = band_mat
					b_mi.mesh = b_cyl
					b_mi.position = Vector3(0.0, -0.24 + float(st_i) * 0.24, 0.0)
					log_piece.add_child(b_mi)
			continue
		elif kind == "wool":
			var wool_mat := StandardMaterial3D.new()
			wool_mat.albedo_color = Color(0.97, 0.96, 0.92)
			wool_mat.roughness = 0.95
			for w_off: Vector3 in [Vector3(0, 0, 0), Vector3(-0.08, 0.06, 0.04), Vector3(0.08, -0.05, -0.03), Vector3(0.02, 0.11, -0.02)]:
				var wm := MeshInstance3D.new()
				var ws := SphereMesh.new()
				ws.radius = 0.13
				ws.height = 0.22
				ws.radial_segments = 10
				ws.rings = 7
				ws.material = wool_mat
				wm.mesh = ws
				wm.position = w_off
				log_piece.add_child(wm)
			continue
		elif kind == "tunduk" or kind == "painted_tunduk":
			var t_mat := StandardMaterial3D.new()
			t_mat.albedo_color = _tunduk_paint_color if kind == "painted_tunduk" else Color(0.93, 0.78, 0.50)
			t_mat.roughness = 0.58
			var t_mi := MeshInstance3D.new()
			var t_tor := TorusMesh.new()
			t_tor.inner_radius = 0.24
			t_tor.outer_radius = 0.30
			t_tor.rings = 24
			t_tor.ring_segments = 12
			t_tor.material = t_mat
			t_mi.mesh = t_tor
			t_mi.rotation_degrees = Vector3(65.0, 0.0, 0.0)
			log_piece.add_child(t_mi)
			for bar_ang: float in [0.0, PI * 0.5]:
				var cb_mi := MeshInstance3D.new()
				var cb_box := BoxMesh.new()
				cb_box.size = Vector3(0.025, 0.025, 0.50)
				cb_box.material = t_mat
				cb_mi.mesh = cb_box
				cb_mi.rotation = Vector3(deg_to_rad(65.0), bar_ang, 0.0)
				log_piece.add_child(cb_mi)
			continue
		elif kind == "giant_raw_log" or kind == "giant_peeled_log":
			# The Tunduk log held in hands is MUCH LONGER (1.48m vs 0.64m) than regular logs!
			var g_mi := MeshInstance3D.new()
			var g_cyl := CylinderMesh.new()
			g_cyl.top_radius = 0.105
			g_cyl.bottom_radius = 0.115
			g_cyl.height = 1.48
			g_cyl.radial_segments = 12
			g_cyl.material = peeled_wood_mat if kind == "giant_peeled_log" else bark_mat
			g_mi.mesh = g_cyl
			log_piece.add_child(g_mi)
			continue
		elif kind == "plank":
			var plank_mi := MeshInstance3D.new()
			var p_box := BoxMesh.new()
			p_box.size = Vector3(0.16, 0.68, 0.11)
			p_box.material = peeled_wood_mat
			plank_mi.mesh = p_box
			log_piece.add_child(plank_mi)
			continue
		elif kind == "raw_branch" or kind == "clean_pole" or kind == "red_pole":
			var pole_mi := MeshInstance3D.new()
			var p_cyl := CylinderMesh.new()
			p_cyl.top_radius = 0.038
			p_cyl.bottom_radius = 0.048
			p_cyl.height = 0.82
			p_cyl.radial_segments = 10
			p_cyl.material = red_pole_mat if kind == "red_pole" else (peeled_wood_mat if kind == "clean_pole" else bark_mat)
			pole_mi.mesh = p_cyl
			log_piece.add_child(pole_mi)
			if kind == "raw_branch":
				for side_s: float in [-1.0, 1.0]:
					var tw_mi := MeshInstance3D.new()
					var tw_cyl := CylinderMesh.new()
					tw_cyl.top_radius = 0.012
					tw_cyl.bottom_radius = 0.022
					tw_cyl.height = 0.28
					tw_cyl.material = bark_mat
					tw_mi.mesh = tw_cyl
					tw_mi.position = Vector3(side_s * 0.09, side_s * 0.12, 0.0)
					tw_mi.rotation_degrees = Vector3(0.0, 0.0, side_s * -45.0)
					log_piece.add_child(tw_mi)
					var lf_mi := MeshInstance3D.new()
					var lf_sph := SphereMesh.new()
					lf_sph.radius = 0.09
					lf_sph.height = 0.14
					lf_sph.material = leaf_mat
					lf_mi.mesh = lf_sph
					lf_mi.position = Vector3(side_s * 0.17, side_s * 0.20, 0.0)
					log_piece.add_child(lf_mi)
			continue
		
		var cyl_mi := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.095
		cyl.bottom_radius = 0.105
		cyl.height = 0.64
		cyl.radial_segments = 10
		cyl.material = peeled_wood_mat if kind == "peeled_log" else bark_mat
		cyl_mi.mesh = cyl
		log_piece.add_child(cyl_mi)
		
		# Light-tan split wood facet on top + both cut ends (matching the firewood bundle photo!)
		var split_mi := MeshInstance3D.new()
		var split_box := BoxMesh.new()
		split_box.size = Vector3(0.13, 0.63, 0.06)
		split_box.material = split_wood_mat
		split_mi.mesh = split_box
		split_mi.position = Vector3(0.0, 0.0, 0.065)
		log_piece.add_child(split_mi)
		
		for sy_end: float in [-1.0, 1.0]:
			var cap_mi := MeshInstance3D.new()
			var cap_cyl := CylinderMesh.new()
			cap_cyl.top_radius = 0.088
			cap_cyl.bottom_radius = 0.088
			cap_cyl.height = 0.015
			cap_cyl.radial_segments = 10
			cap_cyl.material = split_wood_mat
			cap_mi.mesh = cap_cyl
			cap_mi.position = Vector3(0.0, sy_end * 0.32, 0.0)
			log_piece.add_child(cap_mi)

func _setup_mill_work_nodes() -> void:
	if mill_container == null:
		return
	_mill_work_log = Node3D.new()
	_mill_work_log.name = "MillWorkLog"
	_mill_work_log.position = Vector3(0.0, 0.36, 0.0)
	_mill_work_log.visible = false
	mill_container.add_child(_mill_work_log)
	
	var peeled_mat := StandardMaterial3D.new()
	peeled_mat.albedo_color = Color(0.93, 0.78, 0.50)
	peeled_mat.roughness = 0.72
	
	var core_mi := MeshInstance3D.new()
	core_mi.name = "PeeledCore"
	var core_cyl := CylinderMesh.new()
	core_cyl.top_radius = 0.165
	core_cyl.bottom_radius = 0.165
	core_cyl.height = 3.10
	core_cyl.radial_segments = 14
	core_cyl.material = peeled_mat
	core_mi.mesh = core_cyl
	core_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_mill_work_log.add_child(core_mi)
	
	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.44, 0.26, 0.12)
	bark_mat.roughness = 0.88
	
	_mill_bark_shell = MeshInstance3D.new()
	_mill_bark_shell.name = "BarkShell"
	var shell_cyl := CylinderMesh.new()
	shell_cyl.top_radius = 0.185
	shell_cyl.bottom_radius = 0.185
	shell_cyl.height = 3.12
	shell_cyl.radial_segments = 14
	shell_cyl.material = bark_mat
	_mill_bark_shell.mesh = shell_cyl
	_mill_bark_shell.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_mill_work_log.add_child(_mill_bark_shell)
	
	_mill_peeled_stack = Node3D.new()
	_mill_peeled_stack.name = "MillPeeledStack"
	_mill_peeled_stack.position = Vector3(-1.35, 0.0, -0.45)
	mill_container.add_child(_mill_peeled_stack)
	
	_mill_timer_sprite = Sprite3D.new()
	_mill_timer_sprite.name = "MillTimerBillboard"
	_mill_timer_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mill_timer_sprite.pixel_size = 0.0085
	_mill_timer_sprite.position = Vector3(0.0, 1.15, 0.0)
	_mill_timer_sprite.visible = false
	mill_container.add_child(_mill_timer_sprite)
	
	# 3D Stump with a Hand Saw placed right BEHIND the trough machine (at local z = -2.55)
	_saw_stump_node = Node3D.new()
	_saw_stump_node.name = "SawingStumpBehindMill"
	_saw_stump_node.position = Vector3(0.0, 0.0, -2.55)
	mill_container.add_child(_saw_stump_node)
	
	var stump_bark := StandardMaterial3D.new()
	stump_bark.albedo_color = Color(0.42, 0.25, 0.12)
	stump_bark.roughness = 0.88
	var stump_top_mat := StandardMaterial3D.new()
	stump_top_mat.albedo_color = Color(0.91, 0.74, 0.46)
	stump_top_mat.roughness = 0.75
	
	var s_base := MeshInstance3D.new()
	var s_cyl := CylinderMesh.new()
	s_cyl.bottom_radius = 0.50
	s_cyl.top_radius = 0.44
	s_cyl.height = 0.68
	s_cyl.radial_segments = 16
	s_cyl.material = stump_bark
	s_base.mesh = s_cyl
	s_base.position = Vector3(0.0, 0.34, 0.0)
	_saw_stump_node.add_child(s_base)
	
	var s_top := MeshInstance3D.new()
	var st_cyl := CylinderMesh.new()
	st_cyl.bottom_radius = 0.41
	st_cyl.top_radius = 0.41
	st_cyl.height = 0.025
	st_cyl.radial_segments = 16
	st_cyl.material = stump_top_mat
	s_top.mesh = st_cyl
	s_top.position = Vector3(0.0, 0.685, 0.0)
	_saw_stump_node.add_child(s_top)
	
	# 3D Hand Saw resting on top of the stump
	var saw_prop: Node3D = _build_3d_hand_saw_node()
	saw_prop.name = "StumpHandSaw"
	saw_prop.position = Vector3(0.05, 0.74, 0.0)
	saw_prop.rotation_degrees = Vector3(72.0, 25.0, -12.0)
	_saw_stump_node.add_child(saw_prop)
	
	var stump_world: Vector3 = _saw_stump_node.global_position
	_add_cylinder_collider(_saw_stump_node, Vector3.ZERO, 0.48, 0.72, false)
	_circle_obstacles.append({"pos": Vector2(stump_world.x, stump_world.z), "radius": 0.48})
	
	# 3D Tunduk Bending Table with Round Metal Ring placed right BEHIND the sawing stump (at local z = -4.75)
	_tunduk_table_node = _load_gltf_model(TUNDUK_TABLE_PATH)
	if _tunduk_table_node == null:
		_tunduk_table_node = Node3D.new()
	_tunduk_table_node.name = "TundukBendingTable"
	_tunduk_table_node.position = Vector3(0.0, 0.0, -4.75)
	mill_container.add_child(_tunduk_table_node)
	var tbl_w: Vector3 = _tunduk_table_node.global_position
	_add_box_collider(self, Vector3(tbl_w.x, 0.45, tbl_w.z), Vector3(2.38, 0.90, 1.34), mill_container.rotation_degrees.y, true)
	
	# Large Felt-Making Canvas (Большое полотно + 2 длинные деревянные палки сабау) placed 4.2m to the LEFT of the wooden tools!
	_setup_felt_making_canvas()
	_setup_first_person_beating_sticks()

func _setup_felt_making_canvas() -> void:
	if mill_container == null or _felt_canvas_node != null:
		return
	_felt_canvas_node = Node3D.new()
	_felt_canvas_node.name = "FeltMakingCanvas"
	# 4.2m further to the left (-X) of the wooden tools!
	_felt_canvas_node.position = Vector3(-4.2, 0.0, -1.6)
	mill_container.add_child(_felt_canvas_node)
	
	var canvas_mat := StandardMaterial3D.new()
	canvas_mat.albedo_color = Color(0.82, 0.73, 0.56)
	canvas_mat.roughness = 0.90
	
	var border_mat := StandardMaterial3D.new()
	border_mat.albedo_color = Color(0.58, 0.44, 0.28)
	border_mat.roughness = 0.88
	
	var stick_mat := StandardMaterial3D.new()
	stick_mat.albedo_color = Color(0.76, 0.56, 0.32)
	stick_mat.roughness = 0.72
	
	# Large flat canvas cloth / reed mat (3.4m x 2.5m) on the grass
	var cloth_mi := MeshInstance3D.new()
	cloth_mi.name = "LargeCanvasCloth"
	var c_box := BoxMesh.new()
	c_box.size = Vector3(3.4, 0.025, 2.5)
	c_box.material = canvas_mat
	cloth_mi.mesh = c_box
	cloth_mi.position = Vector3(0.0, 0.015, 0.0)
	_felt_canvas_node.add_child(cloth_mi)
	
	# 4 Wooden corner pegs holding the canvas corners
	for sx: float in [-1.62, 1.62]:
		for sz: float in [-1.18, 1.18]:
			var peg_mi := MeshInstance3D.new()
			var peg_cyl := CylinderMesh.new()
			peg_cyl.top_radius = 0.035
			peg_cyl.bottom_radius = 0.035
			peg_cyl.height = 0.18
			peg_cyl.material = border_mat
			peg_mi.mesh = peg_cyl
			peg_mi.position = Vector3(sx, 0.08, sz)
			_felt_canvas_node.add_child(peg_mi)
	
	# 2 Long Wooden Beating Sticks (сабау) resting on the edge of the canvas when not in use
	_felt_canvas_resting_sticks = Node3D.new()
	_felt_canvas_resting_sticks.name = "RestingBeatingSticks"
	_felt_canvas_node.add_child(_felt_canvas_resting_sticks)
	for st_i: int in range(2):
		var st_mi := MeshInstance3D.new()
		var st_cyl := CylinderMesh.new()
		st_cyl.top_radius = 0.022
		st_cyl.bottom_radius = 0.028
		st_cyl.height = 1.65
		st_cyl.material = stick_mat
		st_mi.mesh = st_cyl
		st_mi.position = Vector3(-1.35 + float(st_i) * 0.14, 0.045, 0.0)
		st_mi.rotation_degrees = Vector3(90.0, 8.0 - float(st_i) * 14.0, 0.0)
		_felt_canvas_resting_sticks.add_child(st_mi)
	
	# Holder for the 3 white sheep wool fleeces spread on the canvas
	_felt_canvas_wool_mound = Node3D.new()
	_felt_canvas_wool_mound.name = "CanvasWoolMound"
	_felt_canvas_node.add_child(_felt_canvas_wool_mound)
	
	# Compacted dense bright white Felt Sheet (Войлок) that forms as the wool is beaten for 10 seconds
	var felt_mat := StandardMaterial3D.new()
	felt_mat.albedo_color = Color(1.0, 0.99, 0.96)
	felt_mat.roughness = 0.72
	felt_mat.emission_enabled = true
	felt_mat.emission = Color(0.98, 0.97, 0.92)
	felt_mat.emission_energy_multiplier = 0.25
	_felt_canvas_sheet_mi = MeshInstance3D.new()
	_felt_canvas_sheet_mi.name = "CompactedFeltSheet"
	var f_box := BoxMesh.new()
	f_box.size = Vector3(2.45, 0.045, 1.75)
	f_box.material = felt_mat
	_felt_canvas_sheet_mi.mesh = f_box
	_felt_canvas_sheet_mi.position = Vector3(0.0, 0.045, 0.0)
	_felt_canvas_sheet_mi.visible = false
	_felt_canvas_node.add_child(_felt_canvas_sheet_mi)
	
	_felt_canvas_label = Label3D.new()
	_felt_canvas_label.name = "FeltCanvasLabel"
	_felt_canvas_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_felt_canvas_label.position = Vector3(0.0, 1.35, 0.0)
	_felt_canvas_label.font_size = 38
	_felt_canvas_label.outline_size = 10
	_felt_canvas_label.modulate = Color(1.0, 0.96, 0.82, 1.0)
	_felt_canvas_label.text = "1-е полотно (войлок): шерсть 0 / 3"
	_felt_canvas_node.add_child(_felt_canvas_label)
	
	# 2nd Canvas right next to the 1st Canvas for adding patterns / ornaments onto Felt!
	_setup_felt_pattern_canvas()

func _setup_felt_pattern_canvas() -> void:
	if mill_container == null or _pattern_canvas_node != null:
		return
	_pattern_canvas_node = Node3D.new()
	_pattern_canvas_node.name = "FeltPatternCanvas"
	# Placed right next to FeltMakingCanvas (-4.2, 0.0, -1.6) at (-4.2, 0.0, -4.7)
	_pattern_canvas_node.position = Vector3(-4.2, 0.0, -4.7)
	mill_container.add_child(_pattern_canvas_node)
	
	var canvas_mat := StandardMaterial3D.new()
	canvas_mat.albedo_color = Color(0.76, 0.65, 0.48)
	canvas_mat.roughness = 0.90
	
	var border_mat := StandardMaterial3D.new()
	border_mat.albedo_color = Color(0.54, 0.38, 0.22)
	border_mat.roughness = 0.88
	
	var cloth_mi := MeshInstance3D.new()
	cloth_mi.name = "PatternCanvasBase"
	var c_box := BoxMesh.new()
	c_box.size = Vector3(3.4, 0.025, 2.5)
	c_box.material = canvas_mat
	cloth_mi.mesh = c_box
	cloth_mi.position = Vector3(0.0, 0.015, 0.0)
	_pattern_canvas_node.add_child(cloth_mi)
	
	for sx: float in [-1.62, 1.62]:
		for sz: float in [-1.18, 1.18]:
			var peg_mi := MeshInstance3D.new()
			var peg_cyl := CylinderMesh.new()
			peg_cyl.top_radius = 0.035
			peg_cyl.bottom_radius = 0.035
			peg_cyl.height = 0.18
			peg_cyl.material = border_mat
			peg_mi.mesh = peg_cyl
			peg_mi.position = Vector3(sx, 0.08, sz)
			_pattern_canvas_node.add_child(peg_mi)
	
	# 3 Dye / Ornament bowls (Red, Blue, Yellow) on the side of the 2nd canvas
	var dye_cols: Array[Color] = [Color(0.88, 0.16, 0.14), Color(0.16, 0.44, 0.92), Color(0.98, 0.80, 0.16)]
	for d_i: int in range(3):
		var bowl_mi := MeshInstance3D.new()
		var b_cyl := CylinderMesh.new()
		b_cyl.top_radius = 0.14
		b_cyl.bottom_radius = 0.11
		b_cyl.height = 0.12
		var d_mat := StandardMaterial3D.new()
		d_mat.albedo_color = dye_cols[d_i]
		d_mat.roughness = 0.45
		b_cyl.material = d_mat
		bowl_mi.mesh = b_cyl
		bowl_mi.position = Vector3(-1.42, 0.075, -0.55 + float(d_i) * 0.55)
		_pattern_canvas_node.add_child(bowl_mi)
	
	# Felt sheet resting on the 2nd canvas when placed by the player
	var felt_mat := StandardMaterial3D.new()
	felt_mat.albedo_color = Color(1.0, 0.99, 0.96)
	felt_mat.roughness = 0.72
	felt_mat.emission_enabled = true
	felt_mat.emission = Color(0.98, 0.97, 0.92)
	felt_mat.emission_energy_multiplier = 0.25
	_pattern_canvas_sheet_mi = MeshInstance3D.new()
	_pattern_canvas_sheet_mi.name = "PatternFeltSheet"
	var f_box := BoxMesh.new()
	f_box.size = Vector3(2.40, 0.045, 1.72)
	f_box.material = felt_mat
	_pattern_canvas_sheet_mi.mesh = f_box
	_pattern_canvas_sheet_mi.position = Vector3(0.12, 0.045, 0.0)
	_pattern_canvas_sheet_mi.visible = false
	_pattern_canvas_node.add_child(_pattern_canvas_sheet_mi)
	
	# Traditional Black-on-Cream Prototype Yurt Ornaments (matching the prototype yurt photo!)
	_pattern_canvas_ornaments = Node3D.new()
	_pattern_canvas_ornaments.name = "PatternCanvasOrnaments"
	_pattern_canvas_ornaments.position = Vector3(0.12, 0.070, 0.0)
	_pattern_canvas_ornaments.visible = false
	_pattern_canvas_node.add_child(_pattern_canvas_ornaments)
	
	var blk_pattern_mat := StandardMaterial3D.new()
	var wb_canvas_tex: Texture2D = _get_white_wall_pattern_tex()
	blk_pattern_mat.albedo_texture = wb_canvas_tex
	blk_pattern_mat.albedo_color = Color(1.0, 1.0, 1.0)
	blk_pattern_mat.roughness = 0.82
	blk_pattern_mat.emission_enabled = true
	blk_pattern_mat.emission = Color(0.0, 0.0, 0.0)
	blk_pattern_mat.emission_texture = wb_canvas_tex
	blk_pattern_mat.emission_energy_multiplier = 0.22
	
	var pat_quad := MeshInstance3D.new()
	var pq_box := BoxMesh.new()
	pq_box.size = Vector3(2.36, 0.012, 1.68)
	pq_box.material = blk_pattern_mat
	pat_quad.mesh = pq_box
	_pattern_canvas_ornaments.add_child(pat_quad)
	
	# Rich Multicolor Kazakh/Kyrgyz Carpet Ornaments (for the final Floor Carpet!)
	_pattern_canvas_multicolor_ornaments = Node3D.new()
	_pattern_canvas_multicolor_ornaments.name = "MulticolorCarpetOrnaments"
	_pattern_canvas_multicolor_ornaments.position = Vector3(0.12, 0.070, 0.0)
	_pattern_canvas_multicolor_ornaments.visible = false
	_pattern_canvas_node.add_child(_pattern_canvas_multicolor_ornaments)
	
	var carpet_pat_mat := StandardMaterial3D.new()
	carpet_pat_mat.albedo_texture = KAZAKH_CARPET_TEX
	carpet_pat_mat.roughness = 0.82
	
	var mc_quad := MeshInstance3D.new()
	var mcq_box := BoxMesh.new()
	mcq_box.size = Vector3(2.36, 0.014, 1.68)
	mcq_box.material = carpet_pat_mat
	mc_quad.mesh = mcq_box
	_pattern_canvas_multicolor_ornaments.add_child(mc_quad)
	
	_pattern_canvas_label = Label3D.new()
	_pattern_canvas_label.name = "PatternCanvasLabel"
	_pattern_canvas_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_pattern_canvas_label.position = Vector3(0.0, 1.35, 0.0)
	_pattern_canvas_label.font_size = 36
	_pattern_canvas_label.outline_size = 10
	_pattern_canvas_label.modulate = Color(1.0, 0.90, 0.55, 1.0)
	_pattern_canvas_label.text = "2-е полотно (узоры): положи готовый войлок"
	_pattern_canvas_node.add_child(_pattern_canvas_label)

func _deposit_felt_on_pattern_canvas() -> bool:
	if _carried_felt_count <= 0 or _pattern_canvas_has_felt or _pattern_canvas_decorated:
		return false
	_carried_felt_count -= 1
	_pattern_canvas_has_felt = true
	_pattern_canvas_decorated = false
	_pattern_canvas_is_multicolor = false
	_rebuild_carried_logs_visual()
	if _pattern_canvas_sheet_mi != null:
		_pattern_canvas_sheet_mi.visible = true
	if _pattern_canvas_ornaments != null:
		_pattern_canvas_ornaments.visible = false
	if _pattern_canvas_multicolor_ornaments != null:
		_pattern_canvas_multicolor_ornaments.visible = false
	if _pattern_canvas_label != null:
		if _yurt_wall_felt_count >= WALL_FELT_TOTAL and _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL:
			_pattern_canvas_label.text = "Нажми E чтобы сделать разноцветный войлок для ковра!"
		else:
			_pattern_canvas_label.text = "Нажми E чтобы добавить узоры на войлок!"
	return true

func _decorate_felt_on_pattern_canvas(force_multicolor: bool = false) -> bool:
	if not _pattern_canvas_has_felt or _pattern_canvas_decorated:
		return false
	_pattern_canvas_decorated = true
	var make_multi: bool = force_multicolor or (_yurt_wall_felt_count >= WALL_FELT_TOTAL and _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL)
	_pattern_canvas_is_multicolor = make_multi
	if _pattern_canvas_ornaments != null:
		_pattern_canvas_ornaments.visible = not make_multi
	if _pattern_canvas_multicolor_ornaments != null:
		_pattern_canvas_multicolor_ornaments.visible = make_multi
	if _pattern_canvas_label != null:
		if make_multi:
			_pattern_canvas_label.text = "Разноцветный войлок для ковра готов! Нажми E чтобы взять!"
		else:
			_pattern_canvas_label.text = "Войлок с узорами готов! Нажми E чтобы взять!"
	return true

func _pickup_decorated_felt_from_pattern_canvas() -> bool:
	if not _pattern_canvas_has_felt or not _pattern_canvas_decorated:
		return false
	var target_kind: String = "multicolor_felt" if _pattern_canvas_is_multicolor else "patterned_felt"
	if not _can_pickup_carried_type(target_kind):
		return false
	_pattern_canvas_has_felt = false
	_pattern_canvas_decorated = false
	if _pattern_canvas_sheet_mi != null:
		_pattern_canvas_sheet_mi.visible = false
	if _pattern_canvas_ornaments != null:
		_pattern_canvas_ornaments.visible = false
	if _pattern_canvas_multicolor_ornaments != null:
		_pattern_canvas_multicolor_ornaments.visible = false
	if _pattern_canvas_is_multicolor:
		_carried_multicolor_felt_count += 1
	else:
		_carried_patterned_felt_count += 1
	_pattern_canvas_is_multicolor = false
	_rebuild_carried_logs_visual()
	if _pattern_canvas_label != null:
		_pattern_canvas_label.text = "2-е полотно (узоры): положи готовый войлок"
	return true

func _setup_first_person_beating_sticks() -> void:
	_beating_sticks_holder = Node3D.new()
	_beating_sticks_holder.name = "FirstPersonBeatingSticks"
	_beating_sticks_holder.position = Vector3(0.0, -0.34, -0.65)
	_beating_sticks_holder.visible = false
	camera.add_child(_beating_sticks_holder)
	
	var stick_mat := StandardMaterial3D.new()
	stick_mat.albedo_color = Color(0.82, 0.62, 0.36)
	stick_mat.roughness = 0.68
	
	var glove_mat := StandardMaterial3D.new()
	glove_mat.albedo_color = Color(0.16, 0.17, 0.19)
	glove_mat.roughness = 0.78
	
	for side_s: float in [-1.0, 1.0]:
		var pivot_node := Node3D.new()
		pivot_node.name = "LeftBeatStick" if side_s < 0.0 else "RightBeatStick"
		pivot_node.position = Vector3(side_s * 0.32, 0.0, 0.0)
		_beating_sticks_holder.add_child(pivot_node)
		if side_s < 0.0:
			_beating_stick_left = pivot_node
		else:
			_beating_stick_right = pivot_node
		
		var hand_mi := MeshInstance3D.new()
		var h_box := BoxMesh.new()
		h_box.size = Vector3(0.09, 0.09, 0.12)
		h_box.material = glove_mat
		hand_mi.mesh = h_box
		pivot_node.add_child(hand_mi)
		
		var st_mi := MeshInstance3D.new()
		var st_cyl := CylinderMesh.new()
		st_cyl.top_radius = 0.018
		st_cyl.bottom_radius = 0.025
		st_cyl.height = 1.38
		st_cyl.radial_segments = 10
		st_cyl.material = stick_mat
		st_mi.mesh = st_cyl
		st_mi.position = Vector3(-side_s * 0.08, -0.06, -0.62)
		st_mi.rotation_degrees = Vector3(78.0, side_s * -8.0, 0.0)
		pivot_node.add_child(st_mi)

func _deposit_wool_on_felt_canvas() -> bool:
	if _carried_wool_count <= 0 or _felt_canvas_wool_count >= 3 or _wool_beating_active or _felt_ready_to_pickup:
		return false
	_carried_wool_count -= 1
	_felt_canvas_wool_count += 1
	_rebuild_carried_logs_visual()
	
	if _felt_canvas_wool_mound != null:
		var wool_mat := StandardMaterial3D.new()
		wool_mat.albedo_color = Color(0.97, 0.96, 0.92)
		wool_mat.roughness = 0.95
		var x_base: float = float(_felt_canvas_wool_count - 2) * 0.68
		for p_i: int in range(6):
			var puff_mi := MeshInstance3D.new()
			var p_sph := SphereMesh.new()
			p_sph.radius = randf_range(0.28, 0.42)
			p_sph.height = p_sph.radius * 1.15
			p_sph.radial_segments = 10
			p_sph.rings = 7
			p_sph.material = wool_mat
			puff_mi.mesh = p_sph
			var px: float = x_base + randf_range(-0.32, 0.32)
			var pz: float = randf_range(-0.55, 0.55)
			puff_mi.position = Vector3(px, 0.16, pz)
			_felt_canvas_wool_mound.add_child(puff_mi)
		_felt_canvas_wool_mound.scale = Vector3.ONE
		_felt_canvas_wool_mound.visible = true
	
	if _felt_canvas_label != null:
		if _felt_canvas_wool_count >= 3:
			_felt_canvas_label.text = "Шерсть 3 овец на полотне! Нажми E чтобы бить палками!"
		else:
			_felt_canvas_label.text = "Полотно для войлока: шерсть %d / 3" % _felt_canvas_wool_count
	return true

func _start_wool_beating() -> bool:
	if _felt_canvas_wool_count < 3 or _wool_beating_active or _felt_ready_to_pickup:
		return false
	_wool_beating_active = true
	var craft_mult: float = 1.0 + float(_craft_speed_level - 1) * 0.30
	_wool_beat_timer = WOOL_BEAT_DURATION / craft_mult
	if _felt_canvas_resting_sticks != null:
		_felt_canvas_resting_sticks.visible = false
	if _felt_canvas_sheet_mi != null:
		_felt_canvas_sheet_mi.visible = true
		_felt_canvas_sheet_mi.scale = Vector3(0.3, 1.0, 0.3)
	return true

func _update_wool_beating(delta: float) -> void:
	if not _wool_beating_active:
		return
	_wool_beat_timer = maxf(0.0, _wool_beat_timer - delta)
	var elapsed: float = WOOL_BEAT_DURATION - _wool_beat_timer
	var progress: float = clampf(elapsed / WOOL_BEAT_DURATION, 0.0, 1.0)
	
	# Rhythmic alternating strikes of the left and right long wooden sticks!
	if _beating_stick_left != null:
		var sw_l: float = sin(_time * 19.0)
		_beating_stick_left.rotation_degrees = Vector3(sw_l * 26.0 - 10.0, 0.0, 0.0)
		_beating_stick_left.position.y = -maxf(0.0, sw_l) * 0.08
	if _beating_stick_right != null:
		var sw_r: float = sin(_time * 19.0 + PI)
		_beating_stick_right.rotation_degrees = Vector3(sw_r * 26.0 - 10.0, 0.0, 0.0)
		_beating_stick_right.position.y = -maxf(0.0, sw_r) * 0.08
	
	# Gradually compact & flatten the wool mound while expanding the smooth dense felt sheet!
	if _felt_canvas_wool_mound != null:
		_felt_canvas_wool_mound.scale = Vector3(lerpf(1.0, 1.15, progress), lerpf(1.0, 0.16, progress), lerpf(1.0, 1.15, progress))
	if _felt_canvas_sheet_mi != null:
		var s_xz: float = lerpf(0.35, 1.0, progress)
		_felt_canvas_sheet_mi.scale = Vector3(s_xz, 1.0, s_xz)
	
	_wool_puff_accum += delta
	if _wool_puff_accum >= 0.16 and _felt_canvas_node != null:
		_wool_puff_accum = 0.0
		_spawn_wood_chips(_felt_canvas_node.global_position + Vector3(randf_range(-0.6, 0.6), 0.18, randf_range(-0.4, 0.4)), Vector3.UP)
	
	if hotbar_ui != null:
		hotbar_ui.set_mill_timer_status(_wool_beat_timer, WOOL_BEAT_DURATION, 0, "Уплотнение войлока")
	if _felt_canvas_label != null:
		_felt_canvas_label.text = "Уплотнение шерсти палками: %.1f с" % _wool_beat_timer
	
	if _wool_beat_timer <= 0.0:
		_finish_wool_beating()

func _finish_wool_beating() -> void:
	_wool_beating_active = false
	_felt_ready_to_pickup = true
	if _felt_canvas_wool_mound != null:
		for ch: Node in _felt_canvas_wool_mound.get_children():
			ch.queue_free()
		_felt_canvas_wool_mound.visible = false
	if _felt_canvas_sheet_mi != null:
		_felt_canvas_sheet_mi.visible = true
		_felt_canvas_sheet_mi.scale = Vector3.ONE
	if _felt_canvas_resting_sticks != null:
		_felt_canvas_resting_sticks.visible = true
	if hotbar_ui != null:
		hotbar_ui.set_mill_timer_status(0.0, WOOL_BEAT_DURATION, 0)
	if _felt_canvas_label != null:
		_felt_canvas_label.text = "Войлок готов! Нажми E чтобы взять!"

func _pickup_finished_felt() -> bool:
	if not _felt_ready_to_pickup:
		return false
	if not _can_pickup_carried_type("felt"):
		return false
	_felt_ready_to_pickup = false
	_felt_canvas_wool_count = 0
	if _felt_canvas_sheet_mi != null:
		_felt_canvas_sheet_mi.visible = false
	_carried_felt_count += 1
	_rebuild_carried_logs_visual()
	if _felt_canvas_label != null:
		_felt_canvas_label.text = "Полотно для войлока: шерсть 0 / 3"
	return true

func _build_3d_hand_saw_node() -> Node3D:
	var saw_root := Node3D.new()
	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.84, 0.86, 0.90)
	steel_mat.roughness = 0.28
	steel_mat.metallic = 0.72
	
	var grip_mat := StandardMaterial3D.new()
	grip_mat.albedo_color = Color(0.76, 0.44, 0.18)
	grip_mat.roughness = 0.68
	
	var blade_mi := MeshInstance3D.new()
	var b_box := BoxMesh.new()
	b_box.size = Vector3(0.62, 0.11, 0.012)
	b_box.material = steel_mat
	blade_mi.mesh = b_box
	blade_mi.position = Vector3(0.12, 0.0, 0.0)
	saw_root.add_child(blade_mi)
	
	var handle_mi := MeshInstance3D.new()
	var h_box := BoxMesh.new()
	h_box.size = Vector3(0.14, 0.16, 0.032)
	h_box.material = grip_mat
	handle_mi.mesh = h_box
	handle_mi.position = Vector3(-0.24, -0.01, 0.0)
	handle_mi.rotation_degrees = Vector3(0.0, 0.0, 14.0)
	saw_root.add_child(handle_mi)
	return saw_root

func _deposit_carried_log_to_mill() -> bool:
	# Allow placing only ONE raw log (giant or regular) onto the trough at a time!
	if (_carried_giant_raw_count + _carried_log_count) <= 0 or _mill_has_raw_log or _mill_strip_timer > 0.0:
		return false
	if _carried_giant_raw_count > 0:
		_carried_giant_raw_count -= 1
		_mill_log_is_giant = true
	else:
		_carried_log_count -= 1
		_mill_log_is_giant = false
	_rebuild_carried_logs_visual()
	_mill_has_raw_log = true
	if _mill_work_log != null:
		_mill_work_log.visible = true
	if _mill_bark_shell != null:
		_mill_bark_shell.visible = true
		_mill_bark_shell.scale = Vector3.ONE
		_mill_bark_shell.position = Vector3.ZERO
	return true

func _start_mill_bark_stripping() -> bool:
	if not _mill_has_raw_log or _peeling_active or _mill_strip_timer > 0.0:
		return false
	_start_interactive_peeling()
	return true

func _setup_interactive_peeling_stage() -> void:
	var hud_node: Node = get_node_or_null("HUD")
	if hud_node != null:
		_peel_ui = Control.new()
		_peel_ui.name = "PeelMinigameUI"
		_peel_ui.set_script(PEEL_MINIGAME_UI_SCRIPT)
		hud_node.add_child(_peel_ui)
	
	_peel_stage_root = Node3D.new()
	_peel_stage_root.name = "PeelLatheStage"
	_peel_stage_root.position = Vector3(0.0, 0.08, -1.52)
	_peel_stage_root.visible = false
	camera.add_child(_peel_stage_root)
	
	# Dedicated warm front light so the spinning log & chisel are brightly lit from the camera side!
	var lathe_light := OmniLight3D.new()
	lathe_light.name = "LatheFrontLight"
	lathe_light.position = Vector3(0.0, 0.25, 1.05)
	lathe_light.light_color = Color(1.0, 0.95, 0.86)
	lathe_light.light_energy = 1.35
	lathe_light.omni_range = 2.6
	_peel_stage_root.add_child(lathe_light)
	
	_peel_bark_mat = StandardMaterial3D.new()
	_peel_bark_mat.albedo_texture = _make_peel_bark_texture()
	_peel_bark_mat.roughness = 0.92
	_peel_bark_mat.uv1_triplanar = true
	_peel_bark_mat.uv1_scale = Vector3(2.2, 2.2, 2.2)
	_peel_bark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	_peel_wood_mat = StandardMaterial3D.new()
	_peel_wood_mat.albedo_texture = _make_peel_wood_grain_texture()
	_peel_wood_mat.roughness = 0.68
	_peel_wood_mat.uv1_triplanar = true
	_peel_wood_mat.uv1_scale = Vector3(3.0, 3.0, 3.0)
	_peel_wood_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	_peel_log_spinner = Node3D.new()
	_peel_log_spinner.name = "SpinningLog"
	_peel_stage_root.add_child(_peel_log_spinner)
	
	_peel_log_mesh_inst = MeshInstance3D.new()
	_peel_log_mesh_inst.name = "LatheLogMesh"
	_peel_log_spinner.add_child(_peel_log_mesh_inst)
	
	# Semi-transparent darker target silhouette cylinder inside the peeled wood (matching the photo!)
	var guide_mi := MeshInstance3D.new()
	guide_mi.name = "TargetGuideCore"
	var guide_cyl := CylinderMesh.new()
	guide_cyl.top_radius = 0.165
	guide_cyl.bottom_radius = 0.165
	guide_cyl.height = 1.28
	guide_cyl.radial_segments = 20
	var guide_mat := StandardMaterial3D.new()
	guide_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	guide_mat.albedo_color = Color(0.28, 0.19, 0.10, 0.34)
	guide_mat.roughness = 0.85
	guide_cyl.material = guide_mat
	guide_mi.mesh = guide_cyl
	guide_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	_peel_stage_root.add_child(guide_mi)
	
	# 3D Chisel (wood handle + metal ferrule + silver blade) positioned below the spinning log
	_peel_chisel_node = Node3D.new()
	_peel_chisel_node.name = "LatheChisel"
	_peel_chisel_node.position = Vector3(-0.22, -0.45, 0.06)
	_peel_stage_root.add_child(_peel_chisel_node)
	
	var handle_mat := StandardMaterial3D.new()
	handle_mat.albedo_color = Color(0.86, 0.70, 0.44)
	handle_mat.roughness = 0.62
	
	var ferrule_mat := StandardMaterial3D.new()
	ferrule_mat.albedo_color = Color(0.55, 0.57, 0.60)
	ferrule_mat.roughness = 0.35
	ferrule_mat.metallic = 0.75
	
	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color(0.86, 0.87, 0.90)
	blade_mat.roughness = 0.30
	blade_mat.metallic = 0.65
	
	var handle_mi := MeshInstance3D.new()
	var h_cyl := CylinderMesh.new()
	h_cyl.top_radius = 0.036
	h_cyl.bottom_radius = 0.042
	h_cyl.height = 0.34
	h_cyl.radial_segments = 14
	h_cyl.material = handle_mat
	handle_mi.mesh = h_cyl
	handle_mi.position = Vector3(0.0, -0.22, 0.0)
	_peel_chisel_node.add_child(handle_mi)
	
	var knob_mi := MeshInstance3D.new()
	var k_sph := SphereMesh.new()
	k_sph.radius = 0.042
	k_sph.height = 0.084
	k_sph.material = handle_mat
	knob_mi.mesh = k_sph
	knob_mi.position = Vector3(0.0, -0.39, 0.0)
	_peel_chisel_node.add_child(knob_mi)
	
	var ferr_mi := MeshInstance3D.new()
	var f_cyl := CylinderMesh.new()
	f_cyl.top_radius = 0.028
	f_cyl.bottom_radius = 0.038
	f_cyl.height = 0.05
	f_cyl.radial_segments = 14
	f_cyl.material = ferrule_mat
	ferr_mi.mesh = f_cyl
	ferr_mi.position = Vector3(0.0, -0.03, 0.0)
	_peel_chisel_node.add_child(ferr_mi)
	
	_peel_chisel_blade_mi = MeshInstance3D.new()
	_peel_chisel_blade_mi.name = "ChiselBlade"
	var b_box := BoxMesh.new()
	b_box.size = Vector3(0.095, 0.22, 0.018)
	b_box.material = blade_mat
	_peel_chisel_blade_mi.mesh = b_box
	_peel_chisel_blade_mi.position = Vector3(0.0, 0.10, 0.0)
	_peel_chisel_node.add_child(_peel_chisel_blade_mi)
	
	_setup_interactive_sawing_stage()
	_setup_interactive_branch_trimming_stage()
	_setup_interactive_tunduk_bending_stage()
	_reset_interactive_peeling_log()

func _setup_interactive_tunduk_bending_stage() -> void:
	_tunduk_stage_root = Node3D.new()
	_tunduk_stage_root.name = "TundukBendingStage"
	_tunduk_stage_root.position = Vector3(0.0, -0.32, -1.55)
	_tunduk_stage_root.rotation_degrees = Vector3(32.0, 0.0, 0.0)
	_tunduk_stage_root.visible = false
	#camera.add_child(_tunduk_stage_root)
	
	var t_light := OmniLight3D.new()
	t_light.position = Vector3(0.0, 1.15, 0.85)
	t_light.light_color = Color(1.0, 0.96, 0.88)
	t_light.light_energy = 1.35
	t_light.omni_range = 3.0
	_tunduk_stage_root.add_child(t_light)
	
	var tbl_inst: Node3D = _load_gltf_model(TUNDUK_TABLE_PATH)
	if tbl_inst != null:
		tbl_inst.position = Vector3(0.0, -0.84, 0.0)
		_tunduk_stage_root.add_child(tbl_inst)
	
	_tunduk_bend_mesh_inst = MeshInstance3D.new()
	_tunduk_bend_mesh_inst.name = "BendingTundukLogMesh"
	_tunduk_bend_mesh_inst.position = Vector3(0.0, 0.06, 0.0)
	_tunduk_bend_mesh_inst.mesh = _build_bending_tunduk_mesh(0.0)
	_tunduk_stage_root.add_child(_tunduk_bend_mesh_inst)

func _build_bending_tunduk_mesh(progress: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(_peel_wood_mat)
	
	var r_ring: float = 0.59
	var r_tube: float = 0.042
	var total_len: float = TAU * r_ring
	var b: float = clampf(progress, 0.0, 1.0)
	var segs_along: int = 48
	var segs_rad: int = 12
	
	# Compute centerline spine + tangent along s in [0..1]:
	# For s <= b: wrapped in a circle of radius r_ring around the metal ring!
	# For s > b: extends straight along the tangent line from the last bent point!
	var centers: Array[Vector3] = []
	var tangents: Array[Vector3] = []
	var max_theta: float = b * TAU
	var end_circle_pt := Vector3(sin(max_theta) * r_ring, 0.0, cos(max_theta) * r_ring)
	var end_tangent := Vector3(cos(max_theta), 0.0, -sin(max_theta)).normalized()
	
	for i: int in range(segs_along + 1):
		var s: float = float(i) / float(segs_along)
		if s <= b or b >= 0.999:
			var th: float = s * TAU
			centers.append(Vector3(sin(th) * r_ring, 0.0, cos(th) * r_ring))
			tangents.append(Vector3(cos(th), 0.0, -sin(th)).normalized())
		else:
			var dist_straight: float = (s - b) * total_len
			centers.append(end_circle_pt + end_tangent * dist_straight)
			tangents.append(end_tangent)
	
	var rings_v: Array = []
	for i: int in range(segs_along + 1):
		var c: Vector3 = centers[i]
		var t_dir: Vector3 = tangents[i]
		var n_out: Vector3 = Vector3.UP.cross(t_dir).normalized()
		var ring_pts: Array[Vector3] = []
		for j: int in range(segs_rad):
			var a: float = float(j) * TAU / float(segs_rad)
			var pt: Vector3 = c + n_out * (cos(a) * r_tube) + Vector3.UP * (sin(a) * r_tube)
			ring_pts.append(pt)
		rings_v.append(ring_pts)
	
	for i: int in range(segs_along):
		var r0: Array = rings_v[i]
		var r1: Array = rings_v[i + 1]
		var c0: Vector3 = centers[i]
		for j: int in range(segs_rad):
			var jn: int = (j + 1) % segs_rad
			var v00: Vector3 = r0[j]
			var v10: Vector3 = r0[jn]
			var v11: Vector3 = r1[jn]
			var v01: Vector3 = r1[j]
			var nrm: Vector3 = (v00 - c0).normalized()
			st.set_normal(nrm); st.add_vertex(v00); st.add_vertex(v10); st.add_vertex(v11)
			st.set_normal(nrm); st.add_vertex(v00); st.add_vertex(v11); st.add_vertex(v01)
	return st.commit()

func _start_interactive_tunduk_bending() -> bool:
	# Tunduk table ONLY accepts PEELED logs (not unpeeled raw logs or uncleaned branches)!
	if (_carried_giant_peeled_count + _carried_peeled_count) <= 0:
		return false
	if _peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active:
		return false
	if _carried_giant_peeled_count > 0:
		_carried_giant_peeled_count -= 1
	elif _carried_peeled_count > 0:
		_carried_peeled_count -= 1
	_rebuild_carried_logs_visual()
	
	_tunduk_bending_active = true
	_tunduk_bend_progress = 0.0
	_saw_prev_mouse_pos = get_viewport().get_mouse_position()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)
		hotbar_ui.visible = false
	if _tunduk_bend_mesh_inst != null:
		_tunduk_bend_mesh_inst.mesh = _build_bending_tunduk_mesh(0.0)
	if _tunduk_stage_root != null:
		_tunduk_stage_root.visible = true
	if _peel_ui != null:
		_peel_ui.set("is_tunduk_mode", true)
		_peel_ui.set("is_sawing_mode", false)
		_peel_ui.set("peeled_percent", 0)
		_peel_ui.visible = true
		_peel_ui.queue_redraw()
	return true

func _update_interactive_tunduk_bending(delta: float) -> void:
	var mpos: Vector2 = get_viewport().get_mouse_position()
	var m_delta: Vector2 = mpos - _saw_prev_mouse_pos
	_saw_prev_mouse_pos = mpos
	var holding_turn: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_SPACE)
	var adv: float = (m_delta.length() / 520.0) + (delta * 0.42 if holding_turn else 0.0)
	if adv > 0.0001:
		_step_tunduk_bending(adv)

func _step_tunduk_bending(adv: float) -> void:
	if not _tunduk_bending_active:
		return
	_tunduk_bend_progress = clampf(_tunduk_bend_progress + adv, 0.0, 1.0)
	if _tunduk_bend_mesh_inst != null:
		_tunduk_bend_mesh_inst.mesh = _build_bending_tunduk_mesh(_tunduk_bend_progress)
	if _peel_ui != null:
		_peel_ui.set("peeled_percent", int(round(_tunduk_bend_progress * 100.0)))
		_peel_ui.queue_redraw()
	if _tunduk_bend_progress >= 1.0:
		_finish_interactive_tunduk_bending()

func _finish_interactive_tunduk_bending() -> void:
	if not _tunduk_bending_active:
		return
	_tunduk_bending_active = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _tunduk_stage_root != null:
		_tunduk_stage_root.visible = false
	if _peel_ui != null:
		_peel_ui.set("is_tunduk_mode", false)
		_peel_ui.visible = false
	if hotbar_ui != null:
		hotbar_ui.visible = true
	_carried_tunduk_count += 1
	_rebuild_carried_logs_visual()

func _setup_interactive_branch_trimming_stage() -> void:
	_branch_trim_stage_root = Node3D.new()
	_branch_trim_stage_root.name = "BranchTrimStage"
	_branch_trim_stage_root.position = Vector3(0.0, -0.02, -1.52)
	_branch_trim_stage_root.visible = false
	camera.add_child(_branch_trim_stage_root)
	
	var trim_light := OmniLight3D.new()
	trim_light.position = Vector3(0.0, 0.35, 1.05)
	trim_light.light_color = Color(1.0, 0.96, 0.88)
	trim_light.light_energy = 1.35
	trim_light.omni_range = 2.6
	_branch_trim_stage_root.add_child(trim_light)
	
	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_color = Color(0.45, 0.28, 0.14)
	bark_mat.roughness = 0.86
	
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.24, 0.68, 0.17)
	leaf_mat.roughness = 0.80
	
	# Main long vertical branch pole
	var main_pole := MeshInstance3D.new()
	main_pole.name = "TrimMainPole"
	var p_cyl := CylinderMesh.new()
	p_cyl.top_radius = 0.055
	p_cyl.bottom_radius = 0.078
	p_cyl.height = 1.08
	p_cyl.radial_segments = 14
	p_cyl.material = _peel_wood_mat
	main_pole.mesh = p_cyl
	_branch_trim_stage_root.add_child(main_pole)
	
	# 4 Small side twigs + leaf clusters sticking out from the long branch
	_trim_twigs.clear()
	var twig_defs: Array[Dictionary] = [
		{"y": 0.28, "side": 1.0},
		{"y": 0.10, "side": -1.0},
		{"y": -0.10, "side": 1.0},
		{"y": -0.28, "side": -1.0},
	]
	for t_i: int in range(twig_defs.size()):
		var td: Dictionary = twig_defs[t_i]
		var s_dir: float = float(td["side"])
		var ty: float = float(td["y"])
		var twig_root := Node3D.new()
		twig_root.name = "SmallTwig_" + str(t_i)
		twig_root.position = Vector3(s_dir * 0.06, ty, 0.0)
		_branch_trim_stage_root.add_child(twig_root)
		
		var t_mi := MeshInstance3D.new()
		var tc := CylinderMesh.new()
		tc.top_radius = 0.016
		tc.bottom_radius = 0.032
		tc.height = 0.38
		tc.radial_segments = 8
		tc.material = bark_mat
		t_mi.mesh = tc
		t_mi.position = Vector3(s_dir * 0.14, 0.08, 0.0)
		t_mi.rotation_degrees = Vector3(0.0, 0.0, s_dir * -58.0)
		twig_root.add_child(t_mi)
		
		var l_mi := MeshInstance3D.new()
		var ls := SphereMesh.new()
		ls.radius = 0.14
		ls.height = 0.20
		ls.material = leaf_mat
		l_mi.mesh = ls
		l_mi.position = Vector3(s_dir * 0.30, 0.17, 0.0)
		twig_root.add_child(l_mi)
		_trim_twigs.append(twig_root)
	
	# Glowing yellow cut line at the base of the active small twig
	var dash_mat := StandardMaterial3D.new()
	dash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dash_mat.no_depth_test = true
	dash_mat.albedo_color = Color(1.0, 0.92, 0.16, 1.0)
	
	_trim_cut_line_node = Node3D.new()
	_trim_cut_line_node.name = "TrimCutLine"
	_branch_trim_stage_root.add_child(_trim_cut_line_node)
	for d_i: int in range(5):
		var d_mi := MeshInstance3D.new()
		var d_box := BoxMesh.new()
		d_box.size = Vector3(0.022, 0.032, 0.18)
		d_box.material = dash_mat
		d_mi.mesh = d_box
		d_mi.position = Vector3(0.0, 0.09 - float(d_i) * 0.045, 0.0)
		_trim_cut_line_node.add_child(d_mi)
	
	_trim_active_tool = _build_3d_hand_saw_node()
	_trim_active_tool.name = "ActiveTrimSaw"
	_trim_active_tool.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	_branch_trim_stage_root.add_child(_trim_active_tool)
	
	# 3D Gloved Hand for stripping leaves off Reeds BY HAND (instead of using a saw!)
	_trim_hand_node = Node3D.new()
	_trim_hand_node.name = "ActiveReedCleanHand"
	_trim_hand_node.visible = false
	_branch_trim_stage_root.add_child(_trim_hand_node)
	
	var glove_mat := StandardMaterial3D.new()
	glove_mat.albedo_color = Color(0.88, 0.72, 0.56)
	glove_mat.roughness = 0.75
	var sleeve_mat := StandardMaterial3D.new()
	sleeve_mat.albedo_color = Color(0.16, 0.36, 0.22)
	sleeve_mat.roughness = 0.85
	
	var palm_mi := MeshInstance3D.new()
	var p_box := BoxMesh.new()
	p_box.size = Vector3(0.12, 0.09, 0.11)
	p_box.material = glove_mat
	palm_mi.mesh = p_box
	_trim_hand_node.add_child(palm_mi)
	
	var arm_mi := MeshInstance3D.new()
	var a_cyl := CylinderMesh.new()
	a_cyl.top_radius = 0.048
	a_cyl.bottom_radius = 0.058
	a_cyl.height = 0.28
	a_cyl.material = sleeve_mat
	arm_mi.mesh = a_cyl
	arm_mi.position = Vector3(0.14, -0.06, 0.10)
	arm_mi.rotation_degrees = Vector3(45.0, 0.0, -55.0)
	_trim_hand_node.add_child(arm_mi)

func _start_interactive_branch_trimming(is_reed: bool = false) -> bool:
	if is_reed:
		if _carried_raw_reed_count <= 0 or _peeling_active or _sawing_active or _branch_trim_active:
			return false
		_carried_raw_reed_count -= 1
		_trimming_is_reed = true
	else:
		if _carried_raw_branch_count <= 0 or _peeling_active or _sawing_active or _branch_trim_active:
			return false
		_carried_raw_branch_count -= 1
		_trimming_is_reed = false
	_rebuild_carried_logs_visual()
	_branch_trim_active = true
	_peeling_active = false
	_sawing_active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)
		hotbar_ui.visible = false
	if _peel_stage_root != null:
		_peel_stage_root.visible = false
	if _saw_stage_root != null:
		_saw_stage_root.visible = false
	if _branch_trim_stage_root != null:
		_branch_trim_stage_root.visible = true
	if _trim_active_tool != null:
		_trim_active_tool.visible = not _trimming_is_reed
	if _trim_hand_node != null:
		_trim_hand_node.visible = _trimming_is_reed
	_trim_current_twig = 0
	_trim_twig_progress = 0.0
	_saw_prev_mouse_pos = get_viewport().get_mouse_position()
	for tw: Node3D in _trim_twigs:
		tw.visible = true
	_position_trim_cut_line_for_twig(0)
	if _peel_ui != null:
		_peel_ui.set("is_sawing_mode", true)
		_peel_ui.set("current_saw_line", 1)
		_peel_ui.set("total_saw_lines", 4)
		_peel_ui.set("peeled_percent", 0)
		_peel_ui.visible = true
		_peel_ui.queue_redraw()
	return true

func _position_trim_cut_line_for_twig(twig_idx: int) -> void:
	if _trim_cut_line_node == null or twig_idx < 0 or twig_idx >= _trim_twigs.size():
		return
	var tw: Node3D = _trim_twigs[twig_idx]
	var s_dir: float = signf(tw.position.x)
	_trim_cut_line_node.position = Vector3(s_dir * 0.085, tw.position.y + 0.02, 0.0)
	_trim_cut_line_node.visible = true
	for ch: Node in _trim_cut_line_node.get_children():
		(ch as Node3D).visible = true
	if _trim_active_tool != null:
		_trim_active_tool.position = _trim_cut_line_node.position + Vector3(0.0, 0.08, 0.22)
	if _trim_hand_node != null:
		_trim_hand_node.position = _trim_cut_line_node.position + Vector3(0.0, 0.06, 0.12)

func _update_interactive_branch_trimming(delta: float) -> void:
	_step_branch_trim_with_mouse_pos(get_viewport().get_mouse_position(), delta)

func _step_branch_trim_with_mouse_pos(mpos: Vector2, delta: float) -> void:
	var mouse_delta: Vector2 = mpos - _saw_prev_mouse_pos
	_saw_prev_mouse_pos = mpos
	if _trim_cut_line_node == null or camera == null or _trim_current_twig >= _trim_twigs.size():
		return
	var top_w: Vector3 = _trim_cut_line_node.to_global(Vector3(0.0, 0.12, 0.0))
	var bot_w: Vector3 = _trim_cut_line_node.to_global(Vector3(0.0, -0.12, 0.0))
	var scr_top: Vector2 = camera.unproject_position(top_w)
	var scr_bot: Vector2 = camera.unproject_position(bot_w)
	var line_scr_x: float = (scr_top.x + scr_bot.x) * 0.5
	var min_scr_y: float = minf(scr_top.y, scr_bot.y) - 36.0
	var max_scr_y: float = maxf(scr_top.y, scr_bot.y) + 36.0
	var is_on_twig_line: bool = (absf(mpos.x - line_scr_x) <= 34.0) and (mpos.y >= min_scr_y and mpos.y <= max_scr_y)
	
	if is_on_twig_line and mouse_delta.length() > 0.3:
		var advance: float = mouse_delta.length() / 55.0
		_trim_twig_progress = minf(1.0, _trim_twig_progress + advance)
		var anim_pos := _trim_cut_line_node.position + Vector3(0.0, lerpf(0.08, -0.08, _trim_twig_progress), 0.16 + sin(_time * 32.0) * 0.04)
		if _trim_active_tool != null:
			_trim_active_tool.position = anim_pos
		if _trim_hand_node != null:
			_trim_hand_node.position = anim_pos
		_peel_shaving_accum += delta
		if _peel_shaving_accum >= 0.04:
			_peel_shaving_accum = 0.0
			if _trim_active_tool != null:
				_spawn_wood_chips(_trim_active_tool.global_position, Vector3(0.2, -0.2, 0.8).normalized())
		if _trim_twig_progress >= 1.0:
			_trim_twigs[_trim_current_twig].visible = false
			_trim_current_twig += 1
			_trim_twig_progress = 0.0
			if _trim_current_twig >= _trim_twigs.size():
				_finish_interactive_branch_trimming()
				return
			else:
				_position_trim_cut_line_for_twig(_trim_current_twig)
		if _peel_ui != null:
			_peel_ui.set("current_saw_line", _trim_current_twig + 1)
			_peel_ui.set("peeled_percent", int(round(_trim_twig_progress * 100.0)))
			_peel_ui.queue_redraw()

func _finish_interactive_branch_trimming() -> void:
	if not _branch_trim_active:
		return
	_branch_trim_active = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _branch_trim_stage_root != null:
		_branch_trim_stage_root.visible = false
	if _peel_ui != null:
		_peel_ui.visible = false
	if hotbar_ui != null:
		hotbar_ui.visible = true
	if _trimming_is_reed:
		_carried_clean_reed_count += 1
	else:
		_carried_clean_pole_count += 1
	_rebuild_carried_logs_visual()

func _paint_carried_pole_red() -> bool:
	if _carried_clean_pole_count <= 0:
		return false
	_carried_clean_pole_count -= 1
	_carried_red_pole_count += 1
	_rebuild_carried_logs_visual()
	return true

func _paint_carried_tunduk(paint_col: Color = Color(0.88, 0.15, 0.12)) -> bool:
	if _carried_tunduk_count <= 0:
		return false
	_carried_tunduk_count -= 1
	_carried_painted_tunduk_count += 1
	_tunduk_paint_color = paint_col
	_rebuild_carried_logs_visual()
	return true

func _setup_interactive_sawing_stage() -> void:
	_saw_stage_root = Node3D.new()
	_saw_stage_root.name = "SawStumpStage"
	_saw_stage_root.position = Vector3(0.0, -0.02, -1.55)
	_saw_stage_root.visible = false
	camera.add_child(_saw_stage_root)
	
	var saw_light := OmniLight3D.new()
	saw_light.position = Vector3(0.0, 0.35, 1.05)
	saw_light.light_color = Color(1.0, 0.96, 0.88)
	saw_light.light_energy = 1.35
	saw_light.omni_range = 2.6
	_saw_stage_root.add_child(saw_light)
	
	# Stump base underneath the vertical log
	var st_bark := StandardMaterial3D.new()
	st_bark.albedo_color = Color(0.42, 0.25, 0.12)
	st_bark.roughness = 0.88
	var st_top := StandardMaterial3D.new()
	st_top.albedo_color = Color(0.88, 0.70, 0.43)
	st_top.roughness = 0.78
	
	var stump_mi := MeshInstance3D.new()
	var scyl := CylinderMesh.new()
	scyl.top_radius = 0.42
	scyl.bottom_radius = 0.46
	scyl.height = 0.44
	scyl.material = st_bark
	stump_mi.mesh = scyl
	stump_mi.position = Vector3(0.0, -0.71, 0.0)
	_saw_stage_root.add_child(stump_mi)
	
	var stump_cap := MeshInstance3D.new()
	var scc := CylinderMesh.new()
	scc.top_radius = 0.39
	scc.bottom_radius = 0.39
	scc.height = 0.02
	scc.material = st_top
	stump_cap.mesh = scc
	stump_cap.position = Vector3(0.0, -0.485, 0.0)
	_saw_stage_root.add_child(stump_cap)
	
	# Rotating holder for the VERTICAL peeled log (rotates 90° clockwise after each side cut!)
	_saw_log_holder = Node3D.new()
	_saw_log_holder.name = "VerticalSawLogHolder"
	_saw_stage_root.add_child(_saw_log_holder)
	
	_saw_round_log_mi = MeshInstance3D.new()
	_saw_round_log_mi.name = "VerticalSawLogMesh"
	_saw_round_log_mi.mesh = _build_vertical_saw_log_mesh(0)
	_saw_log_holder.add_child(_saw_round_log_mi)
	
	# The 2 resulting vertical rectangular beams when the center cut finishes
	var beam_box := BoxMesh.new()
	beam_box.size = Vector3(0.105, 0.96, 0.22)
	beam_box.material = _peel_wood_mat
	
	_saw_rect_beam_l = MeshInstance3D.new()
	_saw_rect_beam_l.name = "LeftRectBeam"
	_saw_rect_beam_l.mesh = beam_box
	_saw_rect_beam_l.position = Vector3(-0.065, 0.0, 0.0)
	_saw_rect_beam_l.visible = false
	_saw_stage_root.add_child(_saw_rect_beam_l)
	
	_saw_rect_beam_r = MeshInstance3D.new()
	_saw_rect_beam_r.name = "RightRectBeam"
	_saw_rect_beam_r.mesh = beam_box
	_saw_rect_beam_r.position = Vector3(0.065, 0.0, 0.0)
	_saw_rect_beam_r.visible = false
	_saw_stage_root.add_child(_saw_rect_beam_r)
	
	# Vertical Cut Line (at x = +0.11 = 1/4 in from the right edge of the vertical log, then x = 0.0 for center cut)
	# Also includes a semi-transparent glowing plane passing INSIDE the wood!
	var dash_mat := StandardMaterial3D.new()
	dash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dash_mat.no_depth_test = true
	dash_mat.albedo_color = Color(1.0, 0.92, 0.16, 1.0)
	
	var inner_plane_mat := StandardMaterial3D.new()
	inner_plane_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	inner_plane_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	inner_plane_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	inner_plane_mat.albedo_color = Color(1.0, 0.88, 0.18, 0.35)
	
	_saw_line_0_node = Node3D.new()
	_saw_line_0_node.name = "VerticalCutLine"
	_saw_line_0_node.position = Vector3(0.11, 0.0, 0.0)
	_saw_stage_root.add_child(_saw_line_0_node)
	
	var inner_plane_mi := MeshInstance3D.new()
	inner_plane_mi.name = "InnerCutPlane"
	var ip_box := BoxMesh.new()
	ip_box.size = Vector3(0.012, 0.98, 0.44)
	ip_box.material = inner_plane_mat
	inner_plane_mi.mesh = ip_box
	_saw_line_0_node.add_child(inner_plane_mi)
	
	for d_i: int in range(11):
		var dash_mi := MeshInstance3D.new()
		var d_box := BoxMesh.new()
		d_box.size = Vector3(0.022, 0.065, 0.45)
		d_box.material = dash_mat
		dash_mi.mesh = d_box
		# Ordered from TOP (+0.45) to BOTTOM (-0.45) along the vertical log
		dash_mi.position = Vector3(0.0, 0.45 - float(d_i) * 0.09, 0.0)
		_saw_line_0_node.add_child(dash_mi)
	
	# Active 3D Hand Saw positioned horizontally to slice down the vertical line
	_saw_active_tool = _build_3d_hand_saw_node()
	_saw_active_tool.name = "ActiveSawTool"
	_saw_active_tool.position = Vector3(0.11, 0.46, 0.24)
	_saw_active_tool.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	_saw_stage_root.add_child(_saw_active_tool)

func _build_vertical_saw_log_mesh(sides_cut: int) -> ArrayMesh:
	var r: float = 0.22
	var flat_d: float = 0.11
	var half_h: float = 0.48
	var segs: int = 36
	var poly := PackedVector2Array()
	for i: int in range(segs):
		var a: float = float(i) * TAU / float(segs)
		var px: float = cos(a) * r
		var pz: float = sin(a) * r
		# Side 1 (+X), Side 2 (-Z after 90° CW), Side 3 (-X after 180° CW), Side 4 (+Z after 270° CW)
		if sides_cut >= 1:
			px = minf(px, flat_d)
		if sides_cut >= 2:
			pz = maxf(pz, -flat_d)
		if sides_cut >= 3:
			px = maxf(px, -flat_d)
		if sides_cut >= 4:
			pz = minf(pz, flat_d)
		poly.append(Vector2(px, pz))
	
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(_peel_wood_mat)
	
	var n: int = poly.size()
	for i: int in range(n):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		var edge: Vector2 = (b - a)
		if edge.length_squared() < 0.000001:
			continue
		var nrm := Vector3(edge.y, 0.0, -edge.x).normalized()
		if nrm.dot(Vector3(a.x, 0.0, a.y)) < 0.0:
			nrm = -nrm
		var v00 := Vector3(a.x, -half_h, a.y)
		var v10 := Vector3(b.x, -half_h, b.y)
		var v11 := Vector3(b.x, half_h, b.y)
		var v01 := Vector3(a.x, half_h, a.y)
		st.set_normal(nrm); st.add_vertex(v00)
		st.set_normal(nrm); st.add_vertex(v11)
		st.set_normal(nrm); st.add_vertex(v10)
		st.set_normal(nrm); st.add_vertex(v00)
		st.set_normal(nrm); st.add_vertex(v01)
		st.set_normal(nrm); st.add_vertex(v11)
	
	# Top and bottom end caps
	var c_top := Vector3(0.0, half_h, 0.0)
	var c_bot := Vector3(0.0, -half_h, 0.0)
	for i: int in range(n):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		st.set_normal(Vector3.UP)
		st.add_vertex(c_top)
		st.add_vertex(Vector3(b.x, half_h, b.y))
		st.add_vertex(Vector3(a.x, half_h, a.y))
		st.set_normal(Vector3.DOWN)
		st.add_vertex(c_bot)
		st.add_vertex(Vector3(a.x, -half_h, a.y))
		st.add_vertex(Vector3(b.x, -half_h, b.y))
	return st.commit()

func _make_peel_bark_texture() -> ImageTexture:
	var w: int = 128
	var h: int = 128
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fn := FastNoiseLite.new()
	fn.seed = 512
	fn.frequency = 0.08
	fn.fractal_octaves = 4
	for y: int in range(h):
		for x: int in range(w):
			# Horizontal rough bark ridges
			var n: float = fn.get_noise_2d(float(x) * 0.45, float(y) * 2.4) * 0.5 + 0.5
			var col: Color = Color(0.19, 0.11, 0.06).lerp(Color(0.44, 0.29, 0.17), n)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _make_peel_wood_grain_texture() -> ImageTexture:
	var w: int = 128
	var h: int = 128
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fn := FastNoiseLite.new()
	fn.seed = 819
	fn.frequency = 0.09
	for y: int in range(h):
		for x: int in range(w):
			var ring: float = sin(float(x) * 0.55 + fn.get_noise_2d(float(x), float(y)) * 2.5) * 0.5 + 0.5
			var col: Color = Color(0.79, 0.62, 0.38).lerp(Color(0.93, 0.78, 0.52), ring)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _on_peel_chisel_selected(idx: int) -> void:
	_peel_chisel_type = idx
	if _peel_chisel_blade_mi == null:
		return
	var b_mat: Material = _peel_chisel_blade_mi.mesh.surface_get_material(0) if _peel_chisel_blade_mi.mesh != null else null
	if idx == 0:
		var b_box := BoxMesh.new()
		b_box.size = Vector3(0.105, 0.22, 0.018)
		b_box.material = b_mat
		_peel_chisel_blade_mi.mesh = b_box
	elif idx == 1:
		var prism := PrismMesh.new()
		prism.size = Vector3(0.085, 0.22, 0.020)
		prism.material = b_mat
		_peel_chisel_blade_mi.mesh = prism
	else:
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.045
		cyl.bottom_radius = 0.045
		cyl.height = 0.22
		cyl.material = b_mat
		_peel_chisel_blade_mi.mesh = cyl

func _on_peel_ui_reset_pressed() -> void:
	if _sawing_active:
		_reset_interactive_sawing()
	else:
		_reset_interactive_peeling_log()

func _on_peel_ui_next_pressed() -> void:
	if _tunduk_bending_active:
		_finish_interactive_tunduk_bending()
	elif _branch_trim_active:
		_finish_interactive_branch_trimming()
	elif _sawing_active:
		_finish_interactive_sawing()
	else:
		_finish_interactive_peeling()

func _reset_interactive_peeling_log() -> void:
	_peel_radii.clear()
	for i: int in range(PEEL_SLICE_COUNT):
		_peel_radii.append(PEEL_R_BARK)
	_rebuild_peel_log_mesh()
	if _peel_ui != null:
		_peel_ui.set("is_sawing_mode", false)
		_peel_ui.set("peeled_percent", 0)
		_peel_ui.queue_redraw()

func _start_interactive_peeling() -> void:
	_peeling_active = true
	_sawing_active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _mill_work_log != null:
		_mill_work_log.visible = false
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)
		hotbar_ui.visible = false
	if _peel_ui != null:
		_peel_ui.set("is_sawing_mode", false)
		_peel_ui.visible = true
	if _saw_stage_root != null:
		_saw_stage_root.visible = false
	if _peel_stage_root != null:
		_peel_stage_root.visible = true
	_reset_interactive_peeling_log()

func _finish_interactive_peeling() -> void:
	if not _peeling_active:
		return
	_peeling_active = false
	_mill_has_raw_log = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _peel_stage_root != null:
		_peel_stage_root.visible = false
	if _peel_ui != null:
		_peel_ui.visible = false
	if hotbar_ui != null:
		hotbar_ui.visible = true
	_spawn_peeled_log_on_stack()

func _start_interactive_sawing() -> bool:
	if _carried_peeled_count <= 0 or _peeling_active or _sawing_active:
		return false
	_carried_peeled_count -= 1
	_rebuild_carried_logs_visual()
	_sawing_active = true
	_peeling_active = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)
		hotbar_ui.visible = false
	if _peel_stage_root != null:
		_peel_stage_root.visible = false
	if _saw_stage_root != null:
		_saw_stage_root.visible = true
	_reset_interactive_sawing()
	if _peel_ui != null:
		_peel_ui.set("is_sawing_mode", true)
		_peel_ui.visible = true
		_peel_ui.queue_redraw()
	return true

func _reset_interactive_sawing() -> void:
	_saw_current_line = 0
	_saw_line_progress = 0.0
	_saw_cur_rot_deg = 0.0
	_saw_rot_target_deg = 0.0
	_saw_prev_mouse_pos = get_viewport().get_mouse_position()
	if _saw_log_holder != null:
		_saw_log_holder.rotation_degrees = Vector3.ZERO
	if _saw_round_log_mi != null:
		_saw_round_log_mi.visible = true
		_saw_round_log_mi.mesh = _build_vertical_saw_log_mesh(0)
	if _saw_rect_beam_l != null:
		_saw_rect_beam_l.visible = false
	if _saw_rect_beam_r != null:
		_saw_rect_beam_r.visible = false
	_restore_saw_line_dashes(0.11)
	if _peel_ui != null:
		_peel_ui.set("is_sawing_mode", true)
		_peel_ui.set("current_saw_line", 1)
		_peel_ui.set("peeled_percent", 0)
		_peel_ui.queue_redraw()

func _restore_saw_line_dashes(line_x: float) -> void:
	if _saw_line_0_node == null:
		return
	_saw_line_0_node.position = Vector3(line_x, 0.0, 0.0)
	_saw_line_0_node.visible = true
	for ch: Node in _saw_line_0_node.get_children():
		(ch as Node3D).visible = true
	if _saw_active_tool != null:
		_saw_active_tool.position = Vector3(line_x, 0.46, 0.24)

func _update_interactive_sawing(delta: float) -> void:
	_step_saw_with_mouse_pos(get_viewport().get_mouse_position(), delta)

func _step_saw_with_mouse_pos(mpos: Vector2, delta: float) -> void:
	var mouse_delta: Vector2 = mpos - _saw_prev_mouse_pos
	_saw_prev_mouse_pos = mpos
	
	# 1. If the vertical log is rotating 90° clockwise between side cuts, animate the rotation smoothly!
	if absf(_saw_cur_rot_deg - _saw_rot_target_deg) > 0.5:
		_saw_cur_rot_deg = move_toward(_saw_cur_rot_deg, _saw_rot_target_deg, delta * 240.0)
		if _saw_log_holder != null:
			_saw_log_holder.rotation_degrees.y = _saw_cur_rot_deg
		if absf(_saw_cur_rot_deg - _saw_rot_target_deg) <= 0.5:
			_saw_cur_rot_deg = _saw_rot_target_deg
			if _saw_log_holder != null:
				_saw_log_holder.rotation_degrees.y = _saw_cur_rot_deg
			_restore_saw_line_dashes(0.11)
		return
	
	# 2. Check if the mouse cursor is actually ON the active vertical cut line!
	# (If the player clicks or moves the mouse in another place away from the line, it does NOT saw!)
	if _saw_line_0_node == null or camera == null:
		return
	var top_w: Vector3 = _saw_line_0_node.to_global(Vector3(0.0, 0.48, 0.0))
	var bot_w: Vector3 = _saw_line_0_node.to_global(Vector3(0.0, -0.48, 0.0))
	var scr_top: Vector2 = camera.unproject_position(top_w)
	var scr_bot: Vector2 = camera.unproject_position(bot_w)
	var line_scr_x: float = (scr_top.x + scr_bot.x) * 0.5
	var min_scr_y: float = minf(scr_top.y, scr_bot.y) - 24.0
	var max_scr_y: float = maxf(scr_top.y, scr_bot.y) + 24.0
	var line_pixel_h: float = maxf(80.0, absf(scr_bot.y - scr_top.y))
	
	var is_mouse_on_line: bool = (absf(mpos.x - line_scr_x) <= 28.0) and (mpos.y >= min_scr_y and mpos.y <= max_scr_y)
	var saw_advance: float = 0.0
	if is_mouse_on_line and mouse_delta.length() > 0.3:
		saw_advance = (absf(mouse_delta.y) + absf(mouse_delta.x) * 0.35) / (line_pixel_h * 0.85)
	
	if _saw_current_line < 5 and saw_advance > 0.0001:
		_saw_line_progress = minf(1.0, _saw_line_progress + saw_advance)
		
		# Hide dashes along the vertical line as the saw cuts down from top to bottom
		var total_children: int = _saw_line_0_node.get_children().size()
		var dash_cnt: int = total_children - 1
		var cut_dashes: int = int(floor(_saw_line_progress * float(dash_cnt)))
		for d_i: int in range(dash_cnt):
			# Child 0 is InnerCutPlane, children 1..dash_cnt are the vertical dashes
			(_saw_line_0_node.get_child(d_i + 1) as Node3D).visible = (d_i >= cut_dashes)
		
		var line_x: float = 0.0 if _saw_current_line == 4 else 0.11
		var saw_y: float = lerpf(0.46, -0.46, _saw_line_progress)
		var stroke_z: float = sin(_time * 32.0) * 0.07
		if _saw_active_tool != null:
			_saw_active_tool.position = Vector3(line_x, saw_y, 0.24 + stroke_z)
		
		_peel_shaving_accum += delta
		if _peel_shaving_accum >= 0.045:
			_peel_shaving_accum = 0.0
			if _saw_active_tool != null:
				_spawn_wood_chips(_saw_active_tool.global_position, Vector3(0.2, -0.3, 0.8).normalized())
		
		if _saw_line_progress >= 1.0:
			if _saw_current_line < 3:
				# Side cuts 0, 1, 2 -> slice off 1/4 side AND rotate 90° clockwise (repeats 3 times!)
				_saw_current_line += 1
				_saw_line_progress = 0.0
				if _saw_round_log_mi != null:
					_saw_round_log_mi.mesh = _build_vertical_saw_log_mesh(_saw_current_line)
				_saw_line_0_node.visible = false
				_saw_rot_target_deg = -90.0 * float(_saw_current_line)
			elif _saw_current_line == 3:
				# 4th side cut completed -> now we have an even square vertical timber!
				# Move the cut line to the exact vertical CENTER (x = 0.0) of the log!
				_saw_current_line = 4
				_saw_line_progress = 0.0
				if _saw_round_log_mi != null:
					_saw_round_log_mi.mesh = _build_vertical_saw_log_mesh(4)
				_restore_saw_line_dashes(0.0)
			else:
				# 5th (center) cut completed -> splits into 2 rectangular beams and exits!
				_saw_current_line = 5
				if _saw_round_log_mi != null:
					_saw_round_log_mi.visible = false
				if _saw_rect_beam_l != null:
					_saw_rect_beam_l.visible = true
				if _saw_rect_beam_r != null:
					_saw_rect_beam_r.visible = true
				_finish_interactive_sawing()
				return
		
		if _peel_ui != null:
			_peel_ui.set("current_saw_line", mini(5, _saw_current_line + 1))
			var pct: int = 100 if _saw_current_line >= 5 else int(round(_saw_line_progress * 100.0))
			_peel_ui.set("peeled_percent", pct)
			_peel_ui.queue_redraw()

func _finish_interactive_sawing() -> void:
	if not _sawing_active:
		return
	_sawing_active = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _saw_stage_root != null:
		_saw_stage_root.visible = false
	if _peel_ui != null:
		_peel_ui.visible = false
	if hotbar_ui != null:
		hotbar_ui.visible = true
	# Give the player 2 rectangular wooden beams/planks in their two arms for the yurt floor!
	_carried_plank_count += 2
	_rebuild_carried_logs_visual()

func _update_interactive_peeling(delta: float) -> void:
	if _peel_log_spinner != null:
		_peel_log_spinner.rotation.x += delta * 11.5
	
	var vp: Viewport = get_viewport()
	var vp_size: Vector2 = vp.get_visible_rect().size
	var mpos: Vector2 = vp.get_mouse_position()
	
	# Map mouse X/Y to chisel position below/against the spinning log
	var nx: float = clampf((mpos.x / maxf(1.0, vp_size.x)) * 2.0 - 1.0, -1.0, 1.0)
	var ny: float = clampf(1.0 - (mpos.y / maxf(1.0, vp_size.y)) * 2.0, -0.85, 0.85)
	var chisel_x: float = clampf(nx * 0.74, -0.68, 0.68)
	var pressing: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var target_tip_y: float = clampf(ny * 0.36 + (0.08 if pressing else 0.02), -0.28, -PEEL_R_MIN)
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		target_tip_y = -PEEL_R_WOOD + 0.01
	
	if _peel_chisel_node != null:
		var cur_p: Vector3 = _peel_chisel_node.position
		var next_x: float = lerpf(cur_p.x, chisel_x, clampf(delta * 16.0, 0.0, 1.0))
		var next_y: float = lerpf(cur_p.y, target_tip_y - 0.21, clampf(delta * 14.0, 0.0, 1.0))
		_peel_chisel_node.position = Vector3(next_x, next_y, 0.04)
	
	var actual_tip_y: float = _peel_chisel_node.position.y + 0.21 if _peel_chisel_node != null else target_tip_y
	var actual_x: float = _peel_chisel_node.position.x if _peel_chisel_node != null else chisel_x
	
	# Check if the chisel tip contacts any slice of the spinning log
	var total_len: float = 1.32
	var half_len: float = total_len * 0.5
	var brush_half_w: float = 0.145
	var modified: bool = false
	
	for i: int in range(PEEL_SLICE_COUNT):
		var sx: float = lerpf(-half_len, half_len, float(i) / float(PEEL_SLICE_COUNT - 1))
		var dx: float = absf(sx - actual_x)
		if dx <= brush_half_w and actual_tip_y >= -(PEEL_R_BARK + 0.06):
			# Simply strip the dark bark cleanly down to PEEL_R_WOOD!
			if _peel_radii[i] > PEEL_R_WOOD:
				_peel_radii[i] = PEEL_R_WOOD
				modified = true
	
	if modified:
		_rebuild_peel_log_mesh()
		_peel_shaving_accum += delta
		if _peel_shaving_accum >= 0.045:
			_peel_shaving_accum = 0.0
			var world_tip: Vector3 = _peel_chisel_node.to_global(Vector3(0.0, 0.21, 0.05))
			_spawn_wood_chips(world_tip, Vector3(0.0, -0.4, 0.8).normalized())
	
	var peeled_slices: int = 0
	for r_val: float in _peel_radii:
		if r_val < PEEL_R_BARK - 0.032:
			peeled_slices += 1
	var pct: int = mini(100, int(round(float(peeled_slices) / float(max(1, PEEL_SLICE_COUNT - 2)) * 100.0)))
	if _peel_ui != null:
		_peel_ui.set("peeled_percent", pct)
		_peel_ui.queue_redraw()
	# Automatically exit back into the real game as soon as the bark is peeled!
	if peeled_slices >= PEEL_SLICE_COUNT - 2:
		_finish_interactive_peeling()

func _rebuild_peel_log_mesh() -> void:
	if _peel_log_mesh_inst == null or _peel_radii.size() < 2:
		return
	var segs: int = 22
	var total_len: float = 1.32
	var half_len: float = total_len * 0.5
	
	var st_bark := SurfaceTool.new()
	st_bark.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_bark.set_material(_peel_bark_mat)
	var has_bark: bool = false
	
	var st_wood := SurfaceTool.new()
	st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_wood.set_material(_peel_wood_mat)
	var has_wood: bool = false
	
	for i: int in range(PEEL_SLICE_COUNT - 1):
		var x0: float = lerpf(-half_len, half_len, float(i) / float(PEEL_SLICE_COUNT - 1))
		var x1: float = lerpf(-half_len, half_len, float(i + 1) / float(PEEL_SLICE_COUNT - 1))
		var r0: float = _peel_radii[i]
		var r1: float = _peel_radii[i + 1]
		var is_peeled_seg: bool = (r0 < PEEL_R_BARK - 0.025 or r1 < PEEL_R_BARK - 0.025)
		var st_cur: SurfaceTool = st_wood if is_peeled_seg else st_bark
		if is_peeled_seg:
			has_wood = true
		else:
			has_bark = true
		
		for s: int in range(segs):
			var a0: float = float(s) * TAU / float(segs)
			var a1: float = float(s + 1) * TAU / float(segs)
			var v00 := Vector3(x0, cos(a0) * r0, sin(a0) * r0)
			var v10 := Vector3(x1, cos(a0) * r1, sin(a0) * r1)
			var v11 := Vector3(x1, cos(a1) * r1, sin(a1) * r1)
			var v01 := Vector3(x0, cos(a1) * r0, sin(a1) * r0)
			var n0 := Vector3(0.0, cos(a0), sin(a0))
			var n1 := Vector3(0.0, cos(a1), sin(a1))
			st_cur.set_normal(n0); st_cur.add_vertex(v00)
			st_cur.set_normal(n1); st_cur.add_vertex(v11)
			st_cur.set_normal(n0); st_cur.add_vertex(v10)
			st_cur.set_normal(n0); st_cur.add_vertex(v00)
			st_cur.set_normal(n1); st_cur.add_vertex(v01)
			st_cur.set_normal(n1); st_cur.add_vertex(v11)
	
	# End caps at -half_len and +half_len
	for end_i: int in [0, PEEL_SLICE_COUNT - 1]:
		var ex: float = -half_len if end_i == 0 else half_len
		var er: float = _peel_radii[end_i]
		var enrm := Vector3(-1.0 if end_i == 0 else 1.0, 0.0, 0.0)
		var center_v := Vector3(ex, 0.0, 0.0)
		has_wood = true
		for s: int in range(segs):
			var a0: float = float(s) * TAU / float(segs)
			var a1: float = float(s + 1) * TAU / float(segs)
			var p0 := Vector3(ex, cos(a0) * er, sin(a0) * er)
			var p1 := Vector3(ex, cos(a1) * er, sin(a1) * er)
			st_wood.set_normal(enrm); st_wood.add_vertex(center_v)
			if end_i == 0:
				st_wood.set_normal(enrm); st_wood.add_vertex(p1)
				st_wood.set_normal(enrm); st_wood.add_vertex(p0)
			else:
				st_wood.set_normal(enrm); st_wood.add_vertex(p0)
				st_wood.set_normal(enrm); st_wood.add_vertex(p1)
	
	var arr_mesh := ArrayMesh.new()
	if has_bark:
		st_bark.commit(arr_mesh)
	if has_wood:
		st_wood.commit(arr_mesh)
	_peel_log_mesh_inst.mesh = arr_mesh

func _update_mill_processing(delta: float) -> void:
	if mill_container == null:
		return
	if _mill_strip_timer > 0.0:
		_mill_strip_timer = maxf(0.0, _mill_strip_timer - delta)
		var ratio_left: float = clampf(_mill_strip_timer / MILL_STRIP_DURATION, 0.0, 1.0)
		if _mill_bark_shell != null:
			_mill_bark_shell.visible = (ratio_left > 0.02)
			_mill_bark_shell.scale = Vector3(1.0, maxf(0.02, ratio_left), 1.0)
			_mill_bark_shell.position = Vector3(0.0, 0.0, -(1.0 - ratio_left) * 1.10)
		
		_mill_chip_accum += delta
		if _mill_chip_accum >= 0.18:
			_mill_chip_accum = 0.0
			_spawn_wood_chips(mill_container.global_position + Vector3(0.0, 0.55, 0.0), Vector3.UP)
		
		if _mill_timer_sprite != null:
			_mill_timer_sprite.visible = true
			_mill_timer_sprite.texture = _make_mill_timer_texture(_mill_strip_timer, MILL_STRIP_DURATION)
		if hotbar_ui != null:
			hotbar_ui.set_mill_timer_status(_mill_strip_timer, MILL_STRIP_DURATION, 0)
		
		if _mill_strip_timer <= 0.0:
			_spawn_peeled_log_on_stack()
			if _mill_work_log != null:
				_mill_work_log.visible = false
			if _mill_timer_sprite != null:
				_mill_timer_sprite.visible = false
			if hotbar_ui != null:
				hotbar_ui.set_mill_timer_status(0.0, MILL_STRIP_DURATION, 0)
	else:
		if hotbar_ui != null and hotbar_ui.mill_timer_left > 0.0:
			hotbar_ui.set_mill_timer_status(0.0, MILL_STRIP_DURATION, 0)

func _spawn_peeled_log_on_stack() -> void:
	# Place the finished peeled log directly onto the yellow glowing rectangle (MillGlowRect) so the player can pick it back up into their hands!
	if mill_container == null:
		return
	var is_giant_log: bool = _mill_log_is_giant
	_mill_log_is_giant = false
	var glow_node: Node3D = mill_container.get_node_or_null("MillGlowRect") as Node3D
	var rect_world: Vector3 = glow_node.global_position if glow_node != null else (mill_container.global_position + Vector3(1.5, 0.0, 0.4))
	var piece_h: float = 1.95 if is_giant_log else 0.95
	var rp: float = 0.155 if is_giant_log else 0.145
	var offset_idx: int = _mill_peeled_count % 3
	var spawn_pos: Vector3 = rect_world + Vector3((float(offset_idx) - 1.0) * 0.34, 0.17, 0.0)
	
	var peeled_mat := StandardMaterial3D.new()
	peeled_mat.albedo_color = Color(0.95, 0.81, 0.52)
	peeled_mat.roughness = 0.68
	
	var piece_node := Node3D.new()
	piece_node.name = "PeeledLogOnRect_" + str(_mill_peeled_count)
	trees_container.add_child(piece_node)
	var b_rot: Basis = Basis.from_euler(Vector3(PI * 0.5, mill_container.rotation.y, 0.0))
	piece_node.global_transform = Transform3D(b_rot, spawn_pos - b_rot.y.normalized() * (piece_h * 0.5))
	
	var trunk_mi := MeshInstance3D.new()
	trunk_mi.name = "Trunk"
	var cyl := CylinderMesh.new()
	cyl.bottom_radius = rp
	cyl.top_radius = rp
	cyl.height = piece_h
	cyl.radial_segments = 14
	cyl.material = peeled_mat
	trunk_mi.mesh = cyl
	trunk_mi.position = Vector3(0.0, piece_h * 0.5, 0.0)
	piece_node.add_child(trunk_mi)
	
	var outline_mi := MeshInstance3D.new()
	outline_mi.name = "LogWhiteOutline"
	var out_cyl := CylinderMesh.new()
	out_cyl.bottom_radius = rp + 0.045
	out_cyl.top_radius = rp + 0.045
	out_cyl.height = piece_h + 0.06
	out_cyl.radial_segments = 14
	var out_mat := StandardMaterial3D.new()
	out_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	out_mat.cull_mode = BaseMaterial3D.CULL_FRONT
	out_mat.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	out_cyl.material = out_mat
	outline_mi.mesh = out_cyl
	outline_mi.position = Vector3(0.0, piece_h * 0.5, 0.0)
	outline_mi.visible = false
	piece_node.add_child(outline_mi)
	
	tree_log_caps(piece_node, outline_mi.position, rp, rp, piece_h)
	_trees.append({
		"node": piece_node,
		"hp": 0,
		"max_hp": 1,
		"phase": 0.0,
		"bar": null,
		"falling": true,
		"fall_t": 1.0,
		"landed": true,
		"is_log_piece": true,
		"is_peeled_log": true,
		"is_giant_tree": is_giant_log,
		"piece_len": piece_h,
		"fall_axis": Vector3.RIGHT,
		"base_basis": b_rot,
		"base_origin": piece_node.global_position,
		"collider": null,
		"hits": 0,
		"trunk_r": rp,
		"picked_up": false,
		"outline_mesh": outline_mi,
	})
	_mill_peeled_count += 1

func _setup_chest() -> void:
	if _chest_node != null:
		return
	var old_tor: Node3D = yurt_node.get_node_or_null("TorBackWall") as Node3D
	if old_tor != null:
		old_tor.visible = false
	
	_chest_node = _load_gltf_model(WOOD_CHEST_PATH)
	if _chest_node == null:
		_chest_node = Node3D.new()
	_chest_node.name = "StorageChest"
	# Placed inside the Yurt at the place of honor (Төр) facing the entrance doorway (+Z)
	_chest_node.position = Vector3(0.0, 0.0, -2.15)
	_chest_node.rotation_degrees = Vector3.ZERO
	yurt_node.add_child(_chest_node)
	
	# Warm cream-ivory material on the 3D chest body so it matches the photo under yurt lighting
	var warm_ivory := StandardMaterial3D.new()
	warm_ivory.albedo_color = Color(0.86, 0.78, 0.63)
	warm_ivory.roughness = 0.65
	var all_c_meshes: Array[MeshInstance3D] = []
	_collect_meshes(_chest_node, all_c_meshes)
	for cm: MeshInstance3D in all_c_meshes:
		if cm.name.begins_with("Medallion") or cm.name.begins_with("Keyhole"):
			cm.visible = false
		else:
			cm.material_override = warm_ivory
	
	# High-resolution carved Kazakh/Kyrgyz ram-horn front panel texture (matching reference photo!)
	var vp := SubViewport.new()
	vp.name = "ChestFrontViewport"
	vp.size = Vector2i(800, 420)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_chest_node.add_child(vp)
	
	var canvas_ctrl := Control.new()
	canvas_ctrl.set_script(CHEST_FRONT_CANVAS_SCRIPT)
	vp.add_child(canvas_ctrl)
	
	var front_quad := MeshInstance3D.new()
	front_quad.name = "ChestCarvedFrontQuad"
	var qm := QuadMesh.new()
	qm.size = Vector2(1.36, 0.52)
	var fmat := StandardMaterial3D.new()
	fmat.albedo_texture = vp.get_texture()
	fmat.roughness = 0.65
	qm.material = fmat
	front_quad.mesh = qm
	front_quad.position = Vector3(0.0, 0.53, 0.436)
	_chest_node.add_child(front_quad)
	
	_chest_items_root = Node3D.new()
	_chest_items_root.name = "ChestStoredItems"
	_chest_items_root.position = Vector3(0.0, 0.94, 0.0)
	_chest_node.add_child(_chest_items_root)
	
	_chest_label = Label3D.new()
	_chest_label.name = "ChestLabel3D"
	_chest_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_chest_label.position = Vector3(0.0, 1.38, 0.0)
	_chest_label.font_size = 38
	_chest_label.outline_size = 10
	_chest_label.modulate = Color(1.0, 0.95, 0.76, 1.0)
	_chest_label.text = "Сундук: 0 (F)"
	_chest_node.add_child(_chest_label)

func _setup_yurt_plank_floor_blueprint() -> void:
	# Circular yurt plank floor on the open meadow to the right of the signboard:
	# The planks themselves are invisible (transparent), and ONLY their edges glow!
	var floor_root := Node3D.new()
	floor_root.name = "YurtPlankFloorBlueprint"
	floor_root.position = Vector3(8.35, 0.032, 2.25)
	add_child(floor_root)
	_yurt_floor_root = floor_root
	_yurt_floor_plank_slots.clear()
	_yurt_floor_filled_count = 0
	
	var edge_mat := StandardMaterial3D.new()
	edge_mat.albedo_color = Color(1.0, 0.96, 0.62)
	edge_mat.roughness = 0.20
	edge_mat.emission_enabled = true
	edge_mat.emission = Color(1.0, 0.80, 0.18)
	edge_mat.emission_energy_multiplier = 3.4
	
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(edge_mat)
	
	var radius: float = 3.12
	var plank_pitch: float = 0.44
	var gap: float = 0.045
	var edge_w: float = 0.032
	var edge_h: float = 0.026
	
	# 1. Outer glowing circular rim around the plank floor
	var rim_segs: int = 64
	for i: int in range(rim_segs):
		var a0: float = float(i) * TAU / float(rim_segs)
		var a1: float = float(i + 1) * TAU / float(rim_segs)
		var p0 := Vector3(cos(a0) * (radius + 0.03), 0.0, sin(a0) * (radius + 0.03))
		var p1 := Vector3(cos(a1) * (radius + 0.03), 0.0, sin(a1) * (radius + 0.03))
		_add_glowing_edge_beam(st, p0, p1, edge_w * 1.15, edge_h)
	
	# 2. Individual planks across the circular floor (planks invisible, only their 4 perimeter edges glow!)
	var num_rows: int = int(floor((radius * 2.0) / plank_pitch))
	var half_rows: int = int(floor(float(num_rows) / 2.0))
	for r_idx: int in range(-half_rows, half_rows + 1):
		var z_center: float = float(r_idx) * plank_pitch
		var z0: float = z_center - (plank_pitch - gap) * 0.5
		var z1: float = z_center + (plank_pitch - gap) * 0.5
		if absf(z0) >= radius * 0.96 or absf(z1) >= radius * 0.96:
			continue
		var max_x0: float = sqrt(maxf(0.0, radius * radius - z0 * z0)) - 0.04
		var max_x1: float = sqrt(maxf(0.0, radius * radius - z1 * z1)) - 0.04
		var half_span_x: float = minf(max_x0, max_x1)
		if half_span_x < 0.35:
			continue
		
		# Split each long row into 2 or 3 staggered planks with glowing cross-joints
		var pieces_in_row: int = 3 if half_span_x > 2.1 else (2 if half_span_x > 1.1 else 1)
		var total_w: float = half_span_x * 2.0
		var shift: float = 0.22 if (abs(r_idx) % 2 == 1 and pieces_in_row > 1) else -0.18
		
		var splits: Array[float] = [-half_span_x]
		if pieces_in_row == 2:
			splits.append(clampf(shift, -half_span_x * 0.45, half_span_x * 0.45))
		elif pieces_in_row == 3:
			splits.append(clampf(-total_w * 0.18 + shift * 0.5, -half_span_x * 0.65, -0.1))
			splits.append(clampf(total_w * 0.18 + shift * 0.5, 0.1, half_span_x * 0.65))
		splits.append(half_span_x)
		
		for p_i: int in range(splits.size() - 1):
			var x_start: float = splits[p_i] + (gap * 0.5 if p_i > 0 else 0.0)
			var x_end: float = splits[p_i + 1] - (gap * 0.5 if p_i < splits.size() - 2 else 0.0)
			if x_end - x_start < 0.20:
				continue
			var c00 := Vector3(x_start, 0.0, z0)
			var c10 := Vector3(x_end, 0.0, z0)
			var c11 := Vector3(x_end, 0.0, z1)
			var c01 := Vector3(x_start, 0.0, z1)
			# 4 glowing edges of this individual plank (interior stays 100% transparent!)
			_add_glowing_edge_beam(st, c00, c10, edge_w, edge_h)
			_add_glowing_edge_beam(st, c10, c11, edge_w, edge_h)
			_add_glowing_edge_beam(st, c11, c01, edge_w, edge_h)
			_add_glowing_edge_beam(st, c01, c00, edge_w, edge_h)
			_yurt_floor_plank_slots.append({
				"center": Vector3((x_start + x_end) * 0.5, 0.015, (z0 + z1) * 0.5),
				"size": Vector3(x_end - x_start, 0.04, z1 - z0),
			})
	
	var edges_mi := MeshInstance3D.new()
	edges_mi.name = "GlowingPlankEdges"
	edges_mi.mesh = st.commit()
	edges_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	floor_root.add_child(edges_mi)
	
	var floor_light := OmniLight3D.new()
	floor_light.name = "PlankFloorGlowLight"
	floor_light.position = Vector3(0.0, 0.55, 0.0)
	floor_light.light_color = Color(1.0, 0.85, 0.25)
	floor_light.light_energy = 1.35
	floor_light.omni_range = 4.2
	floor_root.add_child(floor_light)
	
	var planks_holder := Node3D.new()
	planks_holder.name = "PlacedPlanksHolder"
	floor_root.add_child(planks_holder)
	
	# Start Yurt Plank Floor at 0% (no pre-filled planks!)
	_yurt_floor_filled_count = 0
	
	_yurt_floor_label = Label3D.new()
	_yurt_floor_label.name = "YurtFloorStatusLabel"
	_yurt_floor_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_yurt_floor_label.position = Vector3(0.0, 1.35, 0.0)
	_yurt_floor_label.font_size = 38
	_yurt_floor_label.outline_size = 10
	_yurt_floor_label.modulate = Color(1.0, 0.95, 0.68, 1.0)
	_yurt_floor_label.text = "Пол юрты: 0%"
	floor_root.add_child(_yurt_floor_label)

func _spawn_single_floor_plank_mesh(slot_idx: int) -> void:
	if _yurt_floor_root == null or slot_idx < 0 or slot_idx >= _yurt_floor_plank_slots.size():
		return
	var holder: Node3D = _yurt_floor_root.get_node_or_null("PlacedPlanksHolder") as Node3D
	if holder == null:
		holder = _yurt_floor_root
	if _peel_wood_mat == null:
		_peel_wood_mat = StandardMaterial3D.new()
		_peel_wood_mat.albedo_texture = _make_peel_wood_grain_texture()
		_peel_wood_mat.roughness = 0.68
		_peel_wood_mat.uv1_triplanar = true
		_peel_wood_mat.uv1_scale = Vector3(3.0, 3.0, 3.0)
	var slot: Dictionary = _yurt_floor_plank_slots[slot_idx]
	var plank_mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = slot["size"] as Vector3
	b.material = _peel_wood_mat
	plank_mi.mesh = b
	plank_mi.position = slot["center"] as Vector3
	holder.add_child(plank_mi)

func _make_circular_plank_floor_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 256
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fn := FastNoiseLite.new()
	fn.seed = 912
	fn.frequency = 0.08
	for y: int in range(h):
		var plank_row: int = int(floor(float(y) / 18.0))
		var seam_y: int = y % 18
		var cross_x: int = (128 + (plank_row * 67) % 140) % 256
		for x: int in range(w):
			if seam_y == 0 or seam_y == 1 or abs(x - cross_x) <= 1:
				img.set_pixel(x, y, Color(0.36, 0.23, 0.11))
			else:
				var g: float = fn.get_noise_2d(float(x) * 0.35, float(y) * 1.8) * 0.5 + 0.5
				var tone: float = float((plank_row * 13) % 5) * 0.025
				var col: Color = Color(0.76 - tone, 0.58 - tone, 0.34 - tone * 0.5).lerp(Color(0.92, 0.76, 0.48), g)
				img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _on_yurt_floor_completed() -> void:
	if _yurt_floor_completed or _yurt_floor_root == null:
		return
	_yurt_floor_completed = true
	
	# 1. Hide rectangular plank slots & glowing yellow floor outline, and replace with a smooth ROUND circular plank floor!
	var edges_node: Node3D = _yurt_floor_root.get_node_or_null("GlowingPlankEdges") as Node3D
	if edges_node != null:
		edges_node.visible = false
	var holder: Node3D = _yurt_floor_root.get_node_or_null("PlacedPlanksHolder") as Node3D
	if holder != null:
		holder.visible = false
	
	var round_floor_mat := StandardMaterial3D.new()
	round_floor_mat.albedo_texture = _make_circular_plank_floor_texture()
	round_floor_mat.roughness = 0.72
	round_floor_mat.uv1_triplanar = true
	round_floor_mat.uv1_scale = Vector3(0.32, 0.32, 0.32)
	
	var round_disk := MeshInstance3D.new()
	round_disk.name = "FinishedCircularYurtFloor"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 3.14
	cyl.bottom_radius = 3.16
	cyl.height = 0.075
	cyl.radial_segments = 64
	cyl.material = round_floor_mat
	round_disk.mesh = cyl
	round_disk.position = Vector3(0.0, 0.02, 0.0)
	_yurt_floor_root.add_child(round_disk)
	
	var rim_mat := StandardMaterial3D.new()
	rim_mat.albedo_color = Color(0.46, 0.28, 0.14)
	rim_mat.roughness = 0.82
	var rim_mi := MeshInstance3D.new()
	var rim_tor := TorusMesh.new()
	rim_tor.inner_radius = 3.08
	rim_tor.outer_radius = 3.20
	rim_tor.rings = 48
	rim_tor.ring_segments = 12
	rim_tor.material = rim_mat
	rim_mi.mesh = rim_tor
	rim_mi.position = Vector3(0.0, 0.035, 0.0)
	_yurt_floor_root.add_child(rim_mi)
	
	# 2. Spawn the Red Kerege Lattice Wall Blueprint with Glowing Edges!
	_spawn_kerege_wall_blueprint()
	if _yurt_floor_label != null:
		_yurt_floor_label.position = Vector3(0.0, 2.55, 0.0)
		_yurt_floor_label.modulate = Color(1.0, 0.55, 0.45, 1.0)
		_yurt_floor_label.text = "Пол готов! Эскиз стен (кереге)"

func _spawn_kerege_wall_blueprint() -> void:
	if _yurt_floor_root == null or _kerege_blueprint_root != null:
		return
	_kerege_blueprint_root = Node3D.new()
	_kerege_blueprint_root.name = "KeregeWallBlueprint"
	_yurt_floor_root.add_child(_kerege_blueprint_root)
	
	# Semi-transparent red wood core of the kerege poles
	var red_core_mat := StandardMaterial3D.new()
	red_core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	red_core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red_core_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	red_core_mat.albedo_color = Color(0.82, 0.12, 0.10, 0.26)
	
	# Bright glowing red-orange edges of every kerege pole ("из красных палок (кереге) и чтобы там тоже светились края")
	var red_edge_mat := StandardMaterial3D.new()
	red_edge_mat.albedo_color = Color(1.0, 0.34, 0.20)
	red_edge_mat.roughness = 0.20
	red_edge_mat.emission_enabled = true
	red_edge_mat.emission = Color(1.0, 0.18, 0.08)
	red_edge_mat.emission_energy_multiplier = 3.8
	
	var st_core := SurfaceTool.new(); st_core.begin(Mesh.PRIMITIVE_TRIANGLES); st_core.set_material(red_core_mat)
	var st_edge := SurfaceTool.new(); st_edge.begin(Mesh.PRIMITIVE_TRIANGLES); st_edge.set_material(red_edge_mat)
	
	var r_wall: float = 3.04
	var h_bot: float = 0.06
	var h_top: float = 2.04
	var door_gap_ang: float = 0.26
	var arc_span: float = TAU - door_gap_ang * 2.0
	var num_poles: int = 28
	var twist_ang: float = 0.56
	var steps_per_pole: int = 8
	
	# 1. Diagonal intersecting Kerege lattice poles (both clockwise and counter-clockwise)
	_kerege_pole_slots.clear()
	_kerege_filled_count = 0
	for dir_s: float in [-1.0, 1.0]:
		for p_i: int in range(num_poles):
			var base_t: float = (float(p_i) + 0.5) / float(num_poles)
			var start_ang: float = door_gap_ang + base_t * arc_span
			var pole_pts: Array[Vector3] = []
			for s_i: int in range(steps_per_pole):
				var f0: float = float(s_i) / float(steps_per_pole)
				var f1: float = float(s_i + 1) / float(steps_per_pole)
				var a0: float = start_ang + dir_s * (f0 - 0.5) * twist_ang
				var a1: float = start_ang + dir_s * (f1 - 0.5) * twist_ang
				# Keep doorway at +Z (angle near 0 / TAU) open!
				if a0 < door_gap_ang or a0 > TAU - door_gap_ang or a1 < door_gap_ang or a1 > TAU - door_gap_ang:
					continue
				var y0: float = lerpf(h_bot, h_top, f0)
				var y1: float = lerpf(h_bot, h_top, f1)
				var pt0 := Vector3(sin(a0) * r_wall, y0, cos(a0) * r_wall)
				var pt1 := Vector3(sin(a1) * r_wall, y1, cos(a1) * r_wall)
				if pole_pts.is_empty():
					pole_pts.append(pt0)
				pole_pts.append(pt1)
				var rad_nrm := Vector3(sin((a0 + a1) * 0.5), 0.0, cos((a0 + a1) * 0.5)).normalized()
				_add_kerege_pole_segment_with_glowing_edges(st_core, st_edge, pt0, pt1, rad_nrm, 0.044, 0.014)
			if pole_pts.size() >= 2:
				_kerege_pole_slots.append({"pts": pole_pts})
	
	# 2. Top & Bottom circular rim bands + 2 Doorway vertical posts (all red with glowing edges!)
	var ring_segs: int = 56
	for r_i: int in range(ring_segs):
		var a0: float = door_gap_ang + (float(r_i) / float(ring_segs)) * arc_span
		var a1: float = door_gap_ang + (float(r_i + 1) / float(ring_segs)) * arc_span
		var nrm := Vector3(sin((a0 + a1) * 0.5), 0.0, cos((a0 + a1) * 0.5)).normalized()
		for ry: float in [h_bot, h_top]:
			var rp0 := Vector3(sin(a0) * r_wall, ry, cos(a0) * r_wall)
			var rp1 := Vector3(sin(a1) * r_wall, ry, cos(a1) * r_wall)
			_add_kerege_pole_segment_with_glowing_edges(st_core, st_edge, rp0, rp1, nrm, 0.055, 0.016)
	
	for d_ang: float in [door_gap_ang, TAU - door_gap_ang]:
		var dp_bot := Vector3(sin(d_ang) * r_wall, h_bot, cos(d_ang) * r_wall)
		var dp_top := Vector3(sin(d_ang) * r_wall, h_top, cos(d_ang) * r_wall)
		var dnrm := Vector3(sin(d_ang), 0.0, cos(d_ang)).normalized()
		_add_kerege_pole_segment_with_glowing_edges(st_core, st_edge, dp_bot, dp_top, dnrm, 0.07, 0.018)
	# Doorway lintel beam
	var dl0 := Vector3(sin(door_gap_ang) * r_wall, h_top, cos(door_gap_ang) * r_wall)
	var dl1 := Vector3(sin(TAU - door_gap_ang) * r_wall, h_top, cos(TAU - door_gap_ang) * r_wall)
	_add_kerege_pole_segment_with_glowing_edges(st_core, st_edge, dl0, dl1, Vector3(0, 0, 1), 0.07, 0.018)
	
	var core_mi := MeshInstance3D.new(); core_mi.name = "KeregeRedCore"; core_mi.mesh = st_core.commit(); _kerege_blueprint_root.add_child(core_mi)
	var edge_mi := MeshInstance3D.new(); edge_mi.name = "KeregeGlowingEdges"; edge_mi.mesh = st_edge.commit(); _kerege_blueprint_root.add_child(edge_mi)
	
	var poles_holder := Node3D.new()
	poles_holder.name = "PlacedKeregePolesHolder"
	_kerege_blueprint_root.add_child(poles_holder)
	
	# Start Kerege Wall at 0% (no pre-filled poles!)
	var total_k_slots: int = _kerege_pole_slots.size()
	_kerege_filled_count = 0
	if _yurt_floor_label != null:
		_yurt_floor_label.text = "Стены (кереге): 0%% (0/%d)" % total_k_slots
	
	var fl_light: OmniLight3D = _yurt_floor_root.get_node_or_null("PlankFloorGlowLight") as OmniLight3D
	if fl_light != null:
		fl_light.position = Vector3(0.0, 1.2, 0.0)
		fl_light.light_color = Color(1.0, 0.28, 0.16)
		fl_light.light_energy = 1.65
		fl_light.omni_range = 4.8

func _spawn_single_kerege_pole_mesh(slot_idx: int, is_red: bool) -> void:
	if _kerege_blueprint_root == null or slot_idx < 0 or slot_idx >= _kerege_pole_slots.size():
		return
	var holder: Node3D = _kerege_blueprint_root.get_node_or_null("PlacedKeregePolesHolder") as Node3D
	if holder == null:
		holder = _kerege_blueprint_root
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.88, 0.15, 0.12) if is_red else Color(0.92, 0.76, 0.48)
	pole_mat.roughness = 0.62
	var slot: Dictionary = _kerege_pole_slots[slot_idx]
	var pts: Array = slot["pts"]
	for i: int in range(pts.size() - 1):
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var seg_len: float = p0.distance_to(p1)
		if seg_len < 0.01:
			continue
		var seg_mi := MeshInstance3D.new()
		seg_mi.name = "KeregeInstalledPole_" + str(slot_idx) + "_" + str(i)
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.032
		cyl.bottom_radius = 0.032
		cyl.height = seg_len + 0.02
		cyl.radial_segments = 10
		cyl.material = pole_mat
		seg_mi.mesh = cyl
		var mid: Vector3 = (p0 + p1) * 0.5
		var up_v: Vector3 = (p1 - p0).normalized()
		var right_v: Vector3 = up_v.cross(Vector3.FORWARD if absf(up_v.dot(Vector3.UP)) > 0.95 else Vector3.UP).normalized()
		var fwd_v: Vector3 = right_v.cross(up_v).normalized()
		seg_mi.transform = Transform3D(Basis(right_v, up_v, fwd_v), mid)
		holder.add_child(seg_mi)

func _on_kerege_wall_completed() -> void:
	if _kerege_completed or _yurt_floor_root == null:
		return
	_kerege_completed = true
	if _kerege_blueprint_root != null:
		var k_edges: Node3D = _kerege_blueprint_root.get_node_or_null("KeregeGlowingEdges") as Node3D
		if k_edges != null:
			k_edges.visible = false
	_spawn_uuk_ceiling_blueprint()

func _spawn_uuk_ceiling_blueprint() -> void:
	if _yurt_floor_root == null or _uuk_blueprint_root != null:
		return
	_uuk_blueprint_root = Node3D.new()
	_uuk_blueprint_root.name = "UukCeilingBlueprint"
	_yurt_floor_root.add_child(_uuk_blueprint_root)
	
	var red_core_mat := StandardMaterial3D.new()
	red_core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	red_core_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red_core_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	red_core_mat.albedo_color = Color(0.84, 0.14, 0.12, 0.25)
	
	var red_edge_mat := StandardMaterial3D.new()
	red_edge_mat.albedo_color = Color(1.0, 0.36, 0.20)
	red_edge_mat.roughness = 0.20
	red_edge_mat.emission_enabled = true
	red_edge_mat.emission = Color(1.0, 0.22, 0.08)
	red_edge_mat.emission_energy_multiplier = 3.8
	
	var st_core := SurfaceTool.new(); st_core.begin(Mesh.PRIMITIVE_TRIANGLES); st_core.set_material(red_core_mat)
	var st_edge := SurfaceTool.new(); st_edge.begin(Mesh.PRIMITIVE_TRIANGLES); st_edge.set_material(red_edge_mat)
	
	var r_wall: float = 2.98
	var y_wall: float = 2.00
	var r_crown: float = 0.70
	var y_crown: float = 3.76
	var uuk_count: int = 36
	var segs_per_uuk: int = 6
	
	_uuk_pole_slots.clear()
	_uuk_filled_count = 0
	for u_i: int in range(uuk_count):
		var ang: float = float(u_i) * TAU / float(uuk_count)
		var dir_xz := Vector2(sin(ang), cos(ang))
		var u_pts: Array[Vector3] = []
		for s_i: int in range(segs_per_uuk + 1):
			var t: float = float(s_i) / float(segs_per_uuk)
			var r_cur: float = lerpf(r_wall, r_crown, t)
			# Straight conical Uuk rafter slope (NOT a hemisphere!), matching the prototype Yurt's UykPoles!
			var y_cur: float = lerpf(y_wall, y_crown, t) + sin(t * PI) * 0.03
			u_pts.append(Vector3(dir_xz.x * r_cur, y_cur, dir_xz.y * r_cur))
		for s_i: int in range(segs_per_uuk):
			var p0: Vector3 = u_pts[s_i]
			var p1: Vector3 = u_pts[s_i + 1]
			var out_n := Vector3(dir_xz.x, 0.45, dir_xz.y).normalized()
			_add_kerege_pole_segment_with_glowing_edges(st_core, st_edge, p0, p1, out_n, 0.042, 0.013)
		_uuk_pole_slots.append({"pts": u_pts})
	
	# Shanyrak / Tunduk top crown ring at y = y_crown
	var crown_segs: int = 32
	for c_i: int in range(crown_segs):
		var a0: float = float(c_i) * TAU / float(crown_segs)
		var a1: float = float(c_i + 1) * TAU / float(crown_segs)
		var cp0 := Vector3(sin(a0) * r_crown, y_crown, cos(a0) * r_crown)
		var cp1 := Vector3(sin(a1) * r_crown, y_crown, cos(a1) * r_crown)
		_add_kerege_pole_segment_with_glowing_edges(st_core, st_edge, cp0, cp1, Vector3.UP, 0.075, 0.018)
	
	var u_core_mi := MeshInstance3D.new(); u_core_mi.name = "UukRedCore"; u_core_mi.mesh = st_core.commit(); _uuk_blueprint_root.add_child(u_core_mi)
	var u_edge_mi := MeshInstance3D.new(); u_edge_mi.name = "UukGlowingEdges"; u_edge_mi.mesh = st_edge.commit(); _uuk_blueprint_root.add_child(u_edge_mi)
	
	var u_holder := Node3D.new()
	u_holder.name = "PlacedUukPolesHolder"
	_uuk_blueprint_root.add_child(u_holder)
	
	# Start Uuk Ceiling at 0% (no pre-filled poles!)
	_uuk_filled_count = 0
	if _yurt_floor_label != null:
		_yurt_floor_label.position = Vector3(0.0, 4.25, 0.0)
		_yurt_floor_label.text = "Потолок (уук): 0 / %d" % _uuk_pole_slots.size()

func _spawn_single_uuk_pole_mesh(slot_idx: int, is_red: bool) -> void:
	if _uuk_blueprint_root == null or slot_idx < 0 or slot_idx >= _uuk_pole_slots.size():
		return
	var holder: Node3D = _uuk_blueprint_root.get_node_or_null("PlacedUukPolesHolder") as Node3D
	if holder == null:
		holder = _uuk_blueprint_root
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.88, 0.15, 0.12) if is_red else Color(0.92, 0.76, 0.48)
	pole_mat.roughness = 0.60
	var slot: Dictionary = _uuk_pole_slots[slot_idx]
	var pts: Array = slot["pts"]
	for i: int in range(pts.size() - 1):
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var seg_len: float = p0.distance_to(p1)
		if seg_len < 0.01:
			continue
		var seg_mi := MeshInstance3D.new()
		seg_mi.name = "UukInstalledPole_" + str(slot_idx) + "_" + str(i)
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.030
		cyl.bottom_radius = 0.034
		cyl.height = seg_len + 0.02
		cyl.radial_segments = 10
		cyl.material = pole_mat
		seg_mi.mesh = cyl
		var mid: Vector3 = (p0 + p1) * 0.5
		var up_v: Vector3 = (p1 - p0).normalized()
		var right_v: Vector3 = up_v.cross(Vector3.FORWARD if absf(up_v.dot(Vector3.UP)) > 0.95 else Vector3.UP).normalized()
		var fwd_v: Vector3 = right_v.cross(up_v).normalized()
		seg_mi.transform = Transform3D(Basis(right_v, up_v, fwd_v), mid)
		holder.add_child(seg_mi)

func _place_pole_in_uuk() -> bool:
	if _uuk_blueprint_root == null or _uuk_completed or _uuk_filled_count >= _uuk_pole_slots.size():
		return false
	if _carried_red_pole_count <= 0 and _carried_clean_pole_count <= 0:
		return false
	var is_red: bool = false
	if _carried_red_pole_count > 0:
		_carried_red_pole_count -= 1
		is_red = true
	else:
		_carried_clean_pole_count -= 1
	_rebuild_carried_logs_visual()
	var batch_uuk: int = maxi(1, int(ceil(float(_uuk_pole_slots.size()) / 8.0)))
	for _b: int in range(batch_uuk):
		if _uuk_filled_count < _uuk_pole_slots.size():
			_spawn_single_uuk_pole_mesh(_uuk_filled_count, is_red)
			_uuk_filled_count += 1
	if _uuk_filled_count >= _uuk_pole_slots.size():
		_uuk_completed = true
		var u_core: Node3D = _uuk_blueprint_root.get_node_or_null("UukRedCore") as Node3D
		if u_core != null:
			u_core.visible = false
		var u_edges: Node3D = _uuk_blueprint_root.get_node_or_null("UukGlowingEdges") as Node3D
		if u_edges != null:
			u_edges.visible = false
		if _yurt_floor_root != null:
			var fl_light: OmniLight3D = _yurt_floor_root.get_node_or_null("PlankFloorGlowLight") as OmniLight3D
			if fl_light != null:
				fl_light.position = Vector3(0.0, 2.75, 0.0)
				fl_light.light_color = Color(1.0, 0.96, 0.88)
				fl_light.light_energy = 1.15
				fl_light.omni_range = 6.5
		if _yurt_floor_label != null:
			_yurt_floor_label.text = "Каркас готов! Иди по стрелкам к высокому дереву!"
		_spawn_arrows_to_giant_tree()
	else:
		if _yurt_floor_label != null:
			_yurt_floor_label.text = "Потолок (уук): %d / %d" % [_uuk_filled_count, _uuk_pole_slots.size()]
	return true

func _precomplete_floor_kerege_and_uuk_for_tunduk() -> void:
	# Complete 100% of the Floor, Kerege Wall, and Uuk Ceiling at start so ONLY the Tunduk remains!
	_on_yurt_floor_completed()
	while _kerege_filled_count < _kerege_pole_slots.size():
		_spawn_single_kerege_pole_mesh(_kerege_filled_count, true)
		_kerege_filled_count += 1
	_on_kerege_wall_completed()
	while _uuk_filled_count < _uuk_pole_slots.size():
		_spawn_single_uuk_pole_mesh(_uuk_filled_count, true)
		_uuk_filled_count += 1
	_uuk_completed = true
	if _uuk_blueprint_root != null:
		var u_core: Node3D = _uuk_blueprint_root.get_node_or_null("UukRedCore") as Node3D
		if u_core != null:
			u_core.visible = false
		var u_edges: Node3D = _uuk_blueprint_root.get_node_or_null("UukGlowingEdges") as Node3D
		if u_edges != null:
			u_edges.visible = false
	if _yurt_floor_root != null:
		var fl_light: OmniLight3D = _yurt_floor_root.get_node_or_null("PlankFloorGlowLight") as OmniLight3D
		if fl_light != null:
			fl_light.position = Vector3(0.0, 2.75, 0.0)
			fl_light.light_color = Color(1.0, 0.96, 0.88)
			fl_light.light_energy = 1.15
			fl_light.omni_range = 6.5
	if _yurt_floor_label != null:
		_yurt_floor_label.position = Vector3(0.0, 4.35, 0.0)
		_yurt_floor_label.text = "Остался только Түндүк! Сруби высокое дерево по стрелкам!"
	_spawn_arrows_to_giant_tree()

func _install_tunduk_on_yurt() -> bool:
	if (_carried_painted_tunduk_count + _carried_tunduk_count) <= 0 or _tunduk_installed or _yurt_floor_root == null:
		return false
	var was_painted: bool = false
	if _carried_painted_tunduk_count > 0:
		_carried_painted_tunduk_count -= 1
		was_painted = true
	else:
		_carried_tunduk_count -= 1
	_tunduk_installed = true
	_rebuild_carried_logs_visual()
	
	if _uuk_blueprint_root != null:
		var u_edges: Node3D = _uuk_blueprint_root.get_node_or_null("UukGlowingEdges") as Node3D
		if u_edges != null:
			u_edges.visible = false
	
	var tunduk_root := Node3D.new()
	tunduk_root.name = "InstalledTundukCrown"
	tunduk_root.position = Vector3(0.0, 3.82, 0.0)
	_yurt_floor_root.add_child(tunduk_root)
	
	var t_mat := StandardMaterial3D.new()
	t_mat.albedo_color = _tunduk_paint_color if was_painted else Color(0.93, 0.78, 0.50)
	t_mat.roughness = 0.55
	
	var rim_mi := MeshInstance3D.new()
	var r_tor := TorusMesh.new()
	r_tor.inner_radius = 0.62
	r_tor.outer_radius = 0.74
	r_tor.rings = 36
	r_tor.ring_segments = 14
	r_tor.material = t_mat
	rim_mi.mesh = r_tor
	tunduk_root.add_child(rim_mi)
	
	# Crossed arched Tunduk lattice bars (күлдіреуіш) inside the crown ring
	for dir_ang: float in [0.0, PI * 0.5]:
		for off_x: float in [-0.20, 0.0, 0.20]:
			var bar_mi := MeshInstance3D.new()
			var b_box := BoxMesh.new()
			b_box.size = Vector3(0.045, 0.045, 1.32)
			b_box.material = t_mat
			bar_mi.mesh = b_box
			bar_mi.position = Vector3(cos(dir_ang) * off_x, 0.12, -sin(dir_ang) * off_x)
			bar_mi.rotation.y = dir_ang
			tunduk_root.add_child(bar_mi)
	
	if _yurt_floor_label != null:
		_yurt_floor_label.modulate = Color(0.35, 1.0, 0.45, 1.0)
		_yurt_floor_label.text = "Түндүк установлен! Юрта построена!"
	return true

func _install_reed_mat_on_yurt_walls() -> bool:
	# Requires 8 approaches (8 подходов) to complete the Reed Wall Mat around the Yurt!
	if _carried_clean_reed_count <= 0 or _reed_wall_installed or _yurt_floor_root == null:
		return false
	if _reed_wall_filled_count >= REED_WALL_TOTAL_STEPS:
		return false
	_carried_clean_reed_count -= 1
	var step_idx: int = _reed_wall_filled_count
	_reed_wall_filled_count += 1
	_rebuild_carried_logs_visual()
	
	var reed_mat := StandardMaterial3D.new()
	reed_mat.albedo_color = Color(0.86, 0.74, 0.42)
	reed_mat.roughness = 0.84
	reed_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(reed_mat)
	
	var r_mat: float = 3.09
	var h_bot: float = 0.06
	var h_top: float = 2.02
	var door_gap: float = 0.26
	var arc_span: float = TAU - door_gap * 2.0
	var total_segs: int = 56
	var segs_per_step: int = int(floor(float(total_segs) / float(REED_WALL_TOTAL_STEPS)))
	var s_start: int = step_idx * segs_per_step
	var s_end: int = total_segs if (step_idx == REED_WALL_TOTAL_STEPS - 1) else ((step_idx + 1) * segs_per_step)
	
	for i: int in range(s_start, s_end):
		var a0: float = door_gap + (float(i) / float(total_segs)) * arc_span
		var a1: float = door_gap + (float(i + 1) / float(total_segs)) * arc_span
		var p00 := Vector3(sin(a0) * r_mat, h_bot, cos(a0) * r_mat)
		var p10 := Vector3(sin(a1) * r_mat, h_bot, cos(a1) * r_mat)
		var p11 := Vector3(sin(a1) * r_mat, h_top, cos(a1) * r_mat)
		var p01 := Vector3(sin(a0) * r_mat, h_top, cos(a0) * r_mat)
		var nrm := Vector3(sin((a0 + a1) * 0.5), 0.0, cos((a0 + a1) * 0.5)).normalized()
		st.set_normal(nrm)
		st.add_vertex(p00); st.add_vertex(p10); st.add_vertex(p11)
		st.add_vertex(p00); st.add_vertex(p11); st.add_vertex(p01)
	
	var mat_mi := MeshInstance3D.new()
	mat_mi.name = "InstalledReedWallSection_" + str(step_idx)
	mat_mi.mesh = st.commit()
	_yurt_floor_root.add_child(mat_mi)
	
	if _reed_wall_filled_count >= REED_WALL_TOTAL_STEPS:
		_reed_wall_installed = true
		if _yurt_floor_label != null:
			_yurt_floor_label.text = "Камыш готов (8/8)! Теперь покрой стены войлоком с узорами (0/3)"
	else:
		if _yurt_floor_label != null:
			_yurt_floor_label.text = "Стена из камыша (чий): %d / %d" % [_reed_wall_filled_count, REED_WALL_TOTAL_STEPS]
	return true

func _install_wall_felt_on_yurt() -> bool:
	# Stage 1 after Reed Wall (8/8): 3 Patterned Felts on the Yurt Wall (Туурдук) using the exact Black-on-Cream Prototype Yurt texture!
	if not _reed_wall_installed or _yurt_wall_felt_count >= WALL_FELT_TOTAL or _yurt_floor_root == null:
		return false
	if _carried_patterned_felt_count <= 0:
		return false
	_carried_patterned_felt_count -= 1
	var step_idx: int = _yurt_wall_felt_count
	_yurt_wall_felt_count += 1
	_rebuild_carried_logs_visual()
	
	var wb_wall_tex: Texture2D = _get_white_wall_pattern_tex()
	var wb_baskur_tex: Texture2D = _get_white_baskur_frieze_tex()
	
	var wall_pat_mat := StandardMaterial3D.new()
	wall_pat_mat.albedo_texture = wb_wall_tex
	wall_pat_mat.albedo_color = Color(1.0, 1.0, 1.0)
	wall_pat_mat.roughness = 0.82
	wall_pat_mat.emission_enabled = true
	wall_pat_mat.emission = Color(0.0, 0.0, 0.0)
	wall_pat_mat.emission_texture = wb_wall_tex
	wall_pat_mat.emission_energy_multiplier = 0.22
	wall_pat_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var baskur_mat := StandardMaterial3D.new()
	baskur_mat.albedo_texture = wb_baskur_tex
	baskur_mat.albedo_color = Color(1.0, 1.0, 1.0)
	baskur_mat.roughness = 0.82
	baskur_mat.emission_enabled = true
	baskur_mat.emission = Color(0.0, 0.0, 0.0)
	baskur_mat.emission_texture = wb_baskur_tex
	baskur_mat.emission_energy_multiplier = 0.22
	baskur_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var door_gap: float = 0.28
	var arc_span: float = TAU - door_gap * 2.0
	var total_segs: int = 54
	var segs_per_step: int = 18
	var s_start: int = step_idx * segs_per_step
	var s_end: int = (step_idx + 1) * segs_per_step
	
	var sec_root := Node3D.new()
	sec_root.name = "InstalledWallFelt_" + str(step_idx)
	_yurt_floor_root.add_child(sec_root)
	
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(wall_pat_mat)
	
	var st_frieze := SurfaceTool.new()
	st_frieze.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_frieze.set_material(baskur_mat)
	
	var r_wall: float = 3.15
	var r_in_wall: float = 3.05
	var r_frieze: float = 3.175
	var r_in_frieze: float = 2.94
	var h_bot: float = 0.04
	var h_top: float = 2.06
	var uv_tiles_around: float = 6.0
	
	for i: int in range(s_start, s_end):
		var u0: float = (float(i) / float(total_segs)) * uv_tiles_around
		var u1: float = (float(i + 1) / float(total_segs)) * uv_tiles_around
		var a0: float = door_gap + (float(i) / float(total_segs)) * arc_span
		var a1: float = door_gap + (float(i + 1) / float(total_segs)) * arc_span
		var nrm := Vector3(sin((a0 + a1) * 0.5), 0.0, cos((a0 + a1) * 0.5)).normalized()
		
		# 1. Outer patterned wall felt (facing outside +nrm)
		var p00 := Vector3(sin(a0) * r_wall, h_bot, cos(a0) * r_wall)
		var p10 := Vector3(sin(a1) * r_wall, h_bot, cos(a1) * r_wall)
		var p11 := Vector3(sin(a1) * r_wall, h_top, cos(a1) * r_wall)
		var p01 := Vector3(sin(a0) * r_wall, h_top, cos(a0) * r_wall)
		st.set_normal(nrm)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p00)
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p10)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p11)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p00)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p11)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p01)
		
		# 2. Inner patterned wall felt (facing inside -nrm, inside the reed mat so patterns are visible from INSIDE the yurt!)
		var ip00 := Vector3(sin(a0) * r_in_wall, h_bot, cos(a0) * r_in_wall)
		var ip10 := Vector3(sin(a1) * r_in_wall, h_bot, cos(a1) * r_in_wall)
		var ip11 := Vector3(sin(a1) * r_in_wall, h_top, cos(a1) * r_in_wall)
		var ip01 := Vector3(sin(a0) * r_in_wall, h_top, cos(a0) * r_in_wall)
		st.set_normal(-nrm)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(ip00)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(ip11)
		st.set_uv(Vector2(u1, 1.0)); st.add_vertex(ip10)
		st.set_uv(Vector2(u0, 1.0)); st.add_vertex(ip00)
		st.set_uv(Vector2(u0, 0.0)); st.add_vertex(ip01)
		st.set_uv(Vector2(u1, 0.0)); st.add_vertex(ip11)
		
		# 3. Outer & Inner Black-on-White Scroll Frieze Band (Баскур) around the eaves (visible from BOTH outside and inside like the prototype yurt!)
		var f_u0: float = (float(i) / float(total_segs)) * 9.0
		var f_u1: float = (float(i + 1) / float(total_segs)) * 9.0
		var b00 := Vector3(sin(a0) * r_frieze, 1.82, cos(a0) * r_frieze)
		var b10 := Vector3(sin(a1) * r_frieze, 1.82, cos(a1) * r_frieze)
		var b11 := Vector3(sin(a1) * r_frieze, 2.10, cos(a1) * r_frieze)
		var b01 := Vector3(sin(a0) * r_frieze, 2.10, cos(a0) * r_frieze)
		st_frieze.set_normal(nrm)
		st_frieze.set_uv(Vector2(f_u0, 0.35)); st_frieze.add_vertex(b00)
		st_frieze.set_uv(Vector2(f_u1, 0.35)); st_frieze.add_vertex(b10)
		st_frieze.set_uv(Vector2(f_u1, 0.02)); st_frieze.add_vertex(b11)
		st_frieze.set_uv(Vector2(f_u0, 0.35)); st_frieze.add_vertex(b00)
		st_frieze.set_uv(Vector2(f_u1, 0.02)); st_frieze.add_vertex(b11)
		st_frieze.set_uv(Vector2(f_u0, 0.02)); st_frieze.add_vertex(b01)
		
		var ib00 := Vector3(sin(a0) * r_in_frieze, 1.76, cos(a0) * r_in_frieze)
		var ib10 := Vector3(sin(a1) * r_in_frieze, 1.76, cos(a1) * r_in_frieze)
		var ib11 := Vector3(sin(a1) * r_in_frieze, 2.04, cos(a1) * r_in_frieze)
		var ib01 := Vector3(sin(a0) * r_in_frieze, 2.04, cos(a0) * r_in_frieze)
		st_frieze.set_normal(-nrm)
		st_frieze.set_uv(Vector2(f_u0, 0.35)); st_frieze.add_vertex(ib00)
		st_frieze.set_uv(Vector2(f_u1, 0.02)); st_frieze.add_vertex(ib11)
		st_frieze.set_uv(Vector2(f_u1, 0.35)); st_frieze.add_vertex(ib10)
		st_frieze.set_uv(Vector2(f_u0, 0.35)); st_frieze.add_vertex(ib00)
		st_frieze.set_uv(Vector2(f_u0, 0.02)); st_frieze.add_vertex(ib01)
		st_frieze.set_uv(Vector2(f_u1, 0.02)); st_frieze.add_vertex(ib11)
	
	var wall_mi := MeshInstance3D.new()
	wall_mi.mesh = st.commit()
	sec_root.add_child(wall_mi)
	
	var frieze_mi := MeshInstance3D.new()
	frieze_mi.mesh = st_frieze.commit()
	sec_root.add_child(frieze_mi)
	
	if _yurt_floor_label != null:
		if _yurt_wall_felt_count >= WALL_FELT_TOTAL:
			_yurt_floor_label.text = "Стены покрыты войлоком (3/3)! Теперь покрой потолок войлоком (0/3)"
		else:
			_yurt_floor_label.text = "Стены из войлока с узорами: %d / %d" % [_yurt_wall_felt_count, WALL_FELT_TOTAL]
	return true

func _install_ceiling_felt_on_yurt() -> bool:
	# Stage 2 after 3 Wall Felts: 3 Bright Conical Ceiling Felts on the Yurt Roof (Үзүк) matching the prototype Yurt's conical ExteriorDome!
	if _yurt_wall_felt_count < WALL_FELT_TOTAL or _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL or _yurt_floor_root == null:
		return false
	if _carried_felt_count > 0:
		_carried_felt_count -= 1
	elif _carried_patterned_felt_count > 0:
		_carried_patterned_felt_count -= 1
	else:
		return false
	var step_idx: int = _yurt_ceiling_felt_count
	_yurt_ceiling_felt_count += 1
	_rebuild_carried_logs_visual()
	
	# Pure white felt with PITCH BLACK patterns on the ceiling dome (visible from BOTH outside and inside)!
	var wb_ceil_tex: Texture2D = _get_white_wall_pattern_tex()
	var wb_strap_tex: Texture2D = _get_white_baskur_frieze_tex()
	
	var felt_mat := StandardMaterial3D.new()
	felt_mat.albedo_texture = wb_ceil_tex
	felt_mat.albedo_color = Color(1.0, 1.0, 1.0)
	felt_mat.roughness = 0.82
	felt_mat.emission_enabled = true
	felt_mat.emission = Color(0.0, 0.0, 0.0)
	felt_mat.emission_texture = wb_ceil_tex
	felt_mat.emission_energy_multiplier = 0.22
	felt_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var strap_mat := StandardMaterial3D.new()
	strap_mat.albedo_texture = wb_strap_tex
	strap_mat.albedo_color = Color(1.0, 1.0, 1.0)
	strap_mat.roughness = 0.82
	strap_mat.emission_enabled = true
	strap_mat.emission = Color(0.0, 0.0, 0.0)
	strap_mat.emission_texture = wb_strap_tex
	strap_mat.emission_energy_multiplier = 0.22
	strap_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var total_segs: int = 54
	var segs_per_step: int = 18
	var s_start: int = step_idx * segs_per_step
	var s_end: int = (step_idx + 1) * segs_per_step
	var rings_t: int = 12
	
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(felt_mat)
	
	var r_bot: float = 3.16
	var y_bot: float = 2.06
	var r_top: float = 0.70
	var y_top: float = 3.84
	
	# Conical roof profile (both outer surface +nrm AND inner ceiling surface -nrm so patterns are clearly lit & visible from INSIDE the yurt!)
	for rt: int in range(rings_t):
		var t0: float = float(rt) / float(rings_t)
		var t1: float = float(rt + 1) / float(rings_t)
		var r0: float = lerpf(r_bot, r_top, t0)
		var r1: float = lerpf(r_bot, r_top, t1)
		var y0: float = lerpf(y_bot, y_top, t0) + sin(t0 * PI) * 0.04 + 0.04
		var y1: float = lerpf(y_bot, y_top, t1) + sin(t1 * PI) * 0.04 + 0.04
		var iy0: float = y0 - 0.015
		var iy1: float = y1 - 0.015
		for i: int in range(s_start, s_end):
			var a0: float = (float(i) / float(total_segs)) * TAU
			var a1: float = (float(i + 1) / float(total_segs)) * TAU
			var u0: float = (float(i) / float(total_segs)) * 6.0
			var u1: float = (float(i + 1) / float(total_segs)) * 6.0
			var p00 := Vector3(sin(a0) * r0, y0, cos(a0) * r0)
			var p10 := Vector3(sin(a1) * r0, y0, cos(a1) * r0)
			var p11 := Vector3(sin(a1) * r1, y1, cos(a1) * r1)
			var p01 := Vector3(sin(a0) * r1, y1, cos(a0) * r1)
			var nrm := Vector3(sin((a0 + a1) * 0.5), 0.72, cos((a0 + a1) * 0.5)).normalized()
			st.set_normal(nrm)
			st.set_uv(Vector2(u0, 1.0 - t0)); st.add_vertex(p00)
			st.set_uv(Vector2(u1, 1.0 - t0)); st.add_vertex(p10)
			st.set_uv(Vector2(u1, 1.0 - t1)); st.add_vertex(p11)
			st.set_uv(Vector2(u0, 1.0 - t0)); st.add_vertex(p00)
			st.set_uv(Vector2(u1, 1.0 - t1)); st.add_vertex(p11)
			st.set_uv(Vector2(u0, 1.0 - t1)); st.add_vertex(p01)
			
			# Inner ceiling surface facing downward (-nrm) toward the interior light!
			var ip00 := Vector3(sin(a0) * r0, iy0, cos(a0) * r0)
			var ip10 := Vector3(sin(a1) * r0, iy0, cos(a1) * r0)
			var ip11 := Vector3(sin(a1) * r1, iy1, cos(a1) * r1)
			var ip01 := Vector3(sin(a0) * r1, iy1, cos(a0) * r1)
			st.set_normal(-nrm)
			st.set_uv(Vector2(u0, 1.0 - t0)); st.add_vertex(ip00)
			st.set_uv(Vector2(u1, 1.0 - t1)); st.add_vertex(ip11)
			st.set_uv(Vector2(u1, 1.0 - t0)); st.add_vertex(ip10)
			st.set_uv(Vector2(u0, 1.0 - t0)); st.add_vertex(ip00)
			st.set_uv(Vector2(u0, 1.0 - t1)); st.add_vertex(ip01)
			st.set_uv(Vector2(u1, 1.0 - t1)); st.add_vertex(ip11)
	
	# Horizontal circular patterned ribbons + radial straps on BOTH outer (+0.052) and inner (+0.012) sides of the ceiling!
	var st_strap := SurfaceTool.new()
	st_strap.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_strap.set_material(strap_mat)
	for side_mult: float in [1.0, -1.0]:
		var y_off: float = 0.052 if side_mult > 0.0 else 0.012
		var r_off: float = 0.014 if side_mult > 0.0 else -0.014
		for band_t: Vector2 in [Vector2(0.31, 0.39), Vector2(0.66, 0.73)]:
			var tb0: float = band_t.x
			var tb1: float = band_t.y
			var rb0: float = lerpf(r_bot, r_top, tb0) + r_off
			var rb1: float = lerpf(r_bot, r_top, tb1) + r_off
			var yb0: float = lerpf(y_bot, y_top, tb0) + sin(tb0 * PI) * 0.04 + y_off
			var yb1: float = lerpf(y_bot, y_top, tb1) + sin(tb1 * PI) * 0.04 + y_off
			for i: int in range(s_start, s_end):
				var a0: float = (float(i) / float(total_segs)) * TAU
				var a1: float = (float(i + 1) / float(total_segs)) * TAU
				var u0: float = (float(i) / float(total_segs)) * 9.0
				var u1: float = (float(i + 1) / float(total_segs)) * 9.0
				var p00 := Vector3(sin(a0) * rb0, yb0, cos(a0) * rb0)
				var p10 := Vector3(sin(a1) * rb0, yb0, cos(a1) * rb0)
				var p11 := Vector3(sin(a1) * rb1, yb1, cos(a1) * rb1)
				var p01 := Vector3(sin(a0) * rb1, yb1, cos(a0) * rb1)
				var nrm := Vector3(sin((a0 + a1) * 0.5), 0.72, cos((a0 + a1) * 0.5)).normalized() * side_mult
				st_strap.set_normal(nrm)
				if side_mult > 0.0:
					st_strap.set_uv(Vector2(u0, 0.34)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(u1, 0.34)); st_strap.add_vertex(p10)
					st_strap.set_uv(Vector2(u1, 0.02)); st_strap.add_vertex(p11)
					st_strap.set_uv(Vector2(u0, 0.34)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(u1, 0.02)); st_strap.add_vertex(p11)
					st_strap.set_uv(Vector2(u0, 0.02)); st_strap.add_vertex(p01)
				else:
					st_strap.set_uv(Vector2(u0, 0.34)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(u1, 0.02)); st_strap.add_vertex(p11)
					st_strap.set_uv(Vector2(u1, 0.34)); st_strap.add_vertex(p10)
					st_strap.set_uv(Vector2(u0, 0.34)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(u0, 0.02)); st_strap.add_vertex(p01)
					st_strap.set_uv(Vector2(u1, 0.02)); st_strap.add_vertex(p11)
		
		for s_k: int in range(4):
			var i_center: int = s_start + s_k * 4 + 2
			var a_l: float = (float(i_center) - 0.32) / float(total_segs) * TAU
			var a_r: float = (float(i_center) + 0.32) / float(total_segs) * TAU
			for rt: int in range(rings_t):
				var t0: float = float(rt) / float(rings_t)
				var t1: float = float(rt + 1) / float(rings_t)
				var r0: float = lerpf(r_bot, r_top, t0) + r_off * 1.15
				var r1: float = lerpf(r_bot, r_top, t1) + r_off * 1.15
				var y0: float = lerpf(y_bot, y_top, t0) + sin(t0 * PI) * 0.04 + y_off + 0.003 * side_mult
				var y1: float = lerpf(y_bot, y_top, t1) + sin(t1 * PI) * 0.04 + y_off + 0.003 * side_mult
				var p00 := Vector3(sin(a_l) * r0, y0, cos(a_l) * r0)
				var p10 := Vector3(sin(a_r) * r0, y0, cos(a_r) * r0)
				var p11 := Vector3(sin(a_r) * r1, y1, cos(a_r) * r1)
				var p01 := Vector3(sin(a_l) * r1, y1, cos(a_l) * r1)
				var nrm := Vector3(sin((a_l + a_r) * 0.5), 0.72, cos((a_l + a_r) * 0.5)).normalized() * side_mult
				st_strap.set_normal(nrm)
				if side_mult > 0.0:
					st_strap.set_uv(Vector2(t0 * 3.0, 0.02)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(t0 * 3.0, 0.34)); st_strap.add_vertex(p10)
					st_strap.set_uv(Vector2(t1 * 3.0, 0.34)); st_strap.add_vertex(p11)
					st_strap.set_uv(Vector2(t0 * 3.0, 0.02)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(t1 * 3.0, 0.34)); st_strap.add_vertex(p11)
					st_strap.set_uv(Vector2(t1 * 3.0, 0.02)); st_strap.add_vertex(p01)
				else:
					st_strap.set_uv(Vector2(t0 * 3.0, 0.02)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(t1 * 3.0, 0.34)); st_strap.add_vertex(p11)
					st_strap.set_uv(Vector2(t0 * 3.0, 0.34)); st_strap.add_vertex(p10)
					st_strap.set_uv(Vector2(t0 * 3.0, 0.02)); st_strap.add_vertex(p00)
					st_strap.set_uv(Vector2(t1 * 3.0, 0.02)); st_strap.add_vertex(p01)
					st_strap.set_uv(Vector2(t1 * 3.0, 0.34)); st_strap.add_vertex(p11)
	
	var ceil_root := Node3D.new()
	ceil_root.name = "InstalledCeilingFelt_" + str(step_idx)
	_yurt_floor_root.add_child(ceil_root)
	
	var ceil_mi := MeshInstance3D.new()
	ceil_mi.mesh = st.commit()
	ceil_root.add_child(ceil_mi)
	
	var strap_mi := MeshInstance3D.new()
	strap_mi.mesh = st_strap.commit()
	ceil_root.add_child(strap_mi)
	
	if _yurt_floor_label != null:
		if _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL:
			_yurt_floor_label.text = "Потолок покрыт (3/3)! Теперь постели разноцветный войлок на пол!"
		else:
			_yurt_floor_label.text = "Войлок на потолке (үзүк): %d / %d" % [_yurt_ceiling_felt_count, CEILING_FELT_TOTAL]
	return true

func _install_floor_felt_carpet_on_yurt() -> bool:
	# Stage 3 after 3 Ceiling Felts: 1 Multicolored Felt Carpet on the Yurt Floor (Шырдак)
	if _yurt_ceiling_felt_count < CEILING_FELT_TOTAL or _yurt_floor_carpet_installed or _yurt_floor_root == null:
		return false
	if _carried_multicolor_felt_count > 0:
		_carried_multicolor_felt_count -= 1
	elif _carried_patterned_felt_count > 0:
		_carried_patterned_felt_count -= 1
	else:
		return false
	_yurt_floor_carpet_installed = true
	_rebuild_carried_logs_visual()
	
	var carpet_root := Node3D.new()
	carpet_root.name = "InstalledFloorFeltCarpet"
	carpet_root.position = Vector3(0.0, 0.090, 0.0)
	_yurt_floor_root.add_child(carpet_root)
	
	var c_mat := StandardMaterial3D.new()
	c_mat.albedo_texture = KAZAKH_CARPET_TEX
	c_mat.roughness = 0.84
	c_mat.uv1_triplanar = true
	c_mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
	
	var d_mi := MeshInstance3D.new()
	var d_cyl := CylinderMesh.new()
	d_cyl.top_radius = 2.78
	d_cyl.bottom_radius = 2.78
	d_cyl.height = 0.022
	d_cyl.radial_segments = 40
	d_cyl.material = c_mat
	d_mi.mesh = d_cyl
	carpet_root.add_child(d_mi)
	
	# Spawn traditional Kyrgyz/Kazakh Interior Furniture inside the completed Bozyi!
	_spawn_finished_yurt_interior_furniture()
	if _main_menu_ui != null:
		_main_menu_ui.call("register_completed_yurt", _current_difficulty)
	
	if _yurt_floor_label != null:
		_yurt_floor_label.modulate = Color(0.35, 1.0, 0.45, 1.0)
		_yurt_floor_label.text = "Боз үй полностью построен и обставлен мебелью!"
	return true

func _spawn_finished_yurt_interior_furniture() -> void:
	if _yurt_floor_root == null or yurt_node == null:
		return
	if _yurt_floor_root.get_node_or_null("FinishedYurtFurniture") != null:
		return
	var furn_root := Node3D.new()
	furn_root.name = "FinishedYurtFurniture"
	_yurt_floor_root.add_child(furn_root)
	
	for group_name: String in ["TorBackWall", "RightSideFurnishings", "LeftSideFurnishings", "EntranceDoor"]:
		var src_group: Node3D = yurt_node.get_node_or_null(group_name) as Node3D
		if src_group != null:
			var dup_group: Node3D = src_group.duplicate() as Node3D
			if dup_group != null:
				furn_root.add_child(dup_group)

func _spawn_arrows_to_giant_tree() -> void:
	if _giant_tree_arrows_root != null or _giant_tree_node == null or _yurt_floor_root == null:
		return
	_giant_tree_arrows_root = Node3D.new()
	_giant_tree_arrows_root.name = "GiantTreeGuidingArrows"
	add_child(_giant_tree_arrows_root)
	
	var arrow_mat := StandardMaterial3D.new()
	arrow_mat.albedo_color = Color(1.0, 0.92, 0.18)
	arrow_mat.roughness = 0.20
	arrow_mat.emission_enabled = true
	arrow_mat.emission = Color(1.0, 0.78, 0.10)
	arrow_mat.emission_energy_multiplier = 3.2
	
	var from_p: Vector3 = _yurt_floor_root.global_position + Vector3(0.0, 0.0, -3.2)
	var to_p: Vector3 = _giant_tree_node.global_position
	var flat_dir: Vector3 = Vector3(to_p.x - from_p.x, 0.0, to_p.z - from_p.z).normalized()
	var yaw_ang: float = atan2(flat_dir.x, flat_dir.z)
	
	var arrow_cnt: int = 7
	for i: int in range(arrow_cnt):
		var t: float = float(i + 1) / float(arrow_cnt + 1)
		var pos_xz: Vector3 = from_p.lerp(to_p, t)
		var ar := Node3D.new()
		ar.name = "GuideArrow_" + str(i)
		ar.position = Vector3(pos_xz.x, 0.30, pos_xz.z)
		ar.set_meta("base_y", 0.30)
		ar.rotation.y = yaw_ang
		_giant_tree_arrows_root.add_child(ar)
		
		var shaft_mi := MeshInstance3D.new()
		var s_box := BoxMesh.new()
		s_box.size = Vector3(0.24, 0.08, 0.56)
		s_box.material = arrow_mat
		shaft_mi.mesh = s_box
		shaft_mi.position = Vector3(0.0, 0.0, -0.14)
		ar.add_child(shaft_mi)
		
		var head_mi := MeshInstance3D.new()
		var h_prism := PrismMesh.new()
		h_prism.size = Vector3(0.58, 0.44, 0.09)
		h_prism.material = arrow_mat
		head_mi.mesh = h_prism
		head_mi.position = Vector3(0.0, 0.0, 0.34)
		head_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		ar.add_child(head_mi)
	
	# Floating marker arrow & label right at the Giant Tall Tree
	var top_marker := Node3D.new()
	top_marker.name = "GiantTreeTopMarker"
	top_marker.position = to_p + Vector3(0.0, 2.65, 0.0)
	top_marker.set_meta("base_y", 2.65)
	_giant_tree_arrows_root.add_child(top_marker)
	
	var lbl := Label3D.new()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0.0, 0.75, 0.0)
	lbl.font_size = 44
	lbl.outline_size = 12
	lbl.modulate = Color(1.0, 0.94, 0.32, 1.0)
	lbl.text = "Высокое дерево ⬇"
	top_marker.add_child(lbl)

func _add_kerege_pole_segment_with_glowing_edges(st_core: SurfaceTool, st_edge: SurfaceTool, a: Vector3, b: Vector3, out_nrm: Vector3, pole_w: float, edge_w: float) -> void:
	var dir: Vector3 = (b - a)
	if dir.length_squared() < 0.0001:
		return
	dir = dir.normalized()
	var side: Vector3 = dir.cross(out_nrm).normalized()
	var hw: float = pole_w * 0.5
	
	# Translucent red core ribbon
	var c00: Vector3 = a - side * hw
	var c10: Vector3 = a + side * hw
	var c11: Vector3 = b + side * hw
	var c01: Vector3 = b - side * hw
	st_core.set_normal(out_nrm)
	st_core.add_vertex(c00); st_core.add_vertex(c10); st_core.add_vertex(c11)
	st_core.add_vertex(c00); st_core.add_vertex(c11); st_core.add_vertex(c01)
	
	# 2 Glowing red edges along both borders of the pole!
	for s_sign: float in [-1.0, 1.0]:
		var e_center_a: Vector3 = a + side * (s_sign * hw)
		var e_center_b: Vector3 = b + side * (s_sign * hw)
		var es: Vector3 = side * (edge_w * 0.5)
		var en: Vector3 = out_nrm * (edge_w * 0.45)
		for face_nrm: Vector3 in [out_nrm, -out_nrm]:
			var p00: Vector3 = e_center_a - es + face_nrm * (edge_w * 0.45)
			var p10: Vector3 = e_center_a + es + face_nrm * (edge_w * 0.45)
			var p11: Vector3 = e_center_b + es + face_nrm * (edge_w * 0.45)
			var p01: Vector3 = e_center_b - es + face_nrm * (edge_w * 0.45)
			st_edge.set_normal(face_nrm)
			st_edge.add_vertex(p00); st_edge.add_vertex(p10); st_edge.add_vertex(p11)
			st_edge.add_vertex(p00); st_edge.add_vertex(p11); st_edge.add_vertex(p01)
		var side_face_a: Vector3 = e_center_a + side * (s_sign * edge_w * 0.5)
		var side_face_b: Vector3 = e_center_b + side * (s_sign * edge_w * 0.5)
		st_edge.set_normal(side * s_sign)
		st_edge.add_vertex(side_face_a - en); st_edge.add_vertex(side_face_a + en); st_edge.add_vertex(side_face_b + en)
		st_edge.add_vertex(side_face_a - en); st_edge.add_vertex(side_face_b + en); st_edge.add_vertex(side_face_b - en)

func _add_glowing_edge_beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float, h: float) -> void:
	var dir: Vector3 = b - a
	var len_ab: float = dir.length()
	if len_ab < 0.001:
		return
	dir /= len_ab
	var side: Vector3 = Vector3(-dir.z, 0.0, dir.x) * (w * 0.5)
	var up := Vector3(0.0, h, 0.0)
	
	var b00: Vector3 = a - side
	var b10: Vector3 = a + side
	var b11: Vector3 = b + side
	var b01: Vector3 = b - side
	var t00: Vector3 = b00 + up
	var t10: Vector3 = b10 + up
	var t11: Vector3 = b11 + up
	var t01: Vector3 = b01 + up
	
	# Top face
	st.set_normal(Vector3.UP)
	st.add_vertex(t00); st.add_vertex(t10); st.add_vertex(t11)
	st.set_normal(Vector3.UP)
	st.add_vertex(t00); st.add_vertex(t11); st.add_vertex(t01)
	# Left & Right side faces
	var n_right: Vector3 = side.normalized()
	st.set_normal(n_right)
	st.add_vertex(b10); st.add_vertex(b11); st.add_vertex(t11)
	st.set_normal(n_right)
	st.add_vertex(b10); st.add_vertex(t11); st.add_vertex(t10)
	var n_left: Vector3 = -n_right
	st.set_normal(n_left)
	st.add_vertex(b01); st.add_vertex(b00); st.add_vertex(t00)
	st.set_normal(n_left)
	st.add_vertex(b01); st.add_vertex(t00); st.add_vertex(t01)

func _toggle_chest_inventory_ui() -> void:
	if hotbar_ui == null:
		return
	_set_chest_inventory_open(not hotbar_ui.chest_ui_open)

func _set_chest_inventory_open(open: bool) -> void:
	if hotbar_ui == null:
		return
	hotbar_ui.sync_player_carried_items(_carried_log_count + _carried_giant_raw_count, _carried_peeled_count + _carried_giant_peeled_count, _carried_plank_count, _carried_raw_branch_count, _carried_clean_pole_count, _carried_red_pole_count, _carried_wool_count, _carried_felt_count, _carried_raw_reed_count, _carried_clean_reed_count, _carried_patterned_felt_count, _carried_multicolor_felt_count)
	hotbar_ui.set_chest_ui_open(open)
	if open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_transfer_to_chest_requested(source_kind: String, slot_index: int) -> void:
	if hotbar_ui == null:
		return
	if source_kind == "player_inv":
		if slot_index < 0 or slot_index >= hotbar_ui.player_inv_slots.size():
			return
		var p_item: Dictionary = hotbar_ui.player_inv_slots[slot_index]
		if p_item.is_empty():
			return
		var item_id: String = str(p_item.get("id", ""))
		if item_id == "raw_log" and (_carried_log_count + _carried_giant_raw_count) > 0:
			if hotbar_ui.add_item_to_chest({"id": "raw_log", "name": "Бревно", "count": 1}):
				if _carried_log_count > 0:
					_carried_log_count -= 1
				else:
					_carried_giant_raw_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "peeled_log" and (_carried_peeled_count + _carried_giant_peeled_count) > 0:
			if hotbar_ui.add_item_to_chest({"id": "peeled_log", "name": "Очищенное бревно", "count": 1}):
				if _carried_peeled_count > 0:
					_carried_peeled_count -= 1
				else:
					_carried_giant_peeled_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "plank" and _carried_plank_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "plank", "name": "Брус для пола", "count": 1}):
				_carried_plank_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "raw_branch" and _carried_raw_branch_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "raw_branch", "name": "Ветка с сучками", "count": 1}):
				_carried_raw_branch_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "clean_pole" and _carried_clean_pole_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "clean_pole", "name": "Длинная палка", "count": 1}):
				_carried_clean_pole_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "red_pole" and _carried_red_pole_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "red_pole", "name": "Красная палка", "count": 1}):
				_carried_red_pole_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "wool" and _carried_wool_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "wool", "name": "Шерсть", "count": 1}):
				_carried_wool_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "felt" and _carried_felt_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "felt", "name": "Войлок", "count": 1}):
				_carried_felt_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "patterned_felt" and _carried_patterned_felt_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "patterned_felt", "name": "Войлок с узорами", "count": 1}):
				_carried_patterned_felt_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "multicolor_felt" and _carried_multicolor_felt_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "multicolor_felt", "name": "Разноцветный войлок", "count": 1}):
				_carried_multicolor_felt_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "raw_reed" and _carried_raw_reed_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "raw_reed", "name": "Камыш с листьями", "count": 1}):
				_carried_raw_reed_count -= 1
				_rebuild_carried_logs_visual()
		elif item_id == "clean_reed" and _carried_clean_reed_count > 0:
			if hotbar_ui.add_item_to_chest({"id": "clean_reed", "name": "Очищенный камыш", "count": 1}):
				_carried_clean_reed_count -= 1
				_rebuild_carried_logs_visual()
	elif source_kind == "hotbar":
		if slot_index < 0 or slot_index >= hotbar_ui.slots_data.size():
			return
		var h_item: Dictionary = hotbar_ui.slots_data[slot_index]
		if h_item.is_empty():
			return
		var one_copy: Dictionary = h_item.duplicate()
		one_copy["count"] = 1
		if hotbar_ui.add_item_to_chest(one_copy):
			var cur_c: int = int(h_item.get("count", 1))
			if cur_c > 1:
				hotbar_ui.slots_data[slot_index]["count"] = cur_c - 1
			else:
				hotbar_ui.slots_data[slot_index] = {}
			hotbar_ui.queue_redraw()
			_on_hotbar_slot_selected(hotbar_ui.selected_slot)
	_update_chest_3d_label()

func _on_transfer_from_chest_requested(chest_slot_index: int) -> void:
	if hotbar_ui == null:
		return
	if chest_slot_index < 0 or chest_slot_index >= hotbar_ui.chest_slots.size():
		return
	var peek: Dictionary = hotbar_ui.chest_slots[chest_slot_index]
	if peek.is_empty():
		return
	var peek_id: String = str(peek.get("id", ""))
	var carried_ids: Array[String] = ["raw_log", "peeled_log", "plank", "raw_branch", "clean_pole", "red_pole", "wool", "felt", "patterned_felt", "multicolor_felt", "raw_reed", "clean_reed"]
	if carried_ids.has(peek_id) and not _can_pickup_carried_type(peek_id):
		return
	var taken: Dictionary = hotbar_ui.take_one_from_chest_slot(chest_slot_index)
	if taken.is_empty():
		return
	var item_id: String = str(taken.get("id", ""))
	if item_id == "raw_log":
		_carried_log_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "peeled_log":
		_carried_peeled_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "plank":
		_carried_plank_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "raw_branch":
		_carried_raw_branch_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "clean_pole":
		_carried_clean_pole_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "red_pole":
		_carried_red_pole_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "wool":
		_carried_wool_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "felt":
		_carried_felt_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "patterned_felt":
		_carried_patterned_felt_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "multicolor_felt":
		_carried_multicolor_felt_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "raw_reed":
		_carried_raw_reed_count += 1
		_rebuild_carried_logs_visual()
	elif item_id == "clean_reed":
		_carried_clean_reed_count += 1
		_rebuild_carried_logs_visual()
	else:
		hotbar_ui.add_item(taken)
		_on_hotbar_slot_selected(hotbar_ui.selected_slot)
	_update_chest_3d_label()

func _update_chest_3d_label() -> void:
	# Items are stored inside the chest inventory UI and NEVER poke out through the 3D chest model!
	if _chest_items_root != null:
		for ch: Node in _chest_items_root.get_children():
			ch.queue_free()
	_chest_stored_count = hotbar_ui.get_total_chest_items() if hotbar_ui != null else 0
	if _chest_label != null:
		_chest_label.text = "Сундук: %d (F)" % _chest_stored_count

func _put_item_in_chest() -> bool:
	_toggle_chest_inventory_ui()
	return true

func _add_visual_item_to_chest(_is_peeled: bool) -> void:
	_update_chest_3d_label()

func _make_mill_timer_texture(time_left: float, total_time: float) -> ImageTexture:
	var w: int = 180
	var h: int = 28
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.08, 0.08, 0.08, 0.92))
	img.fill_rect(Rect2i(3, 3, w - 6, h - 6), Color(0.18, 0.18, 0.20, 0.95))
	var pct: float = clampf(1.0 - (time_left / maxf(0.1, total_time)), 0.0, 1.0)
	var fw: int = int(round(float(w - 8) * pct))
	if fw > 0:
		img.fill_rect(Rect2i(4, 4, fw, h - 8), Color(0.96, 0.78, 0.14, 1.0))
	return ImageTexture.create_from_image(img)

func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func _place_pole_in_kerege() -> bool:
	if _kerege_blueprint_root == null or _kerege_completed or _kerege_filled_count >= _kerege_pole_slots.size():
		return false
	if _carried_red_pole_count <= 0 and _carried_clean_pole_count <= 0:
		return false
	var is_red: bool = false
	if _carried_red_pole_count > 0:
		_carried_red_pole_count -= 1
		is_red = true
	else:
		_carried_clean_pole_count -= 1
	_rebuild_carried_logs_visual()
	
	var total_k: int = _kerege_pole_slots.size()
	var batch_k: int = maxi(1, int(ceil(float(total_k) / 8.0)))
	for _b: int in range(batch_k):
		if _kerege_filled_count < total_k:
			_spawn_single_kerege_pole_mesh(_kerege_filled_count, is_red)
			_kerege_filled_count += 1
	
	if _kerege_filled_count >= total_k:
		_on_kerege_wall_completed()
	elif _yurt_floor_label != null:
		var k_pct: int = int(round(float(_kerege_filled_count) / float(max(1, total_k)) * 100.0))
		_yurt_floor_label.text = "Стены (кереге): %d%% (%d/%d)" % [k_pct, _kerege_filled_count, total_k]
	return true

func _place_plank_in_yurt_floor() -> bool:
	if _carried_plank_count <= 0 or _yurt_floor_root == null or _yurt_floor_completed:
		return false
	if _yurt_floor_filled_count >= _yurt_floor_plank_slots.size():
		return false
	_carried_plank_count -= 1
	_rebuild_carried_logs_visual()
	var total_slots: int = _yurt_floor_plank_slots.size()
	var batch_p: int = maxi(1, int(ceil(float(total_slots) / 8.0)))
	for _b: int in range(batch_p):
		if _yurt_floor_filled_count < total_slots:
			_spawn_single_floor_plank_mesh(_yurt_floor_filled_count)
			_yurt_floor_filled_count += 1
	
	if _yurt_floor_label != null and not _yurt_floor_completed:
		var pct: int = int(round(float(_yurt_floor_filled_count) / float(max(1, total_slots)) * 100.0))
		_yurt_floor_label.text = "Пол юрты: %d%%" % pct
	
	if _yurt_floor_filled_count >= total_slots:
		_on_yurt_floor_completed()
	return true

func _update_fallen_log_hover() -> void:
	if camera == null or _peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active:
		return
	var p_pos: Vector3 = camera_pivot.global_position
	var vp: Viewport = get_viewport()
	var mouse_pos: Vector2 = vp.get_mouse_position()
	var ray_orig: Vector3 = camera.project_ray_origin(mouse_pos)
	var ray_dir: Vector3 = camera.project_ray_normal(mouse_pos)
	var center_dir: Vector3 = -camera.global_transform.basis.z.normalized()
	
	# Hide all outlines first
	for tree: Dictionary in _trees:
		if is_instance_valid(tree.get("outline_mesh")):
			var outline_mi: MeshInstance3D = tree["outline_mesh"]
			outline_mi.visible = false
	for br_dict: Dictionary in _falling_branches:
		if is_instance_valid(br_dict.get("outline_mesh")):
			var br_out: MeshInstance3D = br_dict["outline_mesh"]
			br_out.visible = false
	for w_dict: Dictionary in _dropped_wool:
		if is_instance_valid(w_dict.get("outline_mesh")):
			var w_out: MeshInstance3D = w_dict["outline_mesh"]
			w_out.visible = false
	
	# 0a. Dropped wool clumps on the ground within 3 meters (3.2m) — ONLY if hands are empty or already holding wool!
	_hovered_wool = {}
	if _can_pickup_carried_type("wool"):
		var best_w: Dictionary = {}
		var best_w_dist: float = 3.2
		for w_dict: Dictionary in _dropped_wool:
			if bool(w_dict.get("picked_up", false)) or not is_instance_valid(w_dict.get("node")):
				continue
			var w_node: Node3D = w_dict["node"]
			var dw: float = _flat_distance(p_pos, w_node.global_position)
			if dw < best_w_dist:
				best_w_dist = dw
				best_w = w_dict
		_hovered_wool = best_w
		if not _hovered_wool.is_empty():
			if is_instance_valid(_hovered_wool.get("outline_mesh")):
				var wo: MeshInstance3D = _hovered_wool["outline_mesh"]
				wo.visible = true
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Взять шерсть (E)")
			return
	
	# 0a3. 1st Felt-Making Canvas (Большое полотно) within 3.4 meters
	if _felt_canvas_node != null and _flat_distance(p_pos, _felt_canvas_node.global_position) <= 3.4:
		if _felt_ready_to_pickup and _can_pickup_carried_type("felt"):
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Взять готовый войлок (E)")
			return
		elif _felt_canvas_wool_count >= 3 and not _wool_beating_active and not _felt_ready_to_pickup:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Бить шерсть палками 10с (E)")
			return
		elif _carried_wool_count > 0 and _felt_canvas_wool_count < 3:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Положить шерсть (%d/3) (E)" % _felt_canvas_wool_count)
			return
	
	# 0a4. 2nd Felt Pattern Canvas (Второе полотно для узоров) within 3.4 meters
	if _pattern_canvas_node != null and _flat_distance(p_pos, _pattern_canvas_node.global_position) <= 3.4:
		if _pattern_canvas_has_felt and _pattern_canvas_decorated:
			var req_k: String = "multicolor_felt" if _pattern_canvas_is_multicolor else "patterned_felt"
			if _can_pickup_carried_type(req_k):
				if hotbar_ui != null:
					var take_txt: String = "Взять разноцветный войлок (E)" if _pattern_canvas_is_multicolor else "Взять войлок с узорами (E)"
					hotbar_ui.set_hover_log_prompt(true, take_txt)
				return
		elif _pattern_canvas_has_felt and not _pattern_canvas_decorated:
			if hotbar_ui != null:
				if _yurt_wall_felt_count >= WALL_FELT_TOTAL and _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL:
					hotbar_ui.set_hover_log_prompt(true, "Сделать разноцветный войлок для ковра (E)")
				else:
					hotbar_ui.set_hover_log_prompt(true, "Добавить узоры на войлок (E)")
			return
		elif not _pattern_canvas_has_felt and _carried_felt_count > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Положить войлок для узоров (E)")
			return
	
	# 0b. Unsheared Sheep within 3 meters (3.2m) — ONLY when Scissors ("scissors", Slot 2) are selected!
	if _get_active_carried_type() == "" and hotbar_ui != null and sheep_container != null:
		var sel_tool: Dictionary = hotbar_ui.get_selected_item()
		if str(sel_tool.get("id", "")) == "scissors":
			for ch: Node in sheep_container.get_children():
				var sh: Node3D = ch as Node3D
				if sh != null and not bool(sh.get_meta("sheared", false)) and _flat_distance(p_pos, sh.global_position) <= 3.2:
					hotbar_ui.set_hover_log_prompt(true, "Постричь овцу (ЛКМ / E)")
					return
	
	# 0. If player holds raw reeds -> can clean leaves BY HAND anywhere (no saw/stump needed)!
	if _carried_raw_reed_count > 0:
		if hotbar_ui != null:
			hotbar_ui.set_hover_log_prompt(true, "Очистить камыш рукой (E)")
		return
	
	# 0b. If player holds a cleaned long pole OR unpainted Tunduk and has Paint selected -> prompt to paint it!
	if hotbar_ui != null:
		var sel_paint: Dictionary = hotbar_ui.get_selected_item()
		var p_id: String = str(sel_paint.get("id", ""))
		if _carried_tunduk_count > 0 and p_id.begins_with("paint_"):
			hotbar_ui.set_hover_log_prompt(true, "Покрасить тундук (E / ЛКМ)")
			return
		if _carried_clean_pole_count > 0 and p_id == "paint_red":
			hotbar_ui.set_hover_log_prompt(true, "Покрасить в красный (E / ЛКМ)")
			return
	
	# 0b. Tunduk Bending Table behind the Sawing Stump within 3 meters (3.3m) — ONLY accepts PEELED logs!
	if _tunduk_table_node != null and _flat_distance(p_pos, _tunduk_table_node.global_position) <= 3.3:
		if (_carried_giant_peeled_count + _carried_peeled_count) > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Согнуть тундук (E)")
			return
	
	# 0b2. Uncut Reed Patch (Камыш) within 3.3m when Scythe ("scythe", Slot 6) is selected!
	if _can_pickup_carried_type("raw_reed") and hotbar_ui != null:
		var sel_tool2: Dictionary = hotbar_ui.get_selected_item()
		if str(sel_tool2.get("id", "")) == "scythe":
			for rp: Dictionary in _reed_patches:
				if not bool(rp.get("cut", false)) and is_instance_valid(rp.get("node")):
					var rn: Node3D = rp["node"]
					if _flat_distance(p_pos, rn.global_position) <= 3.3:
						hotbar_ui.set_hover_log_prompt(true, "Срезать камыш косой (ЛКМ / E)")
						return
	
	# 1. Sawing Stump behind the Trough within 3 meters (3.2m) when carrying a raw branch or peeled log (reeds are cleaned by hand!)
	if _saw_stump_node != null and _flat_distance(p_pos, _saw_stump_node.global_position) <= 3.2:
		if _carried_raw_branch_count > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Очистить ветку от веточек (E)")
			return
		elif _carried_peeled_count > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Пилить (E)")
			return
	
	# 2. Yurt Plank Floor Blueprint, Kerege Wall, Uuk Ceiling, Tunduk Crown, Reed Wall (8 steps), Wall Felt (3), Ceiling Felt (3), Floor Carpet (1)
	if _yurt_floor_root != null and _flat_distance(p_pos, _yurt_floor_root.global_position) <= 6.1:
		if _carried_clean_reed_count > 0 and not _reed_wall_installed:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Поставить камыш (%d/8) (E)" % _reed_wall_filled_count)
			return
		if _reed_wall_installed and _yurt_wall_felt_count < WALL_FELT_TOTAL and _carried_patterned_felt_count > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Покрыть стену войлоком с узорами (%d/3) (E)" % _yurt_wall_felt_count)
			return
		if _reed_wall_installed and _yurt_wall_felt_count >= WALL_FELT_TOTAL and _yurt_ceiling_felt_count < CEILING_FELT_TOTAL and (_carried_felt_count + _carried_patterned_felt_count) > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Покрыть потолок войлоком (%d/3) (E)" % _yurt_ceiling_felt_count)
			return
		if _reed_wall_installed and _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL and not _yurt_floor_carpet_installed and (_carried_multicolor_felt_count + _carried_patterned_felt_count) > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Постелить разноцветный войлок на пол (E)")
			return
		if (_carried_painted_tunduk_count + _carried_tunduk_count) > 0 and not _tunduk_installed:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Установить тундук (E)")
			return
		if _uuk_blueprint_root != null and (_carried_clean_pole_count > 0 or _carried_red_pole_count > 0) and not _uuk_completed:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Поставить в потолок (уук) (E)")
			return
		if _kerege_blueprint_root != null and (_carried_clean_pole_count > 0 or _carried_red_pole_count > 0) and not _kerege_completed:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Поставить на кереге (E)")
			return
		if _carried_plank_count > 0 and _yurt_floor_filled_count < _yurt_floor_plank_slots.size():
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Уложить в пол юрты (E)")
			return
	
	# 2b. Fallen branches on the ground within 3 meters (3.2m) — ONLY if hands are empty or already holding branches!
	_hovered_branch = {}
	if _can_pickup_carried_type("raw_branch"):
		var best_branch: Dictionary = {}
		var best_br_dist: float = 3.2
		for br_dict: Dictionary in _falling_branches:
			if not bool(br_dict.get("landed", false)) or bool(br_dict.get("picked_up", false)):
				continue
			if not is_instance_valid(br_dict.get("node")):
				continue
			var br_node: Node3D = br_dict["node"]
			var d_br: float = _flat_distance(p_pos, br_node.global_position)
			if d_br < best_br_dist:
				best_br_dist = d_br
				best_branch = br_dict
		_hovered_branch = best_branch
		if not _hovered_branch.is_empty():
			if is_instance_valid(_hovered_branch.get("outline_mesh")):
				var b_out: MeshInstance3D = _hovered_branch["outline_mesh"]
				b_out.visible = true
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Взять ветку (E)")
			return
	
	# 3. Fallen log piece or peeled log on the yellow rectangle within 3 meters (3.2m) — ONLY if compatible with held item type!
	var best_tree: Dictionary = {}
	var best_score: float = 1e9
	for tree: Dictionary in _trees:
		if not bool(tree["falling"]) or bool(tree.get("picked_up", false)):
			continue
		if not is_instance_valid(tree.get("node")):
			continue
		var is_peeled_t: bool = bool(tree.get("is_peeled_log", false))
		var is_giant_t: bool = bool(tree.get("is_giant_tree", false))
		var req_t: String = ("giant_peeled_log" if is_giant_t else "peeled_log") if is_peeled_t else ("giant_raw_log" if is_giant_t else "raw_log")
		if not _can_pickup_carried_type(req_t):
			continue
		var node: Node3D = tree["node"]
		var p_len: float = float(tree.get("piece_len", 2.4))
		var seg_a: Vector3 = node.global_position
		var seg_b: Vector3 = node.to_global(Vector3(0.0, p_len, 0.0))
		var mid: Vector3 = (seg_a + seg_b) * 0.5
		var dist_2d: float = _flat_distance(p_pos, mid)
		if dist_2d > 3.2:
			continue
		var d_mouse: float = _ray_segment_distance(ray_orig, ray_dir, seg_a, seg_b)
		var d_center: float = _ray_segment_distance(ray_orig, center_dir, seg_a, seg_b)
		var score: float = minf(d_mouse, d_center) * 0.4 + dist_2d
		if score < best_score:
			best_score = score
			best_tree = tree
	
	_hovered_log_tree = best_tree
	if not _hovered_log_tree.is_empty():
		if is_instance_valid(_hovered_log_tree.get("outline_mesh")):
			var out_mi: MeshInstance3D = _hovered_log_tree["outline_mesh"]
			out_mi.visible = true
		var is_peeled: bool = bool(_hovered_log_tree.get("is_peeled_log", false))
		if hotbar_ui != null:
			hotbar_ui.set_hover_log_prompt(true, "Взять бревно (E)" if is_peeled else "Взять (E)")
		return
	
	# 4. Trough / Machine (BandsawMill) within 3 meters (3.2m)
	if mill_container != null and _flat_distance(p_pos, mill_container.global_position) <= 3.2:
		if _mill_has_raw_log and _mill_strip_timer <= 0.0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Очистить кору (E)")
			return
		elif not _mill_has_raw_log and _mill_strip_timer <= 0.0 and (_carried_giant_raw_count + _carried_log_count) > 0:
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "Положить бревно (E)")
			return
	
	# 5. Chest inside the Yurt (StorageChest) within 3 meters (3.2m)
	if _chest_node != null and _flat_distance(p_pos, _chest_node.global_position) <= 3.2:
		if _get_active_carried_type() != "":
			if hotbar_ui != null:
				hotbar_ui.set_hover_log_prompt(true, "В сундук (F)")
			return
	
	# 5b. Tool Upgrade Workbench (Стол улучшения инструментов) within 3.3 meters
	if _upgrade_table_node != null and _flat_distance(p_pos, _upgrade_table_node.global_position) <= 3.3:
		if hotbar_ui != null:
			hotbar_ui.set_hover_log_prompt(true, "Стол улучшений (E)")
		return
	
	# 6. Standing Tree within 3 meters (3.2m) when holding axe & hands are free
	if _get_active_carried_type() == "" and hotbar_ui != null:
		var sel_item: Dictionary = hotbar_ui.get_selected_item()
		if str(sel_item.get("id", "")) == "axe":
			for tree: Dictionary in _trees:
				if bool(tree["falling"]) or not is_instance_valid(tree.get("node")):
					continue
				if _uuk_completed and not bool(tree.get("is_giant_tree", false)):
					continue
				var t_node: Node3D = tree["node"]
				if _flat_distance(p_pos, t_node.global_position) <= 3.2:
					hotbar_ui.set_hover_log_prompt(true, "Рубить дерево")
					return
	
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)

func _on_take_log_pressed() -> void:
	if _peeling_active or _sawing_active or _branch_trim_active or _tunduk_bending_active:
		return
	var p_pos: Vector3 = camera_pivot.global_position
	
	# 0a. If within 3.3m of the Tool Upgrade Workbench -> toggle Upgrade Menu UI!
	if _upgrade_table_node != null and _flat_distance(p_pos, _upgrade_table_node.global_position) <= 3.4:
		if hotbar_ui != null:
			_set_upgrade_ui_open(not hotbar_ui.upgrade_ui_open)
			return
	
	# 0a1. If a dropped wool clump on the ground is within 3m -> pick it up into hands!
	if not _hovered_wool.is_empty() and not bool(_hovered_wool.get("picked_up", false)):
		_pickup_dropped_wool(_hovered_wool)
		return
	
	# 0a3. If within 3.5m of the Felt-Making Canvas (Большое полотно) -> pickup felt, beat wool for 10s, or deposit wool!
	if _felt_canvas_node != null and _flat_distance(p_pos, _felt_canvas_node.global_position) <= 3.5:
		if _felt_ready_to_pickup:
			if _pickup_finished_felt():
				return
		elif _felt_canvas_wool_count >= 3 and not _wool_beating_active:
			if _start_wool_beating():
				return
		elif _carried_wool_count > 0 and _felt_canvas_wool_count < 3:
			if _deposit_wool_on_felt_canvas():
				return
	
	# 0a3b. If within 3.5m of the 2nd Felt Pattern Canvas -> pickup patterned/multicolor felt, add patterns, or deposit plain felt!
	if _pattern_canvas_node != null and _flat_distance(p_pos, _pattern_canvas_node.global_position) <= 3.5:
		if _pattern_canvas_has_felt and _pattern_canvas_decorated:
			if _pickup_decorated_felt_from_pattern_canvas():
				return
		elif _pattern_canvas_has_felt and not _pattern_canvas_decorated:
			if _decorate_felt_on_pattern_canvas():
				return
		elif not _pattern_canvas_has_felt and _carried_felt_count > 0:
			if _deposit_felt_on_pattern_canvas():
				return
	
	# 0a2. If within 3m of an unsheared sheep and Scissors ("scissors") are selected -> shear the sheep!
	if _get_active_carried_type() == "" and hotbar_ui != null:
		var sel_sc: Dictionary = hotbar_ui.get_selected_item()
		if str(sel_sc.get("id", "")) == "scissors":
			if _shear_sheep_in_front(camera.global_position, -camera.global_transform.basis.z.normalized()):
				_swinging = true
				_swing_t = 0.0
				return
	
	# 0a4. If within 3.4m of a Reed Patch and Scythe ("scythe", Slot 6) is selected -> cut reeds!
	if _can_pickup_carried_type("raw_reed") and hotbar_ui != null:
		var sel_scy: Dictionary = hotbar_ui.get_selected_item()
		if str(sel_scy.get("id", "")) == "scythe":
			if _harvest_reed_patch_in_front(camera.global_position):
				_swinging = true
				_swing_t = 0.0
				return
	
	# 0a5. If holding raw reeds -> clean leaves BY HAND anywhere when pressing E!
	if _carried_raw_reed_count > 0:
		_start_interactive_branch_trimming(true)
		return
	
	# 0. If holding a cleaned long pole or unpainted Tunduk and Paint is selected -> paint it!
	if hotbar_ui != null:
		var sel_paint: Dictionary = hotbar_ui.get_selected_item()
		var p_id: String = str(sel_paint.get("id", ""))
		if _carried_tunduk_count > 0 and p_id.begins_with("paint_"):
			_paint_carried_tunduk(sel_paint.get("color", Color.RED))
			return
		if _carried_clean_pole_count > 0 and p_id == "paint_red":
			_paint_carried_pole_red()
			return
	
	# 0b. If within 3m of the Tunduk Bending Table behind the sawing stump -> bend PEELED log into circular Tunduk!
	if _tunduk_table_node != null and _flat_distance(p_pos, _tunduk_table_node.global_position) <= 3.4:
		if (_carried_giant_peeled_count + _carried_peeled_count) > 0:
			_start_interactive_tunduk_bending()
			return
	
	# 1. If within 3m of the Sawing Stump behind the trough -> trim raw branch OR saw peeled log!
	if _saw_stump_node != null and _flat_distance(p_pos, _saw_stump_node.global_position) <= 3.3:
		if _carried_raw_branch_count > 0:
			_start_interactive_branch_trimming(false)
			return
		elif _carried_peeled_count > 0:
			_start_interactive_sawing()
			return
	
	# 2. If within 3m of the Yurt -> install Reed Wall (8), Wall Felt (3), Ceiling Felt (3), Floor Carpet (1), or Tunduk!
	if _yurt_floor_root != null and _flat_distance(p_pos, _yurt_floor_root.global_position) <= 6.2:
		if _carried_clean_reed_count > 0 and not _reed_wall_installed:
			if _install_reed_mat_on_yurt_walls():
				return
		if _reed_wall_installed and _yurt_wall_felt_count < WALL_FELT_TOTAL and _carried_patterned_felt_count > 0:
			if _install_wall_felt_on_yurt():
				return
		if _reed_wall_installed and _yurt_wall_felt_count >= WALL_FELT_TOTAL and _yurt_ceiling_felt_count < CEILING_FELT_TOTAL and (_carried_felt_count + _carried_patterned_felt_count) > 0:
			if _install_ceiling_felt_on_yurt():
				return
		if _reed_wall_installed and _yurt_ceiling_felt_count >= CEILING_FELT_TOTAL and not _yurt_floor_carpet_installed and (_carried_multicolor_felt_count + _carried_patterned_felt_count) > 0:
			if _install_floor_felt_carpet_on_yurt():
				return
		if (_carried_painted_tunduk_count + _carried_tunduk_count) > 0 and not _tunduk_installed:
			if _install_tunduk_on_yurt():
				return
		if _uuk_blueprint_root != null and not _uuk_completed and (_carried_clean_pole_count > 0 or _carried_red_pole_count > 0):
			if _place_pole_in_uuk():
				return
		if _kerege_blueprint_root != null and not _kerege_completed and (_carried_clean_pole_count > 0 or _carried_red_pole_count > 0):
			if _place_pole_in_kerege():
				return
		if _carried_plank_count > 0:
			if _place_plank_in_yurt_floor():
				return
	
	# 2b. If a fallen branch on the ground is within 3m -> pick it up!
	if not _hovered_branch.is_empty() and not bool(_hovered_branch.get("picked_up", false)):
		_pickup_fallen_branch(_hovered_branch)
		return
	
	# 3. If a log on the ground / yellow rect is within 3m and hovered, pick it up
	if not _hovered_log_tree.is_empty() and not bool(_hovered_log_tree.get("picked_up", false)):
		_pickup_fallen_log(_hovered_log_tree)
		return
	
	# 4. If within 3m of the Trough / Machine (BandsawMill):
	if mill_container != null and _flat_distance(p_pos, mill_container.global_position) <= 3.3:
		if _mill_has_raw_log and _mill_strip_timer <= 0.0:
			_start_mill_bark_stripping()
			return
		elif not _mill_has_raw_log and _mill_strip_timer <= 0.0 and (_carried_giant_raw_count + _carried_log_count) > 0:
			_deposit_carried_log_to_mill()
			return
	
	# 5. If within 3m of the Chest inside the Yurt:
	if _chest_node != null and _flat_distance(p_pos, _chest_node.global_position) <= 3.3:
		if _get_active_carried_type() != "":
			_put_item_in_chest()
			return
	
	# 6. Fallback: check any fallen log within 3.2m
	var best_tree: Dictionary = {}
	var best_d: float = 3.3
	for tree: Dictionary in _trees:
		if not bool(tree["falling"]) or bool(tree.get("picked_up", false)):
			continue
		if not is_instance_valid(tree.get("node")):
			continue
		var node: Node3D = tree["node"]
		var d: float = _flat_distance(p_pos, node.global_position)
		if d < best_d:
			best_d = d
			best_tree = tree
	if not best_tree.is_empty():
		_pickup_fallen_log(best_tree)
		return
	
	# 7. If within 3m of a standing tree with axe equipped, chop it!
	if _get_active_carried_type() == "":
		_use_equipped_item()

func _ray_segment_distance(ro: Vector3, rd: Vector3, a: Vector3, b: Vector3) -> float:
	var best_d: float = 1e9
	for i: int in range(7):
		var t: float = float(i) / 6.0
		var pt: Vector3 = a.lerp(b, t)
		var to_pt: Vector3 = pt - ro
		var proj: float = to_pt.dot(rd)
		if proj > 0.1:
			var closest_on_ray: Vector3 = ro + rd * proj
			best_d = minf(best_d, pt.distance_to(closest_on_ray))
	return best_d

func _pickup_fallen_log(tree: Dictionary) -> void:
	if tree.is_empty() or bool(tree.get("picked_up", false)):
		return
	var is_peeled: bool = bool(tree.get("is_peeled_log", false))
	var is_giant: bool = bool(tree.get("is_giant_tree", false))
	var req_type: String = ("giant_peeled_log" if is_giant else "peeled_log") if is_peeled else ("giant_raw_log" if is_giant else "raw_log")
	# Cannot pick up a log if hands are already holding a different item type!
	if not _can_pickup_carried_type(req_type):
		return
	tree["picked_up"] = true
	_last_pickup_time = _time
	if is_instance_valid(tree.get("node")):
		var node: Node3D = tree["node"]
		tree["node"] = null
		tree["outline_mesh"] = null
		node.queue_free()
	_trees.erase(tree)
	_hovered_log_tree = {}
	if is_peeled:
		if is_giant:
			_carried_giant_peeled_count += 1
		else:
			_carried_peeled_count += 1
	else:
		if is_giant:
			_carried_giant_raw_count += 1
		else:
			_carried_log_count += 1
	_rebuild_carried_logs_visual()
	if hotbar_ui != null:
		hotbar_ui.set_hover_log_prompt(false)

func _place_log_from_inventory() -> void:
	if hotbar_ui == null or not hotbar_ui.consume_item("log", 1):
		return
	_last_pickup_time = -10.0
	
	# Spawn a bare 3D fallen log in the world in front of the player
	var cam_pos: Vector3 = camera_pivot.global_position
	var cam_fwd: Vector3 = -camera.global_transform.basis.z
	var flat_fwd := Vector3(cam_fwd.x, 0.0, cam_fwd.z)
	if flat_fwd.length_squared() < 0.001:
		flat_fwd = Vector3.FORWARD
	flat_fwd = flat_fwd.normalized()
	
	var drop_pos: Vector3 = Vector3(cam_pos.x, 0.0, cam_pos.z) + flat_fwd * 2.4
	var log_inst: Node3D = OAK_SCENE.instantiate() as Node3D
	var sc: float = 1.15
	log_inst.scale = Vector3.ONE * sc
	trees_container.add_child(log_inst)
	
	var outline_mi: MeshInstance3D = _strip_leaves_and_prepare_log(log_inst)
	var fall_axis: Vector3 = Vector3.UP.cross(flat_fwd)
	if fall_axis.length_squared() < 0.001:
		fall_axis = Vector3.RIGHT
	fall_axis = fall_axis.normalized()
	
	var base_basis: Basis = Basis.from_euler(Vector3(0.0, atan2(flat_fwd.x, flat_fwd.z), 0.0)).scaled(Vector3.ONE * sc)
	var fb: Basis = Basis(fall_axis, PI * 0.5) * base_basis
	log_inst.global_transform = Transform3D(fb, Vector3(drop_pos.x, 0.32, drop_pos.z))
	
	_trees.append({
		"node": log_inst,
		"hp": 0,
		"max_hp": TREE_MAX_HP,
		"phase": 0.0,
		"bar": null,
		"falling": true,
		"fall_t": 1.0,
		"fall_axis": fall_axis,
		"base_basis": base_basis,
		"base_origin": drop_pos,
		"collider": null,
		"hits": 5,
		"trunk_r": 0.42,
		"picked_up": false,
		"outline_mesh": outline_mi,
	})

func _remove_circle_obstacle(world_pos: Vector2) -> void:
	for i: int in range(_circle_obstacles.size() - 1, -1, -1):
		var p: Vector2 = _circle_obstacles[i]["pos"]
		if p.distance_to(world_pos) < 0.35:
			_circle_obstacles.remove_at(i)

func _get_terrain_height(x: float, z: float) -> float:
	if map_id != 2:
		var br_cx: float = _river_center_x(2.0)
		var dx: float = x - br_cx
		var dz: float = absf(z - 2.0)
		if absf(dx) <= 4.15 and dz <= 1.48:
			var t_arch: float = clampf(absf(dx) / 4.05, 0.0, 1.0)
			var z_blend: float = clampf((1.48 - dz) / 0.25, 0.0, 1.0)
			return (0.14 + (1.0 - t_arch * t_arch) * 0.32) * z_blend
	return 0.0

func _add_cylinder_collider(parent: Node3D, local_pos: Vector3, radius: float, height: float, register_2d: bool = true) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.position = local_pos
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	cs.shape = cyl
	cs.position = Vector3(0.0, height * 0.5, 0.0)
	sb.add_child(cs)
	parent.add_child(sb)
	if register_2d:
		var world_pos: Vector3 = parent.to_global(local_pos)
		_circle_obstacles.append({
			"pos": Vector2(world_pos.x, world_pos.z),
			"radius": radius
		})
	return sb

func _add_box_collider(parent: Node3D, local_pos: Vector3, size: Vector3, rot_y_deg: float = 0.0, register_2d: bool = true) -> void:
	var sb := StaticBody3D.new()
	sb.position = local_pos
	sb.rotation_degrees.y = rot_y_deg
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	sb.add_child(cs)
	parent.add_child(sb)
	if register_2d:
		var world_pos: Vector3 = parent.to_global(local_pos)
		_box_obstacles.append({
			"pos": Vector2(world_pos.x, world_pos.z),
			"half_extents": Vector2(size.x * 0.5, size.z * 0.5),
			"angle": deg_to_rad(rot_y_deg)
		})

func _ensure_tree_templates_loaded() -> void:
	if _oak_template == null:
		_oak_template = _load_gltf_model("res://assets/models/oak_tree.gltf")
	if _pine_template == null:
		_pine_template = _load_gltf_model("res://assets/models/pine_tree.gltf")
	if _birch_template == null:
		_birch_template = _load_gltf_model("res://assets/models/birch_tree.gltf")

func _replace_tree_visuals_with_template(target: Node3D, tree_type: int) -> void:
	_ensure_tree_templates_loaded()
	var tmpl: Node3D = _oak_template
	if tree_type == 1:
		tmpl = _pine_template
	elif tree_type == 2:
		tmpl = _birch_template
	if tmpl == null:
		return
	for ch: Node in target.get_children():
		target.remove_child(ch)
		ch.queue_free()
	var fresh_copy: Node3D = tmpl.duplicate() as Node3D
	for ch: Node in fresh_copy.get_children():
		fresh_copy.remove_child(ch)
		target.add_child(ch)
	fresh_copy.free()

func _setup_yurt_and_editor_collisions() -> void:
	_ensure_tree_templates_loaded()
	# 1. Upgrade visuals & add colliders for pre-placed editor trees and bushes in $Trees
	for child: Node in trees_container.get_children():
		var node3d: Node3D = child as Node3D
		if node3d == null:
			continue
		var sc: float = node3d.scale.x
		if node3d.name.begins_with("EditorBush"):
			_add_cylinder_collider(node3d, Vector3.ZERO, 0.72 * sc, 1.2)
		else:
			var t_type: int = 0
			if node3d.name.contains("Pine"):
				t_type = 1
			elif node3d.name.contains("Birch"):
				t_type = 2
			_replace_tree_visuals_with_template(node3d, t_type)
			var editor_col: StaticBody3D = _add_cylinder_collider(node3d, Vector3.ZERO, 0.42 * sc, 3.0)
			_register_tree(node3d, editor_col)
	
	# 2. Yurt Cylindrical Wall segments (leaving doorway at +Z open)
	var wall_segments: int = 32
	var door_half_ang: float = 0.23
	var total_arc: float = TAU - door_half_ang * 2.0
	var seg_len: float = (total_arc * YURT_WALL_RADIUS) / float(wall_segments) + 0.08
	for i: int in range(wall_segments):
		var t: float = (float(i) + 0.5) / float(wall_segments)
		var ang: float = lerpf(door_half_ang, TAU - door_half_ang, t)
		var wx: float = sin(ang) * YURT_WALL_RADIUS
		var wz: float = cos(ang) * YURT_WALL_RADIUS
		_add_box_collider(
			yurt_node,
			Vector3(wx, 1.1, wz),
			Vector3(seg_len, 2.2, 0.24),
			rad_to_deg(ang),
			false
		)
	
	# 3. Yurt Doorposts & Open Door Leaves (swung outward at the entrance)
	var door_z: float = cos(0.25) * 3.62
	var door_half_w: float = sin(0.25) * 3.62
	_add_cylinder_collider(yurt_node, Vector3(-door_half_w, 0.0, door_z), 0.12, 2.2, false)
	_add_cylinder_collider(yurt_node, Vector3(door_half_w, 0.0, door_z), 0.12, 2.2, false)
	_add_box_collider(yurt_node, Vector3(-door_half_w - 0.44, 1.0, door_z + 0.24), Vector3(0.75, 2.0, 0.12), -18.0, true)
	_add_box_collider(yurt_node, Vector3(door_half_w + 0.44, 1.0, door_z + 0.24), Vector3(0.75, 2.0, 0.12), 18.0, true)
	
	# 4. Yurt Interior Furniture & Items (all solid so player cannot walk through them!)
	# Back wall (Төр): Center double chests, Left chest + korpe + tapestry, Right chest + korpe
	_add_box_collider(yurt_node, Vector3(0.0, 0.6, -2.75), Vector3(0.94, 1.3, 0.64), 0.0, true)
	_add_box_collider(yurt_node, Vector3(-0.98, 0.6, -2.58), Vector3(0.94, 1.3, 0.72), 14.0, true)
	_add_box_collider(yurt_node, Vector3(0.96, 0.6, -2.62), Vector3(0.92, 1.3, 0.62), -14.0, true)
	
	# Right side: Low Tea Table with Samovar & bowls, Quilt & Pillow Stack, Kubi Butter Churn
	_add_box_collider(yurt_node, Vector3(1.85, 0.5, -1.35), Vector3(1.22, 1.0, 0.66), -42.0, true)
	_add_box_collider(yurt_node, Vector3(2.45, 0.6, 0.05), Vector3(1.14, 1.2, 0.74), -85.0, true)
	_add_cylinder_collider(yurt_node, Vector3(2.35, 0.0, 1.15), 0.26, 1.2, true)
	
	# Left side: Saddle on Stand, Wooden Stool, Felt-Draped Chest
	_add_box_collider(yurt_node, Vector3(-2.35, 0.5, 0.85), Vector3(0.82, 1.0, 0.88), 62.0, true)
	_add_cylinder_collider(yurt_node, Vector3(-2.55, 0.0, -0.05), 0.28, 0.8, true)
	_add_box_collider(yurt_node, Vector3(-2.15, 0.4, -1.15), Vector3(1.02, 0.9, 0.64), 48.0, true)

func _resolve_solid_collisions(pos: Vector2) -> Vector2:
	var p: Vector2 = pos
	
	for _iter: int in range(3):
		# 1. Yurt Cylindrical Wall Ring (blocks from both outside and inside, with smooth sliding doorway jambs!)
		var dist_center: float = p.length()
		var door_clear_half_w: float = YURT_DOOR_HALF_WIDTH - PLAYER_RADIUS * 0.20
		var in_doorway_corridor: bool = (p.y > 2.0 and absf(p.x) < door_clear_half_w)
		if dist_center > 0.001:
			var min_wall_r: float = YURT_WALL_RADIUS - YURT_WALL_THICKNESS - PLAYER_RADIUS
			var max_wall_r: float = YURT_WALL_RADIUS + YURT_WALL_THICKNESS + PLAYER_RADIUS
			if in_doorway_corridor:
				# Smoothly guide the player along the side jambs when sprinting through the yurt doorway
				var jamb_limit_x: float = YURT_DOOR_HALF_WIDTH - PLAYER_RADIUS * 0.32
				if dist_center > min_wall_r - 0.15 and dist_center < max_wall_r + 0.15 and absf(p.x) > jamb_limit_x:
					p.x = signf(p.x) * jamb_limit_x
			elif dist_center > min_wall_r and dist_center < max_wall_r:
				var radial_dir: Vector2 = p / dist_center
				if dist_center < YURT_WALL_RADIUS:
					p = radial_dir * min_wall_r
				else:
					p = radial_dir * max_wall_r
		
		# 2. All Circle Obstacles (Tree trunks, Bushes, Doorposts, Butter churn, Stool, Boulders)
		for obs: Dictionary in _circle_obstacles:
			var c_pos: Vector2 = obs["pos"]
			var min_dist: float = float(obs["radius"]) + PLAYER_RADIUS
			var delta_v: Vector2 = p - c_pos
			var d_sq: float = delta_v.length_squared()
			if d_sq < min_dist * min_dist:
				var d: float = sqrt(d_sq)
				if d > 0.0001:
					p = c_pos + (delta_v / d) * min_dist
				else:
					p = c_pos + Vector2(0.0, min_dist)
		
		# 3. All Oriented Box Obstacles (Chests, Tea Table & Samovar, Quilt Stack, Saddle Stand, Open Doors)
		for box_obs: Dictionary in _box_obstacles:
			var b_pos: Vector2 = box_obs["pos"]
			var half_ext: Vector2 = box_obs["half_extents"]
			var ang: float = float(box_obs["angle"])
			
			var rel: Vector2 = p - b_pos
			var c_a: float = cos(-ang)
			var s_a: float = sin(-ang)
			var local_p := Vector2(
				rel.x * c_a - rel.y * s_a,
				rel.x * s_a + rel.y * c_a
			)
			
			var closest := Vector2(
				clampf(local_p.x, -half_ext.x, half_ext.x),
				clampf(local_p.y, -half_ext.y, half_ext.y)
			)
			var diff: Vector2 = local_p - closest
			var dist_sq: float = diff.length_squared()
			if dist_sq < PLAYER_RADIUS * PLAYER_RADIUS:
				var new_local: Vector2
				if dist_sq > 0.00001:
					var dist: float = sqrt(dist_sq)
					new_local = closest + (diff / dist) * PLAYER_RADIUS
				else:
					var dx_pen: float = half_ext.x - absf(local_p.x)
					var dy_pen: float = half_ext.y - absf(local_p.y)
					if dx_pen < dy_pen:
						new_local = Vector2((half_ext.x + PLAYER_RADIUS) * signf(local_p.x if local_p.x != 0.0 else 1.0), local_p.y)
					else:
						new_local = Vector2(local_p.x, (half_ext.y + PLAYER_RADIUS) * signf(local_p.y if local_p.y != 0.0 else 1.0))
				
				var c_inv: float = cos(ang)
				var s_inv: float = sin(ang)
				p = b_pos + Vector2(
					new_local.x * c_inv - new_local.y * s_inv,
					new_local.x * s_inv + new_local.y * c_inv
				)
		
		# 4. River Channel or Issyk-Kul Lake Shore
		var riv_cx: float = _river_center_x(p.y)
		if map_id == 2:
			var lake_limit_x: float = riv_cx + 1.8
			if p.x > lake_limit_x:
				p.x = lake_limit_x
		else:
			var br_cx: float = _river_center_x(2.0)
			var dist_to_riv: float = p.x - riv_cx
			var river_half_block: float = 3.05 + PLAYER_RADIUS
			var bridge_half_z: float = 1.48
			var on_bridge_span: bool = (absf(p.x - br_cx) < river_half_block + 0.45)
			if on_bridge_span and absf(p.y - 2.0) < bridge_half_z + 0.45:
				# Smoothly slide along the wooden bridge railings without snagging on river edges
				var rail_limit_z: float = 1.22 - PLAYER_RADIUS * 0.55
				if absf(p.x - br_cx) < river_half_block - 0.15 and absf(p.y - 2.0) > rail_limit_z:
					p.y = 2.0 + signf(p.y - 2.0) * rail_limit_z
			elif absf(dist_to_riv) < river_half_block:
				if dist_to_riv <= 0.0:
					p.x = riv_cx - river_half_block
				else:
					p.x = riv_cx + river_half_block
		
		# 5. Outer Expanded Mountain Valley Perimeter
		if p.length() > 78.0:
			p = p.normalized() * 78.0
	
	return p

func _river_center_x(z: float) -> float:
	if map_id == 2:
		return 23.0 + sin(z * 0.042) * 3.8 + cos(z * 0.021) * 2.2
	return 24.5 + sin(z * 0.048) * 5.8 + cos(z * 0.025) * 3.2

func _make_water_ripple_texture() -> ImageTexture:
	var w: int = 128
	var h: int = 128
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fn := FastNoiseLite.new()
	fn.seed = 4040
	fn.frequency = 0.09
	for y: int in range(h):
		for x: int in range(w):
			var n: float = fn.get_noise_2d(float(x) * 1.4, float(y) * 0.55) * 0.5 + 0.5
			var streak: float = pow(clampf(n, 0.0, 1.0), 2.2)
			var col: Color = Color(0.10, 0.54, 0.78).lerp(Color(0.68, 0.94, 1.00), streak * 0.75)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

func _make_river_rapids_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, diffuse_burley, specular_schlick_ggx;

void vertex() {
	float rapid_mask = COLOR.r;
	float w1 = sin(VERTEX.z * 1.4 - TIME * 4.8 + VERTEX.x * 1.9) * 0.045;
	float w2 = cos(VERTEX.z * 2.9 - TIME * 7.2 - VERTEX.x * 2.7) * 0.032;
	float rapid_chop = sin(VERTEX.z * 5.2 - TIME * 11.0 + VERTEX.x * 4.3) * 0.095 * rapid_mask;
	VERTEX.y += w1 + w2 + rapid_chop;
	NORMAL = normalize(vec3(-cos(VERTEX.x * 2.5 - TIME * 5.0) * (0.18 + 0.35 * rapid_mask), 1.0, -cos(VERTEX.z * 2.5 - TIME * 6.0) * (0.22 + 0.40 * rapid_mask)));
}

void fragment() {
	float rapid_mask = COLOR.r;
	float edge_mask = COLOR.g;
	vec2 uv_flow1 = UV * vec2(3.0, 26.0) + vec2(0.0, -TIME * 0.85);
	vec2 uv_flow2 = UV * vec2(5.5, 42.0) + vec2(sin(UV.y * 18.0) * 0.15, -TIME * 1.35);
	
	float n1 = sin(uv_flow1.x * 6.2831 + sin(uv_flow1.y * 3.1415)) * 0.5 + 0.5;
	float n2 = cos(uv_flow2.x * 6.2831 - cos(uv_flow2.y * 6.2831)) * 0.5 + 0.5;
	float streaks = pow(clamp(n1 * 0.55 + n2 * 0.45, 0.0, 1.0), 1.8);
	
	vec3 deep_blue = vec3(0.05, 0.25, 0.46);
	vec3 teal_green = vec3(0.11, 0.48, 0.56);
	vec3 white_foam = vec3(0.95, 0.98, 1.00);
	
	vec3 base_water = mix(deep_blue, teal_green, clamp(rapid_mask * 0.85 + streaks * 0.35, 0.0, 1.0));
	float foam_amount = clamp(pow(rapid_mask, 1.15) * (0.55 + 0.65 * streaks) + edge_mask * (0.45 + 0.55 * n1) + pow(streaks, 3.2) * 0.28, 0.0, 1.0);
	
	ALBEDO = mix(base_water, white_foam, foam_amount);
	ROUGHNESS = mix(0.12, 0.65, foam_amount);
	SPECULAR = 0.75;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm

func _make_waterfall_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled;

void vertex() {
	float turb = sin(UV.y * 22.0 - TIME * 14.0 + UV.x * 12.0) * 0.14 * sin(UV.y * 3.14159);
	VERTEX += NORMAL * turb;
}

void fragment() {
	vec2 uv1 = UV * vec2(6.0, 14.0) + vec2(0.0, -TIME * 2.4);
	vec2 uv2 = UV * vec2(11.0, 24.0) + vec2(sin(UV.y * 10.0) * 0.08, -TIME * 3.6);
	float s1 = sin(uv1.x * 6.2831 + cos(uv1.y * 3.1415)) * 0.5 + 0.5;
	float s2 = cos(uv2.x * 6.2831 - sin(uv2.y * 6.2831)) * 0.5 + 0.5;
	float jet = clamp(s1 * 0.6 + s2 * 0.4, 0.0, 1.0);
	
	float crest_and_base = pow(1.0 - sin(UV.y * 3.14159), 1.6);
	float side_foam = pow(abs(UV.x - 0.5) * 2.0, 1.8) * 0.45;
	float foam = clamp(COLOR.r * 0.45 + pow(jet, 1.3) * 0.72 + crest_and_base * 0.65 + side_foam, 0.0, 1.0);
	
	vec3 aqua = vec3(0.14, 0.56, 0.74);
	vec3 pure_white = vec3(0.96, 0.99, 1.00);
	ALBEDO = mix(aqua, pure_white, foam);
	EMISSION = mix(vec3(0.04, 0.18, 0.26), vec3(0.28, 0.34, 0.38), foam);
	ROUGHNESS = mix(0.18, 0.58, foam);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm

func _build_curved_waterfall_chute(top_pos: Vector3, bot_pos: Vector3, w_top: float, w_bot: float, arch_out: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var v_steps: int = 22
	var u_steps: int = 14
	var fwd_dir: Vector3 = Vector3(bot_pos.x - top_pos.x, 0.0, bot_pos.z - top_pos.z).normalized()
	if fwd_dir.length_squared() < 0.001:
		fwd_dir = Vector3(0.0, 0.0, 1.0)
	var right_dir := Vector3(fwd_dir.z, 0.0, -fwd_dir.x)
	
	var grid: Array = []
	for vi: int in range(v_steps + 1):
		var tv: float = float(vi) / float(v_steps)
		# Parabolic waterfall trajectory: arches outward at the top lip, then plunges steeply
		var y_val: float = lerpf(top_pos.y, bot_pos.y, pow(tv, 1.35))
		var xz_base: Vector3 = top_pos.lerp(bot_pos, tv)
		xz_base.y = y_val
		var bulge: float = sin(tv * PI) * arch_out
		var row_w: float = lerpf(w_top, w_bot, tv)
		var row_pts: Array[Vector3] = []
		for ui: int in range(u_steps + 1):
			var tu: float = float(ui) / float(u_steps)
			var x_off: float = (tu - 0.5) * row_w
			var jet_ridge: float = sin(tu * PI * 5.0) * 0.18 + sin(tu * PI) * 0.35
			var pt: Vector3 = xz_base + right_dir * x_off + fwd_dir * (bulge + jet_ridge)
			row_pts.append(pt)
		grid.append(row_pts)
	
	for vi: int in range(v_steps):
		var r0: Array = grid[vi]
		var r1: Array = grid[vi + 1]
		var tv0: float = float(vi) / float(v_steps)
		var tv1: float = float(vi + 1) / float(v_steps)
		for ui: int in range(u_steps):
			var tu0: float = float(ui) / float(u_steps)
			var tu1: float = float(ui + 1) / float(u_steps)
			var p00: Vector3 = r0[ui]
			var p10: Vector3 = r0[ui + 1]
			var p11: Vector3 = r1[ui + 1]
			var p01: Vector3 = r1[ui]
			var nrm: Vector3 = (p10 - p00).cross(p01 - p00).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			var c_foam := Color(1.0, 1.0, 1.0, 1.0)
			st.set_color(c_foam); st.set_normal(nrm); st.set_uv(Vector2(tu0, tv0)); st.add_vertex(p00)
			st.set_color(c_foam); st.set_normal(nrm); st.set_uv(Vector2(tu1, tv0)); st.add_vertex(p10)
			st.set_color(c_foam); st.set_normal(nrm); st.set_uv(Vector2(tu1, tv1)); st.add_vertex(p11)
			st.set_color(c_foam); st.set_normal(nrm); st.set_uv(Vector2(tu0, tv0)); st.add_vertex(p00)
			st.set_color(c_foam); st.set_normal(nrm); st.set_uv(Vector2(tu1, tv1)); st.add_vertex(p11)
			st.set_color(c_foam); st.set_normal(nrm); st.set_uv(Vector2(tu0, tv1)); st.add_vertex(p01)
	return st.commit()

func _make_issyk_kul_lake_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, diffuse_burley, specular_schlick_ggx;

varying vec3 v_world_pos;
varying float v_shore_t;

void vertex() {
	v_shore_t = clamp(COLOR.r, 0.0, 1.0);
	float phase1 = VERTEX.x * 0.85 + TIME * 2.4 + sin(VERTEX.z * 0.18) * 1.6;
	float phase2 = VERTEX.x * 1.75 + TIME * 3.6 - cos(VERTEX.z * 0.32) * 1.2;
	float swell = sin(phase1) * 0.14 * smoothstep(0.0, 0.25, v_shore_t);
	float chop = cos(phase2) * 0.055 * smoothstep(0.02, 0.35, v_shore_t);
	float surf_break = pow(max(0.0, sin(VERTEX.x * 1.45 + TIME * 3.1 + sin(VERTEX.z * 0.25))), 3.0) * 0.16 * (1.0 - smoothstep(0.0, 0.38, v_shore_t));
	VERTEX.y += swell + chop + surf_break;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dx = cos(phase1) * 0.22 + sin(phase2) * 0.12;
	float dz = cos(VERTEX.z * 0.35 + TIME * 1.8) * 0.08;
	NORMAL = normalize(vec3(-dx, 1.0, -dz));
}

void fragment() {
	float shore_dist = v_shore_t;
	float wave_front1 = sin(v_world_pos.x * 1.35 + TIME * 2.8 + sin(v_world_pos.z * 0.22) * 1.8);
	float wave_front2 = cos(v_world_pos.x * 2.6 + TIME * 4.1 - cos(v_world_pos.z * 0.45) * 1.2);
	
	vec3 shallow_turquoise = vec3(0.08, 0.62, 0.68);
	vec3 mid_azure = vec3(0.04, 0.34, 0.58);
	vec3 deep_sapphire = vec3(0.02, 0.14, 0.34);
	
	vec3 water_col = mix(shallow_turquoise, mid_azure, smoothstep(0.0, 0.32, shore_dist));
	water_col = mix(water_col, deep_sapphire, smoothstep(0.28, 0.85, shore_dist));
	
	// Rolling white surf lines washing onto the sandy Issyk-Kul beach
	float swash_foam = smoothstep(0.14, 0.0, shore_dist) * (0.55 + 0.45 * sin(v_world_pos.x * 2.2 + TIME * 3.2 + sin(v_world_pos.z * 0.3) * 1.5));
	float breaker_line1 = smoothstep(0.72, 0.96, wave_front1) * smoothstep(0.45, 0.03, shore_dist);
	float breaker_line2 = smoothstep(0.78, 0.98, wave_front2) * smoothstep(0.75, 0.10, shore_dist) * 0.55;
	float foam = clamp(swash_foam + breaker_line1 * 0.85 + breaker_line2, 0.0, 1.0);
	
	// Warm golden sunset path shimmering across Lake Issyk-Kul
	float sun_path_z = exp(-pow((v_world_pos.z + 2.0) * 0.032, 2.0));
	float sparkle = pow(max(0.0, sin(v_world_pos.x * 3.2 + TIME * 3.8) * cos(v_world_pos.z * 2.4 - TIME * 2.1)), 4.0);
	float golden_glint = sun_path_z * (0.35 + 0.65 * sparkle) * smoothstep(0.03, 0.25, shore_dist);
	
	vec3 foam_col = vec3(0.99, 0.95, 0.88);
	vec3 sunset_gold = vec3(1.0, 0.68, 0.26);
	vec3 final_col = mix(water_col, sunset_gold, golden_glint * 0.58);
	final_col = mix(final_col, foam_col, foam);
	
	ALBEDO = final_col;
	EMISSION = sunset_gold * golden_glint * 0.42 + foam_col * foam * 0.12;
	ROUGHNESS = mix(0.08, 0.62, foam);
	METALLIC = mix(0.25, 0.02, foam);
	SPECULAR = 0.88;
	ALPHA = smoothstep(0.0, 0.025, shore_dist + foam * 0.04);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm

func _setup_issyk_kul_lake(river_root: Node3D) -> void:
	var sand_mat := StandardMaterial3D.new()
	sand_mat.albedo_color = Color(0.93, 0.79, 0.53)
	sand_mat.roughness = 0.78
	
	var wet_sand_mat := StandardMaterial3D.new()
	wet_sand_mat.albedo_color = Color(0.56, 0.43, 0.28)
	wet_sand_mat.roughness = 0.22
	wet_sand_mat.metallic = 0.15
	
	var lake_mat: ShaderMaterial = _make_issyk_kul_lake_shader_mat()
	
	# 1. Sculpted golden sandy beach & gentle dunes along the shoreline (x ≈ 14 .. 28, z = -150 .. 150)
	var st_sand := SurfaceTool.new()
	st_sand.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_sand.set_material(sand_mat)
	var st_water := SurfaceTool.new()
	st_water.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_water.set_material(lake_mat)
	
	var z_segs: int = 160
	var x_cols: int = 44
	var z_start: float = -155.0
	var z_end: float = 155.0
	var x_extent: float = 145.0
	
	for zi: int in range(z_segs):
		var tz0: float = float(zi) / float(z_segs)
		var tz1: float = float(zi + 1) / float(z_segs)
		var z0: float = lerpf(z_start, z_end, tz0)
		var z1: float = lerpf(z_start, z_end, tz1)
		var sx0: float = _river_center_x(z0)
		var sx1: float = _river_center_x(z1)
		
		# Gently raised warm golden sand beach berm on the shore side of the water
		var b_in0 := Vector3(sx0 - 9.5, 0.03, z0)
		var b_mid0 := Vector3(sx0 - 3.2, 0.22 + sin(z0 * 0.09) * 0.05, z0)
		var b_out0 := Vector3(sx0 + 1.2, 0.06, z0)
		var b_in1 := Vector3(sx1 - 9.5, 0.03, z1)
		var b_mid1 := Vector3(sx1 - 3.2, 0.22 + sin(z1 * 0.09) * 0.05, z1)
		var b_out1 := Vector3(sx1 + 1.2, 0.06, z1)
		st_sand.set_normal(Vector3.UP)
		st_sand.add_vertex(b_in0); st_sand.add_vertex(b_mid0); st_sand.add_vertex(b_mid1)
		st_sand.add_vertex(b_in0); st_sand.add_vertex(b_mid1); st_sand.add_vertex(b_in1)
		st_sand.add_vertex(b_mid0); st_sand.add_vertex(b_out0); st_sand.add_vertex(b_out1)
		st_sand.add_vertex(b_mid0); st_sand.add_vertex(b_out1); st_sand.add_vertex(b_mid1)
		
		# Expansive Issyk-Kul lake surface with vertex density near the surf zone
		for xi: int in range(x_cols):
			var u0: float = pow(float(xi) / float(x_cols), 1.45)
			var u1: float = pow(float(xi + 1) / float(x_cols), 1.45)
			var wx00: float = sx0 + u0 * x_extent
			var wx10: float = sx0 + u1 * x_extent
			var wx11: float = sx1 + u1 * x_extent
			var wx01: float = sx1 + u0 * x_extent
			var wy: float = 0.09
			var c0 := Color(u0, 0.0, 0.0, 1.0)
			var c1 := Color(u1, 0.0, 0.0, 1.0)
			st_water.set_normal(Vector3.UP)
			st_water.set_color(c0); st_water.set_uv(Vector2(u0, tz0)); st_water.add_vertex(Vector3(wx00, wy, z0))
			st_water.set_color(c1); st_water.set_uv(Vector2(u1, tz0)); st_water.add_vertex(Vector3(wx10, wy, z0))
			st_water.set_color(c1); st_water.set_uv(Vector2(u1, tz1)); st_water.add_vertex(Vector3(wx11, wy, z1))
			st_water.set_color(c0); st_water.set_uv(Vector2(u0, tz0)); st_water.add_vertex(Vector3(wx00, wy, z0))
			st_water.set_color(c1); st_water.set_uv(Vector2(u1, tz1)); st_water.add_vertex(Vector3(wx11, wy, z1))
			st_water.set_color(c0); st_water.set_uv(Vector2(u0, tz1)); st_water.add_vertex(Vector3(wx01, wy, z1))
	
	var beach_mi := MeshInstance3D.new()
	beach_mi.name = "IssykKulSandyBeach"
	beach_mi.mesh = st_sand.commit()
	river_root.add_child(beach_mi)
	
	var lake_mi := MeshInstance3D.new()
	lake_mi.name = "IssykKulWater"
	lake_mi.mesh = st_water.commit()
	river_root.add_child(lake_mi)
	
	# Smooth coastal boulders & wet pebbles scattered along the sandy beach
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var coast_rock_mat := StandardMaterial3D.new()
	coast_rock_mat.albedo_color = Color(0.54, 0.46, 0.36)
	coast_rock_mat.roughness = 0.55
	for r_i: int in range(38):
		var rz: float = rng.randf_range(-74.0, 74.0)
		var rx: float = _river_center_x(rz) + rng.randf_range(-5.5, 2.2)
		var r_rad: float = rng.randf_range(0.28, 0.78)
		var rock_mi := MeshInstance3D.new()
		rock_mi.mesh = _make_organic_boulder_mesh(r_rad, 4200 + r_i, coast_rock_mat if r_i % 2 == 0 else wet_sand_mat)
		rock_mi.position = Vector3(rx, r_rad * 0.22, rz)
		rock_mi.scale = Vector3(1.35, 0.48, 1.25)
		rock_mi.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), 0.0)
		river_root.add_child(rock_mi)
	
	_spawn_reed_patches(river_root)

func _setup_mountain_river() -> void:
	var old_riv: Node = get_node_or_null("MountainRiver")
	if old_riv != null:
		old_riv.queue_free()
	var river_root := Node3D.new()
	river_root.name = "MountainRiver"
	add_child(river_root)
	if map_id == 2:
		_setup_issyk_kul_lake(river_root)
		return
	
	var bank_mat := StandardMaterial3D.new()
	bank_mat.albedo_color = Color(0.52, 0.48, 0.40)
	bank_mat.roughness = 0.92
	
	var wet_rock_mat := StandardMaterial3D.new()
	wet_rock_mat.albedo_color = Color(0.26, 0.28, 0.31)
	wet_rock_mat.roughness = 0.38
	wet_rock_mat.metallic = 0.18
	
	var cliff_rock_mat := StandardMaterial3D.new()
	cliff_rock_mat.albedo_color = Color(0.32, 0.34, 0.38)
	cliff_rock_mat.roughness = 0.78
	
	var foam_mat := StandardMaterial3D.new()
	foam_mat.albedo_color = Color(0.94, 0.98, 1.00, 0.90)
	foam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	foam_mat.roughness = 0.30
	
	var river_shader_mat: ShaderMaterial = _make_river_rapids_shader_mat()
	var wf_shader_mat: ShaderMaterial = _make_waterfall_shader_mat()
	
	# =========================================================================
	# 1. MID-STREAM BOULDERS & RAPID LEDGES (so water hits rocks & swells into 3D waves!)
	# =========================================================================
	var rng := RandomNumberGenerator.new()
	rng.seed = 6161
	var rapid_rocks: Array[Dictionary] = []
	var rapid_zs: Array[float] = [
		-76.0, -68.0, -59.5, -51.0, -42.5, -34.0, -25.5, -17.5, -10.5, -4.5,
		8.5, 15.0, 22.5, 31.0, 40.0, 49.5, 59.0, 69.0, 78.0
	]
	for rz: float in rapid_zs:
		var rcx: float = _river_center_x(rz)
		# Place 2 to 3 submerged/semi-submerged boulders across the rapid ledge
		var cluster_cnt: int = rng.randi_range(2, 3)
		for c_i: int in range(cluster_cnt):
			var lat_off: float = rng.randf_range(-2.15, 2.15)
			var bx: float = rcx + lat_off
			var bz: float = rz + rng.randf_range(-1.1, 1.1)
			var brad: float = rng.randf_range(0.55, 1.15)
			rapid_rocks.append({"pos": Vector2(bx, bz), "r": brad})
			
			# 3D sculpted wet dark river boulder jutting out of the rushing water
			var b_mi := MeshInstance3D.new()
			b_mi.name = "MidStreamBoulder"
			b_mi.mesh = _make_organic_boulder_mesh(brad, rng.randi(), wet_rock_mat)
			b_mi.position = Vector3(bx, 0.08, bz)
			b_mi.scale = Vector3(1.25, 0.52, 1.10)
			b_mi.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), 0.0)
			river_root.add_child(b_mi)
			
			# 3D White-Water Standing Wave / Hydraulic Cushion wrapping over the rock!
			var wave_mi := MeshInstance3D.new()
			wave_mi.name = "RockStandingWave"
			var w_tor := TorusMesh.new()
			w_tor.inner_radius = brad * 0.58
			w_tor.outer_radius = brad * 1.18
			w_tor.rings = 14
			w_tor.ring_segments = 10
			w_tor.material = foam_mat
			wave_mi.mesh = w_tor
			wave_mi.position = Vector3(bx, 0.14, bz + 0.12)
			wave_mi.scale = Vector3(1.15, 0.65, 1.35)
			river_root.add_child(wave_mi)
	
	# =========================================================================
	# 2. 3D UNDULATING RIVER WATER MESH (180 longitudinal × 12 transverse grid)
	# =========================================================================
	var st_bank := SurfaceTool.new(); st_bank.begin(Mesh.PRIMITIVE_TRIANGLES); st_bank.set_material(bank_mat)
	var st_water := SurfaceTool.new(); st_water.begin(Mesh.PRIMITIVE_TRIANGLES); st_water.set_material(river_shader_mat)
	
	var z_segs: int = 180
	var x_cols: int = 12
	var z_start: float = -84.0
	var z_end: float = 88.0
	var bank_hw: float = 5.65 if map_id == 3 else 4.65
	var water_hw: float = 4.25 if map_id == 3 else 3.35
	
	var water_grid: Array = []
	var water_colors: Array = []
	for zi: int in range(z_segs + 1):
		var tz: float = float(zi) / float(z_segs)
		var z_val: float = lerpf(z_start, z_end, tz)
		var cx: float = _river_center_x(z_val)
		var row_pts: Array[Vector3] = []
		var row_cols: Array[Color] = []
		for xi: int in range(x_cols + 1):
			var tx: float = float(xi) / float(x_cols)
			var lat: float = (tx - 0.5) * 2.0
			var wx: float = cx + lat * water_hw
			var wy: float = 0.06
			var rapid_intensity: float = 0.0
			
			# Check proximity to every mid-stream boulder & rapid ledge:
			# Water swells UP into a standing wave over the boulder and churns into white-water foam!
			for rk: Dictionary in rapid_rocks:
				var rpos: Vector2 = rk["pos"]
				var rrad: float = float(rk["r"])
				var d: float = Vector2(wx - rpos.x, z_val - rpos.y).length()
				if d < rrad * 2.6:
					var prox: float = 1.0 - (d / (rrad * 2.6))
					# Standing wave crest over & just downstream of the rock
					var wave_h: float = sin(prox * PI) * 0.28 * rrad
					wy += wave_h
					rapid_intensity = maxf(rapid_intensity, pow(prox, 0.85))
			
			# Natural cross-stream rapid steps every ~9 meters (like the white-water shelves in the photo!)
			var shelf_wave: float = pow(maxf(0.0, sin(z_val * 0.42 + cos(wx * 0.6) * 1.2)), 3.0)
			var rapid_boost: float = 1.65 if map_id == 3 else 1.0
			wy += shelf_wave * 0.16 * rapid_boost
			rapid_intensity = clampf((rapid_intensity + shelf_wave * 0.78) * rapid_boost, 0.0, 1.0)
			
			var edge_foam: float = pow(absf(lat), 2.4)
			row_pts.append(Vector3(wx, wy, z_val))
			row_cols.append(Color(rapid_intensity, edge_foam, 0.0, 1.0))
		water_grid.append(row_pts)
		water_colors.append(row_cols)
	
	for zi: int in range(z_segs):
		var t0: float = float(zi) / float(z_segs)
		var t1: float = float(zi + 1) / float(z_segs)
		var z0: float = lerpf(z_start, z_end, t0)
		var z1: float = lerpf(z_start, z_end, t1)
		var cx0: float = _river_center_x(z0)
		var cx1: float = _river_center_x(z1)
		
		# Pebble bank strip
		var b00 := Vector3(cx0 - bank_hw, 0.018, z0)
		var b10 := Vector3(cx0 + bank_hw, 0.018, z0)
		var b11 := Vector3(cx1 + bank_hw, 0.018, z1)
		var b01 := Vector3(cx1 - bank_hw, 0.018, z1)
		st_bank.set_normal(Vector3.UP)
		st_bank.add_vertex(b00); st_bank.add_vertex(b10); st_bank.add_vertex(b11)
		st_bank.add_vertex(b00); st_bank.add_vertex(b11); st_bank.add_vertex(b01)
		
		var r_pts0: Array = water_grid[zi]
		var r_pts1: Array = water_grid[zi + 1]
		var r_col0: Array = water_colors[zi]
		var r_col1: Array = water_colors[zi + 1]
		for xi: int in range(x_cols):
			var u0: float = float(xi) / float(x_cols)
			var u1: float = float(xi + 1) / float(x_cols)
			var p00: Vector3 = r_pts0[xi]
			var p10: Vector3 = r_pts0[xi + 1]
			var p11: Vector3 = r_pts1[xi + 1]
			var p01: Vector3 = r_pts1[xi]
			var c00: Color = r_col0[xi]
			var c10: Color = r_col0[xi + 1]
			var c11: Color = r_col1[xi + 1]
			var c01: Color = r_col1[xi]
			var nrm: Vector3 = (p01 - p00).cross(p10 - p00).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			st_water.set_normal(nrm); st_water.set_color(c00); st_water.set_uv(Vector2(u0, t0)); st_water.add_vertex(p00)
			st_water.set_normal(nrm); st_water.set_color(c10); st_water.set_uv(Vector2(u1, t0)); st_water.add_vertex(p10)
			st_water.set_normal(nrm); st_water.set_color(c11); st_water.set_uv(Vector2(u1, t1)); st_water.add_vertex(p11)
			st_water.set_normal(nrm); st_water.set_color(c00); st_water.set_uv(Vector2(u0, t0)); st_water.add_vertex(p00)
			st_water.set_normal(nrm); st_water.set_color(c11); st_water.set_uv(Vector2(u1, t1)); st_water.add_vertex(p11)
			st_water.set_normal(nrm); st_water.set_color(c01); st_water.set_uv(Vector2(u0, t1)); st_water.add_vertex(p01)
	
	var bank_mi := MeshInstance3D.new(); bank_mi.name = "RiverBanks"; bank_mi.mesh = st_bank.commit(); river_root.add_child(bank_mi)
	var water_mi := MeshInstance3D.new(); water_mi.name = "RiverWater"; water_mi.mesh = st_water.commit(); river_root.add_child(water_mi)
	
	# =========================================================================
	# 3. 100x BETTER 3-TIER 3D MOUNTAIN WATERFALL AMPHITHEATER (at z = -81 .. -98, or grand Arslanbob waterfall on map 4!)
	# =========================================================================
	var wf_root := Node3D.new()
	wf_root.name = "MountainWaterfall"
	var wf_z: float = -54.0 if map_id == 4 else -83.0
	var wf_cx: float = _river_center_x(wf_z)
	wf_root.position = Vector3(wf_cx, 0.0, wf_z)
	wf_root.rotation_degrees = Vector3(0.0, -24.0 if map_id == 4 else -18.0, 0.0)
	if map_id == 4:
		wf_root.scale = Vector3(1.55, 1.65, 1.45)
	river_root.add_child(wf_root)
	
	# 3 Curved 3D Parabolic Waterfall Chutes (Upper, Middle, Lower Plunge)
	var upper_chute := MeshInstance3D.new()
	upper_chute.name = "UpperWaterfallCascade"
	upper_chute.mesh = _build_curved_waterfall_chute(Vector3(0.0, 31.0, -14.5), Vector3(0.0, 19.5, -9.2), 5.2, 6.4, 1.4, wf_shader_mat)
	wf_root.add_child(upper_chute)
	
	var mid_chute := MeshInstance3D.new()
	mid_chute.name = "MiddleWaterfallCascade"
	mid_chute.mesh = _build_curved_waterfall_chute(Vector3(0.0, 20.0, -9.5), Vector3(0.0, 9.2, -4.4), 6.2, 7.6, 1.7, wf_shader_mat)
	wf_root.add_child(mid_chute)
	
	var lower_chute := MeshInstance3D.new()
	lower_chute.name = "LowerWaterfallCascade"
	lower_chute.mesh = _build_curved_waterfall_chute(Vector3(0.0, 9.8, -4.8), Vector3(0.0, 0.05, 0.8), 7.4, 8.8, 1.9, wf_shader_mat)
	wf_root.add_child(lower_chute)
	
	# Towering Wet Canyon Cliff Crags framing the left & right sides of the waterfall + rocky step ledges
	for side_s: float in [-1.0, 1.0]:
		for tier_i: int in range(4):
			var cy: float = 4.0 + float(tier_i) * 7.2
			var cz: float = -2.0 - float(tier_i) * 3.6
			var cr_rad: float = 3.2 - float(tier_i) * 0.3
			var crag_mi := MeshInstance3D.new()
			crag_mi.mesh = _make_organic_boulder_mesh(cr_rad, 900 + tier_i * 7 + int(side_s + 2.0), cliff_rock_mat)
			crag_mi.position = Vector3(side_s * (3.8 + float(tier_i) * 0.25), cy, cz)
			crag_mi.scale = Vector3(1.1, 1.65, 1.2)
			wf_root.add_child(crag_mi)
	
	# Intermediate jagged rocks splitting the waterfall cascades
	for ledge_pt: Vector3 in [Vector3(-1.6, 19.5, -9.0), Vector3(1.8, 19.3, -9.1), Vector3(-2.1, 9.4, -4.3), Vector3(0.4, 9.6, -4.2), Vector3(2.2, 9.3, -4.4)]:
		var l_rock := MeshInstance3D.new()
		l_rock.mesh = _make_organic_boulder_mesh(1.35, int(absf(ledge_pt.x * 100.0)), wet_rock_mat)
		l_rock.position = ledge_pt
		l_rock.scale = Vector3(1.3, 0.8, 1.1)
		wf_root.add_child(l_rock)
		
		var l_foam := MeshInstance3D.new()
		var lf_sph := SphereMesh.new()
		lf_sph.radius = 1.45
		lf_sph.height = 1.2
		lf_sph.material = foam_mat
		l_foam.mesh = lf_sph
		l_foam.position = ledge_pt + Vector3(0.0, 0.35, 0.45)
		wf_root.add_child(l_foam)
	
	# Thundering Plunge Pool Foam Rings & Mist Boulders at the base of the waterfall
	for sp_i: int in range(14):
		var ang: float = float(sp_i) * TAU / 14.0
		var sp_mi := MeshInstance3D.new()
		var sp_sph := SphereMesh.new()
		sp_sph.radius = rng.randf_range(1.1, 2.2)
		sp_sph.height = sp_sph.radius * 0.95
		sp_sph.material = foam_mat
		sp_mi.mesh = sp_sph
		sp_mi.position = Vector3(cos(ang) * rng.randf_range(1.2, 4.4), rng.randf_range(0.25, 0.85), 0.6 + sin(ang) * rng.randf_range(0.8, 2.4))
		wf_root.add_child(sp_mi)
	
	# =========================================================================
	# 4. NATURAL GRAVEL & BOULDER RIVERBANKS (like the rocky shore in the photo!)
	# =========================================================================
	for r_i: int in range(68):
		var rz: float = rng.randf_range(-80.0, 82.0)
		if absf(rz - 2.0) < 3.5:
			continue
		var side_s: float = -1.0 if (r_i % 2 == 0) else 1.0
		var rx: float = _river_center_x(rz) + side_s * rng.randf_range(3.2, 4.6)
		var r_rad: float = rng.randf_range(0.35, 0.92)
		var rock_mi := MeshInstance3D.new()
		rock_mi.mesh = _make_organic_boulder_mesh(r_rad, 3000 + r_i, cliff_rock_mat if r_i % 3 == 0 else wet_rock_mat)
		rock_mi.position = Vector3(rx, r_rad * 0.25, rz)
		rock_mi.scale = Vector3(1.2, 0.68, 1.15)
		rock_mi.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), 0.0)
		river_root.add_child(rock_mi)
	
	# =========================================================================
	# 5. WOODEN FOOTBRIDGE ACROSS THE RIVER (at z = 2.0)
	# =========================================================================
	var br_node := Node3D.new()
	br_node.name = "RiverWoodenBridge"
	var br_cx: float = _river_center_x(2.0)
	br_node.position = Vector3(br_cx, 0.0, 2.0)
	river_root.add_child(br_node)
	
	var br_wood := StandardMaterial3D.new()
	br_wood.albedo_color = Color(0.54, 0.35, 0.18)
	br_wood.roughness = 0.84
	for p_i: int in range(-9, 10):
		var px_off: float = float(p_i) * 0.42
		var arch_y: float = 0.14 + (1.0 - pow(float(p_i) / 9.5, 2.0)) * 0.32
		var plank_mi := MeshInstance3D.new()
		var p_box := BoxMesh.new()
		p_box.size = Vector3(0.36, 0.07, 2.6)
		p_box.material = br_wood
		plank_mi.mesh = p_box
		plank_mi.position = Vector3(px_off, arch_y, 0.0)
		br_node.add_child(plank_mi)
	for rail_s: float in [-1.0, 1.0]:
		var rail_z: float = rail_s * 1.22
		for post_x: float in [-3.4, -1.7, 0.0, 1.7, 3.4]:
			var post_mi := MeshInstance3D.new()
			var post_box := BoxMesh.new()
			post_box.size = Vector3(0.10, 0.85, 0.10)
			post_box.material = br_wood
			post_mi.mesh = post_box
			post_mi.position = Vector3(post_x, 0.62, rail_z)
			br_node.add_child(post_mi)
		var top_rail := MeshInstance3D.new()
		var tr_box := BoxMesh.new()
		tr_box.size = Vector3(7.2, 0.08, 0.08)
		tr_box.material = br_wood
		top_rail.mesh = tr_box
		top_rail.position = Vector3(0.0, 1.02, rail_z)
		br_node.add_child(top_rail)
	
	_spawn_reed_patches(river_root)

func _spawn_reed_patches(river_root: Node3D) -> void:
	_reed_patches.clear()
	var stalk_mat := StandardMaterial3D.new()
	stalk_mat.albedo_color = Color(0.76, 0.72, 0.34)
	stalk_mat.roughness = 0.80
	
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.28, 0.68, 0.20)
	leaf_mat.roughness = 0.78
	
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.32, 0.18, 0.09)
	head_mat.roughness = 0.90
	
	# Place lush Reed / Cattail patches strictly along the riverbanks (far away from yurts, tools, and canvases)!
	var patch_positions: Array[Vector3] = [
		Vector3(_river_center_x(-18.0) - 3.6, 0.0, -18.0),
		Vector3(_river_center_x(-14.0) - 3.6, 0.0, -14.0),
		Vector3(_river_center_x(-10.0) - 3.6, 0.0, -10.0),
		Vector3(_river_center_x(-6.0) - 3.5, 0.0, -6.0),
		Vector3(_river_center_x(-2.5) - 3.6, 0.0, -2.5),
		Vector3(_river_center_x(6.5) - 3.6, 0.0, 6.5),
		Vector3(_river_center_x(11.0) - 3.5, 0.0, 11.0),
		Vector3(_river_center_x(16.0) - 3.6, 0.0, 16.0),
		Vector3(_river_center_x(20.5) - 3.6, 0.0, 20.5),
		Vector3(_river_center_x(25.0) - 3.6, 0.0, 25.0),
		Vector3(_river_center_x(-12.0) + 3.6, 0.0, -12.0),
		Vector3(_river_center_x(9.0) + 3.6, 0.0, 9.0),
	]
	if map_id == 2:
		patch_positions = [
			Vector3(_river_center_x(-18.0) - 4.2, 0.0, -18.0),
			Vector3(_river_center_x(-14.0) - 4.0, 0.0, -14.0),
			Vector3(_river_center_x(-10.0) - 4.2, 0.0, -10.0),
			Vector3(_river_center_x(-6.0) - 3.9, 0.0, -6.0),
			Vector3(_river_center_x(-2.5) - 4.2, 0.0, -2.5),
			Vector3(_river_center_x(6.5) - 4.2, 0.0, 6.5),
			Vector3(_river_center_x(11.0) - 3.9, 0.0, 11.0),
			Vector3(_river_center_x(16.0) - 4.2, 0.0, 16.0),
			Vector3(_river_center_x(20.5) - 4.2, 0.0, 20.5),
			Vector3(_river_center_x(25.0) - 4.2, 0.0, 25.0),
			Vector3(_river_center_x(-22.0) - 4.0, 0.0, -22.0),
			Vector3(_river_center_x(13.5) - 4.1, 0.0, 13.5),
		]
	for p_idx: int in range(patch_positions.size()):
		var rp_node := Node3D.new()
		rp_node.name = "ReedPatch_" + str(p_idx)
		rp_node.position = patch_positions[p_idx]
		river_root.add_child(rp_node)
		
		for s_i: int in range(9):
			var ang: float = float(s_i) * TAU / 9.0
			var r_off: float = 0.12 + float(s_i % 3) * 0.18
			var sx: float = cos(ang) * r_off
			var sz: float = sin(ang) * r_off
			var sh: float = 1.65 + float(s_i % 3) * 0.18
			
			var st_mi := MeshInstance3D.new()
			var st_cyl := CylinderMesh.new()
			st_cyl.top_radius = 0.016
			st_cyl.bottom_radius = 0.024
			st_cyl.height = sh
			st_cyl.radial_segments = 8
			st_cyl.material = stalk_mat
			st_mi.mesh = st_cyl
			st_mi.position = Vector3(sx, sh * 0.5, sz)
			rp_node.add_child(st_mi)
			
			# Dark-brown cattail head at top of reed stalk
			var hd_mi := MeshInstance3D.new()
			var hd_cyl := CylinderMesh.new()
			hd_cyl.top_radius = 0.038
			hd_cyl.bottom_radius = 0.038
			hd_cyl.height = 0.28
			hd_cyl.radial_segments = 8
			hd_cyl.material = head_mat
			hd_mi.mesh = hd_cyl
			hd_mi.position = Vector3(sx, sh - 0.22, sz)
			rp_node.add_child(hd_mi)
			
			# Long narrow green reed leaves
			for l_s: float in [-1.0, 1.0]:
				var lf_mi := MeshInstance3D.new()
				var lf_box := BoxMesh.new()
				lf_box.size = Vector3(0.02, 0.55, 0.045)
				lf_box.material = leaf_mat
				lf_mi.mesh = lf_box
				lf_mi.position = Vector3(sx + l_s * 0.08, sh * 0.45, sz)
				lf_mi.rotation_degrees = Vector3(0.0, float(s_i) * 25.0, l_s * -22.0)
				rp_node.add_child(lf_mi)
		
		if p_idx == 2 or p_idx == 6:
			var r_lbl := Label3D.new()
			r_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			r_lbl.position = Vector3(0.0, 2.35, 0.0)
			r_lbl.font_size = 34
			r_lbl.outline_size = 9
			r_lbl.modulate = Color(0.95, 1.0, 0.65, 1.0)
			r_lbl.text = "Камыш (коси косой — Слот 4)"
			rp_node.add_child(r_lbl)
		
		_reed_patches.append({
			"node": rp_node,
			"cut": false,
		})

func _make_organic_boulder_mesh(radius: float, seed_v: int, mat: Material) -> ArrayMesh:
	var sph := SphereMesh.new()
	sph.radius = radius
	sph.height = radius * 1.7
	sph.radial_segments = 10
	sph.rings = 7
	var st := SurfaceTool.new()
	st.create_from(sph, 0)
	var arr: Array = st.commit_to_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var fn := FastNoiseLite.new()
	fn.seed = seed_v
	fn.frequency = 1.8
	for i: int in range(verts.size()):
		var v: Vector3 = verts[i]
		var disp: float = 1.0 + fn.get_noise_3d(v.x * 2.0, v.y * 2.0, v.z * 2.0) * 0.28
		verts[i] = v * disp
		norms[i] = (v * disp).normalized()
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	var out_m := ArrayMesh.new()
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	out_m.surface_set_material(0, mat)
	return out_m

func _make_alpine_mountain_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 rock_dark_col = vec3(0.24, 0.26, 0.30);
uniform vec3 rock_light_col = vec3(0.46, 0.44, 0.41);
varying vec3 v_world_pos;
varying vec3 v_world_nrm;

float hash31(vec3 p) {
	p = fract(p * vec3(443.897, 441.423, 437.195));
	p += dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

float noise3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i), hash31(i + vec3(1,0,0)), f.x),
			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x), f.y), f.z);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise3d(p);
		p *= 2.15;
		a *= 0.5;
	}
	return v;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wp = v_world_pos;
	vec3 wn = normalize(v_world_nrm);
	float h = wp.y;
	float n_macro = fbm(wp * 0.065);
	float n_detail = fbm(wp * 0.35 + vec3(0.0, n_macro * 2.5, 0.0));
	float strata = sin(wp.y * 1.4 + n_macro * 6.0) * 0.5 + 0.5;
	
	// Rock palette: stratified dark slate, warm granite / red sandstone per map biome
	vec3 rock_col = mix(rock_dark_col, rock_light_col, clamp(strata * 0.65 + n_detail * 0.45, 0.0, 1.0));
	
	// Lower alpine meadow & mossy forest foothills
	vec3 foothill_green = mix(vec3(0.16, 0.42, 0.14), vec3(0.32, 0.58, 0.20), n_detail);
	float grass_mask = smoothstep(22.0, 6.0, h + n_macro * 6.0) * smoothstep(0.52, 0.78, wn.y);
	vec3 surface_col = mix(rock_col, foothill_green, grass_mask);
	
	// High-altitude snowfields, ridge snow, and glacial blue-white ice
	float snow_alt = smoothstep(24.0, 38.0, h + (n_macro - 0.5) * 10.0);
	float snow_slope = smoothstep(0.34, 0.68, wn.y + n_detail * 0.18);
	float snow_mask = clamp(snow_alt * snow_slope + smoothstep(42.0, 52.0, h) * 0.75, 0.0, 1.0);
	vec3 glacier_snow = mix(vec3(0.86, 0.93, 0.99), vec3(0.99, 0.99, 1.0), n_detail);
	surface_col = mix(surface_col, glacier_snow, snow_mask);
	
	ALBEDO = surface_col;
	ROUGHNESS = mix(mix(0.88, 0.78, grass_mask), 0.38, snow_mask);
	SPECULAR = mix(0.25, 0.65, snow_mask);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	if map_id == 3:
		sm.set_shader_parameter("rock_dark_col", Vector3(0.48, 0.18, 0.12))
		sm.set_shader_parameter("rock_light_col", Vector3(0.76, 0.34, 0.20))
	elif map_id == 5:
		sm.set_shader_parameter("rock_dark_col", Vector3(0.32, 0.24, 0.18))
		sm.set_shader_parameter("rock_light_col", Vector3(0.58, 0.46, 0.32))
	elif map_id == 9:
		sm.set_shader_parameter("rock_dark_col", Vector3(0.15, 0.17, 0.22))
		sm.set_shader_parameter("rock_light_col", Vector3(0.34, 0.37, 0.42))
	elif map_id == 10:
		sm.set_shader_parameter("rock_dark_col", Vector3(0.30, 0.35, 0.44))
		sm.set_shader_parameter("rock_light_col", Vector3(0.62, 0.68, 0.76))
	return sm

func _setup_surrounding_mountains() -> void:
	for child: Node in mountains_container.get_children():
		child.queue_free()
	
	var mtn_shader_mat: ShaderMaterial = _make_alpine_mountain_shader_mat()
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err: Error = doc.append_from_file("res://assets/models/mountain_range.gltf", state)
	if err == OK:
		var generated_scene: Node = doc.generate_scene(state)
		if generated_scene != null:
			mountains_container.add_child(generated_scene)
			var m_list: Array[MeshInstance3D] = []
			_collect_meshes(generated_scene, m_list)
			for m_inst: MeshInstance3D in m_list:
				m_inst.material_override = mtn_shader_mat
			var gen_3d: Node3D = generated_scene as Node3D
			if gen_3d != null:
				if map_id == 2:
					gen_3d.scale = Vector3(1.65, 0.92, 1.15)
					gen_3d.position = Vector3(45.0, -3.5, 0.0)
				else:
					gen_3d.scale = Vector3.ONE
					gen_3d.position = Vector3.ZERO
	
	# Add sculpted rocky foothill crags & boulders + alpine pine clusters along the foot of the mountains
	var rng := RandomNumberGenerator.new()
	rng.seed = 3344
	for c_i: int in range(32):
		var c_ang: float = float(c_i) * TAU / 32.0 + rng.randf_range(-0.05, 0.05)
		var c_dist: float = rng.randf_range(79.0, 91.0)
		var cx: float = sin(c_ang) * c_dist
		var cz: float = cos(c_ang) * c_dist
		if map_id == 2 and cx > _river_center_x(cz) - 10.0:
			continue
		if absf(cx - _river_center_x(cz)) < 9.0:
			continue
		var crag_mi := MeshInstance3D.new()
		crag_mi.name = "FoothillCrag_" + str(c_i)
		crag_mi.mesh = _make_organic_boulder_mesh(rng.randf_range(3.2, 5.8), 500 + c_i, mtn_shader_mat)
		crag_mi.position = Vector3(cx, rng.randf_range(1.2, 3.4), cz)
		crag_mi.scale = Vector3(rng.randf_range(1.1, 1.6), rng.randf_range(0.9, 1.5), rng.randf_range(1.1, 1.6))
		crag_mi.rotation.y = rng.randf_range(0.0, TAU)
		mountains_container.add_child(crag_mi)
	
	for i: int in range(54):
		var angle: float = float(i) * TAU / 54.0 + rng.randf_range(-0.04, 0.04)
		var dist: float = rng.randf_range(76.5, 86.5)
		var px: float = sin(angle) * dist
		var pz: float = cos(angle) * dist
		if map_id == 2 and px > _river_center_x(pz) - 8.0:
			continue
		if absf(px - _river_center_x(pz)) < 6.0:
			continue
		_ensure_tree_templates_loaded()
		var pine: Node3D = (_pine_template.duplicate() as Node3D) if _pine_template != null else (PINE_SCENE.instantiate() as Node3D)
		var sc: float = rng.randf_range(0.85, 1.55)
		pine.position = Vector3(px, -0.08 * sc, pz)
		pine.scale = Vector3.ONE * sc
		pine.rotation.y = rng.randf_range(0.0, TAU)
		mountains_container.add_child(pine)
		_add_cylinder_collider(pine, Vector3.ZERO, 0.38 * sc, 3.0, false)
	
	if map_id == 3:
		_spawn_jeti_oguz_red_cliffs(mtn_shader_mat)

func _make_red_sandstone_cliff_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wp = v_world_pos;
	float strata = sin(wp.y * 2.4 + sin(wp.x * 0.45 + wp.z * 0.35) * 2.2) * 0.5 + 0.5;
	float fine_band = cos(wp.y * 7.5 + wp.x * 0.8) * 0.5 + 0.5;
	vec3 deep_terracotta = vec3(0.46, 0.13, 0.08);
	vec3 bright_sandstone = vec3(0.84, 0.32, 0.16);
	vec3 ochre_streak = vec3(0.92, 0.52, 0.24);
	vec3 col = mix(deep_terracotta, bright_sandstone, strata);
	col = mix(col, ochre_streak, pow(fine_band, 3.0) * 0.35);
	ALBEDO = col;
	ROUGHNESS = 0.86;
	SPECULAR = 0.22;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm

func _spawn_jeti_oguz_red_cliffs(_red_mat: ShaderMaterial) -> void:
	var cliff_mat: ShaderMaterial = _make_red_sandstone_cliff_mat()
	# 1. «Семь Быков» (Seven Bulls) — 7 monumental crimson sandstone ribs rising prominently in the valley
	var bulls_root := Node3D.new()
	bulls_root.name = "JetiOguzSevenBulls"
	bulls_root.position = Vector3(-16.0, 0.0, -40.0)
	bulls_root.rotation_degrees = Vector3(0.0, 16.0, 0.0)
	mountains_container.add_child(bulls_root)
	for b_i: int in range(7):
		var bx: float = (float(b_i) - 3.0) * 5.8
		var bz: float = -absf(float(b_i) - 3.0) * 1.2
		var bh: float = 24.0 - absf(float(b_i) - 2.5) * 1.6
		var bull_mi := MeshInstance3D.new()
		bull_mi.name = "RedBullCliff_" + str(b_i + 1)
		bull_mi.mesh = _make_organic_boulder_mesh(4.8, 8100 + b_i * 13, cliff_mat)
		bull_mi.position = Vector3(bx, bh * 0.44, bz)
		bull_mi.scale = Vector3(0.96, bh / 7.0, 1.65)
		bull_mi.rotation_degrees = Vector3(-12.0, -8.0 + float(b_i) * 3.0, 6.0)
		bulls_root.add_child(bull_mi)
	
	# 2. «Разбитое Сердце» (Broken Heart Rock) — iconic cleft red sandstone monument clearly visible in the valley
	var heart_root := Node3D.new()
	heart_root.name = "JetiOguzBrokenHeart"
	heart_root.position = Vector3(13.5, 0.0, -34.0)
	heart_root.rotation_degrees = Vector3(0.0, -14.0, 0.0)
	mountains_container.add_child(heart_root)
	for side_i: int in [-1, 1]:
		var lobe_mi := MeshInstance3D.new()
		lobe_mi.name = "HeartLobe_" + ("L" if side_i < 0 else "R")
		lobe_mi.mesh = _make_organic_boulder_mesh(4.5, 8300 + side_i, cliff_mat)
		lobe_mi.position = Vector3(float(side_i) * 3.4, 8.2, 0.0)
		lobe_mi.scale = Vector3(1.18, 2.35, 1.25)
		lobe_mi.rotation_degrees = Vector3(0.0, 0.0, float(-side_i) * 18.0)
		heart_root.add_child(lobe_mi)

func _is_in_cleared_work_zone(gx: float, gz: float) -> bool:
	var pt := Vector2(gx, gz)
	# 1. Prototype Yurt at (0, 0) + entrance doorway area
	if pt.length() < 4.95:
		return true
	if absf(gx) < 2.2 and gz > 2.5 and gz < 6.4:
		return true
	# 2. Player-Built Yurt Construction Site (YurtPlankFloorBlueprint) at (8.35, 2.25)
	if pt.distance_to(Vector2(8.35, 2.25)) < 5.15:
		return true
	# 3. Instructional Signboard at (3.65, 3.1) & Tool Upgrade Table at (3.8, -3.2)
	if pt.distance_to(Vector2(3.65, 3.1)) < 3.1:
		return true
	if pt.distance_to(Vector2(3.8, -3.2)) < 2.9:
		return true
	# 4. All Wooden Tools (Log Trough, Glow Rect, Sawing Stump, Tunduk Bending Table) + Both Felt Canvases (1st & 2nd Canvas)
	var to_mill: Vector2 = (pt - Vector2(-6.25, 2.15)).rotated(deg_to_rad(30.0))
	if to_mill.x > -7.6 and to_mill.x < 2.8 and to_mill.y > -7.6 and to_mill.y < 3.4:
		return true
	# 5. Mountain River channel + Footbridge (or Issyk-Kul sandy beach & lake)
	if map_id == 2 and gx > _river_center_x(gz) - 9.2:
		return true
	if absf(gx - _river_center_x(gz)) < 4.6:
		return true
	return false

func _make_wind_grass_shader_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

varying float v_height_t;
varying vec4 v_color;

void vertex() {
	v_height_t = clamp(1.0 - UV.y, 0.0, 1.0);
	v_color = COLOR;
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float wind_wave = sin(TIME * 2.2 + world_pos.x * 0.35 + world_pos.z * 0.28) * 0.11
					+ cos(TIME * 3.4 - world_pos.z * 0.45) * 0.05;
	float bend = v_height_t * v_height_t;
	VERTEX.x += wind_wave * bend;
	VERTEX.z += wind_wave * 0.65 * bend;
}

void fragment() {
	vec3 root_col = v_color.rgb * vec3(0.48, 0.62, 0.42);
	vec3 tip_col = mix(v_color.rgb * vec3(1.18, 1.22, 0.72), vec3(0.98, 0.94, 0.55), 0.18);
	ALBEDO = mix(root_col, tip_col, smoothstep(0.0, 0.95, v_height_t));
	ROUGHNESS = mix(0.78, 0.46, v_height_t);
	SPECULAR = 0.28;
	BACKLIGHT = vec3(0.28, 0.45, 0.12) * v_height_t;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm

func _build_realistic_grass_tuft_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	
	# 6 arched, tapering 3-segment grass blades per tuft arranged in a natural rosette
	var blade_count: int = 6
	for b_i: int in range(blade_count):
		var yaw: float = float(b_i) * TAU / float(blade_count) + float(b_i % 2) * 0.28
		var dir_x: float = cos(yaw)
		var dir_z: float = sin(yaw)
		var side_x: float = -dir_z
		var side_z: float = dir_x
		var r_base: float = 0.04 + float(b_i % 3) * 0.025
		var b_height: float = 0.42 + float(b_i % 3) * 0.09
		var arch_out: float = 0.14 + float(b_i % 2) * 0.06
		var w_base: float = 0.038
		var segs: int = 3
		for s: int in range(segs):
			var t0: float = float(s) / float(segs)
			var t1: float = float(s + 1) / float(segs)
			var w0: float = w_base * (1.0 - t0 * 0.88)
			var w1: float = w_base * (1.0 - t1 * 0.96)
			var c0 := Vector3(dir_x * (r_base + arch_out * t0 * t0), b_height * t0 - 0.04 * t0 * t0, dir_z * (r_base + arch_out * t0 * t0))
			var c1 := Vector3(dir_x * (r_base + arch_out * t1 * t1), b_height * t1 - 0.04 * t1 * t1, dir_z * (r_base + arch_out * t1 * t1))
			var side0 := Vector3(side_x * w0, 0.0, side_z * w0)
			var side1 := Vector3(side_x * w1, 0.0, side_z * w1)
			var p00: Vector3 = c0 - side0
			var p10: Vector3 = c0 + side0
			var p11: Vector3 = c1 + side1
			var p01: Vector3 = c1 - side1
			var nrm: Vector3 = Vector3(-dir_x * 0.35, 0.92, -dir_z * 0.35).normalized()
			st.set_normal(nrm)
			st.set_uv(Vector2(0.0, 1.0 - t0)); st.add_vertex(p00)
			st.set_uv(Vector2(1.0, 1.0 - t0)); st.add_vertex(p10)
			st.set_uv(Vector2(1.0, 1.0 - t1)); st.add_vertex(p11)
			st.set_uv(Vector2(0.0, 1.0 - t0)); st.add_vertex(p00)
			st.set_uv(Vector2(1.0, 1.0 - t1)); st.add_vertex(p11)
			st.set_uv(Vector2(0.0, 1.0 - t1)); st.add_vertex(p01)
	return st.commit()

func _setup_grass_blades() -> void:
	var grass_shader_mat: ShaderMaterial = _make_wind_grass_shader_mat()
	var tuft_mesh: ArrayMesh = _build_realistic_grass_tuft_mesh(grass_shader_mat)
	
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = tuft_mesh
	var count: int = 4400
	mm.instance_count = count
	
	var rng := RandomNumberGenerator.new()
	rng.seed = 4210 + map_id * 173
	
	for i: int in range(count):
		var gx: float = 0.0
		var gz: float = 0.0
		for _attempt: int in range(25):
			var angle: float = rng.randf_range(0.0, TAU)
			var radius: float = rng.randf_range(5.2, 76.0)
			gx = cos(angle) * radius
			gz = sin(angle) * radius
			if not _is_in_cleared_work_zone(gx, gz):
				break
		if _is_in_cleared_work_zone(gx, gz):
			gx = -32.0 if map_id == 2 else 35.0
			gz = -35.0
		var gy: float = _get_terrain_height(gx, gz)
		
		var blade_basis := Basis.from_euler(Vector3(
			rng.randf_range(-0.08, 0.08),
			rng.randf_range(0.0, TAU),
			rng.randf_range(-0.08, 0.08)
		))
		var sc: float = rng.randf_range(0.80, 1.48)
		blade_basis = blade_basis.scaled(Vector3(sc, sc, sc))
		var xform := Transform3D(blade_basis, Vector3(gx, gy - 0.02, gz))
		mm.set_instance_transform(i, xform)
		
		var green_shift: float = rng.randf_range(-0.07, 0.09)
		mm.set_instance_color(i, Color(
			clampf(0.24 + green_shift, 0.14, 0.45),
			clampf(0.76 + green_shift * 1.2, 0.60, 0.94),
			clampf(0.14 + green_shift * 0.5, 0.08, 0.28)
		))
	
	grass_multimesh.multimesh = mm
	_setup_alpine_wildflowers(rng)

func _setup_alpine_wildflowers(rng: RandomNumberGenerator) -> void:
	var old_fl: Node = get_node_or_null("AlpineWildflowers")
	if old_fl != null:
		old_fl.queue_free()
	var fl_mmi := MultiMeshInstance3D.new()
	fl_mmi.name = "AlpineWildflowers"
	add_child(fl_mmi)
	
	var fl_mat := StandardMaterial3D.new()
	fl_mat.vertex_color_use_as_albedo = true
	fl_mat.roughness = 0.55
	fl_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(fl_mat)
	# Crossed blossom petals at top of stem
	for p_i: int in range(5):
		var a0: float = float(p_i) * TAU / 5.0
		var a1: float = a0 + 0.72
		var p_center := Vector3(0.0, 0.34, 0.0)
		var p1 := Vector3(cos(a0) * 0.09, 0.36, sin(a0) * 0.09)
		var p2 := Vector3(cos(a1) * 0.09, 0.36, sin(a1) * 0.09)
		st.set_normal(Vector3.UP)
		st.add_vertex(p_center); st.add_vertex(p1); st.add_vertex(p2)
	
	var fl_mm := MultiMesh.new()
	fl_mm.transform_format = MultiMesh.TRANSFORM_3D
	fl_mm.use_colors = true
	fl_mm.mesh = st.commit()
	var fl_count: int = 950
	fl_mm.instance_count = fl_count
	
	var palette: Array[Color] = [
		Color(0.96, 0.16, 0.14), # Red mountain poppy (Кызгалдак)
		Color(0.98, 0.84, 0.12), # Golden alpine buttercup
		Color(0.68, 0.36, 0.96), # Mountain crocus violet
		Color(0.98, 0.98, 0.96), # White chamomile daisy
	]
	for i: int in range(fl_count):
		var fx: float = 0.0
		var fz: float = 0.0
		for _attempt: int in range(20):
			var ang: float = rng.randf_range(0.0, TAU)
			var rad: float = rng.randf_range(5.6, 72.0)
			fx = cos(ang) * rad
			fz = sin(ang) * rad
			if not _is_in_cleared_work_zone(fx, fz):
				break
		if _is_in_cleared_work_zone(fx, fz):
			fx = -35.0
			fz = -35.0
		var fy: float = _get_terrain_height(fx, fz)
		var f_sc: float = rng.randf_range(0.85, 1.45)
		var f_basis := Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3.ONE * f_sc)
		fl_mm.set_instance_transform(i, Transform3D(f_basis, Vector3(fx, fy, fz)))
		fl_mm.set_instance_color(i, palette[i % palette.size()])
	fl_mmi.multimesh = fl_mm

func _spawn_meadow_trees() -> void:
	for i: int in range(_trees.size() - 1, -1, -1):
		var td: Dictionary = _trees[i]
		var tn: Node3D = td.get("node") as Node3D
		if tn != null and is_instance_valid(tn):
			if tn.name.begins_with("Editor"):
				continue
			_remove_circle_obstacle(Vector2(tn.global_position.x, tn.global_position.z))
			tn.queue_free()
		_trees.remove_at(i)
	for ch: Node in trees_container.get_children():
		if ch.name.begins_with("Editor") or ch.name.begins_with("InitialGroundBranch") or ch.name.begins_with("Dropped"):
			continue
		var ch3d: Node3D = ch as Node3D
		if ch3d != null:
			_remove_circle_obstacle(Vector2(ch3d.global_position.x, ch3d.global_position.z))
		ch.queue_free()
	
	var rng := RandomNumberGenerator.new()
	rng.seed = 1007 + map_id * 211
	
	var ed_names: Array[String] = ["EditorOakLeft", "EditorPineRight", "EditorBirchLeft", "EditorOakRight", "EditorBush1", "EditorBush2"]
	var ed_orig_pos: Dictionary = {
		"EditorOakLeft": Vector3(-11.0, 0.0, -14.0),
		"EditorPineRight": Vector3(12.0, 0.0, -15.0),
		"EditorBirchLeft": Vector3(-6.5, 0.0, -19.0),
		"EditorOakRight": Vector3(7.5, 0.0, -21.0),
		"EditorBush1": Vector3(-9.0, -0.12, -12.0),
		"EditorBush2": Vector3(9.5, -0.12, -13.0),
	}
	var ed_radii: Dictionary = {
		"EditorOakLeft": 0.42 * 1.2,
		"EditorPineRight": 0.42 * 1.3,
		"EditorBirchLeft": 0.42 * 1.1,
		"EditorOakRight": 0.42 * 1.25,
		"EditorBush1": 0.72 * 1.0,
		"EditorBush2": 0.72 * 1.1,
	}
	for en: String in ed_names:
		var en_node: Node3D = trees_container.get_node_or_null(en) as Node3D
		if en_node != null:
			var orig_p: Vector3 = ed_orig_pos[en]
			var cur_2d := Vector2(en_node.global_position.x, en_node.global_position.z)
			_remove_circle_obstacle(cur_2d)
			_remove_circle_obstacle(Vector2(orig_p.x, orig_p.z))
			if map_id == 1:
				en_node.visible = false
				en_node.position = Vector3(orig_p.x, -50.0, orig_p.z)
			else:
				var target_p: Vector3 = Vector3(11.0, 0.0, -20.5) if (map_id == 2 and en == "EditorPineRight") else orig_p
				en_node.visible = true
				en_node.position = target_p
				_circle_obstacles.append({
					"pos": Vector2(target_p.x, target_p.z),
					"radius": float(ed_radii.get(en, 0.5))
				})
	# Curated hero trees framing the sunny bright clearing
	var hero_placements: Array[Dictionary] = [
		{"type": 0, "pos": Vector3(-13.5, 0.0, -16.0), "scale": 1.25},
		{"type": 2, "pos": Vector3(-8.5, 0.0, -21.0), "scale": 1.15},
		{"type": 1, "pos": Vector3(-18.0, 0.0, -22.0), "scale": 1.35},
		{"type": 0, "pos": Vector3(12.0 if map_id == 2 else 14.0, 0.0, -17.5), "scale": 1.30},
		{"type": 1, "pos": Vector3(8.5 if map_id == 2 else 19.5, 0.0, -14.0), "scale": 1.20},
		{"type": 2, "pos": Vector3(10.5, 0.0, -24.0), "scale": 1.10},
		{"type": 0, "pos": Vector3(-2.0, 0.0, -29.0), "scale": 1.40},
		{"type": 1, "pos": Vector3(4.5, 0.0, -31.0), "scale": 1.35},
		{"type": 2, "pos": Vector3(-16.0, 0.0, -9.5), "scale": 1.05},
		{"type": 0, "pos": Vector3(11.5 if map_id == 2 else 16.5, 0.0, -13.5 if map_id == 2 else -8.5), "scale": 1.18},
	]
	if map_id == 1:
		# Map 1 (Son-Kul): wide-open alpine jailoo pasture without dense trees in the center
		hero_placements = [
			{"type": 1, "pos": Vector3(-26.0, 0.0, -28.0), "scale": 1.15},
			{"type": 2, "pos": Vector3(16.0, 0.0, -32.0), "scale": 1.10},
		]
	elif map_id == 3:
		# Map 3 (Jeti-Oguz): tall Tien-Shan spruces (PINE_SCENE) framing the red cliffs
		for hp_d: Dictionary in hero_placements:
			hp_d["type"] = 1
			hp_d["scale"] = float(hp_d["scale"]) * 1.18
	elif map_id == 4:
		# Map 4 (Arslanbob): ancient sprawling walnut/oak trees (OAK_SCENE) with lush wide canopies
		for hp_d2: Dictionary in hero_placements:
			hp_d2["type"] = 0
			hp_d2["scale"] = float(hp_d2["scale"]) * 1.48
	
	for info: Dictionary in hero_placements:
		var p: Vector3 = info["pos"]
		var sc: float = info["scale"]
		var tree_type: int = info["type"]
		_instantiate_tree(tree_type, p.x, p.z, sc, rng.randf_range(0.0, TAU), rng)
	
	# Spawn the special Giant Tall Tree on the map (falls in ONE whole piece without splitting!)
	_ensure_tree_templates_loaded()
	var giant_inst: Node3D = (_oak_template.duplicate() as Node3D) if _oak_template != null else (OAK_SCENE.instantiate() as Node3D)
	giant_inst.name = "GiantTallTree"
	giant_inst.position = Vector3(11.0 if map_id == 2 else 13.5, -0.14, -9.5)
	giant_inst.scale = Vector3(1.75, 2.65, 1.75)
	trees_container.add_child(giant_inst)
	var giant_col: StaticBody3D = _add_cylinder_collider(giant_inst, Vector3.ZERO, 0.42 * 1.75, 4.5, true)
	_register_tree(giant_inst, giant_col)
	_trees[_trees.size() - 1]["is_giant_tree"] = true
	_giant_tree_node = giant_inst
	
	# Ring of surrounding forest trees across the expanded meadow (avoiding the river!)
	var ring_tree_count: int = 22 if map_id == 1 else (135 if map_id == 3 else (148 if map_id == 4 else 96))
	for i: int in range(ring_tree_count):
		var angle: float = rng.randf_range(0.0, TAU)
		# Keep an open sunny vista in the center foreground
		var min_r: float = 44.0 if map_id == 1 else (13.0 if map_id == 4 else 16.0)
		if map_id != 1 and abs(wrapf(angle + PI * 0.5, -PI, PI)) < 0.45:
			min_r = 18.5 if map_id == 4 else 22.0
		var radius: float = rng.randf_range(min_r, 75.0)
		var tx: float = cos(angle) * radius
		var tz: float = sin(angle) * radius
		if absf(tx - _river_center_x(tz)) < 5.6 or _is_in_cleared_work_zone(tx, tz):
			continue
		var tree_type: int = rng.randi_range(0, 2)
		if map_id == 3:
			tree_type = 1 if rng.randf() < 0.85 else 2
		elif map_id == 4:
			tree_type = 0 if rng.randf() < 0.86 else 2
		var sc: float = rng.randf_range(1.30, 2.15) if map_id == 4 else (rng.randf_range(1.05, 1.75) if map_id == 3 else rng.randf_range(0.85, 1.55))
		_instantiate_tree(tree_type, tx, tz, sc, rng.randf_range(0.0, TAU), rng)
		if map_id == 4 and tree_type == 0 and _trees.size() > 0:
			var last_t: Node3D = _trees[_trees.size() - 1]["node"] as Node3D
			if last_t != null:
				last_t.scale = Vector3(sc * 1.24, sc * 1.08, sc * 1.24)
				_trees[_trees.size() - 1]["base_basis"] = last_t.transform.basis
	
	# Lush bushes around tree bases and meadow border (avoiding the river & work zones!)
	var bush_count: int = 16 if map_id == 1 else (82 if map_id == 4 else 58)
	for i: int in range(bush_count):
		var angle: float = rng.randf_range(0.0, TAU)
		var min_br: float = 38.0 if map_id == 1 else 12.5
		var radius: float = rng.randf_range(min_br, 73.0)
		var bx: float = cos(angle) * radius
		var bz: float = sin(angle) * radius
		if absf(bx - _river_center_x(bz)) < 5.2 or _is_in_cleared_work_zone(bx, bz):
			continue
		var bush: Node3D = BUSH_SCENE.instantiate() as Node3D
		bush.name = "Bush_" + str(i)
		var by: float = _get_terrain_height(bx, bz)
		var b_scale: float = rng.randf_range(0.7, 1.4)
		bush.position = Vector3(bx, by - 0.12 * b_scale, bz)
		bush.scale = Vector3.ONE * b_scale
		bush.rotation.y = rng.randf_range(0.0, TAU)
		trees_container.add_child(bush)
		_add_cylinder_collider(bush, Vector3.ZERO, 0.72 * b_scale, 1.2, true)

func _instantiate_tree(tree_type: int, tx: float, tz: float, sc: float, rot_y: float, _rng: RandomNumberGenerator) -> void:
	_ensure_tree_templates_loaded()
	var tmpl: Node3D = _oak_template
	if tree_type == 1:
		tmpl = _pine_template
	elif tree_type == 2:
		tmpl = _birch_template
	
	var inst: Node3D = (tmpl.duplicate() as Node3D) if tmpl != null else (OAK_SCENE.instantiate() as Node3D)
	var ty: float = _get_terrain_height(tx, tz)
	inst.position = Vector3(tx, ty - 0.08 * sc, tz)
	inst.scale = Vector3.ONE * sc
	inst.rotation.y = rot_y
	trees_container.add_child(inst)
	var trunk_r: float = 0.42 if tree_type == 0 else (0.34 if tree_type == 1 else 0.28)
	var col: StaticBody3D = _add_cylinder_collider(inst, Vector3.ZERO, trunk_r * sc, 3.0, true)
	_register_tree(inst, col)

func _spawn_clouds() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	
	var cloud_mat := StandardMaterial3D.new()
	cloud_mat.albedo_color = Color(0.98, 0.99, 1.0)
	cloud_mat.roughness = 0.95
	cloud_mat.emission_enabled = true
	cloud_mat.emission = Color(0.92, 0.96, 1.0)
	cloud_mat.emission_energy_multiplier = 0.22
	
	for i: int in range(14):
		var cloud := Node3D.new()
		cloud.position = Vector3(
			rng.randf_range(-110.0, 110.0),
			rng.randf_range(34.0, 56.0),
			rng.randf_range(-110.0, -25.0)
		)
		var puff_count: int = rng.randi_range(3, 5)
		for p: int in range(puff_count):
			var puff := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = rng.randf_range(3.5, 6.2)
			sm.height = sm.radius * 1.15
			sm.radial_segments = 12
			sm.rings = 8
			sm.material = cloud_mat
			puff.mesh = sm
			puff.position = Vector3(
				(p - puff_count * 0.5) * 4.2,
				rng.randf_range(-0.6, 0.8),
				rng.randf_range(-1.8, 1.8)
			)
			cloud.add_child(puff)
		clouds_container.add_child(cloud)
		_cloud_nodes.append(cloud)

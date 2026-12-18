class_name MainMenuUI
extends Control

signal start_game_requested(difficulty: String)
signal resume_game_requested()
signal map_selected(map_index: int)
signal inspect_yurt_outside_requested()
signal inspect_yurt_inside_requested()
signal take_photo_requested()

const MENU_BG_TEX: Texture2D = preload("res://assets/generated/ak_orgo_main_menu_bg.png")
const LOADING_BG_TEX: Texture2D = preload("res://assets/generated/ak_orgo_loading_bg.png")

var is_pause_menu: bool = false
var active_modal: String = "" # "", "maps", "modes", "my_yurts", "settings", "achievements", "encyclopedia"
var selected_difficulty: String = "normal" # "easy", "normal", "hard"
var selected_map_index: int = 1
var maps_data: Array[Dictionary] = [
	{"id": 1, "title": "1. Озеро Сон-Куль", "sub": "Высокогорное джайлоо", "col": Color(0.22, 0.68, 0.56)},
	{"id": 2, "title": "2. Берег Иссык-Куля", "sub": "Золотой закат у озера", "col": Color(0.88, 0.58, 0.24)},
	{"id": 3, "title": "3. Ущелье Джети-Огуз", "sub": "Красные скалы и ели", "col": Color(0.78, 0.28, 0.18)},
	{"id": 4, "title": "4. Лес Арсланбоб", "sub": "Реликтовый ореховый лес", "col": Color(0.24, 0.62, 0.28)},
	{"id": 5, "title": "5. Сары-Челек", "sub": "Золотая осень в горах", "col": Color(0.84, 0.66, 0.18)},
	{"id": 6, "title": "6. Долина Суусамыр", "sub": "Изумрудный простор", "col": Color(0.36, 0.78, 0.28)},
	{"id": 7, "title": "7. Алтын-Арашан", "sub": "Горные источники и ледники", "col": Color(0.28, 0.58, 0.76)},
	{"id": 8, "title": "8. Джайлоо Каркара", "sub": "Солнечная ханская долина", "col": Color(0.68, 0.76, 0.28)},
	{"id": 9, "title": "9. Ущелье Чычкан", "sub": "Скалистый каньон и пороги", "col": Color(0.36, 0.42, 0.54)},
	{"id": 10, "title": "10. Алайская долина", "sub": "Снежные пики Памир-Алая", "col": Color(0.52, 0.68, 0.88)},
]
var loading_active: bool = false
var loading_progress: float = 0.0
var hovered_btn: String = ""
var photo_flash_alpha: float = 0.0
var photo_saved_notice_timer: float = 0.0
var built_yurts_list: Array[Dictionary] = [
	{"title": "Ханская Ак Өргө (Эталон)", "difficulty": "Сложный", "date": "Джайлоо Ала-Тоо", "completed": true}
]

# Settings state
var vol_komuz: int = 85
var vol_nature: int = 90
var graphics_preset: int = 2 # 0=Среднее, 1=Высокое, 2=Ультра (8K RT)
var lang_index: int = 1 # 0=Кыргызча, 1=Русский, 2=English
var encyclopedia_tab: int = 0

# Unlockable achievements state
var achievements_data: Array[Dictionary] = [
	{"id": "first_tree", "title": "Лесоруб Ала-Тоо", "desc": "Срубить первое дерево и заготовить брёвна", "unlocked": false},
	{"id": "master_tunduk", "title": "Хранитель очага (Түндүк)", "desc": "Согнуть и установить венец юрты — Түндүк", "unlocked": false},
	{"id": "felt_weaver", "title": "Мастер войлока и чия", "desc": "Сплести камышовую стену (8/8) и выбить войлок", "unlocked": false},
	{"id": "boz_ui_builder", "title": "Уста: Построй юрту с нуля", "desc": "Полностью завершить строительство и убранство Боз үй", "unlocked": false},
	{"id": "hard_mode_hero", "title": "Легенда кочевников (Сложный)", "desc": "Построить юрту в режиме реалистичного выживания «Сложный»", "unlocked": false},
]

var _main_btn_rects: Dictionary = {}
var _top_icon_rects: Dictionary = {}
var _modal_btn_rects: Dictionary = {}
var _real_buttons: Dictionary = {}
var _empty_stylebox: StyleBoxEmpty
var _anim_time: float = 0.0
var _last_click_frame: int = -1

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_empty_stylebox = StyleBoxEmpty.new()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_recalculate_button_rects()
	_sync_real_button_nodes()
	call_deferred("_Force_unlock_mouse")
	queue_redraw()

func _Force_unlock_mouse() -> void:
	if visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_recalculate_button_rects()
		_sync_real_button_nodes()

func _recalculate_button_rects() -> void:
	var vp: Vector2 = get_viewport_rect().size
	if vp.x < 100.0 or vp.y < 100.0:
		vp = Vector2(1152.0, 648.0)
	var panel_rect := Rect2(44.0, 32.0, 396.0, vp.y - 64.0)
	var div_y: float = panel_rect.position.y + 72.0 + 54.0
	var btn_start_y: float = div_y + 42.0
	var btn_h: float = 54.0
	var btn_gap: float = 12.0
	var main_ids: Array[String] = ["start", "maps", "modes", "my_yurts", "settings"]
	_main_btn_rects.clear()
	for i: int in range(main_ids.size()):
		var by: float = btn_start_y + float(i) * (btn_h + btn_gap)
		_main_btn_rects[main_ids[i]] = Rect2(panel_rect.position.x + 30.0, by, panel_rect.size.x - 60.0, btn_h)
	
	_top_icon_rects.clear()
	var top_ids: Array[String] = ["icon_settings", "icon_achievements", "icon_encyclopedia"]
	var icon_rad: float = 28.0
	for idx: int in range(top_ids.size()):
		var center := Vector2(vp.x - 210.0 + float(idx) * 76.0, 56.0)
		_top_icon_rects[top_ids[idx]] = Rect2(center - Vector2(icon_rad, icon_rad), Vector2(icon_rad * 2.0, icon_rad * 2.0))
	
	_modal_btn_rects.clear()
	if active_modal != "":
		var m_rect := Rect2(vp.x * 0.5 - 380.0, vp.y * 0.5 - 250.0, 760.0, 500.0)
		_modal_btn_rects["close_modal"] = Rect2(m_rect.end.x - 52.0, m_rect.position.y + 14.0, 38.0, 38.0)
		if active_modal == "maps":
			for m_i: int in range(10):
				var col_i: int = m_i % 2
				var row_i: int = int(floor(float(m_i) / 2.0))
				var cx: float = m_rect.position.x + 26.0 + float(col_i) * 358.0
				var cy: float = m_rect.position.y + 66.0 + float(row_i) * 68.0
				_modal_btn_rects["map_" + str(m_i + 1)] = Rect2(cx, cy, 346.0, 60.0)
			_modal_btn_rects["play_selected_map"] = Rect2(m_rect.position.x + 220.0, m_rect.end.y - 64.0, 320.0, 48.0)
		elif active_modal == "modes":
			var m_ids: Array[String] = ["mode_easy", "mode_normal", "mode_hard"]
			for i: int in range(3):
				_modal_btn_rects[m_ids[i]] = Rect2(m_rect.position.x + 28.0, m_rect.position.y + 72.0 + float(i) * 112.0, m_rect.size.x - 56.0, 98.0)
			_modal_btn_rects["play_selected_mode"] = Rect2(m_rect.position.x + 220.0, m_rect.end.y - 68.0, 320.0, 50.0)
		elif active_modal == "my_yurts":
			_modal_btn_rects["yurt_outside"] = Rect2(m_rect.position.x + 28.0, m_rect.end.y - 72.0, 220.0, 50.0)
			_modal_btn_rects["yurt_inside"] = Rect2(m_rect.position.x + 268.0, m_rect.end.y - 72.0, 220.0, 50.0)
			_modal_btn_rects["yurt_photo"] = Rect2(m_rect.position.x + 508.0, m_rect.end.y - 72.0, 220.0, 50.0)
		elif active_modal == "settings":
			var y1: float = m_rect.position.y + 92.0
			var y2: float = m_rect.position.y + 154.0
			var y3: float = m_rect.position.y + 220.0
			var y4: float = m_rect.position.y + 282.0
			_modal_btn_rects["vol_komuz_down"] = Rect2(m_rect.position.x + 360.0, y1 - 24.0, 48.0, 36.0)
			_modal_btn_rects["vol_komuz_up"] = Rect2(m_rect.position.x + 420.0, y1 - 24.0, 48.0, 36.0)
			_modal_btn_rects["vol_nature_down"] = Rect2(m_rect.position.x + 360.0, y2 - 24.0, 48.0, 36.0)
			_modal_btn_rects["vol_nature_up"] = Rect2(m_rect.position.x + 420.0, y2 - 24.0, 48.0, 36.0)
			_modal_btn_rects["gfx_cycle"] = Rect2(m_rect.position.x + 34.0, y3 - 26.0, 440.0, 42.0)
			_modal_btn_rects["lang_cycle"] = Rect2(m_rect.position.x + 34.0, y4 - 26.0, 440.0, 42.0)
		elif active_modal == "encyclopedia":
			for t_i: int in range(5):
				_modal_btn_rects["enc_tab_" + str(t_i)] = Rect2(m_rect.position.x + 28.0 + float(t_i) * 140.0, m_rect.position.y + 66.0, 132.0, 38.0)

func _process(delta: float) -> void:
	if not visible:
		return
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_anim_time += delta
	if photo_flash_alpha > 0.0:
		photo_flash_alpha = maxf(0.0, photo_flash_alpha - delta * 2.2)
	if photo_saved_notice_timer > 0.0:
		photo_saved_notice_timer = maxf(0.0, photo_saved_notice_timer - delta)
	if loading_active:
		_hide_all_real_buttons()
		loading_progress = minf(1.0, loading_progress + delta * 0.48)
		queue_redraw()
		if loading_progress >= 1.0:
			loading_active = false
			visible = false
			start_game_requested.emit(selected_difficulty)
			return
	_sync_real_button_nodes()
	queue_redraw()

func _hide_all_real_buttons() -> void:
	for b_node: Button in _real_buttons.values():
		if is_instance_valid(b_node):
			b_node.visible = false

func _sync_real_button_nodes() -> void:
	_recalculate_button_rects()
	if not visible or loading_active:
		_hide_all_real_buttons()
		return
	var active_map: Dictionary = {}
	if active_modal == "":
		for k: String in _main_btn_rects.keys():
			active_map[k] = _main_btn_rects[k]
		for k2: String in _top_icon_rects.keys():
			active_map[k2] = _top_icon_rects[k2]
	else:
		for k3: String in _modal_btn_rects.keys():
			active_map[k3] = _modal_btn_rects[k3]
	
	for existing_key: String in _real_buttons.keys():
		if not active_map.has(existing_key):
			var old_b: Button = _real_buttons[existing_key] as Button
			if is_instance_valid(old_b) and old_b.visible:
				old_b.visible = false
	
	for btn_key: String in active_map.keys():
		var rect_val: Rect2 = active_map[btn_key]
		var btn: Button = _real_buttons.get(btn_key) as Button
		if btn == null or not is_instance_valid(btn):
			btn = Button.new()
			btn.name = "MenuBtn_" + btn_key
			btn.flat = true
			btn.focus_mode = Control.FOCUS_NONE
			btn.mouse_filter = Control.MOUSE_FILTER_STOP
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			for st_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
				btn.add_theme_stylebox_override(st_name, _empty_stylebox)
			var captured_key: String = btn_key
			btn.pressed.connect(func() -> void: _on_any_ui_id_clicked(captured_key))
			btn.mouse_entered.connect(func() -> void:
				hovered_btn = captured_key
				queue_redraw()
			)
			btn.mouse_exited.connect(func() -> void:
				if hovered_btn == captured_key:
					hovered_btn = ""
					queue_redraw()
			)
			add_child(btn)
			_real_buttons[btn_key] = btn
		if btn.position != rect_val.position:
			btn.position = rect_val.position
		if btn.size != rect_val.size:
			btn.size = rect_val.size
		if not btn.visible:
			btn.visible = true

func _on_any_ui_id_clicked(btn_key: String) -> void:
	if not visible or loading_active:
		return
	var cur_f: int = Engine.get_process_frames()
	if cur_f == _last_click_frame:
		return
	_last_click_frame = cur_f
	if active_modal == "":
		_on_main_button_pressed(btn_key)
	else:
		_execute_modal_action(btn_key)

func unlock_achievement(ach_id: String) -> void:
	for a: Dictionary in achievements_data:
		if str(a.get("id", "")) == ach_id:
			a["unlocked"] = true

func register_completed_yurt(diff_code: String) -> void:
	var d_name: String = "Лёгкий" if diff_code == "easy" else ("Сложный" if diff_code == "hard" else "Средний")
	built_yurts_list.append({
		"title": "Построенная Боз Үй #%d" % built_yurts_list.size(),
		"difficulty": d_name,
		"date": "Построена игроком с нуля",
		"completed": true,
	})
	unlock_achievement("boz_ui_builder")
	if diff_code == "hard":
		unlock_achievement("hard_mode_hero")

func _input(event: InputEvent) -> void:
	if not visible or loading_active:
		return
	_recalculate_button_rects()
	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var mp: Vector2 = mm.position if mm.position != Vector2.ZERO else get_local_mouse_position()
		var prev_h: String = hovered_btn
		hovered_btn = ""
		if active_modal == "":
			for k: String in _main_btn_rects.keys():
				if (_main_btn_rects[k] as Rect2).has_point(mp):
					hovered_btn = k
			for k2: String in _top_icon_rects.keys():
				if (_top_icon_rects[k2] as Rect2).has_point(mp):
					hovered_btn = k2
		else:
			for k3: String in _modal_btn_rects.keys():
				if (_modal_btn_rects[k3] as Rect2).has_point(mp):
					hovered_btn = k3
		if hovered_btn != prev_h:
			queue_redraw()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var mp: Vector2 = mb.position if mb.position != Vector2.ZERO else get_local_mouse_position()
			var cur_f: int = Engine.get_process_frames()
			if cur_f == _last_click_frame:
				return
			if active_modal != "":
				for k3: String in _modal_btn_rects.keys():
					if (_modal_btn_rects[k3] as Rect2).has_point(mp):
						_last_click_frame = cur_f
						get_viewport().set_input_as_handled()
						_execute_modal_action(k3)
						return
				return
			for k: String in _main_btn_rects.keys():
				if (_main_btn_rects[k] as Rect2).has_point(mp):
					_last_click_frame = cur_f
					get_viewport().set_input_as_handled()
					_on_main_button_pressed(k)
					return
			for k2: String in _top_icon_rects.keys():
				if (_top_icon_rects[k2] as Rect2).has_point(mp):
					_last_click_frame = cur_f
					get_viewport().set_input_as_handled()
					_on_main_button_pressed(k2)
					return

func _on_main_button_pressed(btn_id: String) -> void:
	if btn_id == "start":
		active_modal = ""
		if is_pause_menu:
			visible = false
			_hide_all_real_buttons()
			resume_game_requested.emit()
			return
		loading_active = true
		loading_progress = 0.0
		queue_redraw()
	elif btn_id == "maps":
		active_modal = "maps"
		queue_redraw()
	elif btn_id == "modes":
		active_modal = "modes"
		queue_redraw()
	elif btn_id == "my_yurts":
		active_modal = "my_yurts"
		queue_redraw()
	elif btn_id == "settings" or btn_id == "icon_settings":
		active_modal = "settings"
		queue_redraw()
	elif btn_id == "icon_achievements":
		active_modal = "achievements"
		queue_redraw()
	elif btn_id == "icon_encyclopedia":
		active_modal = "encyclopedia"
		queue_redraw()

func _handle_modal_click(mp: Vector2) -> void:
	for k: String in _modal_btn_rects.keys():
		var r: Rect2 = _modal_btn_rects[k]
		if not r.has_point(mp):
			continue
		_execute_modal_action(k)
		return

func _execute_modal_action(k: String) -> void:
	if k == "close_modal":
		active_modal = ""
		queue_redraw()
		return
	elif k.begins_with("map_"):
		selected_map_index = clampi(int(k.trim_prefix("map_")), 1, 10)
		map_selected.emit(selected_map_index)
	elif k == "play_selected_map":
		active_modal = ""
		map_selected.emit(selected_map_index)
		if is_pause_menu:
			visible = false
			_hide_all_real_buttons()
			resume_game_requested.emit()
			return
		loading_active = true
		loading_progress = 0.0
	elif k == "mode_easy":
		selected_difficulty = "easy"
	elif k == "mode_normal":
		selected_difficulty = "normal"
	elif k == "mode_hard":
		selected_difficulty = "hard"
	elif k == "play_selected_mode":
		active_modal = ""
		if is_pause_menu:
			visible = false
			_hide_all_real_buttons()
			start_game_requested.emit(selected_difficulty)
			return
		loading_active = true
		loading_progress = 0.0
	elif k == "yurt_outside":
		active_modal = ""
		visible = false
		_hide_all_real_buttons()
		inspect_yurt_outside_requested.emit()
	elif k == "yurt_inside":
		active_modal = ""
		visible = false
		_hide_all_real_buttons()
		inspect_yurt_inside_requested.emit()
	elif k == "yurt_photo":
		photo_flash_alpha = 0.95
		photo_saved_notice_timer = 3.0
		take_photo_requested.emit()
	elif k == "vol_komuz_down":
		vol_komuz = maxi(0, vol_komuz - 15)
	elif k == "vol_komuz_up":
		vol_komuz = mini(100, vol_komuz + 15)
	elif k == "vol_nature_down":
		vol_nature = maxi(0, vol_nature - 15)
	elif k == "vol_nature_up":
		vol_nature = mini(100, vol_nature + 15)
	elif k == "gfx_cycle":
		graphics_preset = (graphics_preset + 1) % 3
	elif k == "lang_cycle":
		lang_index = (lang_index + 1) % 3
	elif k.begins_with("enc_tab_"):
		encyclopedia_tab = int(k.trim_prefix("enc_tab_"))
	queue_redraw()

func _draw_rounded_panel(rect: Rect2, bg: Color, rad: float, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(int(rad))
	if border_w > 0:
		sb.border_color = border_col
		sb.set_border_width_all(border_w)
	draw_style_box(sb, rect)

func _draw() -> void:
	var vp: Vector2 = get_viewport_rect().size
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	
	# =========================================================================
	# 1. LOADING SCREEN (Photorealistic disassembled yurt parts + progress bar)
	# =========================================================================
	if loading_active:
		if LOADING_BG_TEX != null:
			draw_texture_rect(LOADING_BG_TEX, Rect2(Vector2.ZERO, vp), false)
		else:
			draw_rect(Rect2(Vector2.ZERO, vp), Color(0.08, 0.09, 0.10, 1.0), true)
		
		# Bottom dark gradient vignette for the progress bar
		var bar_panel := Rect2(vp.x * 0.10, vp.y - 138.0, vp.x * 0.80, 98.0)
		_draw_rounded_panel(bar_panel, Color(0.11, 0.08, 0.05, 0.90), 14.0, Color(0.86, 0.68, 0.28, 0.92), 2)
		
		var diff_lbl: String = "Лёгкий" if selected_difficulty == "easy" else ("Сложный" if selected_difficulty == "hard" else "Средний")
		var stage_txt: String = "Подготовка деталей юрты: связки кереге, жерди уук, түндүк и рулоны войлока..."
		if loading_progress > 0.65:
			stage_txt = "Переход на горное джайлоо Ала-Тоо (Режим: %s)..." % diff_lbl
		elif loading_progress > 0.32:
			stage_txt = "Заготовка древесины, камыша (чий) и овечьей шерсти..."
		
		draw_string_outline(font, bar_panel.position + Vector2(28.0, 34.0), stage_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color(0, 0, 0, 0.92))
		draw_string(font, bar_panel.position + Vector2(28.0, 34.0), stage_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.94, 0.76, 1.0))
		
		var prog_bg := Rect2(bar_panel.position.x + 26.0, bar_panel.position.y + 52.0, bar_panel.size.x - 52.0, 26.0)
		_draw_rounded_panel(prog_bg, Color(0.06, 0.04, 0.03, 0.96), 8.0, Color(0.48, 0.36, 0.18, 0.85), 1)
		var fill_w: float = maxf(12.0, prog_bg.size.x * clampf(loading_progress, 0.0, 1.0))
		_draw_rounded_panel(Rect2(prog_bg.position, Vector2(fill_w, prog_bg.size.y)), Color(0.95, 0.74, 0.18, 1.0), 8.0)
		var pct_str: String = "%d%%" % int(round(loading_progress * 100.0))
		draw_string_outline(font, prog_bg.position + Vector2(prog_bg.size.x * 0.5 - 20.0, 19.0), pct_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color(0, 0, 0, 0.95))
		draw_string(font, prog_bg.position + Vector2(prog_bg.size.x * 0.5 - 20.0, 19.0), pct_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 1))
		return
	
	# =========================================================================
	# 2. MAIN MENU BACKGROUND (16:9 Golden Hour Jailoo, Ala-Too, Issyk-Kul, Yurt Frame & Campfire)
	# =========================================================================
	#if MENU_BG_TEX != null:
	#	draw_texture_rect(MENU_BG_TEX, Rect2(Vector2.ZERO, vp), false)
	#else:
	#	draw_rect(Rect2(Vector2.ZERO, vp), Color(0.14, 0.12, 0.10, 1.0), true)
	
	# Subtle animated golden firelight & sunset glow particles over the campfire on the right
	#var fire_glow_alpha: float = 0.10 + sin(_anim_time * 5.2) * 0.04
	#draw_circle(Vector2(vp.x * 0.68, vp.y * 0.78), 140.0, Color(1.0, 0.55, 0.12, fire_glow_alpha))
	
	# =========================================================================
	# 3. LEFT VERTICAL PANEL (Aged Dark Walnut & Natural Felt + Carved Kyrgyz Ornamental Frame)
	# =========================================================================
	var panel_rect := Rect2(44.0, 32.0, 396.0, vp.y - 64.0)
	# Outer aged dark walnut frame
	_draw_rounded_panel(panel_rect, Color(0.13, 0.08, 0.05, 0.88), 16.0, Color(0.76, 0.58, 0.24, 0.92), 3)
	# Inner natural felt & carved wood inset border
	var inner_panel := Rect2(panel_rect.position + Vector2(10.0, 10.0), panel_rect.size - Vector2(20.0, 20.0))
	_draw_rounded_panel(inner_panel, Color(0.18, 0.12, 0.07, 0.78), 12.0, Color(0.52, 0.36, 0.16, 0.85), 2)
	
	# Traditional Kyrgyz ornamental corner scrolls (кочкор мүйүз) on the panel frame
	for cx_off: float in [24.0, panel_rect.size.x - 24.0]:
		for cy_off: float in [24.0, panel_rect.size.y - 24.0]:
			var cpt := panel_rect.position + Vector2(cx_off, cy_off)
			draw_arc(cpt, 9.0, 0.0, TAU, 16, Color(0.92, 0.74, 0.28, 0.90), 2.0)
			draw_circle(cpt, 3.5, Color(0.96, 0.82, 0.36, 0.95))
	
	# 3D-Embossed Golden Logo «АК ӨРГӨ» and Subtitle «Построй юрту с нуля»
	var logo_y: float = panel_rect.position.y + 72.0
	draw_string_outline(font, Vector2(panel_rect.position.x + 68.0, logo_y + 3.0), "АК ӨРГӨ", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, 8, Color(0.08, 0.04, 0.01, 0.96))
	draw_string(font, Vector2(panel_rect.position.x + 68.0, logo_y), "АК ӨРГӨ", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(1.0, 0.86, 0.32, 1.0))
	
	var sub_txt: String = "Построй юрту с нуля" if lang_index == 1 else ("Боз үйдү нөлдөн кур" if lang_index == 0 else "Build a Yurt from Scratch")
	draw_string_outline(font, Vector2(panel_rect.position.x + 76.0, logo_y + 36.0), sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 4, Color(0, 0, 0, 0.92))
	draw_string(font, Vector2(panel_rect.position.x + 76.0, logo_y + 36.0), sub_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.96, 0.90, 0.76, 1.0))
	
	# Ornamental divider line under subtitle
	var div_y: float = logo_y + 54.0
	draw_line(Vector2(panel_rect.position.x + 36.0, div_y), Vector2(panel_rect.end.x - 36.0, div_y), Color(0.86, 0.68, 0.26, 0.85), 2.0)
	draw_circle(Vector2(panel_rect.position.x + panel_rect.size.x * 0.5, div_y), 5.0, Color(0.98, 0.82, 0.30, 1.0))
	
	# Current map & difficulty badge under divider
	var diff_name: String = "Лёгкий" if selected_difficulty == "easy" else ("Сложный" if selected_difficulty == "hard" else "Средний")
	var cur_map_info: Dictionary = maps_data[clampi(selected_map_index - 1, 0, maps_data.size() - 1)]
	var badge_line: String = "%s | %s" % [str(cur_map_info["title"]), diff_name]
	draw_string_outline(font, Vector2(panel_rect.position.x + 24.0, div_y + 24.0), badge_line, HORIZONTAL_ALIGNMENT_CENTER, panel_rect.size.x - 48.0, 14, 3, Color(0, 0, 0, 0.9))
	draw_string(font, Vector2(panel_rect.position.x + 24.0, div_y + 24.0), badge_line, HORIZONTAL_ALIGNMENT_CENTER, panel_rect.size.x - 48.0, 14, Color(0.95, 0.84, 0.48, 1.0))
	
	# =========================================================================
	# 4. FIVE TACTILE WOODEN BUTTONS WITH CARVED EDGES (INCLUDING «КАРТЫ»)
	# =========================================================================
	_main_btn_rects.clear()
	var start_lbl: String = "НАЧАТЬ СТРОЙКУ" if lang_index == 1 else ("КУРУЛУШТУ БАШТОО" if lang_index == 0 else "START BUILDING")
	if is_pause_menu:
		start_lbl = "ПРОДОЛЖИТЬ ИГРУ" if lang_index == 1 else ("ОЮНДУ УЛАНТУУ" if lang_index == 0 else "RESUME GAME")
	var btn_defs: Array[Dictionary] = [
		{"id": "start", "label": start_lbl, "gold_glow": true},
		{"id": "maps", "label": "КАРТЫ (10)" if lang_index == 1 else ("КАРТАЛАР (10)" if lang_index == 0 else "MAPS (10)"), "gold_glow": false},
		{"id": "modes", "label": "РЕЖИМЫ" if lang_index == 1 else ("РЕЖИМДЕР" if lang_index == 0 else "MODES"), "gold_glow": false},
		{"id": "my_yurts", "label": "МОИ ЮРТЫ" if lang_index == 1 else ("МЕНИН БОЗ ҮЙЛӨРҮМ" if lang_index == 0 else "MY YURTS"), "gold_glow": false},
		{"id": "settings", "label": "НАСТРОЙКИ" if lang_index == 1 else ("ЫРАСТООЛОР" if lang_index == 0 else "SETTINGS"), "gold_glow": false},
	]
	var btn_start_y: float = div_y + 42.0
	var btn_h: float = 54.0
	var btn_gap: float = 12.0
	for i: int in range(btn_defs.size()):
		var b_def: Dictionary = btn_defs[i]
		var bid: String = str(b_def["id"])
		var is_gold: bool = bool(b_def["gold_glow"])
		var is_hov: bool = (hovered_btn == bid)
		var by: float = btn_start_y + float(i) * (btn_h + btn_gap)
		var brect := Rect2(panel_rect.position.x + 30.0, by, panel_rect.size.x - 60.0, btn_h)
		_main_btn_rects[bid] = brect
		
		if is_gold:
			# Warm golden glow halo behind «НАЧАТЬ СТРОЙКУ»
			var glow_r := Rect2(brect.position - Vector2(5.0, 5.0), brect.size + Vector2(10.0, 10.0))
			var pulse: float = 0.42 + sin(_anim_time * 3.8) * 0.12
			_draw_rounded_panel(glow_r, Color(1.0, 0.78, 0.18, pulse), 13.0)
		
		var wood_bg: Color = Color(0.36, 0.22, 0.10, 0.98) if is_gold else Color(0.25, 0.15, 0.08, 0.96)
		if is_hov:
			wood_bg = wood_bg.lightened(0.14)
		var border_c: Color = Color(1.0, 0.84, 0.30, 1.0) if (is_gold or is_hov) else Color(0.62, 0.44, 0.22, 0.92)
		_draw_rounded_panel(brect, wood_bg, 10.0, border_c, 3 if is_gold else 2)
		
		# Carved inner bevel line + left/right Kyrgyz diamond studs
		var bevel_r := Rect2(brect.position + Vector2(5.0, 5.0), brect.size - Vector2(10.0, 10.0))
		_draw_rounded_panel(bevel_r, Color(0, 0, 0, 0), 7.0, Color(0.88, 0.68, 0.32, 0.38), 1)
		draw_circle(Vector2(brect.position.x + 18.0, brect.position.y + btn_h * 0.5), 4.0, border_c)
		draw_circle(Vector2(brect.end.x - 18.0, brect.position.y + btn_h * 0.5), 4.0, border_c)
		
		var b_lbl: String = str(b_def["label"])
		var txt_col: Color = Color(1.0, 0.95, 0.72, 1.0) if is_gold else Color(0.96, 0.92, 0.84, 1.0)
		draw_string_outline(font, Vector2(brect.position.x + 38.0, brect.position.y + 39.0), b_lbl, HORIZONTAL_ALIGNMENT_CENTER, brect.size.x - 76.0, 21, 5, Color(0.06, 0.03, 0.01, 0.95))
		draw_string(font, Vector2(brect.position.x + 38.0, brect.position.y + 39.0), b_lbl, HORIZONTAL_ALIGNMENT_CENTER, brect.size.x - 76.0, 21, txt_col)
	
	# =========================================================================
	# 5. TOP-RIGHT THREE CIRCULAR WOODEN ICONS WITH METALLIC RIMS
	# =========================================================================
	_top_icon_rects.clear()
	var top_icons: Array[Dictionary] = [
		{"id": "icon_settings", "title": "Настройки"},
		{"id": "icon_achievements", "title": "Достижения"},
		{"id": "icon_encyclopedia", "title": "Энциклопедия"},
	]
	var icon_rad: float = 28.0
	for idx: int in range(top_icons.size()):
		var ic_def: Dictionary = top_icons[idx]
		var ic_id: String = str(ic_def["id"])
		var center := Vector2(vp.x - 210.0 + float(idx) * 76.0, 56.0)
		var irect := Rect2(center - Vector2(icon_rad, icon_rad), Vector2(icon_rad * 2.0, icon_rad * 2.0))
		_top_icon_rects[ic_id] = irect
		var is_hov_ic: bool = (hovered_btn == ic_id)
		
		# Outer brushed metallic rim + inner dark walnut circle
		draw_circle(center, icon_rad + 3.0, Color(0.86, 0.74, 0.42, 0.98) if is_hov_ic else Color(0.68, 0.66, 0.62, 0.96))
		draw_circle(center, icon_rad, Color(0.28, 0.17, 0.09, 0.96) if not is_hov_ic else Color(0.38, 0.24, 0.12, 0.98))
		draw_arc(center, icon_rad - 3.0, 0.0, TAU, 24, Color(0.92, 0.76, 0.36, 0.75), 1.5)
		
		if ic_id == "icon_settings":
			# Gear icon (шестерёнка)
			draw_arc(center, 9.0, 0.0, TAU, 16, Color(0.95, 0.88, 0.68), 3.0)
			for g_i: int in range(8):
				var ga: float = float(g_i) * TAU / 8.0
				draw_line(center + Vector2(cos(ga), sin(ga)) * 9.0, center + Vector2(cos(ga), sin(ga)) * 14.5, Color(0.95, 0.88, 0.68), 3.2)
		elif ic_id == "icon_achievements":
			# Trophy cup icon (кубок)
			draw_rect(Rect2(center.x - 8.0, center.y - 11.0, 16.0, 11.0), Color(1.0, 0.84, 0.24), true)
			draw_arc(center + Vector2(0.0, -3.0), 8.0, 0.0, PI, 12, Color(1.0, 0.84, 0.24), 3.0)
			draw_line(center + Vector2(0.0, 4.0), center + Vector2(0.0, 11.0), Color(1.0, 0.84, 0.24), 3.5)
			draw_line(center + Vector2(-7.0, 11.0), center + Vector2(7.0, 11.0), Color(1.0, 0.84, 0.24), 3.5)
		elif ic_id == "icon_encyclopedia":
			# Open book icon (открытая книга)
			draw_rect(Rect2(center.x - 13.0, center.y - 9.0, 12.0, 17.0), Color(0.96, 0.92, 0.80), true)
			draw_rect(Rect2(center.x + 1.0, center.y - 9.0, 12.0, 17.0), Color(0.92, 0.86, 0.72), true)
			draw_line(center + Vector2(0.0, -10.0), center + Vector2(0.0, 9.0), Color(0.32, 0.18, 0.08), 2.2)
	
	# =========================================================================
	# 6. MODAL WINDOWS (MODES, MY YURTS, SETTINGS, ACHIEVEMENTS, ENCYCLOPEDIA)
	# =========================================================================
	_modal_btn_rects.clear()
	if active_modal != "":
		draw_rect(Rect2(Vector2.ZERO, vp), Color(0.0, 0.0, 0.0, 0.62), true)
		var m_rect := Rect2(vp.x * 0.5 - 380.0, vp.y * 0.5 - 250.0, 760.0, 500.0)
		_draw_rounded_panel(m_rect, Color(0.14, 0.09, 0.05, 0.97), 16.0, Color(0.88, 0.70, 0.28, 0.96), 3)
		
		# Close button [X]
		var close_r := Rect2(m_rect.end.x - 52.0, m_rect.position.y + 14.0, 38.0, 38.0)
		_modal_btn_rects["close_modal"] = close_r
		_draw_rounded_panel(close_r, Color(0.56, 0.16, 0.14, 0.95), 8.0, Color(1.0, 0.82, 0.42, 0.9), 2)
		draw_string(font, close_r.position + Vector2(12.0, 26.0), "X", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))
		
		if active_modal == "maps":
			_draw_maps_modal(m_rect, font)
		elif active_modal == "modes":
			_draw_modes_modal(m_rect, font)
		elif active_modal == "my_yurts":
			_draw_my_yurts_modal(m_rect, font)
		elif active_modal == "settings":
			_draw_settings_modal(m_rect, font)
		elif active_modal == "achievements":
			_draw_achievements_modal(m_rect, font)
		elif active_modal == "encyclopedia":
			_draw_encyclopedia_modal(m_rect, font)
	
	if photo_flash_alpha > 0.0:
		draw_rect(Rect2(Vector2.ZERO, vp), Color(1, 1, 1, photo_flash_alpha), true)
	if photo_saved_notice_timer > 0.0:
		var notice_r := Rect2(vp.x * 0.5 - 210.0, 24.0, 420.0, 44.0)
		_draw_rounded_panel(notice_r, Color(0.14, 0.52, 0.20, 0.96), 10.0, Color(1, 1, 1, 0.9), 2)
		draw_string(font, notice_r.position + Vector2(24.0, 28.0), "Снимок юрты сохранён в галерею «Мои юрты»!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 1))

func _draw_maps_modal(m_rect: Rect2, font: Font) -> void:
	draw_string_outline(font, m_rect.position + Vector2(28.0, 42.0), "ВЫБОР КАРТЫ — 10 ЛОКАЦИЙ КЫРГЫЗСТАНА", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5, Color(0, 0, 0, 0.9))
	draw_string(font, m_rect.position + Vector2(28.0, 42.0), "ВЫБОР КАРТЫ — 10 ЛОКАЦИЙ КЫРГЫЗСТАНА", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.88, 0.36, 1.0))
	
	for m_i: int in range(maps_data.size()):
		var mp_info: Dictionary = maps_data[m_i]
		var m_id: int = int(mp_info["id"])
		var is_sel: bool = (selected_map_index == m_id)
		var col_i: int = m_i % 2
		var row_i: int = int(floor(float(m_i) / 2.0))
		var cx: float = m_rect.position.x + 26.0 + float(col_i) * 358.0
		var cy: float = m_rect.position.y + 66.0 + float(row_i) * 68.0
		var card_r := Rect2(cx, cy, 346.0, 60.0)
		_modal_btn_rects["map_" + str(m_id)] = card_r
		
		var bg_c: Color = Color(0.28, 0.18, 0.08, 0.96) if is_sel else Color(0.18, 0.12, 0.06, 0.92)
		var brd_c: Color = Color(1.0, 0.84, 0.24, 1.0) if is_sel else Color(0.48, 0.34, 0.18, 0.8)
		_draw_rounded_panel(card_r, bg_c, 9.0, brd_c, 3 if is_sel else 1)
		
		# Biome color preview swatch on the left of each map card
		var swatch_r := Rect2(card_r.position.x + 10.0, card_r.position.y + 10.0, 40.0, 40.0)
		_draw_rounded_panel(swatch_r, mp_info["col"] as Color, 6.0, Color(1, 1, 1, 0.75), 1)
		
		var t_str: String = str(mp_info["title"]) + ("  ✓" if is_sel else "")
		draw_string(font, card_r.position + Vector2(60.0, 26.0), t_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.92, 0.48, 1.0) if is_sel else Color(0.96, 0.92, 0.84, 1.0))
		draw_string(font, card_r.position + Vector2(60.0, 46.0), str(mp_info["sub"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.84, 0.80, 0.72, 1.0))
	
	var play_r := Rect2(m_rect.position.x + 220.0, m_rect.end.y - 64.0, 320.0, 48.0)
	_modal_btn_rects["play_selected_map"] = play_r
	_draw_rounded_panel(play_r, Color(0.22, 0.68, 0.24, 0.98), 10.0, Color(1.0, 0.90, 0.42, 1.0), 2)
	draw_string(font, play_r.position + Vector2(46.0, 31.0), "ИГРАТЬ НА ЭТОЙ КАРТЕ", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 1))

func _draw_modes_modal(m_rect: Rect2, font: Font) -> void:
	draw_string_outline(font, m_rect.position + Vector2(28.0, 42.0), "РЕЖИМЫ СЛОЖНОСТИ СТРОИТЕЛЬСТВА", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 5, Color(0, 0, 0, 0.9))
	draw_string(font, m_rect.position + Vector2(28.0, 42.0), "РЕЖИМЫ СЛОЖНОСТИ СТРОИТЕЛЬСТВА", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.36, 1.0))
	
	var modes: Array[Dictionary] = [
		{"id": "mode_easy", "code": "easy", "title": "ЛЁГКИЙ РЕЖИМ", "desc": "Деревья рубятся быстро (4 удара), на постройку нужно меньше ресурсов, дешёвые улучшения, спокойная солнечная погода."},
		{"id": "mode_normal", "code": "normal", "title": "СРЕДНИЙ РЕЖИМ (Стандарт)", "desc": "Сбалансированный режим с реалистичным временем добычи дерева (10 ударов) и войлока, стандартными ценами на улучшения."},
		{"id": "mode_hard", "code": "hard", "title": "СЛОЖНЫЙ РЕЖИМ (Выживание)", "desc": "Долгая рубка дерева (16 ударов), дорогие улучшения, повышенный расход ресурсов, сильный горный ветер и точная стыковка."},
	]
	for i: int in range(modes.size()):
		var md: Dictionary = modes[i]
		var is_sel: bool = (selected_difficulty == str(md["code"]))
		var card_r := Rect2(m_rect.position.x + 28.0, m_rect.position.y + 72.0 + float(i) * 112.0, m_rect.size.x - 56.0, 98.0)
		_modal_btn_rects[str(md["id"])] = card_r
		var bg_c: Color = Color(0.28, 0.18, 0.08, 0.96) if is_sel else Color(0.18, 0.12, 0.06, 0.92)
		var brd_c: Color = Color(1.0, 0.84, 0.24, 1.0) if is_sel else Color(0.48, 0.34, 0.18, 0.8)
		_draw_rounded_panel(card_r, bg_c, 10.0, brd_c, 3 if is_sel else 1)
		draw_string(font, card_r.position + Vector2(20.0, 32.0), str(md["title"]) + ("  [ВЫБРАНО]" if is_sel else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(1.0, 0.92, 0.52, 1.0) if is_sel else Color(0.95, 0.92, 0.85, 1.0))
		draw_string(font, card_r.position + Vector2(20.0, 62.0), str(md["desc"]), HORIZONTAL_ALIGNMENT_LEFT, card_r.size.x - 40.0, 14, Color(0.88, 0.84, 0.76, 1.0))
	
	var play_r := Rect2(m_rect.position.x + 220.0, m_rect.end.y - 68.0, 320.0, 50.0)
	_modal_btn_rects["play_selected_mode"] = play_r
	_draw_rounded_panel(play_r, Color(0.22, 0.68, 0.24, 0.98), 10.0, Color(1.0, 0.90, 0.42, 1.0), 2)
	draw_string(font, play_r.position + Vector2(42.0, 32.0), "ИГРАТЬ НА ЭТОЙ СЛОЖНОСТИ", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 1))

func _draw_my_yurts_modal(m_rect: Rect2, font: Font) -> void:
	draw_string(font, m_rect.position + Vector2(28.0, 42.0), "МОИ ЮРТЫ — 3D-ГАЛЕРЕЯ ПОСТРОЕК", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.36, 1.0))
	for i: int in range(mini(3, built_yurts_list.size())):
		var y_info: Dictionary = built_yurts_list[i]
		var r := Rect2(m_rect.position.x + 28.0, m_rect.position.y + 74.0 + float(i) * 96.0, m_rect.size.x - 56.0, 84.0)
		_draw_rounded_panel(r, Color(0.22, 0.14, 0.08, 0.95), 10.0, Color(0.82, 0.64, 0.26, 0.9), 2)
		draw_string(font, r.position + Vector2(20.0, 32.0), "%s   |   Сложность: %s" % [str(y_info["title"]), str(y_info["difficulty"])], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.94, 0.68, 1.0))
		draw_string(font, r.position + Vector2(20.0, 58.0), "Статус: Полностью возведена (%s)" % str(y_info["date"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.84, 0.92, 0.78, 1.0))
	
	# 3 Interactive action buttons: Inspect Outside, Enter Inside, Take Photo
	var b_outside := Rect2(m_rect.position.x + 28.0, m_rect.end.y - 72.0, 220.0, 50.0)
	var b_inside := Rect2(m_rect.position.x + 268.0, m_rect.end.y - 72.0, 220.0, 50.0)
	var b_photo := Rect2(m_rect.position.x + 508.0, m_rect.end.y - 72.0, 220.0, 50.0)
	_modal_btn_rects["yurt_outside"] = b_outside
	_modal_btn_rects["yurt_inside"] = b_inside
	_modal_btn_rects["yurt_photo"] = b_photo
	_draw_rounded_panel(b_outside, Color(0.32, 0.20, 0.10, 0.98), 9.0, Color(0.95, 0.78, 0.30, 1.0), 2)
	_draw_rounded_panel(b_inside, Color(0.22, 0.56, 0.24, 0.98), 9.0, Color(0.95, 0.78, 0.30, 1.0), 2)
	_draw_rounded_panel(b_photo, Color(0.20, 0.42, 0.68, 0.98), 9.0, Color(0.95, 0.78, 0.30, 1.0), 2)
	draw_string(font, b_outside.position + Vector2(22.0, 31.0), "Осмотреть снаружи", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 1))
	draw_string(font, b_inside.position + Vector2(42.0, 31.0), "Зайти внутрь", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 1))
	draw_string(font, b_photo.position + Vector2(42.0, 31.0), "Сделать фото", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1, 1, 1, 1))

func _draw_settings_modal(m_rect: Rect2, font: Font) -> void:
	draw_string(font, m_rect.position + Vector2(28.0, 42.0), "НАСТРОЙКИ ИГРЫ", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.36, 1.0))
	
	# 1. Komuz music volume
	var y1: float = m_rect.position.y + 92.0
	draw_string(font, Vector2(m_rect.position.x + 34.0, y1), "Музыка комуза: %d%%" % vol_komuz, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.96, 0.92, 0.84, 1.0))
	var km_dn := Rect2(m_rect.position.x + 360.0, y1 - 24.0, 48.0, 36.0)
	var km_up := Rect2(m_rect.position.x + 420.0, y1 - 24.0, 48.0, 36.0)
	_modal_btn_rects["vol_komuz_down"] = km_dn
	_modal_btn_rects["vol_komuz_up"] = km_up
	_draw_rounded_panel(km_dn, Color(0.30, 0.18, 0.09, 0.96), 6.0, Color(0.85, 0.68, 0.28), 1)
	_draw_rounded_panel(km_up, Color(0.30, 0.18, 0.09, 0.96), 6.0, Color(0.85, 0.68, 0.28), 1)
	draw_string(font, km_dn.position + Vector2(18.0, 24.0), "-", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))
	draw_string(font, km_up.position + Vector2(16.0, 24.0), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))
	
	# 2. Nature & Axe sounds volume
	var y2: float = m_rect.position.y + 154.0
	draw_string(font, Vector2(m_rect.position.x + 34.0, y2), "Звуки природы и топора: %d%%" % vol_nature, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.96, 0.92, 0.84, 1.0))
	var nt_dn := Rect2(m_rect.position.x + 360.0, y2 - 24.0, 48.0, 36.0)
	var nt_up := Rect2(m_rect.position.x + 420.0, y2 - 24.0, 48.0, 36.0)
	_modal_btn_rects["vol_nature_down"] = nt_dn
	_modal_btn_rects["vol_nature_up"] = nt_up
	_draw_rounded_panel(nt_dn, Color(0.30, 0.18, 0.09, 0.96), 6.0, Color(0.85, 0.68, 0.28), 1)
	_draw_rounded_panel(nt_up, Color(0.30, 0.18, 0.09, 0.96), 6.0, Color(0.85, 0.68, 0.28), 1)
	draw_string(font, nt_dn.position + Vector2(18.0, 24.0), "-", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))
	draw_string(font, nt_up.position + Vector2(16.0, 24.0), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 1))
	
	# 3. Graphics Quality
	var y3: float = m_rect.position.y + 220.0
	var gfx_names: Array[String] = ["Среднее", "Высокое", "Ультра (8K Raytracing)"]
	var gfx_r := Rect2(m_rect.position.x + 34.0, y3 - 26.0, 440.0, 42.0)
	_modal_btn_rects["gfx_cycle"] = gfx_r
	_draw_rounded_panel(gfx_r, Color(0.26, 0.16, 0.08, 0.96), 8.0, Color(0.85, 0.68, 0.28), 2)
	draw_string(font, gfx_r.position + Vector2(16.0, 27.0), "Качество графики: %s (нажми)" % gfx_names[graphics_preset], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.94, 0.72, 1.0))
	
	# 4. Language (Кыргызча / Русский / English)
	var y4: float = m_rect.position.y + 282.0
	var lang_names: Array[String] = ["Кыргызча", "Русский", "English"]
	var lang_r := Rect2(m_rect.position.x + 34.0, y4 - 26.0, 440.0, 42.0)
	_modal_btn_rects["lang_cycle"] = lang_r
	_draw_rounded_panel(lang_r, Color(0.26, 0.16, 0.08, 0.96), 8.0, Color(0.85, 0.68, 0.28), 2)
	draw_string(font, lang_r.position + Vector2(16.0, 27.0), "Язык / Тил / Language: %s (нажми)" % lang_names[lang_index], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(1.0, 0.94, 0.72, 1.0))
	
	# 5. Controls reference
	draw_string(font, Vector2(m_rect.position.x + 34.0, m_rect.position.y + 348.0), "Управление: WASD — ходьба | ЛКМ — инструмент | E — действие | F — сундук | M — меню", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.88, 0.84, 0.74, 1.0))

func _draw_achievements_modal(m_rect: Rect2, font: Font) -> void:
	draw_string(font, m_rect.position + Vector2(28.0, 42.0), "ДОСТИЖЕНИЯ И НАГРАДЫ ИГРОКА", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(1.0, 0.88, 0.36, 1.0))
	for i: int in range(achievements_data.size()):
		var ach: Dictionary = achievements_data[i]
		var unl: bool = bool(ach.get("unlocked", false))
		var r := Rect2(m_rect.position.x + 28.0, m_rect.position.y + 68.0 + float(i) * 80.0, m_rect.size.x - 56.0, 70.0)
		_draw_rounded_panel(r, Color(0.24, 0.18, 0.08, 0.96) if unl else Color(0.16, 0.12, 0.08, 0.90), 9.0, Color(0.98, 0.82, 0.24, 1.0) if unl else Color(0.42, 0.34, 0.22, 0.7), 2 if unl else 1)
		var status_str: String = "[ПОЛУЧЕНО]" if unl else "[В ПРОЦЕССЕ]"
		draw_string(font, r.position + Vector2(18.0, 28.0), "%s  %s" % [str(ach["title"]), status_str], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1.0, 0.92, 0.45, 1.0) if unl else Color(0.85, 0.82, 0.76, 1.0))
		draw_string(font, r.position + Vector2(18.0, 52.0), str(ach["desc"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.88, 0.84, 0.76, 1.0))

func _draw_encyclopedia_modal(m_rect: Rect2, font: Font) -> void:
	draw_string(font, m_rect.position + Vector2(28.0, 42.0), "ЭНЦИКЛОПЕДИЯ КЫРГЫЗСКОЙ ЮРТЫ (БОЗ ҮЙ)", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1.0, 0.88, 0.36, 1.0))
	var articles: Array[Dictionary] = [
		{"tab": "Кереге", "title": "КЕРЕГЕ — Раздвижные решётчатые стены", "body": "Кереге — основа стен юрты, состоящая из складных деревянных решёток (канат), скреплённых сыромятной кожей (көк). Они придают юрте круглую форму, устойчивость к ураганным горным ветрам и легко складываются при кочёвке."},
		{"tab": "Уук", "title": "УУК — Купольные жерди свода", "body": "Ууки — длинные выгнутые на конце деревянные жерди, которые соединяют верхний край кереге с ободом түндүка. Окрашиваются в традиционный красный цвет и образуют прочный конический свод юрты."},
		{"tab": "Түндүк", "title": "ТҮНДҮК — Солнечный венец и символ очага", "body": "Түндүк — деревянный круговой обод с перекрещенными дугами (чамгарак) на вершине юрты. Служит окном для солнечного света и дымоходом для очага (коломто). Символ единства, родины и государственного флага Кыргызстана."},
		{"tab": "Чий", "title": "ЧИЙ — Плетёная камышовая циновка", "body": "Чий плетут из очищенных золотистых стеблей степного камыша и обтягивают им решётки кереге перед укладкой войлока. Он защищает юрту от ветра, пыли и сохраняет естественную вентиляцию."},
		{"tab": "Кийиз и Шырдак", "title": "КИЙИЗ И ШЫРДАК — Войлок и узорчатые ковры", "body": "Стены (туурдук) и купол (үзүк) укрываются белым овечьим войлоком с чёрными орнаментами «кочкор мүйүз» (рога архара). На пол застилается разноцветный мозаичный войлочный ковёр — шырдак."},
	]
	for t_i: int in range(articles.size()):
		var tab_r := Rect2(m_rect.position.x + 28.0 + float(t_i) * 140.0, m_rect.position.y + 66.0, 132.0, 38.0)
		_modal_btn_rects["enc_tab_" + str(t_i)] = tab_r
		var is_cur: bool = (encyclopedia_tab == t_i)
		_draw_rounded_panel(tab_r, Color(0.36, 0.22, 0.10, 0.98) if is_cur else Color(0.20, 0.13, 0.07, 0.92), 8.0, Color(1.0, 0.84, 0.28) if is_cur else Color(0.52, 0.36, 0.18), 2 if is_cur else 1)
		draw_string(font, tab_r.position + Vector2(12.0, 25.0), str(articles[t_i]["tab"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 1))
	
	var cur_art: Dictionary = articles[clampi(encyclopedia_tab, 0, articles.size() - 1)]
	var body_r := Rect2(m_rect.position.x + 28.0, m_rect.position.y + 120.0, m_rect.size.x - 56.0, 340.0)
	_draw_rounded_panel(body_r, Color(0.19, 0.13, 0.07, 0.95), 12.0, Color(0.76, 0.58, 0.24, 0.88), 2)
	draw_string(font, body_r.position + Vector2(24.0, 42.0), str(cur_art["title"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(1.0, 0.90, 0.42, 1.0))
	draw_multiline_string(font, body_r.position + Vector2(24.0, 86.0), str(cur_art["body"]), HORIZONTAL_ALIGNMENT_LEFT, body_r.size.x - 48.0, 18, 8, Color(0.95, 0.92, 0.84, 1.0))

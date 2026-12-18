class_name HotbarUI
extends Control

signal slot_selected(slot_index: int)
signal take_log_pressed()
signal transfer_to_chest_requested(source_kind: String, slot_index: int)
signal transfer_from_chest_requested(chest_slot_index: int)
signal upgrade_requested(upgrade_id: String)

const SLOT_COUNT: int = 6
const CHEST_SLOT_COUNT: int = 12
const ICON_AXE_TEX: Texture2D = preload("res://assets/generated/icon_axe_realistic.png")
const ICON_SCISSORS_TEX: Texture2D = preload("res://assets/generated/icon_scissors_realistic.png")
const ICON_PAINTBRUSH_RED_TEX: Texture2D = preload("res://assets/generated/icon_paintbrush_red_realistic.png")
const ICON_SCYTHE_TEX: Texture2D = preload("res://assets/generated/icon_scythe_realistic.png")
const BAR_W: float = 520.0
const BAR_H: float = 66.0
const SLOT_SIZE: float = 48.0
const OUTER_PAD_X: float = 32.0
const OUTER_PAD_Y: float = 9.0
const SLOT_GAP: float = 33.6
const SLOT_STRIDE: float = SLOT_SIZE + SLOT_GAP

var selected_slot: int = 0
var slots_data: Array[Dictionary] = []
var player_inv_slots: Array[Dictionary] = []
var chest_slots: Array[Dictionary] = []
var inventory_open: bool = false
var chest_ui_open: bool = false
var upgrade_ui_open: bool = false
var player_coins: int = 0
var grip_level: int = 1
var tool_speed_level: int = 1
var craft_speed_level: int = 1
var _panel_anim_t: float = 0.0
var time_of_day_label: String = "День (Солнечно)"

# Tree health HUD state (drawn in top-left of screen via a sibling or top-left overlay)
var active_tree_hp: int = 0
var active_tree_max_hp: int = 5
var tree_hud_timer: float = 0.0
var hover_log_prompt: bool = false
var hover_prompt_text: String = "Взять"
var mill_timer_left: float = 0.0
var mill_timer_total: float = 5.0
var mill_queue_count: int = 0
var mill_timer_label_prefix: String = "Очистка коры"
var take_button: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(BAR_W, BAR_H)
	size = custom_minimum_size
	slots_data = [
		{"id": "axe", "name": "Топор"},
		{"id": "scissors", "name": "Ножницы"},
		{"id": "paint_red", "name": "Красная кисть", "color": Color(0.92, 0.14, 0.14)},
		{"id": "scythe", "name": "Коса"},
		{},
		{}
	]
	player_inv_slots.resize(SLOT_COUNT)
	for i: int in range(SLOT_COUNT):
		player_inv_slots[i] = {}
	chest_slots.resize(CHEST_SLOT_COUNT)
	for i: int in range(CHEST_SLOT_COUNT):
		chest_slots[i] = {}
	_setup_take_button()
	queue_redraw()

func _setup_take_button() -> void:
	take_button = Button.new()
	take_button.name = "TakeLogButton"
	take_button.text = "Взять"
	take_button.top_level = true
	take_button.anchors_preset = Control.PRESET_CENTER_BOTTOM
	take_button.anchor_left = 0.5
	take_button.anchor_top = 1.0
	take_button.anchor_right = 0.5
	take_button.anchor_bottom = 1.0
	take_button.offset_left = -125.0
	take_button.offset_top = -150.0
	take_button.offset_right = 125.0
	take_button.offset_bottom = -104.0
	take_button.grow_horizontal = Control.GROW_DIRECTION_BOTH
	take_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	take_button.visible = false
	take_button.focus_mode = Control.FOCUS_NONE
	take_button.mouse_filter = Control.MOUSE_FILTER_STOP
	take_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	
	var sb_normal := StyleBoxFlat.new()
	sb_normal.bg_color = Color(0.20, 0.72, 0.22, 0.96)
	sb_normal.border_color = Color(0.95, 0.98, 0.95, 1.0)
	sb_normal.set_border_width_all(2)
	sb_normal.set_corner_radius_all(8)
	
	var sb_hover := StyleBoxFlat.new()
	sb_hover.bg_color = Color(0.26, 0.84, 0.28, 1.0)
	sb_hover.border_color = Color(1.0, 1.0, 1.0, 1.0)
	sb_hover.set_border_width_all(3)
	sb_hover.set_corner_radius_all(8)
	
	var sb_pressed := StyleBoxFlat.new()
	sb_pressed.bg_color = Color(0.15, 0.56, 0.16, 1.0)
	sb_pressed.border_color = Color(0.9, 0.9, 0.9, 1.0)
	sb_pressed.set_border_width_all(2)
	sb_pressed.set_corner_radius_all(8)
	
	take_button.add_theme_stylebox_override("normal", sb_normal)
	take_button.add_theme_stylebox_override("hover", sb_hover)
	take_button.add_theme_stylebox_override("pressed", sb_pressed)
	take_button.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	take_button.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	take_button.add_theme_constant_override("outline_size", 4)
	take_button.add_theme_font_size_override("font_size", 20)
	take_button.pressed.connect(func() -> void: take_log_pressed.emit())
	add_child(take_button)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if upgrade_ui_open:
		if event is InputEventMouseButton:
			var mb_u: InputEventMouseButton = event as InputEventMouseButton
			if mb_u.pressed and mb_u.button_index == MOUSE_BUTTON_LEFT:
				var lp_u: Vector2 = get_local_mouse_position()
				var ids: Array[String] = ["grip", "tool_speed", "craft_speed"]
				for u_i: int in range(3):
					var btn_r := Rect2(350.0, -342.0 + float(u_i) * 66.0, 142.0, 44.0)
					if btn_r.has_point(lp_u):
						upgrade_requested.emit(ids[u_i])
						get_viewport().set_input_as_handled()
						return
		return
	if not chest_ui_open:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var lp: Vector2 = get_local_mouse_position()
			# 1. Check clicks on Chest slots (2 rows of 6) -> move item BACK to player!
			for i: int in range(CHEST_SLOT_COUNT):
				var col_i: int = i % 6
				var row_i: int = int(floor(float(i) / 6.0))
				var cx: float = OUTER_PAD_X + float(col_i) * SLOT_STRIDE
				var cy: float = -356.0 + float(row_i) * 60.0
				var c_rect := Rect2(cx - 4.0, cy - 4.0, SLOT_SIZE + 8.0, SLOT_SIZE + 8.0)
				if c_rect.has_point(lp) and not chest_slots[i].is_empty():
					transfer_from_chest_requested.emit(i)
					get_viewport().set_input_as_handled()
					return
			# 2. Check clicks on Player Inventory slots (1 row of 6) -> move item TO chest!
			for i: int in range(SLOT_COUNT):
				var px: float = OUTER_PAD_X + float(i) * SLOT_STRIDE
				var py: float = -152.0
				var p_rect := Rect2(px - 4.0, py - 4.0, SLOT_SIZE + 8.0, SLOT_SIZE + 8.0)
				if p_rect.has_point(lp) and not player_inv_slots[i].is_empty():
					transfer_to_chest_requested.emit("player_inv", i)
					get_viewport().set_input_as_handled()
					return
			# 3. Check clicks on Bottom Hotbar slots (1 row of 6) -> move hotbar item TO chest!
			for i: int in range(SLOT_COUNT):
				var hx: float = OUTER_PAD_X + float(i) * SLOT_STRIDE
				var h_rect := Rect2(hx - 4.0, 0.0, SLOT_SIZE + 8.0, BAR_H)
				if h_rect.has_point(lp) and not slots_data[i].is_empty():
					transfer_to_chest_requested.emit("hotbar", i)
					get_viewport().set_input_as_handled()
					return

func set_chest_ui_open(open: bool) -> void:
	if chest_ui_open != open:
		chest_ui_open = open
		if open:
			upgrade_ui_open = false
		queue_redraw()

func set_upgrade_ui_open(open: bool) -> void:
	if upgrade_ui_open != open:
		upgrade_ui_open = open
		if open:
			chest_ui_open = false
		queue_redraw()

func set_upgrade_stats(coins: int, grip_lvl: int, tool_lvl: int, craft_lvl: int) -> void:
	player_coins = coins
	grip_level = grip_lvl
	tool_speed_level = tool_lvl
	craft_speed_level = craft_lvl
	queue_redraw()

func get_upgrade_cost(lvl: int) -> int:
	return 3 + (lvl - 1) * 3

func sync_player_carried_items(raw_logs: int, peeled_logs: int, planks: int, raw_branches: int = 0, clean_poles: int = 0, red_poles: int = 0, wool_cnt: int = 0, felt_cnt: int = 0, raw_reeds: int = 0, clean_reeds: int = 0, patterned_felts: int = 0, multicolor_felts: int = 0) -> void:
	for i: int in range(SLOT_COUNT):
		player_inv_slots[i] = {}
	var idx: int = 0
	if raw_logs > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "raw_log", "name": "Бревно", "count": raw_logs}
		idx += 1
	if peeled_logs > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "peeled_log", "name": "Очищенное бревно", "count": peeled_logs}
		idx += 1
	if planks > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "plank", "name": "Брус для пола", "count": planks}
		idx += 1
	if raw_branches > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "raw_branch", "name": "Ветка с сучками", "count": raw_branches}
		idx += 1
	if clean_poles > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "clean_pole", "name": "Длинная палка", "count": clean_poles}
		idx += 1
	if red_poles > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "red_pole", "name": "Красная палка", "count": red_poles}
		idx += 1
	if wool_cnt > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "wool", "name": "Шерсть", "count": wool_cnt}
		idx += 1
	if felt_cnt > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "felt", "name": "Войлок", "count": felt_cnt}
		idx += 1
	if patterned_felts > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "patterned_felt", "name": "Войлок с узорами", "count": patterned_felts}
		idx += 1
	if multicolor_felts > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "multicolor_felt", "name": "Разноцветный войлок", "count": multicolor_felts}
		idx += 1
	if raw_reeds > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "raw_reed", "name": "Камыш с листьями", "count": raw_reeds}
		idx += 1
	if clean_reeds > 0 and idx < SLOT_COUNT:
		player_inv_slots[idx] = {"id": "clean_reed", "name": "Очищенный камыш", "count": clean_reeds}
		idx += 1
	queue_redraw()

func add_item_to_chest(item_data: Dictionary) -> bool:
	var item_id: String = str(item_data.get("id", ""))
	var add_cnt: int = int(item_data.get("count", 1))
	for i: int in range(CHEST_SLOT_COUNT):
		if not chest_slots[i].is_empty() and str(chest_slots[i].get("id", "")) == item_id:
			chest_slots[i]["count"] = int(chest_slots[i].get("count", 1)) + add_cnt
			queue_redraw()
			return true
	for i: int in range(CHEST_SLOT_COUNT):
		if chest_slots[i].is_empty():
			var copy: Dictionary = item_data.duplicate()
			if not copy.has("count"):
				copy["count"] = add_cnt
			chest_slots[i] = copy
			queue_redraw()
			return true
	return false

func take_one_from_chest_slot(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= CHEST_SLOT_COUNT or chest_slots[slot_idx].is_empty():
		return {}
	var item: Dictionary = chest_slots[slot_idx].duplicate()
	var cur_c: int = int(item.get("count", 1))
	if cur_c > 1:
		chest_slots[slot_idx]["count"] = cur_c - 1
	else:
		chest_slots[slot_idx] = {}
	item["count"] = 1
	queue_redraw()
	return item

func get_total_chest_items() -> int:
	var total: int = 0
	for i: int in range(CHEST_SLOT_COUNT):
		if not chest_slots[i].is_empty():
			total += int(chest_slots[i].get("count", 1))
	return total

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		var k_code: Key = key_event.physical_keycode if key_event.physical_keycode != KEY_NONE else key_event.keycode
		if key_event.pressed and not key_event.echo:
			if k_code >= KEY_1 and k_code <= KEY_6:
				select_slot(int(k_code - KEY_1))
				get_viewport().set_input_as_handled()
			elif k_code == KEY_TAB or k_code == KEY_I:
				inventory_open = not inventory_open
				if inventory_open:
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				elif not chest_ui_open and not upgrade_ui_open:
					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				queue_redraw()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				select_slot((selected_slot - 1 + SLOT_COUNT) % SLOT_COUNT)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				select_slot((selected_slot + 1) % SLOT_COUNT)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			for i: int in range(SLOT_COUNT):
				var sx: float = OUTER_PAD_X + float(i) * SLOT_STRIDE
				var s_rect := Rect2(sx - 6.0, 0.0, SLOT_SIZE + 12.0, BAR_H)
				if s_rect.has_point(mb.position):
					select_slot(i)
					accept_event()
					return

func select_slot(index: int) -> void:
	var clamped: int = clampi(index, 0, SLOT_COUNT - 1)
	if selected_slot != clamped:
		selected_slot = clamped
		slot_selected.emit(selected_slot)
		queue_redraw()

func set_slot_item(index: int, item_data: Dictionary) -> void:
	if index >= 0 and index < SLOT_COUNT:
		slots_data[index] = item_data
		queue_redraw()

func get_selected_item() -> Dictionary:
	return slots_data[selected_slot]

func has_item(item_id: String) -> bool:
	for i: int in range(SLOT_COUNT):
		if not slots_data[i].is_empty() and str(slots_data[i].get("id", "")) == item_id:
			return int(slots_data[i].get("count", 1)) > 0
	return false

func consume_item(item_id: String, amount: int = 1) -> bool:
	# Prefer consuming from currently selected slot if it matches
	if not slots_data[selected_slot].is_empty() and str(slots_data[selected_slot].get("id", "")) == item_id:
		var c: int = int(slots_data[selected_slot].get("count", 1)) - amount
		if c <= 0:
			slots_data[selected_slot] = {}
		else:
			slots_data[selected_slot]["count"] = c
		queue_redraw()
		slot_selected.emit(selected_slot)
		return true
	
	for i: int in range(SLOT_COUNT):
		if not slots_data[i].is_empty() and str(slots_data[i].get("id", "")) == item_id:
			var cur: int = int(slots_data[i].get("count", 1)) - amount
			if cur <= 0:
				slots_data[i] = {}
			else:
				slots_data[i]["count"] = cur
			queue_redraw()
			slot_selected.emit(selected_slot)
			return true
	return false

func add_item(item_data: Dictionary) -> int:
	var item_id: String = str(item_data.get("id", ""))
	# 1. Stack into existing slot with same id
	for i: int in range(SLOT_COUNT):
		if not slots_data[i].is_empty() and str(slots_data[i].get("id", "")) == item_id:
			var cur_count: int = int(slots_data[i].get("count", 1))
			slots_data[i]["count"] = cur_count + int(item_data.get("count", 1))
			queue_redraw()
			slot_selected.emit(selected_slot)
			return i
	# 2. Place into first empty slot
	for i: int in range(SLOT_COUNT):
		if slots_data[i].is_empty():
			var copy: Dictionary = item_data.duplicate()
			if not copy.has("count"):
				copy["count"] = 1
			slots_data[i] = copy
			queue_redraw()
			slot_selected.emit(selected_slot)
			return i
	return -1

func show_tree_health(hp: int, max_hp: int) -> void:
	active_tree_hp = clampi(hp, 0, max_hp)
	active_tree_max_hp = max(1, max_hp)
	tree_hud_timer = 3.5
	queue_redraw()

func set_hover_log_prompt(enabled: bool, text: String = "Взять") -> void:
	if hover_log_prompt != enabled or hover_prompt_text != text:
		hover_log_prompt = enabled
		hover_prompt_text = text
		if take_button != null:
			take_button.text = text
			take_button.visible = enabled and visible and not chest_ui_open and not inventory_open and not upgrade_ui_open
		queue_redraw()

func set_mill_timer_status(time_left: float, total_time: float = 5.0, queued: int = 0, label_prefix: String = "Очистка коры") -> void:
	mill_timer_left = maxf(0.0, time_left)
	mill_timer_total = maxf(0.1, total_time)
	mill_queue_count = queued
	mill_timer_label_prefix = label_prefix
	queue_redraw()

func _process(delta: float) -> void:
	if not visible and take_button != null and take_button.visible:
		take_button.visible = false
	if tree_hud_timer > 0.0:
		tree_hud_timer = maxf(0.0, tree_hud_timer - delta)
		if tree_hud_timer <= 0.0:
			queue_redraw()
	var target_anim: float = 1.0 if (chest_ui_open or inventory_open or upgrade_ui_open) else 0.0
	if absf(_panel_anim_t - target_anim) > 0.005:
		_panel_anim_t = lerpf(_panel_anim_t, target_anim, clampf(delta * 12.0, 0.0, 1.0))
		queue_redraw()
	else:
		_panel_anim_t = target_anim

func _draw_rounded_box(rect: Rect2, bg_col: Color, radius: float, border_col: Color = Color(0, 0, 0, 0), border_w: int = 0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.set_corner_radius_all(int(radius))
	if border_w > 0:
		sb.border_color = border_col
		sb.set_border_width_all(border_w)
	draw_style_box(sb, rect)

func _draw_slot_contents(sx: float, sy: float, item: Dictionary, font: Font) -> void:
	if item.is_empty():
		return
	var item_id: String = str(item.get("id", ""))
	var center := Vector2(sx + SLOT_SIZE * 0.5, sy + SLOT_SIZE * 0.5 + 2.0)
	var icon_rect := Rect2(sx + 2.0, sy + 2.0, SLOT_SIZE - 4.0, SLOT_SIZE - 4.0)
	if item_id == "axe":
		if ICON_AXE_TEX != null:
			draw_texture_rect(ICON_AXE_TEX, icon_rect, false)
		else:
			_draw_axe_icon(center)
	elif item_id == "scissors":
		if ICON_SCISSORS_TEX != null:
			draw_texture_rect(ICON_SCISSORS_TEX, icon_rect, false)
		else:
			_draw_scissors_icon(center)
	elif item_id == "scythe":
		if ICON_SCYTHE_TEX != null:
			draw_texture_rect(ICON_SCYTHE_TEX, icon_rect, false)
		else:
			_draw_scythe_icon(center)
	elif item_id == "raw_reed" or item_id == "clean_reed":
		for rx: float in [-5.0, 0.0, 5.0]:
			draw_line(center + Vector2(rx, 11.0), center + Vector2(rx, -11.0), Color(0.84, 0.72, 0.36), 3.0)
			if item_id == "raw_reed":
				draw_line(center + Vector2(rx, 2.0), center + Vector2(rx + 6.0, -6.0), Color(0.28, 0.72, 0.22), 2.0)
	elif item_id.begins_with("paint_"):
		if ICON_PAINTBRUSH_RED_TEX != null:
			draw_texture_rect(ICON_PAINTBRUSH_RED_TEX, icon_rect, false)
		else:
			var p_col: Color = item.get("color", Color.RED)
			_draw_paint_bucket_icon(center, p_col)
	elif item_id == "log" or item_id == "raw_log":
		_draw_log_icon(center)
	elif item_id == "peeled_log" or item_id == "clean_pole":
		_draw_peeled_log_icon(center)
	elif item_id == "plank":
		_draw_plank_icon(center)
	elif item_id == "raw_branch":
		_draw_log_icon(center)
		draw_circle(center + Vector2(6, -6), 4.5, Color(0.24, 0.74, 0.18))
	elif item_id == "red_pole":
		var p1 := center + Vector2(-11.0, 8.0)
		var p2 := center + Vector2(10.0, -7.0)
		draw_line(p1, p2, Color(0.32, 0.06, 0.06), 11.0, true)
		draw_line(p1, p2, Color(0.92, 0.16, 0.14), 7.5, true)
	elif item_id == "wool":
		for off: Vector2 in [Vector2(-6, 3), Vector2(6, 3), Vector2(-3, -5), Vector2(4, -4), Vector2(0, 4)]:
			draw_circle(center + off + Vector2(1, 1.5), 7.5, Color(0.68, 0.65, 0.58))
			draw_circle(center + off, 7.2, Color(0.98, 0.97, 0.94))
	elif item_id == "felt":
		draw_rect(Rect2(center.x - 14.0, center.y - 9.0, 28.0, 18.0), Color(0.97, 0.97, 0.98), true)
		draw_line(center + Vector2(-11.0, -4.0), center + Vector2(11.0, -4.0), Color(0.86, 0.88, 0.90), 1.5)
		draw_line(center + Vector2(-11.0, 3.0), center + Vector2(11.0, 3.0), Color(0.86, 0.88, 0.90), 1.5)
		draw_rect(Rect2(center.x - 14.0, center.y - 9.0, 28.0, 18.0), Color(0.45, 0.46, 0.50), false, 2.0)
	elif item_id == "patterned_felt":
		draw_rect(Rect2(center.x - 14.0, center.y - 9.0, 28.0, 18.0), Color(0.98, 0.98, 0.99), true)
		draw_rect(Rect2(center.x - 10.0, center.y - 4.0, 20.0, 8.0), Color(0.06, 0.07, 0.07), true)
		draw_circle(center, 3.2, Color(0.98, 0.98, 0.99))
		draw_rect(Rect2(center.x - 14.0, center.y - 9.0, 28.0, 18.0), Color(0.14, 0.15, 0.16), false, 2.0)
	elif item_id == "multicolor_felt":
		draw_rect(Rect2(center.x - 14.0, center.y - 9.0, 28.0, 18.0), Color(0.84, 0.16, 0.14), true)
		draw_rect(Rect2(center.x - 9.0, center.y - 5.0, 18.0, 10.0), Color(0.16, 0.42, 0.88), true)
		draw_circle(center, 4.0, Color(0.96, 0.78, 0.18))
		draw_rect(Rect2(center.x - 14.0, center.y - 9.0, 28.0, 18.0), Color(0.96, 0.82, 0.24), false, 2.0)
	else:
		var icon_col: Color = item.get("color", Color(0.85, 0.68, 0.28))
		draw_circle(center, 13.0, icon_col)
		draw_arc(center, 13.0, 0.0, TAU, 24, Color(1, 1, 1, 0.85), 1.5)
	
	var item_count: int = int(item.get("count", 1))
	if item_count >= 1 and font != null and not ["axe", "scissors", "scythe", "paint_red", "paint_black", "paint_yellow"].has(item_id):
		var c_str: String = "x" + str(item_count)
		var pill_r := Rect2(sx + 2.0, sy + SLOT_SIZE - 16.0, 24.0, 14.0)
		_draw_rounded_box(pill_r, Color(0.08, 0.09, 0.11, 0.92), 4.0, Color(0.88, 0.72, 0.26, 0.85), 1)
		var c_pos := Vector2(sx + 5.0, sy + SLOT_SIZE - 4.5)
		draw_string(font, c_pos, c_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.95, 0.68, 1.0))

func _draw() -> void:
	var total_w: float = BAR_W
	var total_h: float = BAR_H
	var bar_col := Color(0.145, 0.145, 0.145, 0.96)
	var slot_col := Color(0.082, 0.082, 0.082, 0.98)
	var font: Font = ThemeDB.fallback_font
	
	var anim_ease: float = 1.0 - pow(1.0 - clampf(_panel_anim_t, 0.0, 1.0), 3.0)
	var y_slide: float = (1.0 - anim_ease) * 28.0
	
	# 1. Dual Inventory View when Chest UI is open (toggled with F):
	#    Shows BOTH the Chest Inventory (top) AND the Player Inventory (middle) with smooth slide animation!
	if chest_ui_open:
		var chest_rect := Rect2(0.0, -398.0 + y_slide, total_w, 172.0)
		_draw_rounded_box(chest_rect, bar_col, 12.0, Color(0.88, 0.72, 0.36, 0.92), 2)
		if font != null:
			draw_string_outline(font, Vector2(24.0, -370.0 + y_slide), "СУНДУК  (нажми на предмет, чтобы забрать)", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0, 0, 0, 0.85))
			draw_string(font, Vector2(24.0, -370.0 + y_slide), "СУНДУК  (нажми на предмет, чтобы забрать)", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.94, 0.72, 1.0))
		for i: int in range(CHEST_SLOT_COUNT):
			var col_i: int = i % 6
			var row_i: int = int(floor(float(i) / 6.0))
			var cx: float = OUTER_PAD_X + float(col_i) * SLOT_STRIDE
			var cy: float = -356.0 + float(row_i) * 60.0 + y_slide
			_draw_rounded_box(Rect2(cx, cy, SLOT_SIZE, SLOT_SIZE), slot_col, 7.0, Color(0.42, 0.34, 0.18, 0.65), 1)
			_draw_slot_contents(cx, cy, chest_slots[i], font)
		
		var pinv_rect := Rect2(0.0, -206.0 + y_slide, total_w, 118.0)
		_draw_rounded_box(pinv_rect, bar_col, 12.0, Color(0.75, 0.68, 0.45, 0.85), 2)
		if font != null:
			draw_string_outline(font, Vector2(24.0, -178.0 + y_slide), "ИНВЕНТАРЬ ИГРОКА  (нажми на предмет, чтобы положить в сундук)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0, 0.85))
			draw_string(font, Vector2(24.0, -178.0 + y_slide), "ИНВЕНТАРЬ ИГРОКА  (нажми на предмет, чтобы положить в сундук)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.95, 0.95, 0.95, 1.0))
		for i: int in range(SLOT_COUNT):
			var px: float = OUTER_PAD_X + float(i) * SLOT_STRIDE
			var py: float = -152.0 + y_slide
			_draw_rounded_box(Rect2(px, py, SLOT_SIZE, SLOT_SIZE), slot_col, 7.0, Color(0.38, 0.38, 0.42, 0.65), 1)
			_draw_slot_contents(px, py, player_inv_slots[i], font)
	elif inventory_open:
		var inv_rect := Rect2(0.0, -206.0 + y_slide, total_w, 118.0)
		_draw_rounded_box(inv_rect, bar_col, 12.0, Color(0.88, 0.72, 0.36, 0.90), 2)
		if font != null:
			draw_string_outline(font, Vector2(24.0, -178.0 + y_slide), "ИНВЕНТАРЬ ИГРОКА  (клавиша I / Tab — закрыть, F — открыть с сундуком)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0, 0.85))
			draw_string(font, Vector2(24.0, -178.0 + y_slide), "ИНВЕНТАРЬ ИГРОКА  (клавиша I / Tab — закрыть, F — открыть с сундуком)", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.94, 0.72, 1.0))
		for i: int in range(SLOT_COUNT):
			var px2: float = OUTER_PAD_X + float(i) * SLOT_STRIDE
			var py2: float = -152.0 + y_slide
			_draw_rounded_box(Rect2(px2, py2, SLOT_SIZE, SLOT_SIZE), slot_col, 7.0, Color(0.45, 0.40, 0.25, 0.75), 1)
			_draw_slot_contents(px2, py2, player_inv_slots[i], font)
	
	# Active Selected Tool / Item Badge above the bottom hotbar
	if font != null and not chest_ui_open and not inventory_open and not upgrade_ui_open:
		var sel_it: Dictionary = get_selected_item()
		if not sel_it.is_empty():
			var sel_name: String = str(sel_it.get("name", ""))
			var badge_r := Rect2((total_w - 220.0) * 0.5, -34.0, 220.0, 26.0)
			_draw_rounded_box(badge_r, Color(0.10, 0.11, 0.13, 0.88), 7.0, Color(0.86, 0.70, 0.28, 0.85), 1)
			draw_string_outline(font, badge_r.position + Vector2(12.0, 18.0), sel_name, HORIZONTAL_ALIGNMENT_CENTER, 196.0, 14, 3, Color(0, 0, 0, 0.9))
			draw_string(font, badge_r.position + Vector2(12.0, 18.0), sel_name, HORIZONTAL_ALIGNMENT_CENTER, 196.0, 14, Color(1.0, 0.95, 0.76, 1.0))
	
	if upgrade_ui_open:
		var upg_rect := Rect2(0.0, -396.0, total_w, 256.0)
		_draw_rounded_box(upg_rect, Color(0.12, 0.13, 0.15, 0.97), 12.0, Color(0.96, 0.80, 0.22, 0.95), 2)
		if font != null:
			draw_string_outline(font, Vector2(22.0, -366.0), "СТОЛ УЛУЧШЕНИЯ ИНСТРУМЕНТОВ   (Монеты: %d)" % player_coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color(0, 0, 0, 0.9))
			draw_string(font, Vector2(22.0, -366.0), "СТОЛ УЛУЧШЕНИЯ ИНСТРУМЕНТОВ   (Монеты: %d)" % player_coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.92, 0.45, 1.0))
			
			var titles: Array[String] = [
				"1. Хватка (+вместимость рук) — Ур. %d" % grip_level,
				"2. Быстрота инструментов (топор/ножницы/коса) — Ур. %d" % tool_speed_level,
				"3. Быстрота изделий (кора/распил/войлок) — Ур. %d" % craft_speed_level,
			]
			var lvls: Array[int] = [grip_level, tool_speed_level, craft_speed_level]
			for u_i: int in range(3):
				var row_y: float = -346.0 + float(u_i) * 66.0
				_draw_rounded_box(Rect2(18.0, row_y, total_w - 36.0, 52.0), Color(0.07, 0.08, 0.09, 0.96), 8.0, Color(0.35, 0.36, 0.40, 0.8), 1)
				draw_string_outline(font, Vector2(30.0, row_y + 31.0), titles[u_i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0, 0, 0, 0.9))
				draw_string(font, Vector2(30.0, row_y + 31.0), titles[u_i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.96, 0.96, 0.98, 1.0))
				
				var cost: int = get_upgrade_cost(lvls[u_i])
				var can_buy: bool = (player_coins >= cost and lvls[u_i] < 5)
				var btn_r := Rect2(350.0, row_y + 4.0, 142.0, 44.0)
				var btn_col: Color = Color(0.20, 0.72, 0.24, 0.96) if can_buy else Color(0.28, 0.28, 0.30, 0.92)
				_draw_rounded_box(btn_r, btn_col, 7.0, Color(0.95, 0.95, 0.95, 0.9), 2)
				var b_txt: String = "МАКС." if lvls[u_i] >= 5 else ("Улучшить (%d)" % cost)
				draw_string_outline(font, Vector2(btn_r.position.x + 16.0, btn_r.position.y + 27.0), b_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 3, Color(0, 0, 0, 0.9))
				draw_string(font, Vector2(btn_r.position.x + 16.0, btn_r.position.y + 27.0), b_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 1))
	
	# 2. Main Bottom Hotbar Rounded Container
	_draw_rounded_box(Rect2(0.0, 0.0, total_w, total_h), bar_col, 10.0)
	
	# 3. Draw each of the 6 spaced dark rounded-square slots + icons + top-right slot numbers 1..6
	for i: int in range(SLOT_COUNT):
		var sx: float = OUTER_PAD_X + float(i) * SLOT_STRIDE
		var sy: float = OUTER_PAD_Y
		var s_rect := Rect2(sx, sy, SLOT_SIZE, SLOT_SIZE)
		
		var is_sel: bool = (i == selected_slot)
		var b_col: Color = Color(0.85, 0.85, 0.85, 0.92) if is_sel else Color(0, 0, 0, 0)
		var b_w: int = 2 if is_sel else 0
		_draw_rounded_box(s_rect, slot_col, 7.0, b_col, b_w)
		
		_draw_slot_contents(sx, sy, slots_data[i], font)
		
		# Draw bold white slot number ("1" .. "6") at the top-right corner of the slot (matching photo!)
		if font != null:
			var num_str: String = str(i + 1)
			var num_pos := Vector2(sx + SLOT_SIZE - 9.5, sy + 11.5)
			for ox: float in [-0.5, 0.0, 0.5]:
				draw_string(font, num_pos + Vector2(ox, 0.0), num_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.98))
	
	# 4. Take button visibility is managed on take_button child node
	if take_button != null:
		take_button.visible = hover_log_prompt and not chest_ui_open and not upgrade_ui_open
	
	# 4b. Top-Right Coin Counter Badge (Монеты за рубку деревьев и стрижку овец)
	if font != null:
		var vp_size: Vector2 = get_viewport_rect().size
		var coin_box_pos := -global_position + Vector2(vp_size.x - 185.0, 20.0)
		var coin_rect := Rect2(coin_box_pos, Vector2(162.0, 42.0))
		_draw_rounded_box(coin_rect, Color(0.11, 0.12, 0.14, 0.94), 10.0, Color(0.96, 0.80, 0.20, 0.95), 2)
		var cc := coin_box_pos + Vector2(24.0, 21.0)
		draw_circle(cc, 12.0, Color(0.98, 0.80, 0.14))
		draw_arc(cc, 12.0, 0.0, TAU, 20, Color(0.55, 0.38, 0.04), 2.0)
		draw_arc(cc, 8.5, 0.0, TAU, 16, Color(1.0, 0.94, 0.55), 1.5)
		var c_txt: String = "Монеты: %d" % player_coins
		draw_string_outline(font, coin_box_pos + Vector2(44.0, 27.0), c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color(0, 0, 0, 0.92))
		draw_string(font, coin_box_pos + Vector2(44.0, 27.0), c_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.94, 0.52, 1.0))
		
		# Time of Day & Weather Badge right below the Coin Counter
		var tod_pos := coin_box_pos + Vector2(-58.0, 50.0)
		var tod_rect := Rect2(tod_pos, Vector2(220.0, 34.0))
		_draw_rounded_box(tod_rect, Color(0.10, 0.11, 0.14, 0.90), 8.0, Color(0.55, 0.72, 0.92, 0.85), 1)
		draw_string_outline(font, tod_pos + Vector2(14.0, 22.0), time_of_day_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 3, Color(0, 0, 0, 0.9))
		draw_string(font, tod_pos + Vector2(14.0, 22.0), time_of_day_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.90, 0.96, 1.0, 1.0))
	
	# 5. Draw Top-Left Tree Health HUD (5 hearts + tree icon badge + green health bar)
	if tree_hud_timer > 0.0:
		var hud_origin := -global_position + Vector2(22.0, 22.0)
		_draw_tree_health_hud(hud_origin)
	
	# 6. Draw 5-second Bark Stripping Timer HUD when the sawmill is processing a log
	if mill_timer_left > 0.0 and font != null:
		var m_rect := Rect2((total_w - 280.0) * 0.5, -195.0, 280.0, 52.0)
		_draw_rounded_box(m_rect, Color(0.12, 0.12, 0.12, 0.94), 9.0, Color(0.95, 0.76, 0.14, 0.95), 2)
		var pct: float = clampf(1.0 - (mill_timer_left / mill_timer_total), 0.0, 1.0)
		var bar_bg := Rect2(m_rect.position.x + 14.0, m_rect.position.y + 30.0, m_rect.size.x - 28.0, 13.0)
		_draw_rounded_box(bar_bg, Color(0.06, 0.06, 0.06, 0.98), 5.0)
		if pct > 0.02:
			var fill_r := Rect2(bar_bg.position.x, bar_bg.position.y, bar_bg.size.x * pct, bar_bg.size.y)
			_draw_rounded_box(fill_r, Color(0.96, 0.78, 0.14, 1.0), 5.0)
		var q_suffix: String = (" (в очереди: " + str(mill_queue_count) + ")") if mill_queue_count > 0 else ""
		var t_str: String = "%s: %.1f с%s" % [mill_timer_label_prefix, mill_timer_left, q_suffix]
		draw_string(font, m_rect.position + Vector2(16.0, 22.0), t_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 0.96, 0.84, 1.0))

func _draw_tree_health_hud(origin: Vector2) -> void:
	# Row 1: 5 Hearts (scaled to active_tree_max_hp so 10 hits = 5 hearts)
	var heart_count: int = 5
	var filled_hearts: int = int(ceil(float(active_tree_hp) / float(max(1, active_tree_max_hp)) * float(heart_count)))
	for i: int in range(heart_count):
		var hc := origin + Vector2(18.0 + float(i) * 38.0, 16.0)
		var is_filled: bool = (i < filled_hearts)
		_draw_heart_icon(hc, 15.0, is_filled)
	
	# Row 2: Green Tree Badge + Rounded Health Bar below the hearts
	var bar_y: float = origin.y + 54.0
	var badge_center := Vector2(origin.x + 20.0, bar_y)
	var bar_x: float = badge_center.x + 12.0
	var bar_w: float = 158.0
	var bar_h: float = 22.0
	var bar_rect := Rect2(bar_x, bar_y - bar_h * 0.5, bar_w, bar_h)
	
	# Bar outer dark border & rounded caps
	draw_rect(Rect2(bar_rect.position - Vector2(2, 2), bar_rect.size + Vector2(4, 4)), Color(0.08, 0.09, 0.08, 0.94), true)
	draw_circle(Vector2(bar_x + bar_w, bar_y), bar_h * 0.5 + 2.0, Color(0.08, 0.09, 0.08, 0.94))
	draw_rect(bar_rect, Color(0.16, 0.18, 0.16, 0.92), true)
	draw_circle(Vector2(bar_x + bar_w, bar_y), bar_h * 0.5, Color(0.16, 0.18, 0.16, 0.92))
	
	# Bright green fill inside the bar
	var ratio: float = clampf(float(active_tree_hp) / float(active_tree_max_hp), 0.0, 1.0)
	if ratio > 0.0:
		var fill_w: float = (bar_w - 4.0) * ratio
		var fill_h: float = bar_h - 6.0
		var fill_rect := Rect2(bar_x + 4.0, bar_y - fill_h * 0.5, fill_w, fill_h)
		draw_rect(fill_rect, Color(0.20, 0.88, 0.18, 1.0), true)
		draw_circle(Vector2(bar_x + 4.0 + fill_w, bar_y), fill_h * 0.5, Color(0.20, 0.88, 0.18, 1.0))
		# Glossy top highlight on green bar
		draw_rect(Rect2(bar_x + 4.0, bar_y - fill_h * 0.5 + 1.5, fill_w, fill_h * 0.35), Color(0.52, 0.98, 0.46, 0.85), true)
	
	# Circular Tree Badge on the left of the bar
	draw_circle(badge_center, 20.0, Color(0.08, 0.09, 0.08, 0.96))
	draw_circle(badge_center, 17.5, Color(0.16, 0.19, 0.16, 0.95))
	# Mini tree trunk
	draw_rect(Rect2(badge_center.x - 2.5, badge_center.y + 4.0, 5.0, 8.0), Color(0.55, 0.35, 0.16), true)
	# Mini tree green foliage tiers
	draw_circle(badge_center + Vector2(0, 1.0), 8.5, Color(0.18, 0.76, 0.18))
	draw_circle(badge_center + Vector2(-4.5, 2.5), 6.0, Color(0.20, 0.82, 0.20))
	draw_circle(badge_center + Vector2(4.5, 2.5), 6.0, Color(0.20, 0.82, 0.20))
	draw_circle(badge_center + Vector2(0, -5.0), 6.8, Color(0.26, 0.90, 0.24))

func _draw_heart_icon(c: Vector2, r: float, filled: bool) -> void:
	var pts := PackedVector2Array()
	var steps: int = 28
	for i: int in range(steps):
		var a: float = float(i) * TAU / float(steps)
		var hx: float = 16.0 * pow(sin(a), 3.0)
		var hy: float = -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
		pts.append(c + Vector2(hx, hy) * (r / 16.0))
	
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	
	var fill_col: Color = Color(0.95, 0.18, 0.20, 1.0) if filled else Color(0.15, 0.14, 0.14, 0.88)
	draw_colored_polygon(pts, fill_col)
	draw_polyline(closed, Color(0.08, 0.06, 0.06, 0.96), 2.2, true)
	if filled:
		draw_circle(c + Vector2(-r * 0.32, -r * 0.22), r * 0.18, Color(1.0, 0.62, 0.62, 0.85))

func _draw_log_icon(c: Vector2) -> void:
	# Diagonal wooden log cylinder icon (with dark bark)
	var p1 := c + Vector2(-10.0, 7.0)
	var p2 := c + Vector2(9.0, -6.0)
	draw_line(p1, p2, Color(0.18, 0.10, 0.04), 16.0, true)
	draw_line(p1, p2, Color(0.46, 0.28, 0.14), 12.5, true)
	draw_line(p1 + Vector2(-1.0, -2.5), p2 + Vector2(-1.0, -2.5), Color(0.58, 0.36, 0.18), 3.0, true)
	# Cut wood cross-section ring at front-left end
	draw_circle(p1, 6.8, Color(0.22, 0.12, 0.05))
	draw_circle(p1, 5.4, Color(0.88, 0.72, 0.46))
	draw_arc(p1, 3.0, 0.0, TAU, 14, Color(0.68, 0.50, 0.28), 1.2)

func _draw_peeled_log_icon(c: Vector2) -> void:
	# Smooth peeled light-wood cylinder icon
	var p1 := c + Vector2(-10.0, 7.0)
	var p2 := c + Vector2(9.0, -6.0)
	draw_line(p1, p2, Color(0.38, 0.25, 0.12), 16.0, true)
	draw_line(p1, p2, Color(0.92, 0.76, 0.48), 12.5, true)
	draw_line(p1 + Vector2(-1.0, -2.5), p2 + Vector2(-1.0, -2.5), Color(0.98, 0.86, 0.62), 3.0, true)
	draw_circle(p1, 6.6, Color(0.42, 0.28, 0.14))
	draw_circle(p1, 5.2, Color(0.96, 0.84, 0.58))

func _draw_plank_icon(c: Vector2) -> void:
	# Rectangular sawn floor beam/plank icon
	var pts := PackedVector2Array([
		c + Vector2(-13.0, 4.0),
		c + Vector2(7.0, -10.0),
		c + Vector2(14.0, -4.0),
		c + Vector2(-6.0, 10.0),
	])
	draw_colored_polygon(pts, Color(0.94, 0.78, 0.48))
	var closed := PackedVector2Array(pts)
	closed.append(pts[0])
	draw_polyline(closed, Color(0.36, 0.22, 0.10), 2.0, true)

func _draw_axe_icon(c: Vector2) -> void:
	var wood_outline := Color(0.34, 0.20, 0.09)
	var wood_fill := Color(0.72, 0.47, 0.24)
	var wood_light := Color(0.86, 0.63, 0.35)
	var steel_outline := Color(0.26, 0.31, 0.36)
	var steel_fill := Color(0.72, 0.77, 0.82)
	var steel_light := Color(0.88, 0.92, 0.96)
	var steel_dark := Color(0.55, 0.61, 0.68)
	
	# Straight wooden handle (bottom-left to top-right)
	draw_line(c + Vector2(-11, 13), c + Vector2(2.5, -2), wood_outline, 7.5, true)
	draw_line(c + Vector2(-11, 13), c + Vector2(2.5, -2), wood_fill, 5.0, true)
	draw_line(c + Vector2(-10.5, 12), c + Vector2(1.5, -2), wood_light, 1.6, true)
	
	# Axe head: simple wedge with the blade to the upper-left
	var head := PackedVector2Array([
		c + Vector2(-9.5, -3.5),
		c + Vector2(-8.0, -10.0),
		c + Vector2(-2.0, -12.5),
		c + Vector2(6.5, -10.5),
		c + Vector2(7.5, -2.0),
		c + Vector2(1.0, 1.5),
		c + Vector2(-4.0, 1.0),
	])
	draw_colored_polygon(head, steel_fill)
	var head_closed := PackedVector2Array(head)
	head_closed.append(head[0])
	draw_polyline(head_closed, steel_outline, 1.6, true)
	
	# Lit top facet and lower shadow for a chunky low-poly look
	draw_line(c + Vector2(-8.0, -10.0), c + Vector2(6.5, -10.5), steel_light, 2.2, true)
	draw_line(c + Vector2(-4.0, 0.6), c + Vector2(6.6, -2.2), steel_dark, 2.0, true)
	
	# Bright bevel along the cutting edge
	var bevel := PackedVector2Array([
		c + Vector2(-9.5, -3.5),
		c + Vector2(-8.0, -10.0),
		c + Vector2(-5.0, -10.6),
		c + Vector2(-5.8, -4.2),
	])
	draw_colored_polygon(bevel, steel_light)

func _draw_scythe_icon(c: Vector2) -> void:
	# Long wooden handle from bottom-left to top-right
	draw_line(c + Vector2(-11.0, 13.0), c + Vector2(6.0, -9.0), Color(0.32, 0.19, 0.08), 6.5, true)
	draw_line(c + Vector2(-11.0, 13.0), c + Vector2(6.0, -9.0), Color(0.74, 0.49, 0.25), 4.2, true)
	# Curved silver scythe blade sweeping left from the top of the handle
	var blade := PackedVector2Array([
		c + Vector2(7.0, -8.5),
		c + Vector2(-4.0, -13.0),
		c + Vector2(-15.0, -7.0),
		c + Vector2(-12.0, -3.5),
		c + Vector2(-2.0, -7.5),
		c + Vector2(5.0, -5.0),
	])
	draw_colored_polygon(blade, Color(0.84, 0.88, 0.94))
	var closed := PackedVector2Array(blade)
	closed.append(blade[0])
	draw_polyline(closed, Color(0.24, 0.28, 0.34), 1.6, true)

func _draw_scissors_icon(c: Vector2) -> void:
	# Two crossed silver steel blades pointing up-right
	draw_line(c + Vector2(-5, 4), c + Vector2(13, -13), Color(0.20, 0.22, 0.26), 5.0)
	draw_line(c + Vector2(-5, 4), c + Vector2(13, -13), Color(0.84, 0.88, 0.94), 3.0)
	
	draw_line(c + Vector2(4, -5), c + Vector2(13, 11), Color(0.20, 0.22, 0.26), 5.0)
	draw_line(c + Vector2(-4, 5), c + Vector2(13, -5), Color(0.20, 0.22, 0.26), 5.0)
	draw_line(c + Vector2(-4, 5), c + Vector2(13, -5), Color(0.78, 0.82, 0.88), 3.0)
	
	# Pivot screw
	draw_circle(c + Vector2(1, -1), 2.8, Color(0.90, 0.72, 0.22))
	
	# Two finger loop handles at bottom-left
	var ring1 := c + Vector2(-10, 4)
	var ring2 := c + Vector2(-4, 11)
	draw_arc(ring1, 5.5, 0.0, TAU, 18, Color(0.15, 0.16, 0.20), 3.5)
	draw_arc(ring1, 5.5, 0.0, TAU, 18, Color(0.55, 0.60, 0.68), 2.0)
	draw_arc(ring2, 5.5, 0.0, TAU, 18, Color(0.15, 0.16, 0.20), 3.5)
	draw_arc(ring2, 5.5, 0.0, TAU, 18, Color(0.55, 0.60, 0.68), 2.0)

func _draw_paint_bucket_icon(c: Vector2, paint_col: Color) -> void:
	# Wire handle arc above bucket
	draw_arc(c + Vector2(0, -6), 11.0, PI, TAU, 16, Color(0.78, 0.80, 0.84), 1.8)
	
	# Bucket metallic body
	var rect_body := Rect2(c.x - 11.0, c.y - 7.0, 22.0, 21.0)
	draw_rect(Rect2(rect_body.position - Vector2(1.5, 1.5), rect_body.size + Vector2(3.0, 3.0)), Color(0.12, 0.13, 0.14), true)
	draw_rect(rect_body, Color(0.76, 0.79, 0.83), true)
	# Left metallic highlight
	draw_rect(Rect2(c.x - 9.0, c.y - 6.0, 4.0, 19.0), Color(0.90, 0.92, 0.95), true)
	
	# Colored paint band & overflowing paint top + drip
	draw_rect(Rect2(c.x - 11.0, c.y - 7.0, 22.0, 6.0), paint_col, true)
	draw_rect(Rect2(c.x - 11.0, c.y + 1.0, 22.0, 8.0), paint_col, true)
	# Paint drip down the side
	draw_line(c + Vector2(4, -2), c + Vector2(4, 7), paint_col, 3.5)
	draw_circle(c + Vector2(4, 7), 2.2, paint_col)
	# Top highlight on paint rim
	draw_line(c + Vector2(-9, -6), c + Vector2(9, -6), paint_col.lightened(0.35), 2.0)

class_name PeelMinigameUI
extends Control

var selected_chisel: int = 0
var peeled_percent: int = 0
var is_sawing_mode: bool = false
var is_tunduk_mode: bool = false
var current_saw_line: int = 1
var total_saw_lines: int = 5

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

func _draw() -> void:
	# All buttons (Choose, 3 tool cards, Reset, next) removed!
	var vp_size: Vector2 = get_viewport_rect().size
	var cx: float = vp_size.x * 0.5
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	
	var lv_text: String = "Очистка коры: %d%%" % peeled_percent
	if is_tunduk_mode:
		lv_text = "Сгибание тундука по кругу: %d%%" % peeled_percent
	elif is_sawing_mode:
		if current_saw_line <= 4:
			lv_text = "Распил края (1/4): сторона %d/4 — %d%%" % [current_saw_line, peeled_percent]
		else:
			lv_text = "Распил по центру бруса: %d%%" % peeled_percent
	var lv_size: Vector2 = font.get_string_size(lv_text, HORIZONTAL_ALIGNMENT_CENTER, -1, 30)
	var lv_pos := Vector2(cx - lv_size.x * 0.5, 58.0)
	draw_string_outline(font, lv_pos, lv_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 6, Color(0, 0, 0, 0.55))
	draw_string(font, lv_pos, lv_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, 1))

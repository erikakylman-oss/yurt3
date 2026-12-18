class_name SignboardCanvas
extends Control

const BOARD_W: float = 900.0
const BOARD_H: float = 940.0

func _ready() -> void:
	custom_minimum_size = Vector2(BOARD_W, BOARD_H)
	size = Vector2(BOARD_W, BOARD_H)
	queue_redraw()

func _draw() -> void:
	var bg_light := Color(0.96, 0.84, 0.67)
	var bg_border := Color(0.84, 0.67, 0.46)
	var seam_col := Color(0.68, 0.49, 0.30, 0.85)
	var dark_brown := Color(0.24, 0.13, 0.06)
	var cream_text := Color(0.97, 0.88, 0.72)
	
	# 1. Warm wooden parchment board background & subtle frame
	draw_rect(Rect2(0, 0, BOARD_W, BOARD_H), bg_border, true)
	draw_rect(Rect2(14, 14, BOARD_W - 28, BOARD_H - 28), bg_light, true)
	draw_rect(Rect2(14, 14, BOARD_W - 28, BOARD_H - 28), seam_col, false, 4.0)
	
	# Horizontal plank divider seams (matching the 4 sections in the photo)
	var y_div1: float = 195.0
	var y_div2: float = 440.0
	var y_div3: float = 685.0
	for dy: float in [y_div1, y_div2, y_div3]:
		draw_line(Vector2(16, dy), Vector2(BOARD_W - 16, dy), seam_col, 3.5)
		draw_line(Vector2(16, dy + 3), Vector2(BOARD_W - 16, dy + 3), Color(0.99, 0.90, 0.76, 0.7), 2.0)
	
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	
	# =========================================================================
	# HEADER: Small Yurt (left) | "Боз үй / кантип жасалат?" (center) | Ornament (right)
	# =========================================================================
	_draw_yurt_illustration(Vector2(138, 118), 0.95, false)
	
	_draw_bold_centered_text(font, "Боз үй", Vector2(BOARD_W * 0.5 + 10.0, 98.0), 68, dark_brown)
	_draw_bold_centered_text(font, "кантип жасалат?", Vector2(BOARD_W * 0.5 + 10.0, 158.0), 38, dark_brown)
	
	_draw_kyrgyz_ornament(Vector2(768, 108), 46.0, dark_brown)
	
	# =========================================================================
	# SECTION 1: Trees -> Logs -> Cut Planks -> Painted Wood + Red Paint Bucket
	# =========================================================================
	_draw_step_badge(font, "1", Vector2(86, 256), 36.0, dark_brown, cream_text)
	_draw_bold_left_text(font, "Жетиштүү дарак кыйып ал,", Vector2(142, 246), 31, dark_brown)
	_draw_bold_left_text(font, "жыгачтарды кесип, боё.", Vector2(142, 286), 31, dark_brown)
	
	var row1_y: float = 368.0
	_draw_three_pines(Vector2(148, row1_y))
	_draw_arrow(Vector2(252, row1_y), Vector2(288, row1_y), dark_brown)
	_draw_logs_bundle(Vector2(368, row1_y + 4))
	_draw_arrow(Vector2(450, row1_y), Vector2(486, row1_y), dark_brown)
	_draw_planks_bundle(Vector2(562, row1_y + 4))
	_draw_arrow(Vector2(634, row1_y), Vector2(666, row1_y), dark_brown)
	_draw_painted_beams(Vector2(732, row1_y + 6))
	_draw_paint_can_with_brush(Vector2(822, row1_y + 4), Color(0.90, 0.16, 0.16))
	
	# =========================================================================
	# SECTION 2: Sheep -> White Wool -> Colored Wool + Paint Buckets
	# =========================================================================
	_draw_step_badge(font, "2", Vector2(86, 502), 36.0, dark_brown, cream_text)
	_draw_bold_left_text(font, "Койлорду кыркып,", Vector2(142, 492), 31, dark_brown)
	_draw_bold_left_text(font, "жүндү чогултуп, боё.", Vector2(142, 532), 31, dark_brown)
	
	var row2_y: float = 612.0
	_draw_sheep_icon(Vector2(175, row2_y))
	_draw_arrow(Vector2(285, row2_y), Vector2(328, row2_y), dark_brown)
	_draw_wool_pile(Vector2(412, row2_y + 6), false)
	_draw_arrow(Vector2(495, row2_y), Vector2(538, row2_y), dark_brown)
	_draw_wool_pile(Vector2(620, row2_y + 6), true)
	_draw_plus_sign(Vector2(698, row2_y), 11.0, dark_brown)
	_draw_multi_paint_cans(Vector2(776, row2_y + 4))
	
	# =========================================================================
	# SECTION 3: Painted Wood + Colored Wool -> Shining Yurt (Боз үй)
	# =========================================================================
	_draw_step_badge(font, "3", Vector2(86, 748), 36.0, dark_brown, cream_text)
	_draw_bold_left_text(font, "Жыгач менен жүндү", Vector2(142, 738), 31, dark_brown)
	_draw_bold_left_text(font, "бириктирип, боз үйдү куру.", Vector2(142, 778), 31, dark_brown)
	
	var row3_y: float = 858.0
	_draw_painted_beams(Vector2(190, row3_y + 4))
	_draw_plus_sign(Vector2(292, row3_y), 15.0, dark_brown)
	_draw_wool_pile(Vector2(395, row3_y + 6), true)
	_draw_arrow(Vector2(500, row3_y), Vector2(552, row3_y), dark_brown)
	_draw_yurt_illustration(Vector2(705, row3_y + 12), 1.35, true)

func _draw_bold_centered_text(font: Font, text: String, center_pos: Vector2, fsize: int, col: Color) -> void:
	var tsize: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
	var base := Vector2(center_pos.x - tsize.x * 0.5, center_pos.y)
	for ox: float in [-1.2, 0.0, 1.2]:
		for oy: float in [-0.8, 0.8]:
			draw_string(font, base + Vector2(ox, oy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)

func _draw_bold_left_text(font: Font, text: String, pos: Vector2, fsize: int, col: Color) -> void:
	for ox: float in [-0.9, 0.0, 0.9]:
		for oy: float in [-0.6, 0.6]:
			draw_string(font, pos + Vector2(ox, oy), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, col)

func _draw_step_badge(font: Font, num_str: String, c: Vector2, r: float, bg_col: Color, fg_col: Color) -> void:
	draw_circle(c, r, bg_col)
	var tsize: Vector2 = font.get_string_size(num_str, HORIZONTAL_ALIGNMENT_CENTER, -1, 44)
	var tpos := Vector2(c.x - tsize.x * 0.5, c.y + 15.0)
	_draw_bold_left_text(font, num_str, tpos, 44, fg_col)

func _draw_arrow(p1: Vector2, p2: Vector2, col: Color) -> void:
	draw_line(p1, p2, col, 5.5, true)
	var dir: Vector2 = (p2 - p1).normalized()
	var nrm := Vector2(-dir.y, dir.x)
	var head := PackedVector2Array([
		p2 + dir * 4.0,
		p2 - dir * 13.0 + nrm * 10.0,
		p2 - dir * 13.0 - nrm * 10.0
	])
	draw_colored_polygon(head, col)

func _draw_plus_sign(c: Vector2, r: float, col: Color) -> void:
	draw_line(c - Vector2(r, 0), c + Vector2(r, 0), col, 5.5, true)
	draw_line(c - Vector2(0, r), c + Vector2(0, r), col, 5.5, true)

func _draw_kyrgyz_ornament(c: Vector2, r: float, col: Color) -> void:
	# Diamond frame + 4 ram-horn scrolls
	draw_line(c + Vector2(0, -r), c + Vector2(0, r), col, 5.0)
	draw_line(c + Vector2(-r, 0), c + Vector2(r, 0), col, 5.0)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			draw_arc(c + Vector2(sx * r * 0.42, sy * r * 0.42), r * 0.28, 0.0, TAU * 0.85, 16, col, 4.5)
	draw_circle(c, 7.0, col)
	for pt: Vector2 in [Vector2(0, -r), Vector2(0, r), Vector2(-r, 0), Vector2(r, 0)]:
		draw_circle(c + pt, 6.5, col)

func _draw_three_pines(c: Vector2) -> void:
	var offsets: Array[Vector2] = [Vector2(-46, 6), Vector2(0, -2), Vector2(46, 6)]
	for off: Vector2 in offsets:
		var tc: Vector2 = c + off
		# Trunk
		draw_rect(Rect2(tc.x - 6, tc.y + 18, 12, 22), Color(0.20, 0.10, 0.04), true)
		draw_rect(Rect2(tc.x - 4, tc.y + 18, 8, 20), Color(0.55, 0.34, 0.16), true)
		# 3 layered green pine triangles
		for tier: int in range(3):
			var ty: float = tc.y + 18.0 - float(tier) * 16.0
			var tw: float = 30.0 - float(tier) * 5.0
			var th: float = 28.0
			var tri := PackedVector2Array([
				Vector2(tc.x, ty - th),
				Vector2(tc.x - tw, ty + 4.0),
				Vector2(tc.x + tw, ty + 4.0)
			])
			draw_colored_polygon(tri, Color(0.22, 0.68 + tier * 0.06, 0.18))
			var closed := PackedVector2Array(tri)
			closed.append(tri[0])
			draw_polyline(closed, Color(0.14, 0.28, 0.10), 2.5, true)

func _draw_logs_bundle(c: Vector2) -> void:
	var offsets: Array[Vector2] = [Vector2(-18, 12), Vector2(18, 12), Vector2(0, -10)]
	for off: Vector2 in offsets:
		var lc: Vector2 = c + off
		var p1 := lc + Vector2(-22, 10)
		var p2 := lc + Vector2(22, -12)
		draw_line(p1, p2, Color(0.20, 0.10, 0.04), 22.0, true)
		draw_line(p1, p2, Color(0.56, 0.34, 0.16), 17.0, true)
		draw_circle(p1, 9.5, Color(0.22, 0.12, 0.05))
		draw_circle(p1, 7.5, Color(0.86, 0.68, 0.42))

func _draw_planks_bundle(c: Vector2) -> void:
	var offsets: Array[Vector2] = [Vector2(-16, 12), Vector2(18, 12), Vector2(0, -10)]
	for off: Vector2 in offsets:
		var pc: Vector2 = c + off
		var p1 := pc + Vector2(-22, 10)
		var p2 := pc + Vector2(22, -12)
		draw_line(p1, p2, Color(0.24, 0.14, 0.06), 18.0, true)
		draw_line(p1, p2, Color(0.86, 0.64, 0.36), 13.5, true)

func _draw_painted_beams(c: Vector2) -> void:
	var beams: Array[Dictionary] = [
		{"off": Vector2(-18, -8), "col": Color(0.88, 0.18, 0.18)},
		{"off": Vector2(-2, 6), "col": Color(0.16, 0.52, 0.86)},
		{"off": Vector2(18, 14), "col": Color(0.95, 0.76, 0.14)},
	]
	for b: Dictionary in beams:
		var bc: Vector2 = c + (b["off"] as Vector2)
		var col: Color = b["col"]
		var p1 := bc + Vector2(-24, 12)
		var p2 := bc + Vector2(24, -14)
		draw_line(p1, p2, Color(0.18, 0.10, 0.05), 18.0, true)
		draw_line(p1, p2, col, 13.5, true)

func _draw_paint_can_with_brush(c: Vector2, paint_col: Color) -> void:
	var r := Rect2(c.x - 16, c.y - 18, 32, 36)
	draw_rect(Rect2(r.position - Vector2(2, 2), r.size + Vector2(4, 4)), Color(0.16, 0.12, 0.10), true)
	draw_rect(r, Color(0.82, 0.84, 0.86), true)
	draw_rect(Rect2(c.x - 16, c.y - 18, 32, 10), paint_col, true)
	# Brush beside the can
	draw_line(c + Vector2(12, 24), c + Vector2(26, -2), Color(0.62, 0.38, 0.18), 5.0, true)
	draw_circle(c + Vector2(10, 26), 6.0, paint_col)

func _draw_sheep_icon(c: Vector2) -> void:
	# Legs
	for lx: float in [-26.0, -12.0, 14.0, 26.0]:
		draw_line(c + Vector2(lx, 14), c + Vector2(lx, 34), Color(0.24, 0.15, 0.08), 6.0, true)
		draw_line(c + Vector2(lx, 14), c + Vector2(lx, 32), Color(0.72, 0.56, 0.38), 3.5, true)
	# Fluffy wool body puffs
	var puffs: Array[Vector2] = [
		Vector2(-28, 0), Vector2(-10, -8), Vector2(12, -8), Vector2(26, 2),
		Vector2(-18, 10), Vector2(4, 12), Vector2(20, 10), Vector2(-4, 0)
	]
	for pf: Vector2 in puffs:
		draw_circle(c + pf, 18.0, Color(0.24, 0.16, 0.10))
	for pf: Vector2 in puffs:
		draw_circle(c + pf, 15.5, Color(0.96, 0.93, 0.86))
	# Sheep head on the right
	var hc := c + Vector2(38, -4)
	draw_circle(hc, 13.0, Color(0.24, 0.16, 0.10))
	draw_circle(hc, 10.5, Color(0.86, 0.72, 0.54))
	draw_circle(hc + Vector2(4, -2), 2.2, Color(0.12, 0.08, 0.05))

func _draw_wool_pile(c: Vector2, colored: bool) -> void:
	var balls: Array[Dictionary] = [
		{"off": Vector2(-22, 8), "r": 16.0, "col": Color(0.18, 0.58, 0.92) if colored else Color(0.95, 0.92, 0.86)},
		{"off": Vector2(20, 8), "r": 16.0, "col": Color(0.96, 0.76, 0.12) if colored else Color(0.93, 0.90, 0.84)},
		{"off": Vector2(0, -10), "r": 17.0, "col": Color(0.90, 0.18, 0.20) if colored else Color(0.97, 0.95, 0.90)},
		{"off": Vector2(0, 12), "r": 15.0, "col": Color(0.20, 0.54, 0.88) if colored else Color(0.96, 0.93, 0.88)},
	]
	for b: Dictionary in balls:
		var bc: Vector2 = c + (b["off"] as Vector2)
		var r: float = float(b["r"])
		draw_circle(bc, r + 2.5, Color(0.22, 0.14, 0.08))
		draw_circle(bc, r, b["col"] as Color)

func _draw_multi_paint_cans(c: Vector2) -> void:
	var cans: Array[Dictionary] = [
		{"off": Vector2(-16, -8), "col": Color(0.90, 0.18, 0.18)},
		{"off": Vector2(14, -8), "col": Color(0.18, 0.56, 0.90)},
		{"off": Vector2(-2, 12), "col": Color(0.95, 0.78, 0.14)},
	]
	for cn: Dictionary in cans:
		var cc: Vector2 = c + (cn["off"] as Vector2)
		var r := Rect2(cc.x - 12, cc.y - 12, 24, 26)
		draw_rect(Rect2(r.position - Vector2(2, 2), r.size + Vector2(4, 4)), Color(0.16, 0.12, 0.08), true)
		draw_rect(r, Color(0.82, 0.84, 0.86), true)
		draw_rect(Rect2(cc.x - 12, cc.y - 12, 24, 8), cn["col"] as Color, true)

func _draw_yurt_illustration(c: Vector2, sc: float, with_rays: bool) -> void:
	var dark := Color(0.24, 0.13, 0.06)
	var cream := Color(0.96, 0.91, 0.80)
	var wood := Color(0.65, 0.38, 0.18)
	
	if with_rays:
		for i: int in range(9):
			var ang: float = lerpf(-PI * 0.88, -PI * 0.12, float(i) / 8.0)
			var r1: Vector2 = c + Vector2(0, -10 * sc) + Vector2(cos(ang), sin(ang)) * (52.0 * sc)
			var r2: Vector2 = c + Vector2(0, -10 * sc) + Vector2(cos(ang), sin(ang)) * (64.0 * sc)
			draw_line(r1, r2, Color(0.95, 0.68, 0.14), 3.0, true)
	
	# Dome roof triangle/curve
	var w: float = 42.0 * sc
	var wall_top_y: float = c.y - 6.0 * sc
	var wall_bot_y: float = c.y + 26.0 * sc
	var dome_top_y: float = c.y - 30.0 * sc
	
	# Shanyrak crown at top
	draw_rect(Rect2(c.x - 12 * sc, dome_top_y - 6 * sc, 24 * sc, 7 * sc), wood, true)
	draw_rect(Rect2(c.x - 12 * sc, dome_top_y - 6 * sc, 24 * sc, 7 * sc), dark, false, 2.0)
	
	var dome_pts := PackedVector2Array([
		Vector2(c.x - w, wall_top_y),
		Vector2(c.x - 14 * sc, dome_top_y),
		Vector2(c.x + 14 * sc, dome_top_y),
		Vector2(c.x + w, wall_top_y)
	])
	draw_colored_polygon(dome_pts, cream)
	var dome_closed := PackedVector2Array(dome_pts)
	dome_closed.append(dome_pts[0])
	draw_polyline(dome_closed, dark, 2.5, true)
	
	# Wall cylinder rect
	var wall_rect := Rect2(c.x - w, wall_top_y, w * 2.0, wall_bot_y - wall_top_y)
	draw_rect(wall_rect, cream, true)
	draw_rect(wall_rect, dark, false, 2.5)
	# Upper ornament band
	draw_rect(Rect2(c.x - w, wall_top_y, w * 2.0, 6.0 * sc), wood, true)
	draw_rect(Rect2(c.x - w, wall_top_y, w * 2.0, 6.0 * sc), dark, false, 2.0)
	# Wooden door in center
	draw_rect(Rect2(c.x - 9 * sc, wall_top_y + 6 * sc, 18 * sc, wall_bot_y - wall_top_y - 6 * sc), wood, true)
	draw_rect(Rect2(c.x - 9 * sc, wall_top_y + 6 * sc, 18 * sc, wall_bot_y - wall_top_y - 6 * sc), dark, false, 2.2)
	# Side medallions on wall
	for sx: float in [-24.0 * sc, 24.0 * sc]:
		draw_circle(Vector2(c.x + sx, (wall_top_y + wall_bot_y) * 0.5 + 2 * sc), 4.5 * sc, dark)

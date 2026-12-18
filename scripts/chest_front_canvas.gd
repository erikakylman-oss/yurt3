class_name ChestFrontCanvas
extends Control

const W: float = 800.0
const H: float = 420.0

func _ready() -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	queue_redraw()

func _draw() -> void:
	var ivory_bg := Color(0.84, 0.76, 0.60)
	var ivory_raised := Color(0.89, 0.82, 0.67)
	var gold_recess := Color(0.62, 0.45, 0.24)
	var bronze_line := Color(0.36, 0.23, 0.10)
	var shadow_line := Color(0.50, 0.35, 0.17)
	
	# 1. Cream-ivory front panel background + inner recessed border
	draw_rect(Rect2(0, 0, W, H), ivory_bg, true)
	var pad: float = 22.0
	var inner_r := Rect2(pad, pad, W - pad * 2.0, H - pad * 2.0)
	draw_rect(inner_r, bronze_line, false, 3.5)
	draw_rect(Rect2(pad + 6, pad + 6, W - (pad + 6) * 2.0, H - (pad + 6) * 2.0), shadow_line, false, 2.0)
	
	# 2. Horizontal fluted groove lines at top-left & top-right above the medallion (matching photo!)
	for row_i: int in range(4):
		var ly: float = 42.0 + float(row_i) * 12.0
		draw_line(Vector2(115, ly), Vector2(285, ly), shadow_line, 2.2)
		draw_line(Vector2(W - 285, ly), Vector2(W - 115, ly), shadow_line, 2.2)
	
	var c := Vector2(W * 0.5, H * 0.5 + 4.0)
	
	# 3. 4 Corner Scroll Flourishes with golden recessed cutouts
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var cc := Vector2(c.x + sx * 295.0, c.y + sy * 112.0)
			draw_circle(cc, 38.0, gold_recess)
			draw_arc(cc, 38.0, 0.0, TAU, 24, bronze_line, 3.0)
			draw_circle(cc + Vector2(-sx * 10.0, -sy * 8.0), 22.0, ivory_raised)
			draw_arc(cc + Vector2(-sx * 10.0, -sy * 8.0), 22.0, 0.0, TAU, 20, bronze_line, 2.5)
			draw_circle(cc + Vector2(sx * 12.0, sy * 10.0), 11.0, ivory_raised)
	
	# 4. Large Scalloped Central Medallion with Golden-Tan Diamond Lattice Cross-Hatching
	var rx: float = 248.0
	var ry: float = 152.0
	var med_pts := PackedVector2Array()
	var steps: int = 72
	for i: int in range(steps):
		var a: float = float(i) * TAU / float(steps)
		var scallop: float = 1.0 + 0.045 * cos(a * 10.0)
		med_pts.append(c + Vector2(cos(a) * rx * scallop, sin(a) * ry * scallop))
	draw_colored_polygon(med_pts, gold_recess)
	
	# Diamond lattice cross-hatching inside the golden-tan recess
	for d_idx: int in range(-14, 15):
		var x_off: float = float(d_idx) * 24.0
		var p1 := c + Vector2(x_off - 90.0, -ry * 0.78)
		var p2 := c + Vector2(x_off + 90.0, ry * 0.78)
		var p3 := c + Vector2(x_off + 90.0, -ry * 0.78)
		var p4 := c + Vector2(x_off - 90.0, ry * 0.78)
		if absf(x_off) < rx * 0.72:
			draw_line(p1, p2, bronze_line, 1.6)
			draw_line(p3, p4, bronze_line, 1.6)
	
	# Raised ivory scalloped outer rim around medallion
	var med_closed := PackedVector2Array(med_pts)
	med_closed.append(med_pts[0])
	draw_polyline(med_closed, ivory_raised, 12.0, true)
	draw_polyline(med_closed, bronze_line, 3.5, true)
	
	# 5. Symmetrical Kazakh/Kyrgyz Ram-Horn (Қошқар мүйіз) Arabesque Relief inside Medallion
	# Left & Right sweeping horn wings
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var wing_c := c + Vector2(sx * 118.0, sy * 48.0)
			draw_circle(wing_c, 44.0, bronze_line)
			draw_circle(wing_c, 40.0, ivory_raised)
			draw_circle(wing_c + Vector2(sx * 8.0, sy * 6.0), 18.0, gold_recess)
			draw_arc(wing_c + Vector2(sx * 8.0, sy * 6.0), 18.0, 0.0, TAU, 20, bronze_line, 2.5)
	
	# Central 4-scroll floral/ram-horn medallion heart
	var center_pts := PackedVector2Array()
	for i: int in range(48):
		var a: float = float(i) * TAU / 48.0
		var r_lobe: float = 82.0 * (1.0 + 0.22 * cos(a * 4.0))
		center_pts.append(c + Vector2(cos(a) * r_lobe * 1.15, sin(a) * r_lobe * 0.92))
	draw_colored_polygon(center_pts, ivory_raised)
	var center_closed := PackedVector2Array(center_pts)
	center_closed.append(center_pts[0])
	draw_polyline(center_closed, bronze_line, 3.5, true)
	
	# 4 inner spiral eyes of the central ram-horn motif
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var sc_pt := c + Vector2(sx * 36.0, sy * 28.0)
			draw_circle(sc_pt, 15.0, gold_recess)
			draw_arc(sc_pt, 15.0, 0.0, TAU, 18, bronze_line, 3.0)
			draw_circle(sc_pt + Vector2(-sx * 4.0, -sy * 3.0), 6.5, ivory_raised)
	
	# Central diamond cross lines
	draw_line(c + Vector2(-52, 0), c + Vector2(52, 0), bronze_line, 3.0)
	draw_line(c + Vector2(0, -42), c + Vector2(0, 42), bronze_line, 3.0)
	
	# 6. Top-center Keyhole Escutcheon (matching the photo!)
	var kh := Vector2(c.x, c.y - ry + 14.0)
	draw_circle(kh, 16.0, ivory_raised)
	draw_arc(kh, 16.0, 0.0, TAU, 18, bronze_line, 2.5)
	draw_circle(kh + Vector2(0, -3), 4.5, bronze_line)
	draw_rect(Rect2(kh.x - 2.5, kh.y - 2.0, 5.0, 11.0), bronze_line, true)
	
	# 7. Carved double-scroll & wavy scalloped groove along the bottom edge
	var bot_y: float = H - 10.0
	for sx: float in [-1.0, 1.0]:
		var sp := Vector2(c.x + sx * 24.0, bot_y - 16.0)
		draw_arc(sp, 12.0, 0.0, TAU * 0.85, 18, bronze_line, 3.5)
		draw_circle(sp, 4.0, gold_recess)
		draw_line(Vector2(c.x + sx * 36.0, bot_y - 6.0), Vector2(c.x + sx * 280.0, bot_y - 6.0), gold_recess, 4.0)
		draw_line(Vector2(c.x + sx * 36.0, bot_y - 6.0), Vector2(c.x + sx * 280.0, bot_y - 6.0), bronze_line, 2.0)

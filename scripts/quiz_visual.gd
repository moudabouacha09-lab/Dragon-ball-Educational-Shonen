class_name QuizVisual
extends Control

# Interactive 2D manipulative canvas for Dragon Ball Hero Worlds exercises:
# - Tap-to-count Ki orbs (count, add, sub, groups)
# - Interactive Arabic dot placement (dot_place)
# - Hopping Goku Number Line (number_line)
# - Tens & Ones Place Value builder (place_value)
# - Golden Big Ben Analog Clock (clock_read)
# - Physics-tilting Balance Scale (balance_scale)
# - 30+ colorful vector illustrations for Arabic vocabulary words

signal interaction_changed(state: Dictionary)

var visual: Dictionary = {}
var _tapped_indices: Array = []
var _orb_hit_rects: Array = []
var _dot_above := 0
var _dot_below := 0
var _nl_pos := 0
var _nl_jumps: Array = []
var _pv_tens := 0
var _pv_ones := 0
var _bal_tilt := 0.28
var _bal_solved := false
var _bal_right_guess := -1
var _anim_t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = false

func _process(delta: float) -> void:
	_anim_t += delta
	var t := str(visual.get("type", ""))
	if t == "balance_scale":
		var target_tilt := 0.0 if _bal_solved else 0.22
		if absf(_bal_tilt - target_tilt) > 0.002:
			_bal_tilt = lerpf(_bal_tilt, target_tilt, clampf(delta * 7.5, 0.0, 1.0))
			queue_redraw()
	elif t in ["number_line", "dot_place", "clock_read"]:
		queue_redraw()

func configure(v: Dictionary) -> void:
	visual = v if v != null else {}
	_tapped_indices.clear()
	_orb_hit_rects.clear()
	_dot_above = 0
	_dot_below = 0
	_nl_pos = int(visual.get("start", 0))
	_nl_jumps.clear()
	_pv_tens = 0
	_pv_ones = 0
	_bal_solved = false
	_bal_right_guess = -1
	_bal_tilt = 0.22
	queue_redraw()

# ---------------------------------------------------------------------------
# Public Manipulative Controls
# ---------------------------------------------------------------------------

func add_dot_above() -> void:
	_dot_above = (_dot_above + 1) % 4
	if _dot_above > 0:
		_dot_below = 0
	queue_redraw()
	_emit_dot_state()

func add_dot_below() -> void:
	_dot_below = (_dot_below + 1) % 4
	if _dot_below > 0:
		_dot_above = 0
	queue_redraw()
	_emit_dot_state()

func clear_dots() -> void:
	_dot_above = 0
	_dot_below = 0
	queue_redraw()
	_emit_dot_state()

func current_dot_answer() -> String:
	if _dot_above > 0:
		return "above:%d" % _dot_above
	if _dot_below > 0:
		return "below:%d" % _dot_below
	return "none:0"

func _emit_dot_state() -> void:
	interaction_changed.emit({"type": "dot_place", "above": _dot_above, "below": _dot_below, "value": current_dot_answer()})

func jump_number_line(delta_val: int) -> void:
	var min_v := int(visual.get("min", 0))
	var max_v := int(visual.get("max", 50))
	var old_pos := _nl_pos
	_nl_pos = clampi(_nl_pos + delta_val, min_v, max_v)
	if _nl_pos != old_pos:
		_nl_jumps.append({"from": old_pos, "to": _nl_pos})
		queue_redraw()
		interaction_changed.emit({"type": "number_line", "pos": _nl_pos})

func undo_number_line() -> void:
	if _nl_jumps.is_empty():
		return
	var last: Dictionary = _nl_jumps.pop_back()
	_nl_pos = int(last.from)
	queue_redraw()
	interaction_changed.emit({"type": "number_line", "pos": _nl_pos})

func reset_number_line() -> void:
	_nl_pos = int(visual.get("start", 0))
	_nl_jumps.clear()
	queue_redraw()
	interaction_changed.emit({"type": "number_line", "pos": _nl_pos})

func current_number_line_pos() -> int:
	return _nl_pos

func add_ten() -> void:
	if _pv_tens < 9:
		_pv_tens += 1
		queue_redraw()
		interaction_changed.emit({"type": "place_value", "tens": _pv_tens, "ones": _pv_ones, "value": current_place_value()})

func add_one() -> void:
	if _pv_ones < 15:
		_pv_ones += 1
		queue_redraw()
		interaction_changed.emit({"type": "place_value", "tens": _pv_tens, "ones": _pv_ones, "value": current_place_value()})

func clear_place_value() -> void:
	_pv_tens = 0
	_pv_ones = 0
	queue_redraw()
	interaction_changed.emit({"type": "place_value", "tens": _pv_tens, "ones": _pv_ones, "value": current_place_value()})

func current_place_value() -> int:
	return _pv_tens * 10 + _pv_ones

func set_balance_solved(guess: int) -> void:
	_bal_right_guess = guess
	_bal_solved = true
	queue_redraw()

# ---------------------------------------------------------------------------
# Mouse / Touch Input (Tap-to-Count & Interactive Dot Zones)
# ---------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var kind := str(visual.get("type", ""))
	if kind == "dot_place":
		if mb.position.y < size.y * 0.45:
			add_dot_above()
		elif mb.position.y > size.y * 0.55:
			add_dot_below()
		return
	if kind in ["count", "add", "double", "sub", "groups"]:
		for item in _orb_hit_rects:
			var r: Rect2 = item.rect
			var idx: int = int(item.idx)
			if r.has_point(mb.position):
				if _tapped_indices.has(idx):
					_tapped_indices.erase(idx)
				else:
					_tapped_indices.append(idx)
				queue_redraw()
				interaction_changed.emit({"type": "tap_count", "count": _tapped_indices.size()})
				return

# ---------------------------------------------------------------------------
# Drawing Router
# ---------------------------------------------------------------------------

func _draw() -> void:
	if visual.is_empty():
		return
	_orb_hit_rects.clear()
	match str(visual.get("type", "")):
		"count":
			_draw_count(int(visual.get("n", 0)))
		"compare":
			_draw_compare(int(visual.get("a", 0)), int(visual.get("b", 0)))
		"add", "double":
			_draw_add(int(visual.get("a", 0)), int(visual.get("b", visual.get("a", 0))))
		"sub":
			_draw_sub(int(visual.get("a", 0)), int(visual.get("b", 0)))
		"groups":
			_draw_groups(int(visual.get("rows", 0)), int(visual.get("cols", 0)))
		"pattern":
			_draw_pattern(visual.get("seq", []))
		"dot_place":
			_draw_dot_place()
		"number_line":
			_draw_number_line()
		"place_value":
			_draw_place_value()
		"clock_read":
			_draw_clock_read(int(visual.get("hour", 12)), int(visual.get("minute", 0)))
		"balance_scale":
			_draw_balance_scale()
		"word_problem":
			_draw_word_problem()
		"sentence_complete":
			_draw_sentence_complete()
		"letter_form":
			_draw_letter_form()
		"shamsiya_qamariya":
			_draw_shamsiya_qamariya()
		"picture":
			_draw_picture_card(str(visual.get("picture", "")))

func _card_style(border: Color = UiKit.BORDER) -> StyleBoxFlat:
	return UiKit.style(UiKit.CARD_SOFT, border, 24, 3, 0, 0, false)

func _stone(pos: Vector2, r: float, col: Color, crossed: bool = false, idx: int = -1) -> void:
	var tapped_num := _tapped_indices.find(idx) + 1 if idx >= 0 else 0
	var draw_col := Color("ffe46e") if tapped_num > 0 else col
	if tapped_num > 0:
		draw_circle(pos, r + 5.0, Color(1.0, 0.88, 0.35, 0.42))
	draw_circle(pos, r, draw_col)
	draw_circle(pos + Vector2(-r * 0.28, -r * 0.3), r * 0.32, draw_col.lightened(0.5))
	draw_arc(pos, r, 0.0, TAU, 22, draw_col.darkened(0.38), maxf(1.5, r * 0.13), true)
	if idx >= 0 and not crossed:
		_orb_hit_rects.append({"rect": Rect2(pos - Vector2(r + 6, r + 6), Vector2((r + 6) * 2, (r + 6) * 2)), "idx": idx})
	if tapped_num > 0:
		var f := UiKit.font()
		var fs := int(clampf(r * 1.15, 13.0, 26.0))
		draw_string(f, Vector2(pos.x - r, pos.y + fs * 0.35), str(tapped_num), HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, fs, Color("142038"))
	if crossed:
		var d := r * 0.58
		var xcol := Color("ff5e5e")
		draw_line(pos + Vector2(-d, -d), pos + Vector2(d, d), xcol, maxf(2.5, r * 0.24), true)
		draw_line(pos + Vector2(-d, d), pos + Vector2(d, -d), xcol, maxf(2.5, r * 0.24), true)

func _pile_positions(center: Vector2, count: int, max_w: float, max_h: float, cols: int) -> Dictionary:
	if count <= 0:
		return {"pos": [], "r": 8.0}
	var c := mini(cols, maxi(1, count))
	var rows := int(ceil(float(count) / float(c)))
	var spacing := minf(max_w / float(c), max_h / float(rows))
	spacing = clampf(spacing, 12.0, 54.0)
	var r := clampf(spacing * 0.36, 5.0, 19.0)
	var total_h := spacing * rows
	var top := center.y - total_h * 0.5
	var pts: Array = []
	for i in range(count):
		var row := i / c
		var col := i % c
		var in_row := mini(c, count - row * c)
		var row_w := spacing * in_row
		var start_x := center.x - row_w * 0.5
		pts.append(Vector2(start_x + (col + 0.5) * spacing, top + (row + 0.5) * spacing))
	return {"pos": pts, "r": r}

func _draw_pile(center: Vector2, count: int, max_w: float, max_h: float, tint: Color, crossed_from: int = -1, crossed_to: int = -1, id_offset: int = 0) -> void:
	var cols := 5 if count <= 12 else 10
	var layout := _pile_positions(center, count, max_w, max_h, cols)
	var pts: Array = layout.pos
	var r: float = layout.r
	for i in range(pts.size()):
		var crossed := crossed_from >= 0 and i >= crossed_from and i < crossed_to
		_stone(pts[i], r, tint, crossed, id_offset + i)

func _draw_count(n: int) -> void:
	var area := Rect2(Vector2(10, 8), size - Vector2(20, 16))
	draw_style_box(_card_style(), area)
	_draw_pile(size * 0.5, n, size.x * 0.80, size.y * 0.72, Color("ff9d2e"), -1, -1, 0)
	if not _tapped_indices.is_empty():
		var f := UiKit.font()
		draw_string(f, Vector2(size.x - 160, 44), "العدّ: %d" % _tapped_indices.size(), HORIZONTAL_ALIGNMENT_CENTER, 140, 24, UiKit.GOLD)

func _draw_compare(a: int, b: int) -> void:
	var gap := 20.0
	var card_w := (size.x - gap) * 0.5
	var card_h := size.y - 8.0
	var left := Rect2(Vector2(0, 4), Vector2(card_w, card_h))
	var right := Rect2(Vector2(card_w + gap, 4), Vector2(card_w, card_h))
	draw_style_box(_card_style(Color("3cb6a8")), left)
	draw_style_box(_card_style(Color("5d8fe0")), right)
	var inner := Vector2(card_w - 44.0, card_h - 36.0)
	_draw_pile(left.position + left.size * 0.5, a, inner.x * 0.82, inner.y * 0.86, Color("4fd6c4"), -1, -1, 0)
	_draw_pile(right.position + right.size * 0.5, b, inner.x * 0.82, inner.y * 0.86, Color("8ab5ff"), -1, -1, 100)

func _draw_plus(center: Vector2, font_size: int) -> void:
	var f := UiKit.font()
	draw_string(f, Vector2(center.x - 80.0, center.y + font_size * 0.33), "+", HORIZONTAL_ALIGNMENT_CENTER, 160.0, font_size, UiKit.GOLD)

func _draw_tens_ones(rect: Rect2, value: int, ten_col: Color, one_col: Color, label_txt: String = "", crossed_count: int = 0) -> void:
	# Concrete Grade 2 scaffolding: golden 10-rods + bright 1-cubes so 2-digit math is crystal clear!
	var tens := value / 10
	var ones := value % 10
	var rod_w := 14.0
	var rod_h := clampf(rect.size.y * 0.56, 48.0, 92.0)
	var gap := 6.0
	var total_w := float(tens) * (rod_w + gap) + (18.0 if tens > 0 and ones > 0 else 0.0) + float(mini(ones, 5)) * 22.0
	var x := rect.position.x + (rect.size.x - total_w) * 0.5
	var base_y := rect.position.y + rect.size.y * 0.72
	for i in range(tens):
		var rr := Rect2(Vector2(x, base_y - rod_h), Vector2(rod_w, rod_h))
		draw_rect(rr, ten_col, true)
		draw_rect(rr, ten_col.darkened(0.4), false, 1.5)
		for seg in range(1, 5):
			var sy := rr.position.y + rod_h * (float(seg) / 5.0)
			draw_line(Vector2(x, sy), Vector2(x + rod_w, sy), ten_col.darkened(0.32), 1.0)
		if crossed_count >= (tens - i) * 10:
			draw_line(rr.position, rr.end, Color("ff5e5e"), 3.0, true)
			draw_line(Vector2(rr.end.x, rr.position.y), Vector2(rr.position.x, rr.end.y), Color("ff5e5e"), 3.0, true)
		x += rod_w + gap
	if tens > 0 and ones > 0:
		x += 12.0
	for j in range(ones):
		var col_i := j % 5
		var row_i := j / 5
		var cx := x + float(col_i) * 22.0
		var cy := base_y - 18.0 - float(row_i) * 22.0
		var cr := Rect2(Vector2(cx, cy), Vector2(16.0, 16.0))
		draw_rect(cr, one_col, true)
		draw_rect(cr, one_col.darkened(0.4), false, 1.5)
		if crossed_count > 0 and (ones - j) <= (crossed_count % 10):
			draw_line(cr.position, cr.end, Color("ff5e5e"), 2.5, true)
	var f := UiKit.font()
	var caption := label_txt if label_txt != "" else str(value)
	draw_string(f, Vector2(rect.position.x, rect.end.y - 14.0), caption, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 26, UiKit.INK)

func _draw_add(a: int, b: int) -> void:
	var card_w := 310.0
	var left := Rect2(Vector2(0, 4), Vector2(card_w, size.y - 8.0))
	var right := Rect2(Vector2(size.x - card_w, 4), Vector2(card_w, size.y - 8.0))
	draw_style_box(_card_style(Color("d9a238")), left)
	draw_style_box(_card_style(Color("5d8fe0")), right)
	if a >= 12 or b >= 12:
		_draw_tens_ones(left, a, Color("ffd166"), Color("ff9f1c"), "%d  (%dع + %dآ)" % [a, a / 10, a % 10])
		_draw_tens_ones(right, b, Color("68c0ff"), Color("3888ff"), "%d  (%dع + %dآ)" % [b, b / 10, b % 10])
	else:
		_draw_pile(left.position + left.size * 0.5, a, (card_w - 40.0) * 0.84, (size.y - 36.0) * 0.86, Color("ffd166"), -1, -1, 0)
		_draw_pile(right.position + right.size * 0.5, b, (card_w - 40.0) * 0.84, (size.y - 36.0) * 0.86, Color("8ab5ff"), -1, -1, 100)
	_draw_plus(size * 0.5, 68)

func _draw_sub(a: int, b: int) -> void:
	var area := Rect2(Vector2(10, 8), size - Vector2(20, 16))
	draw_style_box(_card_style(), area)
	if a >= 15:
		_draw_tens_ones(area, a, Color("5fd6c4"), Color("ffd166"), "%d  −  %d" % [a, b], b)
	else:
		_draw_pile(size * 0.5, a, size.x * 0.8, size.y * 0.74, Color("5fd6c4"), maxi(0, a - b), a, 0)

func _draw_word_problem() -> void:
	var a := int(visual.get("a", 0))
	var b := int(visual.get("b", 0))
	var op := str(visual.get("op", "+"))
	var icon := str(visual.get("icon", "⚡"))
	var area := Rect2(Vector2(10, 4), size - Vector2(20, 8))
	draw_style_box(_card_style(Color("ffd166")), area)
	var f := UiKit.font()
	draw_string(f, Vector2(size.x * 0.5 - 40.0, 54.0), icon, HORIZONTAL_ALIGNMENT_CENTER, 80.0, 44, UiKit.GOLD)
	if op == "x":
		_draw_groups(a, b)
		return
	var cw := minf(280.0, size.x * 0.36)
	var left := Rect2(Vector2(26.0, 18.0), Vector2(cw, size.y - 36.0))
	var right := Rect2(Vector2(size.x - cw - 26.0, 18.0), Vector2(cw, size.y - 36.0))
	_draw_tens_ones(left, a, Color("ffd166"), Color("ff9f1c"), str(a))
	_draw_tens_ones(right, b, Color("68c0ff"), Color("3888ff"), str(b))
	var sym := "+" if op == "+" else "−"
	draw_string(f, Vector2(size.x * 0.5 - 40.0, size.y * 0.58), sym, HORIZONTAL_ALIGNMENT_CENTER, 80.0, 62, UiKit.GOLD)

func _draw_sentence_complete() -> void:
	var before := str(visual.get("before", ""))
	var after := str(visual.get("after", ""))
	var icon := str(visual.get("icon", "📖"))
	var area := Rect2(Vector2(12, 8), size - Vector2(24, 16))
	draw_style_box(_card_style(Color("b58cff")), area)
	var f := UiKit.font()
	draw_string(f, Vector2(size.x * 0.5 - 50.0, 64.0), icon, HORIZONTAL_ALIGNMENT_CENTER, 100.0, 50, UiKit.GOLD)
	var line := "%s  [ _____ ]  %s" % [before, after]
	draw_string(f, Vector2(28.0, size.y * 0.62), line, HORIZONTAL_ALIGNMENT_CENTER, size.x - 56.0, 38, UiKit.INK)

func _draw_letter_form() -> void:
	var word := str(visual.get("word", ""))
	var letter := str(visual.get("letter", ""))
	var pos_ar := str(visual.get("position_ar", ""))
	var area := Rect2(Vector2(12, 8), size - Vector2(24, 16))
	draw_style_box(_card_style(Color("ff8fa3")), area)
	var f := UiKit.font()
	draw_string(f, Vector2(20.0, 56.0), "الحَرْفُ: ( %s )  —  %s" % [letter, pos_ar], HORIZONTAL_ALIGNMENT_CENTER, size.x - 40.0, 32, UiKit.GOLD)
	draw_string(f, Vector2(20.0, size.y * 0.72), word, HORIZONTAL_ALIGNMENT_CENTER, size.x - 40.0, 86, UiKit.INK)

func _draw_shamsiya_qamariya() -> void:
	var word := str(visual.get("word", ""))
	var icon := str(visual.get("icon", "✨"))
	var area := Rect2(Vector2(12, 8), size - Vector2(24, 16))
	draw_style_box(_card_style(Color("ffd166")), area)
	var f := UiKit.font()
	draw_string(f, Vector2(40.0, 74.0), "☀️", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 48, UiKit.GOLD)
	draw_string(f, Vector2(size.x - 120.0, 74.0), "🌙", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 48, UiKit.SKY)
	draw_string(f, Vector2(size.x * 0.5 - 50.0, 68.0), icon, HORIZONTAL_ALIGNMENT_CENTER, 100.0, 48, UiKit.INK)
	draw_string(f, Vector2(24.0, size.y * 0.74), word, HORIZONTAL_ALIGNMENT_CENTER, size.x - 48.0, 84, UiKit.GOLD)

func _draw_groups(rows: int, cols: int) -> void:
	if rows <= 0 or cols <= 0:
		return
	var margin := 16.0
	var gap := 10.0
	var total_h := size.y - margin * 2.0
	var box_h := (total_h - gap * float(rows - 1)) / float(rows)
	var box_w := minf(size.x - 16.0, 840.0)
	var start_x := (size.x - box_w) * 0.5
	for row in range(rows):
		var rect := Rect2(start_x, margin + float(row) * (box_h + gap), box_w, box_h)
		draw_style_box(UiKit.style(Color(0.11, 0.2, 0.36, 0.88), Color(0.32, 0.52, 0.76, 0.9), 18, 2, 0, 0, false), rect)
		var spacing := minf((box_w - 60.0) / float(cols), box_h - 12.0)
		spacing = clampf(spacing, 12.0, 44.0)
		var r := clampf(spacing * 0.34, 5.0, 15.0)
		var row_w := spacing * float(cols)
		var x0 := rect.position.x + (box_w - row_w) * 0.5
		for col in range(cols):
			var p := Vector2(x0 + (float(col) + 0.5) * spacing, rect.position.y + box_h * 0.5)
			_stone(p, r, Color("ffd166") if row % 2 == 0 else Color("8ab5ff"), false, row * 20 + col)

func _draw_pattern(seq: Array) -> void:
	var cells := seq.size() + 1
	var gap := 16.0
	var card_w := (size.x - gap * float(cells - 1) - 16.0) / float(cells)
	var card_h := minf(size.y - 12.0, card_w * 1.18)
	var y := (size.y - card_h) * 0.5
	var f := UiKit.font()
	var fs := int(clampf(card_h * 0.42, 32.0, 78.0))
	for i in range(cells):
		var x := 8.0 + float(i) * (card_w + gap)
		var rect := Rect2(x, y, card_w, card_h)
		var is_next := i == cells - 1
		draw_style_box(UiKit.style(UiKit.CARD_SOFT, UiKit.GOLD if is_next else UiKit.BORDER, 22, 4 if is_next else 3, 0, 0, false), rect)
		var text := "؟" if is_next else str(seq[i])
		draw_string(f, Vector2(x, y + card_h * 0.5 + fs * 0.34), text, HORIZONTAL_ALIGNMENT_CENTER, card_w, fs, UiKit.GOLD if is_next else UiKit.INK)

# ---------------------------------------------------------------------------
# NEW 1: Interactive Arabic Dot Placement (dot_place)
# ---------------------------------------------------------------------------

func _draw_dot_place() -> void:
	var area := Rect2(Vector2(10, 6), size - Vector2(20, 12))
	draw_style_box(_card_style(Color("f2b24c")), area)
	var cx := size.x * 0.5
	var f := UiKit.font()
	var pulse := 0.55 + 0.35 * sin(_anim_t * 3.5)

	# Above tap zone
	var top_rect := Rect2(cx - 180, 20, 360, 78)
	draw_style_box(UiKit.style(Color(0.14, 0.28, 0.48, 0.65), UiKit.GOLD if _dot_above > 0 else Color(0.45, 0.62, 0.85, pulse), 22, 3, 0, 0, false), top_rect)
	if _dot_above == 0:
		draw_string(f, Vector2(top_rect.position.x, top_rect.position.y + 48), "اضغط هنا لإضافة نقطة فوق", HORIZONTAL_ALIGNMENT_CENTER, top_rect.size.x, 22, Color(0.8, 0.9, 1.0, 0.72))
	else:
		_draw_dot_cluster(Vector2(cx, 59), _dot_above)

	# Bare Arabic skeleton letter
	var base := str(visual.get("base", "ٮ"))
	draw_string(f, Vector2(cx - 160, size.y * 0.5 + 54), base, HORIZONTAL_ALIGNMENT_CENTER, 320, 152, UiKit.INK)

	# Below tap zone
	var bot_rect := Rect2(cx - 180, size.y - 98, 360, 78)
	draw_style_box(UiKit.style(Color(0.14, 0.28, 0.48, 0.65), UiKit.GOLD if _dot_below > 0 else Color(0.45, 0.62, 0.85, pulse), 22, 3, 0, 0, false), bot_rect)
	if _dot_below == 0:
		draw_string(f, Vector2(bot_rect.position.x, bot_rect.position.y + 48), "اضغط هنا لإضافة نقطة تحت", HORIZONTAL_ALIGNMENT_CENTER, bot_rect.size.x, 22, Color(0.8, 0.9, 1.0, 0.72))
	else:
		_draw_dot_cluster(Vector2(cx, size.y - 59), _dot_below)

func _draw_dot_cluster(center: Vector2, count: int) -> void:
	var r := 15.0
	var pts: Array = []
	if count == 1:
		pts = [center]
	elif count == 2:
		pts = [center + Vector2(-24, 0), center + Vector2(24, 0)]
	else:
		pts = [center + Vector2(-28, 12), center + Vector2(28, 12), center + Vector2(0, -16)]
	for p in pts:
		draw_circle(p, r + 5, Color(1.0, 0.82, 0.2, 0.38))
		draw_circle(p, r, UiKit.GOLD)
		draw_circle(p + Vector2(-4, -4), 4.5, Color.WHITE)

# ---------------------------------------------------------------------------
# NEW 2: Interactive Goku Number Line (number_line)
# ---------------------------------------------------------------------------

func _draw_number_line() -> void:
	var area := Rect2(Vector2(10, 6), size - Vector2(20, 12))
	draw_style_box(_card_style(UiKit.SKY), area)
	var min_v := int(visual.get("min", 0))
	var max_v := int(visual.get("max", 20))
	var span := maxi(1, max_v - min_v)
	var pad_x := 64.0
	var line_y := size.y * 0.68
	var x0 := pad_x
	var x1 := size.x - pad_x
	var w := x1 - x0

	# Main glowing track
	draw_line(Vector2(x0, line_y), Vector2(x1, line_y), Color("58b8ff"), 7.0, true)
	draw_line(Vector2(x0, line_y), Vector2(x1, line_y), Color("d6f2ff"), 2.5, true)

	var f := UiKit.font()
	var step_lbl := 1 if span <= 16 else (2 if span <= 26 else 5)
	for v in range(min_v, max_v + 1):
		var tx := x0 + (float(v - min_v) / float(span)) * w
		var major := (v % step_lbl == 0) or v == int(visual.get("start", 0)) or v == _nl_pos
		draw_line(Vector2(tx, line_y - (13 if major else 7)), Vector2(tx, line_y + (13 if major else 7)), UiKit.GOLD if v == _nl_pos else UiKit.SOFT, 3.0 if major else 1.5, true)
		if major:
			draw_string(f, Vector2(tx - 24, line_y + 38), str(v), HORIZONTAL_ALIGNMENT_CENTER, 48, 22 if span <= 22 else 18, UiKit.GOLD if v == _nl_pos else UiKit.INK)

	# Curved jump arcs
	for j in _nl_jumps:
		var fx := x0 + (float(int(j.from) - min_v) / float(span)) * w
		var tx2 := x0 + (float(int(j.to) - min_v) / float(span)) * w
		var mid_x := (fx + tx2) * 0.5
		var diff := int(j.to) - int(j.from)
		var arc_h := clampf(absf(tx2 - fx) * 0.45, 28.0, 82.0)
		var prev := Vector2(fx, line_y - 10)
		for s in range(1, 13):
			var t := float(s) / 12.0
			var px := lerpf(fx, tx2, t)
			var py := line_y - 10 - sin(t * PI) * arc_h
			draw_line(prev, Vector2(px, py), UiKit.MINT if diff > 0 else UiKit.CORAL, 4.0, true)
			prev = Vector2(px, py)
		var lbl := ("+%d" % diff) if diff > 0 else str(diff)
		draw_string(f, Vector2(mid_x - 30, line_y - arc_h - 14), lbl, HORIZONTAL_ALIGNMENT_CENTER, 60, 20, UiKit.MINT if diff > 0 else UiKit.CORAL)

	# Cute Chibi Goku marker hopping on the current number!
	var gx := x0 + (float(_nl_pos - min_v) / float(span)) * w
	var gy := line_y - 46 + sin(_anim_t * 5.0) * 4.5
	draw_circle(Vector2(gx, gy + 26), 18, Color(1.0, 0.85, 0.3, 0.28))
	# Spiky hair silhouette
	draw_colored_polygon(PackedVector2Array([
		Vector2(gx - 22, gy - 4), Vector2(gx - 10, gy - 22), Vector2(gx, gy - 14),
		Vector2(gx + 10, gy - 26), Vector2(gx + 14, gy - 12), Vector2(gx + 24, gy - 4),
		Vector2(gx + 14, gy + 6), Vector2(gx - 14, gy + 6)
	]), Color("181c28"))
	draw_circle(Vector2(gx, gy + 6), 13, Color("f5c59c"))
	draw_rect(Rect2(gx - 11, gy + 18, 22, 16), Color("f47414"))

	draw_string(f, Vector2(24, 42), "موقع غوكو الحالي: %d" % _nl_pos, HORIZONTAL_ALIGNMENT_LEFT, 280, 24, UiKit.GOLD)

# ---------------------------------------------------------------------------
# NEW 3: Interactive Tens & Ones Place Value Tray (place_value)
# ---------------------------------------------------------------------------

func _draw_place_value() -> void:
	var gap := 24.0
	var half_w := (size.x - gap) * 0.5
	var left_r := Rect2(Vector2(0, 6), Vector2(half_w, size.y - 52)) # Tens
	var right_r := Rect2(Vector2(half_w + gap, 6), Vector2(half_w, size.y - 52)) # Ones
	draw_style_box(_card_style(UiKit.SKY), left_r)
	draw_style_box(_card_style(UiKit.GOLD), right_r)
	var f := UiKit.font()
	draw_string(f, Vector2(left_r.position.x, 38), "عشرات (×١٠): %d" % _pv_tens, HORIZONTAL_ALIGNMENT_CENTER, left_r.size.x, 24, UiKit.SKY)
	draw_string(f, Vector2(right_r.position.x, 38), "آحاد (×١): %d" % _pv_ones, HORIZONTAL_ALIGNMENT_CENTER, right_r.size.x, 24, UiKit.GOLD)

	# Draw Tens Rods (vertical segmented cyan bars)
	var rod_w := 24.0
	var rod_h := left_r.size.y - 76.0
	var rod_gap := 14.0
	var total_rw := _pv_tens * rod_w + maxi(0, _pv_tens - 1) * rod_gap
	var rx0 := left_r.position.x + (half_w - total_rw) * 0.5
	for i in range(_pv_tens):
		var rx := rx0 + i * (rod_w + rod_gap)
		var ry := 58.0
		draw_style_box(UiKit.style(Color("24c8ff"), Color("c8f4ff"), 6, 2, 0, 0, false), Rect2(rx, ry, rod_w, rod_h))
		for s in range(1, 10):
			var sy := ry + rod_h * (float(s) / 10.0)
			draw_line(Vector2(rx + 2, sy), Vector2(rx + rod_w - 2, sy), Color("0d5e88"), 1.5)

	# Draw Ones Cubes (golden glowing cubes in rows of 5)
	var c_sz := 32.0
	var c_gap := 12.0
	var cols := 5
	for i in range(_pv_ones):
		var r := i / cols
		var c := i % cols
		var row_cnt := mini(cols, _pv_ones - r * cols)
		var rw := row_cnt * c_sz + (row_cnt - 1) * c_gap
		var cx := right_r.position.x + (half_w - rw) * 0.5 + c * (c_sz + c_gap)
		var cy := 70.0 + r * (c_sz + c_gap)
		draw_style_box(UiKit.style(UiKit.GOLD, Color("fff8cc"), 7, 2, 0, 0, false), Rect2(cx, cy, c_sz, c_sz))

	# Live total pill cleanly BELOW the boxes
	var tot := current_place_value()
	draw_string(f, Vector2(size.x * 0.5 - 120, size.y - 12), "المجموع الحالي: %d" % tot, HORIZONTAL_ALIGNMENT_CENTER, 240, 26, UiKit.MINT)

# ---------------------------------------------------------------------------
# NEW 4: Interactive Big Ben Analog Clock (clock_read)
# ---------------------------------------------------------------------------

func _draw_clock_read(hr: int, mn: int) -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.44
	draw_circle(c + Vector2(0, 6), r + 14, Color(0, 0, 0, 0.35))
	draw_circle(c, r + 12, Color("d49a2a"))
	draw_circle(c, r + 4, Color("ffd859"))
	draw_circle(c, r - 4, Color("fff5dc"))
	var navy := Color("162640")
	var f := UiKit.font()
	# Tick marks & numbers 1..12
	for i in range(60):
		var ang := float(i) * TAU / 60.0 - PI * 0.5
		var inner := r - (18 if i % 5 == 0 else 10)
		draw_line(c + Vector2(cos(ang), sin(ang)) * inner, c + Vector2(cos(ang), sin(ang)) * (r - 5), navy, 3.5 if i % 5 == 0 else 1.5, true)
	for h in range(1, 13):
		var ang2 := float(h) * TAU / 12.0 - PI * 0.5
		var np := c + Vector2(cos(ang2), sin(ang2)) * (r - 34)
		draw_string(f, np + Vector2(-20, 9), str(h), HORIZONTAL_ALIGNMENT_CENTER, 40, 24, navy)
	# Hour hand
	var h_ang := (float(hr % 12) + float(mn) / 60.0) * TAU / 12.0 - PI * 0.5
	draw_line(c, c + Vector2(cos(h_ang), sin(h_ang)) * (r * 0.44), Color("cc332e"), 9.5, true)
	# Minute hand (stops clearly short of the 12 numeral)
	var m_ang := float(mn) * TAU / 60.0 - PI * 0.5
	draw_line(c, c + Vector2(cos(m_ang), sin(m_ang)) * (r * 0.61), navy, 6.0, true)
	draw_circle(c, 10, Color("ffd859"))
	draw_circle(c, 5, navy)

# ---------------------------------------------------------------------------
# NEW 5: Physics-Tilting Balance Scale (balance_scale)
# ---------------------------------------------------------------------------

func _draw_balance_scale() -> void:
	var area := Rect2(Vector2(10, 6), size - Vector2(20, 12))
	draw_style_box(_card_style(Color("ef7d6b")), area)
	var cx := size.x * 0.5
	var pivot := Vector2(cx, size.y * 0.36)
	var arm := minf(size.x * 0.34, 248.0)
	var left_pt := pivot + Vector2(-cos(_bal_tilt), -sin(_bal_tilt)) * arm
	var right_pt := pivot + Vector2(cos(_bal_tilt), sin(_bal_tilt)) * arm

	# Base & pillar
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 56, size.y - 26), Vector2(cx + 56, size.y - 26), pivot + Vector2(0, -10)]), Color("d49a2a"))
	draw_line(left_pt, right_pt, Color("ffe066"), 10.0, true)
	draw_circle(pivot, 12, Color("ffaa22"))

	var f := UiKit.font()
	var la := int(visual.get("left_a", 0))
	var lb := int(visual.get("left_b", 0))
	var ra := int(visual.get("right_a", 0))

	# Left pan
	draw_line(left_pt, left_pt + Vector2(-42, 62), UiKit.SOFT, 2.5, true)
	draw_line(left_pt, left_pt + Vector2(42, 62), UiKit.SOFT, 2.5, true)
	var l_box := Rect2(left_pt + Vector2(-86, 56), Vector2(172, 54))
	draw_style_box(UiKit.style(Color("1c4a6e"), UiKit.SKY, 18, 3, 0, 0, false), l_box)
	draw_string(f, l_box.position + Vector2(0, 36), "%d + %d" % [la, lb], HORIZONTAL_ALIGNMENT_CENTER, 172, 30, UiKit.INK)

	# Right pan
	draw_line(right_pt, right_pt + Vector2(-42, 62), UiKit.SOFT, 2.5, true)
	draw_line(right_pt, right_pt + Vector2(42, 62), UiKit.SOFT, 2.5, true)
	var r_box := Rect2(right_pt + Vector2(-86, 56), Vector2(172, 54))
	var r_col := UiKit.MINT if _bal_solved else UiKit.GOLD
	draw_style_box(UiKit.style(Color("244a4c") if _bal_solved else Color("4a2d3a"), r_col, 18, 3, 0, 0, false), r_box)
	var r_txt := ("%d + %d" % [ra, _bal_right_guess]) if _bal_solved else ("%d + ?" % ra)
	draw_string(f, r_box.position + Vector2(0, 36), r_txt, HORIZONTAL_ALIGNMENT_CENTER, 172, 30, r_col)

# ---------------------------------------------------------------------------
# Picture cards (30+ crisp Arabic vocabulary vector illustrations)
# ---------------------------------------------------------------------------

func _draw_picture_card(kind: String) -> void:
	var side := minf(size.x, size.y)
	var rect := Rect2(Vector2((size.x - side) * 0.5, (size.y - side) * 0.5), Vector2(side, side))
	draw_style_box(UiKit.style(Color("153052"), Color("5a8ec2"), 30, 3, 0, 0, false), rect)
	var c := rect.position + rect.size * 0.5
	var s := side / 150.0 * 0.86
	_draw_picture(kind, c, s)

func _pt(c: Vector2, s: float, x: float, y: float) -> Vector2:
	return c + Vector2(x * s, y * s)

func _poly(c: Vector2, s: float, pts: Array, col: Color) -> void:
	var packed := PackedVector2Array()
	for p in pts:
		packed.append(_pt(c, s, (p as Vector2).x, (p as Vector2).y))
	draw_colored_polygon(packed, col)

func _draw_picture(kind: String, c: Vector2, s: float) -> void:
	var gold := Color("ffd166")
	var mint := Color("69d5c3")
	var blue := Color("6cc8ff")
	var skin := Color("f6c9a4")
	var dark := Color("14263f")
	var red := Color("ff5e5e")
	var orange := Color("ff9a3c")
	var green := Color("56d068")
	match kind:
		"tower", "pyramid":
			for i in range(3):
				var w := 88.0 - float(i) * 22.0
				var y := 18.0 - float(i) * 25.0
				draw_rect(Rect2(_pt(c, s, -w * 0.5, y), Vector2(w * s, 22.0 * s)), [Color("c89c68"), Color("d5ad7b"), Color("e4c18d")][i])
			draw_line(_pt(c, s, -48, 42), _pt(c, s, 48, 42), gold, 4.0 * s, true)
			draw_circle(_pt(c, s, 0, -64), 5.5 * s, gold)
		"magnifier":
			draw_arc(_pt(c, s, -12, -9), 33.0 * s, 0.0, TAU, 40, blue, 9.0 * s, true)
			draw_line(_pt(c, s, 12, 16), _pt(c, s, 46, 48), blue, 11.0 * s, true)
			draw_circle(_pt(c, s, -12, -9), 7.0 * s, mint)
		"person":
			_poly(c, s, [Vector2(-42, 51), Vector2(-33, 4), Vector2(33, 4), Vector2(42, 51)], Color("4b83b8"))
			draw_circle(_pt(c, s, 0, -28), 24.0 * s, skin)
			draw_circle(_pt(c, s, -8, -31), 2.6 * s, dark)
			draw_circle(_pt(c, s, 8, -31), 2.6 * s, dark)
			draw_arc(_pt(c, s, 0, -23), 9.0 * s, 0.15, 2.9, 16, Color("914f46"), 2.4 * s, true)
		"stairs":
			draw_rect(Rect2(_pt(c, s, -58, 25), Vector2(42, 24) * s), gold)
			draw_rect(Rect2(_pt(c, s, -16, 3), Vector2(42, 46) * s), Color("e7b956"))
			draw_rect(Rect2(_pt(c, s, 26, -19), Vector2(38, 68) * s), Color("c89437"))
			draw_line(_pt(c, s, -62, 52), _pt(c, s, 68, 52), mint, 3.0 * s, true)
		"carrots":
			for off in [-30.0, 0.0, 30.0]:
				var top := _pt(c, s, off, -14)
				draw_colored_polygon(PackedVector2Array([top + Vector2(-12, -24) * s, top + Vector2(12, -24) * s, top + Vector2(0, 40) * s]), Color("f28c45"))
				draw_line(top + Vector2(0, -24) * s, top + Vector2(-11, -44) * s, mint, 4.0 * s, true)
				draw_line(top + Vector2(0, -24) * s, top + Vector2(11, -46) * s, mint, 4.0 * s, true)
				draw_line(top + Vector2(0, -24) * s, top + Vector2(1, -49) * s, green, 4.0 * s, true)
		"crown":
			_poly(c, s, [Vector2(-54, 28), Vector2(-48, -29), Vector2(-17, -6), Vector2(0, -42), Vector2(17, -6), Vector2(48, -29), Vector2(54, 28)], gold)
			draw_rect(Rect2(_pt(c, s, -54, 28), Vector2(108, 20) * s), Color("e2a93f"))
			draw_circle(_pt(c, s, 0, 4), 5.5 * s, blue)
			draw_circle(_pt(c, s, -32, -16), 4.0 * s, mint)
			draw_circle(_pt(c, s, 32, -16), 4.0 * s, mint)
		"home":
			draw_rect(Rect2(_pt(c, s, -43, -6), Vector2(86, 62) * s), Color("f2d49a"))
			_poly(c, s, [Vector2(-56, -4), Vector2(0, -52), Vector2(56, -4)], Color("ca765d"))
			draw_rect(Rect2(_pt(c, s, -12, 22), Vector2(24, 34) * s), Color("6a4c54"))
			draw_rect(Rect2(_pt(c, s, 22, 3), Vector2(14, 14) * s), blue)
		"door":
			draw_rect(Rect2(_pt(c, s, -38, -46), Vector2(76, 98) * s), Color("b5794a"))
			draw_style_box(UiKit.style(Color("8a5734"), Color("e2a93f"), 18, 4, 0, 0, false), Rect2(_pt(c, s, -26, -32), Vector2(52, 78) * s))
			draw_circle(_pt(c, s, 15, 6), 5.5 * s, gold)
		"flag":
			draw_line(_pt(c, s, -35, 51), _pt(c, s, -35, -48), Color("dce8f6"), 5.0 * s, true)
			_poly(c, s, [Vector2(-32, -44), Vector2(45, -28), Vector2(-32, -9)], mint)
			draw_circle(_pt(c, s, 28, 29), 9.0 * s, gold)
		"sun":
			draw_circle(c, 28.0 * s, gold)
			for i in range(8):
				var a := float(i) * TAU / 8.0
				draw_line(_pt(c, s, cos(a) * 36, sin(a) * 36), _pt(c, s, cos(a) * 54, sin(a) * 54), orange, 5.5 * s, true)
		"moon":
			draw_circle(c, 38.0 * s, gold)
			draw_circle(_pt(c, s, 16, -12), 34.0 * s, Color("153052"))
			draw_circle(_pt(c, s, 28, -28), 5.0 * s, Color.WHITE)
		"star":
			var pts: Array = []
			for i in range(10):
				var a2 := float(i) * TAU / 10.0 - PI * 0.5
				var rr := 50.0 if i % 2 == 0 else 22.0
				pts.append(Vector2(cos(a2) * rr, sin(a2) * rr))
			_poly(c, s, pts, gold)
		"apple":
			draw_circle(_pt(c, s, 0, 8), 34.0 * s, red)
			draw_circle(_pt(c, s, -12, -4), 9.0 * s, Color("ffaaaa"))
			draw_line(_pt(c, s, 0, -24), _pt(c, s, 4, -46), Color("8a5734"), 5.0 * s, true)
			_poly(c, s, [Vector2(4, -36), Vector2(28, -48), Vector2(22, -26)], green)
		"fish":
			draw_circle(_pt(c, s, -6, 0), 30.0 * s, blue)
			_poly(c, s, [Vector2(20, 0), Vector2(52, -24), Vector2(52, 24)], orange)
			draw_circle(_pt(c, s, -22, -8), 5.0 * s, dark)
		"tree":
			draw_rect(Rect2(_pt(c, s, -10, 6), Vector2(20, 48) * s), Color("8a5734"))
			draw_circle(_pt(c, s, 0, -14), 34.0 * s, green)
			draw_circle(_pt(c, s, -22, -2), 20.0 * s, Color("48b858"))
			draw_circle(_pt(c, s, 22, -2), 20.0 * s, Color("48b858"))
		"flower":
			draw_line(_pt(c, s, 0, 12), _pt(c, s, 0, 52), green, 6.0 * s, true)
			for i in range(6):
				var a3 := float(i) * TAU / 6.0
				draw_circle(_pt(c, s, cos(a3) * 20, -12 + sin(a3) * 20), 14.0 * s, Color("ff80aa"))
			draw_circle(_pt(c, s, 0, -12), 13.0 * s, gold)
		"boat":
			_poly(c, s, [Vector2(-52, 16), Vector2(52, 16), Vector2(34, 42), Vector2(-34, 42)], Color("b86f3c"))
			draw_line(_pt(c, s, 0, 16), _pt(c, s, 0, -44), Color("e8edf5"), 4.0 * s, true)
			_poly(c, s, [Vector2(2, -42), Vector2(40, 6), Vector2(2, 6)], Color.WHITE)
		"book":
			draw_style_box(UiKit.style(Color("2870cc"), gold, 10, 3, 0, 0, false), Rect2(_pt(c, s, -42, -36), Vector2(84, 72) * s))
			draw_line(_pt(c, s, 0, -36), _pt(c, s, 0, 36), gold, 4.0 * s, true)
			draw_line(_pt(c, s, -28, -12), _pt(c, s, -8, -12), Color.WHITE, 3.0 * s, true)
			draw_line(_pt(c, s, 8, -12), _pt(c, s, 28, -12), Color.WHITE, 3.0 * s, true)
		"pen":
			_poly(c, s, [Vector2(-40, 36), Vector2(28, -32), Vector2(42, -18), Vector2(-26, 50)], gold)
			_poly(c, s, [Vector2(-46, 46), Vector2(-40, 36), Vector2(-26, 50)], skin)
			draw_circle(_pt(c, s, -44, 44), 3.0 * s, dark)
		"key":
			draw_arc(_pt(c, s, -24, 0), 20.0 * s, 0.0, TAU, 24, gold, 8.0 * s, true)
			draw_line(_pt(c, s, -4, 0), _pt(c, s, 48, 0), gold, 8.0 * s, true)
			draw_line(_pt(c, s, 30, 0), _pt(c, s, 30, 18), gold, 7.0 * s, true)
			draw_line(_pt(c, s, 44, 0), _pt(c, s, 44, 14), gold, 7.0 * s, true)
		"cloud":
			draw_circle(_pt(c, s, -22, 6), 22.0 * s, Color("eaf6ff"))
			draw_circle(_pt(c, s, 4, -8), 28.0 * s, Color.WHITE)
			draw_circle(_pt(c, s, 30, 8), 20.0 * s, Color("dceeff"))
		"butterfly":
			draw_circle(_pt(c, s, -24, -12), 20.0 * s, Color("ff7eb6"))
			draw_circle(_pt(c, s, 24, -12), 20.0 * s, Color("ff7eb6"))
			draw_circle(_pt(c, s, -18, 16), 14.0 * s, gold)
			draw_circle(_pt(c, s, 18, 16), 14.0 * s, gold)
			draw_rect(Rect2(_pt(c, s, -4, -26), Vector2(8, 52) * s), dark)
		"drop":
			_poly(c, s, [Vector2(0, -46), Vector2(30, 10), Vector2(0, 44), Vector2(-30, 10)], blue)
			draw_circle(_pt(c, s, 0, 12), 26.0 * s, blue)
			draw_circle(_pt(c, s, -8, 2), 6.0 * s, Color.WHITE)
		"bird":
			draw_circle(_pt(c, s, 0, 4), 24.0 * s, blue)
			_poly(c, s, [Vector2(-10, 0), Vector2(-46, -24), Vector2(-28, 12)], Color("4498e0"))
			_poly(c, s, [Vector2(20, -4), Vector2(44, 2), Vector2(20, 10)], orange)
			draw_circle(_pt(c, s, 10, -4), 4.0 * s, dark)
		"lion":
			draw_circle(c, 42.0 * s, orange)
			draw_circle(c, 28.0 * s, gold)
			draw_circle(_pt(c, s, -10, -6), 4.0 * s, dark)
			draw_circle(_pt(c, s, 10, -6), 4.0 * s, dark)
			_poly(c, s, [Vector2(-7, 4), Vector2(7, 4), Vector2(0, 14)], dark)
		"camel":
			draw_rect(Rect2(_pt(c, s, -34, -8), Vector2(68, 30) * s), Color("d9a05b"))
			draw_circle(_pt(c, s, 0, -14), 20.0 * s, Color("c88d48"))
			draw_rect(Rect2(_pt(c, s, -28, 20), Vector2(10, 30) * s), Color("b87f3c"))
			draw_rect(Rect2(_pt(c, s, 18, 20), Vector2(10, 30) * s), Color("b87f3c"))
			draw_line(_pt(c, s, 30, -4), _pt(c, s, 44, -30), Color("d9a05b"), 12.0 * s, true)
			draw_circle(_pt(c, s, 48, -32), 10.0 * s, Color("d9a05b"))
		"bread":
			draw_style_box(UiKit.style(Color("e6a856"), Color("a86824"), 24, 3, 0, 0, false), Rect2(_pt(c, s, -48, -22), Vector2(96, 48) * s))
			for x in [-20.0, 0.0, 20.0]:
				draw_line(_pt(c, s, x - 6, -14), _pt(c, s, x + 6, 4), Color("b57228"), 4.0 * s, true)
		"gold":
			_poly(c, s, [Vector2(-46, 26), Vector2(-28, -22), Vector2(28, -22), Vector2(46, 26)], gold)
			draw_circle(_pt(c, s, -10, -8), 8.0 * s, Color.WHITE)
		"bucket":
			_poly(c, s, [Vector2(-32, -22), Vector2(32, -22), Vector2(24, 38), Vector2(-24, 38)], blue)
			draw_arc(_pt(c, s, 0, -22), 26.0 * s, PI, TAU, 20, Color("d4e4f5"), 4.0 * s, true)
		"bulb":
			draw_circle(_pt(c, s, 0, -14), 28.0 * s, gold)
			draw_rect(Rect2(_pt(c, s, -14, 14), Vector2(28, 22) * s), Color("8ea4bc"))
		"envelope":
			draw_style_box(UiKit.style(Color("f4ecd8"), gold, 10, 3, 0, 0, false), Rect2(_pt(c, s, -46, -28), Vector2(92, 58) * s))
			draw_line(_pt(c, s, -44, -26), _pt(c, s, 0, 6), Color("c4a468"), 3.5 * s, true)
			draw_line(_pt(c, s, 44, -26), _pt(c, s, 0, 6), Color("c4a468"), 3.5 * s, true)
		"honey":
			draw_style_box(UiKit.style(Color("ffaa14"), Color("d47800"), 18, 3, 0, 0, false), Rect2(_pt(c, s, -30, -20), Vector2(60, 64) * s))
			draw_rect(Rect2(_pt(c, s, -26, -34), Vector2(52, 16) * s), Color("cc5a24"))
		"eye":
			draw_circle(c, 34.0 * s, Color.WHITE)
			draw_circle(c, 16.0 * s, blue)
			draw_circle(c, 8.0 * s, dark)
			draw_circle(_pt(c, s, -5, -5), 3.5 * s, Color.WHITE)
		"hand":
			draw_circle(_pt(c, s, 0, 12), 26.0 * s, skin)
			for i in range(5):
				var fx := -22.0 + i * 11.0
				var fh := 28.0 if i == 2 else 22.0
				draw_line(_pt(c, s, fx, 0), _pt(c, s, fx, -fh), skin, 9.0 * s, true)
		"lemon":
			draw_circle(c, 30.0 * s, Color("ffea4a"))
			draw_circle(_pt(c, s, -32, 0), 8.0 * s, Color("ffea4a"))
			draw_circle(_pt(c, s, 32, 0), 8.0 * s, Color("ffea4a"))
		_:
			draw_circle(c, 34.0 * s, mint)
			draw_circle(_pt(c, s, 0, -3), 12.0 * s, gold)

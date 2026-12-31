class_name MapOverlay
extends Control

# 100% Arabic Dragon Radar Island Map:
# Sweeping green radar beam, pulsing orange Dragon Ball pings, glowing beacons,
# biome island drawing, and fast-travel buttons for visited zones.

signal travel(zone_id: String)
signal closed

var progress: Dictionary = {}
var map_draw: MapDraw
var card: PanelContainer
var stats_label: Label
var zone_rows: Dictionary = {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.04, 0.09, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	card = UiKit.panel(UiKit.CARD, UiKit.MINT, 34, 4, 28, 20)
	card.custom_minimum_size = Vector2(1460, 968)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	header.custom_minimum_size.y = 64
	col.add_child(header)
	var title := UiKit.label("رادار التنين — خريطة الجزيرة", 38, UiKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	header.add_child(title)
	var close_btn := UiKit.button("إغلاق · M", 24, Vector2(200, 58))
	close_btn.pressed.connect(func(): closed.emit())
	header.add_child(close_btn)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 24)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)

	map_draw = MapDraw.new()
	map_draw.custom_minimum_size = Vector2(820, 820)
	map_draw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_child(map_draw)

	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 12)
	side.custom_minimum_size.x = 520
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(side)
	var caption := UiKit.label("اضغط على أي مكان زرته للسفر إليه فورًا. النقاط البرتقالية اللامعة تشير إلى كرات التنين!", 23, UiKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	side.add_child(caption)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side.add_child(scroll)
	var list_box := VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 5)
	scroll.add_child(list_box)

	for zone in WorldLayout.ZONES:
		var zone_id := str(zone.id)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(490, 72)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		list_box.add_child(btn)
		var lines := VBoxContainer.new()
		lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lines.offset_left = 18
		lines.offset_right = -18
		lines.offset_top = 2
		lines.offset_bottom = -2
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.add_theme_constant_override("separation", -4)
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(lines)
		var ar := UiKit.label("", 22, UiKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
		ar.autowrap_mode = TextServer.AUTOWRAP_OFF
		lines.add_child(ar)
		var status := UiKit.label("", 16, UiKit.MINT, HORIZONTAL_ALIGNMENT_RIGHT)
		status.autowrap_mode = TextServer.AUTOWRAP_OFF
		lines.add_child(status)
		btn.pressed.connect(_on_zone_pressed.bind(zone_id))
		zone_rows[zone_id] = {"button": btn, "ar": ar, "status": status}

	stats_label = UiKit.label("", 22, UiKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	side.add_child(stats_label)

func _on_zone_pressed(zone_id: String) -> void:
	if not bool(progress.get("visited", {}).get(zone_id, false)):
		return
	travel.emit(zone_id)

func open(progress_data: Dictionary, hero_position: Vector3, yaw: float) -> void:
	progress = progress_data
	map_draw.progress_data = progress_data
	map_draw.hero_pos = Vector2(hero_position.x, hero_position.z)
	map_draw.hero_yaw = yaw
	map_draw.queue_redraw()
	_refresh_buttons()
	visible = true

func close() -> void:
	visible = false

func _refresh_buttons() -> void:
	var visited_map: Dictionary = progress.get("visited", {})
	var lit := 0
	for zone in WorldLayout.ZONES:
		var zone_id := str(zone.id)
		var row: Dictionary = zone_rows[zone_id]
		var b: Button = row.button
		var ar: Label = row.ar
		var status: Label = row.status
		var visited := bool(visited_map.get(zone_id, false))
		var mastered := ProgressStore.is_mastered(progress, zone_id)
		if mastered:
			lit += 1
		var accent: Color = zone.color
		if not visited:
			b.disabled = true
			b.add_theme_stylebox_override("disabled", UiKit.style(Color("0d1a2d"), UiKit.BORDER_DARK, 24, 2, 18, 8, false))
			ar.text = "؟  %s" % str(zone.name_ar)
			status.text = "لم تُزَر بعد"
			ar.add_theme_color_override("font_color", Color("7a8ea8"))
			status.add_theme_color_override("font_color", Color("667b96"))
		else:
			b.disabled = false
			b.add_theme_stylebox_override("normal", UiKit.style(Color("14294a"), accent.lightened(0.05), 24, 3, 18, 8))
			b.add_theme_stylebox_override("hover", UiKit.style(Color("1e3c68"), UiKit.GOLD, 24, 4, 18, 8))
			b.add_theme_stylebox_override("pressed", UiKit.style(Color("244c78"), UiKit.MINT, 24, 4, 18, 8))
			ar.text = ("★ " if mastered else "") + str(zone.name_ar)
			status.text = "منارة مضيئة — اضغط للسفر" if mastered else "اضغط للسفر إلى هنا"
			ar.add_theme_color_override("font_color", UiKit.INK)
			status.add_theme_color_override("font_color", UiKit.GOLD if mastered else UiKit.MINT)
	var orbs_found := (progress.get("orbs", []) as Array).size()
	var dbs_found := (progress.get("dragon_balls", []) as Array).size()
	stats_label.text = "المنارات: %d / %d  ·  كرات الكي: %d  ·  كرات التنين: %d / ٧" % [lit, WorldLayout.ZONE_ORDER.size(), orbs_found, dbs_found]


class MapDraw extends Control:
	var progress_data: Dictionary = {}
	var hero_pos := Vector2.ZERO
	var hero_yaw := 0.0
	var pulse := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func _process(delta: float) -> void:
		if visible and is_visible_in_tree():
			pulse += delta
			queue_redraw()

	func _wm(p: Vector2, area: Rect2, s: float) -> Vector2:
		return area.position + (p + Vector2(600.0, 600.0)) * s

	func _blob(area: Rect2, s: float, base: float, bump_a: float, bump_b: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in range(96):
			var ang := TAU * float(i) / 96.0
			var r := base + bump_a * sin(ang * 3.0 + 0.6) + bump_b * sin(ang * 7.0 + 1.9)
			pts.append(_wm(Vector2(cos(ang), sin(ang)) * r, area, s))
		return pts

	func _draw() -> void:
		var full := Rect2(Vector2.ZERO, size)
		draw_style_box(UiKit.style(Color("092420"), Color("38c89e"), 32, 4, 0, 0, false), full)
		var area := Rect2(Vector2(10, 10), size - Vector2(20, 20))
		draw_style_box(UiKit.style(Color("0b3042"), Color("227a7a"), 26, 2, 0, 0, false), area)
		var s := minf(area.size.x, area.size.y) / 1200.0
		var ox := (area.size.x - 1200.0 * s) * 0.5
		var oy := (area.size.y - 1200.0 * s) * 0.5
		var paint_area := Rect2(area.position + Vector2(ox, oy), Vector2(1200.0 * s, 1200.0 * s))

		# Island terrain (expanded 560m radius)
		draw_colored_polygon(_blob(paint_area, s, 565.0, 16.0, 9.0), Color("d9bd7e"))
		draw_colored_polygon(_blob(paint_area, s, 542.0, 16.0, 9.0), Color("288c66"))
		draw_colored_polygon(_blob(paint_area, s, 440.0, 13.0, 7.0), Color("207456"))

		# Dragon Radar grid lines
		for gi in range(1, 8):
			var gx := area.position.x + area.size.x * (float(gi) / 8.0)
			var gy := area.position.y + area.size.y * (float(gi) / 8.0)
			draw_line(Vector2(gx, area.position.y), Vector2(gx, area.end.y), Color(0.4, 1.0, 0.78, 0.14), 1.5)
			draw_line(Vector2(area.position.x, gy), Vector2(area.end.x, gy), Color(0.4, 1.0, 0.78, 0.14), 1.5)

		# Lake and bridge
		var lake := PackedVector2Array()
		for i in range(48):
			var la := TAU * float(i) / 48.0
			lake.append(_wm(WorldLayout.BRIDGE_CENTER + Vector2(cos(la) * WorldLayout.LAKE_RX, sin(la) * WorldLayout.LAKE_RZ), paint_area, s))
		draw_colored_polygon(lake, Color("1e78b8"))
		var b0 := _wm(WorldLayout.BRIDGE_CENTER + Vector2(-WorldLayout.BRIDGE_SPAN, 0.0), paint_area, s)
		var b1 := _wm(WorldLayout.BRIDGE_CENTER + Vector2(WorldLayout.BRIDGE_SPAN, 0.0), paint_area, s)
		draw_line(b0, b1, Color("f0d494"), 7.0 * s, true)

		# Trails
		for zone_id in WorldLayout.TRAILS:
			var pts := PackedVector2Array()
			for wp in WorldLayout.TRAILS[zone_id]:
				pts.append(_wm(wp, paint_area, s))
			if pts.size() >= 2:
				draw_polyline(pts, Color(0.98, 0.88, 0.62, 0.75), 4.5, true)

		# Sweeping radar line
		var rc := paint_area.position + paint_area.size * 0.5
		var rr := paint_area.size.x * 0.48
		var sweep_a := pulse * 1.15
		draw_line(rc, rc + Vector2(cos(sweep_a), sin(sweep_a)) * rr, Color(0.45, 1.0, 0.72, 0.52), 3.0, true)

		# Uncollected Dragon Ball pulsing radar pings!
		var dbs_found: Array = progress_data.get("dragon_balls", []) if progress_data.get("dragon_balls") is Array else []
		var db_spots := WorldLayout.dragon_ball_spots()
		for i in range(db_spots.size()):
			var db_id := "db_%d" % (i + 1)
			if dbs_found.has(db_id):
				continue
			var dp := _wm(db_spots[i], paint_area, s)
			var pr := 10.0 + fmod(pulse * 22.0 + float(i) * 4.0, 16.0)
			var pa := 1.0 - (pr - 10.0) / 16.0
			draw_arc(dp, pr, 0.0, TAU, 24, Color(1.0, 0.78, 0.2, pa * 0.8), 2.5, true)
			draw_circle(dp, 8.0, Color("ff9e14"))
			draw_circle(dp, 3.0, Color("e61c24"))

		# Zones
		var f := UiKit.font()
		var visited_map: Dictionary = progress_data.get("visited", {})
		for zone in WorldLayout.ZONES:
			var zone_id := str(zone.id)
			var pos := _wm(zone.center, paint_area, s)
			var visited := bool(visited_map.get(zone_id, false))
			var mastered := ProgressStore.is_mastered(progress_data, zone_id)
			var col: Color = zone.color if visited else Color("5a6e82")
			var r := 32.0
			draw_circle(pos + Vector2(0, 3), r + 2.0, Color(0.0, 0.0, 0.0, 0.35))
			draw_circle(pos, r, col.darkened(0.42 if visited else 0.25))
			draw_arc(pos, r, 0.0, TAU, 40, col.lightened(0.32) if visited else Color("7c90a4"), 4.0, true)
			if mastered:
				draw_arc(pos, r + 9.0 + sin(pulse * 2.6) * 2.5, 0.0, TAU, 44, Color("ffe38a"), 4.0, true)
				draw_string(f, Vector2(pos.x - 60.0, pos.y - r - 10.0), "★", HORIZONTAL_ALIGNMENT_CENTER, 120.0, 26, UiKit.GOLD)
			var glyph := str(zone.icon) if visited else "؟"
			draw_string(f, Vector2(pos.x - 40.0, pos.y + 13.0), glyph, HORIZONTAL_ALIGNMENT_CENTER, 80.0, 36, UiKit.INK if visited else Color("a9b8ca"))
			var label := str(zone.name_ar)
			var pill := Rect2(pos.x - 94.0, pos.y + r + 8.0, 188.0, 28.0)
			draw_style_box(UiKit.style(Color(0.03, 0.08, 0.16, 0.82), col.darkened(0.1), 10, 1, 0, 0, false), pill)
			draw_string(f, Vector2(pos.x - 94.0, pos.y + r + 29.0), label, HORIZONTAL_ALIGNMENT_CENTER, 188.0, 18, Color("eef6ff") if visited else Color("9fb0c4"))

		# Goku marker
		if hero_pos.length() < 595.0:
			var hp := _wm(hero_pos, paint_area, s)
			var dir := Vector2(-sin(hero_yaw), -cos(hero_yaw))
			if dir.length() < 0.01:
				dir = Vector2(0.0, 1.0)
			var perp := Vector2(-dir.y, dir.x)
			draw_arc(hp, 22.0 + 3.0 * sin(pulse * 3.2), 0.0, TAU, 30, Color(1.0, 0.95, 0.72, 0.88), 3.0, true)
			var tip := hp + dir * 20.0
			var base_l := hp - dir * 11.0 + perp * 11.0
			var base_r := hp - dir * 11.0 - perp * 11.0
			draw_colored_polygon(PackedVector2Array([tip, base_l, base_r]), Color.WHITE)
			draw_polyline(PackedVector2Array([tip, base_l, base_r, tip]), UiKit.ORANGE, 3.0, true)

		# Compass North badge
		var cx := area.end.x - 36.0
		var cy := area.position.y + 38.0
		draw_circle(Vector2(cx, cy), 22.0, Color(0.03, 0.08, 0.15, 0.80))
		draw_arc(Vector2(cx, cy), 22.0, 0.0, TAU, 26, Color(0.5, 1.0, 0.8, 0.6), 2.0, true)
		draw_string(f, Vector2(cx - 20.0, cy + 8.0), "ش", HORIZONTAL_ALIGNMENT_CENTER, 40.0, 22, UiKit.GOLD)

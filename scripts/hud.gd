class_name GameHud
extends Control

# 100% Arabic Dragon Ball HUD:
# - Hero status card (Active Goku form pill, Ki orbs counter, 7 Dragon Balls tracker)
# - Top-center directional landmark compass & zone arrival banners
# - Action buttons (التحوّلات، الخريطة، تابع الجولة، الوالدان)
# - Interactive station prompt & toggleable compact keycap strip

signal map_requested
signal parent_requested
signal interact_requested
signal continue_requested
signal transform_requested
signal shenron_requested

const PARENT_HOLD_SECONDS := 3.0
const PARENT_LABEL := "اضغط مطوّلاً: الوالدان"

var status_card: PanelContainer
var form_pill: PanelContainer
var form_label: Label
var orb_icon: Label
var orb_label: Label
var orb_count := 0
var orb_total := 0
var db_dots: Array = []
var db_count := 0

var zone_chip: PanelContainer
var zone_label: Label
var compass: LandmarkCompass
var banner: PanelContainer
var banner_title: Label
var banner_tag: Label
var banner_tween: Tween
var toast_chip: PanelContainer
var toast_label: Label
var toast_tween: Tween

var top_buttons: HBoxContainer
var continue_row: HBoxContainer
var continue_btn: Button
var shenron_btn: Button
var transform_btn: Button
var map_btn: Button
var parent_btn: Button
var interact_btn: Button
var controls_panel: PanelContainer
var banner_box: VBoxContainer
var aim_reticle: AimReticle
var aim_reticle_pref := false

var holding_parent := false
var parent_hold_started := -1.0
var overlay_open := false
var controls_pref := true

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()

func _build() -> void:
	# --- Top-Left Hero Status Card (Goku Form + Ki Orbs + 7 Dragon Balls)
	status_card = UiKit.panel(UiKit.CARD, UiKit.GOLD, 26, 3, 18, 12)
	status_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_card.position = Vector2(22, 18)
	add_child(status_card)
	var sc_col := VBoxContainer.new()
	sc_col.add_theme_constant_override("separation", 6)
	sc_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_card.add_child(sc_col)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc_col.add_child(top_row)

	form_pill = UiKit.panel(Color("24406e"), UiKit.ORANGE, 16, 2, 12, 3)
	form_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	form_label = UiKit.label("غوكو العادي", 20, UiKit.GOLD)
	form_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	form_pill.add_child(form_label)
	top_row.add_child(form_pill)

	orb_icon = UiKit.label("✦", 28, UiKit.GOLD, HORIZONTAL_ALIGNMENT_CENTER, false)
	top_row.add_child(orb_icon)
	orb_label = UiKit.label("0 / 0 كي", 24, UiKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	orb_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	top_row.add_child(orb_label)

	# 7 Dragon Balls Tracker Row
	var db_row := HBoxContainer.new()
	db_row.add_theme_constant_override("separation", 7)
	db_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sc_col.add_child(db_row)
	var db_lbl := UiKit.label("كرات التنين:", 18, UiKit.SOFT)
	db_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	db_row.add_child(db_lbl)
	for i in range(7):
		var dot := DbDot.new()
		dot.custom_minimum_size = Vector2(22, 22)
		dot.star_num = i + 1
		db_row.add_child(dot)
		db_dots.append(dot)

	# --- Top-Center Stack: Compass + Zone Chip + Banner + Toast
	banner_box = VBoxContainer.new()
	banner_box.anchor_left = 0.5
	banner_box.anchor_right = 0.5
	banner_box.offset_left = -460.0
	banner_box.offset_right = 460.0
	banner_box.offset_top = 14.0
	banner_box.offset_bottom = 360.0
	banner_box.add_theme_constant_override("separation", 8)
	banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner_box)

	compass = LandmarkCompass.new()
	compass.custom_minimum_size = Vector2(460, 42)
	compass.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	banner_box.add_child(compass)

	zone_chip = UiKit.panel(UiKit.CARD, UiKit.BORDER, 24, 2, 22, 5)
	zone_chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	zone_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_box.add_child(zone_chip)
	zone_label = UiKit.label("", 25, UiKit.INK)
	zone_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	zone_chip.add_child(zone_label)

	banner = UiKit.panel(UiKit.CARD, UiKit.GOLD, 28, 3, 30, 14)
	banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.visible = false
	banner.modulate.a = 0.0
	banner_box.add_child(banner)
	var banner_col := VBoxContainer.new()
	banner_col.add_theme_constant_override("separation", 2)
	banner_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(banner_col)
	banner_title = UiKit.label("", 44, UiKit.GOLD)
	banner_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	banner_col.add_child(banner_title)
	banner_tag = UiKit.label("", 26, UiKit.MINT)
	banner_tag.autowrap_mode = TextServer.AUTOWRAP_OFF
	banner_col.add_child(banner_tag)

	toast_chip = UiKit.panel(UiKit.CARD_SOFT, UiKit.MINT, 24, 2, 26, 8)
	toast_chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	toast_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_chip.visible = false
	toast_chip.modulate.a = 0.0
	banner_box.add_child(toast_chip)
	toast_label = UiKit.label("", 26, UiKit.INK)
	toast_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	toast_chip.add_child(toast_label)

	# --- Top-Right Action Buttons
	top_buttons = HBoxContainer.new()
	top_buttons.anchor_left = 1.0
	top_buttons.anchor_right = 1.0
	top_buttons.offset_left = -740.0
	top_buttons.offset_right = -22.0
	top_buttons.offset_top = 18.0
	top_buttons.offset_bottom = 86.0
	top_buttons.alignment = BoxContainer.ALIGNMENT_END
	top_buttons.add_theme_constant_override("separation", 10)
	add_child(top_buttons)

	transform_btn = UiKit.button("التحوّلات (T)", 22, Vector2(180, 62), UiKit.ORANGE)
	transform_btn.pressed.connect(func(): transform_requested.emit())
	top_buttons.add_child(transform_btn)

	map_btn = UiKit.button("الخريطة (M)", 22, Vector2(170, 62), UiKit.SKY)
	map_btn.pressed.connect(func(): map_requested.emit())
	top_buttons.add_child(map_btn)

	parent_btn = UiKit.button(PARENT_LABEL, 21, Vector2(246, 62))
	parent_btn.button_down.connect(_on_parent_down)
	parent_btn.button_up.connect(_on_parent_up)
	top_buttons.add_child(parent_btn)

	# Continue button below top-right
	continue_row = HBoxContainer.new()
	continue_row.anchor_left = 1.0
	continue_row.anchor_right = 1.0
	continue_row.offset_left = -380.0
	continue_row.offset_right = -22.0
	continue_row.offset_top = 92.0
	continue_row.offset_bottom = 156.0
	continue_row.alignment = BoxContainer.ALIGNMENT_END
	add_child(continue_row)
	continue_btn = UiKit.button("تابع الجولة", 22, Vector2(310, 60), UiKit.MINT)
	continue_btn.visible = false
	continue_btn.add_theme_stylebox_override("normal", UiKit.style(Color("164d52"), UiKit.MINT, 22, 3, 16, 8))
	continue_btn.pressed.connect(func(): continue_requested.emit())
	continue_row.add_child(continue_btn)

	# Shenron ready button (appears under status card once all 7 Dragon Balls gathered)
	shenron_btn = UiKit.button("🐉 استدعِ شينرون! (H)", 22, Vector2(260, 56), UiKit.GOLD)
	shenron_btn.position = Vector2(22, 126)
	shenron_btn.add_theme_stylebox_override("normal", UiKit.style(Color("0e3d28"), UiKit.GOLD, 20, 3, 16, 6))
	shenron_btn.add_theme_stylebox_override("hover", UiKit.style(Color("165c3a"), UiKit.MINT, 20, 3, 16, 6))
	shenron_btn.visible = false
	shenron_btn.pressed.connect(func(): shenron_requested.emit())
	add_child(shenron_btn)

	# Subtle center aiming reticle (visible only while mouse is captured in exploration)
	aim_reticle = AimReticle.new()
	aim_reticle.name = "AimReticle"
	aim_reticle.anchor_left = 0.5
	aim_reticle.anchor_right = 0.5
	aim_reticle.anchor_top = 0.5
	aim_reticle.anchor_bottom = 0.5
	aim_reticle.offset_left = -18.0
	aim_reticle.offset_right = 18.0
	aim_reticle.offset_top = -18.0
	aim_reticle.offset_bottom = 18.0
	aim_reticle.visible = false
	add_child(aim_reticle)

	# --- Bottom-Center Interactive Station Prompt
	interact_btn = UiKit.button("", 30, Vector2(680, 76), UiKit.GOLD)
	interact_btn.anchor_left = 0.5
	interact_btn.anchor_right = 0.5
	interact_btn.anchor_top = 1.0
	interact_btn.anchor_bottom = 1.0
	interact_btn.offset_left = -340.0
	interact_btn.offset_right = 340.0
	interact_btn.offset_top = -176.0
	interact_btn.offset_bottom = -100.0
	interact_btn.add_theme_stylebox_override("normal", UiKit.style(Color("183862"), UiKit.GOLD, 30, 4, 22, 8))
	interact_btn.add_theme_stylebox_override("hover", UiKit.style(Color("224d82"), UiKit.MINT, 30, 4, 22, 8))
	interact_btn.visible = false
	interact_btn.pressed.connect(func(): interact_requested.emit())
	add_child(interact_btn)

	# --- Sleek Bottom Keycap Strip
	controls_panel = UiKit.panel(Color(0.03, 0.06, 0.13, 0.72), Color(0.38, 0.56, 0.78, 0.42), 20, 2, 22, 8)
	controls_panel.anchor_left = 0.5
	controls_panel.anchor_right = 0.5
	controls_panel.anchor_top = 1.0
	controls_panel.anchor_bottom = 1.0
	controls_panel.offset_left = -820.0
	controls_panel.offset_right = 820.0
	controls_panel.offset_top = -72.0
	controls_panel.offset_bottom = -16.0
	controls_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(controls_panel)
	var keys_row := HBoxContainer.new()
	keys_row.alignment = BoxContainer.ALIGNMENT_CENTER
	keys_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	keys_row.add_theme_constant_override("separation", 14)
	keys_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls_panel.add_child(keys_row)
	keys_row.add_child(UiKit.keycap("WASD", "تحرّك"))
	keys_row.add_child(UiKit.keycap("الفأرة", "نظر/كي", UiKit.SKY))
	keys_row.add_child(UiKit.keycap("Space×2", "طيران"))
	keys_row.add_child(UiKit.keycap("F", "كاميهاميها", UiKit.SKY))
	keys_row.add_child(UiKit.keycap("R", "غينكي داما", UiKit.MINT))
	keys_row.add_child(UiKit.keycap("V", "انتقال", UiKit.VIOLET))
	keys_row.add_child(UiKit.keycap("G", "شحن", UiKit.ORANGE))
	keys_row.add_child(UiKit.keycap("T", "تحوّل", UiKit.GOLD))
	keys_row.add_child(UiKit.keycap("E", "تفاعل", UiKit.MINT))
	keys_row.add_child(UiKit.keycap("M", "رادار"))

func _process(_delta: float) -> void:
	if holding_parent and not overlay_open:
		var elapsed := Time.get_ticks_msec() / 1000.0 - parent_hold_started
		if elapsed >= PARENT_HOLD_SECONDS:
			holding_parent = false
			parent_hold_started = -1.0
			parent_btn.text = PARENT_LABEL
			parent_requested.emit()
		else:
			parent_btn.text = "استمر بالضغط… %.1f ث" % (PARENT_HOLD_SECONDS - elapsed)

func _on_parent_down() -> void:
	if overlay_open:
		return
	holding_parent = true
	parent_hold_started = Time.get_ticks_msec() / 1000.0

func _on_parent_up() -> void:
	holding_parent = false
	parent_hold_started = -1.0
	parent_btn.text = PARENT_LABEL

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func set_overlay_open(open: bool) -> void:
	overlay_open = open
	controls_panel.visible = (not open) and controls_pref
	top_buttons.visible = not open
	continue_row.visible = not open
	status_card.visible = not open
	banner_box.visible = not open
	if open:
		holding_parent = false
		parent_hold_started = -1.0
		parent_btn.text = PARENT_LABEL
		interact_btn.visible = false
		shenron_btn.visible = false
		if aim_reticle != null:
			aim_reticle.visible = false
	else:
		shenron_btn.visible = db_count >= 7
		if aim_reticle != null:
			aim_reticle.visible = aim_reticle_pref

func set_aim_reticle(show_reticle: bool) -> void:
	aim_reticle_pref = show_reticle
	if aim_reticle != null:
		aim_reticle.visible = show_reticle and not overlay_open

func set_orbs(count: int, total: int, pop: bool = false) -> void:
	orb_count = count
	orb_total = total
	orb_label.text = "%d / %d كي" % [count, total]
	if pop:
		UiKit.pop(orb_icon, 0.45, 0.16)
		UiKit.pop(orb_label, 0.16, 0.16)

func set_dragon_balls(collected_ids: Array) -> void:
	db_count = collected_ids.size()
	for i in range(db_dots.size()):
		var dot: DbDot = db_dots[i]
		dot.found = collected_ids.has("db_%d" % (i + 1))
		dot.queue_redraw()
	if shenron_btn != null:
		shenron_btn.visible = (db_count >= 7) and not overlay_open

func set_form(form_id: String) -> void:
	var f := GokuForms.by_id(form_id)
	form_label.text = str(f.name_ar)
	var bcol: Color = f.badge_color
	form_pill.add_theme_stylebox_override("panel", UiKit.style(bcol.darkened(0.6), bcol.lightened(0.25), 16, 2, 12, 3, false))
	form_label.add_theme_color_override("font_color", bcol.lightened(0.55))

func update_compass(hero_pos: Vector3, cam_yaw: float) -> void:
	if compass != null and not overlay_open:
		compass.hero_pos = Vector2(hero_pos.x, hero_pos.z)
		compass.cam_yaw = cam_yaw
		compass.queue_redraw()

func show_zone(zone: Dictionary, with_banner: bool = true) -> void:
	zone_label.text = str(zone.get("name_ar", "دروب الجزيرة"))
	var accent: Color = zone.get("color", UiKit.GOLD)
	zone_chip.add_theme_stylebox_override("panel", UiKit.style(UiKit.CARD, accent.lightened(0.05), 24, 3, 22, 5))
	if not with_banner or zone.is_empty():
		return
	banner_title.text = str(zone.get("name_ar", ""))
	banner_tag.text = str(zone.get("tag_ar", ""))
	banner.add_theme_stylebox_override("panel", UiKit.style(UiKit.CARD, accent.lightened(0.18), 28, 3, 30, 14))
	if banner_tween != null and banner_tween.is_valid():
		banner_tween.kill()
	banner.visible = true
	banner.modulate.a = 0.0
	banner_tween = create_tween()
	banner_tween.tween_property(banner, "modulate:a", 1.0, 0.28)
	banner_tween.tween_interval(3.2)
	banner_tween.tween_property(banner, "modulate:a", 0.0, 0.55)
	banner_tween.tween_callback(func(): banner.visible = false)

func toast(text: String, color: Color = UiKit.GOLD, duration: float = 2.8) -> void:
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", color)
	toast_chip.add_theme_stylebox_override("panel", UiKit.style(UiKit.CARD_SOFT, color.lightened(0.1), 24, 2, 26, 8))
	if toast_tween != null and toast_tween.is_valid():
		toast_tween.kill()
	toast_chip.visible = true
	toast_chip.modulate.a = 0.0
	toast_tween = create_tween()
	toast_tween.tween_property(toast_chip, "modulate:a", 1.0, 0.22)
	toast_tween.tween_interval(duration)
	toast_tween.tween_property(toast_chip, "modulate:a", 0.0, 0.5)
	toast_tween.tween_callback(func(): toast_chip.visible = false)

func set_station_prompt(text: String, accent: Color = UiKit.GOLD) -> void:
	if text == "":
		interact_btn.visible = false
		return
	interact_btn.text = text
	interact_btn.add_theme_stylebox_override("normal", UiKit.style(Color("183862"), accent.lightened(0.15), 30, 4, 22, 8))
	interact_btn.visible = true

func set_continue(available: bool, text: String = "") -> void:
	continue_btn.visible = available
	if available and text != "":
		continue_btn.text = text

func set_controls_visible(show_controls: bool) -> void:
	controls_pref = show_controls
	if not overlay_open:
		controls_panel.visible = show_controls


class DbDot extends Control:
	var star_num := 1
	var found := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		if found:
			draw_circle(c, r + 2, Color(1.0, 0.68, 0.1, 0.45))
			draw_circle(c, r, Color("ff9e18"))
			draw_circle(c + Vector2(-2.5, -2.5), r * 0.35, Color("fff0a8"))
			draw_circle(c, 2.6, Color("e61c24"))
		else:
			draw_circle(c, r, Color("13243e"))
			draw_arc(c, r, 0.0, TAU, 16, Color("3c5a80"), 1.8, true)


class LandmarkCompass extends Control:
	var hero_pos := Vector2.ZERO
	var cam_yaw := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_style_box(UiKit.style(Color(0.04, 0.08, 0.18, 0.72), Color(0.35, 0.55, 0.80, 0.5), 18, 2, 0, 0, false), Rect2(Vector2.ZERO, size))
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		var f := UiKit.font()
		draw_line(Vector2(cx, 6), Vector2(cx, size.y - 6), Color(1.0, 0.85, 0.35, 0.45), 2.0)
		for zone in WorldLayout.ZONES:
			var center: Vector2 = zone.center
			var delta := center - hero_pos
			if delta.length() < 20.0:
				continue
			var target_yaw := atan2(-delta.x, -delta.y)
			var rel := wrapf(target_yaw - cam_yaw, -PI, PI)
			if absf(rel) > 1.35:
				continue
			var px := cx - (rel / 1.35) * (size.x * 0.42)
			var col: Color = zone.color
			draw_circle(Vector2(px, cy), 13.0, col.darkened(0.35))
			draw_arc(Vector2(px, cy), 13.0, 0.0, TAU, 18, col.lightened(0.35), 2.0, true)
			draw_string(f, Vector2(px - 14, cy + 7), str(zone.icon), HORIZONTAL_ALIGNMENT_CENTER, 28, 17, UiKit.INK)


class AimReticle extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		draw_arc(c, 11.0, 0.0, TAU, 24, Color(1.0, 0.96, 0.72, 0.78), 2.0, true)
		draw_circle(c, 2.2, Color(0.35, 0.92, 1.0, 0.92))
		for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			draw_line(c + d * 13.0, c + d * 17.0, Color(1.0, 0.96, 0.72, 0.70), 2.0, true)

class_name TransformOverlay
extends Control

# 100% Arabic Transformation Selector displaying all 11 Goku forms with
# custom-drawn glowing aura emblems, unlock requirements, and instant click-to-transform.

signal form_selected(form_id: String)
signal closed

var progress: Dictionary = {}
var current_form := "base"
var grid: GridContainer
var count_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.035, 0.09, 0.76)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var card := UiKit.panel(UiKit.CARD, UiKit.GOLD, 34, 4, 30, 22)
	card.custom_minimum_size = Vector2(1560, 960)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	header.custom_minimum_size.y = 64
	col.add_child(header)

	var title := UiKit.label("تحوّلات غوكو الأسطورية (١١ تحوّلاً)", 38, UiKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	header.add_child(title)

	count_label = UiKit.label("", 26, UiKit.MINT, HORIZONTAL_ALIGNMENT_CENTER)
	count_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	header.add_child(count_label)

	var close_btn := UiKit.button("إغلاق · Esc", 24, Vector2(200, 58))
	close_btn.pressed.connect(func(): closed.emit())
	header.add_child(close_btn)

	var sub := UiKit.label("اضغط على أي تحوّل مفتوح للتحوّل فورًا، أو استخدم الأرقام ١–٩ و٠ و− أثناء اللعب.", 22, UiKit.SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	col.add_child(sub)

	grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(grid)

func open(progress_data: Dictionary, active_form: String) -> void:
	progress = progress_data
	current_form = active_form
	_populate()
	visible = true

func close() -> void:
	visible = false

func _populate() -> void:
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()

	var unlocked_count := 0
	for f in GokuForms.FORMS:
		var fid := str(f.id)
		var is_open := GokuForms.is_unlocked(progress, fid)
		var is_active := (fid == current_form)
		if is_open:
			unlocked_count += 1

		var badge: Color = f.badge_color
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(360, 224)
		btn.focus_mode = Control.FOCUS_NONE
		btn.disabled = not is_open
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if is_open else Control.CURSOR_ARROW
		var border := UiKit.GOLD if is_active else (badge.lightened(0.25) if is_open else UiKit.BORDER_DARK)
		var fill := Color("1a365e") if is_active else (Color("122647") if is_open else Color("0d182b"))
		btn.add_theme_stylebox_override("normal", UiKit.style(fill, border, 26, 5 if is_active else 3, 14, 12))
		btn.add_theme_stylebox_override("hover", UiKit.style(fill.lightened(0.12), UiKit.GOLD, 26, 4, 14, 12))
		btn.add_theme_stylebox_override("pressed", UiKit.style(fill.lightened(0.2), UiKit.MINT, 26, 4, 14, 12))
		btn.add_theme_stylebox_override("disabled", UiKit.style(Color("0b1526"), UiKit.BORDER_DARK, 26, 2, 14, 12, false))
		btn.pressed.connect(func():
			if is_open:
				form_selected.emit(fid))

		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.offset_left = 14
		vb.offset_right = -14
		vb.offset_top = 10
		vb.offset_bottom = -10
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vb)

		# Custom aura emblem
		var emblem := FormEmblem.new()
		emblem.custom_minimum_size = Vector2(76, 76)
		emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		emblem.form_data = f
		emblem.locked = not is_open
		vb.add_child(emblem)

		var name_lbl := UiKit.label(str(f.name_ar), 24, UiKit.GOLD if is_active else (UiKit.INK if is_open else Color("6f849e")))
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		vb.add_child(name_lbl)

		var sub_txt := ""
		var sub_col := UiKit.MINT
		if is_active:
			sub_txt = "★ مُفعّل الآن  [%s]" % str(f.hotkey)
			sub_col = UiKit.GOLD
		elif is_open:
			sub_txt = "%s  [%s]" % [str(f.tag_ar), str(f.hotkey)]
			sub_col = UiKit.MINT
		else:
			sub_txt = "🔒 " + str(f.unlock_desc_ar)
			sub_col = UiKit.CORAL
		var sub_lbl := UiKit.label(sub_txt, 17, sub_col)
		vb.add_child(sub_lbl)

		grid.add_child(btn)

	count_label.text = "المفتوح: %d / ١١" % unlocked_count


class FormEmblem extends Control:
	var form_data: Dictionary = {}
	var locked := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.42
		if form_data.is_empty():
			return
		var a_out: Color = Color("3c4f68") if locked else form_data.aura_outer
		var h_col: Color = Color("4f6078") if locked else form_data.hair_color
		var e_col: Color = Color("6b7c92") if locked else form_data.eye_color
		if not locked:
			draw_circle(c, r + 6, Color(a_out.r, a_out.g, a_out.b, 0.34))
		draw_circle(c, r, a_out.darkened(0.45))
		draw_arc(c, r, 0.0, TAU, 28, a_out.lightened(0.25), 3.0, true)
		# Spiky hair silhouette
		var style := str(form_data.get("hair_style", "base"))
		var top_y := -30.0 if style == "ssj2" else (-26.0 if style == "ssj" else -22.0)
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-20, 4), c + Vector2(-24, -12), c + Vector2(-10, -10),
			c + Vector2(-6, top_y), c + Vector2(0, -14), c + Vector2(8, top_y),
			c + Vector2(12, -10), c + Vector2(24, -12), c + Vector2(20, 6)
		]), h_col)
		if not locked:
			draw_circle(c + Vector2(-5, 6), 3.0, e_col)
			draw_circle(c + Vector2(5, 6), 3.0, e_col)

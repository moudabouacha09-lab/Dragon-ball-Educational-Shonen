class_name UiKit
extends RefCounted

# Dragon Ball Hero Worlds 2D Design System — 100% Arabic RTL ready.
# Rich twilight glass panels, luminous gold rims, soft drop shadows, tactile energy buttons.

const FONT_PATH := "res://assets/NotoNaskhArabic-Regular.ttf"
const INK := Color("f7fbff")
const SOFT := Color("cfe0f5")
const MUTED := Color("9ab4d4")
const GOLD := Color("ffd454")
const ORANGE := Color("ff8c24")
const MINT := Color("56e6c8")
const CORAL := Color("ff8278")
const SKY := Color("6cc8ff")
const VIOLET := Color("b48cff")
const DEEP := Color(0.028, 0.055, 0.12, 0.80)
const CARD := Color(0.055, 0.102, 0.215, 0.94)
const CARD_SOFT := Color(0.088, 0.158, 0.305, 0.92)
const BUTTON := Color("163058")
const BUTTON_HOVER := Color("204578")
const BORDER := Color("4874a8")
const BORDER_DARK := Color("243b5c")

static var _cached_font: Font = null

static func font() -> Font:
	if _cached_font == null:
		_cached_font = load(FONT_PATH) as Font
	return _cached_font

static func style(fill: Color, border: Color, radius: int = 24, border_w: int = 3, pad_h: int = 20, pad_v: int = 12, shadow: bool = true) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_h
	s.content_margin_right = pad_h
	s.content_margin_top = pad_v
	s.content_margin_bottom = pad_v
	s.anti_aliasing = true
	if shadow:
		s.shadow_color = Color(0.0, 0.02, 0.08, 0.42)
		s.shadow_size = 10
		s.shadow_offset = Vector2(0, 4)
	return s

static func label(text: String, size: int, color: Color = INK, align: int = HORIZONTAL_ALIGNMENT_CENTER, rtl: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0.0, 0.02, 0.08, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if rtl:
		l.text_direction = Control.TEXT_DIRECTION_RTL
	return l

static func button(text: String, size: int = 26, min_size: Vector2 = Vector2(180, 62), accent: Color = BORDER) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", GOLD)
	b.add_theme_color_override("font_pressed_color", MINT)
	b.add_theme_color_override("font_focus_color", INK)
	b.add_theme_color_override("font_disabled_color", Color("6b829e"))
	b.add_theme_stylebox_override("normal", style(BUTTON, accent, 22, 3, 18, 8))
	b.add_theme_stylebox_override("hover", style(BUTTON_HOVER, GOLD, 22, 3, 18, 8))
	b.add_theme_stylebox_override("pressed", style(Color("285482"), MINT, 22, 3, 18, 8))
	b.add_theme_stylebox_override("disabled", style(Color("0f1e36"), BORDER_DARK, 22, 2, 18, 8, false))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

static func choice_button(text: String, font_size: int, min_size: Vector2) -> Button:
	var b := button(text, font_size, min_size, Color("4b7cb5"))
	b.add_theme_stylebox_override("normal", style(Color("16305a"), Color("4b7cb5"), 28, 4, 20, 12))
	b.add_theme_stylebox_override("hover", style(Color("21467e"), GOLD, 28, 4, 20, 12))
	b.add_theme_stylebox_override("pressed", style(Color("275488"), MINT, 28, 4, 20, 12))
	return b

static func panel(fill: Color = CARD, border: Color = BORDER, radius: int = 28, border_w: int = 3, pad_h: int = 24, pad_v: int = 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style(fill, border, radius, border_w, pad_h, pad_v))
	return p

static func keycap(key_text: String, desc_text: String, key_color: Color = GOLD) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.add_theme_stylebox_override("panel", style(Color("1c3154"), key_color, 10, 2, 10, 2, false))
	var kl := label(key_text, 17, key_color, HORIZONTAL_ALIGNMENT_CENTER, false)
	kl.autowrap_mode = TextServer.AUTOWRAP_OFF
	cap.add_child(kl)
	row.add_child(cap)
	var dl := label(desc_text, 18, SOFT, HORIZONTAL_ALIGNMENT_CENTER, true)
	dl.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(dl)
	return row

static func mark_choice(btn: Button, state: String) -> void:
	match state:
		"good":
			btn.add_theme_stylebox_override("normal", style(Color("16625c"), MINT, 28, 5, 20, 12))
			btn.add_theme_stylebox_override("disabled", style(Color("16625c"), MINT, 28, 5, 20, 12))
			btn.add_theme_color_override("font_disabled_color", Color("f0fffa"))
		"oops":
			btn.add_theme_stylebox_override("normal", style(Color("522c3c"), CORAL, 28, 4, 20, 12))
			btn.add_theme_stylebox_override("hover", style(Color("613548"), GOLD, 28, 4, 20, 12))
		"dim":
			btn.add_theme_stylebox_override("normal", style(Color("11223b"), BORDER_DARK, 28, 3, 20, 12, false))
			btn.add_theme_stylebox_override("disabled", style(Color("11223b"), BORDER_DARK, 28, 3, 20, 12, false))
			btn.add_theme_color_override("font_disabled_color", Color("7a94b4"))
		_:
			btn.add_theme_stylebox_override("normal", style(Color("16305a"), Color("4b7cb5"), 28, 4, 20, 12))
			btn.add_theme_stylebox_override("hover", style(Color("21467e"), GOLD, 28, 4, 20, 12))
			btn.add_theme_stylebox_override("disabled", style(Color("16305a"), Color("4b7cb5"), 28, 4, 20, 12))
			btn.add_theme_color_override("font_disabled_color", INK)

static func pop(node: CanvasItem, amount: float = 0.14, time: float = 0.20) -> void:
	if node == null or not node.is_inside_tree():
		return
	node.pivot_offset = node.size * 0.5
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2.ONE * (1.0 + amount), time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

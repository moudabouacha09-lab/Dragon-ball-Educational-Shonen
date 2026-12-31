class_name WishOverlay
extends Control

# 100% Arabic Shenron Wish Overlay — docked cleanly near the bottom of the screen
# so the child can admire the giant 3D emerald Shenron coiling in the darkened sky above!

signal wish_chosen(wish_id: String)

var title_label: Label
var form_btn: Button
var ki_btn: Button
var scatter_btn: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	visible = false

	# Subtle translucent emerald-gold band ONLY at the bottom so 3D Shenron shines above
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 140
	panel.offset_right = -140
	panel.offset_top = -252
	panel.offset_bottom = -28
	panel.add_theme_stylebox_override("panel", UiKit.style(Color(0.04, 0.14, 0.10, 0.92), Color("ffd859"), 24, 3, 24, 18))
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	title_label = UiKit.label("أَنَا التِّنِّينُ شينرون! لَقَدْ جَمَعْتَ كُرَاتِ التِّنِّينِ السَّبْعَ... اطْلُبْ أُمْنِيَتَكَ يَا بَطَلُ!", 26, Color("ffe87a"), HORIZONTAL_ALIGNMENT_CENTER, true)
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(title_label)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	vbox.add_child(row)

	form_btn = _wish_button("⚡ افتح التحوّل التالي!", Color("ff9f1c"), func() -> void: wish_chosen.emit("unlock_form"))
	ki_btn = _wish_button("✨ ٢٥ طاقة كي إضافية!", Color("1ec8a0"), func() -> void: wish_chosen.emit("bonus_ki"))
	scatter_btn = _wish_button("🐉 أعد كرات التنين للمغامرة!", Color("4c8dff"), func() -> void: wish_chosen.emit("scatter_balls"))
	row.add_child(form_btn)
	row.add_child(ki_btn)
	row.add_child(scatter_btn)

func _wish_button(text: String, accent: Color, cb: Callable) -> Button:
	var btn := UiKit.button(text, 22, Vector2(220, 74), accent)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(cb)
	return btn

func open_wish(all_forms_unlocked: bool) -> void:
	form_btn.text = "🌟 هالة البطل الذهبية!" if all_forms_unlocked else "⚡ افتح التحوّل التالي!"
	visible = true

func close() -> void:
	visible = false

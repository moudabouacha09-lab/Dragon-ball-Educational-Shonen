class_name ChallengeUi
extends Control

# 100% Arabic Dragon Ball Lesson Card with interactive manipulatives,
# live Goku reaction portrait, streak energy bar, and celebration confetti.

signal mistake(question: Dictionary, chosen: String)
signal solved(question: Dictionary, first_try: bool, attempts: int)
signal round_done(zone_id: String, results: Array, first_correct: int, seconds: float)
signal leave_requested
signal replay_requested
signal closed
signal sfx_requested(key: String)

const PRAISE_POOL := ["أحسنت يا بطل!", "رائع جدًا!", "طاقة كي مذهلة!", "ممتاز!", "إجابة أسطورية!"]

var zone_id := ""
var zone: Dictionary = {}
var questions: Array = []
var index := 0
var results: Array = [0, 0, 0, 0, 0]
var attempts := 0
var streak := 0
var locked := false
var mode := "question"
var round_seconds := 0.0
var timing := false
var transition_token := 0
var current: Dictionary = {}
var hints_enabled := true

var card: PanelContainer
var zone_label: Label
var steps_box: HBoxContainer
var step_labels: Array = []
var leave_btn: Button
var goku_portrait: GokuPortrait
var confetti_layer: ConfettiLayer

var question_view: VBoxContainer
var prompt_ar_label: Label
var stage_top: VBoxContainer
var big_label: Label
var meaning_label: Label
var visual_holder: CenterContainer
var word_slots: Label
var word_preview: Label
var choices_holder: CenterContainer
var choices_row: HBoxContainer
var build_box: VBoxContainer
var build_row: HBoxContainer
var build_actions: HBoxContainer
var undo_btn: Button
var check_btn: Button

# Interactive manipulative action bars
var dot_actions: HBoxContainer
var nl_actions: HBoxContainer
var pv_actions: HBoxContainer

var hint_label: Label
var summary_view: VBoxContainer
var summary_title: Label
var summary_stars: HBoxContainer
var summary_ar: Label
var summary_stats: Label
var summary_extra: Label
var keep_btn: Button
var replay_btn: Button

var visual: QuizVisual = null
var choice_buttons: Array = []
var tile_buttons: Array = []
var tile_used: Array = []
var tile_stack: Array = []
var selected_tiles: Array = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.035, 0.085, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	card = UiKit.panel(UiKit.CARD, UiKit.GOLD, 36, 4, 38, 18)
	card.custom_minimum_size = Vector2(1420, 976)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	card.add_child(col)

	# --- Header with Goku portrait + Zone title + 5 stars + Leave
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	header.custom_minimum_size.y = 76
	col.add_child(header)

	goku_portrait = GokuPortrait.new()
	goku_portrait.custom_minimum_size = Vector2(74, 74)
	header.add_child(goku_portrait)

	zone_label = UiKit.label("", 32, UiKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	zone_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zone_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	header.add_child(zone_label)

	steps_box = HBoxContainer.new()
	steps_box.add_theme_constant_override("separation", 10)
	steps_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(steps_box)
	for i in range(5):
		var dot := UiKit.label("○", 36, Color("4d6b94"), HORIZONTAL_ALIGNMENT_CENTER, false)
		dot.custom_minimum_size = Vector2(40, 0)
		dot.autowrap_mode = TextServer.AUTOWRAP_OFF
		steps_box.add_child(dot)
		step_labels.append(dot)

	leave_btn = UiKit.button("خروج · لاحقًا", 23, Vector2(186, 56))
	leave_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	leave_btn.pressed.connect(func():
		if mode == "question" and not locked:
			sfx_requested.emit("click")
			leave_requested.emit())
	header.add_child(leave_btn)

	# --- Question View
	question_view = VBoxContainer.new()
	question_view.add_theme_constant_override("separation", 8)
	question_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(question_view)

	prompt_ar_label = UiKit.label("", 36, UiKit.INK)
	question_view.add_child(prompt_ar_label)

	stage_top = VBoxContainer.new()
	stage_top.add_theme_constant_override("separation", 6)
	stage_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_top.alignment = BoxContainer.ALIGNMENT_CENTER
	question_view.add_child(stage_top)

	big_label = UiKit.label("", 92, UiKit.GOLD)
	big_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	stage_top.add_child(big_label)

	meaning_label = UiKit.label("", 28, UiKit.MINT)
	stage_top.add_child(meaning_label)

	visual_holder = CenterContainer.new()
	visual_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_top.add_child(visual_holder)

	word_slots = UiKit.label("", 80, UiKit.GOLD)
	word_slots.autowrap_mode = TextServer.AUTOWRAP_OFF
	word_slots.custom_minimum_size.y = 92
	stage_top.add_child(word_slots)

	word_preview = UiKit.label("", 44, UiKit.MINT)
	word_preview.autowrap_mode = TextServer.AUTOWRAP_OFF
	stage_top.add_child(word_preview)

	# --- Action / Choices Container
	choices_holder = CenterContainer.new()
	choices_holder.custom_minimum_size.y = 186
	question_view.add_child(choices_holder)

	choices_row = HBoxContainer.new()
	choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_row.add_theme_constant_override("separation", 24)
	choices_holder.add_child(choices_row)

	# Word Build controls
	build_box = VBoxContainer.new()
	build_box.alignment = BoxContainer.ALIGNMENT_CENTER
	build_box.add_theme_constant_override("separation", 12)
	choices_holder.add_child(build_box)
	build_row = HBoxContainer.new()
	build_row.alignment = BoxContainer.ALIGNMENT_CENTER
	build_row.add_theme_constant_override("separation", 18)
	build_box.add_child(build_row)
	build_actions = HBoxContainer.new()
	build_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	build_actions.add_theme_constant_override("separation", 18)
	build_box.add_child(build_actions)
	undo_btn = UiKit.button("تراجع", 25, Vector2(180, 62))
	undo_btn.pressed.connect(_undo_tile)
	build_actions.add_child(undo_btn)
	check_btn = UiKit.button("تحقّق", 25, Vector2(200, 62), UiKit.MINT)
	check_btn.pressed.connect(_check_build)
	build_actions.add_child(check_btn)

	# Interactive Dot Placement controls
	dot_actions = HBoxContainer.new()
	dot_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	dot_actions.add_theme_constant_override("separation", 18)
	dot_actions.visible = false
	choices_holder.add_child(dot_actions)
	var b_above := UiKit.button("• نقطة فوق الحرف", 26, Vector2(260, 78), UiKit.GOLD)
	b_above.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("tile_snap")
			visual.add_dot_above())
	dot_actions.add_child(b_above)
	var b_below := UiKit.button("• نقطة تحت الحرف", 26, Vector2(260, 78), UiKit.SKY)
	b_below.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("tile_snap")
			visual.add_dot_below())
	dot_actions.add_child(b_below)
	var b_dclr := UiKit.button("مسح", 25, Vector2(150, 78))
	b_dclr.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("click")
			visual.clear_dots())
	dot_actions.add_child(b_dclr)
	var b_dchk := UiKit.button("تحقّق", 27, Vector2(210, 78), UiKit.MINT)
	b_dchk.add_theme_stylebox_override("normal", UiKit.style(Color("165a54"), UiKit.MINT, 24, 3, 18, 8))
	b_dchk.pressed.connect(_check_dot_place)
	dot_actions.add_child(b_dchk)

	# Interactive Number Line controls
	nl_actions = HBoxContainer.new()
	nl_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	nl_actions.add_theme_constant_override("separation", 14)
	nl_actions.visible = false
	choices_holder.add_child(nl_actions)
	for step_info in [[10, "+١٠", UiKit.MINT], [5, "+٥", Color("3ad0b8")], [1, "+١", UiKit.SKY], [-1, "−١", UiKit.ORANGE], [-5, "−٥", Color("ff8c66")], [-10, "−١٠", UiKit.CORAL]]:
		var dv: int = int(step_info[0])
		var sb := UiKit.button(str(step_info[1]), 25, Vector2(104, 78), step_info[2])
		sb.pressed.connect(func():
			if visual != null and not locked:
				sfx_requested.emit("jump_whoosh")
				visual.jump_number_line(dv))
		nl_actions.add_child(sb)
	var b_nl_undo := UiKit.button("تراجع", 24, Vector2(150, 80))
	b_nl_undo.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("click")
			visual.undo_number_line())
	nl_actions.add_child(b_nl_undo)
	var b_nl_chk := UiKit.button("تحقّق", 27, Vector2(190, 80), UiKit.MINT)
	b_nl_chk.add_theme_stylebox_override("normal", UiKit.style(Color("165a54"), UiKit.MINT, 24, 3, 18, 8))
	b_nl_chk.pressed.connect(_check_number_line)
	nl_actions.add_child(b_nl_chk)

	# Interactive Place Value controls
	pv_actions = HBoxContainer.new()
	pv_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	pv_actions.add_theme_constant_override("separation", 18)
	pv_actions.visible = false
	choices_holder.add_child(pv_actions)
	var b_add10 := UiKit.button("+ عمود عشرة (١٠)", 26, Vector2(270, 80), UiKit.SKY)
	b_add10.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("tile_snap")
			visual.add_ten())
	pv_actions.add_child(b_add10)
	var b_add1 := UiKit.button("+ مكعب واحد (١)", 26, Vector2(270, 80), UiKit.GOLD)
	b_add1.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("tile_snap")
			visual.add_one())
	pv_actions.add_child(b_add1)
	var b_pv_clr := UiKit.button("مسح", 25, Vector2(150, 80))
	b_pv_clr.pressed.connect(func():
		if visual != null and not locked:
			sfx_requested.emit("click")
			visual.clear_place_value())
	pv_actions.add_child(b_pv_clr)
	var b_pv_chk := UiKit.button("تحقّق", 27, Vector2(200, 80), UiKit.MINT)
	b_pv_chk.add_theme_stylebox_override("normal", UiKit.style(Color("165a54"), UiKit.MINT, 24, 3, 18, 8))
	b_pv_chk.pressed.connect(_check_place_value)
	pv_actions.add_child(b_pv_chk)

	hint_label = UiKit.label("", 29, UiKit.MINT)
	hint_label.custom_minimum_size.y = 74
	question_view.add_child(hint_label)

	# --- Summary View
	summary_view = VBoxContainer.new()
	summary_view.visible = false
	summary_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_view.alignment = BoxContainer.ALIGNMENT_CENTER
	summary_view.add_theme_constant_override("separation", 16)
	col.add_child(summary_view)
	summary_title = UiKit.label("", 56, UiKit.GOLD)
	summary_view.add_child(summary_title)
	summary_stars = HBoxContainer.new()
	summary_stars.alignment = BoxContainer.ALIGNMENT_CENTER
	summary_stars.add_theme_constant_override("separation", 20)
	summary_view.add_child(summary_stars)
	for i in range(3):
		var star := UiKit.label("★", 114, Color("42597a"), HORIZONTAL_ALIGNMENT_CENTER, false)
		star.autowrap_mode = TextServer.AUTOWRAP_OFF
		summary_stars.add_child(star)
	summary_ar = UiKit.label("", 34, UiKit.MINT)
	summary_view.add_child(summary_ar)
	summary_stats = UiKit.label("", 28, UiKit.SOFT)
	summary_view.add_child(summary_stats)
	summary_extra = UiKit.label("", 30, UiKit.GOLD)
	summary_extra.visible = false
	summary_view.add_child(summary_extra)

	var summary_buttons := HBoxContainer.new()
	summary_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	summary_buttons.add_theme_constant_override("separation", 24)
	summary_view.add_child(summary_buttons)
	keep_btn = UiKit.button("تابع الاستكشاف", 30, Vector2(360, 86), UiKit.MINT)
	keep_btn.add_theme_stylebox_override("normal", UiKit.style(Color("165c58"), UiKit.MINT, 26, 3, 20, 8))
	keep_btn.pressed.connect(func():
		sfx_requested.emit("click")
		closed.emit())
	summary_buttons.add_child(keep_btn)
	replay_btn = UiKit.button("العب مجددًا", 30, Vector2(320, 86), UiKit.GOLD)
	replay_btn.pressed.connect(func():
		sfx_requested.emit("click")
		replay_requested.emit())
	summary_buttons.add_child(replay_btn)

	# Overlay confetti layer
	confetti_layer = ConfettiLayer.new()
	confetti_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confetti_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(confetti_layer)

func _process(delta: float) -> void:
	if visible and timing and mode == "question":
		round_seconds += delta

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func start(selected_zone: String, round_questions: Array, start_index: int = 0, saved_results: Array = [], seconds: float = 0.0) -> void:
	zone_id = selected_zone
	zone = WorldLayout.zone_by_id(zone_id)
	questions = round_questions
	results = [0, 0, 0, 0, 0]
	for i in range(mini(5, saved_results.size())):
		results[i] = clampi(int(saved_results[i]), 0, 2)
	index = clampi(start_index, 0, maxi(0, questions.size() - 1))
	round_seconds = maxf(0.0, seconds)
	timing = true
	mode = "question"
	locked = false
	streak = 0
	transition_token += 1
	summary_view.visible = false
	question_view.visible = true
	leave_btn.visible = true
	leave_btn.disabled = false
	visible = true
	zone_label.text = "%s" % str(zone.get("name_ar", ""))
	var zcol: Color = zone.get("color", UiKit.GOLD)
	card.add_theme_stylebox_override("panel", UiKit.style(UiKit.CARD, zcol.lightened(0.08), 36, 4, 38, 18))
	goku_portrait.set_mood("normal")
	UiKit.pop(card, 0.04, 0.16)
	_show_question()

func hide_ui() -> void:
	timing = false
	locked = true
	transition_token += 1
	visible = false

func request_leave() -> void:
	if not visible:
		return
	if mode == "summary":
		sfx_requested.emit("click")
		closed.emit()
	elif mode == "question" and not locked:
		sfx_requested.emit("click")
		leave_requested.emit()

func present_summary(data: Dictionary) -> void:
	mode = "summary"
	timing = false
	locked = false
	question_view.visible = false
	leave_btn.visible = false
	summary_view.visible = true
	var stars := clampi(int(data.get("stars", 1)), 1, 3)
	for i in range(3):
		var star: Label = summary_stars.get_child(i)
		star.add_theme_color_override("font_color", UiKit.GOLD if i < stars else Color("42597a"))
	var mastered_now := bool(data.get("mastered_now", false))
	var z_ar := str(zone.get("name_ar", ""))
	if mastered_now:
		summary_title.text = "أُضيئت المنارة — حصلت على الختم!"
		summary_ar.text = "مبارك يا بطل! حصلت على ختم %s وأضاءت منارته في الجزيرة." % z_ar
	else:
		summary_title.text = "أنهيت الجولة بنجاح!"
		summary_ar.text = "تدريب رائع في %s! أفضل نتيجة لك %d نجوم." % [z_ar, int(data.get("best_stars", stars))]
	summary_stats.text = "من المحاولة الأولى: %d من %d  ·  أفضل النجوم: %d / ٣" % [int(data.get("first_correct", 0)), int(data.get("total", 5)), int(data.get("best_stars", stars))]
	var all_beacons := bool(data.get("all_beacons", false))
	summary_extra.visible = all_beacons
	if all_beacons:
		summary_extra.text = "تضيء جميع المنارات التسع الآن! أحسنت يا أسطورة الكي!"
	goku_portrait.set_mood("ssj")
	confetti_layer.burst(size * 0.5, 48)

# ---------------------------------------------------------------------------
# Question Flow
# ---------------------------------------------------------------------------

func _refresh_steps() -> void:
	for i in range(step_labels.size()):
		var dot: Label = step_labels[i]
		if results[i] == 1:
			dot.text = "★"
			dot.add_theme_color_override("font_color", UiKit.GOLD)
		elif results[i] == 2:
			dot.text = "✦"
			dot.add_theme_color_override("font_color", UiKit.MINT)
		elif i == index and mode == "question":
			dot.text = "◆"
			dot.add_theme_color_override("font_color", UiKit.INK)
		else:
			dot.text = "○"
			dot.add_theme_color_override("font_color", Color("4d6b94"))

func _clear_visual() -> void:
	if visual != null and is_instance_valid(visual):
		visual.queue_free()
	visual = null
	for child in visual_holder.get_children():
		child.queue_free()
	for child in choices_row.get_children():
		child.queue_free()
	for child in build_row.get_children():
		child.queue_free()
	choice_buttons.clear()
	tile_buttons.clear()
	tile_used.clear()
	tile_stack.clear()
	selected_tiles.clear()

func _set_hint(text: String, color: Color = UiKit.MINT) -> void:
	hint_label.add_theme_color_override("font_color", color)
	hint_label.text = text

func _show_question() -> void:
	if index >= questions.size():
		return
	locked = false
	attempts = 0
	mode = "question"
	current = questions[index]
	_clear_visual()
	_refresh_steps()
	leave_btn.disabled = false
	goku_portrait.set_mood("ssj" if streak >= 2 else "normal")
	var q := current
	prompt_ar_label.text = str(q.get("prompt_ar", ""))
	_set_hint("")
	big_label.visible = str(q.get("big_text", "")) != ""
	big_label.text = str(q.get("big_text", ""))
	var kind := str(q.get("kind", ""))
	var is_math_eq := kind in ["add", "sub", "groups", "double", "number_line", "balance_scale", "clock_read", "place_value", "word_problem"]
	big_label.text_direction = Control.TEXT_DIRECTION_LTR if is_math_eq else Control.TEXT_DIRECTION_RTL
	var big_font := 82
	match kind:
		"letter_match": big_font = 176
		"letter_in_word": big_font = 126
		"harakat_match": big_font = 42
		"word_build": big_font = 74
		"place_value": big_font = 86
		"word_problem": big_font = 56
		"add", "sub", "groups", "double", "number_line", "balance_scale": big_font = 66
		_: big_font = 82
	big_label.add_theme_font_size_override("font_size", big_font)

	meaning_label.visible = str(q.get("meaning", "")) != ""
	meaning_label.text = str(q.get("meaning", "")) if meaning_label.visible else ""
	word_slots.visible = kind == "word_build"
	word_slots.add_theme_color_override("font_color", UiKit.GOLD)
	word_preview.visible = kind == "word_build"
	word_preview.text = ""

	# Toggle mode-specific action bars
	choices_row.visible = not (kind in ["word_build", "dot_place", "number_line", "place_value"])
	build_box.visible = kind == "word_build"
	dot_actions.visible = kind == "dot_place"
	nl_actions.visible = kind == "number_line"
	pv_actions.visible = kind == "place_value"
	choices_holder.custom_minimum_size.y = 216 if kind == "word_build" else 174

	var vis: Dictionary = q.get("visual", {})
	if not vis.is_empty():
		visual = QuizVisual.new()
		var vsize := Vector2(900, 260)
		match str(vis.get("type", "")):
			"picture": vsize = Vector2(142, 142) if kind == "word_build" else Vector2(248, 248)
			"pattern": vsize = Vector2(980, 200)
			"count": vsize = Vector2(900, 266)
			"compare": vsize = Vector2(960, 266)
			"groups": vsize = Vector2(960, 276)
			"add", "double", "sub": vsize = Vector2(880, 252)
			"dot_place": vsize = Vector2(640, 320)
			"number_line": vsize = Vector2(1140, 260)
			"place_value": vsize = Vector2(1020, 290)
			"clock_read": vsize = Vector2(340, 340)
			"balance_scale": vsize = Vector2(940, 294)
			"word_problem": vsize = Vector2(900, 260)
			"sentence_complete": vsize = Vector2(960, 220)
			"letter_form": vsize = Vector2(780, 240)
			"shamsiya_qamariya": vsize = Vector2(820, 240)
		visual.custom_minimum_size = vsize
		visual_holder.add_child(visual)
		visual.configure(vis)
		visual_holder.visible = true
	else:
		visual_holder.visible = false

	if kind == "word_build":
		_show_word_build(q)
	elif choices_row.visible:
		_show_choices(q)

func _choice_min_size(kind: String) -> Vector2:
	match kind:
		"letter_match", "letter_in_word", "harakat_match":
			return Vector2(300, 162)
		"word_recall":
			return Vector2(390, 146)
		"clock_read":
			return Vector2(300, 142)
		"sentence_complete":
			return Vector2(340, 126)
		"shamsiya_qamariya":
			return Vector2(380, 148)
		"letter_form":
			return Vector2(280, 148)
		_:
			return Vector2(300, 140)

func _show_choices(q: Dictionary) -> void:
	var kind := str(q.get("kind", ""))
	choices_row.layout_direction = Control.LAYOUT_DIRECTION_RTL if bool(q.get("choices_rtl", false)) else Control.LAYOUT_DIRECTION_LTR
	var font_size := int(q.get("choice_font", 64))
	var min_size := _choice_min_size(kind)
	for choice in q.get("choices", []):
		var btn := UiKit.choice_button(str(choice), font_size, min_size)
		btn.pressed.connect(_on_choice.bind(str(choice), btn))
		choices_row.add_child(btn)
		choice_buttons.append(btn)

func _show_word_build(q: Dictionary) -> void:
	var tiles: Array = q.get("tiles", [])
	selected_tiles.clear()
	word_slots.text = _slots_text(tiles.size())
	word_preview.text = ""
	build_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	for choice in q.get("choices", []):
		var btn := UiKit.choice_button(str(choice), 64, Vector2(174, 124))
		var idx := tile_buttons.size()
		btn.pressed.connect(_on_tile.bind(str(choice), idx))
		build_row.add_child(btn)
		tile_buttons.append(btn)
		tile_used.append(false)

func _slots_text(capacity: int) -> String:
	if selected_tiles.is_empty():
		var parts: Array = []
		for _i in range(capacity):
			parts.append("◦")
		return "   ".join(parts)
	return "   ".join(selected_tiles)

func _update_word_preview() -> void:
	word_preview.text = "".join(selected_tiles) if not selected_tiles.is_empty() else ""

func _on_tile(tile: String, idx: int) -> void:
	if locked or mode != "question" or idx < 0 or idx >= tile_used.size() or tile_used[idx]:
		return
	sfx_requested.emit("tile_snap")
	tile_used[idx] = true
	tile_stack.append(idx)
	selected_tiles.append(tile)
	var btn: Button = tile_buttons[idx]
	btn.disabled = true
	UiKit.mark_choice(btn, "dim")
	word_slots.text = _slots_text((current.get("tiles", []) as Array).size())
	_update_word_preview()
	if selected_tiles.size() >= (current.get("tiles", []) as Array).size():
		call_deferred("_check_build")

func _restore_tile(idx: int) -> void:
	if idx < 0 or idx >= tile_buttons.size():
		return
	tile_used[idx] = false
	var btn: Button = tile_buttons[idx]
	btn.disabled = false
	UiKit.mark_choice(btn, "normal")

func _undo_tile() -> void:
	if locked or mode != "question" or tile_stack.is_empty():
		return
	sfx_requested.emit("click")
	_restore_tile(int(tile_stack.pop_back()))
	if not selected_tiles.is_empty():
		selected_tiles.pop_back()
	word_slots.text = _slots_text((current.get("tiles", []) as Array).size())
	_update_word_preview()

func _clear_tiles() -> void:
	while not tile_stack.is_empty():
		_restore_tile(int(tile_stack.pop_back()))
	selected_tiles.clear()
	word_slots.text = _slots_text((current.get("tiles", []) as Array).size())
	_update_word_preview()

func _register_mistake(chosen: String) -> void:
	attempts += 1
	streak = 0
	goku_portrait.set_mood("think")
	sfx_requested.emit("oops_boing")
	mistake.emit(current, chosen)
	if hints_enabled:
		_set_hint(str(current.get("hint_ar", "")), UiKit.CORAL)

func _check_build() -> void:
	if locked or mode != "question" or str(current.get("kind", "")) != "word_build" or selected_tiles.is_empty():
		return
	var joined := " ".join(selected_tiles)
	if selected_tiles.size() == (current.get("tiles", []) as Array).size() and joined == str(current.get("answer", "")):
		_solve_current()
		return
	_register_mistake(joined)
	UiKit.pop(word_slots, 0.06, 0.1)
	if attempts >= 2:
		_clear_tiles()
		if hints_enabled:
			_set_hint("جرّب مجددًا: انظر إلى الكلمة فوق ثم اختر أول قطعة من اليمين.", UiKit.CORAL)

func _check_dot_place() -> void:
	if locked or mode != "question" or visual == null:
		return
	var got := visual.current_dot_answer()
	if got == str(current.get("answer", "")):
		_solve_current()
		return
	_register_mistake(got)
	UiKit.pop(visual, 0.05, 0.1)

func _check_number_line() -> void:
	if locked or mode != "question" or visual == null:
		return
	var got := str(visual.current_number_line_pos())
	if got == str(current.get("answer", "")):
		_solve_current()
		return
	_register_mistake(got)
	UiKit.pop(visual, 0.04, 0.1)

func _check_place_value() -> void:
	if locked or mode != "question" or visual == null:
		return
	var got := str(visual.current_place_value())
	if got == str(current.get("answer", "")):
		_solve_current()
		return
	_register_mistake(got)
	UiKit.pop(visual, 0.04, 0.1)

func _on_choice(choice: String, btn: Button) -> void:
	if locked or mode != "question":
		return
	if choice == str(current.get("answer", "")):
		if str(current.get("kind", "")) == "balance_scale" and visual != null:
			visual.set_balance_solved(int(choice))
		_solve_current()
		return
	_register_mistake(choice)
	UiKit.mark_choice(btn, "oops")
	UiKit.pop(btn, 0.07, 0.1)
	if hints_enabled and attempts >= 2:
		var ans := str(current.get("answer", ""))
		_set_hint("تلميح واضح: الإجابة الصحيحة هي  %s  — اضغط عليها عندما تكون مستعدًا." % ans, UiKit.CORAL)

func _solve_current() -> void:
	locked = true
	leave_btn.disabled = true
	var first_try := attempts == 0
	if first_try:
		streak += 1
	results[index] = 1 if first_try else 2
	sfx_requested.emit("correct")
	goku_portrait.set_mood("ssj" if streak >= 2 else "happy")
	var praise: String = str(PRAISE_POOL[(index + streak) % PRAISE_POOL.size()])
	_set_hint(praise, UiKit.MINT)
	confetti_layer.burst(size * Vector2(0.5, 0.42), 26)
	for btn in choice_buttons:
		var b: Button = btn
		b.disabled = true
		if b.text == str(current.get("answer", "")):
			UiKit.mark_choice(b, "good")
			UiKit.pop(b, 0.10, 0.18)
		else:
			UiKit.mark_choice(b, "dim")
	if str(current.get("kind", "")) == "word_build":
		word_slots.add_theme_color_override("font_color", UiKit.MINT)
		UiKit.pop(word_slots, 0.08, 0.18)
		for btn in tile_buttons:
			(btn as Button).disabled = true
	_refresh_steps()
	solved.emit(current, first_try, attempts)
	transition_token += 1
	var token := transition_token
	get_tree().create_timer(0.82).timeout.connect(_after_solve.bind(token))

func _after_solve(token: int) -> void:
	if token != transition_token or not visible or mode != "question":
		return
	word_slots.add_theme_color_override("font_color", UiKit.GOLD)
	index += 1
	if index >= questions.size():
		_finish_round()
	else:
		_show_question()

func _finish_round() -> void:
	if mode == "summary":
		return
	mode = "summary"
	timing = false
	locked = true
	transition_token += 1
	var first_correct := 0
	for r in results:
		if int(r) == 1:
			first_correct += 1
	round_done.emit(zone_id, results.duplicate(), first_correct, round_seconds)


# ---------------------------------------------------------------------------
# Live Animated Chibi Goku Reaction Portrait
# ---------------------------------------------------------------------------

class GokuPortrait extends Control:
	var mood := "normal"
	var pulse := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_mood(m: String) -> void:
		mood = m
		queue_redraw()

	func _process(delta: float) -> void:
		if visible:
			pulse += delta
			if mood == "ssj":
				queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		var is_ssj := mood == "ssj"
		var border := UiKit.GOLD if is_ssj else (UiKit.MINT if mood == "happy" else UiKit.SKY)
		if is_ssj:
			draw_circle(c, r + 5 + sin(pulse * 12.0) * 2.5, Color(1.0, 0.88, 0.25, 0.42))
		draw_circle(c, r + 2, border)
		draw_circle(c, r - 2, Color("142442"))
		var hair_col := Color("ffe04a") if is_ssj else Color("171b26")
		# Iconic spiky hair crown
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(-24, 0), c + Vector2(-26, -16), c + Vector2(-12, -12),
			c + Vector2(-8, -28), c + Vector2(0, -18), c + Vector2(10, -28),
			c + Vector2(14, -12), c + Vector2(26, -14), c + Vector2(24, 2)
		]), hair_col)
		# Face
		draw_circle(c + Vector2(0, 4), 16, Color("f5c59c"))
		# Gi collar
		draw_rect(Rect2(c.x - 14, c.y + 18, 28, 12), Color("f47414"))
		# Eyes
		var eye_col := Color("25d9a8") if is_ssj else Color("141820")
		draw_circle(c + Vector2(-6, 3), 3.2, eye_col)
		draw_circle(c + Vector2(6, 3), 3.2, eye_col)
		# Mouth
		if mood in ["happy", "ssj"]:
			draw_arc(c + Vector2(0, 8), 6.0, 0.15, PI - 0.15, 10, Color("9e3d32"), 2.4, true)
		elif mood == "think":
			draw_line(c + Vector2(-5, 11), c + Vector2(5, 11), Color("9e3d32"), 2.2, true)
		else:
			draw_arc(c + Vector2(0, 8), 4.5, 0.3, PI - 0.3, 10, Color("9e3d32"), 2.0, true)


# ---------------------------------------------------------------------------
# Lightweight 2D Confetti / Ki Spark Burst Layer
# ---------------------------------------------------------------------------

class ConfettiLayer extends Control:
	var particles: Array = []

	func burst(origin: Vector2, count: int = 24) -> void:
		var cols := [UiKit.GOLD, UiKit.MINT, UiKit.SKY, UiKit.ORANGE, Color("ff7eb6"), Color.WHITE]
		for _i in range(count):
			var ang := randf() * TAU
			var spd := randf_range(160.0, 520.0)
			particles.append({
				"pos": origin,
				"vel": Vector2(cos(ang), sin(ang) - 0.35) * spd,
				"col": cols[randi() % cols.size()],
				"life": randf_range(0.55, 1.15),
				"max_life": 1.0,
				"sz": randf_range(6.0, 12.0),
			})
		queue_redraw()

	func _process(delta: float) -> void:
		if particles.is_empty():
			return
		var keep: Array = []
		for p in particles:
			p.life -= delta
			if p.life > 0.0:
				p.vel.y += 680.0 * delta
				p.pos += p.vel * delta
				keep.append(p)
		particles = keep
		queue_redraw()

	func _draw() -> void:
		for p in particles:
			var a := clampf(float(p.life) * 1.4, 0.0, 1.0)
			var c: Color = p.col
			draw_circle(p.pos, float(p.sz) * 0.65, Color(c.r, c.g, c.b, a))

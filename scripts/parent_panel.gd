class_name ParentPanel
extends Control

# 100% Arabic Parent Dashboard opened by holding the Parent button for 3 seconds.

signal closed
signal settings_changed
signal override_changed
signal reset_requested

const VOLUME_STEPS := [0.4, 0.7, 1.0]
const CAMERA_LABELS := ["بطيئة", "عادية", "سريعة"]
const SUPPORT_LABELS := ["مساعدة إضافية (أسهل)", "مناسب", "تحدٍّ أكبر (أصعب)"]
const TIME_LABELS := ["صباح مشرق", "غروب ذهبي", "ليل مضيء"]

var progress: Dictionary = {}
var orb_total := 0
var scroll: ScrollContainer
var content: VBoxContainer
var reset_btn: Button
var confirm_reset_until := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.045, 0.09, 0.74)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var card := UiKit.panel(UiKit.CARD, UiKit.BORDER, 34, 4, 32, 22)
	card.custom_minimum_size = Vector2(1580, 992)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	card.add_child(col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	header.custom_minimum_size.y = 62
	col.add_child(header)
	var title := UiKit.label("لوحة الوالدين والمتابعة", 36, UiKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	header.add_child(title)
	var close_btn := UiKit.button("إغلاق", 24, Vector2(180, 58))
	close_btn.pressed.connect(func(): closed.emit())
	header.add_child(close_btn)

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = false
	col.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 24)
	pad.add_theme_constant_override("margin_right", 20)
	pad.add_theme_constant_override("margin_bottom", 18)
	scroll.add_child(pad)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	pad.add_child(content)

func open(progress_data: Dictionary, total_orbs: int) -> void:
	progress = progress_data
	orb_total = total_orbs
	confirm_reset_until = 0.0
	_populate()
	scroll.scroll_vertical = 0
	visible = true

func close() -> void:
	visible = false
	confirm_reset_until = 0.0

func _add_heading(title: String, sub: String) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 6
	content.add_child(spacer)
	content.add_child(UiKit.label(title, 29, UiKit.GOLD, HORIZONTAL_ALIGNMENT_RIGHT))
	content.add_child(UiKit.label(sub, 19, UiKit.MUTED, HORIZONTAL_ALIGNMENT_RIGHT))
	var rule := ColorRect.new()
	rule.color = Color(0.28, 0.45, 0.66, 0.55)
	rule.custom_minimum_size.y = 2
	content.add_child(rule)

func _add_info(text: String, size: int = 24, color: Color = UiKit.SOFT) -> void:
	var l := UiKit.label(text, size, color, HORIZONTAL_ALIGNMENT_RIGHT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(l)

func _cell(text: String, size: int, color: Color, min_w: float, align: int) -> Label:
	var l := UiKit.label(text, size, color, align)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.custom_minimum_size = Vector2(min_w, 0)
	return l

func _populate() -> void:
	for c in content.get_children():
		content.remove_child(c)
		c.queue_free()
	reset_btn = null
	var s: Dictionary = progress.get("settings", {})
	var zones: Dictionary = progress.get("zones", {}) if progress.get("zones", {}) is Dictionary else {}
	var support := int(s.get("support_mode", 1))
	var override_on := bool(s.get("parent_override", false))
	var now := Time.get_unix_time_from_system()

	# --- Overview
	_add_heading("نظرة عامة", "ملخّص سريع لتقدّم الطفل على هذا الجهاز.")
	var total_q := 0
	var total_fc := 0
	var seals := 0
	for zone in WorldLayout.ZONES:
		var zid := str(zone.id)
		var zs: Dictionary = zones.get(zid, {}) if zones.get(zid, {}) is Dictionary else {}
		total_q += int(zs.get("questions", 0))
		total_fc += int(zs.get("first_correct", 0))
		if bool(zs.get("seal", false)):
			seals += 1
	var pct := int(round(100.0 * float(total_fc) / float(total_q))) if total_q > 0 else 0
	var orbs_found := (progress.get("orbs", []) as Array).size()
	var dbs_found := (progress.get("dragon_balls", []) as Array).size()
	var minutes := int(int(progress.get("session_seconds", 0)) / 60)
	_add_info("كرات الكي: %d%s  ·  كرات التنين: %d / ٧  ·  الزيارات: %d  ·  وقت التدريب: %d دقيقة" % [orbs_found, (" / %d" % orb_total) if orb_total > 0 else "", dbs_found, int(progress.get("sessions", 0)), minutes], 25, UiKit.INK)
	_add_info("الأسئلة المُجابة: %d  ·  صحيحة من المحاولة الأولى: %d (%d%%)  ·  المنارات: %d / %d" % [total_q, total_fc, pct, seals, WorldLayout.ZONE_ORDER.size()], 25, UiKit.SOFT)
	if override_on:
		_add_info("وضع المعاينة مُفعّل: جميع المنارات مضيئة والسفر مفتوح لكل المناطق.", 23, UiKit.CORAL)

	# --- Zones Table
	_add_heading("المناطق والتقدّم", "النجوم والدقّة ومستوى الصعوبة في كل منطقة.")
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 6)
	content.add_child(grid)
	var headers := [["المنطقة", 320.0, HORIZONTAL_ALIGNMENT_RIGHT], ["النجوم", 120.0, HORIZONTAL_ALIGNMENT_CENTER], ["الجولات", 100.0, HORIZONTAL_ALIGNMENT_CENTER], ["أول محاولة", 190.0, HORIZONTAL_ALIGNMENT_CENTER], ["أفضل جولة", 130.0, HORIZONTAL_ALIGNMENT_CENTER], ["المستوى", 160.0, HORIZONTAL_ALIGNMENT_CENTER], ["الختم", 130.0, HORIZONTAL_ALIGNMENT_CENTER]]
	for h in headers:
		grid.add_child(_cell(str(h[0]), 21, UiKit.MUTED, float(h[1]), int(h[2])))
	for zone in WorldLayout.ZONES:
		var zid2 := str(zone.id)
		var zs2: Dictionary = zones.get(zid2, {}) if zones.get(zid2, {}) is Dictionary else {}
		var stars := clampi(int(zs2.get("stars", 0)), 0, 3)
		var rounds := int(zs2.get("rounds", 0))
		var qs := int(zs2.get("questions", 0))
		var fc := int(zs2.get("first_correct", 0))
		var best := int(zs2.get("best_first_try", 0))
		var level := int((progress.get("zone_levels", {}) as Dictionary).get(zid2, 0)) if progress.get("zone_levels", {}) is Dictionary else 0
		var eff := KiChallenges.effective_level(level, support)
		var star_text := "★".repeat(stars) + "☆".repeat(3 - stars)
		var first_text := "%d/%d · %d%%" % [fc, qs, int(round(100.0 * float(fc) / float(qs)))] if qs > 0 else "—"
		var best_text := "—" if rounds == 0 else "%d / ٥" % best
		var band_text := "م%d (يلعب م%d)" % [level, eff]
		var seal_text := "★ مختوم" if bool(zs2.get("seal", false)) else ("معاينة" if override_on else "—")
		var seal_color := UiKit.GOLD if bool(zs2.get("seal", false)) else (UiKit.CORAL if override_on else UiKit.MUTED)
		var accent: Color = (zone.color as Color).lightened(0.2)
		grid.add_child(_cell(str(zone.name_ar), 24, accent, 320.0, HORIZONTAL_ALIGNMENT_RIGHT))
		grid.add_child(_cell(star_text, 26, UiKit.GOLD if stars > 0 else UiKit.MUTED, 120.0, HORIZONTAL_ALIGNMENT_CENTER))
		grid.add_child(_cell(str(rounds), 24, UiKit.SOFT, 100.0, HORIZONTAL_ALIGNMENT_CENTER))
		grid.add_child(_cell(first_text, 24, UiKit.SOFT, 190.0, HORIZONTAL_ALIGNMENT_CENTER))
		grid.add_child(_cell(best_text, 24, UiKit.SOFT, 130.0, HORIZONTAL_ALIGNMENT_CENTER))
		grid.add_child(_cell(band_text, 22, UiKit.SOFT, 160.0, HORIZONTAL_ALIGNMENT_CENTER))
		grid.add_child(_cell(seal_text, 24, seal_color, 130.0, HORIZONTAL_ALIGNMENT_CENTER))

	# --- Confusions
	_add_heading("يحتاج إلى مراجعة", "الإجابات التي خلط بينها الطفل أثناء اللعب.")
	var conf: Dictionary = progress.get("confusions", {}) if progress.get("confusions", {}) is Dictionary else {}
	if conf.is_empty():
		_add_info("لا توجد أخطاء مسجّلة حتى الآن.", 23, UiKit.MUTED)
	else:
		var items: Array = []
		for key in conf:
			items.append({"key": str(key), "count": int(conf[key])})
		items.sort_custom(func(a, b): return int(a.count) > int(b.count))
		var shown := 0
		for item in items:
			if shown >= 8:
				break
			shown += 1
			var parts := str(item.key).split(">")
			var target := parts[0] if parts.size() > 0 else ""
			var chosen := parts[1] if parts.size() > 1 else ""
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 14)
			content.add_child(row)
			row.add_child(_cell("×%d" % int(item.count), 24, UiKit.MUTED, 64.0, HORIZONTAL_ALIGNMENT_RIGHT))
			row.add_child(_cell(target, 28, UiKit.GOLD, 90.0, HORIZONTAL_ALIGNMENT_CENTER))
			row.add_child(_cell("←", 26, UiKit.MUTED, 44.0, HORIZONTAL_ALIGNMENT_CENTER))
			row.add_child(_cell(chosen, 28, UiKit.CORAL, 90.0, HORIZONTAL_ALIGNMENT_CENTER))

	# --- Spaced Review
	_add_heading("المراجعة المتباعدة", "تُعاد الحقائق تلقائيًا بعد ٣٠ ثانية، دقيقتين، الزيارة القادمة، ٣ أيام، و٧ أيام.")
	var review: Dictionary = progress.get("review", {}) if progress.get("review", {}) is Dictionary else {}
	var due_now := 0
	var next_visit := 0
	var later := 0
	var current_session := int(progress.get("sessions", 1))
	for fact in review:
		var entry = review[fact]
		if not (entry is Dictionary):
			continue
		if bool(entry.get("next_session", false)):
			if int(entry.get("session", 0)) < current_session:
				due_now += 1
			else:
				next_visit += 1
		elif float(entry.get("due_at", 0.0)) <= now:
			due_now += 1
		else:
			later += 1
	_add_info("جاهز للمراجعة الآن: %d  ·  للزيارة القادمة: %d  ·  لاحقًا: %d  ·  الإجمالي: %d" % [due_now, next_visit, later, review.size()], 24, UiKit.INK)

	# --- Settings
	_add_heading("الإعدادات", "اضغط على أي خيار لتغييره. تُحفظ التغييرات فورًا.")
	var grid2 := GridContainer.new()
	grid2.columns = 2
	grid2.add_theme_constant_override("h_separation", 18)
	grid2.add_theme_constant_override("v_separation", 10)
	content.add_child(grid2)
	var vol := float(s.get("volume", 0.75))
	var vol_idx := 2 if vol >= 0.85 else (1 if vol >= 0.55 else 0)
	var tod := clampi(int(s.get("time_of_day", 0)), 0, 2)
	var labels := [
		["unlock_forms", "فتح جميع تحوّلات غوكو (١١ تحوّلاً): %s" % ("مُفعّل" if bool(s.get("unlock_all_forms", false)) else "بالتقدّم")],
		["flight", "الطيران بالكي (Space مرتين): %s" % ("مُفعّل" if bool(s.get("flight_enabled", true)) else "موقوف")],
		["tod", "وقت اليوم في الجزيرة: %s" % TIME_LABELS[tod]],
		["bgm", "موسيقى الخلفية: %s" % ("تعمل" if bool(s.get("bgm", true)) else "مكتومة")],
		["support", "مستوى الصعوبة: %s" % SUPPORT_LABELS[clampi(int(s.get("support_mode", 1)), 0, 2)]],
		["volume", "مستوى الصوت: %d%%" % int(round(float(VOLUME_STEPS[vol_idx]) * 100.0))],
		["sfx", "المؤثرات الصوتية: %s" % ("تعمل" if bool(s.get("sfx", true)) else "مكتومة")],
		["hints", "التلميحات اللطيفة بعد الخطأ: %s" % ("مُفعّلة" if bool(s.get("visual_hints", true)) else "موقوفة")],
		["motion", "كاميرا هادئة (تقليل الحركة): %s" % ("مُفعّلة" if bool(s.get("reduce_motion", false)) else "عادية")],
		["camera", "سرعة دوران الكاميرا: %s" % CAMERA_LABELS[clampi(int(s.get("camera_speed", 1)), 0, 2)]],
		["controls", "إظهار أزرار التحكم بالأسفل: %s" % ("نعم" if bool(s.get("show_controls", true)) else "لا")],
		["override", "معاينة: إضاءة جميع المنارات والسفر: %s" % ("مُفعّلة" if override_on else "موقوفة")],
	]
	for item in labels:
		var b := UiKit.button(str(item[1]), 23, Vector2(740, 62))
		b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_on_setting_action.bind(str(item[0])))
		grid2.add_child(b)

	reset_btn = UiKit.button("مسح كل التقدّم (مع الاحتفاظ بالإعدادات)…", 24, Vector2(1500, 62), UiKit.CORAL)
	reset_btn.add_theme_stylebox_override("normal", UiKit.style(Color("3d2230"), UiKit.CORAL, 22, 3, 16, 8))
	reset_btn.add_theme_stylebox_override("hover", UiKit.style(Color("52303f"), UiKit.GOLD, 22, 3, 16, 8))
	reset_btn.pressed.connect(_on_reset_pressed)
	content.add_child(reset_btn)

func _on_setting_action(action: String) -> void:
	var s: Dictionary = progress.get("settings", {})
	if s.is_empty():
		s = ProgressStore.default_settings()
		progress["settings"] = s
	match action:
		"unlock_forms":
			s["unlock_all_forms"] = not bool(s.get("unlock_all_forms", false))
			settings_changed.emit()
		"flight":
			s["flight_enabled"] = not bool(s.get("flight_enabled", true))
			settings_changed.emit()
		"tod":
			s["time_of_day"] = (clampi(int(s.get("time_of_day", 0)), 0, 2) + 1) % 3
			settings_changed.emit()
		"bgm":
			s["bgm"] = not bool(s.get("bgm", true))
			settings_changed.emit()
		"support":
			s["support_mode"] = (clampi(int(s.get("support_mode", 1)), 0, 2) + 1) % 3
			settings_changed.emit()
		"volume":
			var cur := float(s.get("volume", 0.7))
			var idx := 2 if cur >= 0.85 else (1 if cur >= 0.55 else 0)
			s["volume"] = float(VOLUME_STEPS[(idx + 1) % VOLUME_STEPS.size()])
			settings_changed.emit()
		"sfx":
			s["sfx"] = not bool(s.get("sfx", true))
			settings_changed.emit()
		"hints":
			s["visual_hints"] = not bool(s.get("visual_hints", true))
			settings_changed.emit()
		"motion":
			s["reduce_motion"] = not bool(s.get("reduce_motion", false))
			settings_changed.emit()
		"camera":
			s["camera_speed"] = (clampi(int(s.get("camera_speed", 1)), 0, 2) + 1) % 3
			settings_changed.emit()
		"controls":
			s["show_controls"] = not bool(s.get("show_controls", true))
			settings_changed.emit()
		"override":
			s["parent_override"] = not bool(s.get("parent_override", false))
			override_changed.emit()
	_repopulate_keep_scroll()

func _on_reset_pressed() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now < confirm_reset_until:
		confirm_reset_until = 0.0
		reset_requested.emit()
		return
	confirm_reset_until = now + 5.0
	if reset_btn != null and is_instance_valid(reset_btn):
		reset_btn.text = "اضغط مرة أخرى لتأكيد مسح كل التقدّم (تُحفظ الإعدادات)"
	_expire_reset_confirm(confirm_reset_until)

func _expire_reset_confirm(stamp: float) -> void:
	await get_tree().create_timer(5.1).timeout
	if stamp == confirm_reset_until and reset_btn != null and is_instance_valid(reset_btn):
		confirm_reset_until = 0.0
		reset_btn.text = "مسح كل التقدّم (مع الاحتفاظ بالإعدادات)…"

func _repopulate_keep_scroll() -> void:
	var pos := scroll.scroll_vertical
	_populate()
	await get_tree().process_frame
	if is_instance_valid(scroll):
		scroll.scroll_vertical = pos

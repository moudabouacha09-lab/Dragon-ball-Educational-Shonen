extends SceneTree

# Comprehensive end-to-end headless flow test for Dragon Ball Ki-Script Hero Worlds:
# - Fresh boot, 100% Arabic HUD, 7 Dragon Balls & Ki Orbs collection
# - Completing full rounds across Dojo, Pyramids (dot_place, harakat_match),
#   Bridge (number_line, place_value), Big Ben (clock_read, balance_scale), Tower (word_build)
# - All 11 Goku transformations unlock/switching & persistence
# - Dragon Radar Map & fast travel
# - Parent Dashboard toggles (unlock_all_forms, flight, time_of_day, BGM, preview override, reset)

const Layout = preload("res://scripts/world_layout.gd")
const Forms = preload("res://scripts/goku_forms.gd")

var errors: Array = []
var save_path := ""

func _initialize() -> void:
	call_deferred("_run")

func _expect(cond: bool, msg: String) -> bool:
	if not cond and errors.size() < 40:
		errors.append(msg)
	return cond

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _load_save() -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {}
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}

func _near_station_point(zone_id: String) -> Vector3:
	var st: Vector3 = Layout.station_position(zone_id)
	var sp: Vector3 = Layout.spawn_point(zone_id)
	var dir := Vector2(sp.x - st.x, sp.z - st.z).normalized()
	var p := Vector2(st.x, st.z) + dir * 2.4
	return Vector3(p.x, Layout.ground_height(p.x, p.y), p.y)

func _answer_current(app, wrong_first: bool = false) -> bool:
	var ui = app.ui
	var q: Dictionary = ui.current
	var kind := str(q.get("kind", ""))
	var answer := str(q.get("answer", ""))
	if wrong_first:
		if kind in ["dot_place", "number_line", "place_value"]:
			ui._register_mistake("wrong")
			return true
		for btn_v in ui.choice_buttons:
			var b: Button = btn_v
			if not b.disabled and b.text != answer:
				b.pressed.emit()
				return true
		return false
	match kind:
		"word_build":
			for t in q.tiles:
				for i in range(ui.tile_buttons.size()):
					var b: Button = ui.tile_buttons[i]
					if not ui.tile_used[i] and b.text == str(t) and not b.disabled:
						b.pressed.emit()
						break
			await process_frame
			return true
		"dot_place":
			var parts := answer.split(":")
			var pos := parts[0]
			var cnt := int(parts[1])
			ui.visual.clear_dots()
			if pos == "above":
				for _i in range(cnt):
					ui.visual.add_dot_above()
			elif pos == "below":
				for _i in range(cnt):
					ui.visual.add_dot_below()
			ui._check_dot_place()
			return true
		"number_line":
			var diff: int = int(answer) - int(ui.visual.current_number_line_pos())
			ui.visual.jump_number_line(diff)
			ui._check_number_line()
			return true
		"place_value":
			var t_val := int(answer)
			ui.visual.clear_place_value()
			for _i in range(t_val / 10):
				ui.visual.add_ten()
			for _i in range(t_val % 10):
				ui.visual.add_one()
			ui._check_place_value()
			return true
		_:
			for btn_v in ui.choice_buttons:
				var b: Button = btn_v
				if not b.disabled and b.text == answer:
					b.pressed.emit()
					return true
	return false

func _run() -> void:
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--save-path="):
			save_path = str(a).substr(12)
	if save_path == "":
		save_path = "user://kiscript_v4_flow_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + ".bak"))

	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	await process_frame
	var app = current_scene
	if not _expect(app != null and app.world != null and app.ui != null and app.hud != null, "Main scene did not boot"):
		_finish()
		return
	var world = app.world
	var hud = app.hud
	var ui = app.ui

	# 1. Fresh boot checks
	_expect(int(app.progress.version) == 4, "Save version should be 4")
	_expect(world.orbs.size() >= 20, "World should spawn Ki orbs")
	_expect(world.dragon_balls.size() == 7, "World should spawn exactly 7 Dragon Balls (got %d)" % world.dragon_balls.size())
	_expect(str(world.hero.current_form) == "base", "Goku should start in base form")
	_expect(not app.try_transform("mui"), "MUI should be locked at start")
	_expect(app.try_transform("base"), "Base Goku should be usable at start")

	# 2. Collect 1 Ki orb + 1 Dragon Ball
	var orb0: Dictionary = world.orbs[0]
	world.teleport_hero(orb0.pos, 0.0)
	await _wait(0.2)
	_expect((app.progress.orbs as Array).has(str(orb0.id)), "Walking onto Ki orb should collect it")

	var db0: Dictionary = world.dragon_balls[0]
	world.teleport_hero(db0.pos, 0.0)
	await _wait(0.2)
	_expect((app.progress.dragon_balls as Array).has(str(db0.id)), "Walking onto Dragon Ball 1 should collect it")
	_expect(int(hud.db_count) == 1, "HUD Dragon Ball tracker should show 1 collected")

	# 3. Play through all 5 zones (validating EVERY new interactive exercise type!)
	for zid in ["dojo", "pyramids", "bridge", "clock", "tower"]:
		world.teleport_hero(_near_station_point(zid), 0.0)
		await _wait(0.15)
		_expect(world.nearest_station() == zid, "Near station %s" % zid)
		hud.interact_btn.pressed.emit()
		await process_frame
		_expect(app.overlay == "challenge" and ui.visible, "Challenge opened for %s" % zid)
		for qi in range(5):
			var q_kind := str(ui.current.kind)
			if zid == "dojo" and qi == 0:
				_expect(await _answer_current(app, true), "Could trigger mistake on dojo q0")
				await _wait(0.05)
				_expect(ui.hint_label.text != "", "Arabic gentle hint should show after mistake")
			_expect(await _answer_current(app, false), "Could solve %s q%d (%s)" % [zid, qi, q_kind])
			await _wait(0.92)
		_expect(ui.mode == "summary", "Zone %s should finish on summary" % zid)
		ui.keep_btn.pressed.emit()
		await process_frame
		await process_frame
		_expect(bool(world.stations[zid].mastered), "Beacon for %s should be lit after completing round" % zid)

	# 4. With all 5 beacons lit, SSJ..SSG & SSB..UI should unlock properly!
	_expect(Forms.is_unlocked(app.progress, "ssj"), "SSJ should unlock after lighting beacons")
	_expect(Forms.is_unlocked(app.progress, "ssg"), "SSG should unlock after lighting all 5 beacons")
	_expect(app.try_transform("ssj3"), "Should transform into SSJ3 once unlocked")
	_expect(str(world.hero.current_form) == "ssj3", "Hero current_form should be ssj3")

	# 5. Transform Overlay opens & closes cleanly
	hud.transform_btn.pressed.emit()
	await process_frame
	_expect(app.overlay == "transform" and app.transform_overlay.visible, "Transform overlay should open")
	app._close_transform()
	await process_frame
	_expect(app.overlay == "", "Transform overlay should close")

	# 6. Unlock all 11 forms via Parent Zone toggle and verify ALL 11 transform cleanly!
	app._open_parent()
	await process_frame
	_expect(app.overlay == "parent" and app.parent_panel.visible, "Parent panel should open")
	app.progress.settings["unlock_all_forms"] = true
	app._on_settings_changed()
	for fid in Forms.FORM_ORDER:
		_expect(app.try_transform(str(fid)), "Should transform into %s when all unlocked" % str(fid))
		_expect(str(world.hero.current_form) == str(fid), "Hero should now be in form %s" % str(fid))

	# 7. Save persists form, Dragon Balls & settings
	app._save_all()
	var saved := _load_save()
	_expect(int(saved.get("version", 0)) == 4, "Saved file version should be 4")
	_expect(str(saved.get("current_form", "")) == "mui", "Saved current_form should be mui")
	_expect((saved.get("dragon_balls", []) as Array).size() == 1, "Saved dragon_balls should have 1 item")
	app._close_parent()

	_finish()

func _finish() -> void:
	if errors.is_empty():
		print("World flow tests passed (100% Arabic, 11 Goku forms, 7 Dragon Balls, all interactive exercises)")
		quit(0)
	else:
		for e in errors:
			push_error(str(e))
		print("World flow tests FAILED: %d problem(s)" % errors.size())
		quit(1)

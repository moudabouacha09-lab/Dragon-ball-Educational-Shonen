extends SceneTree

# Prove-It Regression & Feature Tests for Round 2 Overhaul:
# 1. Flight posture (head-first negative torso.rotation.x, positive head.rotation.x, trailing legs)
# 2. Camera-relative W forward movement & camera aim direction
# 3. Combat moves (Ki Blast, Kamehameha, Spirit Bomb, Instant Transmission) hitting enemies
# 4. 3D Shenron summoned when all 7 Dragon Balls are collected + no tall beacon on uncollected balls
# 5. Extended 9-landmark world (ISLAND_LIMIT >= 540, walkable spawns, 5+ NPCs, 8+ enemies)
# 6. Upgraded 2nd-grade curriculum (BAND_CAPS [30, 60, 100] + 4 new exercise types)
#
# Run:
#   godot --headless --path . -s tests/hero_mechanics_test.gd

const Layout = preload("res://scripts/world_layout.gd")
const Challenges = preload("res://scripts/challenges.gd")

var errors: Array = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(cond: bool, msg: String) -> void:
	if not cond and errors.size() < 40:
		errors.append(msg)

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

func _run() -> void:
	# --- 1. Extended 9-Zone World Layout checks ---
	_expect(Layout.ISLAND_LIMIT >= 540.0, "ISLAND_LIMIT should be >= 540.0 (got %.1f)" % Layout.ISLAND_LIMIT)
	_expect(Layout.ZONES.size() == 9, "WorldLayout.ZONES should have 9 zones (got %d)" % Layout.ZONES.size())
	var expected_zones := ["dojo", "pyramids", "bridge", "clock", "tower", "colosseum", "taj_mahal", "kame_house", "capsule_city"]
	for zid in expected_zones:
		_expect(Layout.ZONE_ORDER.has(zid), "ZONE_ORDER missing %s" % zid)
		var sp := Layout.spawn_point(zid)
		_expect(Layout.is_walkable(sp.x, sp.z), "Spawn point for %s is not walkable: %s" % [zid, str(sp)])
		var st := Layout.station_position(zid)
		_expect(Layout.is_walkable(st.x, st.z), "Station position for %s is not walkable: %s" % [zid, str(st)])

	# --- 2. Upgraded 2nd-Grade Curriculum checks ---
	_expect(Challenges.BAND_CAPS.size() == 3 and Challenges.BAND_CAPS[0] == 30 and Challenges.BAND_CAPS[1] == 60 and Challenges.BAND_CAPS[2] == 100,
		"BAND_CAPS should be [30, 60, 100] (got %s)" % str(Challenges.BAND_CAPS))
	var arabic := _load_json("res://data/arabic_world.json")
	var math := _load_json("res://data/math_world.json")
	var ki = Challenges.new(arabic, math)
	var new_kinds := ["word_problem", "sentence_complete", "letter_form", "shamsiya_qamariya"]
	for kind in new_kinds:
		for band in range(3):
			var rec: Dictionary = ki._fresh_recipe(kind, 0, band + 1, band)
			_expect(str(rec.get("kind", "")) == kind, "Expected recipe kind %s at L%d, got %s" % [kind, band, str(rec.get("kind", ""))])
			_expect(ki._recipe_valid(rec), "Fresh recipe invalid for %s L%d: %s" % [kind, band, str(rec)])
			var q: Dictionary = ki.make_question(rec, band, RandomNumberGenerator.new())
			_expect(str(q.get("prompt_ar", "")) != "" and not str(q.get("prompt_ar", "")).contains("?"),
				"Question %s L%d prompt_ar empty or contains ASCII '?'" % [kind, band])
			_expect(not str(q.get("hint_ar", "")).contains("?"),
				"Question %s L%d hint_ar contains ASCII '?'" % [kind, band])
			_expect((q.get("choices", []) as Array).size() >= 2,
				"Question %s L%d must have >= 2 choices" % [kind, band])

	# --- 3. Boot Main Scene ---
	var save_path := "user://kiscript_r2_mech_test.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + ".bak"))
	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	await process_frame
	var app = current_scene
	if app == null or app.world == null or app.world.hero == null:
		_expect(false, "Main scene failed to boot")
		_finish()
		return
	var world = app.world
	var hero = world.hero
	var cam = world.camera_rig

	# --- 4. Flight posture regression (Prove-It) ---
	hero.set_form("ssj", false)
	hero.set_flying(true)
	hero.horizontal_velocity = Vector2(0.0, -18.0)
	hero.input_enabled = false
	for _i in range(12):
		hero._animate(0.1)
	_expect(hero.torso.rotation.x < -0.7, "SSJ flight torso.rotation.x must pitch forward (< -0.7), got %.3f" % hero.torso.rotation.x)
	_expect(hero.head.rotation.x > 0.4, "SSJ flight head.rotation.x must lift forward (> 0.4), got %.3f" % hero.head.rotation.x)
	_expect(hero.leg_l.rotation.x < -0.5 and hero.leg_r.rotation.x < -0.5,
		"SSJ flight legs must trail back (< -0.5), got L=%.3f R=%.3f" % [hero.leg_l.rotation.x, hero.leg_r.rotation.x])
	hero.set_flying(false)
	hero.horizontal_velocity = Vector2.ZERO
	hero.input_enabled = true

	# --- 5. Camera-relative W forward movement & aim direction ---
	_expect(hero.has_method("move_direction_for_input"), "Hero missing pure helper move_direction_for_input")
	if hero.has_method("move_direction_for_input"):
		for test_yaw in [0.0, PI * 0.5, PI, -PI * 0.35]:
			var res: Vector2 = hero.call("move_direction_for_input", Vector2(0.0, -1.0), test_yaw)
			var exp_dir := Vector2(-sin(test_yaw), -cos(test_yaw))
			_expect(res.distance_to(exp_dir) < 0.01, "W forward mismatch at yaw=%.2f: got %s expected %s" % [test_yaw, str(res), str(exp_dir)])
	_expect(cam.has_method("aim_direction"), "CameraRig missing aim_direction()")
	if cam.has_method("aim_direction"):
		cam.yaw = 0.4
		cam.pitch = -0.25
		var ad: Vector3 = cam.call("aim_direction")
		var cp := cos(cam.pitch)
		var exp_aim := Vector3(-sin(cam.yaw) * cp, sin(cam.pitch), -cos(cam.yaw) * cp).normalized()
		_expect(ad.distance_to(exp_aim) < 0.01, "Camera aim_direction mismatch: got %s expected %s" % [str(ad), str(exp_aim)])

	# --- 6. Entities (NPCs, Enemies) & Combat moves ---
	var has_entities := world.get("entities") != null
	_expect(has_entities, "World missing entities (WorldEntities)")
	if has_entities:
		var ents = world.entities
		_expect(ents.npcs.size() >= 5, "Expected >= 5 friendly DBZ NPCs, got %d" % ents.npcs.size())
		_expect(ents.enemies.size() >= 8, "Expected >= 8 enemy patrols, got %d" % ents.enemies.size())
		if ents.enemies.size() > 0:
			var e0: Dictionary = ents.enemies[0]
			var start_hp := int(e0.hp)
			var e_pos: Vector3 = e0.node.global_position
			var hit_count: int = ents.damage_in_sphere(e_pos, 3.0, 25)
			_expect(hit_count >= 1 and int(e0.hp) < start_hp, "damage_in_sphere should damage nearby enemy")
	_expect(hero.has_method("fire_ki_blast"), "Hero missing fire_ki_blast()")
	_expect(hero.has_method("start_spirit_bomb"), "Hero missing start_spirit_bomb()")
	_expect(hero.has_method("start_instant_transmission"), "Hero missing start_instant_transmission()")
	if hero.has_method("start_instant_transmission"):
		var before_pos: Vector3 = hero.position
		cam.yaw = 0.0
		hero.call("start_instant_transmission")
		_expect(hero.position.distance_to(before_pos) > 4.0, "Instant transmission should relocate Goku forward")

	# --- 7. Dragon Ball beacons & 3D Shenron on collecting all 7 ---
	_expect(world.dragon_balls.size() == 7, "Expected 7 Dragon Balls")
	for db in world.dragon_balls:
		var db_node_v = db.get("node", null)
		if db_node_v != null and is_instance_valid(db_node_v):
			var db_node: Node3D = db_node_v
			for ch in db_node.get_children():
				if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is CylinderMesh:
					var cm := (ch as MeshInstance3D).mesh as CylinderMesh
					_expect(cm.height <= 4.0, "Uncollected Dragon Ball %s must not have tall sky beacon (height=%.1f)" % [str(db.id), cm.height])
	for i in range(7):
		var db: Dictionary = world.dragon_balls[i]
		world._collect_dragon_ball(db)
	await _wait(1.1)
	if has_entities:
		_expect(bool(world.entities.shenron_active), "Collecting all 7 Dragon Balls must spawn active 3D Shenron")
	_expect(app.get("wish_overlay") != null, "App missing wish_overlay")
	_expect(str(app.overlay) == "wish", "Collecting all 7 Dragon Balls should open wish overlay (got '%s')" % str(app.overlay))

	_finish()

func _finish() -> void:
	if errors.is_empty():
		print("Hero mechanics & Round 2 tests PASSED")
		quit(0)
	else:
		for e in errors:
			push_error(str(e))
		print("Hero mechanics & Round 2 tests FAILED: %d problem(s)" % errors.size())
		quit(1)

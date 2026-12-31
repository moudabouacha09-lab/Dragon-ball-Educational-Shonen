extends Node

# Round 2 visual verification screenshot suite:
# Captures Goku volumetric hair close-ups, organic fluted aura, head-first DBZ flight,
# Spirit Bomb combat, giant 3D emerald Shenron + Arabic Wish UI, all 4 new textured
# famous landmarks + NPCs, and upgraded 2nd-grade exercises + 9-zone Dragon Radar.

var game: Node
var shots: Array = []
var shot_index := -1
var wait_frames := 0

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	game = main_scene.instantiate()
	add_child(game)
	# Disable auto-camera for crisp staged framing
	if game.world != null and game.world.camera_rig != null:
		game.world.camera_rig.process_mode = Node.PROCESS_MODE_DISABLED

	shots = [
		{"name": "goku_hair_base", "pos": Vector3(0.85, 11.75, 12.2), "look": Vector3(0.0, 11.45, 15.0), "fov": 34.0, "hero": Vector3(0, 0, 15), "form": "base"},
		{"name": "goku_ssj_aura", "pos": Vector3(2.2, 12.1, 10.6), "look": Vector3(0.0, 11.45, 15.0), "fov": 44.0, "hero": Vector3(0, 0, 15), "form": "ssj", "charge": true},
		{"name": "goku_flight", "pos": Vector3(6.2, 18.0, 14.5), "look": Vector3(0.0, 17.5, 15.0), "fov": 44.0, "hero": Vector3(0, 0, 15), "form": "ssj", "fly": true},
		{"name": "goku_spirit_bomb", "pos": Vector3(5.4, 14.2, 6.2), "look": Vector3(0.0, 13.5, 15.0), "fov": 56.0, "hero": Vector3(0, 0, 15), "form": "base", "spirit": true},
		{"name": "shenron_3d", "pos": Vector3(11.0, 21.0, 28.0), "look": Vector3(0.0, 21.0, -3.0), "fov": 58.0, "hero": Vector3(0, 0, 15), "form": "ssj", "shenron": true},
		{"name": "colosseum_vegeta", "pos": Vector3(-306.0, 22.0, 50.0), "look": Vector3(-350.0, 14.0, 18.0), "fov": 58.0, "hero": Vector3(-322, 0, 22), "yaw": 1.2, "form": "ssb"},
		{"name": "taj_mahal_gohan", "pos": Vector3(304.0, 28.0, 58.0), "look": Vector3(360.0, 22.0, 15.0), "fov": 54.0, "hero": Vector3(334, 0, 28), "yaw": -1.4, "form": "base"},
		{"name": "kame_house_roshi", "pos": Vector3(26.0, 10.5, -338.0), "look": Vector3(8.0, 7.5, -368.0), "fov": 56.0, "hero": Vector3(12, 0, -352), "yaw": 3.1, "form": "base"},
		{"name": "capsule_city_bulma", "pos": Vector3(22.0, 22.0, 322.0), "look": Vector3(-12.0, 14.0, 366.0), "fov": 56.0, "hero": Vector3(-4, 0, 342), "yaw": 3.1, "form": "mui"},
		{"name": "ui_radar_9zones", "ui": "radar"},
	]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			var wanted := arg.substr(7)
			var filtered: Array = []
			for s in shots:
				if str(s.name) == wanted:
					filtered.append(s)
			if not filtered.is_empty():
				shots = filtered
	wait_frames = 18

func _process(_delta: float) -> void:
	if shot_index >= 0 and shot_index < shots.size() and bool(shots[shot_index].get("fly", false)):
		var h: Hero = game.world.hero
		h.horizontal_velocity = Vector2(0.0, -24.0)
		h.jump_offset = 6.8
		h.position.x = 0.0
		h.position.z = 15.0
		h.position.y = game.world.ground_height(0.0, 15.0) + 6.8
		h.rotation.y = 0.0
	if wait_frames > 0:
		wait_frames -= 1
		return
	if shot_index >= 0 and shot_index < shots.size():
		_capture(str(shots[shot_index].name))
	shot_index += 1
	if shot_index >= shots.size():
		get_tree().quit()
		return
	_apply_shot(shots[shot_index])
	wait_frames = 18

func _close_all_ui() -> void:
	if game.ui != null:
		game.ui.hide_ui()
	if game.map_overlay != null:
		game.map_overlay.close()
	if game.wish_overlay != null:
		game.wish_overlay.close()
	if game.world != null:
		game.world.dismiss_shenron()
	game.overlay = ""
	game.hud.set_overlay_open(false)
	if game.hud.banner != null:
		game.hud.banner.visible = false
	if game.hud.toast_chip != null:
		game.hud.toast_chip.visible = false

func _apply_shot(shot: Dictionary) -> void:
	_close_all_ui()
	var w: World = game.world
	var h: Hero = w.hero
	if shot.has("ui"):
		var ukind := str(shot.ui)
		if ukind == "radar":
			game.progress["visited"] = {}
			for zid in WorldLayout.ZONE_ORDER:
				game.progress.visited[zid] = true
			game._open_map()
			return
		var ki: KiChallenges = game.ki
		var rec: Dictionary = ki._fresh_recipe(ukind, 0, 1, 1)
		var q: Dictionary = ki.make_question(rec, 1, RandomNumberGenerator.new())
		var zid_map := {"word_problem": "colosseum", "sentence_complete": "taj_mahal", "letter_form": "kame_house", "shamsiya_qamariya": "taj_mahal"}
		var zid := str(zid_map.get(ukind, "dojo"))
		game._open_panel("challenge")
		game.ui.start(zid, [q, q, q, q, q], 0, [0, 0, 0, 0, 0], 0.0)
		return

	var hp: Vector3 = shot.get("hero", Vector3(0, 0, 15))
	h.teleport(hp, float(shot.get("yaw", 0.0)))
	h.set_form(str(shot.get("form", "base")), false)
	h.charging = bool(shot.get("charge", false))
	h.set_flying(bool(shot.get("fly", false)))
	if bool(shot.get("fly", false)):
		h.input_enabled = false
		h.jump_offset = 6.8
		h.position.y = w.ground_height(hp.x, hp.z) + 6.8
		h.horizontal_velocity = Vector2(0.0, -24.0)
		for _i in range(18):
			h._animate(0.08)
	else:
		h.input_enabled = true
	if bool(shot.get("spirit", false)):
		h.start_spirit_bomb()
		if h.vfx != null:
			h.vfx.spirit_charge_t = 0.92
	if bool(shot.get("shenron", false)):
		w.summon_shenron()
		game.overlay = "wish"
		game.hud.set_overlay_open(true)
		game.wish_overlay.open_wish(false)
		if w.entities != null and w.entities.shenron_root != null:
			w.entities.shenron_root.scale = Vector3.ONE

	var rig: CameraRig = w.camera_rig
	rig.global_position = shot.pos
	rig.look_at(shot.look, Vector3.UP)
	rig.camera.fov = float(shot.get("fov", 56.0))

func _capture(shot_name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://artifacts/r2_%s.png" % shot_name)
	var err := img.save_png(path)
	print("shot %s -> %s (%dx%d) err=%d" % [shot_name, path, img.get_width(), img.get_height(), err])

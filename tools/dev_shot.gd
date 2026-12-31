extends Node

# Dev-only visual showcase: captures Goku in multiple transformations (Base, SSJ, SSJ3,
# SSJ4, SSB, MUI), Kamehameha beam, Dragon Balls, and every upgraded cel-shaded landmark.

var world: World
var shots: Array = []
var shot_index := -1
var wait_frames := 0
var shot_suffix := ""

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	world = World.new()
	add_child(world)
	if world.camera_rig != null:
		world.camera_rig.process_mode = Node.PROCESS_MODE_DISABLED
	var pyr_spawn := WorldLayout.spawn_point("pyramids")
	var clk_spawn := WorldLayout.spawn_point("clock")
	var twr_spawn := WorldLayout.spawn_point("tower")
	var db_spots := WorldLayout.dragon_ball_spots()
	shots = [
		{"name": "goku_base_front", "pos": Vector3(0.9, 11.85, 11.2), "look": Vector3(0.0, 11.35, 15.0), "fov": 36.0, "hero": Vector3(0, 0, 15), "form": "base"},
		{"name": "goku_ssj_front", "pos": Vector3(1.1, 11.95, 10.6), "look": Vector3(0.0, 11.4, 15.0), "fov": 38.0, "hero": Vector3(0, 0, 15), "form": "ssj"},
		{"name": "goku_ssj3_back", "pos": Vector3(-1.3, 12.1, 19.6), "look": Vector3(0.0, 11.3, 15.0), "fov": 42.0, "hero": Vector3(0, 0, 15), "yaw": 0.0, "form": "ssj3"},
		{"name": "goku_ssj4_front", "pos": Vector3(1.3, 11.9, 10.6), "look": Vector3(0.0, 11.35, 15.0), "fov": 40.0, "hero": Vector3(0, 0, 15), "form": "ssj4"},
		{"name": "goku_ssb_front", "pos": Vector3(1.1, 11.95, 10.6), "look": Vector3(0.0, 11.4, 15.0), "fov": 38.0, "hero": Vector3(0, 0, 15), "form": "ssb"},
		{"name": "goku_mui_front", "pos": Vector3(1.2, 12.0, 10.3), "look": Vector3(0.0, 11.4, 15.0), "fov": 40.0, "hero": Vector3(0, 0, 15), "form": "mui"},
		{"name": "goku_kamehameha", "pos": Vector3(6.2, 12.6, 8.8), "look": Vector3(0.0, 11.4, 11.0), "fov": 56.0, "hero": Vector3(0, 0, 15), "form": "ssb", "burst": true},
		{"name": "dojo_wide", "pos": Vector3(16.0, 16.0, 26.0), "look": Vector3(0.0, 12.0, 0.0), "fov": 58.0, "hero": Vector3(5, 0, 12), "yaw": -0.6, "form": "ssj"},
		{"name": "pyramids_wide", "pos": Vector3(-168.0, 18.0, -158.0), "look": Vector3(-212.0, 12.0, -206.0), "fov": 58.0, "hero": pyr_spawn, "form": "base"},
		{"name": "bridge_wide", "pos": Vector3(224.0, 26.0, -142.0), "look": Vector3(224.0, 8.5, -204.0), "fov": 56.0, "hero": Vector3(206, 0, -204), "form": "ssj"},
		{"name": "clock_wide", "pos": Vector3(-190.0, 22.0, 240.0), "look": Vector3(-224.0, 17.0, 202.0), "fov": 56.0, "hero": clk_spawn, "form": "ssg"},
		{"name": "tower_wide", "pos": Vector3(168.0, 36.0, 262.0), "look": Vector3(222.0, 30.0, 207.0), "fov": 58.0, "hero": twr_spawn, "form": "mui"},
		{"name": "dragon_ball_closeup", "pos": Vector3(db_spots[0].x + 2.8, world.ground_height(db_spots[0].x, db_spots[0].y) + 2.4, db_spots[0].y + 3.2), "look": Vector3(db_spots[0].x, world.ground_height(db_spots[0].x, db_spots[0].y) + 1.5, db_spots[0].y), "fov": 44.0, "hero": Vector3(0, 0, 15), "form": "base"},
		{"name": "world_overview", "pos": Vector3(0.0, 420.0, 510.0), "look": Vector3(0.0, 0.0, -10.0), "fov": 58.0, "hero": Vector3(0, 0, 15), "form": "base"},
	]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			var idx := int(arg.substr(7))
			if idx >= 0 and idx < shots.size():
				shots = [shots[idx]]
		elif arg.begins_with("--suffix="):
			shot_suffix = arg.substr(9)
	wait_frames = 18

func _process(_delta: float) -> void:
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
	wait_frames = 16 if bool(shots[shot_index].get("burst", false)) else 10

func _apply_shot(shot: Dictionary) -> void:
	var hero_pos: Vector3 = shot.get("hero", Vector3(0, 0, 15))
	world.hero.teleport(hero_pos, float(shot.get("yaw", 0.0)))
	world.hero.set_form(str(shot.get("form", "base")), false)
	world.hero.clear_click_target()
	if bool(shot.get("burst", false)):
		world.hero.burst_cooldown = 0.0
		world.hero.burst_timer = 0.72
	var rig := world.camera_rig
	rig.global_position = shot.pos
	rig.look_at(shot.look, Vector3.UP)
	rig.camera.fov = float(shot.get("fov", 60.0))

func _capture(shot_name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://artifacts/v2_%s%s.png" % [shot_name, shot_suffix])
	var err := img.save_png(path)
	print("shot %s -> %s (%dx%d) err=%d" % [shot_name, path, img.get_width(), img.get_height(), err])

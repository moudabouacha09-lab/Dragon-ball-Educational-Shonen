extends Node

# Dev-only UI tour: boots main scene, drives the 100% Arabic Dragon Ball UI,
# captures HUD, Transformation Wheel, Dragon Radar, Interactive Arabic & Math cards,
# Summary, and Parent Dashboard into artifacts/v2_ui_*.png.

const Layout = preload("res://scripts/world_layout.gd")
const SHOT_DIR := "res://artifacts/"

var app
var save_path := ""
var shot_prefix := "v2_ui_"

func _ready() -> void:
	call_deferred("_run")

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := SHOT_DIR + shot_prefix + shot_name + ".png"
	img.save_png(ProjectSettings.globalize_path(path))
	print("SHOT ", path, " ", img.get_width(), "x", img.get_height())

func _near_station_point(zone_id: String) -> Vector3:
	var st: Vector3 = Layout.station_position(zone_id)
	var sp: Vector3 = Layout.spawn_point(zone_id)
	var dir := Vector2(sp.x - st.x, sp.z - st.z).normalized()
	var p := Vector2(st.x, st.z) + dir * 2.4
	return Vector3(p.x, Layout.ground_height(p.x, p.y), p.y)

func _run() -> void:
	var args: Array = []
	for a in OS.get_cmdline_user_args():
		args.append(str(a))
	for a in OS.get_cmdline_args():
		args.append(str(a))
	for arg in args:
		if arg.begins_with("--save-path=") and arg.length() > 12:
			save_path = arg.substr(12)
	if save_path != "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + ".bak"))

	var app_scene: PackedScene = load("res://scenes/main.tscn")
	app = app_scene.instantiate()
	add_child(app)
	await _wait(0.8)
	await _shot("hud")

	# Transformation overlay
	app.hud.transform_btn.pressed.emit()
	await _wait(0.4)
	await _shot("transform_wheel")
	app._close_transform()
	await _wait(0.25)

	# Dragon Radar Map
	app.hud.map_btn.pressed.emit()
	await _wait(0.4)
	await _shot("dragon_radar")
	app._close_map()
	await _wait(0.25)

	# Pyramids: Interactive Dot Placement
	app.world.teleport_hero(_near_station_point("pyramids"), 0.0)
	await _wait(0.3)
	app.hud.interact_btn.pressed.emit()
	await _wait(0.45)
	await _shot("dot_place")
	app.ui.leave_btn.pressed.emit()
	await _wait(0.25)

	# Bridge: Interactive Goku Number Line & Place Value
	app.world.teleport_hero(_near_station_point("bridge"), 0.0)
	await _wait(0.3)
	app.hud.interact_btn.pressed.emit()
	await _wait(0.45)
	if app.ui.visual != null and str(app.ui.current.kind) == "number_line":
		app.ui.visual.jump_number_line(1)
		app.ui.visual.jump_number_line(1)
	await _wait(0.2)
	await _shot("number_line")
	app.ui.index = 1
	app.ui._show_question()
	if app.ui.visual != null and str(app.ui.current.kind) == "place_value":
		app.ui.visual.add_ten()
		app.ui.visual.add_one()
		app.ui.visual.add_one()
	await _wait(0.2)
	await _shot("place_value")
	app.ui.leave_btn.pressed.emit()
	await _wait(0.25)

	# Big Ben: Analog Clock & Balance Scale
	app.world.teleport_hero(_near_station_point("clock"), 0.0)
	await _wait(0.3)
	app.hud.interact_btn.pressed.emit()
	await _wait(0.45)
	await _shot("clock_read")
	app.ui.index = 1
	app.ui._show_question()
	await _wait(0.25)
	await _shot("balance_scale")
	app.ui.leave_btn.pressed.emit()
	await _wait(0.25)

	# Tower: Word Build with live connected preview
	app.world.teleport_hero(_near_station_point("tower"), 0.0)
	await _wait(0.3)
	app.hud.interact_btn.pressed.emit()
	await _wait(0.45)
	await _shot("word_build")
	app.ui.leave_btn.pressed.emit()
	await _wait(0.25)

	# Parent dashboard
	app._open_parent()
	await _wait(0.35)
	await _shot("parent_top")
	app.parent_panel.scroll.scroll_vertical = 560
	await _wait(0.25)
	await _shot("parent_settings")
	app._close_parent()

	print("V2 UI TOUR DONE")
	get_tree().quit(0)

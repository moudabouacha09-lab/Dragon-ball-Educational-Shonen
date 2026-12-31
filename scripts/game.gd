extends Node

# Dragon Ball Ki-Script Hero Worlds — Main Game Controller (100% Arabic).
# Wires World, Goku (11 transformations, Flight, Kamehameha), 7 Dragon Balls,
# HUD, TransformOverlay, ChallengeUi, Dragon Radar Map, Parent Dashboard, SFX & BGM.

const SFX_FILES := {
	"click": "soft_click",
	"correct": "gentle_correct",
	"whoosh": "world_whoosh",
	"spark": "letter_spark",
	"reward": "seal_reward",
	"jump_whoosh": "jump_whoosh",
	"land_thud": "land_thud",
	"dash_burst": "dash_burst",
	"kamehameha_fire": "kamehameha_fire",
	"transform_powerup": "transform_powerup",
	"dragon_ball_found": "dragon_ball_found",
	"shenron_fanfare": "shenron_fanfare",
	"tile_snap": "tile_snap",
	"oops_boing": "oops_boing",
	"ki_blast": "ki_blast",
	"spirit_bomb": "spirit_bomb",
	"instant_tx": "instant_tx",
	"enemy_pop": "enemy_pop",
	"shenron_roar": "shenron_roar",
}
const AUTOSAVE_SECONDS := 15.0

var save_path := ""
var backup_path := ""
var progress: Dictionary = {}
var arabic_data: Dictionary = {}
var math_data: Dictionary = {}
var ki: KiChallenges
var world: World
var hud: GameHud
var ui: ChallengeUi
var map_overlay: MapOverlay
var transform_overlay: TransformOverlay
var parent_panel: ParentPanel
var wish_overlay: WishOverlay

var overlay := ""
var active_zone := ""
var active_questions: Array = []
var session_id := 1

var sfx_streams: Dictionary = {}
var sfx_players: Array = []
var sfx_index := 0
var sfx_volume := 0.75
var bgm_player: AudioStreamPlayer

var autosave_accum := 0.0
var session_accum := 0.0

func _ready() -> void:
	_parse_args()
	arabic_data = _load_json("res://data/arabic_world.json")
	math_data = _load_json("res://data/math_world.json")
	ki = KiChallenges.new(arabic_data, math_data)
	progress = ProgressStore.load_progress(save_path, backup_path)
	progress["sessions"] = int(progress.get("sessions", 0)) + 1
	session_id = int(progress["sessions"])
	_build_audio()
	_build_world()
	_build_ui()
	_apply_settings()
	_apply_progress_to_world()
	_refresh_continue_button()
	_save_progress()

func _parse_args() -> void:
	save_path = ""
	backup_path = ""
	var all_args: Array = []
	for a in OS.get_cmdline_args():
		all_args.append(str(a))
	for a in OS.get_cmdline_user_args():
		all_args.append(str(a))
	for arg in all_args:
		if arg.begins_with("--save-path=") and arg.length() > 12:
			save_path = arg.substr(12)
	if save_path == "":
		save_path = ProgressStore.SAVE_PATH
		backup_path = ProgressStore.BACKUP_PATH
	else:
		backup_path = save_path + ".bak"

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}

func _build_audio() -> void:
	for _i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	for key in SFX_FILES:
		var path := "res://assets/sfx/%s.wav" % str(SFX_FILES[key])
		if ResourceLoader.exists(path):
			sfx_streams[key] = load(path)
	bgm_player = AudioStreamPlayer.new()
	bgm_player.name = "BgmPlayer"
	add_child(bgm_player)
	var bgm_path := "res://assets/sfx/island_bgm.wav"
	if ResourceLoader.exists(bgm_path):
		var st = load(bgm_path)
		if st is AudioStreamWAV:
			(st as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm_player.stream = st

func _build_world() -> void:
	world = World.new()
	world.name = "World"
	add_child(world)
	world.orb_collected.connect(_on_orb_collected)
	world.dragon_ball_collected.connect(_on_dragon_ball_collected)
	world.zone_changed.connect(_on_zone_changed)
	world.near_station_changed.connect(_on_near_station_changed)
	# Wire all Hero signals (fixes previously unused signals & stats)
	world.hero.jumped.connect(_on_hero_jumped)
	world.hero.landed.connect(_on_hero_landed)
	world.hero.dash_started.connect(_on_hero_dash)
	world.hero.burst_triggered.connect(_on_hero_burst)
	world.hero.form_changed.connect(_on_hero_form_changed)
	world.hero.flight_changed.connect(_on_hero_flight_changed)
	world.hero.ki_blast_fired.connect(func(_o: Vector3, _d: Vector3) -> void: _play_sfx("ki_blast"))
	world.hero.spirit_bomb_started.connect(func() -> void:
		_play_sfx("spirit_bomb")
		hud.toast("غينكي داما! ارفع يديك للسماء!", UiKit.SKY, 1.8)
	)
	world.hero.spirit_bomb_thrown.connect(func(_o: Vector3, _d: Vector3) -> void: _play_sfx("kamehameha_fire"))
	world.hero.instant_transmission_used.connect(func(_f: Vector3, _t: Vector3) -> void: _play_sfx("instant_tx"))
	if world.entities != null:
		world.entities.enemy_defeated.connect(_on_enemy_defeated)
		world.entities.npc_greeted.connect(_on_npc_greeted)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	layer.layer = 10
	add_child(layer)
	hud = GameHud.new()
	hud.name = "Hud"
	layer.add_child(hud)
	hud.map_requested.connect(_open_map)
	hud.transform_requested.connect(_open_transform)
	hud.parent_requested.connect(_open_parent)
	hud.interact_requested.connect(_on_interact)
	hud.continue_requested.connect(_on_continue)
	hud.shenron_requested.connect(_summon_shenron_sequence)

	ui = ChallengeUi.new()
	ui.name = "ChallengeUi"
	layer.add_child(ui)
	ui.mistake.connect(_on_mistake)
	ui.solved.connect(_on_solved)
	ui.round_done.connect(_on_round_done)
	ui.leave_requested.connect(_on_leave_round)
	ui.replay_requested.connect(_on_replay_round)
	ui.closed.connect(_on_summary_closed)
	ui.sfx_requested.connect(_play_sfx)

	map_overlay = MapOverlay.new()
	map_overlay.name = "MapOverlay"
	layer.add_child(map_overlay)
	map_overlay.travel.connect(_on_travel)
	map_overlay.closed.connect(_close_map)

	transform_overlay = TransformOverlay.new()
	transform_overlay.name = "TransformOverlay"
	layer.add_child(transform_overlay)
	transform_overlay.form_selected.connect(_on_transform_selected)
	transform_overlay.closed.connect(_close_transform)

	parent_panel = ParentPanel.new()
	parent_panel.name = "ParentPanel"
	layer.add_child(parent_panel)
	parent_panel.closed.connect(_close_parent)
	parent_panel.settings_changed.connect(_on_settings_changed)
	parent_panel.override_changed.connect(_on_override_changed)
	parent_panel.reset_requested.connect(_reset_progress)

	wish_overlay = WishOverlay.new()
	wish_overlay.name = "WishOverlay"
	layer.add_child(wish_overlay)
	wish_overlay.wish_chosen.connect(_on_wish_chosen)

func _apply_progress_to_world() -> void:
	world.mark_orbs_collected(progress.get("orbs", []))
	world.mark_dragon_balls_collected(progress.get("dragon_balls", []))
	_refresh_orbs_hud(false)
	hud.set_dragon_balls(progress.get("dragon_balls", []))
	_apply_mastered()
	_sync_unlocked_forms(false)
	var saved_form := str(progress.get("current_form", "base"))
	if not GokuForms.is_unlocked(progress, saved_form):
		saved_form = "base"
	world.hero.set_form(saved_form, false)
	hud.set_form(saved_form)
	var h: Dictionary = progress.get("hero", {}) if progress.get("hero", {}) is Dictionary else {}
	if h.has("x") and h.has("z"):
		var hx := float(h.x)
		var hz := float(h.z)
		if world.is_free_spot(hx, hz, Hero.HERO_RADIUS + 0.25):
			world.teleport_hero(Vector3(hx, world.ground_height(hx, hz), hz), float(h.get("yaw", 0.0)))

# ---------------------------------------------------------------------------
# Settings, Transformations & World State
# ---------------------------------------------------------------------------

func _apply_settings() -> void:
	var s: Dictionary = progress.get("settings", {})
	sfx_volume = clampf(float(s.get("volume", 0.75)), 0.0, 1.0)
	ui.hints_enabled = bool(s.get("visual_hints", true))
	var calm: bool = bool(s.get("reduce_motion", false))
	world.hero.reduce_motion = calm
	world.hero.flight_enabled = bool(s.get("flight_enabled", true))
	world.camera_rig.reduce_motion = calm
	var speeds: Array = [0.65, 1.0, 1.4]
	world.camera_rig.sensitivity = float(speeds[clampi(int(s.get("camera_speed", 1)), 0, 2)])
	world.set_time_of_day(int(s.get("time_of_day", 0)))
	hud.set_controls_visible(bool(s.get("show_controls", true)))
	if bgm_player != null and bgm_player.stream != null:
		var want_bgm := bool(s.get("bgm", true))
		bgm_player.volume_db = linear_to_db(clampf(sfx_volume * 0.42, 0.02, 0.5))
		if want_bgm and not bgm_player.playing:
			bgm_player.play()
		elif not want_bgm and bgm_player.playing:
			bgm_player.stop()
	_sync_unlocked_forms(false)

func _apply_mastered() -> void:
	for zone_id in WorldLayout.ZONE_ORDER:
		world.set_zone_mastered(zone_id, ProgressStore.is_mastered(progress, zone_id))
	world.hero.always_aura = _all_mastered()

func _all_mastered() -> bool:
	for zone_id in WorldLayout.ZONE_ORDER:
		if not ProgressStore.is_mastered(progress, zone_id):
			return false
	return true

func _sync_unlocked_forms(announce: bool = true) -> void:
	var prev: Array = (progress.get("unlocked_forms", ["base"]) as Array).duplicate()
	var now_unlocked := GokuForms.compute_unlocked(progress)
	progress["unlocked_forms"] = now_unlocked
	if announce:
		for fid in now_unlocked:
			if not prev.has(fid):
				var f := GokuForms.by_id(str(fid))
				hud.toast("تحوّل جديد مفتوح: %s! (اضغط T)" % str(f.name_ar), f.badge_color.lightened(0.25), 3.6)
				_play_sfx("transform_powerup")

func try_transform(form_id: String) -> bool:
	if not GokuForms.FORM_ORDER.has(form_id):
		return false
	if not GokuForms.is_unlocked(progress, form_id):
		var f := GokuForms.by_id(form_id)
		hud.toast("مغلق: %s" % str(f.unlock_desc_ar), UiKit.CORAL, 2.4)
		return false
	progress["current_form"] = form_id
	world.hero.set_form(form_id, true)
	hud.set_form(form_id)
	_play_sfx("transform_powerup")
	var fd := GokuForms.by_id(form_id)
	hud.toast("%s — %s!" % [str(fd.name_ar), str(fd.tag_ar)], fd.badge_color.lightened(0.3), 2.2)
	_save_progress()
	return true

func _on_settings_changed() -> void:
	_apply_settings()
	_save_progress()

func _on_override_changed() -> void:
	_apply_mastered()
	_sync_unlocked_forms(true)
	_save_progress()

func _reset_progress() -> void:
	var settings: Dictionary = (progress.get("settings", {}) as Dictionary).duplicate(true)
	settings["parent_override"] = false
	var fresh := ProgressStore.default_progress()
	fresh["settings"] = ProgressStore._normalize_settings(settings)
	progress = fresh
	ProgressStore.save_progress(progress, save_path, backup_path)
	var tree := get_tree()
	if tree != null and tree.current_scene != null:
		tree.reload_current_scene()
		return
	progress["sessions"] = 1
	session_id = 1
	active_zone = ""
	active_questions = []
	world.hero.always_aura = false
	world.hero.set_form("base", false)
	hud.set_form("base")
	world.hero.input_enabled = true
	world.camera_rig.input_enabled = true
	parent_panel.close()
	overlay = ""
	hud.set_overlay_open(false)
	_refresh_continue_button()
	ProgressStore.save_progress(progress, save_path, backup_path)

# ---------------------------------------------------------------------------
# Frame update, autosave, saving
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if overlay == "":
		session_accum += delta
		autosave_accum += delta
		if world != null and world.hero != null and world.camera_rig != null:
			hud.update_compass(world.hero.position, world.camera_rig.yaw)
			hud.set_aim_reticle(world.camera_rig.mouse_captured)
			if world.nearest_station() == "":
				_refresh_station_prompt()
		if session_accum >= 1.0:
			var whole := int(session_accum)
			session_accum -= float(whole)
			progress["session_seconds"] = int(progress.get("session_seconds", 0)) + whole
		if autosave_accum >= AUTOSAVE_SECONDS:
			autosave_accum = 0.0
			_save_all()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not progress.is_empty():
			_save_all()

func _save_hero_pos() -> void:
	if world == null or world.hero == null:
		return
	var hp: Vector3 = world.hero.position
	progress["hero"] = {"x": snappedf(hp.x, 0.01), "z": snappedf(hp.z, 0.01), "yaw": snappedf(world.hero.rotation.y, 0.01)}

func _save_progress() -> void:
	ProgressStore.save_progress(progress, save_path, backup_path)

func _save_all() -> void:
	if overlay == "":
		_save_hero_pos()
	_save_progress()

# ---------------------------------------------------------------------------
# Sound
# ---------------------------------------------------------------------------

func _play_sfx(key: String) -> void:
	if not bool(progress.get("settings", {}).get("sfx", true)):
		return
	var stream = sfx_streams.get(key)
	if stream == null or sfx_players.is_empty():
		return
	var p: AudioStreamPlayer = sfx_players[sfx_index]
	sfx_index = (sfx_index + 1) % sfx_players.size()
	p.stream = stream
	p.volume_db = linear_to_db(clampf(sfx_volume, 0.03, 1.0))
	p.pitch_scale = 1.0
	p.play()

# ---------------------------------------------------------------------------
# World & Hero Signals
# ---------------------------------------------------------------------------

func _inc_stat(key: String) -> void:
	if not (progress.get("stats") is Dictionary):
		progress["stats"] = ProgressStore.default_progress().stats
	progress.stats[key] = int(progress.stats.get(key, 0)) + 1

func _on_hero_jumped() -> void:
	_inc_stat("jumps")
	_play_sfx("jump_whoosh")

func _on_hero_landed() -> void:
	_play_sfx("land_thud")

func _on_hero_dash() -> void:
	_inc_stat("dashes")
	_play_sfx("dash_burst")

func _on_hero_burst(_where: Vector3) -> void:
	_inc_stat("bursts")
	_play_sfx("kamehameha_fire")

func _on_hero_form_changed(form_id: String) -> void:
	hud.set_form(form_id)

func _on_hero_flight_changed(flying: bool) -> void:
	_play_sfx("whoosh" if flying else "land_thud")
	hud.toast("الطيران بالكي مُفعّل! (Space للصعود / Ctrl للنزول)" if flying else "هبوط!", UiKit.SKY, 1.8)

func _on_enemy_defeated(enemy_name_ar: String, _pos: Vector3, reward_orbs: int) -> void:
	_play_sfx("enemy_pop")
	_inc_stat("enemies_defeated")
	# Reward bonus uncollected Ki orbs into progress (safe & child-friendly!)
	var added := 0
	if not (progress.get("orbs") is Array):
		progress["orbs"] = []
	for orb in world.orbs:
		if added >= reward_orbs:
			break
		if not bool(orb.collected) and not progress.orbs.has(str(orb.id)):
			world._collect_orb(orb, true)
			added += 1
	hud.toast("أحسنت! هزمت %s (+%d طاقة كي)!" % [enemy_name_ar, maxi(reward_orbs, added)], UiKit.MINT, 2.5)
	_save_progress()

func _on_npc_greeted(npc_name_ar: String, line_ar: String) -> void:
	_play_sfx("spark")
	hud.toast("%s: %s" % [npc_name_ar, line_ar], UiKit.GOLD, 4.4)

func _refresh_orbs_hud(pop: bool) -> void:
	var valid := 0
	for id in progress.get("orbs", []):
		if world.orbs_by_id.has(str(id)):
			valid += 1
	hud.set_orbs(mini(valid, world.orbs.size()), world.orbs.size(), pop)

func _on_orb_collected(orb_id: String, _zone_id: String, _where: Vector3) -> void:
	if not (progress.get("orbs") is Array):
		progress["orbs"] = []
	if not progress.orbs.has(orb_id):
		progress.orbs.append(orb_id)
	_play_sfx("spark")
	_refresh_orbs_hud(true)
	_sync_unlocked_forms(true)
	_save_progress()

func _on_dragon_ball_collected(db_id: String, stars: int, _where: Vector3) -> void:
	if not (progress.get("dragon_balls") is Array):
		progress["dragon_balls"] = []
	if not progress.dragon_balls.has(db_id):
		progress.dragon_balls.append(db_id)
	hud.set_dragon_balls(progress.dragon_balls)
	var count: int = (progress.dragon_balls as Array).size()
	if count >= 7:
		_summon_shenron_sequence()
	else:
		_play_sfx("dragon_ball_found")
		hud.toast("وجدت كرة التنين ذات %d نجوم! (%d / ٧)" % [stars, count], UiKit.ORANGE, 3.2)
	_sync_unlocked_forms(true)
	_save_progress()

func _summon_shenron_sequence() -> void:
	if (progress.get("dragon_balls", []) as Array).size() < 7:
		return
	_play_sfx("shenron_roar")
	_play_sfx("shenron_fanfare")
	world.summon_shenron()
	hud.toast("🐉 ظهر التنين شينرون! اطلب أمنيتك يا بطل!", UiKit.GOLD, 4.0)
	_open_panel("wish")
	var all_unlocked := true
	for fid in GokuForms.FORM_ORDER:
		if not GokuForms.is_unlocked(progress, str(fid)):
			all_unlocked = false
			break
	if DisplayServer.get_name() == "headless":
		wish_overlay.open_wish(all_unlocked)
		return
	var tw := create_tween()
	tw.tween_interval(0.85)
	tw.tween_callback(func() -> void:
		if overlay == "wish" and wish_overlay != null:
			wish_overlay.open_wish(all_unlocked)
	)

func _on_wish_chosen(wish_id: String) -> void:
	_play_sfx("transform_powerup")
	match wish_id:
		"unlock_form":
			var unlocked_next := ""
			for fid in GokuForms.FORM_ORDER:
				var sf := str(fid)
				if not GokuForms.is_unlocked(progress, sf):
					if not (progress.get("unlocked_forms") is Array):
						progress["unlocked_forms"] = ["base"]
					progress.unlocked_forms.append(sf)
					unlocked_next = sf
					break
			if unlocked_next != "":
				try_transform(unlocked_next)
				var f := GokuForms.by_id(unlocked_next)
				hud.toast("تحقّقت الأمنية! فُتح تحوّل %s!" % str(f.name_ar), UiKit.GOLD, 4.0)
			else:
				world.hero.always_aura = true
				hud.toast("تحقّقت الأمنية! هالة البطل الذهبية مفعّلة دائمًا!", UiKit.GOLD, 4.0)
		"bonus_ki":
			var added := 0
			for orb in world.orbs:
				if added >= 25:
					break
				if not bool(orb.collected):
					world._collect_orb(orb, true)
					added += 1
			hud.toast("تحقّقت الأمنية! حصلت على +%d طاقة كي!" % added, UiKit.MINT, 3.8)
		"scatter_balls":
			progress["dragon_balls"] = []
			world.respawn_dragon_balls()
			hud.set_dragon_balls([])
			hud.toast("عادت كرات التنين السبع للانتشار في الجزيرة!", UiKit.SKY, 3.8)
	if wish_overlay != null:
		wish_overlay.close()
	world.dismiss_shenron()
	_close_panel()
	_save_progress()

func _on_zone_changed(zone_id: String) -> void:
	if zone_id == "":
		hud.show_zone({"name_ar": "دروب الجزيرة", "color": UiKit.SKY}, false)
		return
	var zone := WorldLayout.zone_by_id(zone_id)
	if not (progress.get("visited") is Dictionary):
		progress["visited"] = {"dojo": true}
	if not bool(progress.visited.get(zone_id, false)):
		progress.visited[zone_id] = true
		_save_progress()
	if overlay == "":
		hud.show_zone(zone, true)

func _on_near_station_changed(_zone_id: String) -> void:
	if overlay == "":
		_refresh_station_prompt()

func _refresh_station_prompt() -> void:
	if overlay != "":
		return
	var zid: String = world.nearest_station()
	if zid == "":
		if world.entities != null:
			var npc: Dictionary = world.entities.nearest_npc(world.hero.global_position, 8.0)
			if not npc.is_empty():
				hud.set_station_prompt("E  ·  تحدّث مع %s" % str(npc.name_ar), UiKit.SKY)
				return
		hud.set_station_prompt("")
		return
	var zone := WorldLayout.zone_by_id(zid)
	var accent: Color = zone.color
	var text := ""
	if not _round_entry(zid).is_empty():
		text = "E  ·  تابع الجولة: %s" % str(zone.name_ar)
	elif ProgressStore.is_mastered(progress, zid):
		text = "E  ·  تدرّب في %s" % str(zone.name_ar)
	else:
		text = "E  ·  ابدأ التحدي: %s" % str(zone.name_ar)
	hud.set_station_prompt(text, accent)

# ---------------------------------------------------------------------------
# Overlay Helpers & Hotkeys
# ---------------------------------------------------------------------------

func _open_panel(kind: String) -> void:
	overlay = kind
	_save_hero_pos()
	world.hero.input_enabled = false
	world.hero.clear_click_target()
	world.camera_rig.set_input_enabled(false)
	hud.set_overlay_open(true)

func _close_panel() -> void:
	overlay = ""
	world.hero.input_enabled = true
	world.camera_rig.set_input_enabled(true)
	hud.set_overlay_open(false)
	_refresh_station_prompt()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed or ke.echo:
		return
	# Quick-transform hotkeys 1-9, 0, -
	if overlay == "":
		var fid := GokuForms.form_id_for_hotkey(ke.keycode)
		if fid != "":
			try_transform(fid)
			return
	match ke.keycode:
		KEY_E:
			if overlay == "":
				_on_interact()
		KEY_H:
			if overlay == "" and (progress.get("dragon_balls", []) as Array).size() >= 7:
				_summon_shenron_sequence()
		KEY_T:
			if overlay == "":
				_open_transform()
			elif overlay == "transform":
				_close_transform()
		KEY_M:
			if overlay == "":
				_open_map()
			elif overlay == "map":
				_close_map()
		KEY_ESCAPE:
			match overlay:
				"map": _close_map()
				"transform": _close_transform()
				"parent": _close_parent()
				"challenge": ui.request_leave()
				"wish":
					if wish_overlay != null:
						wish_overlay.close()
					world.dismiss_shenron()
					_close_panel()

# ---------------------------------------------------------------------------
# Station / NPC / Challenge Flow
# ---------------------------------------------------------------------------

func _on_interact() -> void:
	if overlay != "":
		return
	var zone_id: String = world.nearest_station()
	if zone_id != "":
		_play_sfx("click")
		_begin_challenge_for(zone_id)
		return
	if world.entities != null:
		var npc: Dictionary = world.entities.nearest_npc(world.hero.global_position, 8.0)
		if not npc.is_empty():
			world.entities.interact_npc(npc)

func _begin_challenge_for(zone_id: String) -> void:
	active_zone = zone_id
	if not (progress.get("active_rounds") is Dictionary):
		progress["active_rounds"] = {}
	if not (progress.get("visited") is Dictionary):
		progress["visited"] = {"dojo": true}
	progress.visited[zone_id] = true
	_open_panel("challenge")
	_start_or_resume_round(zone_id)

func _round_entry(zone_id: String) -> Dictionary:
	if zone_id == "":
		return {}
	var rounds = progress.get("active_rounds", {})
	if not (rounds is Dictionary) or not rounds.has(zone_id):
		return {}
	var entry = rounds[zone_id]
	return entry if entry is Dictionary else {}

func _entry_valid(entry: Dictionary) -> bool:
	var recipes = entry.get("recipes", [])
	if not (recipes is Array) or recipes.size() != 5:
		return false
	for rec in recipes:
		if not (rec is Dictionary) or not ki._recipe_valid(rec):
			return false
	return true

func _erase_round(zone_id: String) -> void:
	if progress.get("active_rounds") is Dictionary:
		progress.active_rounds.erase(zone_id)

func _zone_with_saved_round(require_progress: bool = true) -> String:
	var rounds = progress.get("active_rounds", {})
	if not (rounds is Dictionary):
		return ""
	var order: Array = []
	if active_zone != "":
		order.append(active_zone)
	for zid in WorldLayout.ZONE_ORDER:
		if not order.has(zid):
			order.append(zid)
	for zid in order:
		if not rounds.has(zid) or not (rounds[zid] is Dictionary):
			continue
		var entry: Dictionary = rounds[zid]
		if not _entry_valid(entry):
			continue
		if require_progress and int(entry.get("index", 0)) <= 0:
			continue
		return str(zid)
	return ""

func _refresh_continue_button() -> void:
	var zid := _zone_with_saved_round(true)
	if zid == "":
		hud.set_continue(false)
		return
	hud.set_continue(true, "تابع الجولة: %s" % str(WorldLayout.zone_by_id(zid).name_ar))

func _on_continue() -> void:
	if overlay != "":
		return
	var zid := _zone_with_saved_round(true)
	if zid == "":
		return
	_play_sfx("click")
	_begin_challenge_for(zid)

func _effective_level(zone_id: String) -> int:
	var support := int(progress.get("settings", {}).get("support_mode", 1))
	return KiChallenges.effective_level(ProgressStore.zone_level(progress, zone_id), support)

func _start_or_resume_round(zone_id: String) -> void:
	var entry := _round_entry(zone_id)
	if not entry.is_empty() and _entry_valid(entry):
		var eff_level := _effective_level(zone_id)
		var saved_results: Array = entry.get("results", [0, 0, 0, 0, 0])
		var idx := int(entry.get("index", 0))
		if idx >= 5:
			_apply_results(zone_id, saved_results)
			_erase_round(zone_id)
			_save_progress()
			_start_new_round(zone_id)
			return
		active_questions = _questions_from_entry(entry, zone_id, eff_level)
		ui.hints_enabled = bool(progress.get("settings", {}).get("visual_hints", true))
		_play_sfx("whoosh")
		ui.start(zone_id, active_questions, idx, saved_results, float(entry.get("seconds", 0)))
		return
	if not entry.is_empty():
		_erase_round(zone_id)
	_start_new_round(zone_id)

func _questions_from_entry(entry: Dictionary, zone_id: String, eff_level: int) -> Array:
	var questions: Array = []
	ki.rng.seed = int(entry.get("seed", 1))
	var recipes: Array = entry.get("recipes", [])
	for i in range(recipes.size()):
		var q: Dictionary = ki.make_question(recipes[i], eff_level, ki.rng)
		q["index"] = i
		q["zone"] = zone_id
		questions.append(q)
	return questions

func _start_new_round(zone_id: String) -> void:
	var eff_level := _effective_level(zone_id)
	var due := _due_entries_for(zone_id)
	var rounds_done := 0
	var zones = progress.get("zones", {})
	if zones is Dictionary and zones.has(zone_id) and zones[zone_id] is Dictionary:
		rounds_done = int(zones[zone_id].get("rounds", 0))
	var seed_value := int((Time.get_ticks_usec() + zone_id.hash() * 7919 + rounds_done * 104729 + session_id * 31) & 0x7FFFFFFF)
	if seed_value == 0:
		seed_value = 1
	active_questions = ki.generate_round(zone_id, eff_level, due, seed_value, rounds_done)
	active_zone = zone_id
	if not (progress.get("active_rounds") is Dictionary):
		progress["active_rounds"] = {}
	progress.active_rounds[zone_id] = {
		"recipes": _recipes_of(active_questions),
		"index": 0,
		"results": [0, 0, 0, 0, 0],
		"seconds": 0,
		"level": eff_level,
		"seed": seed_value,
	}
	if not (progress.get("visited") is Dictionary):
		progress["visited"] = {"dojo": true}
	progress.visited[zone_id] = true
	_save_progress()
	_refresh_continue_button()
	ui.hints_enabled = bool(progress.get("settings", {}).get("visual_hints", true))
	_play_sfx("whoosh")
	ui.start(zone_id, active_questions, 0, [0, 0, 0, 0, 0], 0.0)

func _recipes_of(questions: Array) -> Array:
	var out: Array = []
	for q in questions:
		var rec = q.get("recipe", {})
		out.append((rec as Dictionary).duplicate(true) if rec is Dictionary else {})
	return out

func _on_mistake(question: Dictionary, chosen: String) -> void:
	var fact := str(question.get("fact", ""))
	var recipe: Dictionary = question.get("recipe", {}) if question.get("recipe", {}) is Dictionary else {}
	ProgressStore.log_confusion(progress, str(question.get("answer", "")), chosen)
	if not (progress.get("review") is Dictionary):
		progress["review"] = {}
	var now := Time.get_unix_time_from_system()
	var res: Dictionary = KiProgression.next_review_time(-1, false, now)
	progress.review[fact] = {
		"interval": int(res.get("interval", 0)),
		"due_at": float(res.get("due_at", now + 30.0)),
		"next_session": bool(res.get("next_session", false)),
		"recipe": recipe.duplicate(true),
		"fact": fact,
		"session": session_id,
		"zone": active_zone,
		"kind": str(question.get("kind", "")),
	}
	_prune_review()
	var zs := ProgressStore.zone_state(progress, active_zone)
	zs["attempts"] = int(zs.get("attempts", 0)) + 1
	_save_progress()

func _on_solved(question: Dictionary, first_try: bool, _attempts: int) -> void:
	var fact := str(question.get("fact", ""))
	var recipe: Dictionary = question.get("recipe", {}) if question.get("recipe", {}) is Dictionary else {}
	if not (progress.get("review") is Dictionary):
		progress["review"] = {}
	var prev := -1
	var prior = progress.review.get(fact, null)
	if prior is Dictionary:
		prev = int(prior.get("interval", -1))
	var now := Time.get_unix_time_from_system()
	var res: Dictionary = KiProgression.next_review_time(prev, first_try, now)
	progress.review[fact] = {
		"interval": int(res.get("interval", 0)),
		"due_at": float(res.get("due_at", now + 30.0)),
		"next_session": bool(res.get("next_session", false)),
		"recipe": recipe.duplicate(true),
		"fact": fact,
		"session": session_id,
		"zone": active_zone,
		"kind": str(question.get("kind", "")),
	}
	_prune_review()
	var entry := _round_entry(active_zone)
	if not entry.is_empty():
		var idx := int(question.get("index", 0))
		var results: Array = entry.get("results", [0, 0, 0, 0, 0])
		while results.size() < 5:
			results.append(0)
		results[idx] = 1 if first_try else 2
		entry["results"] = results
		entry["index"] = maxi(int(entry.get("index", 0)), idx + 1)
		entry["seconds"] = int(round(ui.round_seconds))
	_save_progress()

func _prune_review() -> void:
	var review = progress.get("review", {})
	if not (review is Dictionary):
		return
	while review.size() > ProgressStore.MAX_REVIEW:
		var victim := ""
		var worst_iv := 1 << 30
		var worst_due := -1.0
		for fact in review:
			var e = review[fact]
			if not (e is Dictionary):
				victim = str(fact)
				worst_iv = -1
				break
			var iv := int(e.get("interval", 0))
			var due := float(e.get("due_at", 0.0))
			if iv < worst_iv or (iv == worst_iv and due > worst_due):
				worst_iv = iv
				worst_due = due
				victim = str(fact)
		if victim == "":
			break
		review.erase(victim)

func _is_due(entry: Dictionary, now: float) -> bool:
	if bool(entry.get("next_session", false)):
		return session_id > int(entry.get("session", 0))
	return float(entry.get("due_at", 0.0)) <= now

func _due_entries_for(zone_id: String) -> Array:
	var allowed: Array = ki.allowed_kinds(zone_id)
	var now := Time.get_unix_time_from_system()
	var review = progress.get("review", {})
	var out: Array = []
	if not (review is Dictionary):
		return out
	for fact in review:
		var entry = review[fact]
		if not (entry is Dictionary):
			continue
		var recipe = entry.get("recipe", {})
		if not (recipe is Dictionary) or not ki._recipe_valid(recipe):
			continue
		if not allowed.has(str(recipe.get("kind", ""))):
			continue
		if not _is_due(entry, now):
			continue
		out.append({
			"fact": str(fact), "recipe": recipe,
			"interval": int(entry.get("interval", 0)),
			"due_at": float(entry.get("due_at", 0.0)),
		})
	out.sort_custom(func(a, b):
		if int(a.interval) != int(b.interval):
			return int(a.interval) < int(b.interval)
		return float(a.due_at) < float(b.due_at))
	return out.slice(0, 5) if out.size() > 5 else out

func _on_leave_round() -> void:
	ui.hide_ui()
	_close_panel()
	_save_all()
	_refresh_continue_button()
	hud.toast("تم حفظ تقدّمك — عُد في أي وقت!", UiKit.MINT, 2.4)

func _on_replay_round() -> void:
	if active_zone != "":
		_start_new_round(active_zone)

func _on_summary_closed() -> void:
	ui.hide_ui()
	_close_panel()
	_save_all()
	_refresh_continue_button()
	_sync_unlocked_forms(true)
	if _all_mastered():
		hud.toast("تضيء المنارات الخمس جميعها! اللعب الحر مفتوح!", UiKit.GOLD, 3.4)

func _on_round_done(zone_id: String, results: Array, _first_correct: int, _seconds: float) -> void:
	var summary := _apply_results(zone_id, results)
	_erase_round(zone_id)
	_save_all()
	_play_sfx("reward")
	ui.present_summary(summary)
	_refresh_continue_button()
	_sync_unlocked_forms(false)

func _apply_results(zone_id: String, results: Array) -> Dictionary:
	var zs := ProgressStore.zone_state(progress, zone_id)
	var fc := 0
	for r in results:
		if int(r) == 1:
			fc += 1
	var stars := KiChallenges.score_stars(fc)
	var had_seal := bool(zs.get("seal", false))
	var support := int(progress.get("settings", {}).get("support_mode", 1))
	var override_on := bool(progress.get("settings", {}).get("parent_override", false))
	zs["rounds"] = int(zs.get("rounds", 0)) + 1
	zs["questions"] = int(zs.get("questions", 0)) + 5
	zs["first_correct"] = int(zs.get("first_correct", 0)) + fc
	zs["best_first_try"] = maxi(int(zs.get("best_first_try", 0)), fc)
	zs["stars"] = maxi(int(zs.get("stars", 0)), stars)
	zs["seal"] = true
	var stored := ProgressStore.zone_level(progress, zone_id)
	var cur_eff := KiChallenges.effective_level(stored, support)
	var nxt := KiChallenges.next_zone_level(cur_eff, fc, 0)
	if not (progress.get("zone_levels") is Dictionary):
		progress["zone_levels"] = {}
	progress.zone_levels[zone_id] = clampi(int(nxt.get("level", cur_eff)) - (support - 1), 0, 2)
	if not (progress.get("visited") is Dictionary):
		progress["visited"] = {"dojo": true}
	progress.visited[zone_id] = true
	_inc_stat("rounds")
	world.set_zone_mastered(zone_id, true)
	var all_ok := _all_mastered()
	world.hero.always_aura = all_ok
	if all_ok and not bool(progress.stats.get("all_beacons_seen", false)):
		progress.stats["all_beacons_seen"] = true
	return {
		"zone_id": zone_id, "stars": stars,
		"mastered_now": (not had_seal) and (not override_on),
		"best_stars": int(zs.get("stars", stars)),
		"first_correct": fc, "total": 5, "all_beacons": all_ok,
	}

# ---------------------------------------------------------------------------
# Transform Overlay, Dragon Radar Map & Parent Dashboard
# ---------------------------------------------------------------------------

func _open_transform() -> void:
	if overlay != "":
		return
	_play_sfx("click")
	_open_panel("transform")
	transform_overlay.open(progress, world.hero.current_form)

func _close_transform() -> void:
	if overlay != "transform":
		return
	transform_overlay.close()
	_close_panel()
	_refresh_continue_button()

func _on_transform_selected(form_id: String) -> void:
	if try_transform(form_id):
		transform_overlay.close()
		_close_panel()
		_refresh_continue_button()

func _open_map() -> void:
	if overlay != "":
		return
	_play_sfx("click")
	_open_panel("map")
	map_overlay.open(progress, world.hero.position, world.hero.rotation.y)

func _close_map() -> void:
	if overlay != "map":
		return
	map_overlay.close()
	_close_panel()
	_refresh_continue_button()

func _on_travel(zone_id: String) -> void:
	if overlay != "map" or not bool(progress.get("visited", {}).get(zone_id, false)):
		return
	_play_sfx("whoosh")
	map_overlay.close()
	_close_panel()
	world.teleport_hero(WorldLayout.spawn_point(zone_id), WorldLayout.faces(zone_id))
	_save_all()

func _open_parent() -> void:
	if overlay != "":
		return
	_play_sfx("click")
	_open_panel("parent")
	parent_panel.open(progress, world.orbs.size())

func _close_parent() -> void:
	if overlay != "parent":
		return
	parent_panel.close()
	_close_panel()
	_save_all()

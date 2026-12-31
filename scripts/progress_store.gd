class_name ProgressStore
extends RefCounted

# Version 4 save format for Dragon Ball Ki-Script Hero Worlds.
# Seamless backward-compatible migration from v3 saves.

const VERSION := 4
const SAVE_PATH := "user://kiscript_progress.json"
const BACKUP_PATH := "user://kiscript_progress.bak"
const MAX_CONFUSIONS := 60
const MAX_REVIEW := 120

static func default_settings() -> Dictionary:
	return {
		"sfx": true,
		"bgm": true,
		"volume": 0.75,
		"support_mode": 1,
		"visual_hints": true,
		"reduce_motion": false,
		"camera_speed": 1,
		"parent_override": false,
		"unlock_all_forms": false,
		"flight_enabled": true,
		"time_of_day": 0,
		"show_controls": true,
		"lang": "ar"
	}

static func default_zone() -> Dictionary:
	return {
		"stars": 0,
		"rounds": 0,
		"questions": 0,
		"first_correct": 0,
		"attempts": 0,
		"seal": false,
		"strong_streak": 0,
		"best_first_try": 0
	}

static func default_progress() -> Dictionary:
	return {
		"version": VERSION,
		"orbs": [],
		"dragon_balls": [],
		"current_form": "base",
		"unlocked_forms": ["base"],
		"zones": {},
		"zone_levels": {},
		"confusions": {},
		"review": {},
		"visited": {"dojo": true},
		"active_rounds": {},
		"session_seconds": 0,
		"sessions": 0,
		"hero": {},
		"stats": {"bursts": 0, "dashes": 0, "jumps": 0, "rounds": 0, "all_beacons_seen": false, "shenron_seen": false},
		"settings": default_settings()
	}

static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}

static func load_progress(save_path: String = "", backup_path: String = "") -> Dictionary:
	var primary := save_path if save_path != "" else SAVE_PATH
	var backup := backup_path if backup_path != "" else BACKUP_PATH
	var raw: Dictionary = {}
	for path in [primary, backup]:
		var parsed := _read_json(path)
		if not parsed.is_empty():
			raw = parsed
			break
	if raw.is_empty():
		return default_progress()
	return normalize(raw)

static func save_progress(progress: Dictionary, save_path: String = "", backup_path: String = "") -> bool:
	var primary := save_path if save_path != "" else SAVE_PATH
	var backup := backup_path if backup_path != "" else BACKUP_PATH
	var clean := normalize(progress)
	clean.version = VERSION
	var tmp_path := primary + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(clean, "  "))
	file.flush()
	file.close()
	var save_abs := ProjectSettings.globalize_path(primary)
	var backup_abs := ProjectSettings.globalize_path(backup)
	var tmp_abs := ProjectSettings.globalize_path(tmp_path)
	if FileAccess.file_exists(backup):
		DirAccess.remove_absolute(backup_abs)
	if FileAccess.file_exists(primary):
		if DirAccess.rename_absolute(save_abs, backup_abs) != OK:
			return false
	if DirAccess.rename_absolute(tmp_abs, save_abs) != OK:
		if FileAccess.file_exists(backup):
			DirAccess.rename_absolute(backup_abs, save_abs)
		return false
	return true

static func normalize(raw: Dictionary) -> Dictionary:
	var out := default_progress()
	out.version = VERSION
	if raw.has("session_seconds"):
		out.session_seconds = maxi(0, int(raw.get("session_seconds", 0)))
	if raw.has("orbs") and raw.orbs is Array:
		var orbs: Array = []
		for id in raw.orbs:
			var text := str(id)
			if not orbs.has(text) and text != "":
				orbs.append(text)
		out.orbs = orbs
	if raw.has("dragon_balls") and raw.dragon_balls is Array:
		var dbs: Array = []
		for id in raw.dragon_balls:
			var text := str(id)
			if not dbs.has(text) and text != "":
				dbs.append(text)
		out.dragon_balls = dbs
	if raw.has("current_form"):
		var cf := str(raw.get("current_form", "base"))
		out.current_form = cf if GokuForms.FORM_ORDER.has(cf) else "base"
	if raw.has("unlocked_forms") and raw.unlocked_forms is Array:
		var uf: Array = ["base"]
		for fid in raw.unlocked_forms:
			var s := str(fid)
			if GokuForms.FORM_ORDER.has(s) and not uf.has(s):
				uf.append(s)
		out.unlocked_forms = uf
	if raw.has("zones") and raw.zones is Dictionary:
		var zones := {}
		for zone_id in raw.zones:
			if raw.zones[zone_id] is Dictionary:
				zones[str(zone_id)] = _normalize_zone(raw.zones[zone_id])
		out.zones = zones
	if raw.has("zone_levels") and raw.zone_levels is Dictionary:
		var levels := {}
		for zone_id in raw.zone_levels:
			levels[str(zone_id)] = clampi(int(raw.zone_levels[zone_id]), 0, 2)
		out.zone_levels = levels
	if raw.has("confusions") and raw.confusions is Dictionary:
		var confusions := {}
		for key in raw.confusions:
			var count := int(raw.confusions[key])
			if count > 0:
				confusions[str(key)] = count
		out.confusions = confusions
	if raw.has("review") and raw.review is Dictionary:
		var review := {}
		for fact in raw.review:
			if raw.review[fact] is Dictionary:
				review[str(fact)] = raw.review[fact].duplicate(true)
		out.review = review
	if raw.has("visited") and raw.visited is Dictionary:
		var visited := {"dojo": true}
		for zone_id in raw.visited:
			if bool(raw.visited[zone_id]):
				visited[str(zone_id)] = true
		out.visited = visited
	if raw.has("active_rounds") and raw.active_rounds is Dictionary:
		var rounds := {}
		for zone_id in raw.active_rounds:
			if raw.active_rounds[zone_id] is Dictionary:
				var entry: Dictionary = raw.active_rounds[zone_id]
				var recipes: Array = entry.get("recipes", []) if entry.get("recipes", []) is Array else []
				if recipes.size() == 5:
					rounds[str(zone_id)] = {
						"recipes": recipes,
						"index": clampi(int(entry.get("index", 0)), 0, 5),
						"results": _normalize_results(entry.get("results", [])),
						"seconds": maxi(0, int(entry.get("seconds", 0))),
						"seed": maxi(1, int(entry.get("seed", 1))),
						"level": clampi(int(entry.get("level", 0)), 0, 2)
					}
		out.active_rounds = rounds
	if raw.has("sessions"):
		out.sessions = maxi(0, int(raw.get("sessions", 0)))
	if raw.has("hero") and raw.hero is Dictionary:
		var hero: Dictionary = raw.hero
		if hero.has("x") and hero.has("z"):
			out.hero = {"x": float(hero.x), "z": float(hero.z), "yaw": float(hero.get("yaw", 0.0))}
	if raw.has("stats") and raw.stats is Dictionary:
		for key in out.stats:
			if raw.stats.has(key):
				if out.stats[key] is bool:
					out.stats[key] = bool(raw.stats[key])
				else:
					out.stats[key] = maxi(0, int(raw.stats[key]))
	if raw.has("settings") and raw.settings is Dictionary:
		out.settings = _normalize_settings(raw.settings)
	return out

static func _normalize_zone(raw: Dictionary) -> Dictionary:
	var zone := default_zone()
	zone.stars = clampi(int(raw.get("stars", 0)), 0, 3)
	zone.rounds = maxi(0, int(raw.get("rounds", 0)))
	zone.questions = maxi(0, int(raw.get("questions", 0)))
	zone.first_correct = clampi(int(raw.get("first_correct", 0)), 0, maxi(1, zone.questions))
	zone.attempts = maxi(0, int(raw.get("attempts", 0)))
	zone.seal = bool(raw.get("seal", false)) or zone.rounds > 0
	zone.strong_streak = clampi(int(raw.get("strong_streak", 0)), 0, 5)
	zone.best_first_try = clampi(int(raw.get("best_first_try", 0)), 0, 5)
	return zone

static func _normalize_results(raw) -> Array:
	var results: Array = [0, 0, 0, 0, 0]
	if raw is Array:
		for i in range(mini(5, raw.size())):
			results[i] = clampi(int(raw[i]), 0, 2)
	return results

static func _normalize_settings(raw: Dictionary) -> Dictionary:
	var out := default_settings()
	out.sfx = bool(raw.get("sfx", out.sfx))
	out.bgm = bool(raw.get("bgm", out.bgm))
	out.volume = clampf(float(raw.get("volume", out.volume)), 0.0, 1.0)
	out.support_mode = clampi(int(raw.get("support_mode", out.support_mode)), 0, 2)
	out.visual_hints = bool(raw.get("visual_hints", out.visual_hints))
	out.reduce_motion = bool(raw.get("reduce_motion", out.reduce_motion))
	out.camera_speed = clampi(int(raw.get("camera_speed", out.camera_speed)), 0, 2)
	out.parent_override = bool(raw.get("parent_override", out.parent_override))
	out.unlock_all_forms = bool(raw.get("unlock_all_forms", out.unlock_all_forms))
	out.flight_enabled = bool(raw.get("flight_enabled", out.flight_enabled))
	out.time_of_day = clampi(int(raw.get("time_of_day", out.time_of_day)), 0, 2)
	out.show_controls = bool(raw.get("show_controls", out.show_controls))
	var lang := str(raw.get("lang", out.lang))
	out.lang = lang if lang in ["en", "ar", "fr"] else "ar"
	return out

static func zone_state(progress: Dictionary, zone_id: String) -> Dictionary:
	if not progress.has("zones") or not (progress.zones is Dictionary):
		progress["zones"] = {}
	if not progress.zones.has(zone_id) or not (progress.zones[zone_id] is Dictionary):
		progress.zones[zone_id] = default_zone()
	var zone: Dictionary = progress.zones[zone_id]
	var d := default_zone()
	for key in d:
		if not zone.has(key):
			zone[key] = d[key]
	return zone

static func zone_level(progress: Dictionary, zone_id: String) -> int:
	if not progress.has("zone_levels") or not (progress.zone_levels is Dictionary):
		progress["zone_levels"] = {}
	return clampi(int(progress.zone_levels.get(zone_id, 0)), 0, 2)

static func is_mastered(progress: Dictionary, zone_id: String) -> bool:
	if bool(progress.get("settings", {}).get("parent_override", false)):
		return true
	var zones: Dictionary = progress.get("zones", {})
	if not zones.has(zone_id):
		return false
	return bool(zones[zone_id].get("seal", false))

static func confusion_key(target: String, chosen: String) -> String:
	return "%s>%s" % [target, chosen]

static func log_confusion(progress: Dictionary, target: String, chosen: String) -> void:
	if target == chosen:
		return
	if not (progress.get("confusions") is Dictionary):
		progress["confusions"] = {}
	var key := confusion_key(target, chosen)
	progress.confusions[key] = int(progress.confusions.get(key, 0)) + 1
	while progress.confusions.size() > MAX_CONFUSIONS:
		var weakest_key := ""
		var weakest := 1 << 30
		for k in progress.confusions:
			var c := int(progress.confusions[k])
			if c < weakest:
				weakest = c
				weakest_key = str(k)
		if weakest_key == "":
			break
		progress.confusions.erase(weakest_key)

class_name WorldEntities
extends Node3D

# Manages all living world entities cleanly outside world.gd:
# 1. 5 animated friendly Dragon Ball NPCs with Arabic greeting dialogues
# 2. 12 child-friendly non-violent enemy patrols with HP bars & respawn
# 3. Giant animated 3D Shenron emerald dragon summoned when all 7 Dragon Balls are gathered!

signal enemy_defeated(enemy_name_ar: String, pos: Vector3, reward_orbs: int)
signal npc_greeted(npc_name_ar: String, line_ar: String)
signal shenron_summoned
signal shenron_dismissed

var world = null
var npcs: Array = []
var enemies: Array = []

var shenron_root: Node3D = null
var shenron_active := false
var _shenron_segments: Array = []
var _shenron_balls: Array = []
var _shenron_whiskers: Array = []
var _t := 0.0

func _ready() -> void:
	_build_npcs()
	_build_enemies()

# ---------------------------------------------------------------------------
# Friendly Dragon Ball NPCs (5 iconic allies)
# ---------------------------------------------------------------------------
func _build_npcs() -> void:
	var defs := [
		{
			"id": "piccolo", "name_ar": "بيكولو", "pos": Vector2(-11.0, 9.0),
			"skin": Color("4aa644"), "outfit": Color("5e35b1"), "accent": Color("f4f8ff"),
			"hair": Color("4aa644"), "turban": true, "cape": true,
			"line_ar": "مَرْحَبًا يَا غوكو! تَدَرَّبْ جَيِّدًا وَاضْغَطْ (Space) مَرَّتَيْنِ لِلطَّيَرَانِ!",
		},
		{
			"id": "vegeta", "name_ar": "فيجيتا", "pos": Vector2(-325.0, 14.0),
			"skin": Color("f2c29b"), "outfit": Color("1a3c8c"), "accent": Color("f4f8ff"),
			"hair": Color("141822"), "turban": false, "cape": false,
			"line_ar": "هيا يَا كاكاروت! أَرِنِي قُوَّةَ عَقْلِكَ فِي الْكُولُوسْيُومِ وَالْقِتَالِ!",
		},
		{
			"id": "roshi", "name_ar": "موتين روشي", "pos": Vector2(2.0, -356.0),
			"skin": Color("eeba92"), "outfit": Color("ff7a20"), "accent": Color("8e2c24"),
			"hair": Color("f4f4f6"), "turban": false, "cape": false, "shell": true,
			"line_ar": "أَهْلًا بِكَ فِي مَنْزِلِ السُّلَحْفَاةِ! الْعِلْمُ مِثْلُ الْكِي، يَكْبُرُ كُلَّ يَوْمٍ!",
		},
		{
			"id": "bulma", "name_ar": "بولما", "pos": Vector2(-16.0, 344.0),
			"skin": Color("f6c8a8"), "outfit": Color("ff6c8c"), "accent": Color("32b8d8"),
			"hair": Color("38c8d8"), "turban": false, "cape": false,
			"line_ar": "رَادَارُ التِّنِّينِ يَعْمَلُ! ابْحَثْ عَنِ الْكُرَاتِ السَّبْعِ لِاسْتِدْعَاءِ شينرون!",
		},
		{
			"id": "gohan", "name_ar": "غوهان", "pos": Vector2(342.0, 34.0),
			"skin": Color("f5c59c"), "outfit": Color("7e3bb5"), "accent": Color("d63030"),
			"hair": Color("181c28"), "turban": false, "cape": false, "scale": 0.80,
			"line_ar": "يَا أَبِي! حَلُّ مَسَائِلِ الرِّيَاضِيَّاتِ وَالْقِرَاءَةِ أَسْهَلُ مَعَكَ!",
		},
	]
	for d in defs:
		var p2: Vector2 = d.pos
		var gy := WorldLayout.ground_height(p2.x, p2.y)
		var root := _make_npc_rig(d)
		root.name = "NPC_" + str(d.id)
		root.position = Vector3(p2.x, gy, p2.y)
		add_child(root)
		var lbl := MeshKit.label3d(root, str(d.name_ar), Vector3(0, 2.75 * float(d.get("scale", 1.0)), 0), 54, 0.008, Color("fff3c4"), true, true, Vector3.ZERO, 12, Color("10203a"))
		lbl.visibility_range_end = 55.0
		var entry := {
			"id": str(d.id), "name_ar": str(d.name_ar), "line_ar": str(d.line_ar),
			"node": root, "pos": root.position, "wave_timer": 0.0,
			"arm_r": root.get_node_or_null("ArmR"),
			"phase": float(npcs.size()) * 1.4,
		}
		npcs.append(entry)

func _make_npc_rig(d: Dictionary) -> Node3D:
	var n := Node3D.new()
	var sc := float(d.get("scale", 1.0))
	n.scale = Vector3.ONE * sc
	var skin := MeshKit.toon(d.skin, Color("ffe8d4"), 0.16)
	var outfit := MeshKit.toon(d.outfit, Color("ffffff"), 0.18)
	var accent := MeshKit.toon(d.accent, Color("ffffff"), 0.14)
	var hair_mat := MeshKit.toon(d.hair, Color("cce0ff"), 0.18)

	# Legs
	MeshKit.capsule(n, 0.13, 0.72, Vector3(-0.16, 0.44, 0), outfit)
	MeshKit.capsule(n, 0.13, 0.72, Vector3(0.16, 0.44, 0), outfit)
	# Torso
	MeshKit.cyl(n, 0.24, 0.30, 0.76, Vector3(0, 1.18, 0), outfit, Vector3.ZERO, 12)
	MeshKit.torus(n, 0.21, 0.28, Vector3(0, 0.84, 0), accent, Vector3.ZERO, 16, 6)
	# Optional Piccolo cape or Roshi turtle shell
	if bool(d.get("cape", false)):
		MeshKit.box(n, Vector3(0.72, 1.05, 0.12), Vector3(0, 1.08, 0.28), accent, Vector3(0.18, 0, 0))
		MeshKit.box(n, Vector3(0.95, 0.22, 0.42), Vector3(0, 1.56, 0.04), accent)
	if bool(d.get("shell", false)):
		MeshKit.sphere(n, 0.42, Vector3(0, 1.18, 0.28), MeshKit.toon(Color("5d3a78"), Color("b388ff"), 0.16), Vector3(0.95, 1.12, 0.56))
	# Head & eyes
	var head := Node3D.new()
	head.position = Vector3(0, 1.78, 0)
	n.add_child(head)
	MeshKit.sphere(head, 0.22, Vector3.ZERO, skin, Vector3(0.96, 1.04, 0.96), 14, 10)
	var eye_m := MeshKit.toon(Color("121620"), Color.WHITE, 0.1)
	for sx in [-0.075, 0.075]:
		MeshKit.sphere(head, 0.032, Vector3(sx, 0.02, -0.20), eye_m)
	if bool(d.get("turban", false)):
		MeshKit.sphere(head, 0.26, Vector3(0, 0.18, 0.02), accent, Vector3(1.12, 0.72, 1.12))
	else:
		MeshKit.sphere(head, 0.24, Vector3(0, 0.14, 0.06), hair_mat, Vector3(1.06, 0.86, 1.04))
		if str(d.id) == "vegeta":
			MeshKit.hair_lock(head, Vector3(0, 0.24, 0.04), Vector3(0.12, 0, 0), 0.14, 0.12, 0.42, hair_mat, 0.05)
	# Arms
	var arm_l := MeshKit.capsule(n, 0.09, 0.58, Vector3(-0.38, 1.24, 0), outfit)
	arm_l.name = "ArmL"
	var arm_r := Node3D.new()
	arm_r.name = "ArmR"
	arm_r.position = Vector3(0.38, 1.48, 0)
	n.add_child(arm_r)
	MeshKit.capsule(arm_r, 0.09, 0.58, Vector3(0, -0.24, 0), outfit)
	MeshKit.sphere(arm_r, 0.085, Vector3(0, -0.56, 0), skin)
	return n

func nearest_npc(hero_pos: Vector3, max_dist: float = 8.0) -> Dictionary:
	var best: Dictionary = {}
	var best_d2 := max_dist * max_dist
	for npc in npcs:
		var node: Node3D = npc.node
		if node == null or not is_instance_valid(node):
			continue
		var d2 := hero_pos.distance_squared_to(node.global_position)
		if d2 < best_d2:
			best_d2 = d2
			best = npc
	return best

func interact_npc(npc: Dictionary) -> void:
	if npc.is_empty():
		return
	npc.wave_timer = 1.6
	npc_greeted.emit(str(npc.name_ar), str(npc.line_ar))

# ---------------------------------------------------------------------------
# Child-Friendly Enemies (12 patrols, non-violent cartoon Ki pop defeat!)
# ---------------------------------------------------------------------------
func _build_enemies() -> void:
	var spots := [
		["saibaman", Vector2(-58.0, -48.0)],
		["saibaman", Vector2(64.0, -54.0)],
		["saibaman", Vector2(-62.0, 56.0)],
		["frieza_drone", Vector2(-148.0, -135.0)],
		["frieza_drone", Vector2(158.0, -138.0)],
		["frieza_drone", Vector2(165.0, 142.0)],
		["rr_bot", Vector2(-288.0, 32.0)],
		["rr_bot", Vector2(288.0, 26.0)],
		["rr_bot", Vector2(-142.0, 152.0)],
		["cell_jr", Vector2(-290.0, -24.0)],
		["cell_jr", Vector2(286.0, -18.0)],
		["cell_jr", Vector2(32.0, 290.0)],
	]
	for i in range(spots.size()):
		var kind := str(spots[i][0])
		var home: Vector2 = spots[i][1]
		var gy := WorldLayout.ground_height(home.x, home.y)
		var info := _enemy_meta(kind)
		var node := _make_enemy_rig(kind, info)
		node.name = "Enemy_%s_%02d" % [kind, i]
		node.position = Vector3(home.x, gy + (1.6 if kind == "frieza_drone" else 0.0), home.y)
		add_child(node)
		var hp_fill: MeshInstance3D = node.get_node("HpBar/Fill")
		enemies.append({
			"kind": kind, "name_ar": str(info.name_ar),
			"hp": int(info.hp), "max_hp": int(info.hp),
			"reward": int(info.reward),
			"home": home, "pos": node.position, "node": node,
			"hp_fill": hp_fill, "alive": true, "respawn": 0.0,
			"phase": float(i) * 0.9, "hover": kind == "frieza_drone",
			"hit_flash": 0.0, "knock_vel": Vector3.ZERO,
		})

func _enemy_meta(kind: String) -> Dictionary:
	match kind:
		"saibaman":
			return {"name_ar": "سايبامان", "hp": 45, "reward": 2, "color": Color("64b844")}
		"frieza_drone":
			return {"name_ar": "طائرة فريزا", "hp": 60, "reward": 3, "color": Color("b868e8")}
		"rr_bot":
			return {"name_ar": "روبوت الريد ريبون", "hp": 75, "reward": 3, "color": Color("d84848")}
		_:
			return {"name_ar": "سيل جونيور", "hp": 110, "reward": 5, "color": Color("2a94e6")}

func _make_enemy_rig(kind: String, info: Dictionary) -> Node3D:
	var n := Node3D.new()
	var col: Color = info.color
	var m := MeshKit.toon(col, Color("ffffff"), 0.22)
	var eye_m := MeshKit.glow(Color("ff3030"), 1.3, 1.0)
	var dark := MeshKit.toon(Color("222634"), Color("667899"), 0.16)
	match kind:
		"saibaman":
			MeshKit.capsule(n, 0.36, 0.85, Vector3(0, 0.65, 0), m)
			MeshKit.sphere(n, 0.38, Vector3(0, 1.28, 0), m, Vector3(1.12, 0.88, 1.0))
			for sx in [-0.14, 0.14]:
				MeshKit.sphere(n, 0.075, Vector3(sx, 1.32, -0.32), eye_m)
		"frieza_drone":
			MeshKit.sphere(n, 0.68, Vector3(0, 0.6, 0), m, Vector3(1.18, 0.72, 1.18))
			MeshKit.torus(n, 0.66, 0.82, Vector3(0, 0.55, 0), dark, Vector3.ZERO, 18, 5)
			MeshKit.sphere(n, 0.20, Vector3(0, 0.62, -0.62), eye_m)
		"rr_bot":
			MeshKit.box(n, Vector3(0.95, 1.15, 0.78), Vector3(0, 1.08, 0), m)
			MeshKit.box(n, Vector3(0.75, 0.45, 0.65), Vector3(0, 1.92, 0), dark)
			MeshKit.box(n, Vector3(0.55, 0.16, 0.16), Vector3(0, 1.94, -0.34), eye_m)
			MeshKit.cyl(n, 0.18, 0.18, 0.72, Vector3(-0.32, 0.36, 0), dark, Vector3.ZERO, 10)
			MeshKit.cyl(n, 0.18, 0.18, 0.72, Vector3(0.32, 0.36, 0), dark, Vector3.ZERO, 10)
		_:
			# Cell Jr. cute mini-boss
			MeshKit.capsule(n, 0.38, 0.92, Vector3(0, 0.72, 0), m)
			MeshKit.sphere(n, 0.42, Vector3(0, 1.48, 0), m, Vector3(1.08, 1.0, 1.02))
			MeshKit.box(n, Vector3(0.18, 0.58, 0.16), Vector3(-0.28, 1.92, 0), dark, Vector3(0, 0, 0.26))
			MeshKit.box(n, Vector3(0.18, 0.58, 0.16), Vector3(0.28, 1.92, 0), dark, Vector3(0, 0, -0.26))
			MeshKit.box(n, Vector3(0.72, 0.52, 0.12), Vector3(0, 1.05, 0.44), dark, Vector3(0.24, 0, 0))
			for sx in [-0.14, 0.14]:
				MeshKit.sphere(n, 0.08, Vector3(sx, 1.52, -0.36), MeshKit.glow(Color("ffe85a"), 1.2, 1.0))

	# Floating 3D HP bar
	var bar := Node3D.new()
	bar.name = "HpBar"
	bar.position = Vector3(0, 2.55, 0)
	n.add_child(bar)
	MeshKit.no_shadow(MeshKit.box(bar, Vector3(1.45, 0.18, 0.06), Vector3.ZERO, MeshKit.mat(Color("161a24"), 1.0, 0.0, Color.BLACK, 0.0, true)))
	var fill := MeshKit.no_shadow(MeshKit.box(bar, Vector3(1.36, 0.12, 0.08), Vector3.ZERO, MeshKit.mat(Color("4be87a"), 1.0, 0.0, Color("20b84c"), 0.5, true)))
	fill.name = "Fill"
	MeshKit.label3d(n, str(info.name_ar), Vector3(0, 2.95, 0), 42, 0.007, Color("ffd8d8"), true, true, Vector3.ZERO, 10, Color("2a0e14"))
	return n

func damage_in_sphere(center: Vector3, radius: float, dmg: int) -> int:
	var hits := 0
	var r2 := radius * radius
	for e in enemies:
		if not bool(e.alive):
			continue
		var node: Node3D = e.node
		if node == null or not is_instance_valid(node):
			continue
		var ep: Vector3 = node.global_position + Vector3(0, 1.0, 0)
		if ep.distance_squared_to(center) <= r2:
			_apply_enemy_damage(e, dmg, (ep - center).normalized())
			hits += 1
	return hits

func damage_in_beam(origin: Vector3, dir: Vector3, length: float, radius: float, dmg: int) -> int:
	var hits := 0
	var d_norm := dir.normalized()
	for e in enemies:
		if not bool(e.alive):
			continue
		var node: Node3D = e.node
		if node == null or not is_instance_valid(node):
			continue
		var ep: Vector3 = node.global_position + Vector3(0, 1.0, 0)
		var rel := ep - origin
		var proj := rel.dot(d_norm)
		if proj < -0.5 or proj > length:
			continue
		var closest := origin + d_norm * clampf(proj, 0.0, length)
		if ep.distance_to(closest) <= radius:
			_apply_enemy_damage(e, dmg, d_norm)
			hits += 1
	return hits

func _apply_enemy_damage(e: Dictionary, dmg: int, push_dir: Vector3) -> void:
	e.hp = maxi(0, int(e.hp) - dmg)
	e.hit_flash = 0.22
	var pd := Vector3(push_dir.x, 0.0, push_dir.z)
	if pd.length_squared() > 0.001:
		e.knock_vel = pd.normalized() * 8.5
	var ratio := float(e.hp) / float(maxi(1, int(e.max_hp)))
	var fill: MeshInstance3D = e.hp_fill
	if fill != null:
		fill.scale.x = maxf(0.04, ratio)
		var bar_col := Color("4be87a") if ratio > 0.5 else (Color("ffd044") if ratio > 0.25 else Color("ff5858"))
		fill.material_override = MeshKit.mat(bar_col, 1.0, 0.0, bar_col, 0.45, true)
	if int(e.hp) <= 0:
		e.alive = false
		e.respawn = 32.0
		var node: Node3D = e.node
		var death_pos := node.global_position if node != null else Vector3.ZERO
		if node != null:
			node.visible = false
		_spawn_pop_burst(death_pos + Vector3(0, 1.1, 0))
		enemy_defeated.emit(str(e.name_ar), death_pos, int(e.reward))

func _spawn_pop_burst(pos: Vector3) -> void:
	var burst := Node3D.new()
	add_child(burst)
	burst.global_position = pos
	var cols := [Color("ffe45e"), Color("5ce8ff"), Color("ff78c8"), Color("82ff98")]
	for i in range(6):
		var a := float(i) * TAU / 6.0
		var p := MeshKit.no_shadow(MeshKit.sphere(burst, 0.22, Vector3.ZERO, MeshKit.glow(cols[i % cols.size()], 1.8, 0.9, true), Vector3.ONE, 8, 5))
		var tw := p.create_tween()
		tw.set_parallel(true)
		tw.tween_property(p, "position", Vector3(cos(a) * 2.4, 1.4, sin(a) * 2.4), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(p, "scale", Vector3.ONE * 0.04, 0.42)
	var clean_tw := burst.create_tween()
	clean_tw.tween_interval(0.46)
	clean_tw.tween_callback(burst.queue_free)

# ---------------------------------------------------------------------------
# Giant Animated 3D Shenron Dragon (ONLY summoned when all 7 Dragon Balls held!)
# ---------------------------------------------------------------------------
func summon_shenron(hero_pos: Vector3, hero_yaw: float) -> void:
	if shenron_active:
		return
	shenron_active = true
	if shenron_root != null and is_instance_valid(shenron_root):
		shenron_root.queue_free()
	_shenron_segments.clear()
	_shenron_balls.clear()
	_shenron_whiskers.clear()

	shenron_root = Node3D.new()
	shenron_root.name = "Shenron3D"
	var fwd := Vector3(-sin(hero_yaw), 0.0, -cos(hero_yaw)).normalized()
	var spawn_xz := Vector2(hero_pos.x, hero_pos.z) + Vector2(fwd.x, fwd.z) * 18.0
	var gy := WorldLayout.ground_height(spawn_xz.x, spawn_xz.y)
	shenron_root.position = Vector3(spawn_xz.x, gy, spawn_xz.y)
	# Face Shenron toward Goku
	shenron_root.rotation.y = atan2(hero_pos.x - spawn_xz.x, hero_pos.z - spawn_xz.y)
	add_child(shenron_root)

	var scale_green := MeshKit.toon(Color("1f9c46"), Color("98ffaa"), 0.35, Color("0a4d1f"), 0.22, 0.12, 0.45)
	var belly_gold := MeshKit.toon(Color("e8d278"), Color("fff8c4"), 0.25, Color("b89620"), 0.12, 0.10, 0.52)
	var antler_gold := MeshKit.toon(Color("f4c430"), Color("fff8d0"), 0.40, Color("d49810"), 0.28, 0.35, 0.32)
	var eye_red := MeshKit.glow(Color("ff2020"), 2.8, 1.0)
	var cloud_mat := MeshKit.mat(Color("143624"), 1.0, 0.0, Color("20783c"), 0.45, true, 0.78)
	var beam_mat := MeshKit.aura_mat(Color("fff89e"), Color("34d868"), 3.6, 0.48)

	# Glowing summoning pillar & dark emerald cloud swirl base
	MeshKit.no_shadow(MeshKit.cyl(shenron_root, 3.8, 1.4, 52.0, Vector3(0, 26.0, 0), beam_mat, Vector3.ZERO, 20))
	for ci in range(7):
		var ca := float(ci) * TAU / 7.0
		MeshKit.no_shadow(MeshKit.sphere(shenron_root, 3.2, Vector3(cos(ca) * 3.8, 1.2, sin(ca) * 3.8), cloud_mat, Vector3(1.3, 0.65, 1.3), 12, 7))

	# 7 glowing Dragon Balls orbiting at Shenron's base!
	var db_shell := MeshKit.glow(Color("ff9e14"), 2.0, 0.95)
	for bi in range(7):
		var ba := float(bi) * TAU / 7.0
		var b := MeshKit.no_shadow(MeshKit.sphere(shenron_root, 0.62, Vector3(cos(ba) * 6.5, 2.2, sin(ba) * 6.5), db_shell, Vector3.ONE, 12, 8))
		_shenron_balls.append({"node": b, "angle": ba})

	# 24 tightly overlapping sinuous emerald body segments coiling 24 meters skyward
	var seg_count := 24
	for si in range(seg_count):
		var k := float(si) / float(seg_count - 1)
		var seg := Node3D.new()
		var base_x := sin(k * PI * 2.2) * (6.2 * (1.0 - k * 0.35))
		var base_y := 1.8 + k * 21.5
		var base_z := cos(k * PI * 1.9) * (3.6 * (1.0 - k * 0.3)) - k * 1.5
		var rad := lerpf(1.92, 1.32, k * 0.65)
		seg.position = Vector3(base_x, base_y, base_z)
		shenron_root.add_child(seg)
		MeshKit.sphere(seg, rad, Vector3.ZERO, scale_green, Vector3(1.05, 1.05, 1.35), 16, 12)
		MeshKit.sphere(seg, rad * 0.76, Vector3(0, -rad * 0.34, rad * 0.22), belly_gold, Vector3(0.95, 0.68, 1.15), 12, 8)
		# Golden dorsal ridge spine
		MeshKit.cone(seg, rad * 0.34, rad * 1.35, Vector3(0, rad * 0.96, 0), antler_gold, Vector3(-0.35, 0, 0), 6, 0.08)
		_shenron_segments.append({"node": seg, "base": seg.position, "k": k})

	# Majestic sculpted dragon head perched above the S-coil looking down at Goku (+Z local)
	var head := Node3D.new()
	head.name = "ShenronHead"
	head.position = Vector3(0.0, 23.8, 2.4)
	head.rotation = Vector3(0.28, 0.0, 0.0)
	shenron_root.add_child(head)
	# Cranium, roaring snout, lower jaw & golden mane
	MeshKit.sphere(head, 2.25, Vector3(0, 0, 0), scale_green, Vector3(1.08, 0.96, 1.28), 16, 10)
	MeshKit.box(head, Vector3(2.3, 1.45, 3.8), Vector3(0, -0.25, 2.5), scale_green)
	MeshKit.box(head, Vector3(1.95, 0.72, 3.3), Vector3(0, -1.35, 2.2), belly_gold)
	MeshKit.box(head, Vector3(1.85, 0.28, 0.45), Vector3(0, -0.98, 4.0), MeshKit.toon(Color("fff8f0"), Color.WHITE, 0.1))
	for mx in [-1.5, 0.0, 1.5]:
		MeshKit.cone(head, 0.65, 2.8, Vector3(mx, 1.2, -1.8), scale_green, Vector3(-1.1, 0, -mx * 0.2), 6, 0.12)
	# Glowing ruby-red dragon eyes
	for sx in [-1.15, 1.15]:
		MeshKit.sphere(head, 0.48, Vector3(sx, 0.55, 1.75), eye_red, Vector3(1.1, 0.8, 0.7), 10, 6)
		# Golden branching antlers
		MeshKit.cyl(head, 0.28, 0.14, 4.2, Vector3(sx * 1.15, 2.2, -1.1), antler_gold, Vector3(-0.65, 0, -sx * 0.32), 8)
		MeshKit.cyl(head, 0.16, 0.08, 2.1, Vector3(sx * 1.85, 3.1, -1.8), antler_gold, Vector3(-0.35, 0, -sx * 0.85), 6)
		# Flowing emerald dragon whiskers
		var wh := MeshKit.cyl(head, 0.12, 0.04, 6.2, Vector3(sx * 1.25, -0.55, 3.6), antler_gold, Vector3(0.25, 0, -sx * 1.18), 6)
		_shenron_whiskers.append({"node": wh, "side": sx})

	# Rise-in animation
	shenron_root.scale = Vector3(0.2, 0.05, 0.2)
	var tw := shenron_root.create_tween()
	tw.tween_property(shenron_root, "scale", Vector3.ONE, 0.85).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	shenron_summoned.emit()

func dismiss_shenron() -> void:
	if not shenron_active:
		return
	shenron_active = false
	if shenron_root != null and is_instance_valid(shenron_root):
		var old := shenron_root
		var tw := old.create_tween()
		tw.tween_property(old, "scale", Vector3(0.05, 0.05, 0.05), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(old.queue_free)
	shenron_root = null
	_shenron_segments.clear()
	_shenron_balls.clear()
	_shenron_whiskers.clear()
	shenron_dismissed.emit()

# ---------------------------------------------------------------------------
# Frame update
# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	_t += delta
	var hero_pos: Vector3 = world.hero.global_position if (world != null and world.hero != null) else Vector3.ZERO

	# Animate NPCs
	for npc in npcs:
		var node: Node3D = npc.node
		if node == null or not is_instance_valid(node):
			continue
		var d2 := hero_pos.distance_squared_to(node.global_position)
		if d2 < 22.0 * 22.0:
			var target_yaw := atan2(node.global_position.x - hero_pos.x, node.global_position.z - hero_pos.z)
			node.rotation.y = lerp_angle(node.rotation.y, target_yaw, clampf(delta * 3.5, 0.0, 1.0))
		node.position.y = (npc.pos as Vector3).y + sin(_t * 2.2 + float(npc.phase)) * 0.03
		var arm_r: Node3D = npc.arm_r
		if arm_r != null:
			if float(npc.wave_timer) > 0.0:
				npc.wave_timer = float(npc.wave_timer) - delta
				arm_r.rotation.z = -2.4 + sin(_t * 14.0) * 0.35
			else:
				arm_r.rotation.z = lerpf(arm_r.rotation.z, 0.0, clampf(delta * 6.0, 0.0, 1.0))

	# Animate Enemies
	for e in enemies:
		var node: Node3D = e.node
		if node == null or not is_instance_valid(node):
			continue
		if not bool(e.alive):
			e.respawn = float(e.respawn) - delta
			if float(e.respawn) <= 0.0:
				e.alive = true
				e.hp = int(e.max_hp)
				node.visible = true
				var hp_fill: MeshInstance3D = e.hp_fill
				if hp_fill != null:
					hp_fill.scale.x = 1.0
					hp_fill.material_override = MeshKit.mat(Color("4be87a"), 1.0, 0.0, Color("20b84c"), 0.45, true)
			continue
		var home: Vector2 = e.home
		var ang := _t * 0.45 + float(e.phase)
		var patrol_x := home.x + cos(ang) * 5.2
		var patrol_z := home.y + sin(ang) * 4.2
		var kv: Vector3 = e.knock_vel
		if kv.length_squared() > 0.05:
			e.knock_vel = kv * maxf(0.0, 1.0 - delta * 6.0)
			node.position += kv * delta
		else:
			node.position.x = lerpf(node.position.x, patrol_x, clampf(delta * 1.4, 0.0, 1.0))
			node.position.z = lerpf(node.position.z, patrol_z, clampf(delta * 1.4, 0.0, 1.0))
		var base_y := WorldLayout.ground_height(node.position.x, node.position.z)
		var hover_off := (1.8 + sin(_t * 3.0 + float(e.phase)) * 0.45) if bool(e.hover) else absf(sin(_t * 4.0 + float(e.phase))) * 0.14
		node.position.y = base_y + hover_off
		node.rotation.y = lerp_angle(node.rotation.y, atan2(node.position.x - hero_pos.x, node.position.z - hero_pos.z), clampf(delta * 2.4, 0.0, 1.0))
		if float(e.hit_flash) > 0.0:
			e.hit_flash = float(e.hit_flash) - delta
			var s := 1.0 + sin(_t * 45.0) * 0.10
			node.scale = Vector3(s, 0.92, s)
		else:
			node.scale = Vector3.ONE

	# Animate 3D Shenron!
	if shenron_active and shenron_root != null and is_instance_valid(shenron_root):
		for seg in _shenron_segments:
			var sn: Node3D = seg.node
			var bp: Vector3 = seg.base
			var k: float = float(seg.k)
			sn.position = bp + Vector3(sin(_t * 2.1 + k * 5.0) * 0.85, sin(_t * 1.7 + k * 3.5) * 0.25, cos(_t * 1.9 + k * 4.0) * 0.45)
		for b in _shenron_balls:
			var bn: Node3D = b.node
			var ba := float(b.angle) + _t * 1.15
			bn.position = Vector3(cos(ba) * 6.5, 2.2 + sin(_t * 3.0 + float(b.angle)) * 0.65, sin(ba) * 6.5)
		for w in _shenron_whiskers:
			var wn: MeshInstance3D = w.node
			var sx: float = float(w.side)
			wn.rotation.z = -sx * 1.18 + sin(_t * 3.2) * 0.10 * sx

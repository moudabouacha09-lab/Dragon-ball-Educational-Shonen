class_name Landmarks
extends RefCounted

# Cel-shaded 3D landmarks with 100% Arabic signage and live animated nodes.

const GOLD := Color("ffcf5a")
const GOLD_WARM := Color("ffb43a")

static func _gold() -> ShaderMaterial:
	return MeshKit.toon(GOLD, Color("fff8cc"), 0.42, GOLD_WARM, 0.25, 0.55, 0.28)

static func _gold_glow() -> StandardMaterial3D:
	return MeshKit.mat(Color("ffd96e"), 0.3, 0.15, Color("ffc242"), 1.65, true)

static func _stone(light: float = 0.0) -> ShaderMaterial:
	return MeshKit.textured_toon(Color("cda868").lerp(Color("f0d8a8"), light), "stone_brick", 0.16, 0.56, Color("fff0cc"), 0.14, Color.BLACK, 0.0, 0.0, 0.85)

static func _stone_light() -> ShaderMaterial:
	return MeshKit.textured_toon(Color("e8cf94"), "cobble_plaza", 0.14, 0.54, Color("fff5dc"), 0.16, Color.BLACK, 0.0, 0.0, 0.82)

static func _stone_dark() -> ShaderMaterial:
	return MeshKit.textured_toon(Color("8f7340"), "stone_brick", 0.18, 0.60, Color("d8c298"), 0.12, Color.BLACK, 0.0, 0.0, 0.88)

static func _red() -> ShaderMaterial:
	return MeshKit.toon(Color("cc3b30"), Color("ff9e8a"), 0.28, Color.BLACK, 0.0, 0.05, 0.48)

static func _red_dark() -> ShaderMaterial:
	return MeshKit.toon(Color("8e2620"), Color("e07060"), 0.20, Color.BLACK, 0.0, 0.0, 0.56)

static func _teal() -> ShaderMaterial:
	return MeshKit.toon(Color("1e8094"), Color("88e6ff"), 0.28, Color.BLACK, 0.0, 0.08, 0.48)

static func _iron() -> ShaderMaterial:
	return MeshKit.toon(Color("8c6b50"), Color("ffd4b0"), 0.26, Color.BLACK, 0.0, 0.48, 0.42)

static func _iron_dark() -> ShaderMaterial:
	return MeshKit.toon(Color("5d4336"), Color("c8a088"), 0.20, Color.BLACK, 0.0, 0.42, 0.48)

static func _night() -> ShaderMaterial:
	return MeshKit.toon(Color("182942"), Color("6c98cc"), 0.22, Color.BLACK, 0.0, 0.05, 0.62)

static func _wood() -> ShaderMaterial:
	return MeshKit.textured_toon(Color("80522e"), "wood_planks", 0.28, 0.56, Color("dca878"), 0.14, Color.BLACK, 0.0, 0.0, 0.80)

static func _wood_dark() -> ShaderMaterial:
	return MeshKit.textured_toon(Color("4c2f1c"), "wood_planks", 0.30, 0.52, Color("9c704c"), 0.12, Color.BLACK, 0.0, 0.0, 0.82)

static func _paper() -> ShaderMaterial:
	return MeshKit.toon(Color("f5ead0"), Color("fff5dd"), 0.18, Color("ffe2a0"), 0.35, 0.0, 0.82)

# ---------------------------------------------------------------------------
# KI DOJO (دوجو الكي)
# ---------------------------------------------------------------------------

static func build_dojo(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "DojoLandmark"
	root.position = origin

	# Courtyard
	MeshKit.no_shadow(MeshKit.cyl(root, 24.0, 24.0, 0.24, Vector3(0, -0.06, 0), _stone_light(), Vector3.ZERO, 48))
	MeshKit.no_shadow(MeshKit.torus(root, 11.6, 12.3, Vector3(0, 0.075, 0), _gold(), Vector3.ZERO, 48, 6))
	MeshKit.no_shadow(MeshKit.torus(root, 19.6, 20.3, Vector3(0, 0.075, 0), _teal(), Vector3.ZERO, 48, 6))
	for i in range(8):
		var a := float(i) * TAU / 8.0
		var spoke := MeshKit.box(root, Vector3(7.0, 0.04, 0.34), Vector3(cos(a) * 15.9, 0.1, sin(a) * 15.9), _stone_dark())
		spoke.rotation.y = -a

	# Dojo hall
	var hall := Node3D.new()
	hall.name = "Hall"
	root.add_child(hall)
	MeshKit.box(hall, Vector3(24.5, 0.9, 15.5), Vector3(0, 0.2, -14), _wood_dark())
	MeshKit.box(hall, Vector3(8.5, 0.45, 1.8), Vector3(0, 0.225, -5.6), _stone_light())
	MeshKit.box(hall, Vector3(8.5, 0.22, 1.2), Vector3(0, 0.11, -4.6), _stone_light())
	MeshKit.box(hall, Vector3(20.0, 4.7, 12.0), Vector3(0, 3.25, -14), _paper())
	for x in [-10.0, -6.4, -3.2, 0.0, 3.2, 6.4, 10.0]:
		MeshKit.box(hall, Vector3(0.34, 4.7, 0.3), Vector3(x, 3.25, -7.95), _wood_dark())
	MeshKit.box(hall, Vector3(20.4, 0.34, 0.34), Vector3(0, 5.35, -7.95), _wood_dark())
	MeshKit.box(hall, Vector3(20.4, 0.34, 0.34), Vector3(0, 1.25, -7.95), _wood_dark())
	for x in [-8.2, -3.0, 3.0, 8.2]:
		MeshKit.cyl(hall, 0.42, 0.42, 5.0, Vector3(x, 3.4, -7.6), _red(), Vector3.ZERO, 14)
		MeshKit.box(hall, Vector3(1.15, 0.45, 1.15), Vector3(x, 6.05, -7.6), _gold())
	MeshKit.box(hall, Vector3(4.4, 4.3, 0.3), Vector3(0, 3.05, -7.86), _wood_dark())
	MeshKit.box(hall, Vector3(3.3, 3.4, 0.16), Vector3(0, 2.75, -7.7), MeshKit.mat(Color("ffdf9a"), 0.5, 0.0, Color("ffd27a"), 1.05))
	MeshKit.box(hall, Vector3(0.22, 3.6, 0.36), Vector3(0, 2.85, -7.62), _red())
	# Roof tiers
	var roof := MeshKit.textured_toon(Color("285a6a"), "roof_tiles", 0.26, 0.52, Color("7cd4ee"), 0.24, Color.BLACK, 0.0, 0.12, 0.48)
	MeshKit.box(hall, Vector3(27.5, 0.55, 17.8), Vector3(0, 6.2, -14), roof)
	MeshKit.box(hall, Vector3(22.5, 0.55, 13.6), Vector3(0, 6.82, -14), roof)
	MeshKit.box(hall, Vector3(16.5, 0.6, 9.6), Vector3(0, 7.44, -14), roof)
	MeshKit.box(hall, Vector3(19.0, 0.72, 1.9), Vector3(0, 8.06, -14), roof)
	MeshKit.box(hall, Vector3(28.0, 0.14, 0.5), Vector3(0, 6.52, -5.2), _gold())
	MeshKit.box(hall, Vector3(28.0, 0.14, 0.5), Vector3(0, 6.52, -22.8), _gold())
	for sx in [-1.0, 1.0]:
		MeshKit.sphere(hall, 0.65, Vector3(sx * 9.6, 8.4, -14), _gold())
		MeshKit.box(hall, Vector3(3.4, 0.3, 1.4), Vector3(sx * 13.9, 6.62, -5.2), roof).rotation.z = -sx * 0.42
		MeshKit.box(hall, Vector3(3.4, 0.3, 1.4), Vector3(sx * 13.9, 6.62, -22.8), roof).rotation.z = -sx * 0.42
	# Arabic hanging sign
	MeshKit.box(hall, Vector3(9.0, 1.9, 0.26), Vector3(0, 5.25, -7.4), _night())
	MeshKit.box(hall, Vector3(9.3, 0.14, 0.32), Vector3(0, 6.2, -7.4), _gold())
	MeshKit.box(hall, Vector3(9.3, 0.14, 0.32), Vector3(0, 4.3, -7.4), _gold())
	MeshKit.label3d(hall, "دُوجُو الكِي", Vector3(0, 5.25, -7.24), 108, 0.0095, GOLD, true, false, Vector3.ZERO, 10)

	# Entrance torii-style gate
	var gate := Node3D.new()
	gate.name = "KiGate"
	root.add_child(gate)
	for sx in [-1.0, 1.0]:
		MeshKit.cyl(gate, 0.56, 0.5, 6.6, Vector3(sx * 4.2, 3.3, 20), _red(), Vector3.ZERO, 14)
		MeshKit.cyl(gate, 0.82, 0.88, 0.55, Vector3(sx * 4.2, 0.27, 20), _stone_dark(), Vector3.ZERO, 14)
		MeshKit.box(gate, Vector3(1.15, 0.45, 1.2), Vector3(sx * 4.2, 6.65, 20), _gold())
	MeshKit.box(gate, Vector3(12.2, 0.54, 0.95), Vector3(0, 6.28, 20), _red())
	MeshKit.box(gate, Vector3(10.6, 0.42, 0.75), Vector3(0, 5.25, 20), _teal())
	MeshKit.box(gate, Vector3(12.3, 0.14, 1.06), Vector3(0, 6.58, 20), _gold())
	MeshKit.box(gate, Vector3(4.5, 1.45, 0.3), Vector3(0, 5.72, 20), _night())
	MeshKit.label3d(gate, "عَالَمُ الكِي", Vector3(0, 5.72, 19.82), 92, 0.0085, GOLD, true, false, Vector3(0, PI, 0), 8)
	MeshKit.label3d(gate, "عَالَمُ الكِي", Vector3(0, 5.72, 20.18), 92, 0.0085, GOLD, true, false, Vector3.ZERO, 8)

	# Four Arabic waystones pointing at the other landmarks
	var ways := [
		["pyramids", Vector2(-0.727, -0.686), Color("f2b24c")],
		["bridge", Vector2(0.74, -0.68), Color("5fd0e6")],
		["clock", Vector2(-0.73, 0.68), Color("ef7d6b")],
		["tower", Vector2(0.70, 0.71), Color("b58cff")],
	]
	for way in ways:
		var zone: Dictionary = WorldLayout.zone_by_id(str(way[0]))
		var dir: Vector2 = way[1]
		var base := Vector3(dir.x * 21.5, 0, dir.y * 21.5)
		var stone := Node3D.new()
		stone.position = base
		stone.rotation.y = atan2(dir.x, dir.y)
		root.add_child(stone)
		MeshKit.box(stone, Vector3(2.6, 0.5, 1.3), Vector3(0, 0.25, 0), _stone_dark())
		MeshKit.box(stone, Vector3(2.2, 3.5, 0.95), Vector3(0, 2.2, 0), _stone(0.25))
		MeshKit.sphere(stone, 0.64, Vector3(0, 4.55, 0), MeshKit.mat(way[2], 0.28, 0.1, way[2], 1.5), Vector3(0.85, 1.2, 0.85))
		MeshKit.label3d(stone, str(zone.name_ar), Vector3(0, 6.8, 0), 86, 0.007, way[2], true, true, Vector3.ZERO, 12)

	# Swaying banners (animated by world.gd)
	var b_idx := 0
	for corner in [Vector3(-17.5, 0, 8.0), Vector3(17.5, 0, 8.0), Vector3(-17.5, 0, -6.5), Vector3(17.5, 0, -6.5)]:
		MeshKit.cyl(root, 0.1, 0.08, 5.4, corner + Vector3(0, 2.7, 0), _wood_dark(), Vector3.ZERO, 8)
		var flag_pivot := Node3D.new()
		flag_pivot.name = "Banner%d" % b_idx
		flag_pivot.position = corner + Vector3(0, 4.55, 0)
		root.add_child(flag_pivot)
		var fc := Color("c43b32").lerp(Color("1f7a8c"), 0.5 if corner.x > 0 else 0.0)
		MeshKit.box(flag_pivot, Vector3(2.3, 1.25, 0.08), Vector3(1.2, 0, 0), ShadersKit.foliage_material(fc, fc.lightened(0.25), 0.16))
		MeshKit.sphere(root, 0.16, corner + Vector3(0, 5.5, 0), _gold())
		b_idx += 1

	# Interactive training dummies (spin when Goku fires Kamehameha nearby!)
	var d_idx := 0
	for dummy in [Vector3(-11.5, 0, 3.0), Vector3(-9.0, 0, 8.5)]:
		var dnode := Node3D.new()
		dnode.name = "Dummy%d" % d_idx
		dnode.position = dummy
		root.add_child(dnode)
		MeshKit.cyl(dnode, 0.16, 0.14, 1.5, Vector3(0, 0.75, 0), _wood_dark(), Vector3.ZERO, 8)
		MeshKit.cyl(dnode, 0.42, 0.36, 1.15, Vector3(0, 1.9, 0), MeshKit.toon(Color("e2b96e"), Color("fff0c0"), 0.18), Vector3.ZERO, 12)
		MeshKit.box(dnode, Vector3(1.9, 0.2, 0.2), Vector3(0, 2.05, 0), _wood())
		MeshKit.sphere(dnode, 0.32, Vector3(0, 2.85, 0), MeshKit.toon(Color("ead092"), Color("fff4cc"), 0.2))
		MeshKit.box(dnode, Vector3(0.9, 0.16, 0.9), Vector3(0, 0.08, 0), _stone_dark())
		d_idx += 1

	# Stone lanterns
	for lp in [Vector3(-12, 0, 12), Vector3(12, 0, 12), Vector3(-18, 0, -2), Vector3(18, 0, -2)]:
		MeshKit.box(root, Vector3(0.95, 0.35, 0.95), lp + Vector3(0, 0.175, 0), _stone_dark())
		MeshKit.box(root, Vector3(0.38, 1.4, 0.38), lp + Vector3(0, 1.05, 0), _stone())
		MeshKit.box(root, Vector3(0.82, 0.72, 0.82), lp + Vector3(0, 2.1, 0), MeshKit.mat(Color("ffe2a0"), 0.4, 0.0, Color("ffcf70"), 1.35))
		MeshKit.cone(root, 0.88, 0.55, lp + Vector3(0, 2.74, 0), _stone_dark(), Vector3(0, PI * 0.25, 0), 4)
		MeshKit.sphere(root, 0.14, lp + Vector3(0, 3.08, 0), _gold())
	return root

# ---------------------------------------------------------------------------
# PYRAMIDS OF LETTERS (أهرامات الحروف)
# ---------------------------------------------------------------------------

static func _pyramid(parent: Node, pos: Vector3, base: float, height: float, yaw: float) -> Node3D:
	var node := Node3D.new()
	node.position = pos
	node.rotation.y = yaw
	parent.add_child(node)
	var steps: int = maxi(9, int(height * 0.85))
	var step_h := height / float(steps)
	for i in range(steps):
		var t := float(i) / float(steps)
		var w := base * (1.0 - t * 0.93)
		var shade := 0.0 if i % 2 == 0 else 0.22
		if i % 5 == 0:
			shade = 0.1
		MeshKit.box(node, Vector3(w, step_h * 1.01, w), Vector3(0, step_h * (float(i) + 0.5), 0), _stone(shade))
	var cap_h := height * 0.12
	MeshKit.cone(node, base * 0.095, cap_h, Vector3(0, height + cap_h * 0.5, 0), _gold_glow(), Vector3(0, PI * 0.25, 0), 4)
	MeshKit.box(node, Vector3(base * 0.12, height * 0.16, 0.4), Vector3(0, height * 0.08 + 0.2, base * 0.48), MeshKit.toon(Color("5d4526"), Color("a8804c"), 0.12))
	return node

static func _obelisk(parent: Node, pos: Vector3, height: float, glyph: String) -> void:
	MeshKit.box(parent, Vector3(2.0, 0.55, 2.0), pos + Vector3(0, 0.275, 0), _stone_dark())
	MeshKit.cyl(parent, 0.8, 0.52, height, pos + Vector3(0, 0.55 + height * 0.5, 0), _stone(0.3), Vector3.ZERO, 4)
	MeshKit.cone(parent, 0.56, 1.15, pos + Vector3(0, 0.55 + height + 0.57, 0), _gold_glow(), Vector3.ZERO, 4)
	MeshKit.label3d(parent, glyph, pos + Vector3(0, height * 0.55 + 0.5, 0.68), 96, 0.008, Color("ffd859"), true, false, Vector3.ZERO, 8, Color("4a2e08"))

static func build_pyramids(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "PyramidsLandmark"
	root.position = origin
	_pyramid(root, Vector3(-22, 0, -14), 34.0, 23.0, 0.34)
	_pyramid(root, Vector3(24, 0, -16), 20.0, 13.5, -0.22)
	_pyramid(root, Vector3(-24, 0, 26), 16.0, 11.0, 0.16)
	_obelisk(root, Vector3(2, 0, 2), 7.5, "ب")
	_obelisk(root, Vector3(30, 0, 8), 6.0, "ج")
	# Desert oasis pool
	var oasis := Node3D.new()
	oasis.position = Vector3(28, 0.04, 20)
	root.add_child(oasis)
	MeshKit.no_shadow(MeshKit.cyl(oasis, 7.6, 7.6, 0.12, Vector3.ZERO, _stone_light(), Vector3.ZERO, 24))
	var oasis_water := MeshKit.no_shadow(MeshKit.cyl(oasis, 6.4, 6.4, 0.18, Vector3(0, 0.04, 0), ShadersKit.water_material(Color("32d2d8"), Color("0d7288"), Color("e8ffff"), 0.88, 0.2, 0.35), Vector3.ZERO, 24))
	oasis_water.name = "OasisWater"
	# Ruined colonnade
	var ruins := Node3D.new()
	ruins.position = Vector3(-8, 0, 20)
	root.add_child(ruins)
	var heights := [2.6, 4.2, 1.9, 3.4]
	for i in range(4):
		var x := -3.8 + float(i) * 2.5
		MeshKit.box(ruins, Vector3(1.3, 0.4, 1.3), Vector3(x, 0.2, 0), _stone_dark())
		MeshKit.cyl(ruins, 0.5, 0.46, heights[i], Vector3(x, 0.4 + heights[i] * 0.5, 0), _stone(0.3), Vector3.ZERO, 12)
		if i != 2:
			MeshKit.box(ruins, Vector3(1.2, 0.35, 1.2), Vector3(x, 0.4 + heights[i] + 0.17, 0), _stone_light())
	# Arabic sandstone stele
	var stele := Node3D.new()
	stele.position = Vector3(10.5, 0, 22.0)
	stele.rotation.y = -0.55
	root.add_child(stele)
	MeshKit.box(stele, Vector3(6.4, 0.5, 1.7), Vector3(0, 0.25, 0), _stone_dark())
	MeshKit.box(stele, Vector3(5.6, 3.6, 0.8), Vector3(0, 2.3, 0), _stone_light())
	MeshKit.box(stele, Vector3(5.9, 0.28, 0.95), Vector3(0, 4.14, 0), _gold())
	MeshKit.label3d(stele, "الحُرُوف", Vector3(0, 2.3, 0.46), 120, 0.0095, Color("5a3b16"), true, false, Vector3.ZERO, 0, Color("ffdf9a"))
	for block in [Vector3(20, 0.4, 16), Vector3(17.5, 0.25, 20.5), Vector3(4.5, 0.3, 25.0), Vector3(-30, 0.35, -2), Vector3(34, 0.3, -4)]:
		MeshKit.box(root, Vector3(2.0, 0.8, 1.7), block, _stone(0.15)).rotation.y = block.x * 0.31
	return root

# ---------------------------------------------------------------------------
# GREAT CHINESE BRIDGE (الجسر الصيني العظيم)
# ---------------------------------------------------------------------------

static func _deck_y(x: float) -> float:
	var t := clampf(x / WorldLayout.BRIDGE_SPAN, -1.0, 1.0)
	return WorldLayout.BRIDGE_ARCH * (1.0 - t * t)

static func _lantern(parent: Node, pos: Vector3, sway_name: String = "") -> void:
	var g := Node3D.new()
	if sway_name != "":
		g.name = sway_name
		g.add_to_group("sway_lantern")
	g.position = pos
	parent.add_child(g)
	MeshKit.cyl(g, 0.06, 0.06, 0.45, Vector3(0, -0.1, 0), _gold(), Vector3.ZERO, 6)
	MeshKit.cyl(g, 0.2, 0.26, 0.14, Vector3(0, -0.32, 0), _gold(), Vector3.ZERO, 10)
	MeshKit.sphere(g, 0.36, Vector3(0, -0.78, 0), MeshKit.mat(Color("ff5a3c"), 0.4, 0.0, Color("ff4a26"), 2.0), Vector3(1.0, 1.12, 1.0))
	MeshKit.no_shadow(MeshKit.sphere(g, 0.65, Vector3(0, -0.78, 0), MeshKit.mat(Color("ff7a45"), 0.5, 0.0, Color("ff6a35"), 0.7, true, 0.24, true)))
	MeshKit.cyl(g, 0.2, 0.1, 0.12, Vector3(0, -1.16, 0), _gold(), Vector3.ZERO, 10)
	MeshKit.cyl(g, 0.05, 0.02, 0.42, Vector3(0, -1.42, 0), _red(), Vector3.ZERO, 6)

static func _roof_cap(parent: Node, pos: Vector3, size_x: float, size_z: float, tiers: int) -> void:
	for i in range(tiers):
		var shrink := 1.0 - float(i) * 0.24
		MeshKit.box(parent, Vector3(size_x * shrink, 0.24, size_z * shrink), pos + Vector3(0, float(i) * 0.3, 0), _gold())
	var long_x := size_x >= size_z
	var ridge_size := Vector3(size_x * 0.62, 0.32, 0.45) if long_x else Vector3(0.45, 0.32, size_z * 0.62)
	MeshKit.box(parent, ridge_size, pos + Vector3(0, float(tiers) * 0.3 + 0.08, 0), _gold_glow())
	for sa in [-1.0, 1.0]:
		for sb in [-1.0, 1.0]:
			var tip_pos := pos + Vector3(sa * size_x * 0.52, 0.12, sb * size_z * 0.52) if long_x else pos + Vector3(sb * size_x * 0.52, 0.12, sa * size_z * 0.52)
			if long_x:
				var tip := MeshKit.box(parent, Vector3(1.5, 0.16, 0.6), tip_pos, _gold_glow())
				tip.rotation = Vector3(0.0, 0.0, -sa * 0.55)
			else:
				var tip2 := MeshKit.box(parent, Vector3(0.6, 0.16, 1.5), tip_pos, _gold_glow())
				tip2.rotation = Vector3(sa * 0.55, 0.0, 0.0)

static func _bridge_gate(root: Node3D, side: float) -> void:
	var gx := side * WorldLayout.BRIDGE_SPAN
	var gate := Node3D.new()
	gate.position = Vector3(gx, 0, 0)
	root.add_child(gate)
	for sz in [-1.0, 1.0]:
		for col in [[2.0, 7.6, 0.42], [5.2, 6.2, 0.38]]:
			var z: float = sz * float(col[0])
			var h: float = float(col[1])
			var r: float = float(col[2])
			MeshKit.cyl(gate, r + 0.08, r, h, Vector3(0, h * 0.5, z), _red(), Vector3.ZERO, 12)
			MeshKit.cyl(gate, 0.72, 0.8, 0.55, Vector3(0, 0.275, z), _stone_dark(), Vector3.ZERO, 12)
			MeshKit.box(gate, Vector3(1.0, 0.34, 1.0), Vector3(0, h - 0.5, z), _gold())
	MeshKit.box(gate, Vector3(0.62, 0.5, 5.6), Vector3(0, 6.75, 0), _teal())
	MeshKit.box(gate, Vector3(0.5, 0.38, 5.4), Vector3(0, 5.85, 0), _red())
	MeshKit.box(gate, Vector3(0.12, 0.12, 5.7), Vector3(0.34, 6.75, 0), _gold())
	MeshKit.box(gate, Vector3(0.12, 0.12, 5.7), Vector3(-0.34, 6.75, 0), _gold())
	for sz in [-1.0, 1.0]:
		MeshKit.box(gate, Vector3(0.5, 0.42, 4.2), Vector3(0, 5.45, sz * 3.6), _teal())
		MeshKit.box(gate, Vector3(0.42, 0.3, 3.9), Vector3(0, 4.75, sz * 3.6), _red())
	_roof_cap(gate, Vector3(0, 7.25, 0), 2.7, 7.4, 3)
	_roof_cap(gate, Vector3(0, 5.82, 3.6), 2.2, 4.8, 2)
	_roof_cap(gate, Vector3(0, 5.82, -3.6), 2.2, 4.8, 2)
	for sz in [-1.0, 1.0]:
		_lantern(gate, Vector3(0, 4.85, sz * 2.0), "LanternGate_%d_%d" % [int(side), int(sz)])
	MeshKit.box(gate, Vector3(0.34, 1.3, 3.8), Vector3(-side * 0.42, 6.25, 0), _night())
	MeshKit.label3d(gate, "جِسْرُ الأَعْدَاد", Vector3(-side * 0.62, 6.25, 0), 82, 0.0075, GOLD, true, true, Vector3.ZERO, 8)

static func build_bridge(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "BridgeLandmark"
	root.position = origin
	var deck_mat := MeshKit.toon(Color("c4b7a0"), Color("fff4de"), 0.18, Color.BLACK, 0.0, 0.0, 0.85)
	for i in range(21):
		var x0 := -42.0 + float(i) * 4.0
		var xm := x0 + 2.0
		var y := _deck_y(xm)
		var slope := atan((-2.0 * float(WorldLayout.BRIDGE_ARCH) * xm) / (float(WorldLayout.BRIDGE_SPAN) * float(WorldLayout.BRIDGE_SPAN)))
		MeshKit.box(root, Vector3(4.14, 0.34, 7.2), Vector3(xm, y - 0.17, 0), deck_mat, Vector3(0, 0, slope))
		for sz in [-1.0, 1.0]:
			MeshKit.box(root, Vector3(4.14, 0.12, 0.24), Vector3(xm, y, sz * 3.46), _gold(), Vector3(0, 0, slope))
			MeshKit.box(root, Vector3(4.14, 0.16, 0.22), Vector3(xm, y + 1.08, sz * 3.42), _red(), Vector3(0, 0, slope))
			MeshKit.box(root, Vector3(4.14, 0.34, 0.4), Vector3(xm, y - 0.52, sz * 2.9), _red_dark(), Vector3(0, 0, slope))
			for dx in [-2.0, 0.0, 2.0]:
				var py := _deck_y(xm + dx)
				MeshKit.cyl(root, 0.11, 0.11, 1.08, Vector3(xm + dx, py + 0.5, sz * 3.42), _red(), Vector3.ZERO, 8)
				MeshKit.sphere(root, 0.17, Vector3(xm + dx, py + 1.12, sz * 3.42), _gold(), Vector3.ONE, 10, 6)
	for x in [-30.0, -15.0, 15.0, 30.0]:
		var top_y := _deck_y(x) - 0.65
		MeshKit.cyl(root, 0.75, 0.6, 3.2, Vector3(x, top_y - 1.6, 0), _stone_dark(), Vector3.ZERO, 12)
	_bridge_gate(root, -1.0)
	_bridge_gate(root, 1.0)

	var pav := Node3D.new()
	pav.name = "Pavilion"
	pav.position = Vector3(0, _deck_y(0.0), 0)
	root.add_child(pav)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			MeshKit.cyl(pav, 0.36, 0.34, 4.0, Vector3(sx * 2.9, 2.0, sz * 2.9), _red(), Vector3.ZERO, 12)
			MeshKit.cyl(pav, 0.55, 0.6, 0.35, Vector3(sx * 2.9, 0.175, sz * 2.9), _stone_dark(), Vector3.ZERO, 12)
	MeshKit.cyl(pav, 2.0, 2.12, 0.16, Vector3(0, 0.08, 0), _stone_light(), Vector3.ZERO, 24)
	MeshKit.torus(pav, 2.1, 2.42, Vector3(0, 0.14, 0), _gold(), Vector3.ZERO, 28, 6)
	for sz in [-1.0, 1.0]:
		MeshKit.box(pav, Vector3(6.6, 0.36, 0.4), Vector3(0, 4.0, sz * 2.9), _teal())
		MeshKit.box(pav, Vector3(6.6, 0.14, 0.48), Vector3(0, 3.72, sz * 2.9), _gold())
	for sx in [-1.0, 1.0]:
		MeshKit.box(pav, Vector3(0.4, 0.36, 6.6), Vector3(sx * 2.9, 4.0, 0), _teal())
		MeshKit.box(pav, Vector3(0.14, 0.48, 6.6), Vector3(sx * 2.9, 3.72, 0), _gold())
	MeshKit.cyl(pav, 5.3, 1.7, 0.75, Vector3(0, 4.52, 0), _gold(), Vector3(0, PI * 0.125, 0), 8)
	MeshKit.torus(pav, 4.75, 5.3, Vector3(0, 4.26, 0), _red(), Vector3.ZERO, 8, 6).rotation.y = PI * 0.125
	MeshKit.cyl(pav, 3.1, 0.12, 1.15, Vector3(0, 5.45, 0), _gold(), Vector3(0, PI * 0.125, 0), 8)
	MeshKit.sphere(pav, 0.34, Vector3(0, 6.15, 0), _gold_glow())
	MeshKit.cone(pav, 0.16, 0.9, Vector3(0, 6.75, 0), _gold_glow(), Vector3.ZERO, 8)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_lantern(pav, Vector3(sx * 3.25, 3.85, sz * 3.25), "LanternPav_%d_%d" % [int(sx), int(sz)])

	var pad_mat := MeshKit.toon(Color("3e9a5e"), Color("90e8a0"), 0.2)
	var petal_mat := MeshKit.toon(Color("ff9ec0"), Color("ffe4f0"), 0.3, Color("ff7fb0"), 0.32)
	for i in range(16):
		var lx := -27.0 + float((i * 37) % 55)
		var lz := -9.5 + float((i * 53) % 19)
		if absf(lz) < 4.6:
			lz += 5.2 if lz >= 0.0 else -5.2
		if WorldLayout.lake_q(WorldLayout.BRIDGE_CENTER.x + lx, WorldLayout.BRIDGE_CENTER.y + lz) > 0.82:
			continue
		var wy := WorldLayout.LAKE_WATER_Y - origin.y + 0.05
		MeshKit.cyl(root, 0.72, 0.72, 0.06, Vector3(lx, wy, lz), pad_mat, Vector3.ZERO, 12)
		if i % 3 == 0:
			MeshKit.sphere(root, 0.24, Vector3(lx + 0.2, wy + 0.16, lz), petal_mat, Vector3(1.2, 0.7, 1.2), 10, 6)
	return root

# ---------------------------------------------------------------------------
# BIG BEN SQUARE (ساحة بيغ بن)
# ---------------------------------------------------------------------------

static func _clock_face(parent: Node3D, center_y: float, idx: int) -> void:
	var face := MeshKit.mat(Color("fff2d4"), 0.4, 0.0, Color("ffeeb0"), 0.75)
	var navy := MeshKit.toon(Color("16243b"), Color("4a6c9c"), 0.2)
	var disc := MeshKit.cyl(parent, 3.0, 3.0, 0.28, Vector3(0, center_y, 4.72), face, Vector3(PI * 0.5, 0, 0), 32)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	MeshKit.torus(parent, 3.0, 3.42, Vector3(0, center_y, 4.9), _gold(), Vector3(PI * 0.5, 0, 0), 32, 8)
	for h in range(12):
		var ang := float(h) * TAU / 12.0
		var tick := MeshKit.box(parent, Vector3(0.22, 0.55 if h % 3 == 0 else 0.38, 0.16), Vector3(sin(ang) * 2.5, center_y + cos(ang) * 2.5, 4.93), navy)
		tick.rotation.z = -ang
	var hour_pivot := Node3D.new()
	hour_pivot.name = "ClockHandH_%d" % idx
	hour_pivot.add_to_group("clock_hand_hour")
	hour_pivot.position = Vector3(0, center_y, 4.98)
	hour_pivot.rotation.z = -(10.0 + 10.0 / 60.0) / 12.0 * TAU
	parent.add_child(hour_pivot)
	MeshKit.box(hour_pivot, Vector3(0.3, 1.7, 0.14), Vector3(0, 0.72, 0), navy)
	var minute_pivot := Node3D.new()
	minute_pivot.name = "ClockHandM_%d" % idx
	minute_pivot.add_to_group("clock_hand_minute")
	minute_pivot.position = Vector3(0, center_y, 5.04)
	minute_pivot.rotation.z = -(10.0 / 60.0) * TAU
	parent.add_child(minute_pivot)
	MeshKit.box(minute_pivot, Vector3(0.2, 2.5, 0.12), Vector3(0, 1.1, 0), navy)
	MeshKit.sphere(parent, 0.3, Vector3(0, center_y, 5.1), _gold(), Vector3(1, 1, 0.5))

static func _clock_tower(root: Node3D, base: Vector3) -> void:
	var tower := Node3D.new()
	tower.position = base
	root.add_child(tower)
	var sandstone := _stone(0.1)
	var sandstone_light := _stone_light()
	MeshKit.box(tower, Vector3(12.2, 1.4, 12.2), Vector3(0, 0.7, 0), _stone_dark())
	MeshKit.box(tower, Vector3(9.0, 19.6, 9.0), Vector3(0, 11.2, 0), sandstone)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			MeshKit.box(tower, Vector3(1.35, 21.8, 1.35), Vector3(sx * 4.25, 10.9, sz * 4.25), sandstone_light)
	for band_y in [7.0, 15.2, 20.9]:
		MeshKit.box(tower, Vector3(9.75, 0.55, 9.75), Vector3(0, band_y, 0), sandstone_light)
	for k in range(4):
		var face := Node3D.new()
		face.rotation.y = float(k) * PI * 0.5
		tower.add_child(face)
		for wx in [-1.9, 0.0, 1.9]:
			MeshKit.box(face, Vector3(0.9, 6.4, 0.18), Vector3(wx, 11.0, 4.52), _night())
			MeshKit.box(face, Vector3(1.15, 0.22, 0.22), Vector3(wx, 7.85, 4.56), _gold())
		for wx in [-2.4, 2.4]:
			MeshKit.cyl(face, 0.44, 0.05, 2.6, Vector3(wx, 5.3, 4.6), _night(), Vector3.ZERO, 10)
	MeshKit.box(tower, Vector3(9.5, 6.6, 9.5), Vector3(0, 24.3, 0), _stone_light())
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			MeshKit.box(tower, Vector3(0.6, 6.6, 0.6), Vector3(sx * 4.55, 24.3, sz * 4.55), _gold())
	for k in range(4):
		var face2 := Node3D.new()
		face2.rotation.y = float(k) * PI * 0.5
		tower.add_child(face2)
		_clock_face(face2, 24.3, k)
	MeshKit.box(tower, Vector3(8.6, 4.2, 8.6), Vector3(0, 29.7, 0), sandstone)
	for k in range(4):
		var face3 := Node3D.new()
		face3.rotation.y = float(k) * PI * 0.5
		tower.add_child(face3)
		MeshKit.box(face3, Vector3(2.8, 3.0, 0.2), Vector3(0, 29.5, 4.3), _night())
		MeshKit.box(face3, Vector3(3.3, 0.3, 0.3), Vector3(0, 31.15, 4.36), _gold())
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			MeshKit.cyl(tower, 1.05, 0.05, 4.6, Vector3(sx * 4.1, 33.5, sz * 4.1), sandstone_light, Vector3(0, PI * 0.25, 0), 4)
			MeshKit.sphere(tower, 0.2, Vector3(sx * 4.1, 35.9, sz * 4.1), _gold())
	MeshKit.cone(tower, 5.4, 9.6, Vector3(0, 36.8, 0), MeshKit.toon(Color("3b6276"), Color("92d6f0"), 0.28, Color.BLACK, 0.0, 0.15, 0.45), Vector3(0, PI * 0.25, 0), 4)
	MeshKit.torus(tower, 5.05, 5.7, Vector3(0, 32.1, 0), _gold(), Vector3.ZERO, 4, 6).rotation.y = PI * 0.25
	MeshKit.cyl(tower, 0.18, 0.12, 3.4, Vector3(0, 42.6, 0), _gold(), Vector3.ZERO, 8)
	MeshKit.sphere(tower, 0.48, Vector3(0, 44.5, 0), _gold_glow())
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			MeshKit.cone(tower, 0.7, 2.4, Vector3(sx * 4.5, 28.8, sz * 4.5), _gold(), Vector3.ZERO, 8)

static func _lamp_post(parent: Node, pos: Vector3, height: float = 4.6) -> void:
	var g := Node3D.new()
	g.position = pos
	parent.add_child(g)
	var iron := _iron_dark()
	MeshKit.cyl(g, 0.3, 0.22, 0.45, Vector3(0, 0.225, 0), iron, Vector3.ZERO, 10)
	MeshKit.cyl(g, 0.11, 0.085, height, Vector3(0, height * 0.5 + 0.2, 0), iron, Vector3.ZERO, 10)
	MeshKit.torus(g, 0.2, 0.32, Vector3(0, height + 0.22, 0), iron, Vector3.ZERO, 12, 6)
	MeshKit.sphere(g, 0.36, Vector3(0, height + 0.42, 0), MeshKit.mat(Color("ffe6ad"), 0.4, 0.0, Color("ffcf70"), 1.8), Vector3(1, 1.15, 1))
	MeshKit.no_shadow(MeshKit.sphere(g, 0.74, Vector3(0, height + 0.42, 0), MeshKit.mat(Color("ffdc8a"), 0.5, 0.0, Color("ffd27a"), 0.55, true, 0.18, true)))
	MeshKit.cone(g, 0.42, 0.42, Vector3(0, height + 0.86, 0), iron, Vector3.ZERO, 10)

static func _call_box(parent: Node, pos: Vector3) -> void:
	var g := Node3D.new()
	g.position = pos
	parent.add_child(g)
	var red := _red()
	MeshKit.box(g, Vector3(2.3, 0.28, 2.3), Vector3(0, 0.14, 0), _stone_dark())
	MeshKit.box(g, Vector3(1.9, 4.0, 1.9), Vector3(0, 2.15, 0), red)
	MeshKit.cone(g, 1.55, 0.9, Vector3(0, 4.6, 0), _red_dark(), Vector3(0, PI * 0.25, 0), 4)
	MeshKit.sphere(g, 0.16, Vector3(0, 5.2, 0), _gold())
	MeshKit.box(g, Vector3(1.25, 2.0, 0.08), Vector3(0, 3.0, 0.97), MeshKit.mat(Color("ffeec2"), 0.5, 0.0, Color("ffdf9a"), 0.6))
	for bar in [[Vector3(0.08, 2.0, 0.12), Vector3(0, 3.0, 0.99)], [Vector3(1.25, 0.08, 0.12), Vector3(0, 3.35, 0.99)], [Vector3(1.25, 0.08, 0.12), Vector3(0, 2.6, 0.99)]]:
		MeshKit.box(g, bar[0], bar[1], red)
	MeshKit.box(g, Vector3(1.3, 0.5, 0.12), Vector3(0, 1.55, 0.97), _night())
	MeshKit.label3d(g, "كي", Vector3(0, 4.02, 0.99), 82, 0.0068, GOLD, true, false, Vector3.ZERO, 6)

static func build_clock(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "ClockLandmark"
	root.position = origin
	MeshKit.no_shadow(MeshKit.cyl(root, 32.0, 32.0, 0.28, Vector3(0, -0.08, 0), MeshKit.toon(Color("b0ac9b"), Color("fff2d8"), 0.14), Vector3.ZERO, 48))
	MeshKit.no_shadow(MeshKit.cyl(root, 12.0, 12.0, 0.3, Vector3(0, -0.04, 0), MeshKit.toon(Color("c6beaa"), Color("fff4de"), 0.16), Vector3.ZERO, 40))
	MeshKit.no_shadow(MeshKit.torus(root, 12.0, 12.7, Vector3(0, 0.125, 0), _gold(), Vector3.ZERO, 48, 6))
	MeshKit.no_shadow(MeshKit.torus(root, 22.0, 22.5, Vector3(0, 0.07, 0), _stone_dark(), Vector3.ZERO, 48, 6))
	for i in range(12):
		var a := float(i) * TAU / 12.0
		var line := MeshKit.box(root, Vector3(9.0, 0.05, 0.34), Vector3(cos(a) * 17.0, 0.07, sin(a) * 17.0), _stone_dark())
		line.rotation.y = -a
	_clock_tower(root, Vector3(-8, 0, -10))
	var wing := Node3D.new()
	wing.position = Vector3(-24, 0, -14)
	root.add_child(wing)
	MeshKit.box(wing, Vector3(20.5, 0.6, 7.6), Vector3(0, 0.3, 0), _stone_dark())
	MeshKit.box(wing, Vector3(20.0, 7.6, 7.0), Vector3(0, 4.4, 0), _stone(0.2))
	MeshKit.box(wing, Vector3(21.0, 0.7, 8.0), Vector3(0, 8.55, 0), MeshKit.toon(Color("3b6276"), Color("92d6f0"), 0.25))
	for i in range(6):
		for row in range(2):
			MeshKit.box(wing, Vector3(1.45, 2.2, 0.15), Vector3(-8.0 + float(i) * 3.2, 2.5 + float(row) * 3.15, 3.55), _night())
			MeshKit.box(wing, Vector3(1.75, 0.16, 0.22), Vector3(-8.0 + float(i) * 3.2, 3.65 + float(row) * 3.15, 3.58), _stone_light())
	for sx in [-1.0, 1.0]:
		MeshKit.cyl(wing, 1.2, 0.1, 4.4, Vector3(sx * 9.4, 11.0, 3.2), _stone_light(), Vector3(0, PI * 0.25, 0), 4)
		MeshKit.sphere(wing, 0.22, Vector3(sx * 9.4, 13.4, 3.2), _gold())
	_call_box(root, Vector3(16, 0, 4))
	_call_box(root, Vector3(-20, 0, 14))
	for i in range(7):
		var a2 := deg_to_rad(20.0 + float(i) * 46.0)
		_lamp_post(root, Vector3(cos(a2) * 29.0, 0, sin(a2) * 29.0))
	for bench in [Vector3(9, 0, 19), Vector3(-9, 0, 24)]:
		var b := Node3D.new()
		b.position = bench
		b.rotation.y = 0.4
		root.add_child(b)
		MeshKit.box(b, Vector3(3.2, 0.16, 0.75), Vector3(0, 0.62, 0), _wood())
		MeshKit.box(b, Vector3(3.2, 0.7, 0.14), Vector3(0, 1.05, -0.34), _wood())
		MeshKit.box(b, Vector3(0.2, 0.62, 0.7), Vector3(-1.3, 0.31, 0), _iron_dark())
		MeshKit.box(b, Vector3(0.2, 0.62, 0.7), Vector3(1.3, 0.31, 0), _iron_dark())
	return root

# ---------------------------------------------------------------------------
# EIFFEL TOWER PARK (حديقة برج إيفل)
# ---------------------------------------------------------------------------

static func _eiffel_tower(root: Node3D, base: Vector3) -> void:
	var tower := Node3D.new()
	tower.name = "IronTower"
	tower.position = base
	root.add_child(tower)
	var beams: Array = []
	var corners := [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]
	var lower_levels: Array = [0.0, 4.33, 8.66, 13.0]
	for c in corners:
		var pts: Array = []
		for y in lower_levels:
			var t: float = float(y) / 13.0
			var s: float = lerpf(11.0, 4.4, pow(t, 0.85))
			pts.append(Vector3(c.x * s, y, c.y * s))
		for i in range(pts.size() - 1):
			beams.append(MeshKit.beam_transform(pts[i], pts[i + 1], 0.95))
		MeshKit.box(tower, Vector3(3.3, 1.25, 3.3), Vector3(c.x * 11.0, 0.62, c.y * 11.0), _stone_light())
		MeshKit.box(tower, Vector3(2.5, 0.5, 2.5), Vector3(c.x * 11.0, 1.5, c.y * 11.0), _stone_dark())
	var upper_levels: Array = [13.0, 17.1, 21.2, 25.3, 29.4, 33.5, 37.6, 41.7, 45.8, 50.0]
	for c in corners:
		var pts2: Array = []
		for y in upper_levels:
			var t2: float = (float(y) - 13.0) / 37.0
			var s2: float = lerpf(4.4, 0.72, pow(t2, 0.72))
			pts2.append(Vector3(c.x * s2, y, c.y * s2))
		for i in range(pts2.size() - 1):
			var t3: float = float(i) / float(pts2.size() - 1)
			beams.append(MeshKit.beam_transform(pts2[i], pts2[i + 1], lerpf(0.82, 0.38, t3)))
	for li in range(lower_levels.size() - 1):
		var y0: float = lower_levels[li]
		var y1: float = lower_levels[li + 1]
		for ci in range(4):
			var c1: Vector2 = corners[ci]
			var c2: Vector2 = corners[(ci + 1) % 4]
			var a0 := _leg_point(c1, y0, 13.0, 11.0, 4.4, 0.85)
			var b0 := _leg_point(c2, y0, 13.0, 11.0, 4.4, 0.85)
			var a1 := _leg_point(c1, y1, 13.0, 11.0, 4.4, 0.85)
			var b1 := _leg_point(c2, y1, 13.0, 11.0, 4.4, 0.85)
			beams.append(MeshKit.beam_transform(a0, b0, 0.32))
			beams.append(MeshKit.beam_transform(a0, b1, 0.26))
			beams.append(MeshKit.beam_transform(b0, a1, 0.26))
		if li == 1:
			for ci in range(4):
				var c1b: Vector2 = corners[ci]
				var c2b: Vector2 = corners[(ci + 1) % 4]
				var leg_l := _leg_point(c1b, 5.6, 13.0, 11.0, 4.4, 0.85)
				var leg_r := _leg_point(c2b, 5.6, 13.0, 11.0, 4.4, 0.85)
				var apex := (leg_l + leg_r) * 0.5
				apex.y = 10.0
				beams.append(MeshKit.beam_transform(leg_l, apex, 0.4))
				beams.append(MeshKit.beam_transform(leg_r, apex, 0.4))
	for li in range(upper_levels.size() - 1):
		var y0u: float = upper_levels[li]
		var y1u: float = upper_levels[li + 1]
		for ci in range(4):
			var c1u: Vector2 = corners[ci]
			var c2u: Vector2 = corners[(ci + 1) % 4]
			var a0u := _leg_point(c1u, y0u, 13.0, 4.4, 0.72, 0.72)
			var b0u := _leg_point(c2u, y0u, 13.0, 4.4, 0.72, 0.72)
			var a1u := _leg_point(c1u, y1u, 13.0, 4.4, 0.72, 0.72)
			var b1u := _leg_point(c2u, y1u, 13.0, 4.4, 0.72, 0.72)
			beams.append(MeshKit.beam_transform(a0u, b0u, 0.28))
			beams.append(MeshKit.beam_transform(a0u, b1u, 0.19))
			beams.append(MeshKit.beam_transform(b0u, a1u, 0.19))
	MeshKit.box(tower, Vector3(13.8, 0.55, 13.8), Vector3(0, 13.15, 0), _iron_dark())
	MeshKit.box(tower, Vector3(8.6, 0.48, 8.6), Vector3(0, 28.2, 0), _iron_dark())
	MeshKit.box(tower, Vector3(3.9, 0.42, 3.9), Vector3(0, 44.6, 0), _iron_dark())
	MeshKit.box(tower, Vector3(2.5, 0.38, 2.5), Vector3(0, 50.0, 0), _iron_dark())
	for sz in [-1.0, 1.0]:
		MeshKit.box(tower, Vector3(14.1, 0.2, 0.3), Vector3(0, 13.5, sz * 6.82), _gold())
		MeshKit.box(tower, Vector3(8.9, 0.18, 0.26), Vector3(0, 28.52, sz * 4.22), _gold())
	for sx in [-1.0, 1.0]:
		MeshKit.box(tower, Vector3(0.3, 0.2, 14.1), Vector3(sx * 6.82, 13.5, 0), _gold())
		MeshKit.box(tower, Vector3(0.26, 0.18, 8.9), Vector3(sx * 4.22, 28.52, 0), _gold())
	MeshKit.cone(tower, 0.52, 7.4, Vector3(0, 53.8, 0), _iron(), Vector3.ZERO, 8)
	MeshKit.sphere(tower, 0.65, Vector3(0, 57.9, 0), _gold_glow())
	MeshKit.no_shadow(MeshKit.sphere(tower, 1.35, Vector3(0, 57.9, 0), MeshKit.mat(Color("ffe08a"), 0.5, 0.0, Color("ffd060"), 1.0, true, 0.24, true)))
	var unit := BoxMesh.new()
	unit.size = Vector3.ONE
	MeshKit.multimesh(tower, unit, _iron(), beams, "Beams")

	# Twinkling fairy lights along decks (animated by world.gd)
	var lights := Node3D.new()
	lights.name = "FairyLights"
	lights.add_to_group("fairy_lights")
	tower.add_child(lights)
	var bulb_mat := MeshKit.glow(Color("fff0a8"), 2.0, 0.95, true)
	for deck_info in [[13.5, 6.8], [28.5, 4.2], [44.8, 2.0]]:
		var dy: float = deck_info[0]
		var dr: float = deck_info[1]
		for i in range(4):
			var a := float(i) * PI * 0.5
			for s in [-0.6, 0.0, 0.6]:
				var pos := Vector3(cos(a) * dr - sin(a) * s * dr * 0.7, dy, sin(a) * dr + cos(a) * s * dr * 0.7)
				MeshKit.no_shadow(MeshKit.sphere(lights, 0.22, pos, bulb_mat, Vector3.ONE, 8, 5))

static func _leg_point(corner: Vector2, y: float, y_limit: float, spread_ground: float, spread_top: float, exponent: float) -> Vector3:
	var t := clampf(y / y_limit, 0.0, 1.0)
	var s := lerpf(spread_ground, spread_top, pow(t, exponent))
	return Vector3(corner.x * s, y, corner.y * s)

static func _fountain(root: Node3D, pos: Vector3) -> void:
	var g := Node3D.new()
	g.position = pos
	root.add_child(g)
	MeshKit.cyl(g, 4.9, 4.9, 0.3, Vector3(0, 0.15, 0), _stone_light(), Vector3.ZERO, 32)
	MeshKit.torus(g, 4.0, 4.85, Vector3(0, 0.5, 0), _stone(0.25), Vector3.ZERO, 36, 10)
	var water := ShadersKit.water_material(Color("4cd4f0"), Color("1888ba"), Color("e8ffff"), 0.88, 0.22, 0.55)
	MeshKit.cyl(g, 3.95, 3.95, 0.22, Vector3(0, 0.42, 0), water, Vector3.ZERO, 32)
	MeshKit.cyl(g, 0.55, 0.42, 1.5, Vector3(0, 1.1, 0), _stone_light(), Vector3.ZERO, 14)
	MeshKit.cyl(g, 1.35, 1.5, 0.24, Vector3(0, 1.9, 0), _stone_light(), Vector3.ZERO, 20)
	MeshKit.cyl(g, 1.2, 1.2, 0.08, Vector3(0, 2.04, 0), water, Vector3.ZERO, 20)
	MeshKit.sphere(g, 0.3, Vector3(0, 2.35, 0), _gold())
	var spray := Node3D.new()
	spray.name = "FountainSpray"
	spray.add_to_group("fountain_spray")
	spray.position = Vector3(0, 2.4, 0)
	g.add_child(spray)
	var jet := MeshKit.mat(Color("d2f4ff"), 0.3, 0.0, Color("9fdcff"), 1.0, true, 0.72)
	MeshKit.no_shadow(MeshKit.cyl(spray, 0.14, 0.06, 2.0, Vector3(0, 1.0, 0), jet, Vector3.ZERO, 8))
	for i in range(6):
		var a := float(i) * TAU / 6.0
		var drop := MeshKit.no_shadow(MeshKit.cyl(spray, 0.07, 0.03, 1.0, Vector3(cos(a) * 1.15, 0.65, sin(a) * 1.15), jet, Vector3.ZERO, 6))
		drop.rotation.y = -a + PI * 0.5
		drop.rotation.x = 0.6
	for i in range(10):
		var a2 := float(i) * TAU / 10.0
		MeshKit.sphere(g, 0.24, Vector3(cos(a2) * 5.35, 0.28, sin(a2) * 5.35), MeshKit.toon(Color("ff8fa8") if i % 2 == 0 else Color("ffd166"), Color("fff0f5"), 0.25), Vector3(1.2, 0.8, 1.2), 10, 5)

static func build_tower(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "TowerLandmark"
	root.position = origin
	_eiffel_tower(root, Vector3(10, 0, -3))
	var plaza_mat := MeshKit.toon(Color("dcd0b4"), Color("fff5e0"), 0.16)
	MeshKit.no_shadow(MeshKit.cyl(root, 14.5, 14.5, 0.24, Vector3(-6, -0.06, -4), plaza_mat, Vector3.ZERO, 40))
	MeshKit.no_shadow(MeshKit.torus(root, 9.4, 10.1, Vector3(-6, 0.075, -4), _gold(), Vector3.ZERO, 40, 6))
	MeshKit.no_shadow(MeshKit.torus(root, 14.2, 14.8, Vector3(-6, 0.07, -4), _stone_dark(), Vector3.ZERO, 40, 6))
	for i in range(8):
		var a := float(i) * TAU / 8.0
		var ray := MeshKit.box(root, Vector3(4.2, 0.05, 0.36), Vector3(-6 + cos(a) * 12.1, 0.075, -4 + sin(a) * 12.1), _stone(0.1))
		ray.rotation.y = -a
	_fountain(root, Vector3(-16, 0, 8))
	for i in range(4):
		var a3 := deg_to_rad(45.0 + float(i) * 90.0)
		_lamp_post(root, Vector3(cos(a3) * 16.0, 0, sin(a3) * 16.0), 4.2)
	for bench in [Vector3(-2, 0, 12), Vector3(16, 0, 12), Vector3(-14, 0, -16)]:
		var b := Node3D.new()
		b.position = bench
		b.rotation.y = -0.5
		root.add_child(b)
		MeshKit.box(b, Vector3(3.0, 0.15, 0.7), Vector3(0, 0.6, 0), _wood())
		MeshKit.box(b, Vector3(3.0, 0.65, 0.13), Vector3(0, 1.0, -0.32), _wood())
		MeshKit.box(b, Vector3(0.18, 0.6, 0.65), Vector3(-1.25, 0.3, 0), _iron_dark())
		MeshKit.box(b, Vector3(0.18, 0.6, 0.65), Vector3(1.25, 0.3, 0), _iron_dark())
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261230
	var flowers := [Color("ff8fa8"), Color("ffd166"), Color("ff6b6b"), Color("f4f1ff")]
	var buckets: Array = [[], [], [], []]
	var tries := 0
	while tries < 900 and buckets[0].size() + buckets[1].size() + buckets[2].size() + buckets[3].size() < 240:
		tries += 1
		var lx := rng.randf_range(-38.0, 38.0)
		var lz := rng.randf_range(-38.0, 38.0)
		if Vector2(lx, lz).length() > 38.0:
			continue
		if Vector2(lx + 6.0, lz + 4.0).length() < 16.0:
			continue
		if Vector2(lx - 10.0, lz + 3.0).length() < 17.0:
			continue
		if Vector2(lx + 16.0, lz - 8.0).length() < 7.0:
			continue
		var wy := WorldLayout.terrain_height(origin.x + lx, origin.z + lz) - origin.y
		var idx := rng.randi_range(0, 3)
		buckets[idx].append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 0.7, 1.0)), Vector3(lx, wy + 0.2, lz)))
	var petal_mesh := SphereMesh.new()
	petal_mesh.radius = 0.22
	petal_mesh.height = 0.44
	petal_mesh.radial_segments = 8
	petal_mesh.rings = 4
	for i in range(4):
		if buckets[i].size() > 0:
			MeshKit.multimesh(root, petal_mesh, MeshKit.toon(flowers[i], Color.WHITE, 0.25), buckets[i], "Flowers%d" % i, false)
	return root

# ---------------------------------------------------------------------------
# Shared challenge station pedestal
# ---------------------------------------------------------------------------

static func build_station(zone: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Station_%s" % str(zone.id)
	var color: Color = zone.color
	var stone := _stone_light()
	MeshKit.no_shadow(MeshKit.cyl(root, 2.05, 1.95, 0.22, Vector3(0, 0.11, 0), stone, Vector3.ZERO, 28))
	MeshKit.torus(root, 1.85, 2.2, Vector3(0, 0.24, 0), _gold(), Vector3.ZERO, 32, 6)
	MeshKit.cyl(root, 0.62, 0.42, 0.95, Vector3(0, 0.72, 0), stone, Vector3.ZERO, 18)
	MeshKit.torus(root, 0.62, 0.78, Vector3(0, 1.2, 0), _gold(), Vector3.ZERO, 20, 6)
	var spin := Node3D.new()
	spin.name = "Spin"
	spin.position = Vector3(0, 2.3, 0)
	spin.add_to_group("station_spin")
	spin.set_meta("base_y", 2.3)
	root.add_child(spin)
	var gem := MeshKit.toon(color, Color.WHITE, 0.45, color, 1.45, 0.2, 0.22)
	MeshKit.cone(spin, 0.5, 0.85, Vector3(0, 0.3, 0), gem, Vector3.ZERO, 6)
	MeshKit.cone(spin, 0.5, 0.85, Vector3(0, -0.3, 0), gem, Vector3(PI, 0, 0), 6)
	MeshKit.sphere(spin, 0.2, Vector3.ZERO, _gold_glow(), Vector3.ONE, 12, 6)
	MeshKit.torus(spin, 0.85, 0.95, Vector3.ZERO, _gold(), Vector3(PI * 0.5, 0, 0), 28, 5)
	MeshKit.cyl(root, 1.55, 1.55, 0.03, Vector3(0, 0.235, 0), MeshKit.mat(color.darkened(0.35), 0.7, 0.0, color, 0.35), Vector3.ZERO, 28)
	return root

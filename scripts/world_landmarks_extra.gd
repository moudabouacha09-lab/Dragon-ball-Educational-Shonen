class_name WorldLandmarksExtra
extends RefCounted

# Builds the 4 new famous world landmarks (Roman Colosseum, Taj Mahal, Kame House,
# Capsule City) plus cozy RPG village cottages, market stalls, windmills & trail arches
# using our seamless 512x512 painted anime textures.

static func build_landmark(zone: Dictionary, origin: Vector3) -> Node3D:
	match str(zone.id):
		"colosseum":
			return build_colosseum(origin)
		"taj_mahal":
			return build_taj_mahal(origin)
		"kame_house":
			return build_kame_house(origin)
		"capsule_city":
			return build_capsule_city(origin)
	return null

# ---------------------------------------------------------------------------
# 1. Roman Colosseum (الكولوسيوم الروماني)
# ---------------------------------------------------------------------------
static func build_colosseum(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = origin
	var stone := MeshKit.textured_toon(Color("e6c89e"), "stone_brick", 0.14, 0.62, Color("fff0d4"), 0.12)
	var stone_dark := MeshKit.textured_toon(Color("b8966e"), "stone_brick", 0.18, 0.60, Color("ffe8c2"), 0.08)
	var sand := MeshKit.textured_toon(Color("ecd08c"), "sand_desert", 0.10, 0.58)
	var banner := MeshKit.toon(Color("c62828"), Color("ff9e80"), 0.18)
	var gold := MeshKit.toon(Color("e8b948"), Color("fff8cc"), 0.28, Color.BLACK, 0.0, 0.25, 0.42)

	# Arena floor
	MeshKit.cyl(root, 26.5, 26.5, 0.5, Vector3(0, 0.15, 0), sand, Vector3.ZERO, 32)
	MeshKit.torus(root, 24.5, 26.8, Vector3(0, 0.45, 0), stone_dark, Vector3.ZERO, 32, 8)

	# Multi-tiered circular amphitheater wall with 24 arches & columns
	var count := 24
	var outer_r := 25.0
	for i in range(count):
		var a := float(i) / float(count) * TAU
		# Leave a grand open entrance gate facing East (+X / toward Dojo)
		if absf(wrapf(a, -PI, PI)) < 0.28:
			continue
		var p := Vector3(cos(a) * outer_r, 0.0, sin(a) * outer_r)
		var rot := Vector3(0.0, -a, 0.0)
		# Lower pier
		MeshKit.box(root, Vector3(3.2, 6.2, 2.4), p + Vector3(0, 3.1, 0), stone, rot)
		# Upper colonnade pier
		var tier_h := 12.2 if (i < 16 or i > 19) else 9.0
		MeshKit.box(root, Vector3(2.8, tier_h - 6.2, 2.1), p + Vector3(0, 6.2 + (tier_h - 6.2) * 0.5, 0), stone_dark, rot)
		# Arch lintel cap
		MeshKit.box(root, Vector3(3.5, 1.0, 6.8), p + Vector3(0, 6.2, 0), stone, rot)
		if i % 3 == 0:
			MeshKit.box(root, Vector3(0.25, 3.6, 1.4), p + Vector3(cos(a) * 1.4, 8.8, sin(a) * 1.4), banner, rot)
			MeshKit.sphere(root, 0.45, p + Vector3(0, tier_h + 0.5, 0), gold)

	# Stepped inner seating ring + continuous upper cornice arch ring (no floating tooth gaps!)
	MeshKit.torus(root, 17.5, 22.8, Vector3(0, 1.8, 0), stone_dark, Vector3.ZERO, 32, 8)
	MeshKit.torus(root, 20.5, 24.4, Vector3(0, 4.2, 0), stone, Vector3.ZERO, 32, 8)
	MeshKit.torus(root, 23.6, 26.4, Vector3(0, 6.2, 0), stone, Vector3.ZERO, 36, 8)
	MeshKit.torus(root, 23.8, 26.2, Vector3(0, 12.1, 0), stone_dark, Vector3.ZERO, 36, 8)
	MeshKit.torus(root, 24.0, 26.0, Vector3(0, 12.9, 0), stone, Vector3.ZERO, 36, 6)

	# Monumental entrance arch facing Dojo
	for side in [-1.0, 1.0]:
		MeshKit.box(root, Vector3(3.4, 10.5, 3.2), Vector3(outer_r + 1.0, 5.25, side * 5.2), stone)
	MeshKit.box(root, Vector3(3.8, 2.8, 14.0), Vector3(outer_r + 1.0, 11.4, 0.0), stone)
	MeshKit.box(root, Vector3(4.2, 0.8, 14.6), Vector3(outer_r + 1.0, 13.0, 0.0), gold)

	MeshKit.label3d(root, "الكولوسيوم الروماني", Vector3(outer_r + 3.2, 11.6, 0.0), 80, 0.014, Color("ffe8a8"), true, false, Vector3(0, PI * 0.5, 0), 14, Color("2e1d08"))
	return root

# ---------------------------------------------------------------------------
# 2. Taj Mahal (تاج محل)
# ---------------------------------------------------------------------------
static func build_taj_mahal(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = origin
	var marble := MeshKit.textured_toon(Color("dfd4c2"), "marble_white", 0.16, 0.72, Color("fff4dc"), 0.05, Color.BLACK, 0.0, 0.02, 0.56)
	var marble_trim := MeshKit.textured_toon(Color("c6b8a2"), "marble_white", 0.22, 0.72, Color("f0e4cc"), 0.04, Color.BLACK, 0.0, 0.02, 0.62)
	var gold := MeshKit.toon(Color("f0c442"), Color("fff9d6"), 0.35, Color("c48a10"), 0.18, 0.45, 0.28)
	var arch_dark := MeshKit.toon(Color("5d6878"), Color("b0c4de"), 0.08)
	var pool_mat := ShadersKit.water_material(Color("45d8f0"), Color("1888b8"), Color("eefcff"), 0.94, 0.16, 0.32)
	var cypress := MeshKit.toon(Color("2e7d3c"), Color("82d46e"), 0.14)
	var trunk := MeshKit.textured_toon(Color("7d5a3b"), "wood_planks", 0.4, 0.55)

	# Elevated white marble plinth
	MeshKit.box(root, Vector3(36.0, 3.2, 36.0), Vector3(0, 1.6, 0), marble)
	MeshKit.box(root, Vector3(37.2, 0.6, 37.2), Vector3(0, 3.2, 0), marble_trim)

	# Main mausoleum body
	MeshKit.box(root, Vector3(22.0, 13.0, 22.0), Vector3(0, 9.7, 0), marble)
	MeshKit.box(root, Vector3(23.2, 1.1, 23.2), Vector3(0, 16.4, 0), marble_trim)

	# Recessed grand arched iwans on all 4 facades
	for rot_y in [0.0, PI * 0.5, PI, -PI * 0.5]:
		var g := Node3D.new()
		g.rotation.y = rot_y
		root.add_child(g)
		MeshKit.box(g, Vector3(8.2, 9.5, 0.8), Vector3(0, 8.2, -10.9), arch_dark)
		MeshKit.box(g, Vector3(11.4, 15.2, 1.4), Vector3(0, 10.6, -11.0), marble_trim)
		MeshKit.box(g, Vector3(7.4, 8.4, 1.6), Vector3(0, 7.6, -11.0), arch_dark)
		# Small flanking niches
		for sx in [-7.6, 7.6]:
			MeshKit.box(g, Vector3(3.0, 4.0, 0.8), Vector3(sx, 6.4, -10.95), arch_dark)
			MeshKit.box(g, Vector3(3.0, 4.0, 0.8), Vector3(sx, 12.2, -10.95), arch_dark)

	# Grand onion dome & golden finial spire
	MeshKit.cyl(root, 7.2, 7.4, 4.2, Vector3(0, 18.8, 0), marble_trim, Vector3.ZERO, 24)
	MeshKit.sphere(root, 7.8, Vector3(0, 24.4, 0), marble, Vector3(1.0, 1.18, 1.0), 26, 16)
	MeshKit.cyl(root, 0.65, 0.14, 5.2, Vector3(0, 35.8, 0), gold, Vector3.ZERO, 12)
	MeshKit.sphere(root, 0.9, Vector3(0, 34.0, 0), gold, Vector3(1, 0.72, 1))
	MeshKit.sphere(root, 0.55, Vector3(0, 36.2, 0), gold)

	# 4 corner chhatri mini domes
	for sx in [-7.2, 7.2]:
		for sz in [-7.2, 7.2]:
			MeshKit.cyl(root, 2.2, 2.2, 3.2, Vector3(sx, 18.2, sz), marble_trim, Vector3.ZERO, 14)
			MeshKit.sphere(root, 2.35, Vector3(sx, 20.6, sz), marble, Vector3(1.0, 1.12, 1.0), 16, 10)
			MeshKit.cyl(root, 0.18, 0.05, 2.0, Vector3(sx, 23.6, sz), gold, Vector3.ZERO, 8)

	# 4 slender marble minarets at plinth corners
	for sx in [-16.2, 16.2]:
		for sz in [-16.2, 16.2]:
			MeshKit.cyl(root, 1.45, 1.05, 21.0, Vector3(sx, 13.7, sz), marble, Vector3.ZERO, 16)
			for hy in [9.5, 16.0, 22.8]:
				MeshKit.torus(root, 1.0, 1.65, Vector3(sx, hy, sz), marble_trim, Vector3.ZERO, 16, 6)
			MeshKit.sphere(root, 1.18, Vector3(sx, 25.0, sz), marble, Vector3(1.0, 1.15, 1.0), 14, 10)
			MeshKit.cyl(root, 0.14, 0.04, 1.6, Vector3(sx, 26.8, sz), gold, Vector3.ZERO, 8)

	# Turquoise reflecting pool stretching West toward Dojo
	MeshKit.box(root, Vector3(26.0, 0.35, 8.6), Vector3(-31.0, 0.12, 0.0), marble_trim)
	MeshKit.no_shadow(MeshKit.box(root, Vector3(24.0, 0.42, 6.8), Vector3(-31.0, 0.18, 0.0), pool_mat))
	for px in [-22.0, -31.0, -40.0]:
		for pz in [-6.8, 6.8]:
			MeshKit.cyl(root, 0.25, 0.18, 1.5, Vector3(px, 0.75, pz), trunk, Vector3.ZERO, 8)
			MeshKit.cone(root, 1.25, 5.2, Vector3(px, 3.8, pz), cypress, Vector3.ZERO, 10, 0.12)

	MeshKit.label3d(root, "تاج محل", Vector3(-13.2, 18.0, 0.0), 92, 0.015, Color("fff3c4"), true, false, Vector3(0, -PI * 0.5, 0), 16, Color("1d2939"))
	return root

# ---------------------------------------------------------------------------
# 3. Kame House (منزل السلحفاة — Iconic pink cottage on sandy cove!)
# ---------------------------------------------------------------------------
static func build_kame_house(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = origin
	var pink := MeshKit.textured_toon(Color("ea86a0"), "wood_planks", 0.35, 0.46, Color("ffdce8"), 0.12)
	var roof := MeshKit.textured_toon(Color("e63946"), "roof_tiles", 0.32, 0.60, Color("ff9e9e"), 0.14)
	var deck := MeshKit.textured_toon(Color("e8d2b4"), "wood_planks", 0.28, 0.55)
	var white := MeshKit.toon(Color("f8fbff"), Color("ffffff"), 0.12)
	var window_mat := MeshKit.toon(Color("68c8ff"), Color("e8fbff"), 0.32, Color("3898d8"), 0.28)
	var sand := MeshKit.textured_toon(Color("f6df98"), "sand_desert", 0.08, 0.62)
	var trunk := MeshKit.textured_toon(Color("8a623c"), "wood_planks", 0.5, 0.55)
	var frond := ShadersKit.foliage_material(Color("34a848"), Color("7ce05e"), 0.20)

	# Sandy island mound & wooden veranda
	MeshKit.cyl(root, 20.0, 17.5, 0.9, Vector3(0, 0.1, 0), sand, Vector3.ZERO, 24)
	MeshKit.box(root, Vector3(16.5, 0.65, 13.0), Vector3(0, 0.72, 0), deck)
	# Porch white railing posts
	for sx in [-7.6, -3.8, 0.0, 3.8, 7.6]:
		MeshKit.box(root, Vector3(0.28, 1.35, 0.28), Vector3(sx, 1.65, 6.0), white)
		MeshKit.box(root, Vector3(0.28, 1.35, 0.28), Vector3(sx, 1.65, -6.0), white)
	MeshKit.box(root, Vector3(15.6, 0.18, 0.22), Vector3(0, 2.28, 6.0), white)

	# Iconic 2-story pink beach cottage
	MeshKit.box(root, Vector3(12.2, 6.8, 9.2), Vector3(0, 4.4, -0.4), pink)
	# Bright crimson shingled pitched roof
	MeshKit.box(root, Vector3(13.8, 0.85, 7.2), Vector3(0, 9.0, 2.1), roof, Vector3(0.56, 0, 0))
	MeshKit.box(root, Vector3(13.8, 0.85, 7.2), Vector3(0, 9.0, -2.9), roof, Vector3(-0.56, 0, 0))
	MeshKit.box(root, Vector3(14.2, 0.55, 0.85), Vector3(0, 10.9, -0.4), white)

	# Door & windows facing South (+Z toward Dojo)
	MeshKit.box(root, Vector3(2.1, 3.4, 0.35), Vector3(0, 2.75, 4.25), roof)
	for wx in [-3.9, 3.9]:
		MeshKit.box(root, Vector3(2.1, 2.1, 0.30), Vector3(wx, 3.6, 4.25), window_mat)
		MeshKit.box(root, Vector3(2.3, 0.22, 0.42), Vector3(wx, 2.48, 4.30), white)
		MeshKit.box(root, Vector3(2.0, 1.8, 0.30), Vector3(wx, 6.3, 4.25), window_mat)

	# Iconic roof sign
	MeshKit.label3d(root, "منزل السلحفاة", Vector3(0, 12.6, 0.2), 86, 0.015, Color("fff3c4"), true, true, Vector3.ZERO, 16, Color("8a1e2e"))

	# Swaying tropical palm trees & colorful beach umbrella
	for palm_pos in [Vector3(-12.5, 0.4, 5.2), Vector3(12.2, 0.4, 4.5), Vector3(-10.0, 0.4, -7.8), Vector3(11.4, 0.4, -6.4)]:
		var pp: Vector3 = palm_pos
		MeshKit.cyl(root, 0.45, 0.28, 7.8, pp + Vector3(0, 3.9, 0), trunk, Vector3(0.08, 0, -0.06), 8)
		for fi in range(6):
			var fa := float(fi) * TAU / 6.0
			var f := MeshKit.box(root, Vector3(0.75, 0.14, 3.8), pp + Vector3(cos(fa) * 1.7, 7.8, sin(fa) * 1.7), frond, Vector3(0.28, -fa + PI * 0.5, 0))
			MeshKit.no_shadow(f)

	# Beach umbrella + lounge spot
	MeshKit.cyl(root, 0.08, 0.08, 3.2, Vector3(9.5, 1.6, 8.8), white, Vector3(0, 0, 0.1), 8)
	MeshKit.cone(root, 2.35, 0.85, Vector3(9.35, 3.25, 8.8), roof, Vector3.ZERO, 12, 0.12)
	return root

# ---------------------------------------------------------------------------
# 4. Capsule City (مدينة الكبسولة)
# ---------------------------------------------------------------------------
static func build_capsule_city(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = origin
	var white := MeshKit.textured_toon(Color("cedae8"), "marble_white", 0.20, 0.60, Color("d8ecff"), 0.08, Color.BLACK, 0.0, 0.06, 0.46)
	var plaza := MeshKit.textured_toon(Color("b8c6d8"), "cobble_plaza", 0.12, 0.62, Color("d8ecff"), 0.04)
	var cobalt := MeshKit.toon(Color("1c64d8"), Color("8cd0ff"), 0.28, Color("0c3b8e"), 0.14, 0.18, 0.38)
	var glass := MeshKit.toon(Color("5fd8ff"), Color("e8fbff"), 0.40, Color("20a4e8"), 0.35, 0.30, 0.18)
	var neon := MeshKit.glow(Color("4cf2ff"), 1.6, 0.90)

	# Futuristic circular plaza
	MeshKit.cyl(root, 31.0, 31.0, 0.45, Vector3(0, 0.15, 0), plaza, Vector3.ZERO, 32)
	MeshKit.torus(root, 28.0, 29.8, Vector3(0, 0.4, 0), cobalt, Vector3.ZERO, 36, 8)

	# Iconic Capsule Corp HQ giant white dome
	MeshKit.sphere(root, 12.5, Vector3(0, 2.2, 6.0), white, Vector3(1.0, 0.96, 1.0), 28, 16)
	MeshKit.torus(root, 11.4, 12.6, Vector3(0, 5.2, 6.0), cobalt, Vector3.ZERO, 32, 8)
	MeshKit.box(root, Vector3(6.8, 4.4, 2.4), Vector3(0, 2.6, -5.8), cobalt)
	MeshKit.box(root, Vector3(5.0, 3.4, 2.6), Vector3(0, 2.2, -5.9), glass)
	# Giant "C" Capsule badge on dome front facing North (-Z toward Dojo)
	MeshKit.label3d(root, "C", Vector3(0, 9.6, -6.4), 160, 0.025, Color("ffffff"), false, false, Vector3(0, PI, 0), 22, Color("1444a8"))

	# 4 surrounding dome residences + sky-rings
	var towers := [
		[Vector3(-19.0, 0.4, 6.0), 5.6, 1.15],
		[Vector3(19.0, 0.4, 6.0), 5.2, 1.35],
		[Vector3(-14.0, 0.4, -14.0), 4.6, 0.95],
		[Vector3(15.0, 0.4, -13.0), 4.8, 1.05],
	]
	for t in towers:
		var tp: Vector3 = t[0]
		var tr: float = float(t[1])
		var ty: float = float(t[2])
		MeshKit.cyl(root, tr * 0.72, tr * 0.85, 4.5 * ty, tp + Vector3(0, 2.25 * ty, 0), white, Vector3.ZERO, 18)
		MeshKit.sphere(root, tr, tp + Vector3(0, 4.5 * ty, 0), white, Vector3(1.0, 0.85, 1.0), 20, 12)
		MeshKit.torus(root, tr * 0.90, tr * 1.02, tp + Vector3(0, 4.5 * ty, 0), neon, Vector3.ZERO, 22, 5)

	# Sleek floating hover-car props
	for hc in [Vector3(-9.0, 1.8, -10.5), Vector3(9.5, 2.2, -9.0)]:
		var hcp: Vector3 = hc
		MeshKit.sphere(root, 1.15, hcp, cobalt, Vector3(1.1, 0.48, 2.0), 12, 8)
		MeshKit.sphere(root, 0.72, hcp + Vector3(0, 0.45, 0.1), glass, Vector3(1.0, 0.65, 1.3), 10, 6)
		MeshKit.torus(root, 0.85, 1.12, hcp - Vector3(0, 0.35, 0), neon, Vector3.ZERO, 16, 4)

	MeshKit.label3d(root, "مدينة الكبسولة", Vector3(0, 16.8, -4.0), 90, 0.015, Color("b8f0ff"), true, true, Vector3.ZERO, 16, Color("0d2a5c"))
	return root

# ---------------------------------------------------------------------------
# Scenic RPG Village Cottages, Market Stalls & Trail Arches
# ---------------------------------------------------------------------------
static func build_village_props(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "VillageProps"
	parent.add_child(root)
	var wall := MeshKit.textured_toon(Color("f2e2c8"), "stone_brick", 0.28, 0.50)
	var roof := MeshKit.textured_toon(Color("c8503c"), "roof_tiles", 0.35, 0.58)
	var wood := MeshKit.textured_toon(Color("8f623c"), "wood_planks", 0.35, 0.55)
	var awning_a := MeshKit.toon(Color("e89e2c"), Color("ffe8a8"), 0.18)
	var awning_b := MeshKit.toon(Color("2890d8"), Color("b0e0ff"), 0.18)
	var arch_stone := MeshKit.textured_toon(Color("d6c8b0"), "stone_brick", 0.22, 0.58)

	# 8 cozy cottages nestled near trails between famous places
	var cottages := [
		Vector2(-95.0, -78.0), Vector2(88.0, -96.0), Vector2(-108.0, 86.0), Vector2(102.0, 92.0),
		Vector2(-190.0, 12.0), Vector2(198.0, 18.0), Vector2(-12.0, -175.0), Vector2(18.0, 188.0),
	]
	for i in range(cottages.size()):
		var cp: Vector2 = cottages[i]
		var gy := WorldLayout.ground_height(cp.x, cp.y)
		if gy < 2.2:
			continue
		var c := Node3D.new()
		c.position = Vector3(cp.x, gy, cp.y)
		c.rotation.y = float(i) * 0.85
		root.add_child(c)
		MeshKit.box(c, Vector3(6.2, 4.0, 5.2), Vector3(0, 2.0, 0), wall)
		MeshKit.box(c, Vector3(7.2, 0.55, 3.8), Vector3(0, 4.65, 1.4), roof, Vector3(0.55, 0, 0))
		MeshKit.box(c, Vector3(7.2, 0.55, 3.8), Vector3(0, 4.65, -1.4), roof, Vector3(-0.55, 0, 0))
		MeshKit.box(c, Vector3(1.3, 2.2, 0.25), Vector3(0, 1.1, 2.65), wood)

	# 6 cheerful market stalls near Dojo & Crossroads
	var stalls := [
		Vector2(-18.0, 24.0), Vector2(18.0, 24.0), Vector2(-165.0, -14.0),
		Vector2(170.0, -8.0), Vector2(-36.0, 220.0), Vector2(36.0, -210.0),
	]
	for i in range(stalls.size()):
		var sp: Vector2 = stalls[i]
		var gy2 := WorldLayout.ground_height(sp.x, sp.y)
		if gy2 < 2.2:
			continue
		var s := Node3D.new()
		s.position = Vector3(sp.x, gy2, sp.y)
		s.rotation.y = float(i) * 1.1
		root.add_child(s)
		MeshKit.box(s, Vector3(3.4, 1.2, 1.8), Vector3(0, 0.6, 0), wood)
		for sx in [-1.5, 1.5]:
			for sz in [-0.7, 0.7]:
				MeshKit.box(s, Vector3(0.18, 2.8, 0.18), Vector3(sx, 1.4, sz), wood)
		MeshKit.box(s, Vector3(3.9, 0.22, 2.3), Vector3(0, 2.85, 0), awning_a if i % 2 == 0 else awning_b, Vector3(0.16, 0, 0))

	# 4 monumental stone trail arches framing the new cardinal roads
	for a_data in [
		[Vector2(-145.0, 8.0), PI * 0.5],
		[Vector2(150.0, 8.0), PI * 0.5],
		[Vector2(4.0, -145.0), 0.0],
		[Vector2(-4.0, 145.0), 0.0],
	]:
		var ap: Vector2 = a_data[0]
		var ar: float = float(a_data[1])
		var agy := WorldLayout.ground_height(ap.x, ap.y)
		var arch := Node3D.new()
		arch.position = Vector3(ap.x, agy, ap.y)
		arch.rotation.y = ar
		root.add_child(arch)
		for sx in [-4.5, 4.5]:
			MeshKit.box(arch, Vector3(1.5, 7.0, 1.5), Vector3(sx, 3.5, 0), arch_stone)
		MeshKit.box(arch, Vector3(11.2, 1.4, 1.9), Vector3(0, 7.4, 0), arch_stone)

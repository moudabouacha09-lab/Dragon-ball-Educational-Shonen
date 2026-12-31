class_name WorldLayout
extends RefCounted

# Shared geometry rules for the open world. Everything is deterministic so Goku,
# camera, landmarks, Dragon Balls and tests agree on where the ground is.

const WATER_Y := 0.0
const ISLAND_LIMIT := 560.0
const BRIDGE_CENTER := Vector2(224.0, -204.0)
const BRIDGE_SPAN := 42.0
const BRIDGE_HALF_W := 3.6
const BRIDGE_ARCH := 3.2
const LAKE_RX := 33.0
const LAKE_RZ := 15.5
const LAKE_WATER_Y := 5.35
const HERO_START := Vector2(0.0, 15.0)

const ZONES := [
	{
		"id": "dojo",
		"name_en": "Ki Dojo",
		"name_ar": "دوجو الكي",
		"tag_en": "Home base - warm-up mix",
		"tag_ar": "قاعدة البطل — إحماء وتدريب",
		"learn_en": "Letters, counting and quick thinking",
		"learn_ar": "الحروف والعدّ وسرعة البديهة",
		"center": Vector2(0.0, 0.0),
		"ground": 10.0,
		"flat": 26.0,
		"blend": 60.0,
		"entry": 34.0,
		"color": Color("ffd166"),
		"station": Vector2(8.0, 6.0),
		"icon": "ك",
	},
	{
		"id": "pyramids",
		"name_en": "Pyramids of Letters",
		"name_ar": "أهرامات الحروف",
		"tag_en": "Desert of the Arabic letter families",
		"tag_ar": "صحراء الحروف والنّقط والحركات",
		"learn_en": "Spot letters, dots and harakat",
		"learn_ar": "اكتشف الحروف وضع النقط والحركات",
		"center": Vector2(-212.0, -200.0),
		"ground": 7.0,
		"flat": 52.0,
		"blend": 94.0,
		"entry": 48.0,
		"color": Color("f2b24c"),
		"station": Vector2(-198.0, -184.0),
		"icon": "ب",
	},
	{
		"id": "bridge",
		"name_en": "Great Chinese Bridge",
		"name_ar": "الجسر الصيني العظيم",
		"tag_en": "Bridge of Numbers",
		"tag_ar": "جسر الأعداد والعشرات والمجموعات",
		"learn_en": "Number line, place value, add and share",
		"learn_ar": "خط الأعداد والعشرات والآحاد والضرب",
		"center": Vector2(224.0, -204.0),
		"ground": 7.0,
		"flat": 60.0,
		"blend": 102.0,
		"entry": 52.0,
		"color": Color("5fd0e6"),
		"station": Vector2(224.0, -204.0),
		"icon": "٥",
	},
	{
		"id": "clock",
		"name_en": "Big Ben Square",
		"name_ar": "ساحة بيغ بن",
		"tag_en": "Clocktower of patterns",
		"tag_ar": "برج الساعة والميزان والأنماط",
		"learn_en": "Read clocks, balance scales and patterns",
		"learn_ar": "قراءة الساعة والميزان وإكمال الأنماط",
		"center": Vector2(-222.0, 208.0),
		"ground": 8.0,
		"flat": 40.0,
		"blend": 80.0,
		"entry": 42.0,
		"color": Color("ef7d6b"),
		"station": Vector2(-216.0, 212.0),
		"icon": "٩",
	},
	{
		"id": "tower",
		"name_en": "Eiffel Tower Park",
		"name_ar": "حديقة برج إيفل",
		"tag_en": "Tower of Words",
		"tag_ar": "برج الكلمات والقراءة",
		"learn_en": "Build words and remember them",
		"learn_ar": "ركّب الكلمات وتذكّر معانيها",
		"center": Vector2(220.0, 210.0),
		"ground": 8.0,
		"flat": 46.0,
		"blend": 88.0,
		"entry": 46.0,
		"color": Color("b58cff"),
		"station": Vector2(212.0, 206.0),
		"icon": "ت",
	},
	{
		"id": "colosseum",
		"name_en": "Roman Colosseum",
		"name_ar": "الكولوسيوم الروماني",
		"tag_en": "Arena of Story Math",
		"tag_ar": "حلبة مسائل القصص والرياضيات",
		"learn_en": "Story problems, balance and number hops",
		"learn_ar": "مسائل قصصية وميزان وخط أعداد",
		"center": Vector2(-355.0, 20.0),
		"ground": 8.0,
		"flat": 46.0,
		"blend": 88.0,
		"entry": 48.0,
		"color": Color("e89e64"),
		"station": Vector2(-320.0, 26.0),
		"icon": "ح",
	},
	{
		"id": "taj_mahal",
		"name_en": "Taj Mahal",
		"name_ar": "تاج محل",
		"tag_en": "Palace of Sentences",
		"tag_ar": "قصر الجمل واللام الشمسية والقمرية",
		"learn_en": "Complete sentences and Sun/Moon letters",
		"learn_ar": "أكمل الجمل وميّز الشمسية والقمرية",
		"center": Vector2(360.0, 15.0),
		"ground": 8.0,
		"flat": 52.0,
		"blend": 94.0,
		"entry": 50.0,
		"color": Color("f6e8c8"),
		"station": Vector2(330.0, 24.0),
		"icon": "ق",
	},
	{
		"id": "kame_house",
		"name_en": "Kame House",
		"name_ar": "منزل السلحفاة",
		"tag_en": "Beach of Letter Forms",
		"tag_ar": "شاطئ أشكال الحروف",
		"learn_en": "Initial, medial and final connected letters",
		"learn_ar": "أشكال الحرف أول ووسط وآخر الكلمة",
		"center": Vector2(10.0, -370.0),
		"ground": 3.4,
		"flat": 38.0,
		"blend": 74.0,
		"entry": 42.0,
		"color": Color("ff8fa3"),
		"station": Vector2(14.0, -346.0),
		"icon": "س",
	},
	{
		"id": "capsule_city",
		"name_en": "Capsule City",
		"name_ar": "مدينة الكبسولة",
		"tag_en": "Future Lab of Numbers & Reading",
		"tag_ar": "مختبر المستقبل للحساب والقراءة",
		"learn_en": "Place value to 99, word problems and sentences",
		"learn_ar": "العشرات حتى ٩٩ ومسائل وجمل",
		"center": Vector2(-10.0, 365.0),
		"ground": 9.0,
		"flat": 54.0,
		"blend": 96.0,
		"entry": 52.0,
		"color": Color("68b8ff"),
		"station": Vector2(4.0, 340.0),
		"icon": "م",
	},
]

const ZONE_ORDER := ["dojo", "pyramids", "bridge", "clock", "tower", "colosseum", "taj_mahal", "kame_house", "capsule_city"]

static func zone_by_id(id: String) -> Dictionary:
	for zone in ZONES:
		if str(zone.id) == id:
			return zone
	return ZONES[0]

static func zone_at(x: float, z: float) -> Dictionary:
	var p := Vector2(x, z)
	for zone in ZONES:
		var center: Vector2 = zone.center
		if p.distance_to(center) <= float(zone.entry):
			return zone
	return {}

static func lake_q(x: float, z: float) -> float:
	var dx := (x - BRIDGE_CENTER.x) / LAKE_RX
	var dz := (z - BRIDGE_CENTER.y) / LAKE_RZ
	return sqrt(dx * dx + dz * dz)

static func bridge_deck_y(x: float) -> float:
	var t := clampf((x - BRIDGE_CENTER.x) / BRIDGE_SPAN, -1.0, 1.0)
	return 7.0 + BRIDGE_ARCH * (1.0 - t * t)

static func on_bridge(x: float, z: float) -> bool:
	return absf(x - BRIDGE_CENTER.x) <= BRIDGE_SPAN and absf(z - BRIDGE_CENTER.y) <= BRIDGE_HALF_W

static func trail_height(x: float, z: float) -> float:
	return ground_height(x, z)

static func terrain_height(x: float, z: float) -> float:
	var h := 6.0 + 3.0 * sin(x * 0.021) * cos(z * 0.018) + 1.7 * sin(x * 0.047 + 1.3) * sin(z * 0.041 + 0.5) + 0.75 * sin(x * 0.11 + 2.0) * cos(z * 0.093)
	var p := Vector2(x, z)
	for zone in ZONES:
		var center: Vector2 = zone.center
		var d := p.distance_to(center)
		if d < float(zone.blend):
			var t := smoothstep(float(zone.blend), float(zone.flat), d)
			h = lerp(h, float(zone.ground), t)
	var dist := p.length()
	if dist > 515.0:
		h = lerp(h, -9.0, smoothstep(515.0, 600.0, dist))
	var q := lake_q(x, z)
	if q < 1.3:
		h = lerp(h, 3.85, smoothstep(1.3, 0.55, q))
	return h

static func ground_height(x: float, z: float) -> float:
	var h := terrain_height(x, z)
	if on_bridge(x, z):
		h = maxf(h, bridge_deck_y(x))
	return h

static func ground_at(x: float, z: float) -> float:
	return ground_height(x, z)

static func is_walkable(x: float, z: float) -> bool:
	if Vector2(x, z).length() > ISLAND_LIMIT:
		return false
	if on_bridge(x, z):
		return true
	if lake_q(x, z) < 0.93:
		return false
	if terrain_height(x, z) < 1.75:
		return false
	return true

static func station_position(zone_id: String) -> Vector3:
	var zone := zone_by_id(zone_id)
	var s: Vector2 = zone.station
	return Vector3(s.x, ground_height(s.x, s.y), s.y)

static func station_yaw(zone_id: String) -> float:
	match zone_id:
		"dojo":
			return -0.9
		"pyramids":
			return deg_to_rad(-42.0)
		"bridge":
			return 0.0
		"clock":
			return deg_to_rad(-35.0)
		"tower":
			return deg_to_rad(-25.0)
		"colosseum":
			return deg_to_rad(90.0)
		"taj_mahal":
			return deg_to_rad(-90.0)
		"kame_house":
			return deg_to_rad(180.0)
		"capsule_city":
			return deg_to_rad(0.0)
	return 0.0

static func spawn_point(zone_id: String) -> Vector3:
	if zone_id == "dojo":
		return Vector3(HERO_START.x, ground_height(HERO_START.x, HERO_START.y), HERO_START.y)
	var st := station_position(zone_id)
	var dir := Vector2(st.x, st.z).normalized()
	var p := Vector2(st.x, st.z) - dir * 7.0
	if zone_id == "bridge":
		p = Vector2(st.x - 16.0, st.z)
	return Vector3(p.x, ground_height(p.x, p.y), p.y)

static func faces(zone_id: String) -> float:
	var st := station_position(zone_id)
	var c: Vector2 = zone_by_id(zone_id).center
	var dir := c - Vector2(st.x, st.z)
	if dir.length() < 1.0:
		dir = Vector2(-0.7, -0.7)
	return atan2(-dir.x, -dir.y) + PI

# ---------------------------------------------------------------------------
# Trails (drawn as painted ribbons plus floating Ki beads)
# ---------------------------------------------------------------------------

const TRAILS := {
	"pyramids": [Vector2(0.0, 0.0), Vector2(-198.0, -184.0)],
	"bridge": [Vector2(0.0, 0.0), Vector2(132.0, -138.0), Vector2(170.0, -196.0), Vector2(182.0, -204.0), Vector2(224.0, -204.0), Vector2(262.0, -204.0)],
	"clock": [Vector2(0.0, 0.0), Vector2(-216.0, 212.0)],
	"tower": [Vector2(0.0, 0.0), Vector2(212.0, 206.0)],
	"colosseum": [Vector2(0.0, 0.0), Vector2(-145.0, 8.0), Vector2(-320.0, 26.0)],
	"taj_mahal": [Vector2(0.0, 0.0), Vector2(150.0, 8.0), Vector2(330.0, 24.0)],
	"kame_house": [Vector2(0.0, 0.0), Vector2(4.0, -145.0), Vector2(14.0, -346.0)],
	"capsule_city": [Vector2(0.0, 0.0), Vector2(-4.0, 145.0), Vector2(4.0, 340.0)],
}

# ---------------------------------------------------------------------------
# Collision helpers
# ---------------------------------------------------------------------------

static func blockers() -> Array:
	var out: Array = []
	# Dojo
	out.append(Vector3(4.2, 20.0, 0.8))
	out.append(Vector3(-4.2, 20.0, 0.8))
	for dir in [Vector2(-0.727, -0.686), Vector2(0.74, -0.68), Vector2(-0.73, 0.68), Vector2(0.70, 0.71)]:
		out.append(Vector3(dir.x * 21.5, dir.y * 21.5, 1.3))
	out.append(Vector3(8.0, 6.0, 0.85))
	# Pyramids
	out.append(Vector3(-234.0, -214.0, 13.5))
	out.append(Vector3(-188.0, -216.0, 8.5))
	out.append(Vector3(-236.0, -174.0, 7.0))
	out.append(Vector3(-198.0, -184.0, 0.85))
	out.append(Vector3(-210.0, -198.0, 1.0))
	out.append(Vector3(-176.0, -206.0, 1.0))
	# Bridge
	out.append(Vector3(224.0, -204.0, 0.7))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			out.append(Vector3(224.0 + sx * 2.9, -204.0 + sz * 2.9, 0.38))
	for gx in [-1.0, 1.0]:
		for gz in [-5.2, -2.0, 2.0, 5.2]:
			out.append(Vector3(224.0 + gx * 42.0, -204.0 + gz, 0.55))
	# Clock
	out.append(Vector3(-230.0, 198.0, 7.6))
	out.append(Vector3(-206.0, 212.0, 1.4))
	out.append(Vector3(-242.0, 222.0, 1.4))
	out.append(Vector3(-216.0, 212.0, 0.85))
	for i in range(7):
		var a := deg_to_rad(20.0 + float(i) * 46.0)
		out.append(Vector3(-222.0 + cos(a) * 29.0, 208.0 + sin(a) * 29.0, 0.32))
	# Tower
	out.append(Vector3(230.0, 207.0, 11.8))
	out.append(Vector3(204.0, 218.0, 4.5))
	out.append(Vector3(212.0, 206.0, 0.85))
	for i in range(4):
		var a2 := deg_to_rad(45.0 + float(i) * 90.0)
		out.append(Vector3(220.0 + cos(a2) * 16.0, 210.0 + sin(a2) * 16.0, 0.32))
	# New 4 landmarks stations + main structures
	out.append(Vector3(-320.0, 26.0, 0.85))
	out.append(Vector3(330.0, 24.0, 0.85))
	out.append(Vector3(14.0, -346.0, 0.85))
	out.append(Vector3(4.0, 340.0, 0.85))
	out.append(Vector3(-355.0, 20.0, 15.0))
	out.append(Vector3(360.0, 15.0, 17.5))
	out.append(Vector3(10.0, -370.0, 8.2))
	out.append(Vector3(-10.0, 371.0, 12.6))
	return out

static func rects() -> Array:
	return [
		Rect2(-11.5, -20.5, 23.0, 15.0),
		Rect2(-256.0, 190.5, 20.0, 7.0),
	]

static func can_stand(x: float, z: float, radius: float, circles: Array, rects: Array) -> bool:
	if not is_walkable(x, z):
		return false
	var p := Vector2(x, z)
	for c in circles:
		if p.distance_to(Vector2(c.x, c.y)) < float(c.z) + radius:
			return false
	for r in rects:
		if _rect_distance(p, r) < radius:
			return false
	return true

static func _rect_distance(p: Vector2, r: Rect2) -> float:
	var closest := Vector2(clampf(p.x, r.position.x, r.position.x + r.size.x), clampf(p.y, r.position.y, r.position.y + r.size.y))
	if p.x >= r.position.x and p.x <= r.position.x + r.size.x and p.y >= r.position.y and p.y <= r.position.y + r.size.y:
		return 0.0
	return p.distance_to(closest)

static func _push_rect(p: Vector2, radius: float, r: Rect2) -> Vector2:
	var min_x := r.position.x - radius
	var max_x := r.position.x + r.size.x + radius
	var min_y := r.position.y - radius
	var max_y := r.position.y + r.size.y + radius
	if p.x <= min_x or p.x >= max_x or p.y <= min_y or p.y >= max_y:
		return p
	var push_left := p.x - min_x
	var push_right := max_x - p.x
	var push_up := p.y - min_y
	var push_down := max_y - p.y
	var best := minf(minf(push_left, push_right), minf(push_up, push_down))
	if best == push_left:
		return Vector2(min_x, p.y)
	if best == push_right:
		return Vector2(max_x, p.y)
	if best == push_up:
		return Vector2(p.x, min_y)
	return Vector2(p.x, max_y)

static func _settle(p: Vector2, radius: float, circles: Array, rects: Array) -> Vector2:
	for _i in 4:
		for c in circles:
			var dx: float = p.x - c.x
			var dz: float = p.y - c.y
			var min_d: float = float(c.z) + radius
			var d2 := dx * dx + dz * dz
			if d2 < min_d * min_d:
				var d := sqrt(d2)
				if d < 0.0001:
					dx = 1.0
					dz = 0.0
					d = 1.0
				p = Vector2(c.x + dx / d * min_d, c.y + dz / d * min_d)
		for r in rects:
			p = _push_rect(p, radius, r)
		if not is_walkable(p.x, p.y):
			return Vector2(INF, INF)
	for c in circles:
		if p.distance_to(Vector2(c.x, c.y)) < float(c.z) + radius - 0.03:
			return Vector2(INF, INF)
	for r in rects:
		if _rect_distance(p, r) < radius - 0.03:
			return Vector2(INF, INF)
	return p

static func resolve_move(from: Vector2, to: Vector2, radius: float, circles: Array, rects: Array) -> Vector2:
	var direct := _settle(to, radius, circles, rects)
	if direct.x != INF:
		return direct
	var moved_x := absf(to.x - from.x)
	var moved_z := absf(to.y - from.y)
	var first := Vector2(to.x, from.y) if moved_x >= moved_z else Vector2(from.x, to.y)
	var second := Vector2(from.x, to.y) if moved_x >= moved_z else Vector2(to.x, from.y)
	var s1 := _settle(first, radius, circles, rects)
	if s1.x != INF:
		return s1
	var s2 := _settle(second, radius, circles, rects)
	if s2.x != INF:
		return s2
	return from

# ---------------------------------------------------------------------------
# Collectible Ki orb placement & 7 Dragon Balls
# ---------------------------------------------------------------------------

static func orb_spots() -> Array:
	var base_circles := blockers()
	var base_rects := rects()
	var spots: Array = []
	for zone_id in ["pyramids", "bridge", "clock", "tower", "colosseum", "taj_mahal", "kame_house", "capsule_city"]:
		var path: Array = TRAILS[zone_id]
		var carry := 30.0
		var side := 1.0
		for i in range(path.size() - 1):
			var a: Vector2 = path[i]
			var b: Vector2 = path[i + 1]
			var seg := b - a
			var length := seg.length()
			if length < 1.0:
				continue
			var dir := seg / length
			var nrm := Vector2(-dir.y, dir.x)
			var along := carry
			while along < length:
				var p := a + dir * along + nrm * (4.2 * side)
				if not on_bridge(p.x, p.y) and can_stand(p.x, p.y, 1.4, base_circles, base_rects):
					spots.append(p)
				side = -side
				along += 34.0
			carry = fmod(carry - length, 34.0)
			if carry < 0.0:
				carry += 34.0
	for zone in ZONES:
		var st: Vector2 = zone.station
		var c: Vector2 = zone.center
		var outward := (st - c).normalized()
		if outward.length() < 0.1:
			outward = Vector2(0.0, 1.0)
		var tangent := Vector2(-outward.y, outward.x)
		for off in [Vector2(0.0, 0.0), tangent * 9.0 - outward * 6.0, -tangent * 9.0 - outward * 6.0]:
			var p2: Vector2 = st + off + outward * 11.0
			if zone.id == "bridge":
				continue
			if can_stand(p2.x, p2.y, 1.6, base_circles, base_rects):
				spots.append(p2)
	for i in range(6):
		var ang := deg_to_rad(30.0 + float(i) * 60.0)
		var p3 := Vector2(cos(ang) * 15.5, sin(ang) * 15.5)
		if p3.distance_to(Vector2(HERO_START.x, HERO_START.y)) < 6.0:
			continue
		if can_stand(p3.x, p3.y, 1.4, base_circles, base_rects):
			spots.append(p3)
	for dx in [-24.0, -14.0, 14.0, 24.0]:
		var p4 := Vector2(BRIDGE_CENTER.x + dx, BRIDGE_CENTER.y + 2.2 * (1.0 if dx > 0.0 else -1.0))
		if can_stand(p4.x, p4.y, 0.9, base_circles, base_rects):
			spots.append(p4)
	for p5 in [Vector2(190.0, -186.0), Vector2(258.0, -222.0), Vector2(190.0, -222.0), Vector2(258.0, -186.0)]:
		if can_stand(p5.x, p5.y, 1.5, base_circles, base_rects):
			spots.append(p5)
	var unique: Array = []
	for p in spots:
		var ok := true
		for q in unique:
			if p.distance_to(q) < 5.0:
				ok = false
				break
		if ok:
			unique.append(p)
	return unique

static func dragon_ball_spots() -> Array:
	# 7 deterministic Dragon Balls hidden across the expanded 9-landmark island (found via Dragon Radar!).
	var candidates := [
		Vector2(-170.0, -166.0),  # 1★ Pyramids oasis dunes
		Vector2(268.0, -204.0),   # 2★ eastern end of the Great Chinese Bridge
		Vector2(-254.0, 232.0),   # 3★ Big Ben Square garden corner
		Vector2(250.0, 236.0),    # 4★ Eiffel Tower Park meadow
		Vector2(-384.0, 48.0),    # 5★ Roman Colosseum outer arch
		Vector2(390.0, 44.0),     # 6★ Taj Mahal garden behind marble plinth
		Vector2(30.0, -378.0),    # 7★ Kame House sandy beach cove
	]
	var base_circles := blockers()
	var base_rects := rects()
	var out: Array = []
	for c in candidates:
		var settled := _settle(c, 1.2, base_circles, base_rects)
		if settled.x != INF:
			out.append(settled)
		else:
			out.append(c)
	return out

class_name World
extends Node3D

# Cel-shaded open world: animated anime sky, procedural terrain, caustic water,
# biome trees (cherry blossoms, palms, pines), grass & wildflowers, ambient birds,
# 5 animated landmarks, Ki orbs, 7 hidden Dragon Balls, Shenron sky event, Goku & camera.

signal orb_collected(orb_id: String, zone_id: String, where: Vector3)
signal dragon_ball_collected(db_id: String, stars: int, where: Vector3)
signal zone_changed(zone_id: String)
signal near_station_changed(zone_id: String)

const TREE_KEEP_OUT := {
	"dojo": 25.0, "pyramids": 57.0, "bridge": 64.0, "clock": 47.0, "tower": 31.0,
	"colosseum": 48.0, "taj_mahal": 54.0, "kame_house": 32.0, "capsule_city": 46.0,
}
const STATION_PROMPT_RADIUS := 4.2

var circles: Array = []
var rects: Array = []
var extra_blockers: Array = []
var hero: Hero
var camera_rig: CameraRig
var entities: WorldEntities

var orbs: Array = []
var orbs_by_id: Dictionary = {}
var dragon_balls: Array = []
var dragon_balls_by_id: Dictionary = {}
var stations: Dictionary = {}
var clouds: Array = []
var birds: Array = []
var butterflies: Array = []
var sun: DirectionalLight3D
var fill_light: DirectionalLight3D
var world_env: WorldEnvironment
var sky_mat: ProceduralSkyMaterial
var terrain_mi: MeshInstance3D

var _current_zone := ""
var _near_station := ""
var _t := 0.0
var _step_dust_timer := 0.0
var _marker: Node3D
var _dummy_spins: Dictionary = {}
var _time_of_day := 0

func _ready() -> void:
	_build_environment()
	_build_terrain()
	_build_water()
	_build_clouds()
	_build_trails()
	_build_props()
	_build_landmarks()
	WorldLandmarksExtra.build_village_props(self)
	_build_stations()
	_build_orbs()
	_build_dragon_balls()
	_build_ambient_life()
	_build_marker()
	_build_hero_and_camera()
	entities = WorldEntities.new()
	entities.name = "Entities"
	entities.world = self
	add_child(entities)

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func ground_height(x: float, z: float) -> float:
	return WorldLayout.ground_height(x, z)

func is_free_spot(x: float, z: float, radius: float = 0.55) -> bool:
	return WorldLayout.can_stand(x, z, radius, circles, rects)

func resolve_move(from: Vector2, to: Vector2, radius: float) -> Vector2:
	return WorldLayout.resolve_move(from, to, radius, circles, rects)

func current_zone() -> String:
	return _current_zone

func nearest_station() -> String:
	return _near_station

func set_time_of_day(preset: int) -> void:
	_time_of_day = clampi(preset, 0, 2)
	if sky_mat == null or sun == null or world_env == null:
		return
	var env := world_env.environment
	match _time_of_day:
		0: # صباح مشرق (Sunny Anime Day)
			sky_mat.sky_top_color = Color("1f6fe0")
			sky_mat.sky_horizon_color = Color("b6e2ff")
			sky_mat.ground_bottom_color = Color("4f8a5e")
			sky_mat.ground_horizon_color = Color("b6e2ff")
			sun.rotation_degrees = Vector3(-52.0, -38.0, 0.0)
			sun.light_color = Color("fff2d6")
			sun.light_energy = 0.72
			fill_light.light_color = Color("b0d6ff")
			fill_light.light_energy = 0.12
			env.ambient_light_energy = 0.24
			env.fog_light_color = Color("bfe2ff")
			env.tonemap_exposure = 0.68
		1: # غروب ذهبي (Golden Sunset)
			sky_mat.sky_top_color = Color("3a4288")
			sky_mat.sky_horizon_color = Color("ff9e66")
			sky_mat.ground_bottom_color = Color("4a3848")
			sky_mat.ground_horizon_color = Color("ffb878")
			sun.rotation_degrees = Vector3(-16.0, -68.0, 0.0)
			sun.light_color = Color("ffb878")
			sun.light_energy = 1.05
			fill_light.light_color = Color("9a8cff")
			fill_light.light_energy = 0.26
			env.ambient_light_energy = 0.42
			env.fog_light_color = Color("ffc290")
			env.tonemap_exposure = 0.88
		2: # ليل مضيء (Starry Twilight)
			sky_mat.sky_top_color = Color("0b1838")
			sky_mat.sky_horizon_color = Color("284e82")
			sky_mat.ground_bottom_color = Color("122234")
			sky_mat.ground_horizon_color = Color("204070")
			sun.rotation_degrees = Vector3(-42.0, 128.0, 0.0)
			sun.light_color = Color("9ac4ff")
			sun.light_energy = 0.62
			fill_light.light_color = Color("5878c4")
			fill_light.light_energy = 0.24
			env.ambient_light_energy = 0.36
			env.fog_light_color = Color("1f3b68")
			env.tonemap_exposure = 0.96

func teleport_hero(pos: Vector3, yaw_angle: float = 0.0) -> void:
	if hero == null:
		return
	hero.teleport(pos, yaw_angle)
	if camera_rig != null:
		camera_rig.yaw = yaw_angle
		camera_rig.snap_to_target()

func set_zone_mastered(zone_id: String, mastered: bool) -> void:
	var s = stations.get(zone_id)
	if s == null:
		return
	s.mastered = mastered
	var beacon: Node3D = s.beacon
	beacon.scale = Vector3(1.0, 1.55 if mastered else 1.0, 1.0)
	var core: MeshInstance3D = s.core
	var halo: MeshInstance3D = s.halo
	core.material_override = s.core_on if mastered else s.core_idle
	halo.material_override = s.halo_on if mastered else s.halo_idle
	var light: OmniLight3D = s.light
	light.light_energy = 1.9 if mastered else 0.55
	s.spin_speed = 1.25 if mastered else 0.48
	var loop: Label3D = s.loop_label
	loop.visible = mastered

func mark_orbs_collected(ids: Array) -> void:
	for id in ids:
		var orb = orbs_by_id.get(str(id))
		if orb != null and not orb.collected:
			orb.collected = true
			var node: Node3D = orb.node
			if node != null and is_instance_valid(node):
				node.visible = false
				node.queue_free()

func mark_dragon_balls_collected(ids: Array) -> void:
	for id in ids:
		var db = dragon_balls_by_id.get(str(id))
		if db != null and not db.collected:
			db.collected = true
			var node: Node3D = db.node
			if node != null and is_instance_valid(node):
				node.visible = false
				node.queue_free()

func uncollected_dragon_ball_positions() -> Array:
	var out: Array = []
	for db in dragon_balls:
		if not db.collected:
			out.append({"id": db.id, "stars": db.stars, "pos": Vector2(db.pos.x, db.pos.z)})
	return out

func damage_enemies_in_sphere(center: Vector3, radius: float, dmg: int) -> int:
	return entities.damage_in_sphere(center, radius, dmg) if entities != null else 0

func damage_enemies_in_beam(origin: Vector3, dir: Vector3, length: float, radius: float, dmg: int) -> int:
	return entities.damage_in_beam(origin, dir, length, radius, dmg) if entities != null else 0

func summon_shenron() -> void:
	_set_shenron_sky(true)
	if entities != null and hero != null:
		entities.summon_shenron(hero.global_position, hero.rotation.y)
	if camera_rig != null:
		camera_rig.add_shake(0.9)

func dismiss_shenron() -> void:
	if entities != null:
		entities.dismiss_shenron()
	_set_shenron_sky(false)

func respawn_dragon_balls() -> void:
	var old_root := get_node_or_null("DragonBalls")
	if old_root != null:
		old_root.queue_free()
	dragon_balls.clear()
	dragon_balls_by_id.clear()
	_build_dragon_balls()

func _set_shenron_sky(active: bool) -> void:
	if not active:
		set_time_of_day(_time_of_day)
		return
	if sky_mat == null or sun == null or world_env == null:
		return
	var env := world_env.environment
	sky_mat.sky_top_color = Color("041410")
	sky_mat.sky_horizon_color = Color("164830")
	sky_mat.ground_bottom_color = Color("092218")
	sky_mat.ground_horizon_color = Color("143828")
	sun.light_color = Color("88ffaa")
	sun.light_energy = 0.48
	fill_light.light_color = Color("ffd866")
	fill_light.light_energy = 0.22
	env.ambient_light_energy = 0.22
	env.fog_light_color = Color("183c28")
	env.tonemap_exposure = 0.72

func play_shenron_celebration() -> void:
	summon_shenron()

func request_move_at(screen_pos: Vector2) -> void:
	if hero == null or camera_rig == null or not hero.input_enabled:
		return
	var cam := camera_rig.camera
	if cam == null:
		return
	var origin := cam.project_ray_origin(screen_pos)
	var direction := cam.project_ray_normal(screen_pos)
	if direction.y > -0.02:
		return
	var p: Vector3 = origin + direction * ((WorldLayout.ground_height(origin.x, origin.z) - origin.y) / direction.y)
	for _i in 4:
		var gy := WorldLayout.ground_height(p.x, p.z)
		var t := (gy - origin.y) / direction.y
		if t <= 0.0:
			break
		p = origin + direction * t
	var here := Vector2(hero.position.x, hero.position.z)
	var target := Vector2(p.x, p.z)
	var delta := target - here
	if delta.length() > 70.0:
		target = here + delta.normalized() * 70.0
	if delta.length() < 0.6:
		return
	var settled := WorldLayout._settle(target, Hero.HERO_RADIUS, circles, rects)
	if settled.x == INF or not _path_clear(here, settled, Hero.HERO_RADIUS):
		var found := false
		for f in [0.8, 0.6, 0.4, 0.22]:
			var cand := here.lerp(target, f)
			var s2 := WorldLayout._settle(cand, Hero.HERO_RADIUS, circles, rects)
			if s2.x != INF and _path_clear(here, s2, Hero.HERO_RADIUS):
				settled = s2
				found = true
				break
		if not found:
			hero.clear_click_target()
			return
	hero.set_click_target(settled)

func _path_clear(a: Vector2, b: Vector2, radius: float) -> bool:
	var dist := a.distance_to(b)
	if dist < 0.01:
		return true
	var steps := int(ceil(dist / 1.1))
	for i in range(1, steps + 1):
		var p := a.lerp(b, float(i) / float(steps))
		if not WorldLayout.can_stand(p.x, p.y, radius, circles, rects):
			return false
	return true

# ---------------------------------------------------------------------------
# Frame update
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	_update_orbs(delta)
	_update_dragon_balls(delta)
	_update_stations(delta)
	_update_clouds(delta)
	_update_ambient_life(delta)
	_update_landmarks(delta)
	_update_marker(delta)
	_update_footstep_dust(delta)
	if hero != null:
		_check_zone_and_station()

func _update_orbs(delta: float) -> void:
	var hp := hero.global_position if hero != null else Vector3(9999, 0, 9999)
	for orb in orbs:
		if orb.collected:
			continue
		var node: Node3D = orb.node
		if node == null or not is_instance_valid(node):
			continue
		var base: Vector3 = orb.pos
		node.position = Vector3(base.x, base.y + sin(_t * 2.2 + float(orb.phase)) * 0.18, base.z)
		node.rotation.y += delta * 1.9
		var pulse := 1.0 + 0.07 * sin(_t * 4.2 + float(orb.phase))
		node.scale = Vector3(pulse, pulse, pulse)
		var dx := hp.x - base.x
		var dz := hp.z - base.z
		if dx * dx + dz * dz < 1.65 * 1.65 and absf(hp.y + 1.0 - base.y) < 2.6:
			_collect_orb(orb, false)

func _update_dragon_balls(delta: float) -> void:
	var hp := hero.global_position if hero != null else Vector3(9999, 0, 9999)
	for db in dragon_balls:
		if db.collected:
			continue
		var node: Node3D = db.node
		if node == null or not is_instance_valid(node):
			continue
		var base: Vector3 = db.pos
		node.position = Vector3(base.x, base.y + sin(_t * 2.0 + float(db.phase)) * 0.24, base.z)
		node.rotation.y += delta * 1.15
		var dx := hp.x - base.x
		var dz := hp.z - base.z
		if dx * dx + dz * dz < 2.2 * 2.2 and absf(hp.y + 1.0 - base.y) < 3.2:
			_collect_dragon_ball(db)

func _collect_orb(orb: Dictionary, pulled: bool) -> void:
	if orb.collected:
		return
	orb.collected = true
	var node: Node3D = orb.node
	var zone_id: String = orb.zone
	if node != null and is_instance_valid(node):
		var tw := node.create_tween()
		tw.set_parallel(true)
		if pulled and hero != null:
			tw.tween_property(node, "global_position", hero.global_position + Vector3(0, 1.4, 0), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		else:
			tw.tween_property(node, "position", node.position + Vector3(0, 0.9, 0), 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(node, "scale", Vector3(0.05, 0.05, 0.05), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(node.queue_free)
	orb.node = null
	orb_collected.emit(str(orb.id), zone_id, orb.pos)

func _collect_dragon_ball(db: Dictionary) -> void:
	if db.collected:
		return
	db.collected = true
	var node: Node3D = db.node
	if node != null and is_instance_valid(node):
		var tw := node.create_tween()
		tw.set_parallel(true)
		tw.tween_property(node, "position", node.position + Vector3(0, 2.2, 0), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(node, "scale", Vector3(1.8, 1.8, 1.8), 0.25)
		tw.tween_property(node, "scale", Vector3(0.02, 0.02, 0.02), 0.25).set_delay(0.22)
		tw.chain().tween_callback(node.queue_free)
	db.node = null
	dragon_ball_collected.emit(str(db.id), int(db.stars), db.pos)

func _on_hero_burst(where: Vector3) -> void:
	for orb in orbs:
		if orb.collected:
			continue
		var p: Vector3 = orb.pos
		var d := Vector3(p.x - where.x, 0.0, p.z - where.z).length()
		if d <= 12.0 and absf(p.y - (where.y + 1.2)) < 8.5:
			_collect_orb(orb, true)
	# Spin nearby dojo training dummies!
	for d_name in ["Dummy0", "Dummy1"]:
		var dummy := get_node_or_null("Landmarks/Landmark_dojo/" + d_name) as Node3D
		if dummy != null and dummy.global_position.distance_to(where) < 22.0:
			_dummy_spins[d_name] = 14.0
	_spawn_burst_ring(where)

func _spawn_burst_ring(center: Vector3) -> void:
	if hero != null and hero.reduce_motion:
		return
	var ring := Node3D.new()
	ring.name = "BurstRing"
	add_child(ring)
	ring.position = Vector3(center.x, WorldLayout.ground_height(center.x, center.z) + 0.18, center.z)
	var form := GokuForms.by_id(hero.current_form) if hero != null else GokuForms.by_id("base")
	var mat := MeshKit.glow(form.aura_outer, 1.8, 0.62, true)
	MeshKit.no_shadow(MeshKit.torus(ring, 0.55, 0.80, Vector3.ZERO, mat, Vector3.ZERO, 28, 5))
	var mat2 := MeshKit.glow(form.aura_inner, 1.5, 0.45, true)
	MeshKit.no_shadow(MeshKit.torus(ring, 0.34, 0.50, Vector3(0, 0.04, 0), mat2, Vector3.ZERO, 24, 5))
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(8.5, 1.0, 8.5), 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(ring.queue_free)

func _update_footstep_dust(delta: float) -> void:
	if hero == null or hero.reduce_motion or not hero.grounded or hero.horizontal_velocity.length() < 4.5:
		return
	_step_dust_timer -= delta
	if _step_dust_timer > 0.0:
		return
	_step_dust_timer = 0.14 if hero.dash_active else 0.24
	var puff := MeshKit.no_shadow(MeshKit.sphere(self, 0.20, hero.global_position + Vector3(0, 0.14, 0), MeshKit.mat(Color("f4ecd8"), 0.9, 0.0, Color.BLACK, 0.0, false, 0.55), Vector3.ONE, 8, 5))
	var tw := puff.create_tween()
	tw.set_parallel(true)
	tw.tween_property(puff, "scale", Vector3(2.4, 1.3, 2.4), 0.36)
	tw.tween_property(puff, "position:y", puff.position.y + 0.55, 0.36)
	tw.chain().tween_callback(puff.queue_free)

func _update_stations(delta: float) -> void:
	for zone_id in stations:
		var s: Dictionary = stations[zone_id]
		var spin: Node3D = s.spin
		if spin != null and is_instance_valid(spin):
			spin.rotation.y += delta * float(s.spin_speed)
			spin.position.y = float(s.spin_base) + sin(_t * 2.2 + float(s.phase)) * 0.1
		var light: OmniLight3D = s.light
		if light != null:
			var boost := 1.0 + 0.18 * sin(_t * 3.0 + float(s.phase))
			light.light_energy = (1.9 if s.mastered else 0.55) * boost
		var halo: MeshInstance3D = s.halo
		if halo != null:
			halo.rotation.y += delta * 0.5
		var prompt: Label3D = s.prompt
		if prompt != null:
			var show: bool = _near_station == str(zone_id) and hero != null and hero.input_enabled
			prompt.visible = show
			if show:
				prompt.position.y = 4.0 + sin(_t * 3.2) * 0.1

func _update_landmarks(delta: float) -> void:
	# Rotate Big Ben clock hands
	for h_hand in get_tree().get_nodes_in_group("clock_hand_hour"):
		(h_hand as Node3D).rotation.z -= delta * 0.025
	for m_hand in get_tree().get_nodes_in_group("clock_hand_minute"):
		(m_hand as Node3D).rotation.z -= delta * 0.30
	# Gently sway Chinese bridge lanterns
	var li := 0
	for ln in get_tree().get_nodes_in_group("sway_lantern"):
		(ln as Node3D).rotation.z = sin(_t * 1.9 + float(li) * 0.9) * 0.08
		li += 1
	# Twinkle Eiffel fairy lights
	for fl in get_tree().get_nodes_in_group("fairy_lights"):
		var s := 0.9 + 0.22 * sin(_t * 3.8)
		(fl as Node3D).scale = Vector3(1.0, 1.0, 1.0) * (1.0 if s > 0.92 else 0.95)
	# Pulse Eiffel fountain spray
	for sp in get_tree().get_nodes_in_group("fountain_spray"):
		(sp as Node3D).scale.y = 0.88 + 0.18 * sin(_t * 6.0)
		(sp as Node3D).rotation.y += delta * 0.8
	# Spin hit Dojo training dummies
	for d_name in ["Dummy0", "Dummy1"]:
		var vel := float(_dummy_spins.get(d_name, 0.0))
		if vel > 0.05:
			var dummy := get_node_or_null("Landmarks/Landmark_dojo/" + d_name) as Node3D
			if dummy != null:
				dummy.rotation.y += vel * delta
			_dummy_spins[d_name] = maxf(0.0, vel - delta * 6.5)

func _update_clouds(delta: float) -> void:
	for c in clouds:
		var node: Node3D = c.node
		node.position.x += float(c.speed) * delta
		if node.position.x > 480.0:
			node.position.x = -480.0

func _update_ambient_life(delta: float) -> void:
	for b in birds:
		b.angle += float(b.speed) * delta
		var r: float = float(b.radius)
		var y: float = float(b.height) + sin(_t * 1.5 + float(b.angle)) * 1.4
		var nx := cos(b.angle) * r
		var nz := sin(b.angle) * r
		var node: Node3D = b.node
		node.position = Vector3(nx, y, nz)
		node.rotation.y = -b.angle
		var flap := sin(_t * 8.5 + float(b.phase)) * 0.45
		(b.wing_l as Node3D).rotation.z = flap
		(b.wing_r as Node3D).rotation.z = -flap

	for bf in butterflies:
		bf.angle += float(bf.speed) * delta
		var center: Vector3 = bf.center
		var node2: Node3D = bf.node
		node2.position = center + Vector3(cos(bf.angle) * float(bf.rad), sin(_t * 3.0 + float(bf.phase)) * 0.45, sin(bf.angle * 1.3) * float(bf.rad))
		node2.rotation.y = -bf.angle + PI * 0.5
		var wf := sin(_t * 14.0 + float(bf.phase)) * 0.65
		(bf.wing_l as Node3D).rotation.z = wf
		(bf.wing_r as Node3D).rotation.z = -wf

func _update_marker(delta: float) -> void:
	if _marker == null:
		return
	var show := hero != null and hero.click_active and hero.input_enabled
	_marker.visible = show
	if show:
		var tgt: Vector2 = hero.click_target
		_marker.position = Vector3(tgt.x, WorldLayout.ground_height(tgt.x, tgt.y) + 0.12, tgt.y)
		var s := 1.0 + 0.08 * sin(_t * 6.5)
		_marker.scale = Vector3(s, 1.0, s)
		_marker.rotation.y += delta * 1.8

func _check_zone_and_station() -> void:
	var z := WorldLayout.zone_at(hero.position.x, hero.position.z)
	var zid := str(z.get("id", ""))
	if zid != _current_zone:
		_current_zone = zid
		zone_changed.emit(zid)
	var near := ""
	for zone_id in stations:
		var s: Dictionary = stations[zone_id]
		var p: Vector3 = s.pos
		var dx := hero.position.x - p.x
		var dz := hero.position.z - p.z
		if dx * dx + dz * dz <= STATION_PROMPT_RADIUS * STATION_PROMPT_RADIUS:
			near = zone_id
			break
	if near != _near_station:
		_near_station = near
		near_station_changed.emit(near)

# ---------------------------------------------------------------------------
# Environment, sky, sun
# ---------------------------------------------------------------------------

func _build_environment() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("2478e8")
	sky_mat.sky_horizon_color = Color("c8ecff")
	sky_mat.sky_curve = 0.14
	sky_mat.ground_bottom_color = Color("5a946a")
	sky_mat.ground_horizon_color = Color("c8ecff")
	sky_mat.sun_angle_max = 26.0
	sky_mat.sun_curve = 0.12
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.24
	env.ambient_light_sky_contribution = 0.80
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.68
	env.fog_enabled = true
	env.fog_light_color = Color("bfe2ff")
	env.fog_light_energy = 0.65
	env.fog_density = 0.00062
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.06
	env.glow_enabled = true
	env.glow_intensity = 0.18
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.65
	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52.0, -38.0, 0.0)
	sun.light_color = Color("fff2d6")
	sun.light_energy = 0.72
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 135.0
	sun.directional_shadow_fade_start = 0.82
	sun.shadow_blur = 1.3
	add_child(sun)

	fill_light = DirectionalLight3D.new()
	fill_light.name = "SkyFill"
	fill_light.rotation_degrees = Vector3(-28.0, 142.0, 0.0)
	fill_light.light_color = Color("b0d6ff")
	fill_light.light_energy = 0.12
	fill_light.shadow_enabled = false
	add_child(fill_light)

# ---------------------------------------------------------------------------
# Terrain (Stylized Cel-Shaded Shader)
# ---------------------------------------------------------------------------

func _terrain_color(x: float, z: float, h: float) -> Color:
	var n1 := 0.5 + 0.5 * sin(x * 0.07 + sin(z * 0.05) * 1.7)
	var n2 := 0.5 + 0.5 * sin(z * 0.09 + 1.3 + sin(x * 0.06) * 1.1)
	var col := Color("5cb844").lerp(Color("45a03a"), n1).lerp(Color("82cc52"), n2 * 0.48)
	var p := Vector2(x, z)
	for zone in WorldLayout.ZONES:
		var center: Vector2 = zone.center
		var flat_r: float = zone.flat
		var outer := flat_r * 1.25
		var d := p.distance_to(center)
		if d < outer:
			var m := 1.0 - smoothstep(flat_r * 0.86, outer, d)
			var tint := Color("c49a60")
			match str(zone.id):
				"dojo":
					tint = Color("d4aa6e")
					m *= 0.86
				"pyramids":
					tint = Color("f0c46a")
					m *= 0.96
				"bridge":
					tint = Color("66c468")
					m *= 0.58
				"clock":
					tint = Color("a8b882")
					m *= 0.72
				"tower":
					tint = Color("86ce5e")
					m *= 0.78
				"colosseum":
					tint = Color("d8a468")
					m *= 0.82
				"taj_mahal":
					tint = Color("9cd688")
					m *= 0.76
				"kame_house":
					tint = Color("f4dc98")
					m *= 0.96
				"capsule_city":
					tint = Color("9ec8d8")
					m *= 0.72
			col = col.lerp(tint, m)
	var q := WorldLayout.lake_q(x, z)
	if q < 1.4:
		var shore := 1.0 - smoothstep(0.98, 1.4, q)
		col = col.lerp(Color("e6d498"), shore)
	if h < 2.5:
		col = col.lerp(Color("f0dca0"), smoothstep(2.5, 1.5, h))
	var speck := 0.94 + 0.06 * sin(x * 1.7) * cos(z * 1.9)
	var out := Color(col.r * speck, col.g * speck, col.b * speck, 1.0)
	out = out.srgb_to_linear()
	out.a = 1.0
	return out

func _build_terrain() -> void:
	var size := 1240.0
	var step := 8.0
	var n := int(size / step)
	var half := size * 0.5
	var count := n + 1
	var heights := PackedFloat32Array()
	heights.resize(count * count)
	for iz in range(count):
		var z := -half + float(iz) * step
		for ix in range(count):
			var x := -half + float(ix) * step
			heights[iz * count + ix] = WorldLayout.terrain_height(x, z)

	var normals := PackedVector3Array()
	normals.resize(count * count)
	for iz in range(count):
		for ix in range(count):
			var hl := heights[iz * count + max(ix - 1, 0)]
			var hr := heights[iz * count + min(ix + 1, n)]
			var hd := heights[max(iz - 1, 0) * count + ix]
			var hu := heights[min(iz + 1, n) * count + ix]
			normals[iz * count + ix] = Vector3(hl - hr, 2.0 * step, hd - hu).normalized()

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz in range(count):
		var z := -half + float(iz) * step
		for ix in range(count):
			var x := -half + float(ix) * step
			var idx := iz * count + ix
			st.set_normal(normals[idx])
			st.set_color(_terrain_color(x, z, heights[idx]))
			st.add_vertex(Vector3(x, heights[idx], z))
	for iz in range(n):
		for ix in range(n):
			var a := iz * count + ix
			var b := iz * count + ix + 1
			var c := (iz + 1) * count + ix + 1
			var d := (iz + 1) * count + ix
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(a)
			st.add_index(c)
			st.add_index(d)
	st.index()
	var mesh := st.commit()
	terrain_mi = MeshInstance3D.new()
	terrain_mi.name = "Terrain"
	terrain_mi.mesh = mesh
	terrain_mi.material_override = ShadersKit.terrain_material()
	add_child(terrain_mi)

# ---------------------------------------------------------------------------
# Water (Animated Caustic Anime Water)
# ---------------------------------------------------------------------------

func _build_water() -> void:
	var sea_mesh := PlaneMesh.new()
	sea_mesh.size = Vector2(2800.0, 2800.0)
	sea_mesh.subdivide_width = 48
	sea_mesh.subdivide_depth = 48
	var sea := MeshInstance3D.new()
	sea.name = "Sea"
	sea.mesh = sea_mesh
	sea.position = Vector3(0.0, WorldLayout.WATER_Y, 0.0)
	sea.material_override = ShadersKit.water_material(Color("24b0e2"), Color("0a4b90"), Color("f0fcff"), 1.0, 0.34, 0.11)
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)

	var lake := MeshInstance3D.new()
	lake.name = "Lake"
	lake.mesh = _ellipse_water_mesh(WorldLayout.LAKE_RX * 1.12, WorldLayout.LAKE_RZ * 1.12)
	lake.position = Vector3(WorldLayout.BRIDGE_CENTER.x, WorldLayout.LAKE_WATER_Y, WorldLayout.BRIDGE_CENTER.y)
	lake.material_override = ShadersKit.water_material(Color("3cd0e8"), Color("0d72a0"), Color("f4ffff"), 0.88, 0.24, 0.20)
	lake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lake)

func _ellipse_water_mesh(rx: float, rz: float, segments: int = 56) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(segments):
		var a0 := TAU * float(i) / float(segments)
		var a1 := TAU * float(i + 1) / float(segments)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3.ZERO)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(cos(a1) * rx, 0.0, sin(a1) * rz))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(cos(a0) * rx, 0.0, sin(a0) * rz))
	return st.commit()

# ---------------------------------------------------------------------------
# Clouds
# ---------------------------------------------------------------------------

func _build_clouds() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var mat := MeshKit.mat(Color("ffffff"), 1.0, 0.0, Color("d8ecff"), 0.26, true)
	var puff_mesh := SphereMesh.new()
	puff_mesh.radius = 1.0
	puff_mesh.height = 2.0
	puff_mesh.radial_segments = 12
	puff_mesh.rings = 6
	var offsets := [Vector3(-1.15, 0.0, 0.1), Vector3(0.0, 0.35, 0.0), Vector3(1.2, -0.05, 0.15), Vector3(0.35, 0.1, -0.75), Vector3(-0.55, 0.05, 0.65)]
	var radii := [0.95, 1.35, 0.9, 0.8, 0.78]
	for i in range(15):
		var cloud := Node3D.new()
		cloud.name = "Cloud%02d" % i
		add_child(cloud)
		var ang := rng.randf() * TAU
		var rad := rng.randf_range(55.0, 460.0)
		cloud.position = Vector3(cos(ang) * rad, rng.randf_range(62.0, 98.0), sin(ang) * rad)
		var s := rng.randf_range(7.0, 14.5)
		for k in range(offsets.size()):
			var puff := MeshInstance3D.new()
			puff.mesh = puff_mesh
			puff.material_override = mat
			puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var off: Vector3 = offsets[k]
			var r: float = radii[k]
			puff.position = Vector3(off.x, off.y, off.z) * s
			puff.scale = Vector3(r * s * 1.45, r * s * 0.52, r * s * 1.0)
			cloud.add_child(puff)
		clouds.append({"node": cloud, "speed": rng.randf_range(1.1, 2.8)})

# ---------------------------------------------------------------------------
# Trails + floating Ki beads
# ---------------------------------------------------------------------------

func _dist_to_polyline(p: Vector2, pts: Array) -> float:
	var best := 1e9
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ab := b - a
		var l2 := ab.length_squared()
		if l2 < 0.0001:
			best = minf(best, p.distance_to(a))
			continue
		var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best

func _build_trails() -> void:
	var trail_root := Node3D.new()
	trail_root.name = "Trails"
	add_child(trail_root)
	var ribbon_mat := MeshKit.mat(Color.WHITE, 0.9, 0.0, Color.BLACK, 0.0, false, 1.0, false, true, true)
	var bead_transforms: Array = []
	for zone in WorldLayout.ZONES:
		var zone_id: String = str(zone.id)
		if not WorldLayout.TRAILS.has(zone_id):
			continue
		var src: Array = WorldLayout.TRAILS[zone_id]
		var pts: Array = []
		for i in range(src.size() - 1):
			var a: Vector2 = src[i]
			var b: Vector2 = src[i + 1]
			var seg := b - a
			var length := seg.length()
			if length < 0.5:
				continue
			var dir := seg / length
			var steps := int(ceil(length / 2.4))
			for k in range(steps):
				pts.append(a + dir * (length * float(k) / float(steps)))
			var bead_steps := int(floor(length / 6.0))
			for k in range(1, bead_steps):
				var bp := a + dir * (6.0 * float(k))
				var gy := WorldLayout.ground_height(bp.x, bp.y)
				bead_transforms.append(Transform3D(Basis.IDENTITY, Vector3(bp.x, gy + 0.6, bp.y)))
		pts.append(src[src.size() - 1])

		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var color: Color = (zone.color as Color).lightened(0.35).srgb_to_linear()
		color.a = 1.0
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		var have_prev := false
		for i in range(pts.size()):
			var p: Vector2 = pts[i]
			if WorldLayout.on_bridge(p.x, p.y):
				have_prev = false
				continue
			var p_prev: Vector2 = pts[maxi(i - 1, 0)]
			var p_next: Vector2 = pts[mini(i + 1, pts.size() - 1)]
			var dir2 := p_next - p_prev
			if dir2.length() < 0.001:
				dir2 = Vector2(0.0, 1.0)
			dir2 = dir2.normalized()
			var nrm := Vector2(-dir2.y, dir2.x) * 1.5
			var l2 := p + nrm
			var r2 := p - nrm
			var l3 := Vector3(l2.x, WorldLayout.terrain_height(l2.x, l2.y) + 0.14, l2.y)
			var r3 := Vector3(r2.x, WorldLayout.terrain_height(r2.x, r2.y) + 0.14, r2.y)
			if have_prev:
				for v in [prev_l, prev_r, r3, prev_l, r3, l3]:
					st.set_color(color)
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
			prev_l = l3
			prev_r = r3
			have_prev = true
		var mesh := st.commit()
		if mesh != null and mesh.get_surface_count() > 0:
			var mi := MeshInstance3D.new()
			mi.name = "Trail_" + zone_id
			mi.mesh = mesh
			mi.material_override = ribbon_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			trail_root.add_child(mi)
	if bead_transforms.size() > 0:
		var bead_mesh := SphereMesh.new()
		bead_mesh.radius = 0.22
		bead_mesh.height = 0.44
		bead_mesh.radial_segments = 10
		bead_mesh.rings = 5
		var bead_mat := MeshKit.mat(Color("ffd95e"), 0.25, 0.15, Color("ffb300"), 1.35)
		MeshKit.multimesh(trail_root, bead_mesh, bead_mat, bead_transforms, "TrailBeads", false)

# ---------------------------------------------------------------------------
# Biome Trees (Cherry Blossoms, Pines, Palms), Rocks, Bushes & Grass
# ---------------------------------------------------------------------------

func _build_props() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 987654321
	var base_circles: Array = WorldLayout.blockers()
	var base_rects: Array = WorldLayout.rects()
	var spots: Array = WorldLayout.orb_spots()
	var trails: Dictionary = WorldLayout.TRAILS
	var start2 := WorldLayout.HERO_START

	var pine_trunks: Array = []
	var pine_low: Array = []
	var pine_high: Array = []
	var round_trunks: Array = []
	var round_main: Array = []
	var round_top: Array = []
	var sakura_trunks: Array = []
	var sakura_main: Array = []
	var sakura_top: Array = []
	var trees := 0
	var attempts := 0
	while trees < 175 and attempts < 6800:
		attempts += 1
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * 345.0
		var x := cos(ang) * rad
		var z := sin(ang) * rad
		var p2 := Vector2(x, z)
		if p2.distance_to(start2) < 10.0:
			continue
		var h := WorldLayout.terrain_height(x, z)
		if h < 2.3 or WorldLayout.lake_q(x, z) < 1.5:
			continue
		if not WorldLayout.can_stand(x, z, 5.2, base_circles, base_rects):
			continue
		var bad := false
		for zone in WorldLayout.ZONES:
			if p2.distance_to(zone.center) < float(TREE_KEEP_OUT[zone.id]):
				bad = true
				break
		if bad:
			continue
		for s in spots:
			if p2.distance_to(s) < 3.2:
				bad = true
				break
		if bad:
			continue
		for zid in trails:
			if _dist_to_polyline(p2, trails[zid]) < 5.2:
				bad = true
				break
		if bad:
			continue
		trees += 1
		extra_blockers.append(Vector3(x, z, 0.62))
		var sf := rng.randf_range(0.85, 1.42)
		var sy := sf * rng.randf_range(0.92, 1.18)
		var rot := rng.randf() * TAU
		var basis := Basis(Vector3.UP, rot).scaled(Vector3(sf, sy, sf))
		var near_dojo_or_bridge := p2.distance_to(Vector2(0, 0)) < 95.0 or p2.distance_to(WorldLayout.BRIDGE_CENTER) < 105.0
		if near_dojo_or_bridge and rng.randf() < 0.42:
			sakura_trunks.append(Transform3D(basis, Vector3(x, h + 1.25 * sy, z)))
			sakura_main.append(Transform3D(basis, Vector3(x, h + 3.65 * sy, z)))
			sakura_top.append(Transform3D(basis, Vector3(x + 0.35 * sf, h + 4.8 * sy, z + 0.2 * sf)))
		elif rng.randf() < 0.56:
			pine_trunks.append(Transform3D(basis, Vector3(x, h + 1.7 * sy, z)))
			pine_low.append(Transform3D(basis, Vector3(x, h + 4.25 * sy, z)))
			pine_high.append(Transform3D(basis, Vector3(x, h + 6.25 * sy, z)))
		else:
			round_trunks.append(Transform3D(basis, Vector3(x, h + 1.25 * sy, z)))
			round_main.append(Transform3D(basis, Vector3(x, h + 3.55 * sy, z)))
			round_top.append(Transform3D(basis, Vector3(x + 0.35 * sf, h + 4.7 * sy, z + 0.2 * sf)))

	var prop_root := Node3D.new()
	prop_root.name = "Props"
	add_child(prop_root)

	var trunk_mat := MeshKit.toon(Color("724c2e"), Color("c8986c"), 0.14)
	var pine_mat := ShadersKit.foliage_material(Color("287d48"), Color("50b868"), 0.10)
	var round_mat := ShadersKit.foliage_material(Color("4ba846"), Color("8ee060"), 0.12)
	var sakura_mat := ShadersKit.foliage_material(Color("ff94bc"), Color("ffd4e8"), 0.14)
	if pine_trunks.size() + round_trunks.size() + sakura_trunks.size() > 0:
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.24
		trunk_mesh.bottom_radius = 0.36
		trunk_mesh.height = 3.4
		trunk_mesh.radial_segments = 8
		trunk_mesh.rings = 1
		MeshKit.multimesh(prop_root, trunk_mesh, trunk_mat, pine_trunks + round_trunks + sakura_trunks, "Trunks")
	if pine_low.size() > 0:
		var low_mesh := CylinderMesh.new()
		low_mesh.top_radius = 0.02
		low_mesh.bottom_radius = 2.0
		low_mesh.height = 3.9
		low_mesh.radial_segments = 9
		MeshKit.multimesh(prop_root, low_mesh, pine_mat, pine_low, "PineLow")
		var high_mesh := CylinderMesh.new()
		high_mesh.top_radius = 0.02
		high_mesh.bottom_radius = 1.45
		high_mesh.height = 3.2
		high_mesh.radial_segments = 9
		MeshKit.multimesh(prop_root, high_mesh, pine_mat, pine_high, "PineHigh")
	var main_mesh := SphereMesh.new()
	main_mesh.radius = 1.85
	main_mesh.height = 3.7
	main_mesh.radial_segments = 12
	main_mesh.rings = 6
	var top_mesh := SphereMesh.new()
	top_mesh.radius = 1.2
	top_mesh.height = 2.4
	top_mesh.radial_segments = 10
	top_mesh.rings = 5
	if round_main.size() > 0:
		MeshKit.multimesh(prop_root, main_mesh, round_mat, round_main, "RoundMain")
		MeshKit.multimesh(prop_root, top_mesh, round_mat, round_top, "RoundTop")
	if sakura_main.size() > 0:
		MeshKit.multimesh(prop_root, main_mesh, sakura_mat, sakura_main, "SakuraMain")
		MeshKit.multimesh(prop_root, top_mesh, sakura_mat, sakura_top, "SakuraTop")

	# Desert palm trees around Pyramids oasis (lush wide curved green fronds!)
	var oasis_center := Vector2(-212.0 + 28.0, -200.0 + 20.0)
	var palm_mat := ShadersKit.foliage_material(Color("28883a"), Color("56c44e"), 0.08)
	for i in range(5):
		var pa := float(i) * TAU / 5.0 + 0.3
		var pp := oasis_center + Vector2(cos(pa) * 9.5, sin(pa) * 9.5)
		var ph := WorldLayout.ground_height(pp.x, pp.y)
		var palm := Node3D.new()
		palm.position = Vector3(pp.x, ph, pp.y)
		prop_root.add_child(palm)
		MeshKit.cyl(palm, 0.38, 0.22, 6.4, Vector3(0, 3.2, 0), trunk_mat, Vector3(0.08 * cos(pa), 0, 0.08 * sin(pa)), 8)
		for f in range(7):
			var fa := float(f) * TAU / 7.0
			var frond := MeshKit.box(palm, Vector3(1.15, 0.18, 3.8), Vector3(sin(fa) * 1.65, 6.25, cos(fa) * 1.65), palm_mat)
			frond.rotation = Vector3(-0.34, fa, 0.0)

	# Stylized rocks
	var rock_transforms: Array = []
	var rocks := 0
	var rattempts := 0
	while rocks < 95 and rattempts < 3000:
		rattempts += 1
		var ang2 := rng.randf() * TAU
		var rad2 := sqrt(rng.randf()) * 330.0
		var rx := cos(ang2) * rad2
		var rz := sin(ang2) * rad2
		var rp := Vector2(rx, rz)
		var rh := WorldLayout.terrain_height(rx, rz)
		if rh < 2.4 or WorldLayout.lake_q(rx, rz) < 1.35:
			continue
		if not WorldLayout.can_stand(rx, rz, 2.6, base_circles, base_rects):
			continue
		var rbad := false
		for zone in WorldLayout.ZONES:
			if rp.distance_to(zone.center) < float(zone.flat) * 0.95:
				rbad = true
				break
		if rbad:
			continue
		for s2 in spots:
			if rp.distance_to(s2) < 2.4:
				rbad = true
				break
		if rbad:
			continue
		for zid2 in trails:
			if _dist_to_polyline(rp, trails[zid2]) < 3.4:
				rbad = true
				break
		if rbad:
			continue
		rocks += 1
		var rs := rng.randf_range(0.3, 1.25)
		var rbasis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(rs * rng.randf_range(0.85, 1.25), rs * rng.randf_range(0.45, 0.8), rs * rng.randf_range(0.85, 1.25)))
		rock_transforms.append(Transform3D(rbasis, Vector3(rx, rh + rs * 0.22, rz)))
		if rs > 0.95:
			extra_blockers.append(Vector3(rx, rz, rs * 0.85))
	if rock_transforms.size() > 0:
		var rock_mesh := SphereMesh.new()
		rock_mesh.radius = 1.0
		rock_mesh.height = 2.0
		rock_mesh.radial_segments = 9
		rock_mesh.rings = 5
		MeshKit.multimesh(prop_root, rock_mesh, MeshKit.toon(Color("9aa2aa"), Color("e0ecff"), 0.14), rock_transforms, "Rocks")

	# Swaying bushes & meadow wildflowers
	var bush_transforms: Array = []
	var grass_transforms: Array = []
	var bushes := 0
	var battempts := 0
	while bushes < 150 and battempts < 2800:
		battempts += 1
		var ang3 := rng.randf() * TAU
		var rad3 := sqrt(rng.randf()) * 335.0
		var bx := cos(ang3) * rad3
		var bz := sin(ang3) * rad3
		var bp := Vector2(bx, bz)
		var bh := WorldLayout.terrain_height(bx, bz)
		if bh < 2.2 or WorldLayout.lake_q(bx, bz) < 1.3:
			continue
		if not WorldLayout.can_stand(bx, bz, 2.2, base_circles, base_rects):
			continue
		var bbad := false
		for zone in WorldLayout.ZONES:
			if bp.distance_to(zone.center) < float(zone.flat) * 0.92:
				bbad = true
				break
		if bbad:
			continue
		for zid3 in trails:
			if _dist_to_polyline(bp, trails[zid3]) < 2.6:
				bbad = true
				break
		if bbad:
			continue
		bushes += 1
		var bs := rng.randf_range(0.5, 0.95)
		var bbasis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(bs * 1.25, bs * 0.7, bs * 1.1))
		bush_transforms.append(Transform3D(bbasis, Vector3(bx, bh + bs * 0.3, bz)))
	if bush_transforms.size() > 0:
		var bush_mesh := SphereMesh.new()
		bush_mesh.radius = 1.0
		bush_mesh.height = 2.0
		bush_mesh.radial_segments = 9
		bush_mesh.rings = 5
		MeshKit.multimesh(prop_root, bush_mesh, ShadersKit.foliage_material(Color("3b9448"), Color("74d05c"), 0.08), bush_transforms, "Bushes")

	# Swaying grass blades around central meadow
	for _gi in range(280):
		var ga := rng.randf() * TAU
		var gr := rng.randf_range(24.0, 260.0)
		var gx := cos(ga) * gr
		var gz := sin(ga) * gr
		var gh := WorldLayout.terrain_height(gx, gz)
		if gh < 2.6 or WorldLayout.lake_q(gx, gz) < 1.35:
			continue
		var g_scale := rng.randf_range(0.7, 1.45)
		grass_transforms.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(g_scale, g_scale, g_scale)), Vector3(gx, gh + 0.32 * g_scale, gz)))
	if grass_transforms.size() > 0:
		var blade := BoxMesh.new()
		blade.size = Vector3(0.22, 0.75, 0.12)
		MeshKit.multimesh(prop_root, blade, ShadersKit.foliage_material(Color("52b840"), Color("b2f060"), 0.22), grass_transforms, "GrassTufts", false)

	circles = base_circles.duplicate()
	circles.append_array(extra_blockers)
	rects = base_rects.duplicate()

# ---------------------------------------------------------------------------
# Ambient life (Circling Birds & Butterflies)
# ---------------------------------------------------------------------------

func _build_ambient_life() -> void:
	var life := Node3D.new()
	life.name = "AmbientLife"
	add_child(life)
	var bird_mat := MeshKit.toon(Color("f5f8ff"), Color("fff8dc"), 0.3)
	for i in range(10):
		var b := Node3D.new()
		life.add_child(b)
		MeshKit.no_shadow(MeshKit.box(b, Vector3(0.35, 0.22, 0.85), Vector3.ZERO, bird_mat))
		var wl := MeshKit.no_shadow(MeshKit.box(b, Vector3(1.25, 0.08, 0.45), Vector3(-0.68, 0.08, 0), bird_mat))
		var wr := MeshKit.no_shadow(MeshKit.box(b, Vector3(1.25, 0.08, 0.45), Vector3(0.68, 0.08, 0), bird_mat))
		birds.append({
			"node": b, "wing_l": wl, "wing_r": wr,
			"radius": randf_range(55.0, 210.0),
			"height": randf_range(28.0, 56.0),
			"angle": float(i) * TAU / 10.0,
			"speed": randf_range(0.08, 0.16),
			"phase": float(i) * 1.1,
		})

	var bf_colors := [Color("ffdd55"), Color("ff7eb6"), Color("66e0ff"), Color("ff9e4a")]
	for i in range(12):
		var bf := Node3D.new()
		life.add_child(bf)
		var bm := MeshKit.glow(bf_colors[i % bf_colors.size()], 0.85, 0.95)
		var wl2 := MeshKit.no_shadow(MeshKit.box(bf, Vector3(0.24, 0.03, 0.18), Vector3(-0.12, 0, 0), bm))
		var wr2 := MeshKit.no_shadow(MeshKit.box(bf, Vector3(0.24, 0.03, 0.18), Vector3(0.12, 0, 0), bm))
		var z: Dictionary = WorldLayout.ZONES[i % WorldLayout.ZONES.size()]
		var c: Vector2 = z.station
		var off := Vector2(cos(float(i) * 2.1) * 7.0, sin(float(i) * 2.1) * 7.0)
		var pos := Vector3(c.x + off.x, WorldLayout.ground_height(c.x + off.x, c.y + off.y) + 1.8, c.y + off.y)
		butterflies.append({
			"node": bf, "wing_l": wl2, "wing_r": wr2,
			"center": pos, "rad": randf_range(2.5, 5.5),
			"angle": float(i) * 0.8, "speed": randf_range(0.8, 1.4), "phase": float(i) * 1.4,
		})

# ---------------------------------------------------------------------------
# Landmarks
# ---------------------------------------------------------------------------

func _build_landmarks() -> void:
	var root := Node3D.new()
	root.name = "Landmarks"
	add_child(root)
	for zone in WorldLayout.ZONES:
		var center: Vector2 = zone.center
		var origin := Vector3(center.x, WorldLayout.ground_height(center.x, center.y), center.y)
		var node: Node3D = null
		match str(zone.id):
			"dojo":
				node = Landmarks.build_dojo(origin)
			"pyramids":
				node = Landmarks.build_pyramids(origin)
			"bridge":
				node = Landmarks.build_bridge(origin)
			"clock":
				node = Landmarks.build_clock(origin)
			"tower":
				node = Landmarks.build_tower(origin)
			"colosseum", "taj_mahal", "kame_house", "capsule_city":
				node = WorldLandmarksExtra.build_landmark(zone, origin)
		if node != null:
			node.name = "Landmark_" + str(zone.id)
			root.add_child(node)
			_limit_label_range(node, 96.0)

func _limit_label_range(node: Node, limit: float) -> void:
	for child in node.get_children():
		if child is Label3D:
			var label := child as Label3D
			label.visibility_range_end = limit
			label.visibility_range_end_margin = 14.0
			label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif child is Node3D:
			_limit_label_range(child, limit)

# ---------------------------------------------------------------------------
# Stations, beacons, prompts
# ---------------------------------------------------------------------------

func _build_stations() -> void:
	for zone in WorldLayout.ZONES:
		var zone_id: String = str(zone.id)
		var c: Color = zone.color
		var node := Landmarks.build_station(zone)
		node.position = WorldLayout.station_position(zone_id)
		node.rotation.y = WorldLayout.station_yaw(zone_id)
		add_child(node)

		var spin: Node3D = node.get_node_or_null("Spin")
		var spin_base: float = float(spin.get_meta("base_y", 2.3)) if spin != null else 2.3

		var icon := MeshKit.label3d(node, str(zone.icon), Vector3(0, 5.4, 0), 124, 0.011, c.lightened(0.35), true, true, Vector3.ZERO, 16, Color(0.05, 0.09, 0.18, 0.95), false, "Icon")
		icon.render_priority = 1
		icon.visibility_range_end = 135.0
		icon.visibility_range_end_margin = 20.0
		icon.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

		var beacon := Node3D.new()
		beacon.name = "Beacon"
		node.add_child(beacon)
		var core_idle := MeshKit.mat(c.lightened(0.22), 0.5, 0.0, c.lightened(0.22), 0.85, true, 0.28, true)
		var halo_idle := MeshKit.mat(c.lightened(0.32), 0.5, 0.0, c.lightened(0.32), 0.55, true, 0.06, true)
		var core_on := MeshKit.mat(c.lightened(0.48), 0.5, 0.0, c.lightened(0.48), 2.5, true, 0.68, true)
		var halo_on := MeshKit.mat(c.lightened(0.55), 0.5, 0.0, c.lightened(0.55), 1.05, true, 0.14, true)
		var core := MeshKit.no_shadow(MeshKit.cyl(beacon, 0.42, 0.12, 92.0, Vector3(0, 46.0, 0), core_idle, Vector3.ZERO, 10, "Core"))
		var halo := MeshKit.no_shadow(MeshKit.cyl(beacon, 1.15, 0.34, 92.0, Vector3(0, 46.0, 0), halo_idle, Vector3.ZERO, 12, "Halo"))

		var light := OmniLight3D.new()
		light.name = "StationLight"
		light.position = Vector3(0, 2.6, 0)
		light.light_color = c.lightened(0.2)
		light.light_energy = 0.55
		light.omni_range = 11.0
		light.omni_attenuation = 1.2
		node.add_child(light)

		var prompt := MeshKit.label3d(node, "E", Vector3(0, 4.0, 0), 96, 0.0085, Color("ffffff"), false, true, Vector3.ZERO, 18, Color("16223c"), true, "Prompt")
		prompt.visible = false
		prompt.visibility_range_end = 45.0

		var loop_label := MeshKit.label3d(node, "★", Vector3(0, 6.55, 0), 96, 0.0085, Color("ffe37a"), false, true, Vector3.ZERO, 16, Color("2a1d05"), false, "Mastered")
		loop_label.visible = false

		stations[zone_id] = {
			"node": node, "pos": node.position, "zone": zone,
			"spin": spin, "spin_base": spin_base, "spin_speed": 0.48,
			"phase": float(stations.size()) * 1.3,
			"beacon": beacon, "core": core, "halo": halo,
			"core_idle": core_idle, "halo_idle": halo_idle,
			"core_on": core_on, "halo_on": halo_on,
			"light": light, "prompt": prompt, "loop_label": loop_label,
			"mastered": false,
		}

# ---------------------------------------------------------------------------
# Ki Orbs & 7 Hidden Dragon Balls
# ---------------------------------------------------------------------------

func _build_orbs() -> void:
	var root := Node3D.new()
	root.name = "Orbs"
	add_child(root)
	var core_mat := MeshKit.toon(Color("ffe05c"), Color("ffffff"), 0.5, Color("ffbb00"), 1.65, 0.25, 0.18)
	var halo_mat := MeshKit.mat(Color("ffe9a8"), 0.4, 0.0, Color("ffcf5a"), 1.1, true, 0.22, true)
	var ring_mat := MeshKit.mat(Color("fff0b0"), 0.4, 0.0, Color("ffe08a"), 1.3, true, 0.65, true)
	var spots := WorldLayout.orb_spots()
	var idx := 0
	for s in spots:
		var p: Vector2 = s
		var zone_id: String = str(WorldLayout.zone_at(p.x, p.y).get("id", ""))
		if zone_id == "":
			zone_id = _nearest_zone_id(p)
		var pos := Vector3(p.x, WorldLayout.ground_height(p.x, p.y) + 1.3, p.y)
		var node := Node3D.new()
		node.name = "Orb%02d" % idx
		node.position = pos
		root.add_child(node)
		MeshKit.sphere(node, 0.32, Vector3.ZERO, core_mat, Vector3.ONE, 14, 7)
		MeshKit.no_shadow(MeshKit.sphere(node, 0.56, Vector3.ZERO, halo_mat, Vector3.ONE, 12, 6))
		MeshKit.no_shadow(MeshKit.torus(node, 0.42, 0.50, Vector3.ZERO, ring_mat, Vector3(1.15, 0.0, 0.4), 20, 5))
		var orb := {
			"id": "orb_%02d" % idx, "zone": zone_id, "pos": pos,
			"node": node, "phase": float(idx) * 0.73, "collected": false,
		}
		orbs.append(orb)
		orbs_by_id[orb.id] = orb
		idx += 1

func _build_dragon_balls() -> void:
	var root := Node3D.new()
	root.name = "DragonBalls"
	add_child(root)
	var shell_mat := MeshKit.mat(Color("ff9914"), 0.14, 0.25, Color("ff7a00"), 0.72, false, 0.88)
	var glow_mat := MeshKit.glow(Color("ffbe42"), 1.0, 0.14, true)
	var star_mat := MeshKit.glow(Color("e61c24"), 1.4, 1.0)
	var spots := WorldLayout.dragon_ball_spots()
	for i in range(spots.size()):
		var p: Vector2 = spots[i]
		var stars := i + 1
		var pos := Vector3(p.x, WorldLayout.ground_height(p.x, p.y) + 1.45, p.y)
		var node := Node3D.new()
		node.name = "DragonBall_%d" % stars
		node.position = pos
		root.add_child(node)
		# Outer glossy crystal sphere + compact ring aura (NO tall sky beacon; use Dragon Radar!)
		MeshKit.sphere(node, 0.58, Vector3.ZERO, shell_mat, Vector3.ONE, 18, 10)
		MeshKit.no_shadow(MeshKit.sphere(node, 0.86, Vector3.ZERO, glow_mat, Vector3.ONE, 14, 8))
		MeshKit.no_shadow(MeshKit.torus(node, 0.72, 0.82, Vector3.ZERO, MeshKit.glow(Color("ffe87a"), 1.6, 0.72, true), Vector3(0.4, 0.0, 0.25), 24, 5))
		# Inner red stars (1..7)
		for si in range(stars):
			var sa := float(si) * TAU / float(maxi(1, stars))
			var sr := 0.0 if (stars == 1 or (stars == 7 and si == 6)) else 0.22
			var sp := Vector3(cos(sa) * sr, sin(sa) * sr, 0.0)
			MeshKit.no_shadow(MeshKit.sphere(node, 0.11, sp, star_mat, Vector3.ONE, 8, 5))
		var db_id := "db_%d" % stars
		var db := {"id": db_id, "stars": stars, "pos": pos, "node": node, "phase": float(i) * 0.9, "collected": false}
		dragon_balls.append(db)
		dragon_balls_by_id[db_id] = db

func _nearest_zone_id(p: Vector2) -> String:
	var best := "dojo"
	var best_d := 1e9
	for zone in WorldLayout.ZONES:
		var d := p.distance_to(zone.center)
		if d < best_d:
			best_d = d
			best = str(zone.id)
	return best

# ---------------------------------------------------------------------------
# Marker, Goku, camera
# ---------------------------------------------------------------------------

func _build_marker() -> void:
	_marker = Node3D.new()
	_marker.name = "MoveMarker"
	add_child(_marker)
	var gold := MeshKit.glow(Color("ffe38a"), 1.8, 0.78, true)
	MeshKit.no_shadow(MeshKit.torus(_marker, 0.52, 0.66, Vector3.ZERO, gold, Vector3.ZERO, 26, 5))
	MeshKit.no_shadow(MeshKit.torus(_marker, 0.1, 0.2, Vector3(0, 0.02, 0), gold, Vector3.ZERO, 16, 5))
	for i in range(4):
		var ang := float(i) * PI * 0.5
		MeshKit.no_shadow(MeshKit.cone(_marker, 0.11, 0.3, Vector3(cos(ang) * 0.82, 0.0, sin(ang) * 0.82), gold, Vector3.ZERO, 6))
	_marker.visible = false

func _build_hero_and_camera() -> void:
	hero = Hero.new()
	hero.name = "Goku"
	add_child(hero)
	hero.world = self
	hero.burst_triggered.connect(_on_hero_burst)

	camera_rig = CameraRig.new()
	camera_rig.name = "CameraRig"
	add_child(camera_rig)
	camera_rig.world = self
	camera_rig.target = hero
	hero.camera_rig = camera_rig

	var start := Vector3(WorldLayout.HERO_START.x, WorldLayout.ground_height(WorldLayout.HERO_START.x, WorldLayout.HERO_START.y), WorldLayout.HERO_START.y)
	hero.teleport(start, 0.0)
	camera_rig.yaw = 0.0
	camera_rig.snap_to_target()

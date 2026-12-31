class_name HeroVfx
extends Node3D

# Encapsulates Goku's organic aura, wisps, pebbles, jagged lightning, Kamehameha beam,
# Quick Ki Blasts, Spirit Bomb (غينكي داما), and Instant Transmission afterimages.

const KI_BLAST_SPEED := 38.0
const KI_BLAST_LIFE := 1.65
const SPIRIT_CHARGE_TIME := 1.15
const SPIRIT_SPEED := 24.0
const SPIRIT_LIFE := 3.2

var hero: Node3D = null
var world = null

var aura: Node3D
var aura_inner_shell: MeshInstance3D
var aura_outer_shell: MeshInstance3D
var aura_ring: MeshInstance3D
var aura_ring_2: MeshInstance3D
var aura_light: OmniLight3D
var wisp_group: Node3D
var wisps: Array = []
var pebble_group: Node3D
var pebbles: Array = []
var lightning_group: Node3D
var lightning_bolts: Array = []
var lightning_timer := 0.0

var beam_node: Node3D
var beam_sphere: MeshInstance3D
var beam_core: MeshInstance3D
var beam_outer: MeshInstance3D
var beam_ring: MeshInstance3D
var beam_hit_accum := 0.0

var spirit_node: Node3D
var spirit_core: MeshInstance3D
var spirit_shell: MeshInstance3D
var spirit_active := false
var spirit_charging := false
var spirit_charge_t := 0.0
var spirit_thrown_pos := Vector3.ZERO
var spirit_thrown_dir := Vector3.FORWARD
var spirit_thrown_age := 0.0
var spirit_color_in := Color("e8fbff")
var spirit_color_out := Color("2caeff")

var ki_blasts: Array = []
var _blast_mat_core: StandardMaterial3D
var _blast_mat_outer: StandardMaterial3D

func setup(owner_hero: Node3D) -> void:
	hero = owner_hero
	_build_aura()
	_build_kamehameha()
	_build_spirit_bomb()

func _build_aura() -> void:
	aura = Node3D.new()
	aura.name = "Aura"
	add_child(aura)
	var default_in := MeshKit.aura_mat(Color("fff699"), Color("ffaa14"), 3.6, 0.24)
	var default_out := MeshKit.aura_mat(Color("ffaa14"), Color("ff7200"), 3.0, 0.30)
	aura_inner_shell = MeshKit.no_shadow(MeshKit.fluted_aura_shell(aura, 0.78, 2.75, Vector3(0, 0.05, 0), default_in, 8, 32, 12))
	aura_outer_shell = MeshKit.no_shadow(MeshKit.fluted_aura_shell(aura, 1.12, 3.35, Vector3(0, 0.0, 0), default_out, 11, 36, 14))
	var ring_m := MeshKit.glow(Color("ffd65c"), 1.35, 0.38, true)
	aura_ring = MeshKit.no_shadow(MeshKit.torus(aura, 0.72, 1.04, Vector3(0, 0.12, 0), ring_m, Vector3.ZERO, 28, 6))
	aura_ring_2 = MeshKit.no_shadow(MeshKit.torus(aura, 0.45, 0.65, Vector3(0, 0.24, 0), ring_m, Vector3.ZERO, 24, 6))

	# 14 rising 3D Ki flame wisps
	wisp_group = Node3D.new()
	wisp_group.name = "Wisps"
	aura.add_child(wisp_group)
	var wmat := MeshKit.glow(Color("ffe87a"), 1.6, 0.65, true)
	for i in range(14):
		var w := MeshKit.no_shadow(MeshKit.sphere(wisp_group, 0.085, Vector3.ZERO, wmat, Vector3(0.65, 2.6, 0.65), 6, 4))
		var ang := float(i) / 14.0 * TAU
		wisps.append({
			"node": w,
			"angle": ang,
			"radius": 0.55 + float(i % 4) * 0.18,
			"phase": float(i) * 0.43,
			"speed": 1.1 + float(i % 3) * 0.42,
		})

	# 6 levitating charge pebbles
	pebble_group = Node3D.new()
	pebble_group.name = "ChargePebbles"
	pebble_group.visible = false
	aura.add_child(pebble_group)
	var pmat := MeshKit.textured_toon(Color("9a8c76"), "cliff_rock", 0.6, 0.55)
	for i in range(6):
		var pb := MeshKit.sphere(pebble_group, 0.09 + float(i % 2) * 0.04, Vector3.ZERO, pmat, Vector3(1.2, 0.72, 0.95), 7, 4)
		pebbles.append({
			"node": pb,
			"angle": float(i) / 6.0 * TAU,
			"radius": 1.25 + float(i % 3) * 0.35,
			"phase": float(i) * 1.1,
		})

	aura_light = OmniLight3D.new()
	aura_light.position = Vector3(0, 1.5, 0)
	aura_light.omni_range = 9.0
	aura_light.light_energy = 0.0
	aura.add_child(aura_light)

	# 8 jagged bio-lightning arcs
	lightning_group = Node3D.new()
	lightning_group.name = "Lightning"
	lightning_group.visible = false
	aura.add_child(lightning_group)
	var bolt_mat := MeshKit.glow(Color("7eeaff"), 2.1, 0.90, true)
	for _i in range(8):
		var bolt := MeshKit.no_shadow(MeshKit.zigzag_bolt(lightning_group, bolt_mat, 4, 0.78, 0.036))
		lightning_bolts.append(bolt)

	aura.visible = false

func _build_kamehameha() -> void:
	beam_node = Node3D.new()
	beam_node.name = "Kamehameha"
	beam_node.visible = false
	add_child(beam_node)
	beam_sphere = MeshKit.no_shadow(MeshKit.sphere(beam_node, 0.65, Vector3(0, 1.32, -0.78), MeshKit.glow(Color("e8fbff"), 2.2, 0.95, true), Vector3.ONE, 14, 8))
	beam_core = MeshKit.no_shadow(MeshKit.cyl(beam_node, 1.0, 1.0, 2.0, Vector3(0, 1.32, -8.0), MeshKit.glow(Color("e8fbff"), 2.4, 0.95, true), Vector3(PI * 0.5, 0, 0), 12))
	beam_outer = MeshKit.no_shadow(MeshKit.cyl(beam_node, 1.0, 1.0, 2.0, Vector3(0, 1.32, -8.0), MeshKit.aura_mat(Color("e8fbff"), Color("2daeff"), 6.2, 0.85), Vector3(PI * 0.5, 0, 0), 16))
	beam_ring = MeshKit.no_shadow(MeshKit.torus(beam_node, 0.68, 0.98, Vector3(0, 1.32, -1.5), MeshKit.glow(Color("2daeff"), 2.0, 0.78, true), Vector3(PI * 0.5, 0, 0), 24, 6))

func _build_spirit_bomb() -> void:
	spirit_node = Node3D.new()
	spirit_node.name = "SpiritBomb"
	spirit_node.visible = false
	add_child(spirit_node)
	spirit_core = MeshKit.no_shadow(MeshKit.sphere(spirit_node, 0.44, Vector3.ZERO, MeshKit.glow(Color("5cd8ff"), 1.05, 0.94, false), Vector3.ONE, 18, 12))
	spirit_shell = MeshKit.no_shadow(MeshKit.sphere(spirit_node, 0.60, Vector3.ZERO, MeshKit.aura_mat(Color("d8f8ff"), Color("1888ff"), 4.2, 0.62), Vector3.ONE, 20, 14))
	MeshKit.no_shadow(MeshKit.torus(spirit_node, 0.56, 0.66, Vector3.ZERO, MeshKit.glow(Color("98eeff"), 1.15, 0.55, true), Vector3(0.45, 0.0, 0.25), 24, 6))
	_blast_mat_core = MeshKit.glow(Color("fff8a8"), 1.8, 0.95, true)
	_blast_mat_outer = MeshKit.glow(Color("ffae18"), 1.35, 0.62, true)

func apply_form(form: Dictionary) -> void:
	var a_in: Color = form.aura_inner
	var a_out: Color = form.aura_outer
	if aura_inner_shell != null:
		aura_inner_shell.material_override = MeshKit.aura_mat(a_in, a_in.lerp(a_out, 0.45), 3.6, 0.22)
	if aura_outer_shell != null:
		var outer_speed := 4.4 if bool(form.dual_aura) else 3.0
		aura_outer_shell.material_override = MeshKit.aura_mat(a_out, a_out.darkened(0.10), outer_speed, 0.30 if bool(form.dual_aura) else 0.24)
	if aura_ring != null:
		aura_ring.material_override = MeshKit.glow(a_out, 1.15, 0.34, true)
	if aura_ring_2 != null:
		aura_ring_2.material_override = MeshKit.glow(a_in, 1.0, 0.22, true)
	var wmat := MeshKit.glow(a_in.lerp(a_out, 0.35), 1.65, 0.62, true)
	for w in wisps:
		(w.node as MeshInstance3D).material_override = wmat
	if aura_light != null:
		aura_light.light_color = a_out.lerp(a_in, 0.4)
	var l_mat := MeshKit.glow(form.lightning_color, 2.2, 0.92, true)
	for bolt in lightning_bolts:
		(bolt as MeshInstance3D).material_override = l_mat
	var b_in: Color = form.beam_inner
	var b_out: Color = form.beam_outer
	if beam_sphere != null:
		beam_sphere.material_override = MeshKit.glow(b_in, 2.2, 0.95, true)
	if beam_core != null:
		beam_core.material_override = MeshKit.glow(b_in, 2.4, 0.95, true)
	if beam_outer != null:
		beam_outer.material_override = MeshKit.aura_mat(b_in, b_out, 6.2, 0.85)
	if beam_ring != null:
		beam_ring.material_override = MeshKit.glow(b_out, 2.0, 0.78, true)
	_blast_mat_core = MeshKit.glow(b_in, 2.2, 0.95, true)
	_blast_mat_outer = MeshKit.glow(b_out, 1.6, 0.62, true)

func update_aura(delta: float, anim_time: float, form: Dictionary, show: bool, charging: bool, transform_flash: float, burst_timer: float, reduce_motion: bool) -> void:
	if aura == null:
		return
	aura.visible = show
	if not show:
		if aura_light != null:
			aura_light.light_energy = 0.0
		return
	var boost := 1.0
	if charging:
		boost = 1.44
	elif transform_flash > 0.0:
		boost = 1.68
	elif burst_timer > 0.15:
		boost = 1.28
	var pulse := (1.0 + sin(anim_time * 13.0) * (0.03 if reduce_motion else 0.07)) * boost
	aura.scale = Vector3(pulse, 0.94 + 0.16 * pulse, pulse)
	if not reduce_motion:
		aura_outer_shell.rotation.y += delta * 2.5
		aura_inner_shell.rotation.y -= delta * 3.1
		aura_ring.rotation.y += delta * 4.0
		aura_ring_2.rotation.y -= delta * 3.2
	if aura_light != null:
		aura_light.light_energy = (0.26 if bool(form.aura_always) else 0.16) * boost

	# Rising Ki wisps
	for w in wisps:
		var node: MeshInstance3D = w.node
		var t := fmod(anim_time * float(w.speed) + float(w.phase), 1.0)
		var ang := float(w.angle) + anim_time * 1.6
		var rad := float(w.radius) * (1.05 - t * 0.35)
		node.position = Vector3(cos(ang) * rad, 0.25 + t * 3.2, sin(ang) * rad)
		var sc := sin(t * PI) * 1.15
		node.scale = Vector3(0.65 * sc, 2.4 * sc, 0.65 * sc)

	# Levitating ground pebbles when charging or transforming
	if pebble_group != null:
		pebble_group.visible = (charging or transform_flash > 0.1) and not reduce_motion
		if pebble_group.visible:
			for p in pebbles:
				var pn: MeshInstance3D = p.node
				var pa := float(p.angle) + anim_time * 0.8
				var pr := float(p.radius)
				var py := 0.2 + fmod(anim_time * 0.9 + float(p.phase), 2.1)
				pn.position = Vector3(cos(pa) * pr, py, sin(pa) * pr)
				pn.rotation += Vector3(delta * 2.5, delta * 3.2, 0.0)

	# Bio-lightning jagged arcs
	var has_lightning := bool(form.lightning) or charging
	if lightning_group != null:
		lightning_group.visible = has_lightning and show
		if lightning_group.visible:
			lightning_timer -= delta
			if lightning_timer <= 0.0:
				lightning_timer = 0.065
				for bolt in lightning_bolts:
					var b: MeshInstance3D = bolt
					var ang := randf() * TAU
					var rad := randf_range(0.55, 1.05)
					b.position = Vector3(cos(ang) * rad, randf_range(0.5, 2.3), sin(ang) * rad)
					b.rotation = Vector3(randf_range(-0.65, 0.65), randf() * TAU, randf_range(-0.55, 0.55))
					var sc := randf_range(0.75, 1.35)
					b.scale = Vector3(sc, sc * randf_range(0.85, 1.35), sc)
					b.visible = randf() < 0.72

func update_kamehameha(delta: float, anim_time: float, burst_timer: float, burst_duration: float) -> void:
	if beam_node == null:
		return
	if burst_timer <= 0.0:
		beam_node.visible = false
		beam_hit_accum = 0.0
		return
	beam_node.visible = true
	var bt := 1.0 - burst_timer / burst_duration
	if bt < 0.30:
		var k := bt / 0.30
		beam_sphere.visible = true
		beam_sphere.position = Vector3(0.45, 1.15, 0.15)
		var r := 0.12 + k * 0.42 + sin(anim_time * 42.0) * 0.04
		beam_sphere.scale = Vector3.ONE * r
		beam_core.visible = false
		beam_outer.visible = false
		beam_ring.visible = false
	elif bt < 0.78:
		var k2 := clampf((bt - 0.30) / 0.12, 0.0, 1.0)
		var length := 2.0 + k2 * 22.0
		beam_sphere.visible = true
		beam_sphere.position = Vector3(0.0, 1.32, -0.78)
		beam_sphere.scale = Vector3.ONE * (0.62 + sin(anim_time * 38.0) * 0.08)
		beam_core.visible = true
		beam_outer.visible = true
		beam_ring.visible = true
		beam_core.position = Vector3(0.0, 1.32, -0.78 - length * 0.5)
		beam_core.scale = Vector3(0.32, length * 0.5, 0.32)
		beam_outer.position = Vector3(0.0, 1.32, -0.78 - length * 0.5)
		beam_outer.scale = Vector3(0.68, length * 0.5, 0.68)
		beam_ring.position = Vector3(0.0, 1.32, -1.2 - k2 * 3.4)
		beam_ring.scale = Vector3(1.0 + k2 * 1.4, 1.0, 1.0 + k2 * 1.4)
		# Damage enemies inside beam corridor
		beam_hit_accum += delta
		if beam_hit_accum >= 0.18 and world != null and world.has_method("damage_enemies_in_beam"):
			beam_hit_accum = 0.0
			var origin: Vector3 = beam_sphere.global_position
			var dir: Vector3 = -hero.global_transform.basis.z.normalized()
			world.damage_enemies_in_beam(origin, dir, length, 2.8, 30)
	else:
		var k3 := 1.0 - smoothstep(0.78, 1.0, bt)
		beam_sphere.scale = Vector3.ONE * (0.62 * k3)
		beam_core.scale = Vector3(0.32 * k3, 8.0, 0.32 * k3)
		beam_outer.scale = Vector3(0.68 * k3, 8.0, 0.68 * k3)
		beam_ring.visible = false

func spawn_ki_blast(origin: Vector3, dir: Vector3) -> void:
	if world == null:
		return
	var node := Node3D.new()
	node.name = "KiBlast"
	world.add_child(node)
	node.global_position = origin
	MeshKit.no_shadow(MeshKit.sphere(node, 0.24, Vector3.ZERO, _blast_mat_core, Vector3.ONE, 10, 6))
	MeshKit.no_shadow(MeshKit.sphere(node, 0.38, Vector3.ZERO, _blast_mat_outer, Vector3.ONE, 10, 6))
	ki_blasts.append({
		"node": node,
		"pos": origin,
		"dir": dir.normalized(),
		"age": 0.0,
	})

func begin_spirit_bomb() -> bool:
	if spirit_active:
		return false
	spirit_active = true
	spirit_charging = true
	spirit_charge_t = 0.0
	if spirit_node != null:
		spirit_node.top_level = false
		spirit_node.position = Vector3(0.0, 3.6, 0.0)
		spirit_node.scale = Vector3.ONE * 0.25
		spirit_node.visible = true
	return true

func is_spirit_charging() -> bool:
	return spirit_active and spirit_charging

func update_projectiles(delta: float, anim_time: float, aim_dir: Vector3, on_spirit_thrown: Callable) -> void:
	# Update Ki Blasts
	var i := ki_blasts.size() - 1
	while i >= 0:
		var b: Dictionary = ki_blasts[i]
		b.age = float(b.age) + delta
		var pos: Vector3 = b.pos + (b.dir as Vector3) * (KI_BLAST_SPEED * delta)
		b.pos = pos
		var node: Node3D = b.node
		var expired := float(b.age) >= KI_BLAST_LIFE
		if node != null and is_instance_valid(node):
			node.global_position = pos
			node.rotation.y += delta * 12.0
		var hit := 0
		if world != null and world.has_method("damage_enemies_in_sphere"):
			hit = world.damage_enemies_in_sphere(pos, 1.85, 24)
		if hit > 0 or expired:
			if hit > 0:
				spawn_shockwave(spirit_color_out if _blast_mat_outer == null else _blast_mat_outer.emission, 3.2, pos)
			if node != null and is_instance_valid(node):
				node.queue_free()
			ki_blasts.remove_at(i)
		i -= 1

	# Update Spirit Bomb
	if spirit_active and spirit_node != null:
		if spirit_charging:
			spirit_charge_t += delta
			var k := clampf(spirit_charge_t / SPIRIT_CHARGE_TIME, 0.0, 1.0)
			var r := lerpf(0.28, 3.2, k) + sin(anim_time * 18.0) * 0.08
			spirit_node.position = Vector3(0.0, 2.8 + k * 2.6, 0.0)
			spirit_node.scale = Vector3.ONE * r
			spirit_shell.rotation.y += delta * 4.5
			if spirit_charge_t >= SPIRIT_CHARGE_TIME:
				spirit_charging = false
				spirit_thrown_pos = spirit_node.global_position
				spirit_thrown_dir = aim_dir.normalized()
				spirit_thrown_age = 0.0
				spirit_node.top_level = true
				spirit_node.global_position = spirit_thrown_pos
				if on_spirit_thrown.is_valid():
					on_spirit_thrown.call(spirit_thrown_pos, spirit_thrown_dir)
		else:
			spirit_thrown_age += delta
			spirit_thrown_pos += spirit_thrown_dir * (SPIRIT_SPEED * delta)
			spirit_node.global_position = spirit_thrown_pos
			spirit_shell.rotation.y += delta * 6.0
			var hit_sb := 0
			if world != null and world.has_method("damage_enemies_in_sphere"):
				hit_sb = world.damage_enemies_in_sphere(spirit_thrown_pos, 4.5, 110)
			var gy: float = float(world.ground_height(spirit_thrown_pos.x, spirit_thrown_pos.z)) if world != null else -999.0
			if hit_sb > 0 or spirit_thrown_pos.y <= gy + 1.2 or spirit_thrown_age >= SPIRIT_LIFE:
				if world != null and world.has_method("damage_enemies_in_sphere"):
					world.damage_enemies_in_sphere(spirit_thrown_pos, 9.5, 110)
				spawn_shockwave(spirit_color_out, 14.0, spirit_thrown_pos)
				spawn_shockwave(spirit_color_in, 9.0, spirit_thrown_pos)
				spirit_active = false
				spirit_node.visible = false
				spirit_node.top_level = false
				if hero != null and hero.get("camera_rig") != null:
					hero.camera_rig.add_shake(1.0)

func spawn_instant_fx(from_pos: Vector3, to_pos: Vector3, color: Color) -> void:
	if world == null:
		return
	for pos in [from_pos, to_pos]:
		var burst := Node3D.new()
		world.add_child(burst)
		burst.global_position = pos + Vector3(0.0, 1.2, 0.0)
		var m := MeshKit.glow(color, 1.8, 0.72, true)
		MeshKit.no_shadow(MeshKit.torus(burst, 0.35, 0.56, Vector3.ZERO, m, Vector3(PI * 0.5, 0, 0), 22, 6))
		MeshKit.no_shadow(MeshKit.capsule(burst, 0.36, 1.75, Vector3.ZERO, m))
		var tw := burst.create_tween()
		tw.set_parallel(true)
		tw.tween_property(burst, "scale", Vector3(2.8, 1.2, 2.8), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.chain().tween_callback(burst.queue_free)

func spawn_shockwave(color: Color, max_scale: float, at_pos: Vector3) -> void:
	if world == null:
		return
	if hero != null and bool(hero.get("reduce_motion")):
		return
	var ring := Node3D.new()
	world.add_child(ring)
	ring.global_position = at_pos
	var m := MeshKit.glow(color, 1.8, 0.68, true)
	MeshKit.no_shadow(MeshKit.torus(ring, 0.5, 0.78, Vector3.ZERO, m, Vector3.ZERO, 28, 6))
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(max_scale, 1.0, max_scale), 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "position:y", ring.position.y + 0.5, 0.42)
	tw.chain().tween_callback(ring.queue_free)

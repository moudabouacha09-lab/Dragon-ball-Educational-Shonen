class_name Hero
extends Node3D

# Goku - cel-shaded 3D anime hero with all 11 transformations,
# Ki Flight (with Flying Nimbus in Base form), Kamehameha beam, and Power-Up Charge.

signal burst_triggered(where: Vector3)
signal jumped
signal landed
signal dash_started
signal click_arrived
signal form_changed(form_id: String)
signal flight_changed(flying: bool)
signal charge_started
signal charge_stopped
signal ki_blast_fired(origin: Vector3, dir: Vector3)
signal spirit_bomb_started
signal spirit_bomb_thrown(origin: Vector3, dir: Vector3)
signal instant_transmission_used(from_pos: Vector3, to_pos: Vector3)

const RUN_SPEED := 12.2
const DASH_SPEED := 18.4
const FLY_SPEED := 18.5
const FLY_DASH_SPEED := 27.0
const ACCEL := 10.5
const DECEL := 12.0
const GRAVITY := 25.5
const JUMP_VELOCITY := 9.2
const BURST_TIME := 0.88
const BURST_COOLDOWN := 1.05
const HERO_RADIUS := 0.45
const MAX_FLY_HEIGHT := 34.0
const DOUBLE_TAP_WINDOW := 0.32

var world = null
var camera_rig = null
var input_enabled := true
var flight_enabled := true
var horizontal_velocity := Vector2.ZERO
var vertical_speed := 0.0
var jump_offset := 0.0
var grounded := true
var is_flying := false
var charging := false
var click_active := false
var click_target := Vector2.ZERO
var dash_active := false
var burst_timer := 0.0
var burst_cooldown := 0.0
var always_aura := false
var reduce_motion := false
var current_form := "base"
var anim_time := 0.0
var phase := 0.0
var blink_timer := 2.6
var blink_left := 0.0
var jump_was_down := false
var last_jump_tap := -10.0
var burst_was_down := false
var charge_was_down := false
var ki_was_down := false
var spirit_was_down := false
var tx_was_down := false
var ki_cooldown := 0.0
var ki_anim_timer := 0.0
var ki_hand_toggle := false
var tx_cooldown := 0.0
var spirit_throw_anim := 0.0
var transform_flash := 0.0

var visual: Node3D
var hips: Node3D
var torso: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var elbow_l: Node3D
var elbow_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var knee_l: Node3D
var knee_r: Node3D
var sash_1: Node3D
var sash_2: Node3D
var eye_l: Node3D
var eye_r: Node3D
var iris_l: MeshInstance3D
var iris_r: MeshInstance3D
var eye_rim_l: MeshInstance3D
var eye_rim_r: MeshInstance3D
var brow_l: MeshInstance3D
var brow_r: MeshInstance3D
var ssj3_brow: Node3D
var mouth_smile: Node3D
var mouth_fierce: Node3D

var gi_torso_mesh: MeshInstance3D
var gi_shoulder_l: MeshInstance3D
var gi_shoulder_r: MeshInstance3D
var forearm_l_mesh: MeshInstance3D
var forearm_r_mesh: MeshInstance3D
var undershirt_mesh: MeshInstance3D
var lapel_l: MeshInstance3D
var lapel_r: MeshInstance3D
var kanji_front: Label3D
var kanji_back: Label3D
var ssj4_fur_group: Node3D
var saiyan_tail_1: Node3D
var saiyan_tail_2: Node3D
var saiyan_tail_3: Node3D

var hair_groups: Dictionary = {}
var hair_meshes_by_style: Dictionary = {}
var mane_1: Node3D
var mane_2: Node3D
var mane_3: Node3D

var vfx: HeroVfx
var nimbus_cloud: Node3D

var _mat_skin: ShaderMaterial
var _mat_skin_dark: ShaderMaterial
var _mat_gi: ShaderMaterial
var _mat_gi_dark: ShaderMaterial
var _mat_blue: ShaderMaterial
var _mat_fur: ShaderMaterial
var _mat_gold_trim: ShaderMaterial
var _mat_red_trim: ShaderMaterial
var _mat_white: ShaderMaterial
var _mat_pupil: ShaderMaterial
var _mat_mouth: ShaderMaterial

func _ready() -> void:
	_init_materials()
	_build_body()
	vfx = HeroVfx.new()
	vfx.name = "HeroVfx"
	add_child(vfx)
	vfx.setup(self)
	_build_nimbus()
	set_form("base", false)

func _init_materials() -> void:
	_mat_skin = ShadersKit.toon_material(Color("f7c79e"), Color("ffe8cc"), 0.16, Color.BLACK, 0.0, 0.0, 0.66, false, Color(0.84, 0.56, 0.48))
	_mat_skin_dark = ShadersKit.toon_material(Color("e2a67a"), Color("ffe0c0"), 0.14, Color.BLACK, 0.0, 0.0, 0.70, false, Color(0.76, 0.48, 0.42))
	_mat_gi = MeshKit.textured_toon(Color("f47414"), "gi_fabric", 2.2, 0.34, Color("ffd488"), 0.22, Color.BLACK, 0.0, 0.0, 0.68)
	_mat_gi_dark = MeshKit.textured_toon(Color("d65a0b"), "gi_fabric", 2.2, 0.34, Color("ffbb66"), 0.18, Color.BLACK, 0.0, 0.0, 0.70)
	_mat_blue = MeshKit.textured_toon(Color("194194"), "gi_fabric", 2.4, 0.28, Color("78b4ff"), 0.22, Color.BLACK, 0.0, 0.04, 0.58)
	_mat_fur = MeshKit.toon(Color("c42240"), Color("ff7892"), 0.26, Color("5a0818"), 0.12, 0.0, 0.74)
	_mat_gold_trim = MeshKit.toon(Color("ffcf48"), Color("fff8cc"), 0.30, Color.BLACK, 0.0, 0.25, 0.38)
	_mat_red_trim = MeshKit.toon(Color("d92d2a"), Color("ff8c80"), 0.22, Color.BLACK, 0.0, 0.0, 0.62)
	_mat_white = MeshKit.toon(Color("f4f6fa"), Color("ffffff"), 0.10, Color.BLACK, 0.0, 0.0, 0.38)
	_mat_pupil = MeshKit.toon(Color("182030"), Color("5a78a0"), 0.18, Color.BLACK, 0.0, 0.0, 0.32)
	_mat_mouth = MeshKit.toon(Color("9e3d32"), Color("d8685c"), 0.08, Color.BLACK, 0.0, 0.0, 0.65)

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func teleport(pos: Vector3, yaw_angle: float = 0.0) -> void:
	position = Vector3(pos.x, world.ground_height(pos.x, pos.z) if world != null else pos.y, pos.z)
	rotation.y = yaw_angle
	horizontal_velocity = Vector2.ZERO
	vertical_speed = 0.0
	jump_offset = 0.0
	grounded = true
	is_flying = false
	charging = false
	click_active = false
	burst_timer = 0.0
	dash_active = false
	if nimbus_cloud != null:
		nimbus_cloud.visible = false
	if vfx != null and vfx.beam_node != null:
		vfx.beam_node.visible = false
	if camera_rig != null:
		camera_rig.snap_to_target()

func set_click_target(point: Vector2) -> void:
	click_target = point
	click_active = true

func clear_click_target() -> void:
	click_active = false

func start_burst() -> void:
	if burst_cooldown > 0.0 or burst_timer > 0.0:
		return
	burst_timer = BURST_TIME
	burst_cooldown = BURST_COOLDOWN
	click_active = false
	burst_triggered.emit(global_position)
	if camera_rig != null:
		camera_rig.add_shake(0.65)
	_spawn_shockwave(GokuForms.by_id(current_form).beam_outer, 6.2)

func fire_ki_blast() -> bool:
	if ki_cooldown > 0.0 or charging or burst_timer > 0.1:
		return false
	ki_cooldown = 0.22
	ki_anim_timer = 0.18
	ki_hand_toggle = not ki_hand_toggle
	var dir: Vector3 = camera_rig.aim_direction() if (camera_rig != null and camera_rig.has_method("aim_direction")) else -global_transform.basis.z.normalized()
	var side_x := 0.36 if ki_hand_toggle else -0.36
	var origin: Vector3 = global_position + Vector3(0.0, 1.38, 0.0) + global_transform.basis.x * side_x + dir * 0.65
	if vfx != null:
		vfx.world = world
		vfx.spawn_ki_blast(origin, dir)
	# Face aim yaw briefly for crisp shooting feel
	if camera_rig != null:
		rotation.y = float(camera_rig.yaw)
	ki_blast_fired.emit(origin, dir)
	return true

func start_spirit_bomb() -> bool:
	if vfx == null or burst_timer > 0.0:
		return false
	vfx.world = world
	if vfx.begin_spirit_bomb():
		click_active = false
		charging = false
		spirit_bomb_started.emit()
		return true
	return false

func start_instant_transmission() -> bool:
	if tx_cooldown > 0.0:
		return false
	tx_cooldown = 0.9
	var from_pos := global_position
	var cam_yaw: float = float(camera_rig.yaw) if camera_rig != null else rotation.y
	var fwd := Vector2(-sin(cam_yaw), -cos(cam_yaw)).normalized()
	var want := Vector2(position.x, position.z) + fwd * 18.0
	if world != null:
		if is_flying:
			if want.length() > WorldLayout.ISLAND_LIMIT:
				want = want.normalized() * WorldLayout.ISLAND_LIMIT
			position.x = want.x
			position.z = want.y
			position.y = world.ground_height(position.x, position.z) + maxf(jump_offset, 1.5)
		else:
			var resolved: Vector2 = world.resolve_move(Vector2(position.x, position.z), want, HERO_RADIUS)
			if resolved.distance_to(Vector2(position.x, position.z)) < 2.0:
				# Try slightly shorter jump inside bounds
				resolved = want.limit_length(WorldLayout.ISLAND_LIMIT - 8.0)
			position.x = resolved.x
			position.z = resolved.y
			position.y = world.ground_height(position.x, position.z) + jump_offset
	else:
		position.x = want.x
		position.z = want.y
	rotation.y = cam_yaw
	if vfx != null:
		vfx.world = world
		vfx.spawn_instant_fx(from_pos, global_position, GokuForms.by_id(current_form).aura_outer)
	if camera_rig != null:
		camera_rig.add_shake(0.32)
	instant_transmission_used.emit(from_pos, global_position)
	return true

static func move_direction_for_input(input_vec: Vector2, cam_yaw: float) -> Vector2:
	if input_vec.length_squared() <= 0.0001:
		return Vector2.ZERO
	var v := input_vec.normalized() if input_vec.length_squared() > 1.0 else input_vec
	var fwd := Vector2(-sin(cam_yaw), -cos(cam_yaw))
	var rgt := Vector2(cos(cam_yaw), -sin(cam_yaw))
	return (rgt * v.x - fwd * v.y).normalized()

func set_flying(enable: bool) -> void:
	if enable and not flight_enabled:
		return
	if is_flying == enable:
		return
	is_flying = enable
	if is_flying:
		grounded = false
		vertical_speed = 0.0
		if jump_offset < 0.8:
			jump_offset = 1.6
	flight_changed.emit(is_flying)

func set_form(form_id: String, with_fx: bool = true) -> void:
	var form := GokuForms.by_id(form_id)
	current_form = str(form.id)
	var style := str(form.hair_style)

	# Swap hair silhouette
	for key in hair_groups:
		var g: Node3D = hair_groups[key]
		g.visible = (str(key) == style)

	# Recolor active hair material
	var hair_col: Color = form.hair_color
	var hair_rim: Color = form.hair_rim
	var emit_e := 0.0
	if current_form in ["ssj", "ssj2", "ssj3", "ssg", "ssb", "ssb_kaioken", "mui"]:
		emit_e = 0.24
	var hair_mat := MeshKit.toon(hair_col, hair_rim, 0.42, hair_col, emit_e, 0.14 if current_form == "mui" else 0.04, 0.38)
	var meshes: Array = hair_meshes_by_style.get(style, [])
	for m in meshes:
		(m as MeshInstance3D).material_override = hair_mat

	# Eyes & eyebrows
	var eye_col: Color = form.eye_color
	var eye_emit := 0.45 if current_form not in ["base"] else 0.0
	var iris_mat := MeshKit.toon(eye_col, Color.WHITE, 0.25, eye_col, eye_emit, 0.0, 0.22)
	if iris_l != null:
		iris_l.material_override = iris_mat
	if iris_r != null:
		iris_r.material_override = iris_mat
	var show_red_rim := bool(form.eye_rim_red)
	if eye_rim_l != null:
		eye_rim_l.visible = show_red_rim
	if eye_rim_r != null:
		eye_rim_r.visible = show_red_rim

	var hide_brows := bool(form.hide_brows)
	var brow_col: Color = form.brow_color
	var brow_mat := MeshKit.toon(brow_col, hair_rim, 0.25, brow_col, emit_e * 0.6, 0.0, 0.45)
	if brow_l != null:
		brow_l.visible = not hide_brows
		brow_l.material_override = brow_mat
	if brow_r != null:
		brow_r.visible = not hide_brows
		brow_r.material_override = brow_mat
	if ssj3_brow != null:
		ssj3_brow.visible = hide_brows

	# SSJ4 fur & tail toggle
	var is_fur := bool(form.fur)
	if ssj4_fur_group != null:
		ssj4_fur_group.visible = is_fur
	if undershirt_mesh != null:
		undershirt_mesh.visible = not is_fur
	if lapel_l != null:
		lapel_l.visible = not is_fur
	if lapel_r != null:
		lapel_r.visible = not is_fur
	if kanji_front != null:
		kanji_front.visible = not is_fur
	if kanji_back != null:
		kanji_back.visible = not is_fur
	if gi_torso_mesh != null:
		gi_torso_mesh.material_override = _mat_fur if is_fur else _mat_gi
	if gi_shoulder_l != null:
		gi_shoulder_l.material_override = _mat_fur if is_fur else _mat_gi
	if gi_shoulder_r != null:
		gi_shoulder_r.material_override = _mat_fur if is_fur else _mat_gi
	if forearm_l_mesh != null:
		forearm_l_mesh.material_override = _mat_fur if is_fur else _mat_skin
	if forearm_r_mesh != null:
		forearm_r_mesh.material_override = _mat_fur if is_fur else _mat_skin

	# Update Aura, Lightning & Beams via HeroVfx
	var a_out: Color = form.aura_outer
	if vfx != null:
		vfx.world = world
		vfx.apply_form(form)

	if with_fx:
		transform_flash = 0.65
		if camera_rig != null:
			camera_rig.add_shake(0.8)
		_spawn_shockwave(a_out, 7.2)
		form_changed.emit(current_form)

func is_moving_fast() -> bool:
	return horizontal_velocity.length() > 2.5 and input_enabled

func head_position() -> Vector3:
	if head != null:
		return head.global_position
	return global_position + Vector3(0, 1.75, 0)

func speed_ratio() -> float:
	return horizontal_velocity.length() / RUN_SPEED

# ---------------------------------------------------------------------------
# Frame update
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if world == null:
		return
	ki_cooldown = maxf(0.0, ki_cooldown - delta)
	ki_anim_timer = maxf(0.0, ki_anim_timer - delta)
	tx_cooldown = maxf(0.0, tx_cooldown - delta)
	spirit_throw_anim = maxf(0.0, spirit_throw_anim - delta)
	_read_actions()
	_update_movement(delta)
	_update_aura(delta)
	_update_kamehameha(delta)
	if vfx != null:
		vfx.world = world
		var aim_d: Vector3 = camera_rig.aim_direction() if (camera_rig != null and camera_rig.has_method("aim_direction")) else -global_transform.basis.z.normalized()
		vfx.update_projectiles(delta, anim_time, aim_d, func(o: Vector3, d: Vector3) -> void:
			spirit_throw_anim = 0.45
			spirit_bomb_thrown.emit(o, d)
		)
	_animate(delta)

func _read_actions() -> void:
	var jump_down := input_enabled and Input.is_key_pressed(KEY_SPACE)
	if jump_down and not jump_was_down:
		var now := anim_time
		if flight_enabled and (now - last_jump_tap) <= DOUBLE_TAP_WINDOW:
			set_flying(not is_flying)
			last_jump_tap = -10.0
		else:
			last_jump_tap = now
			if not is_flying and grounded:
				var jmult := float(GokuForms.by_id(current_form).get("jump_mult", 1.0))
				vertical_speed = JUMP_VELOCITY * jmult
				grounded = false
				jumped.emit()
	jump_was_down = jump_down

	var burst_down := input_enabled and Input.is_key_pressed(KEY_F)
	if burst_down and not burst_was_down:
		start_burst()
	burst_was_down = burst_down

	var ki_down := input_enabled and Input.is_key_pressed(KEY_J)
	if ki_down and not ki_was_down:
		fire_ki_blast()
	ki_was_down = ki_down

	var spirit_down := input_enabled and Input.is_key_pressed(KEY_R)
	if spirit_down and not spirit_was_down:
		start_spirit_bomb()
	spirit_was_down = spirit_down

	var tx_down := input_enabled and Input.is_key_pressed(KEY_V)
	if tx_down and not tx_was_down:
		start_instant_transmission()
	tx_was_down = tx_down

	var charge_down := input_enabled and Input.is_key_pressed(KEY_G)
	if charge_down and not charge_was_down:
		charging = true
		charge_started.emit()
	elif not charge_down and charge_was_down:
		charging = false
		charge_stopped.emit()
	charge_was_down = charge_down
	if not input_enabled and charging:
		charging = false
		charge_stopped.emit()

func _move_wish() -> Vector2:
	if not input_enabled or charging:
		return Vector2.ZERO
	var ix := 0.0
	var iy := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		ix -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		ix += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		iy -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		iy += 1.0
	var v := Vector2(ix, iy)
	if v.length_squared() > 0.001:
		var cy: float = float(camera_rig.yaw) if camera_rig != null else 0.0
		return move_direction_for_input(v, cy)
	if click_active:
		var here := Vector2(position.x, position.z)
		var to := click_target - here
		if to.length() < 0.65:
			click_active = false
			click_arrived.emit()
			return Vector2.ZERO
		return to.normalized()
	return Vector2.ZERO

func _update_movement(delta: float) -> void:
	burst_cooldown = maxf(0.0, burst_cooldown - delta)
	burst_timer = maxf(0.0, burst_timer - delta)
	transform_flash = maxf(0.0, transform_flash - delta)

	var wish := _move_wish()
	if wish.length_squared() > 0.001 and click_active and _keys_held():
		click_active = false
	var wants_dash := input_enabled and not charging and wish.length_squared() > 0.001 and (Input.is_key_pressed(KEY_SHIFT) or _dash_mouse())
	if wants_dash and not dash_active:
		dash_started.emit()
	dash_active = wants_dash

	var smult := float(GokuForms.by_id(current_form).get("speed_mult", 1.0))
	var base_spd := (FLY_DASH_SPEED if dash_active else FLY_SPEED) if is_flying else (DASH_SPEED if dash_active else RUN_SPEED)
	var target := wish * base_spd * smult
	var rate := ACCEL if wish.length_squared() > 0.001 else DECEL
	horizontal_velocity = horizontal_velocity.lerp(target, clampf(delta * rate, 0.0, 1.0))
	if horizontal_velocity.length() < 0.05 and wish.length_squared() < 0.001:
		horizontal_velocity = Vector2.ZERO

	var here := Vector2(position.x, position.z)
	var want_pos := here + horizontal_velocity * delta
	if world != null:
		if is_flying:
			# Allow flying freely above the island within outer rim
			if want_pos.length() > WorldLayout.ISLAND_LIMIT:
				want_pos = want_pos.normalized() * WorldLayout.ISLAND_LIMIT
			position.x = want_pos.x
			position.z = want_pos.y
			var climb := 0.0
			if input_enabled:
				if Input.is_key_pressed(KEY_SPACE):
					climb += 1.0
				if Input.is_key_pressed(KEY_CTRL):
					climb -= 1.0
			jump_offset += climb * 12.5 * delta
			jump_offset = clampf(jump_offset, 0.0, MAX_FLY_HEIGHT)
			if jump_offset <= 0.02 and climb < 0.0:
				jump_offset = 0.0
				vertical_speed = 0.0
				grounded = true
				set_flying(false)
				landed.emit()
			position.y = world.ground_height(position.x, position.z) + jump_offset
		else:
			var resolved: Vector2 = world.resolve_move(here, want_pos, HERO_RADIUS)
			if resolved.distance_to(want_pos) > 0.02:
				horizontal_velocity *= 0.82
			position.x = resolved.x
			position.z = resolved.y
			if not grounded:
				vertical_speed -= GRAVITY * delta
				jump_offset += vertical_speed * delta
				if jump_offset <= 0.0:
					jump_offset = 0.0
					vertical_speed = 0.0
					grounded = true
					landed.emit()
			position.y = world.ground_height(position.x, position.z) + jump_offset
	else:
		position.x = want_pos.x
		position.z = want_pos.y

	if horizontal_velocity.length() > 0.8:
		var target_yaw := atan2(-horizontal_velocity.x, -horizontal_velocity.y)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 12.0, 0.0, 1.0))

	if nimbus_cloud != null:
		nimbus_cloud.visible = is_flying and current_form == "base"
		if nimbus_cloud.visible:
			nimbus_cloud.position.y = -0.05 + sin(anim_time * 4.5) * 0.06
			nimbus_cloud.rotation.y += delta * 0.4

func _keys_held() -> bool:
	return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D) \
		or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT)

func _dash_mouse() -> bool:
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and click_active

# ---------------------------------------------------------------------------
# Animation
# ---------------------------------------------------------------------------

func _animate(delta: float) -> void:
	anim_time += delta
	var speed := horizontal_velocity.length()
	var move := clampf(speed / RUN_SPEED, 0.0, 1.4)
	var moving := move > 0.06
	if moving:
		phase += delta * (4.8 + 8.5 * move)
	var breath := sin(anim_time * 2.4)
	var idle_w := 1.0 - clampf(move * 1.7, 0.0, 1.0)
	var swing := sin(phase)

	var hip_y := 0.96 + breath * 0.015 * idle_w + absf(swing) * 0.065 * minf(move, 1.0)
	# Goku faces -Z: NEGATIVE rotation.x pitches FORWARD (head-first), POSITIVE lifts chin/back!
	var torso_x := -0.18 * minf(move, 1.0) - (0.10 if dash_active else 0.0)
	var torso_y := swing * 0.16 * minf(move, 1.0)
	var torso_z := 0.0
	var head_x := 0.14 * minf(move, 1.0)
	var head_y := sin(anim_time * 0.8) * 0.10 * idle_w

	var llx := 0.92 * swing * minf(move, 1.0)
	var rlx := -0.92 * swing * minf(move, 1.0)
	var lkx := -0.10 - maxf(0.0, -swing) * 1.2 * minf(move, 1.0)
	var rkx := -0.10 - maxf(0.0, swing) * 1.2 * minf(move, 1.0)

	var lax := -0.88 * swing * minf(move, 1.0)
	var rax := 0.88 * swing * minf(move, 1.0)
	var laz := 0.20 + 0.04 * sin(anim_time * 1.6) * idle_w
	var raz := -laz
	var lex := 0.30 + 0.78 * minf(move, 1.0)
	var rex := 0.30 + 0.78 * minf(move, 1.0)

	if idle_w > 0.01:
		lax += sin(anim_time * 1.8) * 0.06 * idle_w
		rax -= sin(anim_time * 1.8) * 0.06 * idle_w

	# Flight pose (TRUE head-first horizontal DBZ flight!)
	if is_flying:
		if current_form == "base":
			# Standing heroic surf pose on Flying Nimbus
			hip_y = 1.04 + sin(anim_time * 3.0) * 0.04
			torso_x = -0.12 - 0.14 * minf(move, 1.0)
			head_x = 0.10 + 0.10 * minf(move, 1.0)
			llx = 0.24
			lkx = -0.50
			rlx = -0.22
			rkx = -0.34
			lax = -0.32
			rax = 0.24
			laz = 0.38
			raz = -0.38
		else:
			# Authentic DBZ Ki flight: torso leans sharply forward (-Z), chin lifts forward, legs trail back (+Z)
			var fk := clampf(move * 0.9, 0.0, 1.0)
			hip_y = 1.15 + sin(anim_time * 3.2) * 0.07
			torso_x = lerpf(-0.22, -1.18, fk)
			head_x = lerpf(0.14, 0.88, fk)
			llx = lerpf(-0.22, -1.15, fk)
			rlx = lerpf(-0.35, -0.95, fk)
			lkx = lerpf(-0.18, -0.10, minf(move, 1.0))
			rkx = lerpf(-0.35, -0.28, minf(move, 1.0))
			lax = lerpf(0.15, -0.12, minf(move, 1.0))
			rax = lerpf(0.15, 2.55 if dash_active else -0.12, minf(move, 1.0))
			laz = 0.36
			raz = -0.36
			lex = 0.35
			rex = 0.35
	elif not grounded:
		var rising := clampf(vertical_speed / JUMP_VELOCITY, -1.0, 1.0)
		llx = lerpf(llx, 0.65 + 0.12 * rising, 0.85)
		lkx = lerpf(lkx, -1.05, 0.9)
		rlx = lerpf(rlx, -0.28, 0.85)
		rkx = lerpf(rkx, -0.55, 0.9)
		lax = lerpf(lax, -0.52, 0.85)
		rax = lerpf(rax, -0.52, 0.85)
		laz = 0.72
		raz = -0.72
		lex = 0.68
		rex = 0.68
		torso_x = -0.12
		head_x = 0.08

	# Power-up charge stance
	if charging:
		hip_y = 0.84 + sin(anim_time * 32.0) * 0.018
		torso_x = -0.22
		head_x = 0.24
		llx = 0.32
		rlx = 0.32
		lkx = -0.62
		rkx = -0.62
		lax = -0.25
		rax = -0.25
		laz = 0.82
		raz = -0.82
		lex = 1.45
		rex = 1.45
		if camera_rig != null and not reduce_motion:
			camera_rig.add_shake(0.18)

	# Spirit Bomb pose (arms raised high to sky / hurled forward)
	var fierce := charging or transform_flash > 0.1 or spirit_throw_anim > 0.0
	if vfx != null and vfx.is_spirit_charging():
		fierce = true
		torso_x = -0.06
		head_x = 0.45
		lax = 2.85
		rax = 2.85
		laz = 0.25
		raz = -0.25
		lex = 0.10
		rex = 0.10
	elif spirit_throw_anim > 0.0:
		torso_x = -0.32
		head_x = 0.22
		lax = 1.45
		rax = 1.45
		lex = 0.10
		rex = 0.10
	elif ki_anim_timer > 0.0:
		fierce = true
		if ki_hand_toggle:
			lax = 1.55
			lex = 0.08
		else:
			rax = 1.55
			rex = 0.08
		torso_y = -0.22 if ki_hand_toggle else 0.22

	# Kamehameha pose
	if burst_timer > 0.0:
		fierce = true
		var bt := 1.0 - burst_timer / BURST_TIME
		if bt < 0.30:
			var k := bt / 0.30
			torso_y = lerpf(0.0, -0.78, k)
			torso_x = lerpf(torso_x, -0.14, k)
			lax = lerpf(lax, -0.45, k)
			rax = lerpf(rax, 0.32, k)
			laz = lerpf(laz, 0.35, k)
			raz = lerpf(raz, -0.2, k)
			lex = lerpf(lex, 1.55, k)
			rex = lerpf(rex, 1.35, k)
			hip_y -= 0.12 * k
		elif bt < 0.78:
			var k2 := clampf((bt - 0.30) / 0.08, 0.0, 1.0)
			torso_y = lerpf(-0.78, 0.0, k2)
			torso_x = lerpf(-0.14, -0.18, k2)
			lax = lerpf(-0.45, 1.55, k2)
			rax = lerpf(0.32, 1.55, k2)
			laz = lerpf(0.35, 0.06, k2)
			raz = -laz
			lex = lerpf(1.55, 0.04, k2)
			rex = lex
			llx = 0.45
			lkx = -0.5
			rlx = -0.35
			rkx = -0.28
			hip_y -= 0.06
		else:
			var k3 := smoothstep(0.78, 1.0, bt)
			lax = lerpf(1.55, 0.0, k3)
			rax = lerpf(1.55, 0.0, k3)
			laz = lerpf(0.06, 0.20, k3)
			raz = -laz
			lex = lerpf(0.04, 0.30, k3)
			rex = lex

	if mouth_smile != null and mouth_fierce != null:
		mouth_smile.visible = not fierce
		mouth_fierce.visible = fierce

	var f := clampf(delta * 15.0, 0.0, 1.0)
	hips.position.y = _approach(hips.position.y, hip_y, f)
	torso.rotation.x = _approach(torso.rotation.x, torso_x, f)
	torso.rotation.y = _approach(torso.rotation.y, torso_y, f)
	torso.rotation.z = _approach(torso.rotation.z, torso_z, f)
	head.rotation.x = _approach(head.rotation.x, head_x, f)
	head.rotation.y = _approach(head.rotation.y, head_y, clampf(delta * 4.5, 0.0, 1.0))
	leg_l.rotation.x = _approach(leg_l.rotation.x, llx, f)
	leg_r.rotation.x = _approach(leg_r.rotation.x, rlx, f)
	knee_l.rotation.x = _approach(knee_l.rotation.x, lkx, f)
	knee_r.rotation.x = _approach(knee_r.rotation.x, rkx, f)
	arm_l.rotation.x = _approach(arm_l.rotation.x, lax, f)
	arm_r.rotation.x = _approach(arm_r.rotation.x, rax, f)
	arm_l.rotation.z = _approach(arm_l.rotation.z, laz, f)
	arm_r.rotation.z = _approach(arm_r.rotation.z, raz, f)
	elbow_l.rotation.x = _approach(elbow_l.rotation.x, lex, f)
	elbow_r.rotation.x = _approach(elbow_r.rotation.x, rex, f)

	# Obi sash fluttering tails
	var flutter := anim_time * (4.0 + 4.5 * minf(move, 1.0))
	var f_boost := 0.28 + 0.72 * minf(move, 1.0)
	if sash_1 != null:
		sash_1.rotation.x = 0.14 + sin(flutter) * 0.22 * f_boost + 0.28 * minf(move, 1.0)
		sash_1.rotation.z = 0.18 + cos(flutter * 0.7) * 0.10
	if sash_2 != null:
		sash_2.rotation.x = 0.16 + sin(flutter + 1.1) * 0.24 * f_boost + 0.24 * minf(move, 1.0)
		sash_2.rotation.z = -0.22 + sin(flutter * 0.8) * 0.12

	# SSJ3 flowing mane animation
	if mane_1 != null and current_form == "ssj3":
		var mw := anim_time * (3.6 + 3.0 * minf(move, 1.0))
		mane_1.rotation.x = 0.22 + 0.28 * minf(move, 1.0) + sin(mw) * 0.08
		mane_2.rotation.x = 0.12 + sin(mw + 0.8) * 0.12
		mane_3.rotation.x = 0.08 + sin(mw + 1.6) * 0.15

	# SSJ4 tail sway
	if saiyan_tail_1 != null and current_form == "ssj4":
		var tw := anim_time * 3.1
		saiyan_tail_1.rotation.y = sin(tw) * 0.35
		saiyan_tail_2.rotation.y = sin(tw + 0.9) * 0.42
		saiyan_tail_3.rotation.x = 0.25 + cos(tw + 1.2) * 0.28

	# Blink
	blink_timer -= delta
	if blink_timer <= 0.0:
		blink_timer = 2.6 + fmod(absf(sin(anim_time * 3.7)) * 3.0, 2.5)
		blink_left = 0.12
	blink_left = maxf(0.0, blink_left - delta)
	var eye_scale := 0.12 if (blink_left > 0.0 and not fierce) else 1.0
	for eye in [eye_l, eye_r]:
		if eye != null:
			eye.scale.y = _approach(eye.scale.y, eye_scale, clampf(delta * 28.0, 0.0, 1.0))

func _approach(current: float, target: float, weight: float) -> float:
	return current + (target - current) * weight

func _update_aura(delta: float) -> void:
	if vfx == null:
		return
	var form := GokuForms.by_id(current_form)
	var form_aura := bool(form.aura_always)
	var show: bool = always_aura or form_aura or charging or transform_flash > 0.0 or burst_timer > 0.15 or (vfx != null and vfx.is_spirit_charging()) or (dash_active and horizontal_velocity.length() > RUN_SPEED * 1.05) or (is_flying and current_form != "base")
	vfx.update_aura(delta, anim_time, form, show, charging, transform_flash, burst_timer, reduce_motion)

func _update_kamehameha(delta: float) -> void:
	if vfx == null:
		return
	vfx.update_kamehameha(delta, anim_time, burst_timer, BURST_TIME)

func _spawn_shockwave(color: Color, max_scale: float) -> void:
	if vfx != null:
		vfx.world = world
		vfx.spawn_shockwave(color, max_scale, global_position + Vector3(0.0, 0.25, 0.0))

# ---------------------------------------------------------------------------
# Body Construction (Authentic Cel-Shaded Goku)
# ---------------------------------------------------------------------------

func _joint(parent: Node3D, pos: Vector3, joint_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = joint_name
	node.position = pos
	parent.add_child(node)
	return node

func _add_hair_lock(parent: Node3D, style: String, base: Vector3, rot: Vector3, width: float, depth: float, length: float, bend_x: float = 0.16, bend_z: float = 0.0) -> MeshInstance3D:
	var mi := MeshKit.hair_lock(parent, base, rot, width, depth, length, _mat_pupil, bend_x, bend_z, 10, 7)
	if not hair_meshes_by_style.has(style):
		hair_meshes_by_style[style] = []
	hair_meshes_by_style[style].append(mi)
	return mi

func _add_hair_volume(parent: Node3D, style: String, radius: float, pos: Vector3, scale: Vector3) -> MeshInstance3D:
	var mi := MeshKit.sphere(parent, radius, pos, _mat_pupil, scale, 14, 10)
	if not hair_meshes_by_style.has(style):
		hair_meshes_by_style[style] = []
	hair_meshes_by_style[style].append(mi)
	return mi

func _build_body() -> void:
	visual = Node3D.new()
	visual.name = "Goku"
	add_child(visual)

	# --- Hips & Obi Belt
	hips = _joint(visual, Vector3(0, 0.96, 0), "Hips")
	MeshKit.sphere(hips, 0.215, Vector3(0, -0.02, 0), _mat_gi_dark, Vector3(1.24, 0.86, 0.96))
	# Thick tied navy obi sash
	MeshKit.torus(hips, 0.19, 0.265, Vector3(0, 0.13, 0), _mat_blue, Vector3.ZERO, 22, 8)
	MeshKit.sphere(hips, 0.088, Vector3(0, 0.13, -0.25), _mat_blue, Vector3(1.25, 0.95, 0.72))
	# Dual fluttering sash tails on the front-left hip
	sash_1 = _joint(hips, Vector3(-0.07, 0.10, -0.24), "Sash1")
	MeshKit.box(sash_1, Vector3(0.085, 0.34, 0.032), Vector3(0, -0.17, 0), _mat_blue)
	sash_2 = _joint(hips, Vector3(0.08, 0.10, -0.24), "Sash2")
	MeshKit.box(sash_2, Vector3(0.078, 0.28, 0.030), Vector3(0, -0.14, 0), _mat_blue)

	# SSJ4 Tail (attached to hips, hidden unless ssj4)
	ssj4_fur_group = Node3D.new()
	ssj4_fur_group.name = "SSJ4Fur"
	ssj4_fur_group.visible = false
	hips.add_child(ssj4_fur_group)
	saiyan_tail_1 = _joint(ssj4_fur_group, Vector3(0, 0.06, 0.22), "Tail1")
	MeshKit.capsule(saiyan_tail_1, 0.055, 0.36, Vector3(0, 0.02, 0.16), _mat_fur, Vector3(PI * 0.5, 0, 0))
	saiyan_tail_2 = _joint(saiyan_tail_1, Vector3(0, 0.02, 0.32), "Tail2")
	MeshKit.capsule(saiyan_tail_2, 0.05, 0.34, Vector3(0, 0.06, 0.15), _mat_fur, Vector3(PI * 0.42, 0, 0))
	saiyan_tail_3 = _joint(saiyan_tail_2, Vector3(0, 0.08, 0.30), "Tail3")
	MeshKit.capsule(saiyan_tail_3, 0.044, 0.32, Vector3(0, 0.12, 0.08), _mat_fur, Vector3(0.6, 0, 0))

	# --- Legs (Baggy martial arts trousers + iconic Goku boots)
	for side in [-1.0, 1.0]:
		var leg := _joint(hips, Vector3(side * 0.145, -0.02, 0), "LegL" if side > 0 else "LegR")
		# Baggy thigh
		MeshKit.capsule(leg, 0.132, 0.46, Vector3(0, -0.20, 0), _mat_gi_dark)
		var knee := _joint(leg, Vector3(0, -0.40, 0), "KneeL" if side > 0 else "KneeR")
		# Tapered calf tucked into boot
		MeshKit.capsule(knee, 0.112, 0.34, Vector3(0, -0.14, 0), _mat_gi)
		# Classic Goku navy boot with gold rim & red front tie stripe
		MeshKit.cyl(knee, 0.104, 0.116, 0.28, Vector3(0, -0.34, 0), _mat_blue, Vector3.ZERO, 14)
		MeshKit.torus(knee, 0.102, 0.132, Vector3(0, -0.21, 0), _mat_gold_trim, Vector3.ZERO, 16, 6)
		MeshKit.box(knee, Vector3(0.055, 0.20, 0.04), Vector3(0, -0.34, -0.112), _mat_red_trim)
		MeshKit.sphere(knee, 0.124, Vector3(0, -0.485, -0.085), _mat_blue, Vector3(0.95, 0.56, 1.9))
		MeshKit.box(knee, Vector3(0.20, 0.045, 0.34), Vector3(0, -0.545, -0.075), _mat_gold_trim)
		if side > 0:
			leg_l = leg
			knee_l = knee
		else:
			leg_r = leg
			knee_r = knee

	# --- Torso (V-tapered martial arts gi with overlapping lapels & 悟 kanji)
	torso = _joint(hips, Vector3(0, 0.14, 0), "Torso")
	gi_torso_mesh = MeshKit.cyl(torso, 0.22, 0.30, 0.50, Vector3(0, 0.25, 0), _mat_gi, Vector3.ZERO, 14)
	gi_torso_mesh.scale = Vector3(1.12, 1.0, 0.72)
	# Navy undershirt visible at V-neck
	undershirt_mesh = MeshKit.sphere(torso, 0.145, Vector3(0, 0.42, -0.105), _mat_blue, Vector3(0.95, 0.80, 0.45))
	# Clean subtle flush gi lapels (flat triangle-like contour, no jutting bars)
	lapel_l = MeshKit.box(torso, Vector3(0.052, 0.22, 0.022), Vector3(-0.068, 0.35, -0.148), _mat_gi_dark, Vector3(-0.22, 0, -0.44))
	lapel_r = MeshKit.box(torso, Vector3(0.052, 0.22, 0.022), Vector3(0.068, 0.35, -0.148), _mat_gi_dark, Vector3(-0.22, 0, 0.44))
	# Iconic Go (悟) kanji badges (front left breast & centered back)
	kanji_front = MeshKit.label3d(torso, "悟", Vector3(-0.115, 0.31, -0.198), 44, 0.0021, Color("141820"), true, false, Vector3(0, PI, 0), 6, Color("fff7dc"))
	kanji_back = MeshKit.label3d(torso, "悟", Vector3(0.0, 0.30, 0.215), 60, 0.0038, Color("141820"), true, false, Vector3.ZERO, 8, Color("fff7dc"))
	# Neck
	MeshKit.cyl(torso, 0.072, 0.078, 0.15, Vector3(0, 0.55, 0), _mat_skin_dark, Vector3.ZERO, 12)

	# --- Head (Sculpted anime jawline + expressive eyes + dynamic hair)
	head = _joint(torso, Vector3(0, 0.61, 0), "Head")
	# Cranium + tapered anime jaw
	MeshKit.sphere(head, 0.205, Vector3(0, 0.17, 0.01), _mat_skin, Vector3(0.94, 1.0, 0.94))
	MeshKit.cone(head, 0.155, 0.16, Vector3(0, 0.06, -0.025), _mat_skin, Vector3(PI, 0, 0), 12, 0.065)
	for side in [-1.0, 1.0]:
		# Ears
		MeshKit.sphere(head, 0.048, Vector3(side * 0.195, 0.15, 0.015), _mat_skin_dark, Vector3(0.45, 1.05, 0.78))
		# SSJ4 red eyeliner rim
		var rim := MeshKit.box(head, Vector3(0.095, 0.076, 0.024), Vector3(side * 0.082, 0.165, -0.172), _mat_fur)
		rim.visible = false
		# Eye pivot (for blink) — positioned cleanly forward of the face sphere
		var eye := Node3D.new()
		eye.position = Vector3(side * 0.078, 0.158, -0.184)
		head.add_child(eye)
		# Crisp angled anime sclera
		var sclera := MeshKit.box(eye, Vector3(0.078, 0.062, 0.020), Vector3.ZERO, _mat_white)
		sclera.rotation.z = -side * 0.10
		# Iris
		var iris := MeshKit.sphere(eye, 0.027, Vector3(side * -0.006, -0.002, -0.011), _mat_pupil, Vector3(0.88, 1.12, 0.42), 10, 6)
		# Specular shine dot
		MeshKit.sphere(eye, 0.009, Vector3(side * 0.006, 0.012, -0.020), _mat_white, Vector3.ONE, 6, 4)
		# Angled anime eyebrow
		var brow := MeshKit.box(head, Vector3(0.092, 0.022, 0.028), Vector3(side * 0.078, 0.214, -0.194), _mat_pupil)
		brow.rotation.z = -side * 0.22
		if side > 0:
			eye_l = eye
			iris_l = iris
			eye_rim_l = rim
			brow_l = brow
		else:
			eye_r = eye
			iris_r = iris
			eye_rim_r = rim
			brow_r = brow

	# SSJ3 pronounced brow ridge (visible only in ssj3)
	ssj3_brow = Node3D.new()
	ssj3_brow.name = "SSJ3Brow"
	ssj3_brow.visible = false
	head.add_child(ssj3_brow)
	MeshKit.box(ssj3_brow, Vector3(0.11, 0.034, 0.045), Vector3(-0.075, 0.225, -0.192), _mat_skin_dark).rotation.z = 0.22
	MeshKit.box(ssj3_brow, Vector3(0.11, 0.034, 0.045), Vector3(0.075, 0.225, -0.192), _mat_skin_dark).rotation.z = -0.22

	# Nose & swappable mouths
	MeshKit.cone(head, 0.020, 0.055, Vector3(0, 0.125, -0.205), _mat_skin_dark, Vector3(-1.35, 0, 0), 6, 0.006)
	mouth_smile = Node3D.new()
	mouth_smile.position = Vector3(0, 0.068, -0.188)
	head.add_child(mouth_smile)
	MeshKit.box(mouth_smile, Vector3(0.084, 0.016, 0.024), Vector3.ZERO, _mat_mouth)
	MeshKit.box(mouth_smile, Vector3(0.034, 0.014, 0.022), Vector3(-0.050, 0.010, 0.004), _mat_mouth).rotation.z = -0.45
	MeshKit.box(mouth_smile, Vector3(0.034, 0.014, 0.022), Vector3(0.050, 0.010, 0.004), _mat_mouth).rotation.z = 0.45

	mouth_fierce = Node3D.new()
	mouth_fierce.position = Vector3(0, 0.066, -0.188)
	mouth_fierce.visible = false
	head.add_child(mouth_fierce)
	MeshKit.box(mouth_fierce, Vector3(0.095, 0.044, 0.024), Vector3.ZERO, _mat_mouth)
	MeshKit.box(mouth_fierce, Vector3(0.080, 0.018, 0.026), Vector3(0, 0.010, -0.002), _mat_white)

	# Build all 5 hair styles
	_build_all_hair_styles()

	# --- Arms (with shoulders, muscular forearms, blue wristbands & fists)
	for side in [-1.0, 1.0]:
		var arm := _joint(torso, Vector3(side * 0.34, 0.41, 0), "ArmL" if side > 0 else "ArmR")
		var sh := MeshKit.sphere(arm, 0.118, Vector3(0, -0.01, 0), _mat_gi, Vector3(1.12, 0.94, 1.0))
		MeshKit.capsule(arm, 0.088, 0.34, Vector3(0, -0.16, 0), _mat_skin)
		var elbow := _joint(arm, Vector3(0, -0.29, 0), "ElbowL" if side > 0 else "ElbowR")
		var fa := MeshKit.capsule(elbow, 0.072, 0.30, Vector3(0, -0.13, 0), _mat_skin)
		# Classic Goku navy wristband
		MeshKit.cyl(elbow, 0.084, 0.082, 0.14, Vector3(0, -0.245, 0), _mat_blue, Vector3.ZERO, 12)
		# Fist
		MeshKit.sphere(elbow, 0.082, Vector3(0, -0.345, -0.01), _mat_skin, Vector3(0.95, 0.95, 1.08))
		if side > 0:
			arm_l = arm
			elbow_l = elbow
			gi_shoulder_l = sh
			forearm_l_mesh = fa
		else:
			arm_r = arm
			elbow_r = elbow
			gi_shoulder_r = sh
			forearm_r_mesh = fa

func _build_all_hair_styles() -> void:
	# 1. Base / Kaio-ken / UI Sign: Lush sculpted volumetric Goku anime hair
	var h_base := Node3D.new()
	h_base.name = "HairBase"
	head.add_child(h_base)
	hair_groups["base"] = h_base
	hair_meshes_by_style["base"] = []
	_add_hair_volume(h_base, "base", 0.228, Vector3(0.0, 0.245, 0.068), Vector3(1.04, 0.86, 0.98))
	_add_hair_volume(h_base, "base", 0.195, Vector3(0.0, 0.220, 0.130), Vector3(1.08, 0.88, 0.86))
	_add_hair_volume(h_base, "base", 0.135, Vector3(-0.135, 0.220, 0.055), Vector3(0.86, 0.88, 0.95))
	_add_hair_volume(h_base, "base", 0.135, Vector3(0.135, 0.220, 0.055), Vector3(0.86, 0.88, 0.95))
	var base_locks := [
		# Right sweeping plump locks (classic Goku 4-fan silhouette)
		[Vector3(0.10, 0.265, 0.015), Vector3(0.06, 0.0, -0.96), 0.135, 0.115, 0.36, 0.20, 0.0],
		[Vector3(0.145, 0.215, 0.045), Vector3(0.14, 0.18, -1.32), 0.125, 0.108, 0.34, 0.18, 0.0],
		[Vector3(0.135, 0.165, 0.095), Vector3(0.26, 0.34, -1.62), 0.115, 0.098, 0.29, 0.16, 0.0],
		[Vector3(0.075, 0.320, -0.025), Vector3(-0.20, 0.0, -0.52), 0.128, 0.112, 0.30, 0.18, 0.0],
		# Left sweeping plump locks (classic asymmetric 3-fan silhouette)
		[Vector3(-0.10, 0.275, 0.010), Vector3(0.06, 0.0, 0.92), 0.135, 0.115, 0.35, -0.18, 0.0],
		[Vector3(-0.145, 0.215, 0.045), Vector3(0.16, -0.18, 1.30), 0.125, 0.108, 0.33, -0.18, 0.0],
		[Vector3(-0.130, 0.160, 0.095), Vector3(0.26, -0.32, 1.62), 0.112, 0.095, 0.28, -0.15, 0.0],
		# Full rounded crown & back volume locks
		[Vector3(0.0, 0.335, 0.055), Vector3(0.55, 0.0, 0.0), 0.148, 0.125, 0.31, 0.06, 0.10],
		[Vector3(0.0, 0.235, 0.175), Vector3(1.18, 0.0, 0.0), 0.142, 0.120, 0.28, 0.04, 0.10],
		[Vector3(-0.085, 0.285, 0.135), Vector3(0.86, -0.24, 0.32), 0.128, 0.108, 0.28, -0.12, 0.0],
		[Vector3(0.085, 0.285, 0.135), Vector3(0.86, 0.24, -0.32), 0.128, 0.108, 0.28, 0.12, 0.0],
		# Soft sculpted bangs framing forehead cleanly above eyes
		[Vector3(0.045, 0.325, -0.135), Vector3(-1.72, 0.0, -0.28), 0.072, 0.058, 0.18, 0.12, 0.0],
		[Vector3(-0.045, 0.325, -0.135), Vector3(-1.70, 0.0, 0.28), 0.070, 0.056, 0.17, -0.12, 0.0],
		[Vector3(0.115, 0.295, -0.115), Vector3(-1.62, 0.0, -0.54), 0.066, 0.054, 0.16, 0.10, 0.0],
	]
	for s in base_locks:
		_add_hair_lock(h_base, "base", s[0], s[1], s[2], s[3], s[4], s[5], s[6])

	# 2. Super Saiyan / SSB: Iconic lush upswept flame-crown locks
	var h_ssj := Node3D.new()
	h_ssj.name = "HairSSJ"
	h_ssj.visible = false
	head.add_child(h_ssj)
	hair_groups["ssj"] = h_ssj
	hair_meshes_by_style["ssj"] = []
	_add_hair_volume(h_ssj, "ssj", 0.228, Vector3(0.0, 0.252, 0.068), Vector3(1.04, 0.88, 0.96))
	_add_hair_volume(h_ssj, "ssj", 0.195, Vector3(0.0, 0.235, 0.130), Vector3(1.06, 0.92, 0.86))
	var ssj_locks := [
		[Vector3(0.0, 0.335, 0.01), Vector3(0.20, 0.0, 0.0), 0.155, 0.132, 0.39, 0.04, 0.10],
		[Vector3(0.09, 0.315, -0.03), Vector3(-0.14, 0.0, -0.34), 0.142, 0.120, 0.37, 0.12, 0.0],
		[Vector3(-0.09, 0.315, -0.03), Vector3(-0.14, 0.0, 0.34), 0.142, 0.120, 0.37, -0.12, 0.0],
		[Vector3(0.145, 0.275, 0.025), Vector3(0.14, 0.0, -0.66), 0.130, 0.112, 0.34, 0.14, 0.0],
		[Vector3(-0.145, 0.275, 0.025), Vector3(0.14, 0.0, 0.66), 0.130, 0.112, 0.34, -0.14, 0.0],
		[Vector3(0.155, 0.215, 0.085), Vector3(0.32, 0.18, -1.02), 0.122, 0.102, 0.30, 0.12, 0.0],
		[Vector3(-0.155, 0.215, 0.085), Vector3(0.32, -0.18, 1.02), 0.122, 0.102, 0.30, -0.12, 0.0],
		[Vector3(0.0, 0.285, 0.135), Vector3(0.72, 0.0, 0.0), 0.148, 0.122, 0.35, 0.04, 0.10],
		[Vector3(0.085, 0.250, 0.170), Vector3(1.00, 0.20, -0.28), 0.124, 0.105, 0.30, 0.10, 0.0],
		[Vector3(-0.085, 0.250, 0.170), Vector3(1.00, -0.20, 0.28), 0.124, 0.105, 0.30, -0.10, 0.0],
		# Iconic golden forehead bangs
		[Vector3(0.052, 0.312, -0.145), Vector3(-2.00, 0.0, -0.22), 0.076, 0.060, 0.21, 0.10, 0.0],
		[Vector3(-0.058, 0.305, -0.145), Vector3(-1.95, 0.0, 0.30), 0.074, 0.058, 0.19, -0.10, 0.0],
	]
	for s in ssj_locks:
		_add_hair_lock(h_ssj, "ssj", s[0], s[1], s[2], s[3], s[4], s[5], s[6])

	# 3. SSJ2 / SSB Kaio-ken / MUI: Dramatic tall upswept locks + single fierce bang
	var h_ssj2 := Node3D.new()
	h_ssj2.name = "HairSSJ2"
	h_ssj2.visible = false
	head.add_child(h_ssj2)
	hair_groups["ssj2"] = h_ssj2
	hair_meshes_by_style["ssj2"] = []
	_add_hair_volume(h_ssj2, "ssj2", 0.226, Vector3(0.0, 0.256, 0.068), Vector3(1.02, 0.90, 0.96))
	_add_hair_volume(h_ssj2, "ssj2", 0.190, Vector3(0.0, 0.240, 0.125), Vector3(1.04, 0.94, 0.85))
	var ssj2_locks := [
		[Vector3(0.0, 0.345, -0.01), Vector3(0.10, 0.0, 0.0), 0.146, 0.126, 0.45, 0.04, 0.08],
		[Vector3(0.085, 0.335, -0.03), Vector3(-0.06, 0.0, -0.26), 0.135, 0.115, 0.42, 0.10, 0.0],
		[Vector3(-0.085, 0.335, -0.03), Vector3(-0.06, 0.0, 0.26), 0.135, 0.115, 0.42, -0.10, 0.0],
		[Vector3(0.140, 0.295, 0.015), Vector3(0.12, 0.0, -0.56), 0.124, 0.106, 0.38, 0.12, 0.0],
		[Vector3(-0.140, 0.295, 0.015), Vector3(0.12, 0.0, 0.56), 0.124, 0.106, 0.38, -0.12, 0.0],
		[Vector3(0.160, 0.230, 0.065), Vector3(0.28, 0.16, -0.94), 0.116, 0.098, 0.33, 0.10, 0.0],
		[Vector3(-0.160, 0.230, 0.065), Vector3(0.28, -0.16, 0.94), 0.116, 0.098, 0.33, -0.10, 0.0],
		[Vector3(0.0, 0.295, 0.135), Vector3(0.62, 0.0, 0.0), 0.140, 0.118, 0.38, 0.04, 0.08],
		[Vector3(0.082, 0.258, 0.172), Vector3(0.90, 0.18, -0.26), 0.118, 0.100, 0.32, 0.08, 0.0],
		[Vector3(-0.082, 0.258, 0.172), Vector3(0.90, -0.18, 0.26), 0.118, 0.100, 0.32, -0.08, 0.0],
		[Vector3(0.02, 0.318, -0.155), Vector3(-2.18, 0.0, -0.14), 0.072, 0.056, 0.22, 0.10, 0.0],
	]
	for s in ssj2_locks:
		_add_hair_lock(h_ssj2, "ssj2", s[0], s[1], s[2], s[3], s[4], s[5], s[6])

	# 4. SSJ3: Swept-back full crown + lush animated waist-length golden mane
	var h_ssj3 := Node3D.new()
	h_ssj3.name = "HairSSJ3"
	h_ssj3.visible = false
	head.add_child(h_ssj3)
	hair_groups["ssj3"] = h_ssj3
	hair_meshes_by_style["ssj3"] = []
	_add_hair_volume(h_ssj3, "ssj3", 0.236, Vector3(0.0, 0.250, 0.082), Vector3(1.06, 0.88, 0.98))
	var s3_crown := [
		[Vector3(0.0, 0.335, 0.02), Vector3(0.42, 0.0, 0.0), 0.165, 0.138, 0.40, 0.04, 0.12],
		[Vector3(0.11, 0.315, 0.02), Vector3(0.45, 0.0, -0.45), 0.148, 0.124, 0.37, 0.12, 0.0],
		[Vector3(-0.11, 0.315, 0.02), Vector3(0.45, 0.0, 0.45), 0.148, 0.124, 0.37, -0.12, 0.0],
		[Vector3(0.02, 0.318, -0.155), Vector3(-2.15, 0.0, -0.12), 0.075, 0.058, 0.21, 0.08, 0.0],
	]
	for s in s3_crown:
		_add_hair_lock(h_ssj3, "ssj3", s[0], s[1], s[2], s[3], s[4], s[5], s[6])
	mane_1 = _joint(h_ssj3, Vector3(0, 0.24, 0.20), "SSJ3Mane1")
	_add_hair_volume(mane_1, "ssj3", 0.25, Vector3(0, -0.22, 0.14), Vector3(1.20, 1.48, 0.74))
	_add_hair_lock(mane_1, "ssj3", Vector3(-0.16, -0.12, 0.14), Vector3(2.85, 0, 0.28), 0.132, 0.105, 0.40, -0.08, 0.0)
	_add_hair_lock(mane_1, "ssj3", Vector3(0.16, -0.12, 0.14), Vector3(2.85, 0, -0.28), 0.132, 0.105, 0.40, 0.08, 0.0)
	mane_2 = _joint(mane_1, Vector3(0, -0.42, 0.16), "SSJ3Mane2")
	_add_hair_volume(mane_2, "ssj3", 0.23, Vector3(0, -0.24, 0.06), Vector3(1.24, 1.55, 0.64))
	_add_hair_lock(mane_2, "ssj3", Vector3(-0.17, -0.18, 0.08), Vector3(3.0, 0, 0.22), 0.124, 0.098, 0.38, -0.08, 0.0)
	_add_hair_lock(mane_2, "ssj3", Vector3(0.17, -0.18, 0.08), Vector3(3.0, 0, -0.22), 0.124, 0.098, 0.38, 0.08, 0.0)
	mane_3 = _joint(mane_2, Vector3(0, -0.46, 0.06), "SSJ3Mane3")
	_add_hair_lock(mane_3, "ssj3", Vector3(0.0, 0.0, 0.02), Vector3(3.10, 0, 0.0), 0.175, 0.135, 0.48, 0.04, 0.0)
	_add_hair_lock(mane_3, "ssj3", Vector3(-0.13, -0.04, 0.02), Vector3(3.02, 0, 0.20), 0.132, 0.102, 0.42, -0.08, 0.0)
	_add_hair_lock(mane_3, "ssj3", Vector3(0.13, -0.04, 0.02), Vector3(3.02, 0, -0.20), 0.132, 0.102, 0.42, 0.08, 0.0)

	# 5. SSJ4: Wild shoulder-length plush black locks + sideburns
	var h_ssj4 := Node3D.new()
	h_ssj4.name = "HairSSJ4"
	h_ssj4.visible = false
	head.add_child(h_ssj4)
	hair_groups["ssj4"] = h_ssj4
	hair_meshes_by_style["ssj4"] = []
	_add_hair_volume(h_ssj4, "ssj4", 0.232, Vector3(0.0, 0.245, 0.075), Vector3(1.06, 0.88, 0.98))
	_add_hair_volume(h_ssj4, "ssj4", 0.205, Vector3(0.0, 0.165, 0.155), Vector3(1.12, 1.05, 0.80))
	var s4_locks := [
		[Vector3(0.14, 0.28, 0.00), Vector3(0.1, 0.0, -0.96), 0.142, 0.118, 0.36, 0.18, 0.0],
		[Vector3(-0.14, 0.28, 0.00), Vector3(0.1, 0.0, 0.96), 0.142, 0.118, 0.36, -0.18, 0.0],
		[Vector3(0.185, 0.18, 0.04), Vector3(0.2, 0.0, -1.78), 0.132, 0.110, 0.34, 0.14, 0.0],
		[Vector3(-0.185, 0.18, 0.04), Vector3(0.2, 0.0, 1.78), 0.132, 0.110, 0.34, -0.14, 0.0],
		[Vector3(0.0, 0.16, 0.19), Vector3(2.8, 0.0, 0.0), 0.175, 0.135, 0.48, 0.04, 0.08],
		[Vector3(0.15, 0.14, 0.15), Vector3(2.7, 0.2, -0.35), 0.142, 0.112, 0.42, 0.10, 0.0],
		[Vector3(-0.15, 0.14, 0.15), Vector3(2.7, -0.2, 0.35), 0.142, 0.112, 0.42, -0.10, 0.0],
		[Vector3(0.15, 0.20, -0.095), Vector3(-2.62, 0.0, -0.26), 0.092, 0.072, 0.30, 0.08, 0.0],
		[Vector3(-0.15, 0.20, -0.095), Vector3(-2.62, 0.0, 0.26), 0.092, 0.072, 0.30, -0.08, 0.0],
		[Vector3(0.0, 0.335, 0.04), Vector3(0.45, 0.0, 0.0), 0.148, 0.124, 0.34, 0.04, 0.08],
		[Vector3(0.06, 0.305, -0.145), Vector3(-1.90, 0.0, -0.22), 0.075, 0.058, 0.19, 0.08, 0.0],
	]
	for s in s4_locks:
		_add_hair_lock(h_ssj4, "ssj4", s[0], s[1], s[2], s[3], s[4], s[5], s[6])

	# 6. SSG: Sleek flame-crimson sculpted base silhouette
	var h_ssg := Node3D.new()
	h_ssg.name = "HairSSG"
	h_ssg.visible = false
	head.add_child(h_ssg)
	hair_groups["ssg"] = h_ssg
	hair_meshes_by_style["ssg"] = []
	_add_hair_volume(h_ssg, "ssg", 0.222, Vector3(0.0, 0.245, 0.068), Vector3(1.01, 0.84, 0.94))
	_add_hair_volume(h_ssg, "ssg", 0.188, Vector3(0.0, 0.222, 0.128), Vector3(1.04, 0.86, 0.84))
	for s in base_locks:
		_add_hair_lock(h_ssg, "ssg", s[0], s[1], float(s[2]) * 0.93, float(s[3]) * 0.93, float(s[4]) * 0.93, s[5], s[6])

# ---------------------------------------------------------------------------
# Flying Nimbus (aura/beam/blasts/spirit bomb live in HeroVfx)
# ---------------------------------------------------------------------------

func _build_nimbus() -> void:
	nimbus_cloud = Node3D.new()
	nimbus_cloud.name = "FlyingNimbus"
	nimbus_cloud.visible = false
	add_child(nimbus_cloud)
	var nm := MeshKit.toon(Color("ffe066"), Color("fff9cc"), 0.45, Color("ffc830"), 0.42, 0.0, 0.7)
	MeshKit.sphere(nimbus_cloud, 0.62, Vector3(0, -0.10, 0), nm, Vector3(1.25, 0.52, 1.65), 14, 7)
	MeshKit.sphere(nimbus_cloud, 0.44, Vector3(0.55, -0.04, 0.28), nm, Vector3(1.0, 0.58, 1.1), 12, 6)
	MeshKit.sphere(nimbus_cloud, 0.44, Vector3(-0.52, -0.04, 0.22), nm, Vector3(1.0, 0.58, 1.1), 12, 6)
	MeshKit.sphere(nimbus_cloud, 0.36, Vector3(0.12, 0.06, 0.85), nm, Vector3(0.85, 0.48, 1.45), 10, 6)
	MeshKit.sphere(nimbus_cloud, 0.32, Vector3(-0.18, 0.02, 1.25), nm, Vector3(0.75, 0.42, 1.25), 10, 6)

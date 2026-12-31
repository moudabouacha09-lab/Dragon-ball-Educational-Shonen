class_name CameraRig
extends Node3D

# True open-world third-person mouse-look orbit camera for Goku.
# Click viewport to capture mouse & aim/look freely (Alt / Esc releases).
# Right-drag / Z C / Q still work as fallback; wheel zooms; Left-click while captured fires Ki Blasts!

const MIN_DISTANCE := 4.8
const MAX_DISTANCE := 16.5
const MIN_PITCH := -0.95
const MAX_PITCH := 0.42
const AUTO_FOLLOW_DELAY := 2.4
const BASE_FOV := 60.0
const DASH_FOV := 69.0

var world = null
var target: Hero = null
var camera: Camera3D
var yaw := 0.0
var pitch := -0.26
var distance := 9.2
var sensitivity := 1.0
var auto_timer := 0.0
var input_enabled := true
var mouse_captured := false
var reduce_motion := false
var shake := 0.0
var dragging_camera := false
var initialised := false

func _ready() -> void:
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = BASE_FOV
	camera.near = 0.15
	camera.far = 2200.0
	camera.current = true
	add_child(camera)

func snap_to_target() -> void:
	if target == null:
		return
	initialised = false

func add_shake(amount: float) -> void:
	if not reduce_motion:
		shake = maxf(shake, amount)

func set_distance(value: float) -> void:
	distance = clampf(value, MIN_DISTANCE, MAX_DISTANCE)

func set_mouse_captured(captured: bool) -> void:
	if DisplayServer.get_name() == "headless":
		mouse_captured = false
		return
	mouse_captured = captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE

func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not enabled:
		dragging_camera = false
		set_mouse_captured(false)

func aim_direction() -> Vector3:
	var cp := cos(pitch)
	return Vector3(-sin(yaw) * cp, sin(pitch), -cos(yaw) * cp).normalized()

func aim_point(max_dist: float = 90.0) -> Vector3:
	var focus := target.global_position + Vector3(0.0, 1.65, 0.0) if target != null else global_position
	return focus + aim_direction() * max_dist

func _process(delta: float) -> void:
	if target == null or world == null:
		return
	if input_enabled:
		var turn := 0.0
		if Input.is_key_pressed(KEY_Z) or Input.is_key_pressed(KEY_Q):
			turn += 1.0
		if Input.is_key_pressed(KEY_C):
			turn -= 1.0
		if turn != 0.0:
			yaw += turn * 2.1 * delta * sensitivity
			auto_timer = AUTO_FOLLOW_DELAY
		if auto_timer > 0.0:
			auto_timer -= delta
		elif target.is_moving_fast() and not dragging_camera and not mouse_captured:
			yaw = lerp_angle(yaw, target.rotation.y, clampf(delta * 1.4, 0.0, 1.0))
	shake = maxf(0.0, shake - delta * 2.5)
	_update_view(delta)

func _update_view(delta: float) -> void:
	var focus := target.global_position + Vector3(0, 1.72, 0)
	var forward := aim_direction()
	var desired := focus - forward * distance
	var floor_y: float = world.ground_height(desired.x, desired.z) + 1.15
	if desired.y < floor_y:
		desired.y = floor_y
	var mid := focus - forward * (distance * 0.55)
	var mid_y: float = world.ground_height(mid.x, mid.z) + 1.0
	if mid.y < mid_y:
		desired.y += (mid_y - mid.y) * 1.4
	var weight := 1.0 if not initialised else clampf(delta * 12.0, 0.0, 1.0)
	if initialised:
		global_position = global_position.lerp(desired, weight)
	else:
		global_position = desired
		initialised = true
	if shake > 0.0:
		var t := Time.get_ticks_msec() * 0.001
		global_position += Vector3(sin(t * 61.0), cos(t * 47.0), sin(t * 53.0)) * shake * 0.14
	look_at(focus + forward * 3.5, Vector3.UP)

	# Dynamic anime FOV kick on dash / turbo flight / Kamehameha
	if camera != null and not reduce_motion:
		var goal_fov := BASE_FOV
		if target.burst_timer > 0.25 or target.transform_flash > 0.2:
			goal_fov = BASE_FOV - 3.5
		elif target.dash_active or (target.is_flying and target.horizontal_velocity.length() > 14.0):
			goal_fov = DASH_FOV
		camera.fov = lerpf(camera.fov, goal_fov, clampf(delta * 6.0, 0.0, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and (ke.keycode == KEY_ESCAPE or ke.keycode == KEY_ALT):
			set_mouse_captured(false)
			return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			dragging_camera = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			distance = clampf(distance - 0.85, MIN_DISTANCE, MAX_DISTANCE)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			distance = clampf(distance + 0.85, MIN_DISTANCE, MAX_DISTANCE)
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if not mouse_captured and DisplayServer.get_name() != "headless":
				set_mouse_captured(true)
			elif target != null and target.has_method("fire_ki_blast"):
				target.fire_ki_blast()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mouse_captured or dragging_camera:
			yaw -= mm.relative.x * 0.0042 * sensitivity
			pitch = clampf(pitch - mm.relative.y * 0.0032 * sensitivity, MIN_PITCH, MAX_PITCH)
			auto_timer = AUTO_FOLLOW_DELAY

func facing_yaw() -> float:
	return yaw

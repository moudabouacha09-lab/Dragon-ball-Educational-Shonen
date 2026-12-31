class_name MeshKit
extends RefCounted

# Procedural-geometry & stylized material helpers shared by Goku, landmarks and props.

const ARABIC_FONT_PATH := "res://assets/NotoNaskhArabic-Regular.ttf"

static var _materials: Dictionary = {}
static var _font: Font = null

static func font() -> Font:
	if _font == null:
		_font = load(ARABIC_FONT_PATH) as Font
	return _font

static func mat(color: Color, roughness: float = 0.85, metallic: float = 0.0, emission: Color = Color(0, 0, 0), emission_energy: float = 0.0, unshaded: bool = false, alpha: float = 1.0, additive: bool = false, cull_disabled: bool = false, vertex_color: bool = false) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f|%s|%.2f|%s|%s|%s|%.2f" % [color.to_html(true), roughness, metallic, emission.to_html(true), emission_energy, unshaded, alpha, additive, cull_disabled, vertex_color, color.a]
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	var base := color.srgb_to_linear() if not unshaded else color
	m.albedo_color = Color(base.r, base.g, base.b, color.a * alpha)
	m.roughness = roughness
	m.metallic = metallic
	m.metallic_specular = 0.4
	if emission_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission.srgb_to_linear() if not unshaded else emission
		m.emission_energy_multiplier = emission_energy
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alpha < 0.999 or additive or color.a < 0.999:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if cull_disabled:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if vertex_color:
		m.vertex_color_use_as_albedo = true
	_materials[key] = m
	return m

static func toon(color: Color, rim_color: Color = Color("fff6dc"), rim_strength: float = 0.24, emission: Color = Color(0, 0, 0), emission_energy: float = 0.0, metallic: float = 0.0, roughness: float = 0.55) -> ShaderMaterial:
	return ShadersKit.toon_material(color, rim_color, rim_strength, emission, emission_energy, metallic, roughness)

static func textured_toon(color: Color, tex_name: String, uv_scale: float = 0.22, tex_strength: float = 0.48, rim_color: Color = Color("fff6dc"), rim_strength: float = 0.14, emission: Color = Color(0, 0, 0), emission_energy: float = 0.0, metallic: float = 0.0, roughness: float = 0.65, world_triplanar: bool = true) -> ShaderMaterial:
	return ShadersKit.toon_material(color, rim_color, rim_strength, emission, emission_energy, metallic, roughness, false, Color(0.50, 0.48, 0.66), TextureKit.get_tex(tex_name), uv_scale, world_triplanar, tex_strength)

static func aura_mat(inner_color: Color, outer_color: Color, speed: float = 3.2, alpha_strength: float = 0.58) -> ShaderMaterial:
	return ShadersKit.aura_material(inner_color, outer_color, speed, alpha_strength)

static func glow(color: Color, energy: float = 1.0, alpha: float = 1.0, additive: bool = false) -> StandardMaterial3D:
	return mat(color, 0.5, 0.0, color, energy, true, alpha, additive)

static func _add(parent: Node, instance: MeshInstance3D, pos: Vector3, rot: Vector3, name: String = "") -> MeshInstance3D:
	if name != "":
		instance.name = name
	instance.position = pos
	instance.rotation = rot
	parent.add_child(instance)
	return instance

static func box(parent: Node, size: Vector3, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO, name: String = "") -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	return _add(parent, mi, pos, rot, name)

static func cyl(parent: Node, radius_bottom: float, radius_top: float, height: float, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO, radial: int = 16, name: String = "") -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius_bottom
	mesh.top_radius = radius_top
	mesh.height = height
	mesh.radial_segments = radial
	mesh.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	return _add(parent, mi, pos, rot, name)

static func cone(parent: Node, radius: float, height: float, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO, radial: int = 12, top_radius: float = 0.02, name: String = "") -> MeshInstance3D:
	return cyl(parent, radius, top_radius, height, pos, material, rot, radial, name)

static func sphere(parent: Node, radius: float, pos: Vector3, material: Material, scale: Vector3 = Vector3.ONE, radial: int = 16, rings: int = 8, name: String = "") -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = radial
	mesh.rings = rings
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.scale = scale
	return _add(parent, mi, pos, Vector3.ZERO, name)

static func capsule(parent: Node, radius: float, height: float, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO, radial: int = 12, rings: int = 4, name: String = "") -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	mesh.radial_segments = radial
	mesh.rings = rings
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	return _add(parent, mi, pos, rot, name)

static func torus(parent: Node, inner_radius: float, outer_radius: float, pos: Vector3, material: Material, rot: Vector3 = Vector3.ZERO, rings: int = 24, ring_segments: int = 10, name: String = "") -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_radius
	mesh.outer_radius = outer_radius
	mesh.rings = rings
	mesh.ring_segments = ring_segments
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	return _add(parent, mi, pos, rot, name)

static func curved_spike(parent: Node3D, base: Vector3, rot: Vector3, radius: float, height: float, material: Material, bend: float = 0.16, radial: int = 6) -> MeshInstance3D:
	# Builds a sculpted 4-ring tapered anime hair spike that bends smoothly toward +X.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 4
	var ring_pts: Array = []
	for r in range(rings):
		var t := float(r) / float(rings - 1)
		var y := height * t
		var x_off := bend * height * t * t
		var rad := radius * pow(1.0 - t, 0.88)
		if r == rings - 1:
			rad = maxf(0.008, radius * 0.04)
		var pts: Array = []
		for i in range(radial):
			var a := TAU * float(i) / float(radial)
			# Slightly flatten along Z for crisp anime hair blade silhouette.
			pts.append(Vector3(cos(a) * rad + x_off, y, sin(a) * rad * 0.72))
		ring_pts.append(pts)
	for r in range(rings - 1):
		var a_ring: Array = ring_pts[r]
		var b_ring: Array = ring_pts[r + 1]
		for i in range(radial):
			var ni := (i + 1) % radial
			var v0: Vector3 = a_ring[i]
			var v1: Vector3 = a_ring[ni]
			var v2: Vector3 = b_ring[ni]
			var v3: Vector3 = b_ring[i]
			st.add_vertex(v0)
			st.add_vertex(v2)
			st.add_vertex(v1)
			st.add_vertex(v0)
			st.add_vertex(v3)
			st.add_vertex(v2)
	# Close base cap
	var center := Vector3.ZERO
	var base_ring: Array = ring_pts[0]
	for i in range(radial):
		var ni := (i + 1) % radial
		st.add_vertex(center)
		st.add_vertex(base_ring[i])
		st.add_vertex(base_ring[ni])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	return _add(parent, mi, base, rot)

static func hair_lock(parent: Node3D, base: Vector3, rot_euler: Vector3, width: float, depth: float, length: float, material: Material, bend_x: float = 0.16, bend_z: float = 0.0, radial: int = 10, rings: int = 7) -> MeshInstance3D:
	# Smooth, plump volumetric anime hair lock with rounded almond cross-section,
	# full root swell, gentle quadratic curve, and soft sculpted tip (zero sharp spikes).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_pts: Array = []
	for r in range(rings):
		var t := float(r) / float(rings - 1)
		var y := length * t
		var x_off := bend_x * length * t * t
		var z_off := bend_z * length * t * t
		# Plump profile: swells from 0.80 at root -> 1.08 at t=0.28 -> softly tapers to 0.09 at tip
		var profile: float = sin(t * PI * 0.90 + 0.30)
		if t > 0.62:
			var tk := (t - 0.62) / 0.38
			profile *= (1.0 - tk * tk * 0.88)
		profile = maxf(0.08, profile * 1.06)
		var rx := width * profile
		var rz := depth * profile
		var pts: Array = []
		for i in range(radial):
			var a := TAU * float(i) / float(radial)
			# Gently rounded almond silhouette (softened fullness, not a razor diamond)
			var ca := cos(a)
			var sa := sin(a)
			var puff := 1.0 + 0.08 * (1.0 - absf(sa))
			pts.append(Vector3(ca * rx * puff + x_off, y, sa * rz + z_off))
		ring_pts.append(pts)
	for r in range(rings - 1):
		var a_ring: Array = ring_pts[r]
		var b_ring: Array = ring_pts[r + 1]
		for i in range(radial):
			var ni := (i + 1) % radial
			var v0: Vector3 = a_ring[i]
			var v1: Vector3 = a_ring[ni]
			var v2: Vector3 = b_ring[ni]
			var v3: Vector3 = b_ring[i]
			st.add_vertex(v0)
			st.add_vertex(v2)
			st.add_vertex(v1)
			st.add_vertex(v0)
			st.add_vertex(v3)
			st.add_vertex(v2)
	# Soft rounded tip cap
	var tip_center := Vector3(bend_x * length, length + minf(width, depth) * 0.22, bend_z * length)
	var top_ring: Array = ring_pts[rings - 1]
	for i in range(radial):
		var ni := (i + 1) % radial
		st.add_vertex(top_ring[i])
		st.add_vertex(tip_center)
		st.add_vertex(top_ring[ni])
	# Smooth root cap
	var base_center := Vector3(0.0, -minf(width, depth) * 0.25, 0.0)
	var bot_ring: Array = ring_pts[0]
	for i in range(radial):
		var ni := (i + 1) % radial
		st.add_vertex(base_center)
		st.add_vertex(bot_ring[i])
		st.add_vertex(bot_ring[ni])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	return _add(parent, mi, base, rot_euler)

static func fluted_aura_shell(parent: Node3D, radius: float, height: float, pos: Vector3, material: Material, flutes: int = 9, radial: int = 36, rings: int = 14) -> MeshInstance3D:
	# Organic undulating Dragon Ball Ki flame shell (zero straight traffic-cone silhouette).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring_pts: Array = []
	var ring_uvs: Array = []
	for r in range(rings):
		var v := float(r) / float(rings - 1)
		var y := height * v
		# Swells softly around chest/shoulders then tapers into flickering flame wisps
		var env := 0.86 + 0.34 * sin(v * PI * 0.82) - 0.56 * pow(v, 2.2)
		var pts: Array = []
		var uvs: Array = []
		for i in range(radial + 1):
			var u := float(i) / float(radial)
			var a := u * TAU
			var lobe := 0.88 + 0.16 * sin(a * float(flutes) + v * 3.8) + 0.09 * cos(a * float(flutes - 3) - v * 5.2)
			var rad := maxf(0.10, radius * env * lobe)
			var peak_lift := maxf(0.0, sin(a * float(flutes) * 1.0 + 0.6)) * 0.34 * v * v
			pts.append(Vector3(cos(a) * rad, y + peak_lift, sin(a) * rad))
			uvs.append(Vector2(u, v))
		ring_pts.append(pts)
		ring_uvs.append(uvs)
	for r in range(rings - 1):
		var a_pts: Array = ring_pts[r]
		var b_pts: Array = ring_pts[r + 1]
		var a_uvs: Array = ring_uvs[r]
		var b_uvs: Array = ring_uvs[r + 1]
		for i in range(radial):
			var ni := i + 1
			st.set_uv(a_uvs[i]); st.add_vertex(a_pts[i])
			st.set_uv(b_uvs[ni]); st.add_vertex(b_pts[ni])
			st.set_uv(a_uvs[ni]); st.add_vertex(a_pts[ni])
			st.set_uv(a_uvs[i]); st.add_vertex(a_pts[i])
			st.set_uv(b_uvs[i]); st.add_vertex(b_pts[i])
			st.set_uv(b_uvs[ni]); st.add_vertex(b_pts[ni])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	return _add(parent, mi, pos, Vector3.ZERO)

static func zigzag_bolt(parent: Node3D, material: Material, segments: int = 4, height: float = 0.72, width: float = 0.032) -> MeshInstance3D:
	# Builds a crisp jagged multi-segment lightning bolt (never a straight bar).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array = []
	for i in range(segments + 1):
		var t := float(i) / float(segments)
		var ox := 0.0 if (i == 0 or i == segments) else ((0.14 if i % 2 == 1 else -0.14) * (0.7 + 0.3 * sin(float(i) * 1.9)))
		var oz := 0.0 if (i == 0 or i == segments) else ((0.06 if i % 2 == 0 else -0.06))
		pts.append(Vector3(ox, t * height - height * 0.5, oz))
	for i in range(segments):
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var side := Vector3(width * 0.5, 0.0, 0.0)
		var side_z := Vector3(0.0, 0.0, width * 0.5)
		st.add_vertex(p0 - side); st.add_vertex(p1 + side); st.add_vertex(p0 + side)
		st.add_vertex(p0 - side); st.add_vertex(p1 - side); st.add_vertex(p1 + side)
		st.add_vertex(p0 - side_z); st.add_vertex(p1 + side_z); st.add_vertex(p0 + side_z)
		st.add_vertex(p0 - side_z); st.add_vertex(p1 - side_z); st.add_vertex(p1 + side_z)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	parent.add_child(mi)
	return mi

static func label3d(parent: Node, text: String, pos: Vector3, size: int = 64, pixel_size: float = 0.006, color: Color = Color.WHITE, arabic: bool = false, billboard: bool = true, rot: Vector3 = Vector3.ZERO, outline: int = 10, outline_color: Color = Color(0.02, 0.05, 0.1, 1.0), no_depth: bool = false, name: String = "") -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = pixel_size
	label.modulate = color
	label.outline_size = outline
	label.outline_modulate = outline_color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED if billboard else BaseMaterial3D.BILLBOARD_DISABLED
	label.shaded = false
	label.double_sided = true
	label.no_depth_test = no_depth
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	if arabic:
		label.font = font()
	if name != "":
		label.name = name
	label.position = pos
	label.rotation = rot
	parent.add_child(label)
	return label

static func beam_transform(p1: Vector3, p2: Vector3, thickness: float, depth: float = -1.0) -> Transform3D:
	var delta := p2 - p1
	var length := delta.length()
	if length < 0.001:
		return Transform3D(Basis.IDENTITY, p1)
	var dir := delta / length
	var up := Vector3.UP
	var quat := Quaternion(up, dir)
	if dir.dot(up) < -0.9999:
		quat = Quaternion(Vector3.RIGHT, PI)
	var basis := Basis(quat).scaled_local(Vector3(thickness, length, thickness if depth <= 0.0 else depth))
	return Transform3D(basis, (p1 + p2) * 0.5)

static func multimesh(parent: Node, mesh: Mesh, material: Material, transforms: Array, name: String = "", cast_shadow: bool = true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.name = name
	if not cast_shadow:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi

static func no_shadow(mi: GeometryInstance3D) -> GeometryInstance3D:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

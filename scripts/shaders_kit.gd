class_name ShadersKit
extends RefCounted

# Balanced anime/cel shaders tuned specifically for Godot 4.8 GL Compatibility.
# Engineered so sunlit surfaces stay vivid and saturated with crisp shadows — never blown out.

const TOON_CODE := """
shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.50, 0.48, 0.66, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.84, 1.0);
uniform float rim_strength = 0.09;
uniform float rim_power = 3.8;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy = 0.0;
uniform float metallic = 0.0;
uniform float roughness = 0.60;
uniform float cel_threshold = 0.12;
uniform float cel_softness = 0.12;
uniform bool use_vertex_color = false;
uniform float spec_strength = 0.14;
uniform sampler2D albedo_tex : source_color, repeat_enable;
uniform bool use_texture = false;
uniform float uv_scale = 1.0;
uniform bool world_triplanar = true;
uniform float tex_strength = 0.42;

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 base = albedo_color.rgb;
	if (use_vertex_color) {
		base *= COLOR.rgb;
	}
	if (use_texture) {
		vec3 tex_rgb;
		if (world_triplanar) {
			vec3 bw = abs(wnorm);
			bw = max(bw - 0.15, vec3(0.0));
			bw /= max(bw.x + bw.y + bw.z, 0.0001);
			vec3 tx = texture(albedo_tex, wpos.zy * uv_scale).rgb;
			vec3 ty = texture(albedo_tex, wpos.xz * uv_scale).rgb;
			vec3 tz = texture(albedo_tex, wpos.xy * uv_scale).rgb;
			tex_rgb = tx * bw.x + ty * bw.y + tz * bw.z;
		} else {
			tex_rgb = texture(albedo_tex, UV * uv_scale).rgb;
		}
		base = mix(base, base * tex_rgb * 1.16, tex_strength);
	}
	ALBEDO = base;
	METALLIC = metallic;
	ROUGHNESS = roughness;
	EMISSION = emission_color.rgb * emission_energy;
	float ndv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(max(1.0 - ndv, 0.0001), rim_power) * rim_strength;
	EMISSION += rim_color.rgb * rim * base;
}

void light() {
	float ndl = dot(normalize(NORMAL), normalize(LIGHT));
	float cel = smoothstep(cel_threshold - cel_softness, cel_threshold + cel_softness, ndl);
	vec3 lit = mix(shadow_tint.rgb, vec3(0.96, 0.94, 0.90), cel);
	DIFFUSE_LIGHT += lit * LIGHT_COLOR * ATTENUATION * 0.44;
	vec3 half_vec = normalize(LIGHT + VIEW);
	float ndh = max(dot(normalize(NORMAL), half_vec), 0.0);
	float spec_band = smoothstep(0.92 - roughness * 0.18, 0.96 - roughness * 0.14, ndh);
	float sp = spec_band * (spec_strength + metallic * 0.35) * cel;
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * sp;
}
"""

const TERRAIN_CODE := """
shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform vec4 cliff_color : source_color = vec4(0.46, 0.41, 0.36, 1.0);
uniform vec4 sand_color : source_color = vec4(0.84, 0.72, 0.48, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.48, 0.50, 0.68, 1.0);
uniform float water_level = 0.0;
uniform float shore_height = 2.8;
uniform sampler2D grass_tex : source_color, repeat_enable;
uniform sampler2D sand_tex : source_color, repeat_enable;
uniform sampler2D rock_tex : source_color, repeat_enable;
uniform bool use_textures = false;

varying vec3 wpos;
varying vec3 wnorm;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float n1 = vnoise(wpos.xz * 0.14);
	float n2 = vnoise(wpos.xz * 0.55);
	float detail = 0.84 + n1 * 0.14 + n2 * 0.06;
	vec3 col = COLOR.rgb * detail * 0.88;

	if (use_textures) {
		vec3 g_t = texture(grass_tex, wpos.xz * 0.075).rgb;
		col = mix(col, col * (0.65 + g_t * 0.72), 0.52);
	}

	float slope = 1.0 - clamp(wnorm.y, 0.0, 1.0);
	float rock_mask = smoothstep(0.14, 0.34, slope);
	vec3 rock = cliff_color.rgb * (0.85 + n2 * 0.25);
	if (use_textures) {
		vec3 bw = abs(wnorm);
		bw /= max(bw.x + bw.y + bw.z, 0.0001);
		vec3 rt = texture(rock_tex, wpos.zy * 0.07).rgb * bw.x
			+ texture(rock_tex, wpos.xz * 0.07).rgb * bw.y
			+ texture(rock_tex, wpos.xy * 0.07).rgb * bw.z;
		rock = mix(rock, rt * 0.92, 0.72);
	}
	col = mix(col, rock, rock_mask);

	float shore_mask = 1.0 - smoothstep(water_level + 0.3, shore_height, wpos.y);
	vec3 sand = sand_color.rgb * (0.90 + n2 * 0.10);
	if (use_textures) {
		vec3 st = texture(sand_tex, wpos.xz * 0.085).rgb;
		sand = mix(sand, st * 0.98, 0.65);
	}
	col = mix(col, sand, shore_mask * 0.85);
	float wet_mask = 1.0 - smoothstep(water_level - 0.1, water_level + 0.65, wpos.y);
	col = mix(col, col * 0.68, wet_mask * 0.55);

	ALBEDO = col;
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
}

void light() {
	float ndl = dot(normalize(NORMAL), normalize(LIGHT));
	float cel = smoothstep(-0.02, 0.24, ndl);
	vec3 lit = mix(shadow_tint.rgb, vec3(0.95, 0.93, 0.88), cel);
	DIFFUSE_LIGHT += lit * LIGHT_COLOR * ATTENUATION * 0.45;
}
"""

const WATER_CODE := """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque, unshaded;

uniform vec4 shallow_color : source_color = vec4(0.14, 0.62, 0.82, 1.0);
uniform vec4 deep_color : source_color = vec4(0.04, 0.26, 0.56, 1.0);
uniform vec4 foam_color : source_color = vec4(0.88, 0.97, 1.0, 1.0);
uniform float wave_scale = 0.095;
uniform float wave_speed = 0.72;
uniform float opacity = 0.92;
uniform float foam_amount = 0.24;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(wpos.x * 0.08 + TIME * 1.1) * 0.06 + cos(wpos.z * 0.09 - TIME * 0.9) * 0.05;
}

void fragment() {
	float w1 = sin(wpos.x * wave_scale + TIME * wave_speed + sin(wpos.z * wave_scale * 0.85) * 1.8);
	float w2 = sin(wpos.z * wave_scale * 1.32 - TIME * wave_speed * 0.9 + wpos.x * 0.035);
	float w = w1 * 0.5 + w2 * 0.5;

	float c1 = sin(wpos.x * wave_scale * 2.7 + wpos.z * wave_scale * 1.6 + TIME * 1.25);
	float c2 = cos(wpos.z * wave_scale * 2.3 - wpos.x * wave_scale * 1.9 - TIME * 1.05);
	float caustics = smoothstep(0.68, 0.96, c1 * c2);

	float crest = smoothstep(0.56, 0.96, w);
	float bands = 0.5 + 0.5 * sin(w * 4.2 + TIME * 0.6);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, 0.34 + 0.42 * bands);
	col += vec3(0.28, 0.56, 0.68) * caustics * 0.24;
	col = mix(col, foam_color.rgb, crest * foam_amount);

	ALBEDO = col;
	ALPHA = mix(opacity, 1.0, crest * 0.45);
}
"""

const FOLIAGE_CODE := """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 albedo_color : source_color = vec4(0.24, 0.62, 0.26, 1.0);
uniform vec4 tip_color : source_color = vec4(0.42, 0.78, 0.34, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.36, 0.48, 0.56, 1.0);
uniform float sway_strength = 0.12;
uniform float sway_speed = 1.9;

varying float h_factor;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y * 0.45 + 0.45, 0.0, 1.0);
	h_factor = h;
	float wave = sin(TIME * sway_speed + w.x * 0.37 + w.z * 0.29);
	float gust = cos(TIME * sway_speed * 0.7 + w.x * 0.21 - w.z * 0.33);
	VERTEX.x += wave * sway_strength * h;
	VERTEX.z += gust * sway_strength * 0.65 * h;
}

void fragment() {
	ALBEDO = mix(albedo_color.rgb, tip_color.rgb, h_factor * 0.65);
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
}

void light() {
	float ndl = dot(normalize(NORMAL), normalize(LIGHT));
	float cel = smoothstep(-0.04, 0.22, ndl);
	vec3 lit = mix(shadow_tint.rgb, vec3(0.95, 0.94, 0.88), cel);
	DIFFUSE_LIGHT += lit * LIGHT_COLOR * ATTENUATION * 0.46;
}
"""

const AURA_CODE := """
shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never;

uniform vec4 inner_color : source_color = vec4(1.0, 0.94, 0.55, 1.0);
uniform vec4 outer_color : source_color = vec4(1.0, 0.62, 0.12, 1.0);
uniform float speed = 3.2;
uniform float alpha_strength = 0.22;
uniform float noise_scale = 8.0;

void vertex() {
	float flame_mask = smoothstep(0.08, 0.85, UV.y);
	float w = sin(VERTEX.y * 4.5 - TIME * (speed * 2.3) + UV.x * 31.4159) * 0.055;
	float w2 = cos(VERTEX.y * 7.2 - TIME * (speed * 3.1) - UV.x * 18.8495) * 0.032;
	float pulse = (w + w2) * flame_mask;
	VERTEX.x += NORMAL.x * pulse;
	VERTEX.z += NORMAL.z * pulse;
}

void fragment() {
	float v = UV.y;
	float u = UV.x;
	float t = TIME * speed;
	float w1 = sin(u * 25.1327 + t * 1.45 - v * noise_scale);
	float w2 = cos(u * 43.9823 - t * 1.85 + v * noise_scale * 1.7);
	float w3 = sin(u * 12.5663 + v * 14.0 - t * 2.2);
	float flame = clamp(0.5 + 0.26 * w1 + 0.16 * w2 + 0.14 * w3, 0.0, 1.0);
	float tongues = smoothstep(0.24, 0.84, flame * (1.15 - v * 0.42));

	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = pow(max(1.0 - ndv, 0.0001), 1.65);
	float vert_fade = smoothstep(0.0, 0.14, v) * smoothstep(1.0, 0.18, v);
	float tip_cut = smoothstep(0.98, 0.52, v + (1.0 - flame) * 0.36);

	vec3 col = mix(outer_color.rgb, inner_color.rgb, clamp(tongues * 0.65 + (1.0 - v) * 0.25, 0.0, 1.0));
	float a = clamp((0.20 + tongues * 0.80) * (0.28 + fresnel * 0.72) * vert_fade * tip_cut * alpha_strength * 2.6, 0.0, 0.72);
	ALBEDO = col;
	ALPHA = a;
}
"""

static var _toon_shader: Shader = null
static var _terrain_shader: Shader = null
static var _water_shader: Shader = null
static var _foliage_shader: Shader = null
static var _aura_shader: Shader = null
static var _cache: Dictionary = {}

static func _get_shader(key: String, code: String) -> Shader:
	match key:
		"toon":
			if _toon_shader == null:
				_toon_shader = Shader.new()
				_toon_shader.code = code
			return _toon_shader
		"terrain":
			if _terrain_shader == null:
				_terrain_shader = Shader.new()
				_terrain_shader.code = code
			return _terrain_shader
		"water":
			if _water_shader == null:
				_water_shader = Shader.new()
				_water_shader.code = code
			return _water_shader
		"foliage":
			if _foliage_shader == null:
				_foliage_shader = Shader.new()
				_foliage_shader.code = code
			return _foliage_shader
		"aura":
			if _aura_shader == null:
				_aura_shader = Shader.new()
				_aura_shader.code = code
			return _aura_shader
	var s := Shader.new()
	s.code = code
	return s

static func toon_material(
	color: Color,
	rim_color: Color = Color("fff6dc"),
	rim_strength: float = 0.09,
	emission: Color = Color(0, 0, 0),
	emission_energy: float = 0.0,
	metallic: float = 0.0,
	roughness: float = 0.60,
	vertex_color: bool = false,
	shadow_tint: Color = Color(0.50, 0.48, 0.66),
	tex: Texture2D = null,
	uv_scale: float = 0.25,
	world_triplanar: bool = true,
	tex_strength: float = 0.46
) -> ShaderMaterial:
	var tex_id := tex.get_rid().get_id() if tex != null else 0
	var key := "toon|%s|%s|%.2f|%s|%.2f|%.2f|%.2f|%s|%s|%d|%.2f|%s|%.2f" % [
		color.to_html(true), rim_color.to_html(true), rim_strength,
		emission.to_html(true), emission_energy, metallic, roughness,
		vertex_color, shadow_tint.to_html(true), tex_id, uv_scale, world_triplanar, tex_strength
	]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = _get_shader("toon", TOON_CODE)
	m.set_shader_parameter("albedo_color", color)
	m.set_shader_parameter("shadow_tint", shadow_tint)
	m.set_shader_parameter("rim_color", rim_color)
	m.set_shader_parameter("rim_strength", rim_strength)
	m.set_shader_parameter("emission_color", emission)
	m.set_shader_parameter("emission_energy", emission_energy)
	m.set_shader_parameter("metallic", metallic)
	m.set_shader_parameter("roughness", roughness)
	m.set_shader_parameter("use_vertex_color", vertex_color)
	if tex != null:
		m.set_shader_parameter("albedo_tex", tex)
		m.set_shader_parameter("use_texture", true)
		m.set_shader_parameter("uv_scale", uv_scale)
		m.set_shader_parameter("world_triplanar", world_triplanar)
		m.set_shader_parameter("tex_strength", tex_strength)
	else:
		m.set_shader_parameter("use_texture", false)
	_cache[key] = m
	return m

static func terrain_material() -> ShaderMaterial:
	var key := "terrain|main"
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = _get_shader("terrain", TERRAIN_CODE)
	var g := TextureKit.get_tex("grass_meadow")
	var s := TextureKit.get_tex("sand_desert")
	var r := TextureKit.get_tex("cliff_rock")
	if g != null and s != null and r != null:
		m.set_shader_parameter("grass_tex", g)
		m.set_shader_parameter("sand_tex", s)
		m.set_shader_parameter("rock_tex", r)
		m.set_shader_parameter("use_textures", true)
	else:
		m.set_shader_parameter("use_textures", false)
	_cache[key] = m
	return m

static func water_material(shallow: Color, deep: Color, foam: Color, opacity: float = 0.92, foam_amount: float = 0.24, wave_scale: float = 0.095) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _get_shader("water", WATER_CODE)
	m.set_shader_parameter("shallow_color", shallow)
	m.set_shader_parameter("deep_color", deep)
	m.set_shader_parameter("foam_color", foam)
	m.set_shader_parameter("opacity", opacity)
	m.set_shader_parameter("foam_amount", foam_amount)
	m.set_shader_parameter("wave_scale", wave_scale)
	return m

static func foliage_material(color: Color, tip_color: Color = Color(), sway_strength: float = 0.12) -> ShaderMaterial:
	var tip := tip_color if tip_color.a > 0.0 and (tip_color.r > 0.0 or tip_color.g > 0.0 or tip_color.b > 0.0) else color.lightened(0.22)
	var key := "foliage|%s|%s|%.2f" % [color.to_html(true), tip.to_html(true), sway_strength]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = _get_shader("foliage", FOLIAGE_CODE)
	m.set_shader_parameter("albedo_color", color)
	m.set_shader_parameter("tip_color", tip)
	m.set_shader_parameter("sway_strength", sway_strength)
	_cache[key] = m
	return m

static func aura_material(inner_color: Color, outer_color: Color, speed: float = 3.2, alpha_strength: float = 0.24) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _get_shader("aura", AURA_CODE)
	m.set_shader_parameter("inner_color", inner_color)
	m.set_shader_parameter("outer_color", outer_color)
	m.set_shader_parameter("speed", speed)
	m.set_shader_parameter("alpha_strength", alpha_strength)
	return m

extends Node3D
class_name World
# The forest: procedural terrain, instanced trees, dusk/night cycle, landmarks,
# campfires, enemy spawning, fire patches, the dragon.

signal landmark_reached(name: String)
signal dragon_cornered

const HALF := 260.0
const CELLS := 200
const STEP := 2.6
const MOON_DIR := Vector3(0.5883, 0.2941, 0.7532)
const CLEAR := {"start": 16.0, "chapel": 24.0, "mill": 22.0, "bridge": 10.0, "shrine": 26.0, "hill": 32.0}

var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()
var clear_noise := FastNoiseLite.new()
var env: Environment
var sky_mat: PhysicalSkyMaterial
var sun: DirectionalLight3D
var moon: DirectionalLight3D
var moon_mesh: MeshInstance3D
var moon_mat: ShaderMaterial
var star_dome: MeshInstance3D
var star_mat: ShaderMaterial
var star_tex: ImageTexture
var star_tex_dim: ImageTexture
var player: Player
var enemies: Array = []
var dragon: Dragon = null
var landmarks := {}
var flat_spots: Array = []
var path_points: Array = []
var campfires: Array = []
var campfires_extra: Array = []
var fire_patches: Array = []
var phase := "dusk"
var phase_t := 0.0
var night := 0.0
var night_rate := 1.0 / 14.0
var dusk_len := 150.0
var night_len := 240.0
var locked := false
var lock_value := 1.0
var red_tint := 0.0
var red_target := 0.0
var sun_override := -999.0
var fog_scale := 1.0
var flash := 0.0
var spawn_t := 4.0
var time := 0.0
var shake := 0.0
var sword_pickup: Node3D
var shrine_light: OmniLight3D
var beam_mat: StandardMaterial3D
var rav_dir := Vector2.ZERO
var rav_perp := Vector2.ZERO
var hill_xz := Vector2.ZERO
var bridge_xz := Vector2.ZERO
var mill_xz := Vector2.ZERO
var tree_count := 0
var terrain_mat: ShaderMaterial

func _ready() -> void:
	noise.seed = 1337
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.0055
	noise.fractal_octaves = 4
	detail.seed = 99
	detail.frequency = 0.07
	detail.fractal_octaves = 2
	clear_noise.seed = 404
	clear_noise.frequency = 0.02
	_define_landmarks()
	_build_environment()
	_build_terrain()
	_build_forest()
	_build_landmarks()
	_build_player()
	Sfx.loop2d("wind_loop", -14.0)

# ------------------------------------------------------------ layout
func _define_landmarks() -> void:
	var lm := {
		"start": Vector2(-190, -190), "chapel": Vector2(-100, -120), "mill": Vector2(10, -70),
		"bridge": Vector2(80, 20), "shrine": Vector2(150, 120), "hill": Vector2(-50, 150),
	}
	hill_xz = lm.hill
	bridge_xz = lm.bridge
	mill_xz = lm.mill
	rav_dir = (lm.shrine - lm.mill).normalized()
	rav_perp = Vector2(-rav_dir.y, rav_dir.x)
	for k in ["start", "chapel", "mill", "shrine", "hill"]:
		var c: Vector2 = lm[k]
		flat_spots.append({"xz": c, "r": 15.0 if k != "hill" else 16.0, "h": base_height(c.x, c.y)})
	path_points = [lm.start, lm.chapel, lm.mill, lm.bridge, lm.shrine, lm.hill]
	for k in lm:
		var c: Vector2 = lm[k]
		landmarks[k] = Vector3(c.x, height(c.x, c.y), c.y)

func base_height(x: float, z: float) -> float:
	var h := noise.get_noise_2d(x, z) * 11.0 + detail.get_noise_2d(x, z) * 1.1
	var dh := Vector2(x, z).distance_to(hill_xz)
	h += 15.0 * exp(-(dh * dh) / (2.0 * 27.0 * 27.0))
	var p := Vector2(x, z) - bridge_xz
	var along := p.dot(rav_perp)
	var across := absf(p.dot(rav_dir))
	if absf(along) < 80.0:
		var endfade := 1.0 - smoothstep(55.0, 80.0, absf(along))
		h -= 5.5 * endfade * (1.0 - smoothstep(3.0, 12.0, across))
	return h

var hm_data := PackedFloat32Array()
var hm_n := 0

func height(x: float, z: float) -> float:
	if hm_n > 0:
		var fx := (x + HALF) / STEP
		var fz := (z + HALF) / STEP
		var i := clampi(int(floor(fx)), 0, hm_n - 2)
		var j := clampi(int(floor(fz)), 0, hm_n - 2)
		var tx := clampf(fx - i, 0.0, 1.0)
		var tz := clampf(fz - j, 0.0, 1.0)
		var h00 := hm_data[j * hm_n + i]
		var h10 := hm_data[j * hm_n + i + 1]
		var h01 := hm_data[(j + 1) * hm_n + i]
		var h11 := hm_data[(j + 1) * hm_n + i + 1]
		return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)
	return noise_height(x, z)

func noise_height(x: float, z: float) -> float:
	var h := base_height(x, z)
	for fs in flat_spots:
		var d: float = Vector2(x, z).distance_to(fs.xz)
		if d < fs.r:
			var w: float = 1.0 - smoothstep(fs.r * 0.4, fs.r, d)
			h = lerpf(h, fs.h, w)
	return h

func in_ravine(x: float, z: float) -> bool:
	var p := Vector2(x, z) - bridge_xz
	return absf(p.dot(rav_perp)) < 80.0 and absf(p.dot(rav_dir)) < 13.0

func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return p.distance_to(a + ab * t)

func path_dist(p: Vector2) -> float:
	var best := 1e9
	for i in path_points.size() - 1:
		best = minf(best, _seg_dist(p, path_points[i], path_points[i + 1]))
	return best

func _blocked(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for k in landmarks:
		var c: Vector3 = landmarks[k]
		if p.distance_to(Vector2(c.x, c.z)) < CLEAR.get(k, 14.0):
			return true
	if path_dist(p) < 6.5:
		return true
	if in_ravine(x, z):
		return true
	return false

# ------------------------------------------------------------ environment
func _build_environment() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = PhysicalSkyMaterial.new()
	sky_mat.rayleigh_coefficient = 2.5
	sky_mat.rayleigh_color = Color(0.3, 0.4, 0.65)
	sky_mat.mie_coefficient = 0.012
	sky_mat.mie_eccentricity = 0.82
	sky_mat.mie_color = Color(0.85, 0.65, 0.5)
	sky_mat.turbidity = 12.0
	sky_mat.sun_disk_scale = 4.0
	sky_mat.ground_color = Color(0.04, 0.04, 0.05)
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.4, 0.35)
	env.ambient_light_sky_contribution = 0.6
	env.ambient_light_energy = 0.5
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.tonemap_white = 6.0
	env.sdfgi_enabled = true
	env.sdfgi_cascades = 6
	env.sdfgi_min_cell_size = 0.35
	env.sdfgi_bounce_feedback = 0.6
	env.sdfgi_energy = 1.1
	env.sdfgi_use_occlusion = true
	env.ssao_enabled = true
	env.ssao_radius = 2.2
	env.ssao_intensity = 2.6
	env.ssao_power = 1.6
	env.ssil_enabled = true
	env.ssil_radius = 4.5
	env.ssil_intensity = 1.6
	env.ssr_enabled = false
	env.ssr_max_steps = 128
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_strength = 1.0
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.0
	env.glow_hdr_scale = 2.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.set_glow_level(1, 0.5)
	env.set_glow_level(3, 1.0)
	env.set_glow_level(5, 0.6)
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.004
	env.fog_aerial_perspective = 0.5
	env.fog_sky_affect = 0.15
	env.fog_height = -20.0
	env.fog_height_density = 0.0
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.7, 0.7, 0.7)
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 130.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_gi_inject = 0.9
	env.volumetric_fog_ambient_inject = 0.18
	env.volumetric_fog_sky_affect = 0.2
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.volumetric_fog_temporal_reprojection_amount = 0.92
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.07
	env.adjustment_saturation = 0.92
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.52, 0.3)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 190.0
	sun.directional_shadow_split_1 = 0.06
	sun.directional_shadow_split_2 = 0.16
	sun.directional_shadow_split_3 = 0.42
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_fade_start = 0.85
	sun.light_angular_distance = 1.2
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 2.2
	sun.light_volumetric_fog_energy = 1.8
	sun.rotation_degrees = Vector3(-6, -35, 0)
	add_child(sun)

	moon = DirectionalLight3D.new()
	moon.name = "Moon"
	moon.light_color = Color(0.5, 0.62, 0.95)
	moon.light_energy = 0.0
	moon.shadow_enabled = false
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	moon.directional_shadow_max_distance = 160.0
	moon.directional_shadow_split_1 = 0.06
	moon.directional_shadow_split_2 = 0.16
	moon.directional_shadow_split_3 = 0.42
	moon.directional_shadow_blend_splits = true
	moon.light_angular_distance = 0.6
	moon.shadow_bias = 0.04
	moon.shadow_normal_bias = 2.2
	moon.light_volumetric_fog_energy = 0.45
	moon.rotation_degrees = Vector3(-38, 140, 0)
	add_child(moon)

	moon.look_at_from_position(MOON_DIR * 10.0, Vector3.ZERO, Vector3.UP)
	_build_moon_and_stars()

# ------------------------------------------------------------ moon and stars
func _build_moon_and_stars() -> void:
	var crater_noise := FastNoiseLite.new()
	crater_noise.seed = 77
	crater_noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	crater_noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
	crater_noise.frequency = 0.045
	crater_noise.fractal_octaves = 3
	var craters := NoiseTexture2D.new()
	craters.noise = crater_noise
	craters.width = 1024
	craters.height = 1024
	craters.seamless = true
	craters.generate_mipmaps = true
	var detail_noise := FastNoiseLite.new()
	detail_noise.seed = 78
	detail_noise.frequency = 0.02
	detail_noise.fractal_octaves = 5
	var detail_tex := NoiseTexture2D.new()
	detail_tex.noise = detail_noise
	detail_tex.width = 1024
	detail_tex.height = 1024
	detail_tex.seamless = true
	detail_tex.generate_mipmaps = true

	moon_mat = ShaderMaterial.new()
	var msh := Shader.new()
	msh.code = """
shader_type spatial;
render_mode unshaded, fog_disabled, cull_back;
uniform sampler2D craters : filter_linear_mipmap, repeat_enable;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform float brightness = 1.0;
uniform vec3 tint : source_color = vec3(0.9, 0.92, 1.0);
uniform vec3 light_dir = vec3(-0.35, 0.25, 0.9);
varying vec3 n_obj;
varying vec3 p_obj;
void vertex() {
	n_obj = NORMAL;
	p_obj = VERTEX;
}
void fragment() {
	vec3 n = normalize(n_obj);
	// triplanar sampling so there is no pole pinching
	vec3 w = abs(n);
	w = w / (w.x + w.y + w.z);
	vec3 pp = normalize(p_obj) * 2.2;
	float c = texture(craters, pp.yz).r * w.x + texture(craters, pp.xz).r * w.y + texture(craters, pp.xy).r * w.z;
	float c2 = texture(craters, pp.yz * 3.1).r * w.x + texture(craters, pp.xz * 3.1).r * w.y + texture(craters, pp.xy * 3.1).r * w.z;
	float d = texture(detail, pp.yz * 0.5).r * w.x + texture(detail, pp.xz * 0.5).r * w.y + texture(detail, pp.xy * 0.5).r * w.z;
	float fine = texture(detail, pp.yz * 6.0).r * w.x + texture(detail, pp.xz * 6.0).r * w.y + texture(detail, pp.xy * 6.0).r * w.z;
	// crater bowls: cellular distance -> rim at high values, floor at low
	float crater = smoothstep(0.15, 0.55, c);
	float crater_small = smoothstep(0.2, 0.6, c2);
	float height = crater * 0.7 + crater_small * 0.3;
	// fake normal from height derivatives
	float e = 0.0025;
	float hx = (texture(craters, pp.xz + vec2(e, 0.0)).r - texture(craters, pp.xz - vec2(e, 0.0)).r);
	float hy = (texture(craters, pp.xz + vec2(0.0, e)).r - texture(craters, pp.xz - vec2(0.0, e)).r);
	vec3 t = normalize(cross(n, vec3(0.0, 1.0, 0.0)));
	vec3 b = normalize(cross(n, t));
	vec3 N = normalize(n + (t * hx + b * hy) * 10.0);
	vec3 L = normalize(light_dir);
	float ndl = clamp(dot(N, L), 0.0, 1.0);
	float base_ndl = clamp(dot(n, L), 0.0, 1.0);
	float maria = smoothstep(0.42, 0.62, d);
	float albedo = mix(0.42, 0.95, maria);
	albedo *= 0.8 + 0.35 * height;
	albedo *= 0.85 + 0.3 * fine;
	albedo *= 1.0 - (1.0 - crater) * 0.35;
	float light = 0.06 + 0.94 * mix(base_ndl, ndl, 0.7);
	vec3 col = tint * albedo * light * brightness;
	ALBEDO = col;
	EMISSION = col * 2.6;
}
"""
	moon_mat.shader = msh
	moon_mat.set_shader_parameter("craters", craters)
	moon_mat.set_shader_parameter("detail", detail_tex)
	var sm := SphereMesh.new()
	sm.radius = 150.0
	sm.height = 300.0
	sm.radial_segments = 96
	sm.rings = 48
	moon_mesh = MeshInstance3D.new()
	moon_mesh.mesh = sm
	moon_mesh.material_override = moon_mat
	moon_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_mesh.position = MOON_DIR * 520.0
	moon_mesh.rotation = Vector3(0.3, 1.1, 0.2)
	add_child(moon_mesh)
	# light the moon from roughly the viewer's side so it reads as a bright full moon with a soft terminator
	var ld := (-MOON_DIR + Vector3(-0.45, 0.2, 0.0)).normalized()
	moon_mat.set_shader_parameter("light_dir", moon_mesh.global_transform.basis.inverse() * ld)

	star_mat = ShaderMaterial.new()
	var ssh := Shader.new()
	ssh.code = """
shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, blend_add, depth_draw_never, depth_test_disabled;
uniform float intensity = 1.0;
varying vec3 dir;
float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float star_layer(vec3 d, float freq, float thresh, float size, float seed) {
	vec3 q = d * freq + seed;
	vec3 g = floor(q);
	vec3 f = fract(q) - 0.5;
	float h = hash3(g);
	if (h < thresh) return 0.0;
	vec3 off = vec3(hash3(g + 1.3), hash3(g + 2.7), hash3(g + 4.1)) - 0.5;
	float r = length(f - off * 0.6);
	float tw = 0.65 + 0.35 * sin(TIME * (1.5 + h * 3.0) + h * 80.0);
	return smoothstep(size, 0.0, r) * tw * (0.4 + 0.6 * fract(h * 13.7));
}
void vertex() {
	dir = normalize(VERTEX);
}
void fragment() {
	vec3 d = normalize(dir);
	float s = star_layer(d, 60.0, 0.94, 0.22, 0.0) * 1.4;
	s += star_layer(d, 130.0, 0.96, 0.26, 5.0) * 0.9;
	s += star_layer(d, 260.0, 0.975, 0.3, 9.0) * 0.5;
	// milky way band
	float band = exp(-pow((d.y - 0.15 * d.x) * 3.5, 2.0)) * 0.08;
	float horizon = smoothstep(-0.02, 0.22, d.y);
	vec3 col = (vec3(0.85, 0.9, 1.0) * s * 4.0 + vec3(0.5, 0.55, 0.8) * band * 2.0) * intensity * horizon;
	ALBEDO = vec3(0.0);
	EMISSION = col;
}
"""
	star_mat.shader = ssh
	var dome := SphereMesh.new()
	dome.radius = 580.0
	dome.height = 1160.0
	dome.radial_segments = 32
	dome.rings = 16
	star_dome = MeshInstance3D.new()
	star_dome.mesh = dome
	star_dome.material_override = star_mat
	star_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star_dome.visible = false
	_build_star_panorama()

func _build_star_panorama() -> void:
	var w := 4096
	var h := 2048
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	# faint milky way band
	for y in h:
		var v := float(y) / h
		var band := exp(-pow((v - 0.42) * 7.0, 2.0))
		if band < 0.02:
			continue
		for x in range(0, w, 2):
			var n := rng.randf()
			if n < band * 0.12:
				var c := band * rng.randf_range(0.03, 0.1)
				img.set_pixel(x, y, Color(c * 0.8, c * 0.85, c * 1.1, 1))
	# stars
	for i in 5000:
		var x := rng.randi_range(0, w - 1)
		var y := rng.randi_range(0, int(h * 0.62))
		var mag := rng.randf()
		var r := 0
		var b := 0.35 + mag * 0.5
		if mag > 0.97:
			r = 3
			b = 1.0
		elif mag > 0.9:
			r = 2
			b = 0.9
		elif mag > 0.7:
			r = 1
		var tint := Color(1, 1, 1)
		var t := rng.randf()
		if t < 0.15:
			tint = Color(1.0, 0.85, 0.7)
		elif t < 0.35:
			tint = Color(0.8, 0.88, 1.0)
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				var px := (x + dx + w) % w
				var py := clampi(y + dy, 0, h - 1)
				var fall := 1.0 - (sqrt(float(dx * dx + dy * dy)) / float(r + 1))
				if fall <= 0.0:
					continue
				var c := tint * b * fall * 0.8
				var old := img.get_pixel(px, py)
				img.set_pixel(px, py, Color(maxf(old.r, c.r), maxf(old.g, c.g), maxf(old.b, c.b), 1))
	var tex := ImageTexture.create_from_image(img)
	star_tex = tex
	var dim := img.duplicate()
	dim.adjust_bcs(0.12, 1.0, 1.0)
	star_tex_dim = ImageTexture.create_from_image(dim)

# ------------------------------------------------------------ terrain
func _build_terrain() -> void:
	var n := CELLS + 1
	var hm := PackedFloat32Array()
	hm.resize(n * n)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in n:
		for i in n:
			var x := -HALF + i * STEP
			var z := -HALF + j * STEP
			var h := noise_height(x, z)
			hm[j * n + i] = h
			st.set_uv(Vector2(i, j) * 0.5)
			st.add_vertex(Vector3(x, h, z))
	for j in CELLS:
		for i in CELLS:
			var a := j * n + i
			var b := a + 1
			var c := a + n
			var d := c + 1
			st.add_index(a)
			st.add_index(c)
			st.add_index(b)
			st.add_index(b)
			st.add_index(c)
			st.add_index(d)
	hm_data = hm
	hm_n = n
	for k in landmarks:
		var c: Vector3 = landmarks[k]
		landmarks[k] = Vector3(c.x, height(c.x, c.z), c.z)
	st.deindex()
	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	terrain_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back;
uniform sampler2D noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 wpos;
varying vec3 wn;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float n1 = texture(noise_tex, wpos.xz * 0.012).r;
	float n2 = texture(noise_tex, wpos.xz * 0.11).r;
	float n3 = texture(noise_tex, wpos.xz * 0.55).r;
	vec3 dirt = vec3(0.12, 0.095, 0.07);
	vec3 moss = vec3(0.065, 0.11, 0.045);
	vec3 leaf = vec3(0.19, 0.11, 0.055);
	vec3 col = mix(dirt, moss, smoothstep(0.35, 0.65, n1));
	col = mix(col, leaf, smoothstep(0.5, 0.8, n2) * 0.7);
	col *= (0.65 + 0.7 * n3) * 1.5;
	float slope = 1.0 - wn.y;
	col = mix(col, vec3(0.2, 0.19, 0.18) * (0.7 + 0.6 * n3), smoothstep(0.2, 0.45, slope));
	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
	NORMAL_MAP = texture(normal_tex, wpos.xz * 0.45).rgb;
	NORMAL_MAP_DEPTH = 0.55;
}
"""
	terrain_mat.shader = sh
	terrain_mat.set_shader_parameter("noise_tex", Models.noise_albedo())
	terrain_mat.set_shader_parameter("normal_tex", Models.noise_normal())
	mi.material_override = terrain_mat
	mi.name = "Terrain"
	add_child(mi)

	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := HeightMapShape3D.new()
	shape.map_width = n
	shape.map_depth = n
	shape.map_data = hm
	cs.shape = shape
	cs.scale = Vector3(STEP, 1.0, STEP)
	body.add_child(cs)
	add_child(body)

# ------------------------------------------------------------ forest
func _build_forest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var pts: Array = []
	var grid := {}
	var attempts := 0
	while pts.size() < 2700 and attempts < 60000:
		attempts += 1
		var x := rng.randf_range(-HALF + 8.0, HALF - 8.0)
		var z := rng.randf_range(-HALF + 8.0, HALF - 8.0)
		if _blocked(x, z):
			continue
		if clear_noise.get_noise_2d(x, z) < -0.32:
			continue
		var key := Vector2i(int(floor(x / 4.2)), int(floor(z / 4.2)))
		var ok := true
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var k2 := key + Vector2i(dx, dz)
				if grid.has(k2) and Vector2(x, z).distance_to(grid[k2]) < 3.8:
					ok = false
		if not ok:
			continue
		grid[key] = Vector2(x, z)
		pts.append({"x": x, "z": z, "s": rng.randf_range(0.8, 1.45), "yaw": rng.randf() * TAU,
			"tx": rng.randf_range(-0.06, 0.06), "tz": rng.randf_range(-0.06, 0.06), "crown": rng.randf() < 0.62})
	tree_count = pts.size()

	var bark := Models.mat(Color(0.16, 0.12, 0.09), 0.95, 0.0, Color.BLACK, 0.0, true)
	bark.uv1_scale = Vector3(1.5, 4.0, 1.5)
	var crown := ShaderMaterial.new()
	var csh := Shader.new()
	csh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(noise_tex, wp.xz * 0.9 + wp.y * 0.37).r;
	float n2 = texture(noise_tex, wp.xy * 1.6 + wp.z * 0.5).r;
	if (n * 0.6 + n2 * 0.4 < 0.43) discard;
	ALBEDO = mix(vec3(0.025, 0.045, 0.025), vec3(0.06, 0.09, 0.04), n2);
	ROUGHNESS = 1.0;
}
"""
	crown.shader = csh
	crown.set_shader_parameter("noise_tex", Models.noise_albedo())
	var trunk_mesh := Models.cyl(0.16, 0.55, 12.0, 10)
	var crown_meshes := [Models.cyl(0.0, 3.4, 4.2, 10), Models.cyl(0.0, 2.9, 4.0, 10), Models.cyl(0.0, 2.2, 3.8, 10), Models.cyl(0.0, 1.4, 3.4, 10)]
	var crown_y := [5.6, 7.6, 9.6, 11.4]
	var branch_mesh := Models.cyl(0.04, 0.13, 3.4, 6)

	var crown_pts := pts.filter(func(p): return p.crown)
	var bare_pts := pts.filter(func(p): return not p.crown)

	_add_multimesh(trunk_mesh, bark, pts, func(p): return Transform3D(Basis(), Vector3(0, 5.6, 0)))
	for i in 4:
		_add_multimesh(crown_meshes[i], crown, crown_pts, func(p): return Transform3D(Basis(), Vector3(0, crown_y[i], 0)))
	for i in 3:
		var ang := i * TAU / 3.0
		_add_multimesh(branch_mesh, bark, bare_pts, func(p): return Transform3D(Basis.from_euler(Vector3(0.0, ang + p.yaw, 1.15)), Vector3(cos(ang + p.yaw) * 1.1, 6.5 + i * 1.6, -sin(ang + p.yaw) * 1.1)))

	# tree collision
	for p in pts:
		var sb := StaticBody3D.new()
		sb.collision_layer = 2
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.42 * p.s
		cyl.height = 14.0
		cs.shape = cyl
		sb.position = Vector3(p.x, height(p.x, p.z) + 6.5, p.z)
		sb.add_child(cs)
		add_child(sb)

	# rocks
	var rock := Models.mat(Color(0.28, 0.27, 0.26), 0.9, 0.0, Color.BLACK, 0.0, true)
	var rocks: Array = []
	for i in 700:
		var x := rng.randf_range(-HALF + 5, HALF - 5)
		var z := rng.randf_range(-HALF + 5, HALF - 5)
		if in_ravine(x, z) or Vector2(x, z).distance_to(mill_xz) < 16.0:
			continue
		if path_dist(Vector2(x, z)) < 3.0:
			continue
		rocks.append({"x": x, "z": z, "s": rng.randf_range(0.5, 2.2), "yaw": rng.randf() * TAU, "tx": 0.0, "tz": 0.0, "sy": rng.randf_range(0.4, 0.9)})
	_add_multimesh(Models.sphere(1.0, 12), rock, rocks, func(p): return Transform3D(Basis.from_scale(Vector3(1.0, p.sy, rng.randf_range(0.7, 1.2))), Vector3(0, -0.3, 0)), -0.2)

	# grass
	var gm := ShaderMaterial.new()
	var gsh := Shader.new()
	gsh.code = """
shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = 1.0 - UV.y;
	VERTEX.x += sin(TIME * 1.4 + wp.x * 0.8 + wp.z * 0.6) * 0.1 * h;
	VERTEX.z += cos(TIME * 1.1 + wp.z * 0.7) * 0.06 * h;
}
void fragment() {
	float w = mix(0.03, 0.5, UV.y);
	if (abs(UV.x - 0.5) > w) discard;
	vec3 top = vec3(0.2, 0.21, 0.09);
	vec3 bottom = vec3(0.07, 0.08, 0.035);
	ALBEDO = mix(top, bottom, UV.y);
	ROUGHNESS = 1.0;
}
"""
	gm.shader = gsh
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	var grass: Array = []
	for i in 60000:
		var x := rng.randf_range(-HALF + 3, HALF - 3)
		var z := rng.randf_range(-HALF + 3, HALF - 3)
		if in_ravine(x, z) or Vector2(x, z).distance_to(mill_xz) < 13.0:
			continue
		if clear_noise.get_noise_2d(x * 2.0, z * 2.0) < -0.1:
			continue
		grass.append({"x": x, "z": z, "s": rng.randf_range(0.22, 0.5), "yaw": rng.randf() * TAU, "tx": 0.0, "tz": 0.0})
	var gmi := _add_multimesh(quad, gm, grass, func(p): return Transform3D(Basis(), Vector3(0, 0.45, 0)), 0.0)
	gmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _add_multimesh(mesh: Mesh, m: Material, pts: Array, local: Callable, y_off := -0.35) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = pts.size()
	for i in pts.size():
		var p = pts[i]
		var b := Basis.from_euler(Vector3(p.tx, p.yaw, p.tz)) * Basis.from_scale(Vector3(p.s, p.s, p.s))
		var tf := Transform3D(b, Vector3(p.x, height(p.x, p.z) + y_off, p.z))
		mm.set_instance_transform(i, tf * local.call(p))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	add_child(mi)
	return mi

# ------------------------------------------------------------ landmarks
func _add_campfire(pos: Vector3) -> void:
	var cf := Models.build_campfire()
	cf.root.position = pos
	add_child(cf.root)
	campfires.append({"pos": pos, "light": cf.light, "base": 3.2, "root": cf.root})
	Sfx.loop_at("campfire_loop", cf.root, -6.0, 28.0)

func _build_landmarks() -> void:
	var stone := Models.mat(Color(0.3, 0.29, 0.28), 0.95, 0.0, Color.BLACK, 0.0, true)
	stone.uv1_scale = Vector3(2.5, 2.5, 2.5)
	var wood := Models.mat(Color(0.2, 0.13, 0.08), 0.9, 0.0, Color.BLACK, 0.0, true)
	var dark_wood := Models.mat(Color(0.1, 0.07, 0.05), 0.95, 0.0, Color.BLACK, 0.0, true)
	_build_start(stone, wood)
	_build_chapel(stone, wood)
	_build_mill(stone, wood, dark_wood)
	_build_bridge(wood)
	_build_shrine(stone)
	_build_hill(stone)

func _ground(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)

func _build_start(stone: StandardMaterial3D, wood: StandardMaterial3D) -> void:
	var c: Vector3 = landmarks.start
	var g := Models.node(self, c + Vector3(0, 0, -3.5), "Grave")
	Models.part(g, Models.box(Vector3(1.3, 0.25, 2.2)), stone, Vector3(0, 0.1, 0))
	Models.part(g, Models.box(Vector3(0.25, 1.6, 0.25)), stone, Vector3(0, 0.9, 0.9))
	Models.part(g, Models.box(Vector3(0.9, 0.25, 0.25)), stone, Vector3(0, 1.3, 0.9))
	Models.part(g, Models.box(Vector3(0.9, 0.06, 0.06)), Models.mat(Color(0.7, 0.6, 0.3), 0.4, 0.8), Vector3(0, 1.32, 0.78))
	_add_campfire(c + Vector3(4.5, 0, 3.0))
	# a few leaning fence posts
	for i in 6:
		var p := c + Vector3(-7 + i * 2.8, 0, 6.0)
		p.y = height(p.x, p.z)
		Models.part(self, Models.box(Vector3(0.2, 1.4, 0.2)), wood, p + Vector3(0, 0.6, 0), Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2)))

func _build_chapel(stone: StandardMaterial3D, wood: StandardMaterial3D) -> void:
	var c: Vector3 = landmarks.chapel
	var root := Models.node(self, c, "Chapel")
	root.rotation.y = 0.6
	Models.part(root, Models.box(Vector3(15, 0.5, 22)), stone, Vector3(0, 0.1, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for side in [-7.0, 7.0]:
		for i in 6:
			var h := rng.randf_range(1.5, 6.5)
			Models.part(root, Models.box(Vector3(0.9, h, 3.6)), stone, Vector3(side, h * 0.5, -9 + i * 3.7))
	Models.part(root, Models.box(Vector3(15, 7.5, 0.9)), stone, Vector3(0, 3.75, 11))
	Models.part(root, Models.box(Vector3(1.0, 8.5, 1.2)), stone, Vector3(-2.2, 4.2, 11.2))
	Models.part(root, Models.box(Vector3(1.0, 8.5, 1.2)), stone, Vector3(2.2, 4.2, 11.2))
	Models.part(root, Models.box(Vector3(5.4, 1.0, 1.2)), stone, Vector3(0, 8.9, 11.2))
	Models.part(root, Models.box(Vector3(2.4, 1.0, 1.2)), stone, Vector3(0, 7.0, 11.0))
	var altar := Models.part(root, Models.box(Vector3(2.4, 1.1, 1.0)), stone, Vector3(0, 0.8, 8.5))
	var candle := Models.mat(Color(0.9, 0.85, 0.7), 0.6, 0.0, Color(1.0, 0.7, 0.3), 2.0)
	for i in 5:
		Models.part(root, Models.cyl(0.04, 0.05, 0.3), candle, Vector3(-0.8 + i * 0.4, 1.5, 8.5))
	var cl := Models.omni(root, Vector3(0, 2.0, 8.3), Color(1.0, 0.7, 0.35), 2.0, 12.0, true)
	for i in 5:
		Models.part(root, Models.box(Vector3(2.6, 0.9, 0.5)), wood, Vector3(-2.6, 0.7, -7 + i * 3.0), Vector3(0, 0, rng.randf_range(-0.2, 0.2)))
		Models.part(root, Models.box(Vector3(2.6, 0.9, 0.5)), wood, Vector3(2.6, 0.7, -7 + i * 3.0), Vector3(0, 0, rng.randf_range(-0.2, 0.2)))
	# rubble
	for i in 25:
		var p := Vector3(rng.randf_range(-9, 9), 0.3, rng.randf_range(-12, 12))
		Models.part(root, Models.box(Vector3(rng.randf_range(0.4, 1.2), rng.randf_range(0.3, 0.8), rng.randf_range(0.4, 1.2))), stone, p, Vector3(0, rng.randf() * TAU, 0))
	_add_campfire(c + Vector3(11.0, 0, -8.0))

func _build_mill(stone: StandardMaterial3D, wood: StandardMaterial3D, dark_wood: StandardMaterial3D) -> void:
	var c: Vector3 = landmarks.mill
	var water := Models.mat(Color(0.015, 0.03, 0.04, 0.9), 0.05, 0.25)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.cull_mode = BaseMaterial3D.CULL_DISABLED
	var pool := Models.part(self, Models.cyl(12.0, 12.0, 0.2, 48), water, c + Vector3(0, 0.12, 0))
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var root := Models.node(self, c + Vector3(13.0, 0, 0), "Mill")
	root.rotation = Vector3(0, 0.3, 0.05)
	Models.part(root, Models.box(Vector3(8, 7, 8)), dark_wood, Vector3(0, 3.5, 0))
	Models.part(root, Models.box(Vector3(8.5, 0.3, 8.5)), wood, Vector3(0, 7.0, 0))
	Models.part(root, Models.box(Vector3(6.2, 6.2, 9.2)), wood, Vector3(0, 7.2, 0), Vector3(0, 0, PI / 4), Vector3(1, 1, 1))
	Models.part(root, Models.box(Vector3(1.4, 2.6, 0.3)), Models.mat(Color(0.02, 0.02, 0.02), 1.0), Vector3(-1.5, 1.3, -4.1))
	Models.part(root, Models.box(Vector3(1.0, 1.0, 0.3)), Models.mat(Color(0.02, 0.02, 0.02), 1.0), Vector3(2.0, 4.2, -4.1))
	var wheel := Models.node(root, Vector3(-4.6, 1.2, 0), "Wheel")
	Models.part(wheel, Models.cyl(3.4, 3.4, 0.5, 24), wood, Vector3.ZERO, Vector3(0, 0, PI / 2))
	for i in 8:
		Models.part(wheel, Models.box(Vector3(0.6, 0.3, 6.6)), dark_wood, Vector3.ZERO, Vector3(i * PI / 8.0, 0, 0))
	Models.part(wheel, Models.cyl(2.6, 2.6, 0.7, 24), dark_wood, Vector3.ZERO, Vector3(0, 0, PI / 2))
	Models.part(root, Models.box(Vector3(0.5, 0.5, 4.0)), wood, Vector3(-4.6, 1.2, 0), Vector3(0, 0, 0))
	# dead reeds around the pool
	var reed := Models.mat(Color(0.2, 0.17, 0.1), 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 90:
		var a := rng.randf() * TAU
		var r := rng.randf_range(11.5, 14.0)
		var p := c + Vector3(cos(a) * r, 0, sin(a) * r)
		p.y = height(p.x, p.z)
		Models.part(self, Models.cyl(0.02, 0.04, 1.8, 4), reed, p + Vector3(0, 0.8, 0), Vector3(rng.randf_range(-0.2, 0.2), 0, rng.randf_range(-0.2, 0.2)))
	_add_campfire(c + Vector3(-14.0, 0, 6.0))

func _build_bridge(wood: StandardMaterial3D) -> void:
	var c2 := bridge_xz
	var d := Vector3(rav_dir.x, 0, rav_dir.y)
	var a := c2 - rav_dir * 14.0
	var b := c2 + rav_dir * 14.0
	var hb := (height(a.x, a.y) + height(b.x, b.y)) * 0.5 + 0.3
	var root := Models.node(self, Vector3(c2.x, hb, c2.y), "Bridge")
	root.rotation.y = atan2(-d.x, -d.z)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 15:
		var z := -14.0 + i * 2.0 + 1.0
		var sag := -1.0 * (1.0 - pow(z / 14.0, 2.0))
		Models.part(root, Models.box(Vector3(2.6, 0.12, 1.6)), wood, Vector3(0, sag, z), Vector3(0, rng.randf_range(-0.06, 0.06), rng.randf_range(-0.05, 0.05)))
	var rope := Models.mat(Color(0.35, 0.28, 0.18), 1.0)
	for side in [-1.5, 1.5]:
		for i in 2:
			var z := -14.5 if i == 0 else 14.5
			Models.part(root, Models.cyl(0.12, 0.14, 2.4), wood, Vector3(side, 0.9, z))
		Models.part(root, Models.box(Vector3(0.05, 0.05, 29.0)), rope, Vector3(side, 0.55, 0))
		Models.part(root, Models.box(Vector3(0.05, 0.05, 29.0)), rope, Vector3(side, 1.5, 0))
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	root.add_child(sb)
	for seg in [[-9.5, -0.52, 0.1], [0.0, -1.0, 0.0], [9.5, -0.52, -0.1]]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.8, 0.2, 9.8)
		cs.shape = bs
		cs.position = Vector3(0, seg[1], seg[0])
		cs.rotation.x = seg[2]
		sb.add_child(cs)

func _build_shrine(stone: StandardMaterial3D) -> void:
	var c: Vector3 = landmarks.shrine
	var root := Models.node(self, c, "Shrine")
	var rune := Models.mat(Color(0.3, 0.5, 0.9), 0.5, 0.0, Color(0.35, 0.6, 1.0), 2.5)
	for i in 9:
		var a := i * TAU / 9.0
		var p := Vector3(cos(a) * 9.5, 2.1, sin(a) * 9.5)
		var s := Models.part(root, Models.box(Vector3(1.3, 4.6, 0.9)), stone, p, Vector3(randf_range(-0.08, 0.08), -a + PI / 2, randf_range(-0.08, 0.08)))
		Models.part(s, Models.box(Vector3(0.5, 1.2, 0.06)), rune, Vector3(0, 0.6, -0.47))
	Models.part(root, Models.cyl(3.2, 3.6, 0.7, 24), stone, Vector3(0, 0.35, 0))
	Models.part(root, Models.cyl(1.4, 1.8, 0.8, 16), stone, Vector3(0, 1.0, 0))
	sword_pickup = Models.node(root, Vector3(0, 1.3, 0), "SwordPickup")
	sword_pickup.rotation = Vector3(0.15, 0.4, 0.1)
	var blade := Models.mat(Color(0.75, 0.85, 1.0), 0.2, 1.0, Color(0.45, 0.7, 1.0), 2.5)
	Models.part(sword_pickup, Models.box(Vector3(0.08, 1.2, 0.02)), blade, Vector3(0, 0.3, 0))
	Models.part(sword_pickup, Models.box(Vector3(0.3, 0.05, 0.07)), Models.mat(Color(0.75, 0.6, 0.25), 0.3, 0.9), Vector3(0, 0.92, 0))
	Models.part(sword_pickup, Models.cyl(0.03, 0.035, 0.26), Models.mat(Color(0.2, 0.12, 0.07), 0.85), Vector3(0, 1.08, 0))
	Models.part(sword_pickup, Models.sphere(0.045, 10), Models.mat(Color(0.75, 0.6, 0.25), 0.3, 0.9), Vector3(0, 1.23, 0))
	shrine_light = Models.omni(root, Vector3(0, 2.6, 0), Color(0.5, 0.7, 1.0), 2.2, 18.0, true)
	shrine_light.light_volumetric_fog_energy = 0.15
	beam_mat = StandardMaterial3D.new()
	beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam_mat.albedo_color = Color(0.4, 0.6, 1.0, 0.09)
	beam_mat.disable_receive_shadows = true
	var beam := Models.part(root, Models.cyl(0.9, 0.9, 200.0, 16), beam_mat, Vector3(0, 100, 0))
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var beam2 := Models.part(root, Models.cyl(2.2, 2.2, 200.0, 16), beam_mat, Vector3(0, 100, 0))
	beam2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var e := Models.embers(1.2)
	e.position = Vector3(0, 1.8, 0)
	root.add_child(e)
	_add_campfire(c + Vector3(-13.0, 0, -5.0))

func _build_hill(stone: StandardMaterial3D) -> void:
	var c: Vector3 = landmarks.hill
	var char_mat := Models.mat(Color(0.03, 0.025, 0.02), 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 26:
		var a := rng.randf() * TAU
		var r := rng.randf_range(6.0, 24.0)
		var p := c + Vector3(cos(a) * r, 0, sin(a) * r)
		p.y = height(p.x, p.z)
		var h := rng.randf_range(1.5, 5.0)
		Models.part(self, Models.cyl(0.25, 0.6, h, 7), char_mat, p + Vector3(0, h * 0.5 - 0.2, 0), Vector3(rng.randf_range(-0.15, 0.15), 0, rng.randf_range(-0.15, 0.15)))
		if i % 3 == 0:
			var f := Models.fire(1.3)
			f.position = p + Vector3(0, h - 0.4, 0)
			add_child(f)
			var fl := Models.omni(self, p + Vector3(0, h + 0.4, 0), Color(1.0, 0.5, 0.2), 2.6, 14.0, false)
			campfires_extra.append(fl)
	for i in 10:
		var a := rng.randf() * TAU
		var r := rng.randf_range(10.0, 26.0)
		var p := c + Vector3(cos(a) * r, 0, sin(a) * r)
		p.y = height(p.x, p.z)
		Models.part(self, Models.sphere(1.0, 9), stone, p, Vector3(0, a, 0), Vector3(rng.randf_range(1.0, 2.4), rng.randf_range(0.5, 1.2), rng.randf_range(1.0, 2.4)))
	var e := Models.embers(3.0)
	e.position = c + Vector3(0, 1.0, 0)
	e.process_material.emission_sphere_radius = 20.0
	add_child(e)
	_add_campfire(c + Vector3(24.0, 0, 14.0))

# ------------------------------------------------------------ player
func _build_player() -> void:
	player = Player.new()
	player.world = self
	add_child(player)
	var sp: Vector3 = landmarks.start + Vector3(0, 0.6, 0)
	player.global_position = sp
	player.respawn_pos = sp
	var d: Vector3 = landmarks.chapel - landmarks.start
	player.yaw = atan2(-d.x, -d.z)
	player.pivot.rotation.y = player.yaw
	player.face_point(landmarks.chapel)

func spawn_dragon() -> Dragon:
	if dragon == null:
		dragon = Dragon.new()
		dragon.world = self
		dragon.player = player
		dragon.arena = landmarks.hill
		add_child(dragon)
		dragon.global_position = landmarks.hill + Vector3(0, 80, -120)
		dragon.visible = false
	return dragon

# ------------------------------------------------------------ runtime
func _process(delta: float) -> void:
	time += delta
	_update_cycle(delta)
	_update_lighting(delta)
	_update_fires(delta)
	_update_spawns(delta)
	_update_patches(delta)
	_check_objectives()
	shake = move_toward(shake, 0.0, delta * 1.4)
	if player != null and player.cam.current:
		player.cam.h_offset = randf_range(-1, 1) * shake * 0.25
		player.cam.v_offset = randf_range(-1, 1) * shake * 0.25

func _update_cycle(delta: float) -> void:
	if Game.in_cutscene:
		return
	if not locked:
		phase_t += delta
		if phase == "dusk" and phase_t > dusk_len:
			phase = "night"
			phase_t = 0.0
		elif phase == "night" and phase_t > night_len:
			phase = "dusk"
			phase_t = 0.0

func _update_lighting(delta: float) -> void:
	var target := lock_value if locked else (1.0 if phase == "night" else 0.0)
	night = move_toward(night, target, delta * night_rate)
	red_tint = move_toward(red_tint, red_target, delta * 0.3)
	var elev := lerpf(6.0, -14.0, night)
	if phase == "dusk" and not locked:
		elev += sin(clampf(phase_t / dusk_len, 0.0, 1.0) * PI) * 3.0
	if sun_override > -900.0:
		elev = sun_override
	sun.rotation_degrees = Vector3(-elev, -35.0, 0)
	var above := clampf((elev + 4.0) / 9.0, 0.0, 1.0)
	sun.light_energy = lerpf(1.35, 0.0, clampf(night * 1.3, 0.0, 1.0)) * above + (2.2 * above if sun_override > -900.0 else 0.0)
	sun.light_color = Color(1.0, 0.58, 0.38).lerp(Color(1.0, 0.88, 0.7), clampf((elev - 8.0) / 20.0, 0.0, 1.0))
	moon.light_energy = lerpf(0.0, 2.4, night) * (1.0 + red_tint * 0.9)
	moon.light_color = Color(0.5, 0.62, 0.95).lerp(Color(0.85, 0.35, 0.22), red_tint)
	var use_moon := night >= 0.6
	sun.shadow_enabled = not use_moon
	moon.shadow_enabled = use_moon
	env.ambient_light_energy = lerpf(0.5, 0.75, night)
	env.ambient_light_color = Color(0.55, 0.42, 0.35).lerp(Color(0.22, 0.28, 0.5), night).lerp(Color(0.6, 0.18, 0.1), red_tint * 0.7)
	sky_mat.energy_multiplier = lerpf(0.45, 0.06, night)
	sky_mat.rayleigh_color = Color(0.22, 0.26, 0.45).lerp(Color(0.12, 0.14, 0.26), night).lerp(Color(0.3, 0.08, 0.05), red_tint * 0.7)
	var fc := Color(0.4, 0.3, 0.26).lerp(Color(0.03, 0.04, 0.075), night).lerp(Color(0.22, 0.05, 0.03), red_tint * 0.6)
	env.fog_light_color = fc
	env.fog_density = lerpf(0.0035, 0.0055, night) * fog_scale
	env.volumetric_fog_density = (lerpf(0.011, 0.013, night) + red_tint * 0.006) * fog_scale
	env.volumetric_fog_albedo = Color(0.72, 0.68, 0.64).lerp(Color(0.35, 0.4, 0.55), night)
	env.volumetric_fog_emission = Color(0.05, 0.025, 0.012).lerp(Color(0.004, 0.006, 0.014), night).lerp(Color(0.06, 0.01, 0.0), red_tint)
	env.volumetric_fog_emission_energy = 0.3
	sun.light_energy += flash
	env.ambient_light_energy += flash * 0.6
	flash = move_toward(flash, 0.0, delta * 7.0)
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var cp := cam.global_position
		moon_mesh.global_position = cp + MOON_DIR * 520.0
	moon_mesh.visible = true
	var want_stars := not (sun_override > -900.0 and sun_override > 2.0)
	var want_tex: Texture2D = null
	if want_stars:
		want_tex = star_tex if night > 0.6 else star_tex_dim
	if sky_mat.night_sky != want_tex:
		sky_mat.night_sky = want_tex
	var moon_b := lerpf(0.7, 1.0, clampf(night * 1.5, 0.0, 1.0))
	if sun_override > -900.0:
		moon_b = clampf(1.0 - (sun_override + 10.0) / 25.0, 0.0, 1.0)
	moon_mat.set_shader_parameter("brightness", moon_b)
	moon_mat.set_shader_parameter("tint", Color(0.9, 0.92, 1.0).lerp(Color(1.0, 0.45, 0.28), red_tint))
	star_mat.set_shader_parameter("intensity", clampf(night * 1.6 - 0.1, 0.0, 1.0) * (1.0 - red_tint * 0.5) * (0.0 if sun_override > -900.0 and sun_override > 5.0 else 1.0))

func _update_fires(delta: float) -> void:
	var i := 0
	for cf in campfires:
		cf.light.light_energy = cf.base + sin(time * 17.0 + i) * 0.3 + sin(time * 5.1 + i * 2.0) * 0.28
		i += 1
	for fl in campfires_extra:
		fl.light_energy = 2.6 + sin(time * 13.0 + fl.position.x) * 0.5
	if shrine_light != null:
		shrine_light.light_energy = (2.2 if not Game.has_sword else 0.6) + sin(time * 2.0) * 0.3
	if dragon != null and player != null and shake < 0.05 and dragon.visible and dragon.flying:
		var dd := dragon.global_position.distance_to(player.global_position)
		if dd < 30.0:
			shake = maxf(shake, 0.08)

func _update_spawns(delta: float) -> void:
	if player == null or Game.in_cutscene or player.dead:
		return
	var active := night > 0.6 or locked
	var cap := 2 if Game.stage < Game.Stage.HUNT else 3
	if Game.stage >= Game.Stage.FIGHT:
		cap = 1
	if Game.stage >= Game.Stage.DONE:
		cap = 0
	enemies = enemies.filter(func(e): return is_instance_valid(e) and not e.dead)
	if active and enemies.size() < cap:
		spawn_t -= delta
		if spawn_t <= 0.0:
			spawn_t = randf_range(14.0, 24.0)
			_spawn_enemy()
	if not active and night < 0.25:
		for e in enemies:
			e.burn_away()

func _spawn_enemy() -> void:
	for attempt in 12:
		var a := randf() * TAU
		var r := randf_range(28.0, 44.0)
		var p := player.global_position + Vector3(cos(a) * r, 0, sin(a) * r)
		if absf(p.x) > HALF - 6 or absf(p.z) > HALF - 6:
			continue
		if in_ravine(p.x, p.z):
			continue
		var near_fire := false
		for cf in campfires:
			if p.distance_to(cf.pos) < 14.0:
				near_fire = true
		if near_fire:
			continue
		p.y = height(p.x, p.z) + 0.5
		var kind := "wolf"
		if Game.stage >= Game.Stage.MILL and randf() < (0.3 if Game.stage < Game.Stage.HUNT else 0.45):
			kind = "hollow"
		var e := Enemy.new()
		e.setup(kind, player, self)
		add_child(e)
		e.global_position = p
		e.died.connect(func(en): enemies.erase(en))
		enemies.append(e)
		return

func clear_enemies() -> void:
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()

func add_fire_patch(pos: Vector3, dur: float) -> void:
	if fire_patches.size() > 45:
		return
	var n := Node3D.new()
	n.position = pos
	var f := Models.fire(1.6)
	f.position = Vector3(0, 0.2, 0)
	n.add_child(f)
	var l := Models.omni(n, Vector3(0, 1.2, 0), Color(1.0, 0.45, 0.12), 2.2, 9.0, false)
	add_child(n)
	fire_patches.append({"node": n, "pos": pos, "until": time + dur, "light": l, "fire": f})

func _update_patches(delta: float) -> void:
	var keep: Array = []
	for fp in fire_patches:
		if time > fp.until:
			fp.fire.emitting = false
			var tw := create_tween()
			tw.tween_property(fp.light, "light_energy", 0.0, 1.0)
			tw.tween_interval(1.5)
			tw.tween_callback(fp.node.queue_free)
			continue
		fp.light.light_energy = 2.2 + sin(time * 20.0 + fp.pos.x) * 0.4
		if player != null and not player.dead and player.global_position.distance_to(fp.pos) < 3.2:
			player.take_damage(11.0 * delta, fp.pos, true)
		keep.append(fp)
	fire_patches = keep

func impact_at(pos: Vector3, scale: float) -> void:
	var p := Models.particles(int(160 * scale), 1.8, Vector3.UP, 85.0, 4.0 * scale, 10.0 * scale, 1.5 * scale, 4.0 * scale,
		Color(0.35, 0.3, 0.26, 0.7), Color(0.2, 0.18, 0.16, 0.3), Vector3(0, -2.5, 0), 2.0)
	p.one_shot = true
	p.explosiveness = 0.95
	p.position = pos + Vector3(0, 0.5, 0)
	add_child(p)
	p.emitting = true
	shake = maxf(shake, 0.9 * scale)
	Sfx.play_at("impact", pos, 4.0, 0.1)
	var tw := create_tween()
	tw.tween_interval(4.0)
	tw.tween_callback(p.queue_free)

func target_name() -> String:
	match Game.stage:
		Game.Stage.START, Game.Stage.CHAPEL:
			return "chapel"
		Game.Stage.MILL:
			return "mill"
		Game.Stage.BRIDGE:
			return "bridge"
		Game.Stage.SHRINE:
			return "shrine"
		Game.Stage.HUNT:
			return "hill"
	return ""

func target_position():
	var tn := target_name()
	if tn != "":
		return landmarks[tn]
	if (Game.stage == Game.Stage.FIGHT or Game.stage == Game.Stage.FLEE or Game.stage == Game.Stage.FINAL) and dragon != null:
		return dragon.global_position
	return null

func _check_objectives() -> void:
	if player == null or Game.in_cutscene or player.dead:
		return
	var tn := target_name()
	if tn == "" or Game.stage == Game.Stage.START:
		return
	var p: Vector3 = landmarks[tn]
	var d := Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(p.x, p.z))
	var r := 11.0
	if tn == "bridge":
		r = 7.0
	if tn == "hill":
		r = 14.0
	if d < r:
		landmark_reached.emit(tn)

func nearest_campfire(pos: Vector3) -> Dictionary:
	var best := {}
	var bd := 1e9
	for cf in campfires:
		var d: float = pos.distance_to(cf.pos)
		if d < bd:
			bd = d
			best = cf
	return best

func on_dragon_cornered() -> void:
	if Game.stage == Game.Stage.FLEE:
		dragon_cornered.emit()

func respawn() -> void:
	clear_enemies()
	for fp in fire_patches:
		fp.node.queue_free()
	fire_patches.clear()
	var pos := player.respawn_pos
	if Game.stage == Game.Stage.FIGHT and dragon != null:
		var cf := nearest_campfire(landmarks.hill)
		pos = cf.pos + Vector3(2.0, 0.5, 0)
		dragon.reset_for_phase(1, landmarks.hill + Vector3(0, 30, 0))
	elif Game.stage == Game.Stage.FINAL and dragon != null:
		var cf := nearest_campfire(landmarks.shrine)
		pos = cf.pos + Vector3(2.0, 0.5, 0)
		var sp: Vector3 = landmarks.shrine + Vector3(0, 0, 14)
		sp.y = height(sp.x, sp.z)
		dragon.reset_for_phase(4, sp)
	elif Game.stage == Game.Stage.FLEE and dragon != null:
		var cf := nearest_campfire(landmarks.hill)
		pos = cf.pos + Vector3(2.0, 0.5, 0)
	player.reset_at(pos)

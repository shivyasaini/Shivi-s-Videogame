extends RefCounted
class_name Models
# Procedural 3D models built from primitives with PBR materials.
# Every model faces -Z (Godot forward).

static var _noise_albedo: NoiseTexture2D
static var _noise_normal: NoiseTexture2D
static var _soft_dot: GradientTexture2D

static func noise_albedo() -> NoiseTexture2D:
	if _noise_albedo == null:
		var n := FastNoiseLite.new()
		n.seed = 11
		n.frequency = 0.05
		n.fractal_octaves = 5
		_noise_albedo = NoiseTexture2D.new()
		_noise_albedo.noise = n
		_noise_albedo.width = 512
		_noise_albedo.height = 512
		_noise_albedo.seamless = true
	return _noise_albedo

static func noise_normal() -> NoiseTexture2D:
	if _noise_normal == null:
		var n := FastNoiseLite.new()
		n.seed = 23
		n.frequency = 0.08
		n.fractal_octaves = 4
		_noise_normal = NoiseTexture2D.new()
		_noise_normal.noise = n
		_noise_normal.width = 512
		_noise_normal.height = 512
		_noise_normal.seamless = true
		_noise_normal.as_normal_map = true
		_noise_normal.bump_strength = 6.0
	return _noise_normal

static func soft_dot() -> GradientTexture2D:
	if _soft_dot == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.55))
		_soft_dot = GradientTexture2D.new()
		_soft_dot.gradient = g
		_soft_dot.fill = GradientTexture2D.FILL_RADIAL
		_soft_dot.fill_from = Vector2(0.5, 0.5)
		_soft_dot.fill_to = Vector2(1.0, 0.5)
		_soft_dot.width = 128
		_soft_dot.height = 128
	return _soft_dot

static func mat(c: Color, rough := 0.8, metal := 0.0, emis := Color.BLACK, emis_e := 0.0, textured := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	if emis_e > 0.0:
		m.emission_enabled = true
		m.emission = emis
		m.emission_energy_multiplier = emis_e
	if textured:
		m.albedo_texture = noise_albedo()
		m.normal_enabled = true
		m.normal_texture = noise_normal()
		m.normal_scale = 0.8
		m.uv1_scale = Vector3(2, 2, 2)
	return m

static func part(parent: Node3D, mesh: Mesh, m: Material, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE, nm := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	if nm != "":
		mi.name = nm
	parent.add_child(mi)
	return mi

static func box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b

static func capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c

static func sphere(r: float, seg := 24) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = seg
	s.rings = int(seg / 2.0)
	return s

static func cyl(rt: float, rb: float, h: float, seg := 16) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = seg
	return c

static func node(parent: Node3D, pos: Vector3, nm := "") -> Node3D:
	var n := Node3D.new()
	n.position = pos
	if nm != "":
		n.name = nm
	parent.add_child(n)
	return n

static func omni(parent: Node3D, pos: Vector3, color: Color, energy: float, rng: float, shadow := false) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.4
	l.shadow_enabled = shadow
	l.light_volumetric_fog_energy = 0.5
	l.light_specular = 0.8
	parent.add_child(l)
	return l

# ---------------------------------------------------------------- knight
static func build_knight(dark: bool) -> Dictionary:
	var root := Node3D.new()
	var steel: StandardMaterial3D
	var cloth: StandardMaterial3D
	if dark:
		steel = mat(Color(0.14, 0.13, 0.13), 0.55, 0.9)
		cloth = mat(Color(0.07, 0.06, 0.06), 0.95)
	else:
		steel = mat(Color(0.58, 0.6, 0.64), 0.34, 0.95)
		cloth = mat(Color(0.33, 0.05, 0.06), 0.92)
	var leather := mat(Color(0.2, 0.12, 0.07), 0.85)
	var gold := mat(Color(0.75, 0.6, 0.25), 0.3, 0.9)

	var hips := node(root, Vector3(0, 0.95, 0), "Hips")
	var l_leg := node(hips, Vector3(-0.17, 0, 0), "LLeg")
	part(l_leg, capsule(0.12, 0.92), steel, Vector3(0, -0.46, 0))
	part(l_leg, box(Vector3(0.2, 0.12, 0.3)), steel, Vector3(0, -0.9, -0.05))
	var r_leg := node(hips, Vector3(0.17, 0, 0), "RLeg")
	part(r_leg, capsule(0.12, 0.92), steel, Vector3(0, -0.46, 0))
	part(r_leg, box(Vector3(0.2, 0.12, 0.3)), steel, Vector3(0, -0.9, -0.05))

	var torso := node(hips, Vector3(0, 0.08, 0), "Torso")
	part(torso, box(Vector3(0.54, 0.64, 0.34)), steel, Vector3(0, 0.42, 0))
	part(torso, box(Vector3(0.58, 0.1, 0.38)), leather, Vector3(0, 0.08, 0))
	part(torso, box(Vector3(0.3, 0.72, 0.03)), cloth, Vector3(0, 0.36, -0.185))
	part(torso, box(Vector3(0.12, 0.12, 0.02)), gold, Vector3(0, 0.55, -0.2))
	part(torso, box(Vector3(0.62, 1.15, 0.04)), cloth, Vector3(0, 0.1, 0.22), Vector3(0.1, 0, 0), Vector3.ONE, "Cloak")
	part(torso, sphere(0.15, 16), steel, Vector3(-0.34, 0.7, 0))
	part(torso, sphere(0.15, 16), steel, Vector3(0.34, 0.7, 0))

	var head := node(torso, Vector3(0, 0.84, 0), "Head")
	part(head, sphere(0.165, 20), steel, Vector3(0, 0.12, 0))
	part(head, cyl(0.17, 0.185, 0.24), steel, Vector3(0, 0.1, 0))
	part(head, box(Vector3(0.2, 0.035, 0.06)), mat(Color(0.01, 0.01, 0.01), 1.0), Vector3(0, 0.13, -0.165))
	part(head, box(Vector3(0.04, 0.3, 0.04)), gold, Vector3(0, 0.3, 0.0))
	var eyes := []
	if dark:
		var em := mat(Color(1, 0.2, 0.1), 0.5, 0.0, Color(1.0, 0.25, 0.1), 6.0)
		eyes.append(part(head, sphere(0.025, 8), em, Vector3(-0.05, 0.13, -0.17)))
		eyes.append(part(head, sphere(0.025, 8), em, Vector3(0.05, 0.13, -0.17)))

	var r_arm := node(torso, Vector3(0.38, 0.64, 0), "RArm")
	part(r_arm, capsule(0.09, 0.72), steel, Vector3(0, -0.34, 0))
	var hand := node(r_arm, Vector3(0, -0.72, 0), "RHand")
	var sword := node(hand, Vector3.ZERO, "Sword")
	part(sword, cyl(0.028, 0.032, 0.24), leather, Vector3(0, 0.02, 0))
	part(sword, box(Vector3(0.24, 0.045, 0.06)), gold if not dark else steel, Vector3(0, -0.12, 0))
	part(sword, sphere(0.04, 10), gold if not dark else steel, Vector3(0, 0.15, 0))
	var blade_mat := mat(Color(0.7, 0.72, 0.76), 0.25, 1.0)
	if dark:
		blade_mat = mat(Color(0.2, 0.19, 0.18), 0.7, 0.8)
	var blade := part(sword, box(Vector3(0.075, 1.1, 0.016)), blade_mat, Vector3(0, -0.7, 0), Vector3.ZERO, Vector3.ONE, "Blade")

	var l_arm := node(torso, Vector3(-0.38, 0.64, 0), "LArm")
	part(l_arm, capsule(0.09, 0.72), steel, Vector3(0, -0.34, 0))
	var shield := node(l_arm, Vector3(-0.14, -0.45, -0.05), "Shield")
	part(shield, cyl(0.34, 0.34, 0.05), steel, Vector3.ZERO, Vector3(PI / 2, 0, 0))
	part(shield, cyl(0.2, 0.2, 0.06), cloth, Vector3(0, 0, -0.01), Vector3(PI / 2, 0, 0))
	part(shield, sphere(0.06, 10), gold if not dark else steel, Vector3(0, 0, -0.04))

	var lantern := node(hips, Vector3(-0.36, -0.1, 0.12), "Lantern")
	part(lantern, box(Vector3(0.14, 0.2, 0.14)), mat(Color(0.12, 0.1, 0.08), 0.6, 0.7), Vector3.ZERO)
	var glass := part(lantern, box(Vector3(0.09, 0.14, 0.09)), mat(Color(1.0, 0.75, 0.4), 0.3, 0.0, Color(1.0, 0.65, 0.3), 4.0), Vector3.ZERO)
	part(lantern, box(Vector3(0.02, 0.1, 0.02)), leather, Vector3(0, 0.16, 0))

	return {
		"root": root, "hips": hips, "torso": torso, "head": head,
		"l_leg": l_leg, "r_leg": r_leg, "r_arm": r_arm, "l_arm": l_arm,
		"sword": sword, "blade": blade, "blade_mat": blade_mat, "shield": shield,
		"lantern": lantern, "lantern_glass": glass, "eyes": eyes, "steel": steel,
	}

# ---------------------------------------------------------------- wolf
static func build_wolf() -> Dictionary:
	var root := Node3D.new()
	var fur := mat(Color(0.1, 0.09, 0.09), 0.95, 0.0, Color.BLACK, 0.0, true)
	fur.uv1_scale = Vector3(4, 4, 4)
	var body := node(root, Vector3(0, 0.62, 0), "Body")
	part(body, capsule(0.24, 1.0), fur, Vector3.ZERO, Vector3(PI / 2, 0, 0))
	part(body, sphere(0.27, 14), fur, Vector3(0, 0.04, -0.3))
	var head := node(body, Vector3(0, 0.18, -0.62), "Head")
	part(head, box(Vector3(0.26, 0.24, 0.34)), fur, Vector3.ZERO)
	part(head, box(Vector3(0.16, 0.14, 0.28)), fur, Vector3(0, -0.05, -0.26))
	part(head, cyl(0.0, 0.06, 0.16, 6), fur, Vector3(-0.09, 0.18, 0.05))
	part(head, cyl(0.0, 0.06, 0.16, 6), fur, Vector3(0.09, 0.18, 0.05))
	var em := mat(Color(1, 0.8, 0.2), 0.4, 0.0, Color(1.0, 0.75, 0.2), 5.0)
	part(head, sphere(0.03, 8), em, Vector3(-0.08, 0.05, -0.16))
	part(head, sphere(0.03, 8), em, Vector3(0.08, 0.05, -0.16))
	var legs := []
	for p in [Vector3(-0.16, -0.1, -0.35), Vector3(0.16, -0.1, -0.35), Vector3(-0.16, -0.1, 0.35), Vector3(0.16, -0.1, 0.35)]:
		var leg := node(body, p)
		part(leg, capsule(0.07, 0.5), fur, Vector3(0, -0.25, 0))
		legs.append(leg)
	var tail := node(body, Vector3(0, 0.1, 0.55), "Tail")
	part(tail, capsule(0.07, 0.6), fur, Vector3(0, 0.05, 0.25), Vector3(PI / 2 - 0.5, 0, 0))
	return {"root": root, "body": body, "head": head, "legs": legs, "tail": tail, "mat": fur}

# ---------------------------------------------------------------- dragon
static func build_dragon() -> Dictionary:
	var root := Node3D.new()
	var scales := mat(Color(0.16, 0.035, 0.03), 0.55, 0.3, Color.BLACK, 0.0, true)
	scales.uv1_scale = Vector3(6, 6, 6)
	var belly := mat(Color(0.3, 0.16, 0.1), 0.7, 0.1)
	var membrane := mat(Color(0.35, 0.08, 0.06), 0.8, 0.0)
	membrane.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bone := mat(Color(0.55, 0.5, 0.42), 0.6, 0.1)
	var glow := mat(Color(1.0, 0.4, 0.1), 0.4, 0.0, Color(1.0, 0.35, 0.05), 5.0)
	var eye := mat(Color(1.0, 0.6, 0.1), 0.3, 0.0, Color(1.0, 0.55, 0.1), 9.0)

	var body := node(root, Vector3(0, 3.2, 0), "Body")
	part(body, capsule(1.7, 7.5), scales, Vector3.ZERO, Vector3(PI / 2, 0, 0))
	part(body, capsule(1.2, 6.0), belly, Vector3(0, -0.8, 0), Vector3(PI / 2, 0, 0))
	var chest := part(body, capsule(0.7, 2.5), glow, Vector3(0, -1.3, -1.8), Vector3(PI / 2, 0, 0), Vector3.ONE, "ChestGlow")
	for i in 7:
		part(body, cyl(0.0, 0.35, 1.1, 6), bone, Vector3(0, 1.6, -2.8 + i * 1.0), Vector3(0.3, 0, 0))

	var necks := []
	var prev := body
	var nseg := Vector3(0, 0.55, -1.55)
	for i in 4:
		var n := node(prev, Vector3(0, 1.0, -3.4) if i == 0 else nseg, "Neck%d" % i)
		var s := 1.0 - i * 0.14
		part(n, capsule(0.62 * s, 2.0), scales, Vector3(0, 0, -0.5), Vector3(PI / 2 - 0.3, 0, 0))
		part(n, cyl(0.0, 0.25 * s, 0.8, 5), bone, Vector3(0, 0.6 * s, -0.4), Vector3(0.2, 0, 0))
		necks.append(n)
		prev = n
	var head := node(prev, Vector3(0, 0.5, -1.6), "Head")
	part(head, box(Vector3(1.1, 0.95, 2.3)), scales, Vector3(0, 0, -0.5))
	part(head, box(Vector3(0.8, 0.5, 1.4)), scales, Vector3(0, -0.1, -1.9))
	var jaw := node(head, Vector3(0, -0.45, -0.3), "Jaw")
	part(jaw, box(Vector3(0.8, 0.3, 2.4)), belly, Vector3(0, -0.1, -1.0))
	for i in 5:
		part(jaw, cyl(0.0, 0.07, 0.3, 4), bone, Vector3(-0.3, 0.1, -0.6 - i * 0.35))
		part(jaw, cyl(0.0, 0.07, 0.3, 4), bone, Vector3(0.3, 0.1, -0.6 - i * 0.35))
	part(head, cyl(0.0, 0.22, 1.8, 6), bone, Vector3(-0.45, 0.5, 0.5), Vector3(-0.9, 0, -0.3))
	part(head, cyl(0.0, 0.22, 1.8, 6), bone, Vector3(0.45, 0.5, 0.5), Vector3(-0.9, 0, 0.3))
	var eyes := []
	eyes.append(part(head, sphere(0.14, 10), eye, Vector3(-0.42, 0.25, -1.2)))
	eyes.append(part(head, sphere(0.14, 10), eye, Vector3(0.42, 0.25, -1.2)))
	var mouth := node(head, Vector3(0, -0.3, -3.0), "Mouth")

	var wings := []
	for side in [-1.0, 1.0]:
		var w := node(body, Vector3(side * 1.3, 1.2, -0.5), "Wing")
		part(w, cyl(0.18, 0.28, 6.5), bone, Vector3(side * 3.2, 0.4, 0), Vector3(0, 0, PI / 2))
		part(w, cyl(0.1, 0.16, 5.0), bone, Vector3(side * 6.5, 0.3, 2.0), Vector3(0, 0.7 * side, PI / 2))
		part(w, box(Vector3(8.0, 0.08, 6.0)), membrane, Vector3(side * 4.2, 0.0, 2.4))
		part(w, box(Vector3(4.0, 0.08, 3.5)), membrane, Vector3(side * 8.0, 0.0, 3.8))
		wings.append(w)

	var legs := []
	for p in [Vector3(-1.5, -1.2, -1.8), Vector3(1.5, -1.2, -1.8), Vector3(-1.6, -1.2, 2.2), Vector3(1.6, -1.2, 2.2)]:
		var leg := node(body, p)
		part(leg, capsule(0.42, 2.4), scales, Vector3(0, -0.9, 0))
		part(leg, box(Vector3(0.9, 0.3, 1.2)), scales, Vector3(0, -2.0, -0.3))
		for c in 3:
			part(leg, cyl(0.0, 0.1, 0.5, 4), bone, Vector3(-0.3 + c * 0.3, -2.05, -0.95), Vector3(-PI / 2, 0, 0))
		legs.append(leg)

	var tails := []
	prev = body
	for i in 7:
		var t := node(prev, Vector3(0, 0.0, 3.6) if i == 0 else Vector3(0, 0, 1.5), "Tail%d" % i)
		var s := 1.0 - i * 0.12
		part(t, capsule(0.6 * s, 2.0), scales, Vector3(0, 0, 0.6), Vector3(PI / 2, 0, 0))
		part(t, cyl(0.0, 0.2 * s, 0.7, 5), bone, Vector3(0, 0.55 * s, 0.6), Vector3(-0.2, 0, 0))
		tails.append(t)
		prev = t
	part(prev, cyl(0.0, 0.3, 1.5, 4), bone, Vector3(0, 0, 1.6), Vector3(-PI / 2, 0, 0))

	return {
		"root": root, "body": body, "necks": necks, "head": head, "jaw": jaw, "mouth": mouth,
		"wings": wings, "legs": legs, "tails": tails, "eyes": eyes, "chest": chest,
		"eye_mat": eye, "glow_mat": glow, "scales": scales,
	}

# ---------------------------------------------------------------- particles
static func particles(amount: int, lifetime: float, dir: Vector3, spread: float, vmin: float, vmax: float, smin: float, smax: float, ca: Color, cb: Color, gravity: Vector3, emission_radius := 0.3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.explosiveness = 0.0
	p.randomness = 0.6
	var pm := ParticleProcessMaterial.new()
	pm.direction = dir
	pm.spread = spread
	pm.initial_velocity_min = vmin
	pm.initial_velocity_max = vmax
	pm.gravity = gravity
	pm.scale_min = smin
	pm.scale_max = smax
	pm.damping_min = 0.4
	pm.damping_max = 1.0
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = emission_radius
	var g := Gradient.new()
	g.set_color(0, ca)
	g.set_color(1, Color(cb.r, cb.g, cb.b, 0.0))
	g.add_point(0.55, cb)
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = soft_dot()
	m.disable_receive_shadows = true
	quad.material = m
	p.draw_pass_1 = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p

static func fire(scale := 1.0) -> GPUParticles3D:
	var p := particles(int(70 * scale), 0.9, Vector3.UP, 20.0, 1.0 * scale, 2.0 * scale, 0.18 * scale, 0.36 * scale,
		Color(1.0, 0.75, 0.3, 0.9), Color(0.9, 0.25, 0.04, 0.5), Vector3(0, 2.0, 0), 0.3 * scale)
	return p

static func embers(scale := 1.0) -> GPUParticles3D:
	var p := particles(int(40 * scale), 3.0, Vector3.UP, 60.0, 0.6, 1.8, 0.05, 0.14,
		Color(1.0, 0.7, 0.3, 1.0), Color(1.0, 0.3, 0.05, 0.6), Vector3(0, 0.6, 0), 0.6 * scale)
	return p

static func dragon_fire() -> GPUParticles3D:
	var p := particles(400, 0.9, Vector3(0, 0, -1), 14.0, 22.0, 30.0, 1.0, 2.6,
		Color(1.0, 0.9, 0.5, 1.0), Color(1.0, 0.25, 0.03, 0.7), Vector3(0, 3.0, 0), 0.4)
	p.emitting = false
	return p

# ---------------------------------------------------------------- campfire
static func build_campfire() -> Dictionary:
	var root := Node3D.new()
	var wood := mat(Color(0.15, 0.09, 0.05), 0.9, 0.0, Color.BLACK, 0.0, true)
	var stone := mat(Color(0.3, 0.29, 0.28), 0.95, 0.0, Color.BLACK, 0.0, true)
	var ember := mat(Color(0.3, 0.1, 0.03), 0.8, 0.0, Color(1.0, 0.35, 0.05), 3.0)
	for i in 3:
		part(root, cyl(0.09, 0.11, 1.2), wood, Vector3(0, 0.18, 0), Vector3(0.0, i * TAU / 3.0, 1.2))
	part(root, sphere(0.25, 10), ember, Vector3(0, 0.12, 0))
	for i in 8:
		var a := i * TAU / 8.0
		part(root, sphere(0.2, 8), stone, Vector3(cos(a) * 0.85, 0.08, sin(a) * 0.85), Vector3(0, a, 0), Vector3(1.0, 0.6, 0.8))
	var f := fire(1.0)
	f.position = Vector3(0, 0.25, 0)
	root.add_child(f)
	var e := embers(1.0)
	e.position = Vector3(0, 0.4, 0)
	root.add_child(e)
	var light := omni(root, Vector3(0, 1.1, 0), Color(1.0, 0.62, 0.3), 3.2, 16.0, true)
	return {"root": root, "light": light}

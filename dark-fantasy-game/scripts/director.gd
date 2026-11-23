extends Node3D
class_name Director
# Unskippable in-engine cutscenes with a dedicated cinematic camera.
# While a scene plays, graphics are pushed higher (thicker volumetrics,
# depth of field, 16K directional shadows).

var world: World
var hud: HUD
var cam: Camera3D
var attrs: CameraAttributesPractical
var active := false
var menu_roam := false
var roam_t := 0.0

func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = 48.0
	cam.near = 0.05
	cam.far = 700.0
	attrs = CameraAttributesPractical.new()
	attrs.dof_blur_far_enabled = false
	attrs.dof_blur_near_enabled = false
	attrs.dof_blur_amount = 0.07
	cam.attributes = attrs
	add_child(cam)

func _process(delta: float) -> void:
	if menu_roam and world != null:
		roam_t += delta
		var c: Vector3 = world.landmarks.chapel
		var a := roam_t * 0.045
		cam.global_position = c + Vector3(cos(a) * 23.0, 5.5 + sin(roam_t * 0.2) * 1.0, sin(a) * 23.0)
		cam.look_at(c + Vector3(0, 3.5, 0), Vector3.UP)
	if active and world != null:
		cam.h_offset = randf_range(-1, 1) * world.shake * 0.3
		cam.v_offset = randf_range(-1, 1) * world.shake * 0.3

func begin() -> void:
	Game.in_cutscene = true
	active = true
	var p := world.player
	p.input_enabled = false
	p.velocity = Vector3.ZERO
	p.attacking = false
	p.blocking = false
	hud.set_gameplay_visible(false)
	hud.set_prompt("")
	hud.letterbox(true)
	cam.make_current()
	_boost(true)

func end() -> void:
	_boost(false)
	hud.letterbox(false)
	hud.subtitle("")
	world.player.cam.make_current()
	world.player.input_enabled = true
	world.player.cutscene_walk = false
	hud.set_gameplay_visible(true)
	active = false
	Game.in_cutscene = false

func _boost(on: bool) -> void:
	world.fog_scale = 1.45 if on else 1.0
	attrs.dof_blur_far_enabled = on
	attrs.dof_blur_near_enabled = false
	attrs.dof_blur_far_distance = 45.0
	attrs.dof_blur_far_transition = 40.0
	attrs.dof_blur_near_distance = 0.8
	attrs.dof_blur_near_transition = 1.2
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	world.sun.light_angular_distance = 1.6 if on else 1.2

func say(t: String, sec: float) -> void:
	hud.subtitle(t)
	await get_tree().create_timer(sec).timeout
	hud.subtitle("")

func _look(from: Vector3, at: Vector3) -> void:
	cam.global_position = from
	if from.distance_to(at) > 0.01:
		cam.look_at(at, Vector3.UP)

func shot(from: Vector3, at: Vector3, to: Vector3, at_to: Vector3, dur: float) -> void:
	_look(from, at)
	var tw := create_tween()
	tw.tween_method(func(t: float):
		_look(from.lerp(to, t), at.lerp(at_to, t)), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

func track(from: Vector3, to: Vector3, target: Node3D, offset: Vector3, dur: float) -> void:
	var tw := create_tween()
	tw.tween_method(func(t: float):
		_look(from.lerp(to, t), target.global_position + offset), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

func _kneel(p: Player, on: bool, dur: float) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p.parts.hips, "position:y", 0.55 if on else 0.95, dur)
	tw.tween_property(p.parts.l_leg, "rotation:x", -1.5 if on else 0.0, dur)
	tw.tween_property(p.parts.r_leg, "rotation:x", 0.6 if on else 0.0, dur)
	tw.tween_property(p.parts.torso, "rotation:x", 0.35 if on else 0.0, dur)
	tw.tween_property(p.parts.head, "rotation:x", 0.4 if on else 0.0, dur)
	if dur > 0.0:
		await tw.finished

# ---------------------------------------------------------------- 1. The Oath
func play_intro() -> void:
	begin()
	var p := world.player
	var c: Vector3 = world.landmarks.start
	p.global_position = c + Vector3(0, 0.3, 0)
	p.face_point(c + Vector3(0, 0, -3.5))
	p.set_lantern(false)
	await _kneel(p, true, 0.0)
	hud.set_fade(1.0)
	_look(c + Vector3(3.0, 0.7, -6.5), c + Vector3(0, 1.1, 0))
	hud.fade_to(0.0, 3.5)
	await shot(c + Vector3(3.0, 0.7, -6.5), c + Vector3(0, 1.1, 0), c + Vector3(1.7, 0.9, -4.3), c + Vector3(0, 1.2, 0), 8.0)
	await say("The sun went out the day the forest took the king.", 0.1)
	hud.subtitle("The sun went out the day the forest took the king.")
	var far: Vector3 = c + (world.landmarks.chapel - c).normalized() * 60.0 + Vector3(0, 4, 0)
	await shot(c + Vector3(-1.4, 2.3, 2.8), far, c + Vector3(-0.6, 2.0, 1.6), far, 7.0)
	hud.subtitle("The knights who tried never came back.")
	await get_tree().create_timer(0.5).timeout
	_kneel(p, false, 1.4)
	await shot(c + Vector3(-2.2, 1.0, -2.0), c + Vector3(-0.35, 0.9, 0.1), c + Vector3(-1.2, 0.95, -0.9), c + Vector3(-0.35, 0.85, 0.1), 5.0)
	p.set_lantern(true)
	Sfx.play("ui", -4.0, 0.0)
	p.lantern_light.light_energy = 6.0
	world.flash = 0.6
	hud.subtitle("There is a blade in there that can kill what did this.")
	await shot(c + Vector3(-1.2, 0.95, -0.9), c + Vector3(-0.35, 0.85, 0.1), c + Vector3(2.4, 1.6, -3.2), c + Vector3(0, 1.3, 0), 5.0)
	hud.subtitle("I will bring it back. Or I'll die trying.")
	await get_tree().create_timer(3.2).timeout
	await hud.fade_to(1.0, 1.5)
	end()
	p.face_point(world.landmarks.chapel)
	hud.fade_to(0.0, 2.0)

# ---------------------------------------------------------------- 2. The Sword
func play_sword() -> void:
	begin()
	var p := world.player
	var s: Vector3 = world.landmarks.shrine
	p.global_position = s + Vector3(0, 0.3, 9.5)
	p.face_point(s)
	hud.subtitle("")
	await shot(s + Vector3(-15, 1.0, 13), s + Vector3(0, 3, 0), s + Vector3(-9, 2.2, 9), s + Vector3(0, 2.5, 0), 6.0)
	hud.subtitle("A hundred years in the dark. And it is still shining.")
	p.cutscene_walk = true
	var mv := create_tween()
	mv.tween_property(p, "global_position", s + Vector3(0, 0.3, 3.4), 4.0)
	await track(s + Vector3(2.5, 1.4, -1.5), s + Vector3(1.8, 1.6, 0.5), p, Vector3(0, 1.3, 0), 4.0)
	p.cutscene_walk = false
	hud.subtitle("")
	# climb onto the pedestal
	var climb := create_tween()
	climb.tween_property(p, "global_position", s + Vector3(0, 1.0, 2.2), 0.9).set_trans(Tween.TRANS_SINE)
	climb.parallel().tween_property(p.parts.hips, "position:y", 0.75, 0.45)
	climb.tween_property(p, "global_position", s + Vector3(0, 1.55, 0.85), 0.9).set_trans(Tween.TRANS_SINE)
	climb.parallel().tween_property(p.parts.hips, "position:y", 0.95, 0.45)
	p.cutscene_walk = true
	await shot(s + Vector3(3.4, 2.6, 4.2), s + Vector3(0, 2.0, 1.4), s + Vector3(2.8, 2.5, 3.0), s + Vector3(0, 2.2, 0.6), 2.0)
	p.cutscene_walk = false
	p.face_point(s)
	# kneel and take the hilt with both hands
	_kneel(p, true, 0.9)
	var grab := create_tween().set_parallel(true)
	grab.tween_property(p.parts.r_arm, "rotation:x", 1.3, 0.9)
	grab.tween_property(p.parts.l_arm, "rotation:x", 1.3, 0.9)
	grab.tween_property(p.parts.r_arm, "rotation:y", -0.35, 0.9)
	grab.tween_property(p.parts.l_arm, "rotation:y", 0.35, 0.9)
	await shot(s + Vector3(2.4, 2.4, 2.4), s + Vector3(0, 2.1, 0.4), s + Vector3(1.9, 2.3, 1.7), s + Vector3(0, 2.1, 0.3), 1.6)
	# struggle: three hard tugs, it will not give
	for i in 3:
		var tug := create_tween()
		tug.tween_property(p.parts.torso, "rotation:x", -0.35, 0.35).set_trans(Tween.TRANS_SINE)
		tug.parallel().tween_property(world.sword_pickup, "position:y", 1.42, 0.35)
		tug.tween_property(p.parts.torso, "rotation:x", 0.3, 0.25).set_trans(Tween.TRANS_BACK)
		tug.parallel().tween_property(world.sword_pickup, "position:y", 1.3, 0.25)
		Sfx.play("hurt", -12.0, 0.2)
		world.shake = 0.25
		await get_tree().create_timer(0.75).timeout
		if i == 0:
			hud.subtitle("Come on...")
		elif i == 2:
			hud.subtitle("A hundred years in the stone. Let go.")
	await get_tree().create_timer(0.6).timeout
	hud.subtitle("")
	var pull := create_tween().set_parallel(true)
	pull.tween_property(p.parts.l_arm, "rotation:x", 2.6, 2.6)
	pull.tween_property(p.parts.l_arm, "rotation:y", 0.0, 2.6)
	pull.tween_property(p.parts.r_arm, "rotation:y", 0.0, 2.6)
	pull.tween_property(p.parts.torso, "rotation:x", -0.5, 2.6)
	Sfx.play("shimmer", 2.0, 0.0)
	pull.tween_property(world.sword_pickup, "position:y", 2.9, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	pull.tween_property(world.shrine_light, "light_energy", 45.0, 2.6)
	pull.tween_property(world.beam_mat, "albedo_color:a", 0.5, 2.6)
	pull.tween_property(p.parts.r_arm, "rotation:x", 2.7, 2.6)
	hud.subtitle("It is lighter than I thought.")
	world.shake = 0.35
	await shot(s + Vector3(1.7, 1.9, 2.4), s + Vector3(0, 2.0, 0), s + Vector3(2.4, 2.6, 3.4), s + Vector3(0, 3.2, 0), 2.8)
	world.sword_pickup.visible = false
	p.set_sword(true)
	Game.has_sword = true
	world.flash = 2.5
	world.shake = 0.8
	var calm := create_tween().set_parallel(true)
	calm.tween_property(world.shrine_light, "light_energy", 0.6, 3.0)
	calm.tween_property(world.beam_mat, "albedo_color:a", 0.0, 4.0)
	calm.tween_property(p.parts.r_arm, "rotation:x", 0.0, 3.0).set_delay(2.0)
	calm.tween_property(p.parts.l_arm, "rotation:x", 0.0, 3.0).set_delay(2.0)
	calm.tween_property(p.parts.torso, "rotation:x", 0.0, 2.0).set_delay(1.0)
	_kneel(p, false, 2.0)
	# the sky cracks
	world.locked = true
	world.lock_value = 1.0
	world.night_rate = 0.5
	hud.subtitle("")
	var d := world.spawn_dragon()
	d.visible = true
	d.controlled = true
	d.flying = true
	d.global_position = s + Vector3(-70, 38, 45)
	var fly := create_tween()
	fly.tween_property(d, "global_position", s + Vector3(75, 30, -55), 7.0)
	d.look_at(s + Vector3(75, 30, -55), Vector3.UP)
	await shot(s + Vector3(6, 2, 8), p.global_position + Vector3(0, 1.4, 0), s + Vector3(9, 6, 14), s + Vector3(-20, 34, 10), 3.0)
	world.flash = 2.0
	Sfx.play("roar", 4.0, 0.0)
	hud.subtitle("No...")
	await track(s + Vector3(9, 6, 14), s + Vector3(10, 7, 15), d, Vector3(0, 2, 0), 4.0)
	world.flash = 1.2
	world.shake = 0.6
	hud.subtitle("It was never hidden from me. It was bait.")
	await get_tree().create_timer(3.5).timeout
	d.visible = false
	await hud.fade_to(1.0, 1.5)
	world.night_rate = 1.0 / 14.0
	world.locked = false
	world.phase = "night"
	world.phase_t = 0.0
	world.dusk_len = 70.0
	world.night_len = 300.0
	world.night = 1.0
	end()
	hud.fade_to(0.0, 2.0)

# ---------------------------------------------------------------- 3. The Dragon Enters
func play_dragon_enters() -> void:
	begin()
	var p := world.player
	var h: Vector3 = world.landmarks.hill
	var app := h + Vector3(18, 0, 10)
	app.y = world.height(app.x, app.z) + 0.3
	p.global_position = app
	p.face_point(h)
	var d := world.spawn_dragon()
	d.visible = true
	d.controlled = true
	d.flying = true
	d.fire_on = false
	d.global_position = h + Vector3(-40, 75, -70)
	d.look_at(h + Vector3(0, 2, 0), Vector3.UP)
	world.locked = true
	world.lock_value = 1.0
	world.red_target = 0.75
	hud.subtitle("")
	var desc := create_tween()
	desc.tween_property(d, "global_position", h + Vector3(0, 0, 0), 7.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await shot(app + Vector3(1.6, 0.4, 1.4), h + Vector3(-30, 60, -60), app + Vector3(1.2, 0.5, 1.0), h + Vector3(-10, 30, -20), 4.0)
	hud.subtitle("There you are.")
	await track(h + Vector3(-5, 4, 36), h + Vector3(8, 3, 32), d, Vector3(0, 4, 0), 3.5)
	world.impact_at(h, 1.8)
	d.flying = false
	world.flash = 0.8
	hud.subtitle("")
	await get_tree().create_timer(0.6).timeout
	var tw := create_tween()
	tw.tween_method(func(t: float):
		_look(d.head_pos() + d.head_forward() * 7.0 + Vector3(0, 1.0, 0), d.head_pos()), 0.0, 1.0, 0.1)
	d.fire_on = true
	world.shake = 0.9
	await get_tree().create_timer(1.8).timeout
	d.fire_on = false
	hud.subtitle("So this is what took the sun.")
	var ps := p.global_position
	var draw := create_tween()
	draw.tween_property(p.parts.r_arm, "rotation:x", 2.5, 1.2).set_trans(Tween.TRANS_SINE)
	await shot(ps + Vector3(1.6, 1.2, -1.8), ps + Vector3(0, 1.3, 0), ps + Vector3(1.1, 1.5, -1.3), ps + Vector3(0.2, 1.6, 0), 3.2)
	hud.subtitle("Then let us end it.")
	await get_tree().create_timer(2.2).timeout
	var low := create_tween()
	low.tween_property(p.parts.r_arm, "rotation:x", 0.0, 0.6)
	await hud.fade_to(1.0, 0.8)
	end()
	d.enter_phase(1)
	hud.fade_to(0.0, 1.0)

# ---------------------------------------------------------------- 4. The Last Blow
func play_last_blow() -> void:
	begin()
	var d := world.dragon
	var p := world.player
	d.controlled = true
	d.fire_on = false
	d.flying = false
	var necks: Array = d.parts.necks
	var low := create_tween().set_parallel(true)
	low.tween_property(necks[0], "rotation:x", 0.95, 1.8)
	low.tween_property(necks[1], "rotation:x", 0.4, 1.8)
	low.tween_property(d.parts.root, "position:y", -1.2, 1.8)
	await get_tree().create_timer(1.9).timeout
	var hp := d.head_pos()
	var fwd := d.head_forward()
	fwd.y = 0.0
	fwd = fwd.normalized()
	var pp := hp + fwd * 4.2
	pp.y = world.height(pp.x, pp.z) + 0.3
	p.global_position = pp
	p.face_point(hp)
	var center := (hp + pp) * 0.5
	var tw := create_tween()
	tw.tween_method(func(t: float):
		var a := -0.6 + t * 1.6
		_look(center + Vector3(cos(a) * 11.0, 2.8, sin(a) * 11.0), center + Vector3(0, 1.0, 0)), 0.0, 1.0, 8.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	var raise := create_tween()
	raise.tween_property(p.parts.r_arm, "rotation:x", 2.85, 2.6).set_trans(Tween.TRANS_SINE)
	hud.subtitle("For the king.")
	await shot(pp + Vector3(1.8, 1.1, 1.4), pp + Vector3(0, 1.4, 0), pp + Vector3(1.2, 1.6, 0.6), pp + Vector3(0.1, 1.7, -0.3), 2.7)
	hud.subtitle("For the sun.")
	await get_tree().create_timer(1.2).timeout
	var thrust := create_tween()
	thrust.tween_property(p.parts.r_arm, "rotation:x", 1.25, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(0.12).timeout
	Sfx.play("hit", 4.0, 0.0)
	Sfx.play("roar", 2.0, 0.0)
	world.flash = 4.0
	world.shake = 1.2
	hud.subtitle("")
	var die := create_tween().set_parallel(true)
	die.tween_property(d.parts.eye_mat, "emission_energy_multiplier", 0.0, 3.5)
	die.tween_property(d.parts.glow_mat, "emission_energy_multiplier", 0.0, 3.5)
	die.tween_property(d.parts.body.get_node("ChestLight"), "light_energy", 0.0, 3.0)
	die.tween_property(d.parts.root, "position:y", -2.2, 3.0)
	die.tween_property(necks[0], "rotation:x", 1.25, 3.0)
	for w in d.parts.wings:
		die.tween_property(w, "rotation:z", 0.0, 3.0)
	await shot(hp + fwd * 1.5 + Vector3(2.5, 0.6, 0), hp, hp + fwd * 2.5 + Vector3(3.5, 1.4, 0.5), hp + Vector3(0, -0.5, 0), 5.0)
	await get_tree().create_timer(1.5).timeout
	await hud.fade_to(1.0, 2.5)
	end()

# ---------------------------------------------------------------- 5. Sunrise
func play_ending() -> void:
	begin()
	hud.set_fade(1.0)
	var p := world.player
	var c: Vector3 = world.landmarks.start
	var dirn: Vector3 = (world.landmarks.chapel - c).normalized()
	var from_p: Vector3 = c + dirn * 30.0
	from_p.y = world.height(from_p.x, from_p.z) + 0.3
	var to_p: Vector3 = c + dirn * 6.0
	to_p.y = world.height(to_p.x, to_p.z) + 0.3
	p.global_position = from_p
	p.face_point(to_p)
	p.set_lantern(false)
	if world.dragon != null:
		world.dragon.visible = false
	world.clear_enemies()
	world.locked = true
	world.lock_value = 0.0
	world.night_rate = 0.09
	world.red_target = 0.0
	world.sun_override = -10.0
	var sunrise := create_tween().set_parallel(true)
	sunrise.tween_property(world, "sun_override", 32.0, 26.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	sunrise.tween_property(world, "fog_scale", 0.5, 20.0)
	sunrise.tween_property(world, "red_tint", 0.0, 3.0)
	p.cutscene_walk = true
	var walk := create_tween()
	walk.tween_property(p, "global_position", to_p, 22.0)
	hud.fade_to(0.0, 4.0)
	var side := Vector3(-dirn.z, 0, dirn.x)
	var tr := create_tween()
	tr.tween_method(func(t: float):
		var pos: Vector3 = p.global_position - dirn * 4.5 + side * (2.5 - t * 1.0) + Vector3(0, 0.9 + t * 0.6, 0)
		_look(pos, p.global_position + Vector3(0, 1.3, 0)), 0.0, 1.0, 22.0)
	await get_tree().create_timer(5.0).timeout
	hud.subtitle("The forest was quiet.")
	await get_tree().create_timer(5.0).timeout
	hud.subtitle("For the first time in a hundred years, the sun rose.")
	await get_tree().create_timer(6.0).timeout
	hud.subtitle("")
	await get_tree().create_timer(5.0).timeout
	p.cutscene_walk = false
	hud.show_end()
	await get_tree().create_timer(7.0).timeout
	await hud.fade_to(1.0, 3.0)
	Game.stage = Game.Stage.DONE
	Game.in_cutscene = false
	active = false

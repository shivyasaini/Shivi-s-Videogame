extends Node3D
class_name Dragon
# The dragon. Phase 1: aerial strafes + vulnerable landings. Phase 2: ground brawl.
# Phase 3: flees to the shrine. Phase 4: final wounded fight.

signal defeated
signal phase_changed(p: int)

var world = null
var player: Player
var parts: Dictionary
var max_hp := 1000.0
var hp := 1000.0
var phase := 0
var arena := Vector3.ZERO
var state := "circle"
var state_t := 0.0
var circle_a := 0.0
var t := 0.0
var fire_on := false
var fire_drop_t := 0.0
var dead := false
var controlled := false
var strafe_from := Vector3.ZERO
var strafe_to := Vector3.ZERO
var land_pos := Vector3.ZERO
var flying := true
var attack_cd := 0.0
var fire_cd := 0.0
var bite_cd := 0.0
var tail_cd := 0.0
var fire_t := 0.0
var busy := false
var hurt_t := 0.0
var fire_particles: GPUParticles3D
var fire_light: OmniLight3D
var fly_speed := 1.0
var dmg_scale := 1.0
var speed_scale := 1.0
var fire_snd: AudioStreamPlayer3D
var flap_t := 0.0
var was_fire := false

func _ready() -> void:
	parts = Models.build_dragon()
	add_child(parts.root)
	fire_particles = Models.dragon_fire()
	parts.mouth.add_child(fire_particles)
	fire_light = Models.omni(parts.mouth, Vector3(0, 0, -3), Color(1.0, 0.45, 0.1), 0.0, 22.0, true)
	fire_snd = Sfx.loop_at("fire_loop", parts.mouth, -80.0, 90.0)
	var cg := Models.omni(parts.body, Vector3(0, -1.5, -1.5), Color(1.0, 0.4, 0.1), 9.0, 30.0, false)
	Models.omni(parts.body, Vector3(0, 3.5, 0), Color(0.9, 0.3, 0.2), 5.0, 26.0, false)
	Models.omni(parts.head, Vector3(0, 0.3, -1.0), Color(1.0, 0.55, 0.15), 1.5, 6.0, false)
	cg.name = "ChestLight"

func body_pos() -> Vector3:
	return parts.body.global_position

func head_pos() -> Vector3:
	return parts.head.global_position

func head_forward() -> Vector3:
	return -parts.head.global_transform.basis.z

func ground_y(x: float, z: float) -> float:
	if world != null:
		return world.height(x, z)
	return 0.0

func enter_phase(p: int) -> void:
	phase = p
	Sfx.play_at("roar", head_pos(), 4.0, 0.1)
	phase_changed.emit(p)
	match p:
		1:
			controlled = false
			flying = true
			state = "takeoff"
			state_t = 0.0
			busy = false
		2:
			controlled = false
			flying = false
			state = "ground"
			busy = false
			var gp := global_position
			gp.y = ground_y(gp.x, gp.z)
			global_position = gp
		3:
			controlled = false
			flying = true
			state = "flee"
			state_t = 0.0
			fire_on = false
			busy = false
		4:
			controlled = false
			flying = false
			state = "ground"
			busy = false
			speed_scale = 0.75
			dmg_scale = 0.85

func take_damage(amount: float, _from: Vector3) -> void:
	if dead or phase == 0 or phase == 3 or controlled:
		return
	if phase == 1 and state != "landed":
		amount *= 0.3
	hp -= amount
	hurt_t = 0.18
	parts.scales.emission_enabled = true
	parts.scales.emission = Color(1.0, 0.2, 0.1)
	parts.scales.emission_energy_multiplier = 1.2
	if phase == 1 and hp <= 640.0:
		enter_phase(2)
	elif phase == 2 and hp <= 300.0:
		hp = 300.0
		enter_phase(3)
	elif phase == 4 and hp <= 0.0:
		hp = 0.0
		dead = true
		controlled = true
		fire_on = false
		defeated.emit()

func reset_for_phase(p: int, pos: Vector3) -> void:
	dead = false
	global_position = pos
	match p:
		1:
			hp = 1000.0
		2:
			hp = 640.0
		4:
			hp = 300.0
	enter_phase(p)

func _process(delta: float) -> void:
	t += delta
	hurt_t = maxf(hurt_t - delta, 0.0)
	if hurt_t <= 0.0 and parts.scales.emission_enabled:
		parts.scales.emission_enabled = false
	_animate(delta)
	if fire_on != was_fire:
		was_fire = fire_on
		fire_snd.volume_db = 2.0 if fire_on else -80.0
		if fire_on:
			Sfx.play_at("roar", head_pos(), 2.0, 0.15)
	if flying and visible:
		flap_t -= delta
		if flap_t <= 0.0:
			flap_t = 1.5
			Sfx.play_at("flap", body_pos(), -2.0, 0.1)
	if fire_on:
		fire_particles.emitting = true
		fire_light.light_energy = 6.0 + sin(t * 40.0) * 1.5
		_fire_damage(delta)
	else:
		fire_particles.emitting = false
		fire_light.light_energy = 0.0
	if dead or controlled or phase == 0 or player == null:
		return
	if Game.in_cutscene:
		return
	attack_cd = maxf(attack_cd - delta, 0.0)
	fire_cd = maxf(fire_cd - delta, 0.0)
	bite_cd = maxf(bite_cd - delta, 0.0)
	tail_cd = maxf(tail_cd - delta, 0.0)
	match phase:
		1:
			_aerial(delta)
		2, 4:
			_ground(delta)
		3:
			_flee(delta)

func _animate(delta: float) -> void:
	var wings: Array = parts.wings
	var flap := 0.0
	if flying:
		flap = sin(t * 4.2) * 0.55
	elif state == "landed" or state == "wait":
		flap = 0.95 + sin(t * 1.2) * 0.03
	else:
		flap = 0.75 + sin(t * 1.5) * 0.06
	wings[0].rotation.z = lerpf(wings[0].rotation.z, -flap, 6.0 * delta)
	wings[1].rotation.z = lerpf(wings[1].rotation.z, flap, 6.0 * delta)
	var necks: Array = parts.necks
	for i in necks.size():
		necks[i].rotation.x = lerpf(necks[i].rotation.x, (-0.15 if flying else 0.1) + sin(t * 1.3 + i) * 0.04, 3.0 * delta)
	var tails: Array = parts.tails
	for i in tails.size():
		tails[i].rotation.y = sin(t * 1.6 - i * 0.6) * 0.14
		tails[i].rotation.x = lerpf(tails[i].rotation.x, (0.08 if flying else -0.03), 3.0 * delta)
	parts.jaw.rotation.x = lerpf(parts.jaw.rotation.x, (0.6 if fire_on else 0.05), 10.0 * delta)
	var legs: Array = parts.legs
	for l in legs:
		l.rotation.x = lerpf(l.rotation.x, (0.9 if flying else 0.0), 4.0 * delta)
	parts.body.position.y = 3.2 + (sin(t * 4.2 + 1.0) * 0.35 if flying else 0.0)
	parts.chest.material_override.emission_energy_multiplier = 4.0 + sin(t * 2.0) * 1.5 + (3.0 if fire_on else 0.0)

func _move_towards(target: Vector3, speed: float, delta: float, turn := 2.5) -> float:
	var d := target - global_position
	var dist := d.length()
	if dist < 0.01:
		return 0.0
	var step := minf(speed * delta, dist)
	global_position += d.normalized() * step
	var hd := Vector3(d.x, 0, d.z)
	if hd.length() > 0.5:
		rotation.y = lerp_angle(rotation.y, atan2(-hd.x, -hd.z), turn * delta)
	var pitch := clampf(-d.y / maxf(dist, 1.0), -0.45, 0.45)
	rotation.x = lerpf(rotation.x, pitch * 0.7, 2.0 * delta)
	return dist

func _aerial(delta: float) -> void:
	state_t += delta
	match state:
		"takeoff":
			var target := arena + Vector3(cos(circle_a) * 34.0, 24.0, sin(circle_a) * 34.0)
			if _move_towards(target, 18.0, delta) < 3.0 or state_t > 6.0:
				state = "circle"
				state_t = 0.0
		"circle":
			circle_a += delta * 0.35
			var target := arena + Vector3(cos(circle_a) * 34.0, 24.0, sin(circle_a) * 34.0)
			_move_towards(target, 20.0, delta, 3.0)
			if state_t > 6.0:
				state = "strafe_in"
				state_t = 0.0
				var dirn := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
				var pp := player.global_position
				strafe_from = pp + dirn * 48.0 + Vector3(0, 9.0, 0)
				strafe_to = pp - dirn * 48.0 + Vector3(0, 9.0, 0)
		"strafe_in":
			if _move_towards(strafe_from, 26.0, delta, 3.0) < 4.0 or state_t > 6.0:
				state = "strafe"
				state_t = 0.0
		"strafe":
			var d := _move_towards(strafe_to, 24.0, delta, 4.0)
			var ht := global_position.distance_to(player.global_position)
			fire_on = ht < 38.0
			if fire_on:
				fire_drop_t -= delta
				if fire_drop_t <= 0.0:
					fire_drop_t = 0.28
					var hp2 := head_pos() + head_forward() * 6.0
					hp2.y = ground_y(hp2.x, hp2.z)
					if world != null:
						world.add_fire_patch(hp2, 7.0)
			if d < 4.0 or state_t > 7.0:
				fire_on = false
				state = "land_in"
				state_t = 0.0
				var a := randf() * TAU
				land_pos = arena + Vector3(cos(a) * 10.0, 0, sin(a) * 10.0)
				land_pos.y = ground_y(land_pos.x, land_pos.z)
		"land_in":
			var d := _move_towards(land_pos, 16.0, delta, 2.5)
			if d < 1.5 or state_t > 7.0:
				global_position = land_pos
				rotation.x = 0.0
				flying = false
				state = "landed"
				state_t = 0.0
				if world != null:
					world.impact_at(land_pos, 1.0)
		"landed":
			var to := player.global_position - global_position
			to.y = 0.0
			if to.length() > 0.5:
				rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 0.8 * delta)
			if state_t > 7.5:
				flying = true
				state = "takeoff"
				state_t = 0.0

func _ground(delta: float) -> void:
	var to := player.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	var dirn := to.normalized() if dist > 0.01 else Vector3.ZERO
	if not busy:
		var ang := absf(wrapf(atan2(-dirn.x, -dirn.z) - rotation.y, -PI, PI))
		rotation.y = lerp_angle(rotation.y, atan2(-dirn.x, -dirn.z), 1.6 * delta)
		if dist > 11.0:
			global_position += dirn * 5.5 * speed_scale * delta
		elif ang < 0.5 and attack_cd <= 0.0:
			if fire_cd <= 0.0 and dist < 20.0:
				_do_fire()
			elif bite_cd <= 0.0 and dist < 9.0:
				_do_bite()
			elif tail_cd <= 0.0 and dist < 12.0:
				_do_tail()
		elif ang > 2.3 and tail_cd <= 0.0 and dist < 12.0 and attack_cd <= 0.0:
			_do_tail()
	global_position.y = ground_y(global_position.x, global_position.z)
	rotation.x = lerpf(rotation.x, 0.0, 3.0 * delta)

func _do_fire() -> void:
	busy = true
	fire_cd = 8.0
	attack_cd = 2.0
	var necks: Array = parts.necks
	var tw := create_tween()
	tw.tween_property(necks[0], "rotation:x", -0.5, 0.6)
	await tw.finished
	if dead or controlled:
		busy = false
		return
	fire_on = true
	await get_tree().create_timer(3.0).timeout
	fire_on = false
	var tw2 := create_tween()
	tw2.tween_property(necks[0], "rotation:x", 0.1, 0.5)
	busy = false

func _do_bite() -> void:
	busy = true
	bite_cd = 3.5
	attack_cd = 1.2
	var necks: Array = parts.necks
	var tw := create_tween()
	tw.tween_property(necks[0], "rotation:x", -0.7, 0.45)
	tw.tween_property(necks[0], "rotation:x", 0.7, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(necks[0], "rotation:x", 0.1, 0.5)
	await get_tree().create_timer(0.57).timeout
	if not dead and not controlled and player != null:
		if player.global_position.distance_to(head_pos()) < 6.0:
			player.take_damage(32.0 * dmg_scale, head_pos())
	await get_tree().create_timer(0.5).timeout
	busy = false

func _do_tail() -> void:
	busy = true
	tail_cd = 6.0
	attack_cd = 1.0
	var tails: Array = parts.tails
	var tw := create_tween()
	tw.tween_property(tails[0], "rotation:y", 1.2, 0.4)
	tw.tween_property(tails[0], "rotation:y", -1.4, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(tails[0], "rotation:y", 0.0, 0.6)
	await get_tree().create_timer(0.5).timeout
	if not dead and not controlled and player != null:
		var back := global_position + global_transform.basis.z * 6.0
		if player.global_position.distance_to(back) < 9.0:
			player.take_damage(26.0 * dmg_scale, global_position)
	await get_tree().create_timer(0.6).timeout
	busy = false

func _flee(delta: float) -> void:
	state_t += delta
	if world == null:
		return
	var target: Vector3 = world.landmarks["shrine"] + Vector3(0, 0, 14)
	target.y = ground_y(target.x, target.z)
	if state == "flee":
		var up := target + Vector3(0, 40.0, 0)
		if state_t < 4.0:
			_move_towards(global_position + Vector3(0, 30, 0) + (target - global_position).normalized() * 20.0, 22.0, delta)
		else:
			var d := _move_towards(target + Vector3(0, 0.0, 0), 30.0, delta, 2.5)
			if d < 3.0:
				global_position = target
				rotation.x = 0.0
				flying = false
				state = "wait"
				world.impact_at(target, 0.6)
	elif state == "wait":
		var to := player.global_position - global_position
		to.y = 0.0
		if to.length() > 0.5:
			rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), 0.6 * delta)
		if to.length() < 34.0:
			world.on_dragon_cornered()

func _fire_damage(delta: float) -> void:
	if player == null or player.dead:
		return
	var v := player.global_position + Vector3(0, 1, 0) - head_pos()
	var dist := v.length()
	if dist < 22.0 and dist > 0.01:
		var ang := head_forward().angle_to(v.normalized())
		if ang < 0.42:
			player.take_damage(16.0 * dmg_scale * delta, head_pos(), true)

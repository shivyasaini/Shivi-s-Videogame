extends CharacterBody3D
class_name Enemy
# Night creatures: "wolf" (fast, circles, lunges) and "hollow" (dead crusader, slow, heavy).

signal died(enemy)

var kind := "wolf"
var hp := 45.0
var max_hp := 45.0
var speed := 6.5
var dmg := 12.0
var attack_range := 1.9
var attack_cd := 1.4
var cd := 0.0
var dead := false
var player: Player
var world = null
var parts: Dictionary
var model: Node3D
var anim_t := 0.0
var strafe_phase := 0.0
var lunge_t := 0.0
var lunge_dir := Vector3.ZERO
var winding := false
var flash_t := 0.0
var base_color := Color.BLACK
var growl_t := 0.0

func setup(k: String, p: Player, w) -> void:
	kind = k
	player = p
	world = w

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2
	floor_max_angle = deg_to_rad(55)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	add_child(cs)
	strafe_phase = randf() * TAU
	if kind == "wolf":
		parts = Models.build_wolf()
		cap.radius = 0.35
		cap.height = 1.2
		cs.position = Vector3(0, 0.6, 0)
		hp = 45.0
		speed = 6.6
		dmg = 12.0
		attack_range = 2.0
		attack_cd = 1.5
	else:
		parts = Models.build_knight(true)
		cap.radius = 0.4
		cap.height = 1.8
		cs.position = Vector3(0, 0.9, 0)
		hp = 150.0
		speed = 3.1
		dmg = 26.0
		attack_range = 2.5
		attack_cd = 2.3
	cs.shape = cap
	max_hp = hp
	model = parts.root
	add_child(model)
	if kind == "hollow":
		Models.omni(parts.head, Vector3(0, 0.12, -0.2), Color(1.0, 0.25, 0.1), 0.6, 3.0, false)
	add_to_group("enemy")
	growl_t = randf_range(2.0, 6.0)

func _physics_process(delta: float) -> void:
	if dead:
		return
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = -1.0
	cd = maxf(cd - delta, 0.0)
	flash_t = maxf(flash_t - delta, 0.0)
	growl_t -= delta
	if growl_t <= 0.0 and player != null and global_position.distance_to(player.global_position) < 30.0:
		growl_t = randf_range(5.0, 11.0)
		Sfx.play_at("growl", global_position, -6.0 if kind == "wolf" else -10.0, 0.2)
	if flash_t <= 0.0 and parts.has("mat"):
		parts.mat.emission_enabled = false

	if player == null or player.dead or Game.in_cutscene:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
		move_and_slide()
		return

	var to := player.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	var dirn := to.normalized() if dist > 0.01 else Vector3.ZERO
	var move := Vector3.ZERO

	# fear of campfires
	var fire_push := Vector3.ZERO
	if world != null:
		for cf in world.campfires:
			var d: Vector3 = global_position - cf.pos
			d.y = 0.0
			if d.length() < 7.5 and d.length() > 0.01:
				fire_push += d.normalized() * (7.5 - d.length()) * 0.6
	# separation from other enemies
	var sep := Vector3.ZERO
	for e in get_tree().get_nodes_in_group("enemy"):
		if e == self or e.dead:
			continue
		var d2: Vector3 = global_position - e.global_position
		d2.y = 0.0
		if d2.length() < 2.0 and d2.length() > 0.01:
			sep += d2.normalized() * (2.0 - d2.length())

	if lunge_t > 0.0:
		lunge_t -= delta
		move = lunge_dir * 12.0
		if lunge_t <= 0.0 and dist < attack_range + 0.9:
			player.take_damage(dmg, global_position)
	elif winding:
		move = Vector3.ZERO
	elif dist > attack_range:
		move = dirn * speed
		if kind == "wolf" and dist < 7.0:
			var side := Vector3(-dirn.z, 0, dirn.x)
			move = (dirn * 0.7 + side * sin(Time.get_ticks_msec() * 0.001 * 1.2 + strafe_phase) * 0.9).normalized() * speed
			if cd <= 0.0 and dist < 5.0 and randf() < 0.03:
				lunge_t = 0.32
				lunge_dir = dirn
				cd = attack_cd
	else:
		if cd <= 0.0:
			cd = attack_cd
			_attack()
	move += fire_push * speed * 0.3 + sep * 2.0
	velocity.x = move_toward(velocity.x, move.x, 30.0 * delta)
	velocity.z = move_toward(velocity.z, move.z, 30.0 * delta)
	move_and_slide()

	var hv := Vector3(velocity.x, 0, velocity.z)
	var face_dir := dirn if dist < 8.0 else hv.normalized()
	if face_dir.length() > 0.1:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-face_dir.x, -face_dir.z), 9.0 * delta)
	_animate(delta, hv.length())

func _animate(delta: float, spd: float) -> void:
	anim_t += delta * spd * (2.2 if kind == "wolf" else 1.6)
	var s := sin(anim_t)
	if kind == "wolf":
		var legs: Array = parts.legs
		legs[0].rotation.x = s * 0.7
		legs[3].rotation.x = s * 0.7
		legs[1].rotation.x = -s * 0.7
		legs[2].rotation.x = -s * 0.7
		parts.body.position.y = 0.62 + absf(s) * 0.06 * clampf(spd, 0.0, 1.0)
		parts.tail.rotation.y = sin(anim_t * 0.7) * 0.3
		parts.head.rotation.x = -0.1 + sin(anim_t * 0.5) * 0.05
	else:
		parts.l_leg.rotation.x = s * 0.5
		parts.r_leg.rotation.x = -s * 0.5
		if not winding:
			parts.r_arm.rotation.x = lerpf(parts.r_arm.rotation.x, -s * 0.25, 0.2)
		parts.l_arm.rotation.x = s * 0.25
		parts.torso.rotation.x = 0.12
		parts.hips.position.y = 0.95 + absf(s) * 0.03

func _attack() -> void:
	winding = true
	if kind == "hollow":
		var tw := create_tween()
		tw.tween_property(parts.r_arm, "rotation:x", 2.4, 0.5).set_trans(Tween.TRANS_SINE)
		tw.tween_property(parts.r_arm, "rotation:x", 0.4, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tw.tween_property(parts.r_arm, "rotation:x", 0.0, 0.5)
		Sfx.play_at("swing_heavy", global_position, -4.0)
		await get_tree().create_timer(0.55).timeout
	else:
		Sfx.play_at("wolf_bite", global_position, -4.0)
		var tw := create_tween()
		tw.tween_property(parts.head, "rotation:x", 0.5, 0.15)
		tw.tween_property(parts.head, "rotation:x", -0.4, 0.1)
		tw.tween_property(parts.head, "rotation:x", 0.0, 0.2)
		await get_tree().create_timer(0.22).timeout
	if dead or player == null:
		winding = false
		return
	var to := player.global_position - global_position
	to.y = 0.0
	if to.length() < attack_range + 0.8:
		player.take_damage(dmg, global_position)
	winding = false

func take_damage(amount: float, from_pos: Vector3) -> void:
	if dead:
		return
	hp -= amount
	flash_t = 0.15
	if parts.has("mat"):
		parts.mat.emission_enabled = true
		parts.mat.emission = Color(1, 0.3, 0.2)
		parts.mat.emission_energy_multiplier = 1.5
	var kb := global_position - from_pos
	kb.y = 0.0
	if kb.length() > 0.01:
		kb = kb.normalized() * (4.0 if kind == "wolf" else 2.0)
		velocity.x += kb.x
		velocity.z += kb.z
	if hp <= 0.0:
		_die()

func _die() -> void:
	dead = true
	Sfx.play_at("die" if kind == "hollow" else "growl", global_position, -4.0, 0.3)
	collision_layer = 0
	collision_mask = 1
	velocity = Vector3.ZERO
	var tw := create_tween()
	if kind == "wolf":
		tw.tween_property(model, "rotation:z", 1.4, 0.4).set_trans(Tween.TRANS_BOUNCE)
	else:
		tw.tween_property(parts.hips, "position:y", 0.3, 0.6).set_trans(Tween.TRANS_BOUNCE)
		tw.parallel().tween_property(parts.torso, "rotation:x", -1.3, 0.6)
	tw.tween_interval(1.5)
	tw.tween_property(model, "position:y", -2.5, 2.0)
	tw.tween_callback(queue_free)
	died.emit(self)

func burn_away() -> void:
	if dead:
		return
	dead = true
	collision_layer = 0
	var e := Models.embers(1.5)
	e.position = Vector3(0, 0.8, 0)
	add_child(e)
	var tw := create_tween()
	tw.tween_property(model, "position:y", -2.5, 2.5)
	tw.tween_callback(queue_free)
	died.emit(self)

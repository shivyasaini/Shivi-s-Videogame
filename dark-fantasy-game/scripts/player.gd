extends CharacterBody3D
class_name Player
# Third-person knight controller: movement, sprint, dodge, light/heavy attacks,
# block, stamina, lantern oil, procedural animation.

signal died

const WALK := 4.6
const SPRINT := 7.6
const BLOCK_WALK := 2.4

var max_hp := 100.0
var hp := 100.0
var stamina := 100.0
var oil := 100.0
var lantern_on := true
var has_sword := false
var dead := false
var attacking := false
var blocking := false
var dodging := false
var input_enabled := true
var cutscene_walk := false
var yaw := 0.0
var pitch := -0.22
var invuln := 0.0
var hurt_t := 0.0
var dodge_t := 0.0
var dodge_dir := Vector3.ZERO
var anim_t := 0.0
var moving := false
var speed_now := 0.0
var sword_dmg := 11.0
var world = null
var respawn_pos := Vector3.ZERO
var hit_targets: Array = []
var last_attack_blocked := false
var stamina_flash := 0.0
var regen_delay := 0.0
var step_t := 0.0

var model: Node3D
var parts: Dictionary
var pivot: Node3D
var arm: SpringArm3D
var cam: Camera3D
var hit_area: Area3D
var lantern_light: OmniLight3D
var sword_light: OmniLight3D
var attrs: CameraAttributesPractical

func _ready() -> void:
	collision_layer = 1
	collision_mask = 1 | 2 | 4
	floor_max_angle = deg_to_rad(50)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)

	parts = Models.build_knight(false)
	model = parts.root
	add_child(model)

	lantern_light = Models.omni(parts.lantern, Vector3(0, -0.05, -0.1), Color(1.0, 0.72, 0.42), 2.6, 15.0, true)
	lantern_light.shadow_bias = 0.08
	lantern_light.light_volumetric_fog_energy = 0.2
	sword_light = Models.omni(parts.blade, Vector3(0, 0, 0), Color(0.55, 0.75, 1.0), 0.0, 9.0, false)

	pivot = Node3D.new()
	pivot.position = Vector3(0, 1.62, 0)
	add_child(pivot)
	arm = SpringArm3D.new()
	arm.spring_length = 4.4
	arm.margin = 0.25
	arm.collision_mask = 1 | 2
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.near = 0.05
	cam.far = 600.0
	cam.position = Vector3(0.65, 0.2, 0)
	attrs = CameraAttributesPractical.new()
	attrs.exposure_multiplier = 1.0
	attrs.dof_blur_far_enabled = false
	cam.attributes = attrs
	arm.add_child(cam)

	hit_area = Area3D.new()
	hit_area.collision_layer = 0
	hit_area.collision_mask = 4
	hit_area.monitoring = true
	hit_area.monitorable = false
	var hs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(2.2, 2.0, 2.4)
	hs.shape = bs
	hs.position = Vector3(0, 1.0, -1.5)
	hit_area.add_child(hs)
	model.add_child(hit_area)

	pivot.rotation.y = yaw
	arm.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and input_enabled and not Game.in_cutscene and not get_tree().paused:
		yaw -= event.relative.x * 0.0022
		pitch = clampf(pitch - event.relative.y * 0.0018, -1.15, 0.55)
		pivot.rotation.y = yaw
		arm.rotation.x = pitch

func forward() -> Vector3:
	var f := -model.global_transform.basis.z
	f.y = 0.0
	return f.normalized()

func face_point(p: Vector3) -> void:
	var d := p - global_position
	d.y = 0.0
	if d.length() > 0.01:
		model.rotation.y = atan2(-d.x, -d.z)

func set_sword(on: bool) -> void:
	has_sword = on
	var bm: StandardMaterial3D = parts.blade_mat
	if on:
		bm.albedo_color = Color(0.75, 0.85, 1.0)
		bm.emission_enabled = true
		bm.emission = Color(0.45, 0.7, 1.0)
		bm.emission_energy_multiplier = 3.5
		sword_light.light_energy = 1.6
		sword_dmg = 42.0
	else:
		bm.emission_enabled = false
		sword_light.light_energy = 0.0
		sword_dmg = 11.0

func set_lantern(on: bool) -> void:
	lantern_on = on and oil > 0.0
	parts.lantern_glass.material_override.emission_energy_multiplier = 4.0 if lantern_on else 0.0

func reset_at(pos: Vector3) -> void:
	dead = false
	hp = max_hp
	stamina = 100.0
	oil = 100.0
	attacking = false
	blocking = false
	dodging = false
	dodge_t = 0.0
	invuln = 1.0
	global_position = pos
	velocity = Vector3.ZERO
	parts.hips.position.y = 0.95
	parts.hips.rotation = Vector3.ZERO
	parts.torso.rotation = Vector3.ZERO
	parts.r_arm.rotation = Vector3.ZERO
	parts.l_arm.rotation = Vector3.ZERO
	parts.l_leg.rotation = Vector3.ZERO
	parts.r_leg.rotation = Vector3.ZERO
	input_enabled = true
	set_lantern(true)

func heal_full() -> void:
	hp = max_hp
	stamina = 100.0
	oil = 100.0
	set_lantern(true)

func _physics_process(delta: float) -> void:
	invuln = maxf(invuln - delta, 0.0)
	hurt_t = maxf(hurt_t - delta, 0.0)
	stamina_flash = maxf(stamina_flash - delta, 0.0)
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = -1.0

	var dir := Vector3.ZERO
	var can_move := input_enabled and not dead and not Game.in_cutscene and not attacking
	if can_move:
		var iv := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		var f := -pivot.global_transform.basis.z
		f.y = 0.0
		f = f.normalized()
		var r := pivot.global_transform.basis.x
		r.y = 0.0
		r = r.normalized()
		dir = (f * -iv.y + r * iv.x)
		if dir.length() > 1.0:
			dir = dir.normalized()
		blocking = Input.is_action_pressed("block") and stamina > 0.0
		if Input.is_action_just_pressed("dodge") and stamina >= 18.0 and dodge_t <= 0.0:
			stamina -= 18.0
			Sfx.play("dodge", -4.0)
			dodging = true
			dodge_t = 0.42
			dodge_dir = dir if dir.length() > 0.1 else forward()
			invuln = 0.45
			var tw := create_tween()
			tw.tween_property(parts.hips, "rotation:x", -TAU, 0.42).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(func(): parts.hips.rotation.x = 0.0)
		if Input.is_action_just_pressed("light_attack"):
			if stamina >= 14.0:
				_attack(false)
			else:
				stamina_flash = 0.4
		elif Input.is_action_just_pressed("heavy_attack"):
			if stamina >= 28.0:
				_attack(true)
			else:
				stamina_flash = 0.4
		if Input.is_action_just_pressed("lantern"):
			set_lantern(not lantern_on)
	else:
		blocking = false

	var sprinting := false
	var speed := WALK
	if blocking:
		speed = BLOCK_WALK
	elif can_move and Input.is_action_pressed("sprint") and stamina > 0.0 and dir.length() > 0.1:
		speed = SPRINT
		sprinting = true
		stamina -= 11.0 * delta

	if dodge_t > 0.0:
		dodge_t -= delta
		var dv := dodge_dir * 11.0
		velocity.x = dv.x
		velocity.z = dv.z
		if dodge_t <= 0.0:
			dodging = false
	else:
		var target := dir * speed
		velocity.x = move_toward(velocity.x, target.x, 24.0 * delta)
		velocity.z = move_toward(velocity.z, target.z, 24.0 * delta)

	if not sprinting and not attacking and not blocking:
		stamina = minf(stamina + 13.0 * delta, 100.0)
	if not dead and hurt_t <= 0.0 and invuln <= 0.0:
		regen_delay = maxf(regen_delay - delta, 0.0)
		if regen_delay <= 0.0:
			hp = minf(hp + 4.0 * delta, max_hp)
	stamina = maxf(stamina, 0.0)

	if lantern_on:
		oil = maxf(oil - 0.55 * delta, 0.0)
		if oil <= 0.0:
			set_lantern(false)

	move_and_slide()

	# facing
	var hv := Vector3(velocity.x, 0, velocity.z)
	moving = hv.length() > 0.5 or cutscene_walk
	speed_now = hv.length()
	if not Game.in_cutscene and not dead:
		if attacking or blocking or dodging:
			model.rotation.y = lerp_angle(model.rotation.y, yaw, 16.0 * delta)
		elif hv.length() > 0.5:
			model.rotation.y = lerp_angle(model.rotation.y, atan2(-hv.x, -hv.z), 12.0 * delta)

func _process(delta: float) -> void:
	# procedural animation
	var rate := (speed_now if not cutscene_walk else 2.5) * 1.75
	if moving and not dead:
		anim_t += delta * rate
		step_t += delta * (speed_now if not cutscene_walk else 2.5)
		if step_t > 2.6:
			step_t = 0.0
			Sfx.play("step%d" % randi_range(0, 2), -10.0, 0.15)
		var s := sin(anim_t)
		parts.l_leg.rotation.x = lerpf(parts.l_leg.rotation.x, s * 0.65, 0.5)
		parts.r_leg.rotation.x = lerpf(parts.r_leg.rotation.x, -s * 0.65, 0.5)
		if not attacking:
			parts.r_arm.rotation.x = lerpf(parts.r_arm.rotation.x, -s * 0.35, 0.3)
		if not blocking:
			parts.l_arm.rotation.x = lerpf(parts.l_arm.rotation.x, s * 0.35, 0.3)
		parts.hips.position.y = 0.95 + absf(sin(anim_t)) * 0.05
		parts.torso.rotation.z = -s * 0.04
	elif not dead:
		parts.l_leg.rotation.x = lerpf(parts.l_leg.rotation.x, 0.0, 8.0 * delta)
		parts.r_leg.rotation.x = lerpf(parts.r_leg.rotation.x, 0.0, 8.0 * delta)
		if not attacking:
			parts.r_arm.rotation.x = lerpf(parts.r_arm.rotation.x, 0.0, 8.0 * delta)
		if not blocking:
			parts.l_arm.rotation.x = lerpf(parts.l_arm.rotation.x, 0.0, 8.0 * delta)
		parts.hips.position.y = lerpf(parts.hips.position.y, 0.95, 8.0 * delta)
		parts.torso.rotation.z = lerpf(parts.torso.rotation.z, 0.0, 8.0 * delta)
	if blocking:
		parts.l_arm.rotation.x = lerpf(parts.l_arm.rotation.x, 1.45, 10.0 * delta)
		parts.l_arm.rotation.y = lerpf(parts.l_arm.rotation.y, 0.6, 10.0 * delta)
	else:
		parts.l_arm.rotation.y = lerpf(parts.l_arm.rotation.y, 0.0, 10.0 * delta)
	# cloak sway
	parts.root.get_node("Hips/Torso/Cloak").rotation.x = 0.1 + (0.25 if moving else 0.0) + sin(anim_t * 0.5) * 0.03
	# lantern flicker
	var t := Time.get_ticks_msec() * 0.001
	if lantern_on:
		var flick := 2.6 + sin(t * 23.0) * 0.12 + sin(t * 7.3) * 0.18
		lantern_light.light_energy = flick * (0.35 + 0.65 * clampf(oil / 25.0, 0.0, 1.0))
	else:
		lantern_light.light_energy = 0.0
	if has_sword:
		sword_light.light_energy = 1.6 + sin(t * 3.0) * 0.3

func _attack(heavy: bool) -> void:
	attacking = true
	hit_targets.clear()
	var dur := 0.9 if heavy else 0.52
	stamina -= 28.0 if heavy else 14.0
	Sfx.play("swing_heavy" if heavy else "swing", -3.0)
	var a: Node3D = parts.r_arm
	var tw := create_tween()
	tw.tween_property(a, "rotation:x", 2.7 if heavy else 2.1, dur * 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(parts.torso, "rotation:y", -0.55 if heavy else -0.3, dur * 0.4)
	tw.tween_property(a, "rotation:x", 0.45, dur * 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(parts.torso, "rotation:y", 0.7 if heavy else 0.4, dur * 0.22)
	tw.tween_property(a, "rotation:x", 0.0, dur * 0.38)
	tw.parallel().tween_property(parts.torso, "rotation:y", 0.0, dur * 0.38)
	await get_tree().create_timer(dur * 0.4).timeout
	var dmg := sword_dmg * (1.9 if heavy else 1.0)
	var end_ms := Time.get_ticks_msec() + int(dur * 0.3 * 1000.0)
	while Time.get_ticks_msec() < end_ms:
		_apply_hits(dmg)
		await get_tree().process_frame
	await get_tree().create_timer(dur * 0.3).timeout
	attacking = false

func _apply_hits(dmg: float) -> void:
	for b in hit_area.get_overlapping_bodies():
		if b == self or hit_targets.has(b):
			continue
		if b.has_method("take_damage"):
			hit_targets.append(b)
			b.take_damage(dmg, global_position)
			Sfx.play("hit", 0.0)
	if world != null and world.dragon != null and not hit_targets.has(world.dragon):
		var d = world.dragon
		var c := global_position + forward() * 1.8 + Vector3(0, 1.2, 0)
		if c.distance_to(d.body_pos()) < 5.8 or c.distance_to(d.head_pos()) < 3.6 or c.distance_to(d.global_position + Vector3(0, 1.5, 0)) < 5.0:
			hit_targets.append(d)
			d.take_damage(dmg, global_position)
			Sfx.play("hit", 2.0, 0.2)

func take_damage(amount: float, from_pos: Vector3, continuous := false) -> void:
	if dead or Game.in_cutscene or Game.god:
		return
	if not continuous and (invuln > 0.0 or dodging):
		return
	if blocking and stamina > 0.0:
		var to := from_pos - global_position
		to.y = 0.0
		if to.length() > 0.01 and forward().dot(to.normalized()) > 0.15:
			amount *= 0.18
			if not continuous:
				Sfx.play("block", -2.0)
				stamina = maxf(stamina - 12.0, 0.0)
				last_attack_blocked = true
	hp -= amount
	regen_delay = 5.0
	if not continuous:
		if not (blocking and last_attack_blocked):
			Sfx.play("hurt", -4.0)
		last_attack_blocked = false
		invuln = 0.35
		hurt_t = 0.35
	else:
		hurt_t = 0.1
	if hp <= 0.0:
		hp = 0.0
		_die()

func _die() -> void:
	if dead:
		return
	dead = true
	Sfx.play("die", 0.0)
	input_enabled = false
	attacking = false
	blocking = false
	var tw := create_tween()
	tw.tween_property(parts.hips, "position:y", 0.35, 0.8).set_trans(Tween.TRANS_BOUNCE)
	tw.parallel().tween_property(parts.torso, "rotation:x", 1.35, 0.8)
	tw.parallel().tween_property(parts.l_leg, "rotation:x", -1.2, 0.8)
	tw.parallel().tween_property(parts.r_leg, "rotation:x", 1.0, 0.8)
	died.emit()

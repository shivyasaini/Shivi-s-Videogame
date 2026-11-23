extends Node3D
# Game flow: title menu -> intro -> exploration -> sword -> dragon -> ending.

var world: World
var hud: HUD
var director: Director
var menu: CanvasLayer
var menu_prompt: Label
var state := "menu"
var paused := false
var shot_name := ""
var shot_frames := 0
var shot_at := 150
var dying := false
var flow_running := false
var draws := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = World.new()
	add_child(world)
	hud = HUD.new()
	add_child(hud)
	director = Director.new()
	director.world = world
	director.hud = hud
	add_child(director)
	_build_menu()
	world.landmark_reached.connect(_on_landmark)
	world.dragon_cornered.connect(_on_cornered)
	world.player.died.connect(_on_player_died)
	director.menu_roam = true
	director.cam.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.set_gameplay_visible(false)
	hud.fade_to(0.0, 2.5)
	RenderingServer.frame_post_draw.connect(func(): draws += 1)
	_handle_cmdline()

func _build_menu() -> void:
	menu = CanvasLayer.new()
	menu.layer = 20
	add_child(menu)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	var t := Label.new()
	t.text = "OATH OF THE DEAD SUN"
	t.add_theme_font_size_override("font_size", 84)
	t.add_theme_color_override("font_color", Color(0.9, 0.84, 0.7))
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	t.add_theme_constant_override("shadow_offset_x", 3)
	t.add_theme_constant_override("shadow_offset_y", 3)
	_anchor(t, 0.5, 0.5, -700, -200, 1400, 120)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(t)
	var s := Label.new()
	s.text = "A knight. A forest without a sun. A sword that was never meant to be found."
	s.add_theme_font_size_override("font_size", 22)
	s.add_theme_color_override("font_color", Color(0.8, 0.76, 0.66))
	_anchor(s, 0.5, 0.5, -700, -80, 1400, 40)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(s)
	menu_prompt = Label.new()
	menu_prompt.text = "PRESS ENTER OR CLICK TO BEGIN"
	menu_prompt.add_theme_font_size_override("font_size", 26)
	menu_prompt.add_theme_color_override("font_color", Color(0.95, 0.9, 0.8))
	_anchor(menu_prompt, 0.5, 0.5, -400, 60, 800, 40)
	menu_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(menu_prompt)
	var c := Label.new()
	c.text = "WASD move   Shift sprint   Space dodge   Left click attack   Q heavy attack   Right click block\nF lantern   E rest at campfire   Esc pause          Night brings the dead. Dusk sends them back."
	c.add_theme_font_size_override("font_size", 16)
	c.add_theme_color_override("font_color", Color(0.7, 0.68, 0.6))
	_anchor(c, 0.5, 1, -700, -110, 1400, 60)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(c)
	var g := Label.new()
	g.text = "GRAPHICS: ULTRA   •   SDFGI  •  VOLUMETRIC FOG  •  SSAO + SSIL  •  SSR  •  8K SHADOWS  •  TAA"
	g.add_theme_font_size_override("font_size", 13)
	g.add_theme_color_override("font_color", Color(0.55, 0.52, 0.45))
	_anchor(g, 0.5, 1, -700, -40, 1400, 30)
	g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(g)

func _unhandled_input(event: InputEvent) -> void:
	if state == "menu":
		if event.is_action_pressed("start"):
			_start_game()
	elif state == "play":
		# Browsers only let the game grab the pointer during a click, and they drop
		# it on Escape. Re-grab it on any click so mouse look keeps working.
		if event is InputEventMouseButton and event.pressed and not paused and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if event.is_action_pressed("pause") and not Game.in_cutscene:
			_toggle_pause()
		elif event.is_action_pressed("music") and not paused:
			var m: bool = Music.toggle()
			hud.show_message("Music off" if m else "Music on", 1.2)
		elif event.is_action_pressed("interact") and not paused and not Game.in_cutscene:
			_try_interact()
	elif state == "end":
		if event.is_action_pressed("start"):
			get_tree().reload_current_scene()

func _process(delta: float) -> void:
	if state == "menu":
		menu_prompt.modulate.a = 0.6 + sin(Time.get_ticks_msec() * 0.004) * 0.4
	elif state == "play" and not paused:
		if flow_running:
			world.player.hp = world.player.max_hp
		hud.update(world.player, world)
		var cf := world.nearest_campfire(world.player.global_position)
		if not Game.in_cutscene and not cf.is_empty() and world.player.global_position.distance_to(cf.pos) < 3.2:
			hud.set_prompt("E   Rest by the fire")
		else:
			hud.set_prompt("")
	if shot_name != "":
		shot_frames += 1
		if shot_frames == shot_at:
			_take_shot()

func _start_game() -> void:
	Sfx.play("ui", -3.0, 0.0)
	state = "play"
	menu.visible = false
	director.menu_roam = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Game.reset()
	await director.play_intro()
	Game.stage = Game.Stage.CHAPEL
	hud.show_title("THE OLD ROAD", Game.objective())

func _toggle_pause() -> void:
	paused = not paused
	get_tree().paused = paused
	hud.set_paused(paused)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED

func _try_interact() -> void:
	var p := world.player
	if p.dead:
		return
	var cf := world.nearest_campfire(p.global_position)
	if cf.is_empty() or p.global_position.distance_to(cf.pos) > 3.2:
		return
	p.heal_full()
	Sfx.play("rest", -2.0, 0.0)
	p.respawn_pos = cf.pos + Vector3(2.0, 0.5, 0.0)
	world.clear_enemies()
	hud.show_message("You rest by the fire. The dark keeps its distance, for now.")

func _on_landmark(name: String) -> void:
	match name:
		"chapel":
			Game.stage = Game.Stage.MILL
			hud.show_title("THE RUINED CHAPEL", Game.objective())
		"mill":
			Game.stage = Game.Stage.BRIDGE
			hud.show_title("THE DROWNED MILL", Game.objective())
		"bridge":
			Game.stage = Game.Stage.SHRINE
			hud.show_title("THE HANGING BRIDGE", Game.objective())
		"shrine":
			await director.play_sword()
			Game.stage = Game.Stage.HUNT
			hud.show_title("THE DEAD SUN", Game.objective())
		"hill":
			await director.play_dragon_enters()
			Game.stage = Game.Stage.FIGHT
			hud.set_boss(world.dragon)
			world.dragon.defeated.connect(_on_defeated)
			world.dragon.phase_changed.connect(_on_phase)
			hud.show_title("THE BURNT HILL", Game.objective())

func _on_phase(p: int) -> void:
	if p == 3:
		Game.stage = Game.Stage.FLEE
		world.red_target = 0.35
		hud.show_title("IT BLEEDS", Game.objective())

func _on_cornered() -> void:
	Game.stage = Game.Stage.FINAL
	world.red_target = 0.85
	world.dragon.enter_phase(4)
	hud.show_title("THE SHRINE", Game.objective())

func _on_defeated() -> void:
	hud.set_boss(null)
	await director.play_last_blow()
	await director.play_ending()
	state = "end"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu_prompt.text = "PRESS ENTER TO RETURN TO THE TITLE"
	menu.visible = true

func _on_player_died() -> void:
	if dying:
		return
	dying = true
	hud.show_message("YOU DIED", 2.5)
	await get_tree().create_timer(2.4).timeout
	await hud.fade_to(1.0, 1.2)
	world.respawn()
	await get_tree().create_timer(0.3).timeout
	dying = false
	hud.fade_to(0.0, 1.5)

# ---------------------------------------------------------------- debug screenshots
func _handle_cmdline() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			shot_name = a.substr(7)
		if a.begins_with("--frame="):
			shot_at = int(a.substr(8))
	if shot_name == "":
		return
	get_tree().set_auto_accept_quit(false)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1600, 900))
	DisplayServer.window_set_position(Vector2i(-2200, 3000))
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	if shot_name == "flow":
		call_deferred("_flow_test")
		return
	if shot_name == "pausetest":
		call_deferred("_pausetest")
		return
	if shot_name == "flow3":
		call_deferred("_flow3")
		return
	if shot_name == "flow2":
		call_deferred("_flow2")
		return
	match shot_name:
		"menu":
			pass
		"play", "night", "shrine", "dragon", "sword", "bridge", "mill", "chapel", "intro", "enter", "blow", "ending", "moon", "moondusk":
			state = "play"
			menu.visible = false
			director.menu_roam = false
			Game.stage = Game.Stage.CHAPEL
			hud.set_gameplay_visible(true)
			world.player.cam.make_current()
			hud.set_fade(0.0)
			var p := world.player
			if shot_name == "moon" or shot_name == "moondusk":
				if shot_name == "moon":
					world.night = 1.0
					world.phase = "night"
					world.locked = true
					world.lock_value = 1.0
				p.yaw = atan2(-World.MOON_DIR.x, -World.MOON_DIR.z)
				p.pivot.rotation.y = p.yaw
				p.pitch = 0.42
				p.arm.rotation.x = p.pitch
			if shot_name == "night":
				world.night = 1.0
				world.phase = "night"
				world.locked = true
				world.lock_value = 1.0
			if shot_name == "chapel":
				var c: Vector3 = world.landmarks.chapel
				p.global_position = c + Vector3(14, 0.5, -22)
				p.face_point(c)
				p.yaw = p.model.rotation.y
				p.pivot.rotation.y = p.yaw
			if shot_name == "mill":
				var c: Vector3 = world.landmarks.mill
				p.global_position = c + Vector3(-20, 0.5, 18)
				p.face_point(c)
				p.yaw = p.model.rotation.y
				p.pivot.rotation.y = p.yaw
			if shot_name == "bridge":
				Game.stage = Game.Stage.BRIDGE
				var c: Vector3 = world.landmarks.bridge
				var d := Vector3(world.rav_dir.x, 0, world.rav_dir.y)
				p.global_position = c - d * 22.0 + Vector3(0, 6, 0)
				p.face_point(c)
				p.yaw = p.model.rotation.y
				p.pivot.rotation.y = p.yaw
			if shot_name == "shrine":
				Game.stage = Game.Stage.SHRINE
				var c: Vector3 = world.landmarks.shrine
				p.global_position = c + Vector3(0, 0.5, 24)
				p.face_point(c)
				p.yaw = p.model.rotation.y
				p.pivot.rotation.y = p.yaw
				world.night = 1.0
				world.phase = "night"
			if shot_name == "sword":
				Game.stage = Game.Stage.SHRINE
				p.global_position = world.landmarks.shrine + Vector3(0, 0.5, 9)
				p.set_sword(true)
				world.night = 1.0
				world.phase = "night"
				call_deferred("_debug_cutscene", "sword")
			if shot_name == "intro":
				call_deferred("_debug_cutscene", "intro")
			if shot_name == "enter" or shot_name == "blow" or shot_name == "ending":
				p.set_sword(true)
				world.night = 1.0
				world.locked = true
				world.lock_value = 1.0
				if shot_name == "blow":
					var h2: Vector3 = world.landmarks.hill
					var d2 := world.spawn_dragon()
					d2.visible = true
					d2.flying = false
					d2.global_position = h2
					p.global_position = h2 + Vector3(0, 0.5, -14)
				call_deferred("_debug_cutscene", shot_name)
			if shot_name == "dragon":
				Game.stage = Game.Stage.FIGHT
				var h: Vector3 = world.landmarks.hill
				p.global_position = h + Vector3(18, 0.5, 10)
				p.face_point(h)
				p.yaw = p.model.rotation.y
				p.pivot.rotation.y = p.yaw
				p.set_sword(true)
				world.night = 1.0
				world.locked = true
				world.lock_value = 1.0
				world.red_tint = 0.75
				world.red_target = 0.75
				var d := world.spawn_dragon()
				d.visible = true
				d.controlled = true
				d.flying = false
				d.global_position = h
				d.rotation.y = atan2(-(p.global_position.x - h.x), -(p.global_position.z - h.z))
				hud.set_boss(d)

func _debug_cutscene(which: String) -> void:
	match which:
		"sword":
			director.play_sword()
		"intro":
			director.play_intro()
		"enter":
			director.play_dragon_enters()
		"blow":
			director.play_last_blow()
		"ending":
			director.play_ending()

func _take_shot() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var dir := "res://shots"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	img.save_png(ProjectSettings.globalize_path(dir + "/" + shot_name + ".png"))
	print("SHOT SAVED ", shot_name, " fps=", Engine.get_frames_per_second())
	get_tree().quit()

# ---------------------------------------------------------------- automated full-game flow test
func _snap(nm: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	img.save_png(ProjectSettings.globalize_path("res://shots/flow_" + nm + ".png"))
	var c := get_viewport().get_camera_3d()
	var lum := 0.0
	for i in 16:
		var px := img.get_pixel(int(img.get_width() * (0.1 + 0.05 * i)), int(img.get_height() * 0.5))
		lum += px.get_luminance()
	print("FLOW SNAP ", nm, " lum=", lum / 16.0, " stage=", Game.stage, " fps=", Engine.get_frames_per_second(), " cam=", c.global_position if c else null, " dir=", director.cam.current, " fade=", hud.fade.color.a, " cut=", Game.in_cutscene)

func _tp(pos: Vector3) -> void:
	var p := world.player
	p.global_position = pos + Vector3(0, 0.5, 0)
	p.velocity = Vector3.ZERO

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _flow_test() -> void:
	shot_name = ""
	flow_running = true
	await _wait(2.0)
	_start_game()
	await _wait(6.0)
	await _snap("01_intro")
	while Game.in_cutscene:
		await _wait(0.5)
	await _snap("02_after_intro")
	var p := world.player
	# walk a bit at night with enemies
	world.night = 1.0
	world.phase = "night"
	world.phase_t = 0.0
	for i in 3:
		world._spawn_enemy()
	await _wait(6.0)
	await _snap("03_night_enemies")
	# attack
	p._attack(false)
	await _wait(1.0)
	p._attack(true)
	await _wait(2.0)
	await _snap("04_combat")
	world.clear_enemies()
	_tp(world.landmarks.chapel + Vector3(8, 0, 0))
	await _wait(1.5)
	await _snap("05_chapel")
	_tp(world.landmarks.mill + Vector3(0, 0, 6))
	await _wait(1.5)
	await _snap("06_mill")
	_tp(world.landmarks.bridge + Vector3(0, 2, 0))
	await _wait(1.5)
	await _snap("07_bridge")
	_tp(world.landmarks.shrine + Vector3(0, 0, 8))
	await _wait(5.0)
	await _snap("08_sword_scene")
	await _wait(14.0)
	await _snap("09_sword_dragon")
	while Game.in_cutscene:
		await _wait(0.5)
	await _wait(1.0)
	await _snap("10_after_sword")
	# campfire rest
	var cf := world.nearest_campfire(world.landmarks.shrine)
	_tp(cf.pos + Vector3(2, 0, 0))
	await _wait(0.5)
	_try_interact()
	await _wait(1.0)
	_tp(world.landmarks.hill + Vector3(6, 0, 4))
	await _wait(6.0)
	await _snap("11_dragon_enters")
	await _wait(8.0)
	await _snap("12_dragon_roar")
	while Game.in_cutscene:
		await _wait(0.5)
	await _wait(8.0)
	await _snap("13_fight_air")
	var d := world.dragon
	# wait for a landing then hurt it to phase 2
	var t := 0.0
	while d.phase == 1 and t < 45.0:
		await _wait(0.5)
		t += 0.5
		if d.state == "landed":
			d.take_damage(90.0, p.global_position)
	print("FLOW phase after air loop=", d.phase, " hp=", d.hp, " state=", d.state)
	if d.phase == 1:
		d.hp = 645.0
		d.state = "landed"
		d.take_damage(20.0, p.global_position)
	print("FLOW phase now=", d.phase)
	await _wait(4.0)
	await _snap("14_fight_ground")
	t = 0.0
	while d.phase == 2 and t < 40.0:
		await _wait(0.5)
		t += 0.5
		d.take_damage(40.0, p.global_position)
	print("FLOW phase after ground=", d.phase, " hp=", d.hp)
	await _wait(6.0)
	await _snap("15_flee")
	# follow to shrine
	t = 0.0
	while d.state != "wait" and t < 40.0:
		await _wait(0.5)
		t += 0.5
	print("FLOW flee state=", d.state, " stage=", Game.stage)
	_tp(world.landmarks.shrine + Vector3(0, 0, -6))
	await _wait(3.0)
	await _snap("16_final_arena")
	t = 0.0
	while d.phase == 4 and not d.dead and t < 40.0:
		await _wait(0.4)
		t += 0.4
		d.take_damage(25.0, p.global_position)
	print("FLOW final phase=", d.phase, " dead=", d.dead, " stage=", Game.stage)
	await _wait(6.0)
	await _snap("17_last_blow")
	await _wait(10.0)
	await _snap("18_last_blow_b")
	while director.active and state != "end":
		await _wait(0.5)
		if Game.stage == Game.Stage.DONE:
			break
	await _wait(12.0)
	await _snap("19_sunrise")
	await _wait(18.0)
	await _snap("20_end")
	t = 0.0
	while state != "end" and t < 60.0:
		await _wait(0.5)
		t += 0.5
	await _snap("21_title_return")
	print("FLOW TEST COMPLETE")
	get_tree().quit()

static func _anchor(c: Control, ax: float, ay: float, x: float, y: float, w: float, h: float) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = x
	c.offset_top = y
	c.offset_right = x + w
	c.offset_bottom = y + h

func _flow2() -> void:
	shot_name = ""
	flow_running = true
	await _wait(1.5)
	state = "play"
	menu.visible = false
	director.menu_roam = false
	Game.reset()
	Game.stage = Game.Stage.SHRINE
	hud.set_gameplay_visible(true)
	world.player.cam.make_current()
	hud.set_fade(0.0)
	world.night = 1.0
	world.phase = "night"
	_tp(world.landmarks.shrine + Vector3(0, 0, 8))
	await _wait(3.0)
	await _snap("f2_01_sword")
	while Game.in_cutscene:
		await _wait(0.5)
	await _wait(1.0)
	await _snap("f2_02_after_sword")
	var cf := world.nearest_campfire(world.landmarks.shrine)
	_tp(cf.pos + Vector3(2, 0, 0))
	await _wait(0.5)
	_try_interact()
	await _wait(1.0)
	await _snap("f2_03_rested")
	_tp(world.landmarks.hill + Vector3(6, 0, 4))
	for i in 14:
		await _wait(2.0)
		await _snap("f2_%02d_enter" % (4 + i))
	print("FLOW2 DONE")
	get_tree().quit()

func _flow3() -> void:
	shot_name = ""
	flow_running = true
	await _wait(1.5)
	state = "play"
	menu.visible = false
	director.menu_roam = false
	Game.reset()
	Game.stage = Game.Stage.FINAL
	Game.has_sword = true
	hud.set_gameplay_visible(true)
	world.player.cam.make_current()
	hud.set_fade(0.0)
	world.night = 1.0
	world.phase = "night"
	world.locked = true
	world.lock_value = 1.0
	world.red_tint = 0.85
	world.red_target = 0.85
	world.player.set_sword(true)
	var d := world.spawn_dragon()
	d.visible = true
	var sp: Vector3 = world.landmarks.shrine + Vector3(0, 0, 14)
	sp.y = world.height(sp.x, sp.z)
	d.reset_for_phase(4, sp)
	d.defeated.connect(_on_defeated)
	hud.set_boss(d)
	_tp(world.landmarks.shrine + Vector3(0, 0, 4))
	await _wait(2.0)
	await _snap("f3_01_final")
	var t := 0.0
	while not d.dead and t < 40.0:
		await _wait(0.4)
		t += 0.4
		d.take_damage(25.0, world.player.global_position)
	print("FLOW3 dead=", d.dead)
	for i in 30:
		await _wait(3.0)
		await _snap("f3_%02d" % (2 + i))
		if state == "end":
			break
	print("FLOW3 DONE state=", state)
	get_tree().quit()

func _pausetest() -> void:
	shot_name = ""
	await get_tree().create_timer(1.5).timeout
	state = "play"
	menu.visible = false
	director.menu_roam = false
	Game.reset()
	Game.stage = Game.Stage.CHAPEL
	hud.set_gameplay_visible(true)
	world.player.cam.make_current()
	hud.set_fade(0.0)
	await get_tree().create_timer(1.0).timeout
	_toggle_pause()
	await get_tree().create_timer(0.5).timeout
	hud._on_cheat("unkillable")
	Music.toggle()
	hud.music_btn.text = "MUSIC: OFF"
	await get_tree().create_timer(0.5).timeout
	await _snap("pause_menu")
	print("PAUSETEST god=", Game.god, " muted=", Music.muted, " pitch=", Music.player.pitch_scale)
	get_tree().quit()

extends CanvasLayer
class_name HUD
# On-screen UI: bars, objective, compass marker, title cards, letterbox,
# subtitles, boss bar, fade, vignette, pause overlay.

var gameplay: Control
var hp_bar: ProgressBar
var st_bar: ProgressBar
var oil_bar: ProgressBar
var objective: Label
var prompt: Label
var marker: Label
var marker_dist: Label
var edge_left: Label
var edge_right: Label
var cycle_label: Label
var title: Label
var title_sub: Label
var message: Label
var vignette: ColorRect
var dark_vig: ColorRect
var fade: ColorRect
var bar_top: ColorRect
var bar_bottom: ColorRect
var sub: Label
var boss_box: Control
var boss_bar: ProgressBar
var pause_box: Control
var music_btn: Button
var cheat_edit: LineEdit
var cheat_msg: Label
var end_label: Label
var fps_label: Label
var boss = null
var vig_mat: ShaderMaterial
var msg_tw: Tween
var title_tw: Tween

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	dark_vig = _vignette_rect(root, Color(0, 0, 0), 0.55)
	vignette = _vignette_rect(root, Color(0.6, 0.0, 0.0), 0.0)

	gameplay = Control.new()
	gameplay.set_anchors_preset(Control.PRESET_FULL_RECT)
	gameplay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(gameplay)

	hp_bar = _bar(gameplay, Vector2(40, 40), Vector2(360, 16), Color(0.62, 0.1, 0.08))
	st_bar = _bar(gameplay, Vector2(40, 62), Vector2(300, 10), Color(0.25, 0.5, 0.2))
	oil_bar = _bar(gameplay, Vector2(40, 78), Vector2(220, 8), Color(0.9, 0.6, 0.2))
	_label(gameplay, "LANTERN OIL", Vector2(40, 88), 11, Color(0.8, 0.7, 0.5, 0.8))

	objective = _label(gameplay, "", Vector2(40, 112), 18, Color(0.9, 0.85, 0.75, 0.9))
	cycle_label = _label(gameplay, "DUSK", Vector2(0, 36), 20, Color(0.95, 0.7, 0.45, 0.9))
	_anchor(cycle_label, 1, 0, -220, 36, 180, 30)
	cycle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	prompt = _label(gameplay, "", Vector2(0, 0), 20, Color(1, 0.95, 0.85))
	_anchor(prompt, 0.5, 1, -300, -170, 600, 40)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	marker = _label(gameplay, "◆", Vector2.ZERO, 26, Color(0.85, 0.75, 0.5, 0.95))
	marker.size = Vector2(40, 40)
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker_dist = _label(gameplay, "", Vector2.ZERO, 13, Color(0.85, 0.75, 0.5, 0.9))
	marker_dist.size = Vector2(80, 20)
	marker_dist.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	edge_left = _label(gameplay, "◀", Vector2(30, 0), 30, Color(0.85, 0.75, 0.5, 0.8))
	_anchor(edge_left, 0, 0.5, 30, -20, 40, 40)
	edge_right = _label(gameplay, "▶", Vector2.ZERO, 30, Color(0.85, 0.75, 0.5, 0.8))
	_anchor(edge_right, 1, 0.5, -60, -20, 40, 40)

	var ctl := _label(gameplay, "WASD  Move\nMouse  Look\nShift  Sprint\nSpace  Dodge\nLeft click  Attack\nQ  Heavy attack\nRight click  Block\nF  Lantern\nE  Rest at campfire\nM  Music on/off\nEsc  Pause", Vector2.ZERO, 14, Color(0.85, 0.8, 0.7, 0.75))
	_anchor(ctl, 0, 1, 40, -230, 300, 200)
	boss_box = Control.new()
	_anchor(boss_box, 0.5, 1, -300, -90, 600, 50)
	boss_box.visible = false
	gameplay.add_child(boss_box)
	var bn := _label(boss_box, "THE DRAGON OF THE DEAD SUN", Vector2(0, 0), 16, Color(0.9, 0.5, 0.4))
	bn.size = Vector2(600, 24)
	bn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_bar = _bar(boss_box, Vector2(0, 28), Vector2(600, 10), Color(0.75, 0.15, 0.1))

	fps_label = _label(gameplay, "", Vector2(0, 0), 12, Color(0.6, 0.6, 0.6, 0.5))
	_anchor(fps_label, 1, 1, -150, -30, 130, 20)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	title = _label(root, "", Vector2.ZERO, 54, Color(0.92, 0.86, 0.72))
	_anchor(title, 0.5, 0, -600, 150, 1200, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate.a = 0.0
	title_sub = _label(root, "", Vector2.ZERO, 20, Color(0.85, 0.8, 0.7))
	_anchor(title_sub, 0.5, 0, -600, 230, 1200, 40)
	title_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_sub.modulate.a = 0.0

	message = _label(root, "", Vector2.ZERO, 22, Color(0.9, 0.85, 0.75))
	_anchor(message, 0.5, 0.5, -500, -40, 1000, 60)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.modulate.a = 0.0

	bar_top = ColorRect.new()
	bar_top.color = Color.BLACK
	bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar_top.size.y = 0
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_top)
	bar_bottom = ColorRect.new()
	bar_bottom.color = Color.BLACK
	bar_bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_bottom.anchor_top = 1.0
	bar_bottom.offset_top = 0
	bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_bottom)

	sub = _label(root, "", Vector2.ZERO, 24, Color(0.95, 0.92, 0.85))
	_anchor(sub, 0.5, 1, -700, -200, 1400, 60)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	sub.add_theme_constant_override("shadow_offset_x", 2)
	sub.add_theme_constant_override("shadow_offset_y", 2)

	end_label = _label(root, "THE END", Vector2.ZERO, 96, Color(0.95, 0.9, 0.8))
	_anchor(end_label, 0.5, 0.5, -600, -60, 1200, 120)
	end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_label.modulate.a = 0.0

	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)

	pause_box = Control.new()
	pause_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_box.visible = false
	pause_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pause_box)
	var pbg := ColorRect.new()
	pbg.color = Color(0, 0, 0, 0.6)
	pbg.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_box.add_child(pbg)
	var pl := _label(pause_box, "PAUSED", Vector2.ZERO, 60, Color(0.9, 0.85, 0.75))
	_anchor(pl, 0.5, 0.5, -300, -120, 600, 80)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pc := _label(pause_box, "WASD move   Shift sprint   Space dodge   Left click attack   Q heavy attack\nRight click block   F lantern   E rest at campfire   M music   Esc resume", Vector2.ZERO, 18, Color(0.8, 0.78, 0.7))
	_anchor(pc, 0.5, 0.5, -500, -20, 1000, 80)
	pc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	music_btn = Button.new()
	music_btn.text = "MUSIC: ON"
	music_btn.add_theme_font_size_override("font_size", 20)
	_anchor(music_btn, 0.5, 0.5, -110, 80, 220, 44)
	music_btn.pressed.connect(func():
		var m: bool = Music.toggle()
		music_btn.text = "MUSIC: OFF" if m else "MUSIC: ON")
	pause_box.add_child(music_btn)
	var cl := _label(pause_box, "CHEAT CODE", Vector2.ZERO, 14, Color(0.7, 0.65, 0.55))
	_anchor(cl, 0.5, 0.5, -110, 150, 220, 20)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cheat_edit = LineEdit.new()
	cheat_edit.placeholder_text = "type a code, press Enter"
	cheat_edit.add_theme_font_size_override("font_size", 18)
	_anchor(cheat_edit, 0.5, 0.5, -150, 174, 300, 40)
	cheat_edit.text_submitted.connect(_on_cheat)
	pause_box.add_child(cheat_edit)
	cheat_msg = _label(pause_box, "", Vector2.ZERO, 16, Color(0.95, 0.75, 0.4))
	_anchor(cheat_msg, 0.5, 0.5, -300, 222, 600, 24)
	cheat_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _vignette_rect(parent: Control, tint: Color, strength: float) -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform float strength = 0.0;
uniform vec4 tint : source_color = vec4(0.0, 0.0, 0.0, 1.0);
void fragment() {
	float d = distance(UV, vec2(0.5));
	float v = smoothstep(0.3, 0.85, d);
	COLOR = vec4(tint.rgb, v * strength);
}
"""
	m.shader = sh
	m.set_shader_parameter("strength", strength)
	m.set_shader_parameter("tint", tint)
	r.material = m
	parent.add_child(r)
	return r

func _bar(parent: Control, pos: Vector2, size: Vector2, color: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.position = pos
	b.size = size
	b.min_value = 0
	b.max_value = 100
	b.value = 100
	b.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.55)
	bg.border_color = Color(0.5, 0.45, 0.35, 0.6)
	bg.set_border_width_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = color
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(b)
	return b

func _label(parent: Control, text: String, pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func set_gameplay_visible(v: bool) -> void:
	gameplay.visible = v

func set_prompt(t: String) -> void:
	prompt.text = t

func set_boss(d) -> void:
	boss = d
	boss_box.visible = d != null

func subtitle(t: String) -> void:
	sub.text = t

func letterbox(on: bool) -> void:
	var tw := create_tween().set_parallel(true)
	var h := 120.0 if on else 0.0
	tw.tween_property(bar_top, "size:y", h, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(bar_bottom, "offset_top", -h, 0.8).set_trans(Tween.TRANS_SINE)

func fade_to(a: float, dur: float) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", a, dur)
	await tw.finished

func set_fade(a: float) -> void:
	fade.color.a = a

func show_title(t: String, s: String) -> void:
	title.text = t
	title_sub.text = s
	if title_tw != null and title_tw.is_valid():
		title_tw.kill()
	title_tw = create_tween().set_parallel(true)
	title_tw.tween_property(title, "modulate:a", 1.0, 1.2)
	title_tw.tween_property(title_sub, "modulate:a", 1.0, 1.2).set_delay(0.4)
	title_tw.chain().tween_interval(3.5)
	title_tw.chain().tween_property(title, "modulate:a", 0.0, 1.5)
	title_tw.parallel().tween_property(title_sub, "modulate:a", 0.0, 1.5)

func show_message(t: String, dur := 3.0) -> void:
	message.text = t
	if msg_tw != null and msg_tw.is_valid():
		msg_tw.kill()
	msg_tw = create_tween()
	msg_tw.tween_property(message, "modulate:a", 1.0, 0.5)
	msg_tw.tween_interval(dur)
	msg_tw.tween_property(message, "modulate:a", 0.0, 1.0)

func show_end() -> void:
	var tw := create_tween()
	tw.tween_property(end_label, "modulate:a", 1.0, 3.0)

func set_paused(p: bool) -> void:
	pause_box.visible = p
	if p:
		music_btn.text = "MUSIC: OFF" if Music.muted else "MUSIC: ON"
		cheat_edit.text = ""
		cheat_edit.grab_focus()

func _on_cheat(code: String) -> void:
	var c := code.strip_edges().to_lower()
	cheat_edit.text = ""
	match c:
		"unkillable", "immortal", "godmode", "god":
			Game.god = true
			cheat_msg.text = "You cannot die."
		"mortal", "killable":
			Game.god = false
			cheat_msg.text = "You can die again."
		"":
			pass
		_:
			cheat_msg.text = "The forest does not know that word."

func update(player: Player, world: World) -> void:
	hp_bar.value = player.hp
	st_bar.value = player.stamina
	oil_bar.value = player.oil
	var sf: StyleBoxFlat = st_bar.get_theme_stylebox("fill")
	sf.bg_color = Color(0.6, 0.5, 0.15) if player.stamina_flash > 0.0 else Color(0.25, 0.5, 0.2)
	objective.text = Game.objective()
	var n := world.night
	if world.red_tint > 0.4:
		cycle_label.text = "DEAD SUN"
		cycle_label.add_theme_color_override("font_color", Color(0.9, 0.35, 0.3, 0.9))
	elif n > 0.5:
		cycle_label.text = "NIGHT"
		cycle_label.add_theme_color_override("font_color", Color(0.55, 0.65, 0.95, 0.9))
	else:
		cycle_label.text = "DUSK"
		cycle_label.add_theme_color_override("font_color", Color(0.95, 0.7, 0.45, 0.9))
	var vig := clampf(player.hurt_t * 2.2, 0.0, 1.0) * 0.9
	if player.hp < 30.0:
		vig = maxf(vig, 0.35 + sin(Time.get_ticks_msec() * 0.006) * 0.15)
	vignette.material.set_shader_parameter("strength", vig)
	if boss != null and is_instance_valid(boss):
		boss_bar.value = boss.hp / boss.max_hp * 100.0
	fps_label.text = "%d FPS   ULTRA" % Engine.get_frames_per_second()
	# compass marker
	var tp = world.target_position()
	marker.visible = false
	marker_dist.visible = false
	edge_left.visible = false
	edge_right.visible = false
	if tp != null and Game.stage < Game.Stage.DONE:
		var cam := get_viewport().get_camera_3d()
		if cam != null:
			var wp: Vector3 = tp + Vector3(0, 4.0, 0)
			var dist := player.global_position.distance_to(tp)
			if not cam.is_position_behind(wp):
				var sp := cam.unproject_position(wp)
				var vs := get_viewport().get_visible_rect().size
				sp.x = clampf(sp.x, 40.0, vs.x - 40.0)
				sp.y = clampf(sp.y, 60.0, vs.y - 60.0)
				marker.position = sp - Vector2(20, 20)
				marker_dist.position = sp + Vector2(-40, 18)
				marker_dist.text = "%d m" % int(dist)
				marker.visible = dist > 6.0
				marker_dist.visible = dist > 6.0
			else:
				var right := cam.global_transform.basis.x
				if right.dot(wp - cam.global_position) > 0.0:
					edge_right.visible = true
				else:
					edge_left.visible = true

static func _anchor(c: Control, ax: float, ay: float, x: float, y: float, w: float, h: float) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = x
	c.offset_top = y
	c.offset_right = x + w
	c.offset_bottom = y + h

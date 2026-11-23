extends Node
# Sound effects (autoload "Sfx"). play(name) for 2D UI/player sounds,
# play_at(name, pos) for positional sounds, loop_at(name, parent) for loops.

var streams := {}
var pool: Array = []
var pool3d: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in DirAccess.get_files_at("res://assets/sfx"):
		if f.ends_with(".wav"):
			var st = load("res://assets/sfx/" + f)
			if st:
				streams[f.get_basename()] = st
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		pool.append(p)
	for i in 12:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 60.0
		p.unit_size = 6.0
		p.attenuation_filter_cutoff_hz = 8000
		add_child(p)
		pool3d.append(p)

func play(name: String, vol_db := 0.0, pitch_var := 0.08) -> void:
	if not streams.has(name):
		return
	for p in pool:
		if not p.playing:
			p.stream = streams[name]
			p.volume_db = vol_db
			p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
			p.play()
			return

func play_at(name: String, pos: Vector3, vol_db := 0.0, pitch_var := 0.08) -> void:
	if not streams.has(name):
		return
	for p in pool3d:
		if not p.playing:
			p.stream = streams[name]
			p.global_position = pos
			p.volume_db = vol_db
			p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
			p.play()
			return

func loop_at(name: String, parent: Node3D, vol_db := 0.0, max_dist := 30.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	if streams.has(name):
		var st = streams[name]
		if st is AudioStreamWAV:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_end = st.data.size() / 2
		p.stream = st
	p.volume_db = vol_db
	p.max_distance = max_dist
	p.unit_size = 5.0
	p.autoplay = true
	parent.add_child(p)
	p.play()
	return p

func loop2d(name: String, vol_db := 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	if streams.has(name):
		var st = streams[name]
		if st is AudioStreamWAV:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_end = st.data.size() / 2
		p.stream = st
	p.volume_db = vol_db
	add_child(p)
	p.play()
	return p

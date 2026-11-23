extends Node
# Background music (autoload "Music"). Starts at the title screen and loops
# forever: exploration, cutscenes, boss fight, pause menu, ending.

var player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	player = AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	var stream: AudioStream = load("res://assets/music/theme.mp3")
	if stream == null:
		var mp3 := AudioStreamMP3.new()
		var f := FileAccess.open("res://assets/music/theme.mp3", FileAccess.READ)
		if f:
			mp3.data = f.get_buffer(f.get_length())
			stream = mp3
	if stream is AudioStreamMP3:
		stream.loop = true
	player.stream = stream
	player.volume_db = -5.0
	player.pitch_scale = 0.88
	add_child(player)
	player.finished.connect(_on_finished)
	player.play()

func _on_finished() -> void:
	player.play()

func set_volume_db(v: float) -> void:
	player.volume_db = v

var muted := false

func toggle() -> bool:
	muted = not muted
	player.volume_db = -80.0 if muted else -5.0
	return muted

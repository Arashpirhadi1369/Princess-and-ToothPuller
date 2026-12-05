extends Node
## Local generated WAV assets; does not depend on internet or addons.
signal settings_changed

var music_enabled: bool = true
var effects_enabled: bool = true
var players: Dictionary = {}
var music_player: AudioStreamPlayer


func _ready() -> void:
	for cue in ["pickup", "dash", "hide", "cloak", "trap", "stun", "hurt", "evil_laugh", "tease", "spotted", "mission", "boss_charge", "win", "lose", "shield"]:
		var p := AudioStreamPlayer.new()
		p.name = "SFX_" + cue
		p.stream = load("res://audio/%s.wav" % cue)
		p.volume_db = -3.0 if cue == "evil_laugh" else (-9.0 if cue == "tease" else -7.0)
		add_child(p)
		players[cue] = p
	music_player = AudioStreamPlayer.new()
	music_player.name = "Music"
	music_player.stream = load("res://audio/music_loop.wav")
	music_player.volume_db = -17.0
	var wav_stream: AudioStreamWAV = music_player.stream as AudioStreamWAV
	if wav_stream != null:
		wav_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	add_child(music_player)
	music_player.play()


func cue(name: String) -> void:
	if effects_enabled and players.has(name):
		var player: AudioStreamPlayer = players[name]
		player.stop()
		player.play()


func cue_duration(name: String) -> float:
	if players.has(name):
		var player: AudioStreamPlayer = players[name]
		if player.stream != null:
			return player.stream.get_length()
	return 0.0


func toggle_music() -> void:
	music_enabled = not music_enabled
	if music_enabled:
		music_player.play()
	else:
		music_player.stop()
	settings_changed.emit()


func toggle_effects() -> void:
	effects_enabled = not effects_enabled
	settings_changed.emit()


func set_backgrounded(backgrounded: bool) -> void:
	# Mobile lifecycle: never leave sound playing behind another app.
	if music_player != null:
		music_player.stream_paused = backgrounded
	if backgrounded:
		for cue_name in players:
			var p: AudioStreamPlayer = players[cue_name]
			p.stop()

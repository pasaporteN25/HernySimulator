extends Node
## Efectos y música. Archivos en assets/gen/audio (o assets/audio para reemplazarlos).

const LOOPED := ["title", "level", "boss", "party", "room"]
const VOICES := 12

var _cache: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _music_name := ""
var _next := 0

func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -14.0
	add_child(_music)

func _stream(sound: String) -> AudioStream:
	if not _cache.has(sound):
		var stream: AudioStream = null
		for dir in ["res://assets/audio/", "res://assets/gen/audio/"]:
			for ext in [".ogg", ".wav"]:
				if stream == null and ResourceLoader.exists(dir + sound + ext):
					stream = load(dir + sound + ext)
		if stream is AudioStreamWAV and sound in LOOPED:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		_cache[sound] = stream
	return _cache[sound]

func play(sound: String, pitch := 1.0) -> void:
	var stream := _stream(sound)
	if stream == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % VOICES
	p.stream = stream
	p.pitch_scale = pitch
	p.play()

func music(track: String) -> void:
	if track == _music_name:
		return
	_music_name = track
	_music.stop()
	var stream := _stream(track) if track != "" else null
	if stream != null:
		_music.stream = stream
		_music.play()

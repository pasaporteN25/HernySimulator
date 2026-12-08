extends Node
## Efectos y música. El audio propio tiene prioridad sobre música libre y generada.

const LOOPED := ["title", "level", "level_action", "level_final", "boss", "party", "room"]
const VOICES := 12

var _cache: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _music_name := ""
var _next := 0
var music_on := true  # el menú de pausa lo apaga; se recuerda entre partidas

const SETTINGS := "user://settings.cfg"

func _ready() -> void:
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -14.0
	add_child(_music)
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		music_on = bool(cfg.get_value("audio", "music", true))

func _stream(sound: String) -> AudioStream:
	if not _cache.has(sound):
		var stream: AudioStream = null
		for dir in ["res://assets/audio/", "res://assets/music/", "res://assets/gen/audio/"]:
			for ext in [".ogg", ".wav"]:
				if stream == null and ResourceLoader.exists(dir + sound + ext):
					stream = load(dir + sound + ext)
		if stream is AudioStreamOggVorbis and sound in LOOPED:
			stream.loop = true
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

func music(track: String, ignore_music_setting := false) -> void:
	if track == _music_name:
		return
	_music_name = track
	_music.stop()
	var stream := _stream(track) if track != "" and (music_on or ignore_music_setting) else null
	if stream != null:
		_music.stream = stream
		_music.play()

func set_music_on(on: bool) -> void:
	music_on = on
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("audio", "music", on)
	cfg.save(SETTINGS)
	var track := _music_name
	_music_name = ""
	music(track)

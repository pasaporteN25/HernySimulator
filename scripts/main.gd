extends Node2D
## Flujo del juego: título → historia → juego (pausa / continuar) → festejo.

const World := preload("res://scripts/world/world.gd")
const Overlay := preload("res://scripts/ui/overlay.gd")
const Bot := preload("res://scripts/debug/bot.gd")
const Room := preload("res://scripts/room/room.gd")
const Leaderboard := preload("res://scripts/core/leaderboard.gd")
const CONTINUE_SECONDS := 20.0

var state := ""
var state_time := 0.0
var session: Dictionary
var world: Node2D
var overlay: Node2D
var options: Dictionary = {}
var bot: RefCounted
var room: Node3D  # menú en 3D; los bots y --noroom arrancan en el título
var total_time := 0.0
var leaderboard := Leaderboard.new()
var record_pending: Array[int] = []
var record_letters: Array[int] = []
var record_cursor := 0
var record_typed_length := 0
var record_return := ""
var record_error := false
var final_boss_loss := false
var pause_sel := 0  # opción elegida en el menú de pausa
const PAUSE_ITEMS := 3  # seguir · música · volver al cuarto

func _ready() -> void:
	options = _read_options()
	leaderboard.load_scores()
	var layer := CanvasLayer.new()
	add_child(layer)
	overlay = Overlay.new()
	overlay.main = self
	layer.add_child(overlay)
	if not options.has("bot") and not options.has("noroom"):
		room = Room.new()
		add_child(room)
		room.play_requested.connect(_on_room_play)
	reset()
	if options.has("bot"):
		bot = Bot.new()
		bot.setup(self, clampi(int(options.bot), 1, 2))
	if options.has("warp"):
		session.checkpoint = clampi(int(options.warp), 0, Data.level.checkpoints.size() - 1)

func _input(event: InputEvent) -> void:
	if state != "record_entry" or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_BACKSPACE:
		if record_typed_length > 0:
			record_typed_length -= 1
			record_letters[record_typed_length] = -1
			overlay.queue_redraw()
		get_viewport().set_input_as_handled()
		return
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		_save_record()
		get_viewport().set_input_as_handled()
		return
	if event.keycode == KEY_ESCAPE:
		_skip_record()
		get_viewport().set_input_as_handled()
		return
	var typed := String.chr(event.unicode).to_upper() if event.unicode > 0 else ""
	if typed.length() == 1 and Leaderboard.ALPHABET.contains(typed) and record_typed_length < 10:
		record_letters[record_typed_length] = Leaderboard.ALPHABET.find(typed)
		record_typed_length += 1
		overlay.queue_redraw()
		get_viewport().set_input_as_handled()

func _read_options() -> Dictionary:
	var args: Array = Array(OS.get_cmdline_user_args())
	if OS.has_feature("web"):
		var query := str(JavaScriptBridge.eval("window.location.search"))
		for part in query.trim_prefix("?").split("&", false):
			args.append("--" + part)
	var result := {}
	for arg: String in args:
		var pair := arg.trim_prefix("--").split("=")
		result[pair[0]] = pair[1] if pair.size() > 1 else "1"
	return result

func reset(result := "") -> void:
	_clear_world()
	session = {"players": [], "checkpoint": 0, "rescued": {}, "kills": 0, "continues": 0, "time": 0.0}
	if room != null:
		go("room")
		room.enter(result)
		return
	go("title")
	Sound.music("title")

## Desde el cuarto: quien eligió jugar es el jugador 1; el segundo se suma en la historia o en la partida.
func _on_room_play(source: String) -> void:
	room.leave()
	session.players.append({"source": source, "score": 0, "kills": 0})
	go("title")
	Sound.music("title")

func go(new_state: String) -> void:
	if new_state == "pause":
		pause_sel = 0
	state = new_state
	state_time = 0.0

func _clear_world() -> void:
	if world != null:
		world.queue_free()
		world = null

func start_world() -> void:
	_clear_world()
	world = World.new()
	add_child(world)
	world.game_over.connect(_on_game_over)
	world.victory.connect(_on_victory)
	world.god = options.has("god")
	world.setup(session)
	go("play")

func _on_game_over() -> void:
	var boss: Variant = world.boss
	final_boss_loss = boss != null and boss.key == "asador"
	_log("GAME OVER (checkpoint %d%s)" % [session.checkpoint,
		"" if boss == null else ", jefe %s con %d/%d" % [boss.key, boss.hp, boss.max_hp]])
	go("gameover")
	Sound.music("")

func _on_victory() -> void:
	_log("VICTORIA bajas=%d rescatados=%d continues=%d puntos=%s" % [session.kills, session.rescued.size(),
		session.continues, str(session.players.map(func(p: Dictionary) -> int: return p.score))])
	_clear_world()
	go("victory")
	Sound.music("party", true)
	if options.has("quit-on-end"):
		get_tree().quit(0)

func _log(message: String) -> void:
	if bot != null:
		print("[t=%.0fs] %s" % [session.time, message])

## Suma como jugador a la primera fuente libre que apriete disparo o start.
func _try_join() -> bool:
	if session.players.size() >= 2:
		return false
	var used: Array = session.players.map(func(p: Dictionary) -> String: return p.source)
	for source: String in Controls.sources():
		if not used.has(source) and Controls.confirm_pressed(source):
			session.players.append({"source": source, "score": 0, "kills": 0})
			Sound.play("select")
			return true
	return false

func _joined_confirm() -> bool:
	return session.players.any(func(p: Dictionary) -> bool: return Controls.confirm_pressed(p.source))

func _joined_start() -> bool:
	return session.players.any(func(p: Dictionary) -> bool: return Controls.pressed(p.source, "start"))

func _physics_process(delta: float) -> void:
	state_time += delta
	total_time += delta
	if bot != null and not (options.has("pausetest") and state == "pause"):
		bot.update()
	if options.has("pausetest"):
		_pausetest()
	if options.has("max-time") and total_time > float(options["max-time"]):
		_log("TIEMPO AGOTADO cam=%d" % (world.cam_x if world != null else -1.0))
		if world != null:
			var b: Variant = world.boss
			print("wave=%d queue=%s state=%s enc=%d boss=%s" % [world.wave, world.queue, state, world.enc_index,
				"-" if b == null else "%s %s hp=%d x=%d y=%d dying=%s" % [b.key, b.state, b.hp, b.pos.x - world.cam_x, b.pos.y, b.dying]])
			for e in world.enemies:
				print("enemy %s pos=%s state=%s entered=%s hp=%s dying=%s cam=%d" % [e.type, e.pos, e.state, e.entered, e.hp, e.dying, world.cam_x])
			for p in world.players:
				print("player pos=%s hp=%d lives=%d weapon=%s facing=%d keys=%s" % [p.pos, p.hp, p.lives, p.weapon, p.facing, Controls.bots.get(p.source)])
		get_tree().quit(1)
	match state:
		"room":
			room.update(delta)
		"title":
			_title_input()
		"story":
			if not _try_join() and state_time > 0.8 and _joined_confirm():
				if state_time < overlay.story_duration():
					state_time = overlay.story_duration()
				else:
					start_world()
		"play":
			if _try_join():
				world.add_player(session.players.size() - 1)
			elif _joined_start():
				go("pause")
				return
			session.time += delta
			var checkpoint: int = session.checkpoint
			var enc: int = world.enc_index
			var deaths := _lives_total()
			world.tick(delta)
			if bot != null and world != null:
				if session.checkpoint != checkpoint:
					_log("checkpoint %d" % session.checkpoint)
				if world.enc_index != enc:
					_log("encuentro %d superado (vidas %d -> %d)" % [enc, deaths, _lives_total()])
		"pause":
			if state_time > 0.2:
				_pause_input()
		"gameover":
			if state_time > 1.2 and _joined_confirm():
				session.continues += 1
				start_world()
			elif state_time > CONTINUE_SECONDS:
				if final_boss_loss:
					_begin_records("lose")
				else:
					reset("lose")
		"victory":
			if state_time > 10.0 and _joined_confirm():
				_begin_records("win")
		"record_entry":
			if state_time > 0.3:
				_record_input()
	overlay.queue_redraw()

func _title_input() -> void:
	for source: String in Controls.sources():
		if Controls.confirm_pressed(source):
			if session.players.is_empty():
				session.players.append({"source": source, "score": 0, "kills": 0})
			go("story")
			return


# Al terminar la partida cada jugador que alcance el top ingresa su propio nombre.
func _begin_records(result: String) -> void:
	if bot != null:
		reset(result)
		return
	record_pending.clear()
	for i in session.players.size():
		if leaderboard.qualifies(int(session.players[i].score)):
			record_pending.append(i)
	record_return = result
	_next_record()


func _next_record() -> void:
	while not record_pending.is_empty() and not leaderboard.qualifies(int(session.players[record_pending[0]].score)):
		record_pending.pop_front()
	if record_pending.is_empty():
		reset(record_return)
		return
	record_letters.clear()
	for i in 10:
		record_letters.append(-1)
	record_cursor = 0
	record_typed_length = 0
	record_error = false
	go("record_entry")


func record_name() -> String:
	var name := ""
	for letter: int in record_letters:
		if letter >= 0:
			name += Leaderboard.ALPHABET[letter]
	return name


func _record_input() -> void:
	var source: String = session.players[record_pending[0]].source
	# El nombre se escribe directamente con el teclado; los joysticks conservan el selector.
	if source.begins_with("kb"):
		return
	if Controls.pressed(source, "left"):
		record_cursor = maxi(record_cursor - 1, 0)
	elif Controls.pressed(source, "right"):
		record_cursor = mini(record_cursor + 1, 9)
	elif Controls.pressed(source, "up"):
		record_letters[record_cursor] = posmod(record_letters[record_cursor] + 2, Leaderboard.ALPHABET.length() + 1) - 1
	elif Controls.pressed(source, "down"):
		record_letters[record_cursor] = posmod(record_letters[record_cursor], Leaderboard.ALPHABET.length() + 1) - 1
	elif Controls.pressed(source, "grenade"):
		_skip_record()
		return
	elif Controls.confirm_pressed(source) and not record_name().is_empty():
		_save_record()
		return
	else:
		return
	Sound.play("blip")


func _save_record() -> void:
	if record_pending.is_empty() or record_name().is_empty():
		return
	if leaderboard.add_score(record_name(), int(session.players[record_pending[0]].score)):
		record_pending.pop_front()
		_next_record()
	else:
		record_error = true


func _skip_record() -> void:
	if record_pending.is_empty():
		return
	record_pending.pop_front()
	_next_record()


## Prueba automática del menú de pausa (--bot=1 --pausetest): baja a MÚSICA, la apaga, baja a
## VOLVER, y comprueba que termina en el título (sin cuarto 3D en los bots) y con la música apagada.
var _pt_music_off := false

func _pausetest() -> void:
	if state == "play" and session.time > 3.0:
		go("pause")
	elif state == "pause":
		var steps := {0.3: "down", 0.5: "fire", 0.9: "down", 1.1: "fire"}
		var press := ""
		for t: float in steps:
			if state_time >= t and state_time < t + 0.05:
				press = steps[t]
		Controls.bots["bot0"] = {press: true} if press != "" else {}
		if state_time > 0.7 and state_time < 0.8:
			_pt_music_off = not Sound.music_on and pause_sel == 1
	elif state == "title" and total_time > 3.0:
		var ok := _pt_music_off and not Sound.music_on
		Sound.set_music_on(true)
		print("PAUSETEST %s (musica apagada=%s)" % ["OK" if ok else "FALLO", _pt_music_off])
		get_tree().quit(0 if ok else 1)

## Menú de pausa: arriba/abajo elige, disparo acepta, start vuelve al juego.
func _pause_input() -> void:
	if _joined_start():
		go("play")
		return
	for p: Dictionary in session.players:
		if Controls.pressed(p.source, "up"):
			pause_sel = posmod(pause_sel - 1, PAUSE_ITEMS)
			Sound.play("blip")
		elif Controls.pressed(p.source, "down"):
			pause_sel = posmod(pause_sel + 1, PAUSE_ITEMS)
			Sound.play("blip")
		elif Controls.pressed(p.source, "fire"):
			match pause_sel:
				0:
					go("play")
				1:
					Sound.set_music_on(not Sound.music_on)
					Sound.play("select")
				2:
					Sound.play("select")
					reset()
			return

func _lives_total() -> int:
	var total := 0
	for p in world.players:
		total += p.lives
	return total

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_ESCAPE, KEY_P:
			if state == "play":
				go("pause")
			elif state == "pause":
				go("play")
		KEY_M:
			AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		KEY_F11:
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "play" and bot == null:
		go("pause")

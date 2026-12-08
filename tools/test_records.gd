extends SceneTree

const ShotScript := preload("res://scripts/combat/shot.gd")

func _initialize() -> void:
	call_deferred("verify")
func verify() -> void:
	var board = load("res://scripts/core/leaderboard.gd").new()
	board.path = "user://records_test_%d_%d.json" % [OS.get_process_id(), Time.get_ticks_usec()]
	board.load_scores()
	assert(board.entries.is_empty())
	for i in 6:
		assert(board.add_score("jugador%d" % i, i * 100))
	assert(board.entries.size() == 5)
	assert(board.entries[0].score == 500)
	assert(board.entries[4].score == 100)
	assert(not board.qualifies(100))
	assert(board.clean_name("ABC-1234567890") == "ABC1234567")
	var second = load("res://scripts/core/leaderboard.gd").new()
	second.path = board.path
	second.load_scores()
	assert(second.entries.size() == 5 and second.entries[0].name == "JUGADOR5")
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.leaderboard.path = board.path
	main.leaderboard.load_scores()
	main.session.players = [{"source": "kb1", "score": 900}, {"source": "kb2", "score": 800}]
	main._begin_records("win")
	assert(main.state == "record_entry" and main.record_pending.size() == 2)
	var typed_key := InputEventKey.new()
	typed_key.pressed = true
	typed_key.keycode = KEY_L
	typed_key.unicode = 108
	main._input(typed_key)
	assert(main.record_name() == "L")
	var backspace := InputEventKey.new()
	backspace.pressed = true
	backspace.keycode = KEY_BACKSPACE
	main._input(backspace)
	assert(main.record_name().is_empty())
	main._input(typed_key)
	var enter := InputEventKey.new()
	enter.pressed = true
	enter.keycode = KEY_ENTER
	main._input(enter)
	assert(main.state == "record_entry" and main.record_pending[0] == 1)
	var second_key := InputEventKey.new()
	second_key.pressed = true
	second_key.keycode = KEY_J
	second_key.unicode = 106
	main._input(second_key)
	main._input(enter)
	assert(main.state == "room")
	var room_escape := InputEventKey.new()
	room_escape.pressed = true
	room_escape.physical_keycode = KEY_ESCAPE
	main.room._input(room_escape)
	assert(main.room.pc_menu_open)
	main.room._input(room_escape)
	assert(not main.room.pc_menu_open)
	var player = load("res://scripts/actors/player.gd").new()
	root.add_child(player)
	player.give("metralla")
	player.give("escopeta")
	assert(player.weapon == "escopeta" and player.weapon_inventory.size() == 3)
	player.cycle_weapon()
	assert(player.weapon == "pistola")
	player.cycle_weapon()
	assert(player.weapon == "metralla" and player.ammo == 220)
	assert(root.get_node("Sound")._stream("phone_ring") != null)
	var phone_world = load("res://scripts/world/world.gd").new()
	root.add_child(phone_world)
	phone_world.session = {"personal_calls": {}}
	phone_world._groups["effects"] = Node2D.new()
	phone_world.add_child(phone_world._groups.effects)
	phone_world.players.append(player)
	player.world = phone_world
	player.pos.x = 1030.0
	phone_world._check_personal_calls()
	assert(phone_world.session.personal_calls.has("1030"))
	player.pos.x = 3220.0
	phone_world._check_personal_calls()
	assert(phone_world.session.personal_calls.size() == 3)
	assert(main.room.PC_ACTIONS == ["sound", "exit", "play", "videos"])
	assert(load("res://scripts/actors/skin.gd").head("hero1").resource_path.ends_with("head_recut.png"))
	var game_data: Node = root.get_node("Data")
	assert(game_data.level.zones[0].personal_stores.size() == 1)
	assert(game_data.level.zones[1].personal_stores.size() == 2)
	assert(game_data.level.zones[0].graffiti == "AGUANTE EL ASADO")
	assert(game_data.game.party.references.rimini == "RIMINI")
	var sound = root.get_node("Sound")
	sound.music_on = false
	sound.music("party", true)
	assert(sound._music.playing)
	sound.music_on = true
	sound.music("title")
	assert(game_data.game.enemies.moto.faces == ["jony_polo", "jony_espejo", "jony_teatro"])
	assert(game_data.level.zones[1].bus_stop_label == "549")
	assert(game_data.level.zones[2].name == "LLAVALLOL")
	assert(game_data.level.zones[2].club_type == "CLUB SOCIAL Y DEPORTIVO")
	assert(game_data.level.zones[0].music == "level_action")
	assert(game_data.level.zones[2].graffiti == "FELIZ CUM")
	assert(game_data.game.boss_lines.asador.taunts.size() == 3)
	assert(game_data.game.boss_lines.asador.defeat.contains("PAROLACIA"))
	assert(game_data.game.boss_lines.grill.name == "EL TANQUE DE JONY")
	assert(game_data.game.boss_lines.grill.taunts[0].contains("PANCHO VENEZOLANO"))
	assert(ShotScript.GRAVITY.molotov > 0.0 and ShotScript.EXPLOSIVE.molotov > 0.0)
	var fan: Node3D = main.room.scene.fan
	var fan_head: Node3D = fan.get_node("OscillatingHead")
	var fan_rotor: Node3D = fan.get_node("OscillatingHead/Basket/Rotor")
	var fan_yaw: float = fan_head.rotation.y
	var blade_angle: float = fan_rotor.rotation.z
	fan.call("tick", 0.25)
	assert(not is_equal_approx(fan_head.rotation.y, fan_yaw))
	assert(not is_equal_approx(fan_rotor.rotation.z, blade_angle))
	var menu_controls = root.get_node("Controls")
	menu_controls._now = {}
	var camera_position: Vector3 = main.room.scene.camera.global_position
	var room_camera: Camera3D = main.room.scene.camera
	for sample: Dictionary in [
		{"point": Vector3(-0.83, 1.23, -0.88), "action": "lamp"},
		{"point": Vector3(-0.85, 1.87, -1.47), "action": "flag"},
		{"point": Vector3(-0.56, 0.96, -0.80), "action": "music"},
		{"point": Vector3(-0.47, 0.87, -0.25), "action": "smoke"},
		{"point": Vector3(0.65, 0.90, -0.22), "action": "beer"},
		{"point": Vector3(0.89, 0.90, -0.32), "action": "coffee"},
		{"point": Vector3(0.0, 1.22, -0.91), "action": "pc"},
	]:
		var pointer_target: Vector2 = room_camera.unproject_position(main.room.scene.to_global(sample.point))
		assert(main.room._desk_target(pointer_target) == sample.action)
	var lamp_pos := room_camera.unproject_position(main.room.scene.to_global(Vector3(-0.83, 1.23, -0.88)))
	var flag_pos := room_camera.unproject_position(main.room.scene.to_global(Vector3(-0.85, 1.87, -1.47)))
	main.room._handle_click(lamp_pos)
	assert(not main.room.scene.lamp_on)
	assert(not main.room.scene.get_node("DeskLampLight").visible and not main.room.scene.get_node("LampPool").visible)
	main.room._handle_click(lamp_pos)
	assert(main.room.scene.lamp_on and main.room.scene.get_node("DeskLampLight").visible and main.room.scene.get_node("LampPool").visible)
	main.room._handle_click(flag_pos)
	assert(main.room.scene.flag_germany and main.room.scene.get_node("GermanFlag").visible and not main.room.scene.get_node("FlagSun").visible)
	main.room._handle_click(flag_pos)
	assert(not main.room.scene.flag_germany and not main.room.scene.get_node("GermanFlag").visible and main.room.scene.get_node("FlagSun").visible)
	var pointer := InputEventMouseMotion.new()
	# Mover el cursor apunta; arrastrar con botón derecho controla la mirada.
	var area: Vector2 = main.room.get_viewport().get_visible_rect().size
	pointer.position = area * Vector2(0.75, 0.50)
	main.room._input(pointer)
	assert(is_zero_approx(main.room.camera_yaw))
	assert(main.room.scene.camera.global_position.is_equal_approx(camera_position))
	var look_start := InputEventMouseButton.new()
	look_start.button_index = MOUSE_BUTTON_RIGHT
	look_start.pressed = true
	main.room._input(look_start)
	pointer.relative = Vector2(50, 0)
	main.room._input(pointer)
	assert(is_equal_approx(main.room.camera_yaw, -50.0 * main.room.LOOK_SENSITIVITY))
	var look_stop := InputEventMouseButton.new()
	look_stop.button_index = MOUSE_BUTTON_RIGHT
	look_stop.pressed = false
	main.room._input(look_stop)
	pointer.relative = Vector2(200, 0)
	main.room._input(pointer)
	assert(is_equal_approx(main.room.camera_yaw, -50.0 * main.room.LOOK_SENSITIVITY))
	look_start.position = pointer.position
	main.room._input(look_start)
	pointer.relative = Vector2(1000, 0)
	main.room._input(pointer)
	assert(is_equal_approx(main.room.camera_yaw, -PI * 0.5))
	look_stop.pressed = false
	main.room._input(look_stop)
	assert(main.room.scene.camera.global_position.is_equal_approx(camera_position))
	main.room.enter()
	assert(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	var camera: Camera3D = main.room.scene.camera
	var beer_target := camera.unproject_position(main.room.scene.to_global(Vector3(0.65, 0.90, -0.22)))
	pointer.position = beer_target
	pointer.relative = Vector2.ZERO
	main.room._input(pointer)
	assert(is_zero_approx(main.room.camera_yaw))
	var beer_click := InputEventMouseButton.new()
	beer_click.button_index = MOUSE_BUTTON_LEFT
	beer_click.pressed = true
	beer_click.position = beer_target
	main.room._input(beer_click)
	assert(main.room.counts.beer == 1 and main.room.busy)
	main.room.enter()
	var coffee_target := camera.unproject_position(main.room.scene.to_global(Vector3(0.89, 0.90, -0.32)))
	var coffee_click := InputEventMouseButton.new()
	coffee_click.button_index = MOUSE_BUTTON_LEFT
	coffee_click.pressed = true
	coffee_click.position = coffee_target
	main.room._input(coffee_click)
	assert(main.room.counts.coffee == 1 and main.room.caption == "PUAJ, ESTÁ HELADO.")
	main.room.enter()
	var screen: MeshInstance3D = main.room.scene.screen
	var screen_center := camera.unproject_position(screen.global_position)
	main.room._handle_click(screen_center)
	assert(main.room.pc_menu_open and main.room._screen.mode == "pc_menu")
	assert(camera.global_position.is_equal_approx(camera_position) and camera.fov > 30.0 and camera.fov < 40.0)
	var surface_size := (screen.mesh as QuadMesh).size
	var origin := camera.unproject_position(screen.to_global(Vector3(-surface_size.x, surface_size.y, 0) * 0.5))
	var corner := camera.unproject_position(screen.to_global(Vector3(surface_size.x, -surface_size.y, 0) * 0.5))
	assert((corner - origin).x > area.x * 0.50 and (corner - origin).x < area.x * 0.85)
	# El foco y el clic coinciden con cada fila dibujada en la pantalla física.
	for index in main.room.PC_ACTIONS.size():
		var center: Vector2 = main.room.ScreenDraw._row_rect(index).get_center() / main.room.ScreenDraw.SIZE
		var local_pos := Vector3((center.x - 0.5) * surface_size.x, (0.5 - center.y) * surface_size.y, 0)
		pointer.position = camera.unproject_position(screen.to_global(local_pos))
		main.room._input(pointer)
		assert(main.room._screen.pc_selected == index)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	main.room._input(escape)
	assert(not main.room.pc_menu_open and camera.fov == main.room._room_fov)
	main._on_room_play("kb1")
	assert(main.state == "title" and main.leaderboard.entries.size() > 0)
	var controls = root.get_node("Controls")
	controls._prev = {}
	controls._now = {"kb1": {"down": true}}
	main._title_input()
	assert(main.state == "title")
	controls._now = {"kb1": {"fire": true}}
	main._title_input()
	assert(main.state == "story")
	controls._now = {}
	controls._prev = {}
	# La derrota solo ofrece guardar si el último jefe estaba activo.
	main.session.players = [{"source": "kb1", "score": 1200, "kills": 0}]
	main.start_world()
	main.world._spawn_boss("asador", Vector2(300, 154))
	main._on_game_over()
	assert(main.final_boss_loss)
	main.state_time = main.CONTINUE_SECONDS + 1.0
	main._physics_process(0.0)
	assert(main.state == "record_entry" and main.record_return == "lose")
	main.reset()
	main.session.players = [{"source": "kb1", "score": 1200, "kills": 0}]
	main.start_world()
	main.world._spawn_boss("bus", Vector2(300, 184))
	main._on_game_over()
	assert(not main.final_boss_loss)
	main.state_time = main.CONTINUE_SECONDS + 1.0
	main._physics_process(0.0)
	assert(main.state == "room")
	main.overlay.queue_redraw()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(board.path))
	print("RECORDS TEST OK")
	main.queue_free()
	quit()

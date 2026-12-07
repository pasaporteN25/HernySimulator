extends SceneTree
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
	main.record_letters[0] = 0
	assert(main.record_name() == "A")
	assert(main.leaderboard.add_score(main.record_name(), 900))
	main.record_pending.pop_front()
	main._next_record()
	assert(main.state == "record_entry" and main.record_pending[0] == 1)
	main.record_pending.pop_front()
	main._next_record()
	assert(main.state == "room")
	assert(main.room.PC_ACTIONS == ["sound", "exit", "play", "videos"])
	var menu_controls = root.get_node("Controls")
	menu_controls._now = {}
	var camera_position: Vector3 = main.room.scene.camera.global_position
	var pointer := InputEventMouseMotion.new()
	pointer.position = Vector2(0, 108)
	main.room._input(pointer)
	assert(is_equal_approx(main.room.camera_yaw, -PI * 0.5))
	assert(main.room.scene.camera.global_position.is_equal_approx(camera_position))
	pointer.position = Vector2(main.room.get_viewport().get_visible_rect().size.x, 108)
	main.room._input(pointer)
	assert(is_equal_approx(main.room.camera_yaw, PI * 0.5))
	assert(main.room.scene.camera.global_position.is_equal_approx(camera_position))
	pointer.position = Vector2(192, 108)
	main.room._input(pointer)
	var screen_center: Vector2 = main.room.scene.camera.unproject_position(
		main.room.scene.to_global(Vector3(0, 1.23, -0.762)))
	main.room._handle_click(screen_center)
	assert(main.room.pc_menu_open and main.room._screen.mode == "pc_menu")
	main._on_room_play("kb1")
	assert(main.state == "title")
	var controls = root.get_node("Controls")
	controls._prev = {}
	controls._now = {"kb1": {"down": true}}
	main._title_input()
	assert(main.title_sel == 1)
	controls._now = {"kb1": {"fire": true}}
	main._title_input()
	assert(main.state == "records" and main.records_from == "title")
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

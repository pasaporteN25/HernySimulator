extends SceneTree
## Render real room actions at native resolution into a contact sheet.

const CELL := Vector2i(384, 216)
const ACTIONS := ["smoke", "beer", "coffee"]
# Each row shows lift, contact, withdrawal. Times are seconds since click.
const TIMES := [[0.69, 1.30, 2.16], [0.78, 1.33, 2.18], [0.78, 1.33, 1.91]]


func _initialize() -> void:
	call_deferred("capture")


func capture() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_physics_process(false)
	var room = main.room
	room.update(0.0)
	var sheet := Image.create_empty(CELL.x * 3, CELL.y * 3, false, Image.FORMAT_RGB8)
	for row in ACTIONS.size():
		room._exhale.visible = row == 0
		room._puff.visible = row == 0
		room.enter()
		room._do(ACTIONS[row], "kb1")
		room._tween.pause()
		var elapsed := 0.0
		for column in 3:
			var target: float = TIMES[row][column]
			while elapsed < target:
				var step := minf(1.0 / 60.0, target - elapsed)
				room._tween.custom_step(step)
				elapsed += step
			room.update(0.0)
			main.overlay.queue_redraw()
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			frame.convert(Image.FORMAT_RGB8)
			frame.resize(CELL.x, CELL.y, Image.INTERPOLATE_NEAREST)
			sheet.blit_rect(frame, Rect2i(Vector2i.ZERO, CELL), Vector2i(column * CELL.x, row * CELL.y))
	var dir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	if dir_error != OK or sheet.save_png("res://build/hand_gestures.png") != OK:
		push_error("No se pudo guardar build/hand_gestures.png")
		quit(1)
		return
	room._tween.kill()
	for player: AudioStreamPlayer in root.get_node("Sound").get_children():
		player.stop()
		player.stream = null
	main.queue_free()
	await create_timer(0.25).timeout
	print("build/hand_gestures.png")
	quit()

extends Node3D
## Menú del juego: el cuarto de noche en primera persona. Las acciones son limitadas a propósito.
## La parte visual (geometría, luces, texturas) vive en room_scene.gd; acá van el menú y las animaciones.

signal play_requested(source: String)

const RoomScene := preload("res://scripts/room/room_scene.gd")
const ScreenDraw := preload("res://scripts/room/screen_draw.gd")
const MAX_PER_ACTION := 12  # después de esto el cuarto se queja y no deja seguir

var scene: Node3D
var busy := false
var caption := ""
var fade := 0.0
var counts := {"smoke": 0, "beer": 0, "coffee": 0, "pc": 0}
var time := 0.0

var _viewport: SubViewport
var _screen: Node2D
var _puff: CPUParticles3D
var _exhale: CPUParticles3D
var _tween: Tween
var _pointer := Vector2(-1, -1)
var _look_dragging := false
var _room_fov := 70.0
var camera_yaw := 0.0
var pc_menu_open := false
var pc_selected := 0

const PC_FOV := 33.0
const LOOK_SENSITIVITY := 0.0082

# Cajas generosas para poder elegir los objetos pequeños a 384×216.
const DESK_TARGETS := {
	"lamp": [AABB(Vector3(-0.955, 1.15, -0.99), Vector3(0.25, 0.16, 0.23)),
		AABB(Vector3(-0.855, 0.87, -0.905), Vector3(0.05, 0.28, 0.05)),
		AABB(Vector3(-0.93, 0.81, -0.98), Vector3(0.20, 0.08, 0.20))],
	"flag": [AABB(Vector3(-1.125, 1.68, -1.51), Vector3(0.55, 0.38, 0.07))],
	"music": [AABB(Vector3(-0.64, 0.80, -0.91), Vector3(0.16, 0.33, 0.22)),
		AABB(Vector3(0.48, 0.80, -0.91), Vector3(0.16, 0.33, 0.22))],
	"smoke": [AABB(Vector3(-0.59, 0.82, -0.33), Vector3(0.23, 0.09, 0.17)),
		AABB(Vector3(-0.76, 0.80, -0.32), Vector3(0.16, 0.08, 0.22))],
	"beer": [AABB(Vector3(0.58, 0.80, -0.29), Vector3(0.14, 0.21, 0.14))],
	"coffee": [AABB(Vector3(0.79, 0.79, -0.41), Vector3(0.20, 0.16, 0.18))],
	"pc": [AABB(Vector3(-0.47, 0.91, -1.03), Vector3(0.94, 0.62, 0.27)),
		AABB(Vector3(0.61, 0.80, -1.02), Vector3(0.3, 0.50, 0.46))],
}

const PC_ACTIONS := ["sound", "exit", "play", "videos"]

func _ready() -> void:
	scene = RoomScene.new()
	add_child(scene)
	scene.build()
	_room_fov = scene.camera.fov
	get_window().mouse_exited.connect(_forget_pointer)
	get_window().focus_exited.connect(_forget_pointer)
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(256, 144)
	_viewport.disable_3d = true
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	_screen = ScreenDraw.new()
	_viewport.add_child(_screen)
	var material := scene.screen.material_override as StandardMaterial3D
	if material == null:
		material = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		scene.screen.material_override = material
	material.albedo_texture = _viewport.get_texture()
	_puff = _make_smoke(14, 3.0, 0.06)
	scene.smoke_origin.add_child(_puff)
	_exhale = _make_smoke(16, 2.2, 0.07)
	_exhale.direction = Vector3(0, 0.15, -1)
	_exhale.initial_velocity_min = 0.25
	_exhale.initial_velocity_max = 0.45
	scene.camera.add_child(_exhale)
	_exhale.position = Vector3(0, -0.12, -0.35)

## Humo: quads suaves que crecen y se desvanecen.
func _make_smoke(amount: int, life: float, size: float) -> CPUParticles3D:
	var fog := GradientTexture2D.new()
	fog.fill = GradientTexture2D.FILL_RADIAL
	fog.fill_from = Vector2(0.5, 0.5)
	fog.fill_to = Vector2(0.5, 0.0)
	fog.width = 32
	fog.height = 32
	var soft := Gradient.new()
	soft.set_color(0, Color(0.78, 0.78, 0.84, 0.30))
	soft.set_color(1, Color(0.78, 0.78, 0.84, 0.0))
	fog.gradient = soft
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.albedo_texture = fog
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size, size)
	mesh.material = material
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 0.3
	p.emitting = false
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 25.0
	p.gravity = Vector3(0, 0.08, 0)
	p.initial_velocity_min = 0.05
	p.initial_velocity_max = 0.15
	# Sin rampa de color (en la web salía negra): crece y se achica hasta desaparecer.
	var grow := Curve.new()
	grow.add_point(Vector2(0, 0.3))
	grow.add_point(Vector2(0.5, 1.4))
	grow.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = grow
	return p

## Se llama al volver al menú. `result` puede ser "win", "lose" o "".
func enter(result := "") -> void:
	visible = true
	scene.camera.current = true
	scene.camera.global_transform = scene.camera_home
	scene.beer.transform = scene.beer_rest
	scene.coffee.transform = scene.coffee_rest
	scene.cigarette.transform = scene.cig_rest
	scene.beer.get_node("Hand").visible = false
	scene.coffee.get_node("Hand").visible = false
	scene.cigarette.get_node("Hand").visible = false
	_screen.set_mode("desktop")
	if _tween != null:
		_tween.kill()
	busy = false
	fade = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_look_dragging = false
	scene.camera.fov = _room_fov
	_forget_pointer()
	camera_yaw = 0.0
	pc_menu_open = false
	caption = Data.fmt(Data.game.room.lines[result]) if result != "" else Data.fmt(Data.game.room.intro)
	Sound.music("room")

func leave() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	visible = false
	scene.camera.current = false

func clock_text() -> String:
	var cycle: float = maxf(float(Data.game.room.day_cycle_seconds), 1.0)
	var minutes := posmod(int(Data.game.room.clock_start_minutes) + int(time * 1440.0 / cycle), 1440)
	return "%02d:%02d" % [minutes / 60, minutes % 60]

func header() -> String:
	return Data.fmt(str(Data.game.room.header).replace("{clock}", clock_text()))

func update(delta: float) -> void:
	time += delta
	_screen.clock_text = clock_text()
	_screen.tick(delta)
	var cycle: float = maxf(float(Data.game.room.day_cycle_seconds), 1.0)
	var minutes := fposmod(float(Data.game.room.clock_start_minutes) + time * 1440.0 / cycle, 1440.0)
	var daylight := 0.5 + 0.5 * sin((minutes / 1440.0 - 0.25) * TAU)
	scene.set_daylight(daylight)
	scene.fan.tick(delta)
	scene.update_arms()
	scene.monitor_light.light_energy = 1.4 + sin(time * 7.0) * 0.05 + (0.3 if _screen.mode == "browser" else 0.0)
	if busy or not pc_menu_open:
		return
	for source: String in Controls.sources():
		if Controls.pressed(source, "up"):
			pc_selected = posmod(pc_selected - 1, PC_ACTIONS.size())
			_screen.pc_selected = pc_selected
			Sound.play("blip")
		elif Controls.pressed(source, "down"):
			pc_selected = posmod(pc_selected + 1, PC_ACTIONS.size())
			_screen.pc_selected = pc_selected
			Sound.play("blip")
		elif Controls.confirm_pressed(source):
			if _screen.pc_selected < 0:
				_screen.pc_selected = pc_selected
				return
			_pc_action(PC_ACTIONS[pc_selected], source)
			return

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseMotion:
		_pointer = event.position
		if not busy and _look_dragging and not pc_menu_open:
			camera_yaw = clampf(camera_yaw - event.relative.x * LOOK_SENSITIVITY, -PI * 0.5, PI * 0.5)
			_apply_camera_yaw()
		if not busy:
			_hover()
	elif event is InputEventMouseButton:
		_pointer = event.position
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if pc_menu_open and event.pressed:
				_close_pc()
			elif not busy:
				_look_dragging = event.pressed
				Input.set_default_cursor_shape(Input.CURSOR_MOVE if _look_dragging else Input.CURSOR_ARROW)
				if not _look_dragging:
					_hover()
		elif busy:
			return
		elif event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_handle_click(_pointer)
	elif busy:
		return
	elif event is InputEventKey and event.pressed and not event.echo \
		and (event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE):
		if pc_menu_open:
			_close_pc()
		elif not busy:
			_open_pc()
		get_viewport().set_input_as_handled()


func _forget_pointer() -> void:
	_pointer = Vector2(-1, -1)
	_look_dragging = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _apply_camera_yaw() -> void:
	var origin: Vector3 = scene.camera_home.origin
	var basis: Basis = Basis(Vector3.UP, camera_yaw) * scene.camera_home.basis
	scene.camera.global_transform = Transform3D(basis, origin)


func _desk_target(position: Vector2) -> String:
	var origin: Vector3 = scene.camera.project_ray_origin(position)
	var direction: Vector3 = scene.camera.project_ray_normal(position)
	var nearest := INF
	var target := ""
	for id: String in DESK_TARGETS:
		for bounds: AABB in DESK_TARGETS[id]:
			var hit: Variant = bounds.intersects_ray(origin, direction)
			if hit != null:
				var distance := origin.distance_squared_to(hit)
				if distance < nearest:
					nearest = distance
					target = id
	return target


# Convierte el puntero real al mismo espacio de píxeles que dibuja la PC.
func _screen_pixel(position: Vector2) -> Vector2:
	var screen: MeshInstance3D = scene.screen
	var origin := screen.to_local(scene.camera.project_ray_origin(position))
	var direction: Vector3 = screen.global_basis.inverse() * scene.camera.project_ray_normal(position)
	var hit: Variant = Plane(Vector3.BACK, 0.0).intersects_ray(origin, direction)
	if hit == null:
		return Vector2(-1, -1)
	var size := (screen.mesh as QuadMesh).size
	return (Vector2(hit.x, -hit.y) / size + Vector2(0.5, 0.5)) * ScreenDraw.SIZE


func _hover() -> void:
	var active := false
	if pc_menu_open:
		var row := ScreenDraw.row_at(_screen_pixel(_pointer))
		active = row >= 0
		_screen.pc_selected = row
		if active:
			pc_selected = row
	else:
		active = _desk_target(_pointer) != ""
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if active else Input.CURSOR_ARROW)


func _handle_click(position: Vector2) -> void:
	if pc_menu_open:
		var pixel := _screen_pixel(position)
		var row := ScreenDraw.row_at(pixel)
		if row >= 0:
			_pc_action(PC_ACTIONS[row], "kb1")
		elif not Rect2(Vector2.ZERO, ScreenDraw.SIZE).has_point(pixel):
			_close_pc()
		return
	match _desk_target(position):
		"pc":
			_open_pc()
		"music":
			Sound.set_music_on(not Sound.music_on)
			Sound.play("blip")
		"lamp":
			scene.set_lamp_on(not scene.lamp_on)
			caption = Data.game.room.lines.lamp_on if scene.lamp_on else Data.game.room.lines.lamp_off
			Sound.play("blip")
		"flag":
			scene.set_flag_germany(not scene.flag_germany)
			caption = Data.game.room.lines.flag_germany if scene.flag_germany else Data.game.room.lines.flag_argentina
			Sound.play("blip")
		"smoke":
			_do("smoke", "kb1")
		"beer":
			_do("beer", "kb1")
		"coffee":
			_do("coffee", "kb1")


func _close_pc() -> void:
	pc_menu_open = false
	scene.camera.fov = _room_fov
	_apply_camera_yaw()
	_screen.set_mode("desktop")
	_hover()


func _open_pc() -> void:
	if busy or pc_menu_open:
		return
	pc_menu_open = true
	pc_selected = 0
	scene.camera.look_at(scene.screen.global_position)
	scene.camera.fov = PC_FOV
	_screen.set_mode("pc_menu")
	_hover()
	Sound.play("blip")


func _pc_action(id: String, source: String) -> void:
	match id:
		"sound":
			Sound.set_music_on(not Sound.music_on)
			Sound.play("blip")
			_screen.queue_redraw()
		"exit":
			get_tree().quit()
		"play":
			_close_pc()
			_do("play", source)
		"videos":
			_close_pc()
			_do("pc", source)

func _do(id: String, source: String) -> void:
	if id != "play" and counts[id] >= MAX_PER_ACTION:
		caption = Data.fmt(Data.game.room.lines.limit)
		Sound.play("hurt", 1.4)
		return
	busy = true
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_tween = create_tween()
	match id:
		"smoke":
			_smoke()
		"beer":
			_beer()
		"coffee":
			_coffee()
		"pc":
			_pc()
		"play":
			_play(source)
	_tween.tween_callback(func() -> void:
		busy = false
		if visible:
			_hover())

func _line(id: String) -> String:
	var lines: Array = Data.game.room.lines[id]
	return Data.fmt(str(lines[mini(counts[id] - 1, lines.size() - 1)]))

func _held_pose(home_pose: Transform3D) -> Transform3D:
	return scene.camera.transform * scene.camera_home.affine_inverse() * home_pose


# El objeto espera sobre la mesa hasta que la mano llega y cierra los dedos.
func _reach(prop: Node3D, side: float) -> void:
	var hand: Node3D = prop.get_node("Hand")
	var grip: Vector3 = hand.get_meta("grip_position")
	var entry := prop.to_local(scene.camera.global_transform * Vector3(side * 0.31, -0.28, -0.23))
	hand.position = entry
	hand.show()
	scene.hands.set_relaxed(1.0, hand)
	_tween.tween_property(hand, "position", grip, 0.29).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.parallel().tween_method(scene.hands.set_relaxed.bind(hand), 1.0, 0.0, 0.15).set_delay(0.14)


func _release(prop: Node3D, side: float) -> void:
	var hand: Node3D = prop.get_node("Hand")
	var out := prop.to_local(scene.camera.global_transform * Vector3(side * 0.34, -0.31, -0.21))
	_tween.tween_method(scene.hands.set_relaxed.bind(hand), 0.0, 1.0, 0.15)
	_tween.parallel().tween_property(hand, "position", out, 0.28).set_delay(0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_callback(hand.hide)


func _carry(prop: Node3D, start: Transform3D, end: Transform3D, arc: Vector3, duration: float) -> void:
	var lift: Vector3 = scene.camera.transform.basis * arc
	_tween.tween_method(func(t: float) -> void:
		var pose := start.interpolate_with(end, t)
		pose.origin += lift * (4.0 * t * (1.0 - t))
		prop.transform = pose, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _smoke() -> void:
	counts.smoke += 1
	caption = _line("smoke")
	var raised := _held_pose(scene.cig_smoke)
	var lowered := raised
	lowered.origin += scene.camera.transform.basis * Vector3(-0.085, -0.053, -0.065)
	lowered.basis = lowered.basis.rotated(scene.camera.transform.basis.z, 0.22)
	_reach(scene.cigarette, -1.0)
	_tween.tween_callback(Sound.play.bind("lighter"))
	_carry(scene.cigarette, scene.cig_rest, raised, Vector3(-0.038, 0.095, 0), 0.64)
	_tween.tween_callback(Sound.play.bind("inhale"))
	_tween.tween_method(_glow, 0.0, 1.0, 0.60)
	_tween.tween_interval(0.16)
	_carry(scene.cigarette, raised, lowered, Vector3(-0.012, 0.006, 0), 0.31)
	_tween.tween_callback(func() -> void:
		Sound.play("exhale")
		_exhale.restart()
		_puff.restart())
	_tween.tween_method(_glow, 1.0, 0.2, 0.64)
	_carry(scene.cigarette, lowered, scene.cig_rest, Vector3(-0.040, 0.065, 0), 0.59)
	_release(scene.cigarette, -1.0)


func _glow(amount: float) -> void:
	var ember := scene.cigarette.get_node_or_null("Ember") as MeshInstance3D
	if ember == null:
		return
	var material := ember.material_override as StandardMaterial3D
	if material == null:
		material = ember.get_active_material(0) as StandardMaterial3D
	if material != null:
		material.emission_energy_multiplier = 0.8 + amount * 3.5

func _beer() -> void:
	counts.beer += 1
	caption = _line("beer")
	_drink(scene.beer, scene.beer_rest, _held_pose(scene.beer_drink),
		Vector3(0, 0.181, -0.019), 0.73, 0.62)


func _coffee() -> void:
	counts.coffee += 1
	caption = _line("coffee")
	_drink(scene.coffee, scene.coffee_rest, _held_pose(scene.coffee_drink),
		Vector3(0, 0.052, 0.036), 0.49, 0.34)


func _drink(prop: Node3D, rest: Transform3D, raised: Transform3D, rim: Vector3, tilt: float, hold: float) -> void:
	_reach(prop, 1.0)
	_carry(prop, rest, raised, Vector3(0.075, 0.085, 0), 0.58)
	var lip: Vector3 = scene.camera.transform * Vector3(0.043, -0.026, -0.278)
	var axis: Vector3 = scene.camera.transform.basis.x
	var sip := func(t: float) -> void:
		var rotation := raised.basis.rotated(axis, tilt * t)
		var contact := (raised * rim).lerp(lip, t)
		prop.transform = Transform3D(rotation, contact - rotation * rim)
	_tween.tween_method(sip, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_callback(Sound.play.bind("sip"))
	_tween.tween_interval(hold)
	_tween.tween_method(sip, 1.0, 0.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_carry(prop, raised, rest, Vector3(0.055, 0.060, 0), 0.56)
	_release(prop, 1.0)


func _pc() -> void:
	var seated_view: Transform3D = scene.camera.global_transform
	counts.pc += 1
	caption = _line("pc")
	var lean: Transform3D = scene.camera_home.interpolate_with(scene.camera_zoom, 0.92)
	_tween.tween_property(scene.camera, "global_transform", lean, 0.9).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(_screen.set_mode.bind("browser"))
	var steps: int = Data.game.room.lines.pc_steps.size()
	var popup_count: int = Data.game.room.lines.pc_popups.size()
	# Primero parece una carga normal; después los anuncios invaden la pantalla.
	for i in range(steps + 1):
		_tween.tween_callback(func() -> void:
			_screen.step = i
			Sound.play("key"))
		_tween.tween_interval(1.0)
	for i in range(popup_count):
		_tween.tween_callback(func() -> void:
			_screen.step = steps + i + 1
			Sound.play("blip", 0.55))
		_tween.tween_interval(0.22)
	_tween.tween_interval(1.5)
	_tween.tween_callback(_screen.set_mode.bind("desktop"))
	_tween.tween_property(scene.camera, "global_transform", seated_view, 0.9).set_trans(Tween.TRANS_SINE)

func _play(source: String) -> void:
	caption = Data.fmt(Data.game.room.lines.play)
	Sound.play("select")
	_tween.tween_property(scene.camera, "global_transform", scene.camera_zoom, 1.1).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(_screen.set_mode.bind("game"))
	_tween.tween_interval(0.8)
	_tween.tween_property(self, "fade", 1.0, 0.5)
	_tween.tween_callback(func() -> void: play_requested.emit(source))

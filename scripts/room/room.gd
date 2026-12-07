extends Node3D
## Menú del juego: el cuarto de noche en primera persona. Las acciones son limitadas a propósito.
## La parte visual (geometría, luces, texturas) vive en room_scene.gd; acá van el menú y las animaciones.

signal play_requested(source: String)

const RoomScene := preload("res://scripts/room/room_scene.gd")
const ScreenDraw := preload("res://scripts/room/screen_draw.gd")
const ACTIONS := ["smoke", "beer", "pc", "music", "play"]
const MAX_PER_ACTION := 12  # después de esto el cuarto se queja y no deja seguir

var scene: Node3D
var selected := 0
var menu_side := 1
var busy := false
var caption := ""
var fade := 0.0
var counts := {"smoke": 0, "beer": 0, "pc": 0}
var time := 0.0

var _viewport: SubViewport
var _screen: Node2D
var _puff: CPUParticles3D
var _exhale: CPUParticles3D
var _tween: Tween
var _beer_tilt := 0.0

func _ready() -> void:
	scene = RoomScene.new()
	add_child(scene)
	scene.build()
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
	scene.cigarette.transform = scene.cig_rest
	scene.beer.get_node("Hand").visible = false
	scene.cigarette.get_node("Hand").visible = false
	_screen.set_mode("desktop")
	if _tween != null:
		_tween.kill()
	busy = false
	fade = 0.0
	_beer_tilt = 0.0
	selected = ACTIONS.size() - 1 if result != "" else 0
	caption = Data.fmt(Data.game.room.lines[result]) if result != "" else Data.fmt(Data.game.room.intro)
	Sound.music("room")

func leave() -> void:
	visible = false
	scene.camera.current = false

func labels() -> Array:
	var out: Array = []
	for id: String in ACTIONS:
		if id == "music":
			out.append("%s: %s" % [Data.game.pause.music, Data.game.pause.on if Sound.music_on else Data.game.pause.off])
		else:
			out.append(Data.fmt(str(Data.game.room.actions[id]).replace("{title}", Data.game.title)))
	return out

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
	scene.fan.rotation.y += delta * 5.0
	scene.update_arms()
	if not busy:
		scene.camera.global_transform = scene.camera_home * Transform3D(
			Basis(Vector3.RIGHT, sin(time * 0.5) * 0.006) * Basis(Vector3.UP, sin(time * 0.37) * 0.008),
			Vector3(0.0, sin(time * 1.1) * 0.004, 0.0))
	scene.monitor_light.light_energy = 1.4 + sin(time * 7.0) * 0.05 + (0.3 if _screen.mode == "browser" else 0.0)
	if busy:
		return
	for source: String in Controls.sources():
		if Controls.pressed(source, "up"):
			selected = posmod(selected - 1, ACTIONS.size())
			Sound.play("blip")
		elif Controls.pressed(source, "down"):
			selected = posmod(selected + 1, ACTIONS.size())
			Sound.play("blip")
		elif Controls.pressed(source, "left"):
			menu_side = -1
			Sound.play("blip")
		elif Controls.pressed(source, "right"):
			menu_side = 1
			Sound.play("blip")
		elif Controls.confirm_pressed(source):
			_do(ACTIONS[selected], source)
			return

func _do(id: String, source: String) -> void:
	if id == "music":
		Sound.set_music_on(not Sound.music_on)
		Sound.play("blip")
		return
	if id != "play" and counts[id] >= MAX_PER_ACTION:
		caption = Data.fmt(Data.game.room.lines.limit)
		Sound.play("hurt", 1.4)
		return
	busy = true
	_tween = create_tween()
	match id:
		"smoke":
			_smoke()
		"beer":
			_beer()
		"pc":
			_pc()
		"play":
			_play(source)
	_tween.tween_callback(func() -> void: busy = false)

func _line(id: String) -> String:
	var lines: Array = Data.game.room.lines[id]
	return Data.fmt(str(lines[mini(counts[id] - 1, lines.size() - 1)]))

func _smoke() -> void:
	counts.smoke += 1
	caption = _line("smoke")
	scene.cigarette.get_node("Hand").visible = true
	Sound.play("lighter")
	_tween.tween_property(scene.cigarette, "transform", scene.cig_smoke, 0.6).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(Sound.play.bind("inhale"))
	_tween.tween_method(_glow, 0.0, 1.0, 0.9)
	_tween.tween_callback(func() -> void:
		Sound.play("exhale")
		_exhale.restart()
		_puff.restart())
	_tween.tween_method(_glow, 1.0, 0.2, 1.4)
	_tween.tween_property(scene.cigarette, "transform", scene.cig_rest, 0.6).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void: scene.cigarette.get_node("Hand").visible = false)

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
	var drink: Transform3D = scene.beer_drink
	scene.beer.get_node("Hand").visible = true
	var tilted := drink * Transform3D(Basis(Vector3.RIGHT, 0.85), Vector3.ZERO)
	_tween.tween_property(scene.beer, "transform", drink, 0.55).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(scene.beer, "transform", tilted, 0.35)
	_tween.tween_callback(Sound.play.bind("sip"))
	_tween.tween_interval(0.9)
	_tween.tween_property(scene.beer, "transform", drink, 0.3)
	_tween.tween_property(scene.beer, "transform", scene.beer_rest, 0.55).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void: scene.beer.get_node("Hand").visible = false)

func _pc() -> void:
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
	_tween.tween_property(scene.camera, "global_transform", scene.camera_home, 0.9).set_trans(Tween.TRANS_SINE)

func _play(source: String) -> void:
	caption = Data.fmt(Data.game.room.lines.play)
	Sound.play("select")
	_tween.tween_property(scene.camera, "global_transform", scene.camera_zoom, 1.1).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(_screen.set_mode.bind("game"))
	_tween.tween_interval(0.8)
	_tween.tween_property(self, "fade", 1.0, 0.5)
	_tween.tween_callback(func() -> void: play_requested.emit(source))

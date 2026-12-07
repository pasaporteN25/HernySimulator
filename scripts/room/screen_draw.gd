extends Node2D
## Lo que se ve en la pantalla de la compu (256x144): escritorio, navegador o el juego.

const CharSkin := preload("res://scripts/actors/skin.gd")
const SIZE := Vector2(256, 144)
const BLUE := Color("1f3b73")
const YELLOW := Color("ffe066")

var clock_text := "03:17"
var mode := "desktop"
var step := 0  # paso del chiste del navegador
var pc_selected := 0
var time := 0.0
var mode_time := 0.0

func set_mode(new_mode: String) -> void:
	mode = new_mode
	mode_time = 0.0
	step = 0

func tick(delta: float) -> void:
	time += delta
	mode_time += delta
	queue_redraw()

func _draw() -> void:
	match mode:
		"browser":
			_browser()
		"game":
			_game()
		"pc_menu":
			_pc_menu()
		_:
			_desktop()
	_glass()

func _desktop() -> void:
	# Fondo nocturno en bandas de píxeles: también se lee en el monitor lejano.
	draw_rect(Rect2(Vector2.ZERO, SIZE), BLUE)
	for i in 8:
		draw_rect(Rect2(0, i * 16, 256, 8), Color(1, 1, 1, 0.035))
	draw_circle(Vector2(198, 31), 13, Color("a5b9cd"))
	draw_circle(Vector2(203, 26), 11, BLUE)
	for star in [Vector2(96, 16), Vector2(145, 32), Vector2(226, 12), Vector2(117, 47), Vector2(233, 53)]:
		draw_rect(Rect2(star, Vector2(2, 2)), Color("869dba"))
	# Dos planos de edificios mantienen profundidad sin perder contraste en los íconos.
	for i in 7:
		var x := 53 + i * 32
		var h := 24 + (i * 19 % 29)
		draw_rect(Rect2(x, 132 - h, 29, h), Color("1a315b"))
		draw_rect(Rect2(x + 8, 129 - h, 11, 3), Color("1a315b"))
	for i in 10:
		var x := 68 + i * 20
		var h := 15 + (i * 13 % 28)
		draw_rect(Rect2(x, 132 - h, 18, h), Color("172b50"))
		for row in range(2):
			if (i + row) % 3 != 0:
				draw_rect(Rect2(x + 5, 136 - h + row * 7, 3, 3), Color("9a916a"))
	_icon(Vector2(14, 12), "NAVEGADOR", Color("e8b84a"))
	_icon(Vector2(14, 48), Data.game.title.left(11), Color("d8453c"))
	_icon(Vector2(14, 84), "MP3 VIEJOS", Color("7ac6f0"))
	# Puntero pixelado, en una zona vacía que no tapa el reflejo ni los rótulos.
	draw_colored_polygon(PackedVector2Array([Vector2(111, 64), Vector2(111, 78), Vector2(115, 74), Vector2(118, 80), Vector2(120, 79), Vector2(117, 73), Vector2(123, 73)]), Color("101320"))
	draw_colored_polygon(PackedVector2Array([Vector2(112, 66), Vector2(112, 75), Vector2(115, 72), Vector2(120, 72)]), Color("eee9d9"))
	draw_rect(Rect2(0, 132, 256, 12), Color("0e1a38"))
	draw_rect(Rect2(0, 132, 256, 1), Color("6c83a6"))
	draw_rect(Rect2(2, 134, 37, 8), Color("314e7e"))
	for i in 3:
		draw_rect(Rect2(45 + i * 10, 135, 7, 7), Color("7895b7"))
	Txt.draw(self, "INICIO", Vector2(4, 134), Color.WHITE)
	Txt.draw(self, clock_text, Vector2(252, 134), Color.WHITE, 1, 2)

func _icon(at: Vector2, label: String, color: Color) -> void:
	draw_rect(Rect2(at, Vector2(18, 18)), Color("16101e"))
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(16, 16)), color)
	draw_rect(Rect2(at + Vector2(3, 3), Vector2(12, 3)), color.lightened(0.35))
	draw_rect(Rect2(at + Vector2(3, 8), Vector2(8, 6)), color.darkened(0.25))
	Txt.draw(self, label, at + Vector2(9, 22), Color.WHITE, 1, 1)


func _pc_menu() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("17233b"))
	draw_rect(Rect2(0, 0, 256, 18), Color("263b5d"))
	Txt.draw(self, Data.game.room.pc_menu_title, Vector2(128, 5), Color.WHITE, 1, 1)
	var actions: Dictionary = Data.game.room.pc_actions
	var labels := [
		str(actions.sound) % (Data.game.pause.on if Sound.music_on else Data.game.pause.off),
		str(actions.exit),
		str(actions.play) % Data.game.title,
		str(actions.videos),
	]
	for i in labels.size():
		var y := 35 + i * 25
		if i == pc_selected:
			draw_rect(Rect2(10, y - 4, 236, 20), Color("38537a"))
			draw_rect(Rect2(10, y - 4, 236, 20), Color("b4c9dc"), false)
		Txt.draw(self, labels[i], Vector2(128, y), Color.WHITE if i == pc_selected else Color("d5dfed"), 1, 1)

func _browser() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("e9e6df"))
	draw_rect(Rect2(0, 0, 256, 14), Color("2b2438"))
	Txt.draw(self, str(Data.game.room.lines.pc_browser_title), Vector2(6, 3), Color.WHITE)
	draw_rect(Rect2(0, 14, 256, 20), Color("c8c5c0"))
	for x in [219, 229, 239]:
		draw_rect(Rect2(x, 4, 7, 6), Color("746c7c"))
	draw_rect(Rect2(4, 18, 248, 12), Color.WHITE)
	draw_rect(Rect2(4, 18, 248, 12), Color("16101e"), false)
	Txt.draw(self, str(Data.game.room.lines.pc_browser_url), Vector2(8, 21), Color("16101e"), 1, 0, false)
	# Barra lateral y controles decorativos del navegador, lejos de las frases.
	draw_rect(Rect2(249, 36, 4, 80), Color("d0cdc7"))
	draw_rect(Rect2(249, 39, 4, 25), Color("918b8e"))
	draw_rect(Rect2(10, 36, 236, 1), Color("c6c1b8"))
	draw_rect(Rect2(10, 112, 236, 1), Color("c6c1b8"))
	var lines: Array = Data.game.room.lines.pc_steps
	var shown := mini(step, lines.size())
	for i in shown:
		var y := 44 + i * 18
		Txt.draw(self, Data.fmt(lines[i]), Vector2(128, y), Color("b32a2a") if i == 1 else Color("16101e"), 1, 1, false)
	if shown < lines.size():
		var bar := fposmod(mode_time * 80.0, 160.0)
		draw_rect(Rect2(48, 124, 160, 6), Color("bdb8ac"))
		draw_rect(Rect2(48, 124, bar, 6), Color("3c6bd8"))
	# La página empieza a cargar y se llena de anuncios cada vez más rápido.
	var popups: Array = Data.game.room.lines.pc_popups
	var count := clampi(step - lines.size(), 0, popups.size())
	var positions := [Vector2(5, 38), Vector2(145, 46), Vector2(15, 84), Vector2(135, 95), Vector2(68, 42), Vector2(100, 73), Vector2(10, 55), Vector2(80, 94)]
	for i in count:
		_popup(positions[i % positions.size()], str(popups[i]))


func _popup(at: Vector2, text: String) -> void:
	var size := Vector2(108, 39)
	draw_rect(Rect2(at + Vector2(2, 2), size), Color(0.04, 0.03, 0.07, 0.7))
	draw_rect(Rect2(at, size), Color("16101e"))
	draw_rect(Rect2(at + Vector2(1, 1), size - Vector2(2, 2)), Color("f2e6d7"))
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(106, 10)), Color("953343"))
	Txt.draw(self, str(Data.game.room.lines.pc_popup_title), at + Vector2(4, 1), Color.WHITE, 1, 0, false)
	draw_rect(Rect2(at + Vector2(96, 2), Vector2(9, 8)), Color("e6c4bd"))
	Txt.draw(self, "X", at + Vector2(98, 1), Color("401923"), 1, 0, false)
	Txt.draw(self, text, at + Vector2(54, 12), Color("291b2a"), 1, 1, false)
	draw_rect(Rect2(at + Vector2(17, 25), Vector2(74, 11)), Color("16101e"))
	Txt.draw(self, str(Data.game.room.lines.pc_popup_censored), at + Vector2(54, 25), Color.WHITE, 1, 1, false)

func _game() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("16101e"))
	for i in 8:
		draw_rect(Rect2(0, 55 + i * 9, 256, 1), Color("25213b"))
	for i in 12:
		var x := float((i * 43 + 19) % 256)
		var y := float(48 + (i * 29) % 65)
		draw_rect(Rect2(x, y, 2, 2), Color("77799a"))
	var pulse := 1.0 if int(time * 3.0) % 2 == 0 else 0.55
	Txt.draw(self, Data.fmt(Data.game.title), Vector2(128, 14), YELLOW, 3, 1)
	CharSkin.draw(self, Data.game, "hero1", "run", time, 1, Vector2(128, 118), Color.WHITE, 2)
	Txt.draw(self, "CARGANDO...", Vector2(128, 126), Color(1, 1, 1, pulse), 1, 1)


func _glass() -> void:
	# Brillo del vidrio y trama CRT sutil: no necesitan shaders ni texturas nuevas.
	# El reflejo solo aparece en el escritorio para no tapar los diálogos.
	var face := CharSkin.head("hero1")
	if face != null and mode == "desktop":
		# Conservar las proporciones de cada cabeza personalizada.
		var face_size := face.get_size()
		var reflection_size := face_size * (44.0 / maxf(face_size.x, face_size.y))
		draw_texture_rect(face, Rect2(Vector2(224, 97) - reflection_size / 2.0, reflection_size), false, Color(0.78, 0.86, 1.0, 0.14))
	for y in range(0, 132, 4):
		draw_rect(Rect2(0, y, 256, 1), Color(0.0, 0.0, 0.04, 0.045))
	draw_rect(Rect2(2, 2, 1, 127), Color(0.65, 0.8, 1.0, 0.08))
	draw_rect(Rect2(3, 2, 248, 1), Color(0.65, 0.8, 1.0, 0.08))

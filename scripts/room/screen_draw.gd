extends Node2D
## Lo que se ve en la pantalla de la compu (256x144): escritorio, navegador o el juego.

const CharSkin := preload("res://scripts/actors/skin.gd")
const SIZE := Vector2(256, 144)
const BLUE := Color("1f3b73")
const YELLOW := Color("ffe066")

var mode := "desktop"
var step := 0  # paso del chiste del navegador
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
	# Una sola silueta de ciudad con ventanas discretas, detrás de los íconos.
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
	draw_rect(Rect2(0, 132, 256, 12), Color("0e1a38"))
	draw_rect(Rect2(0, 132, 256, 1), Color("6c83a6"))
	draw_rect(Rect2(2, 134, 37, 8), Color("314e7e"))
	for i in 3:
		draw_rect(Rect2(45 + i * 10, 135, 7, 7), Color("7895b7"))
	Txt.draw(self, "INICIO", Vector2(4, 134), Color.WHITE)
	Txt.draw(self, "03:17", Vector2(252, 134), Color.WHITE, 1, 2)

func _icon(at: Vector2, label: String, color: Color) -> void:
	draw_rect(Rect2(at, Vector2(18, 18)), Color("16101e"))
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(16, 16)), color)
	draw_rect(Rect2(at + Vector2(3, 3), Vector2(12, 3)), color.lightened(0.35))
	draw_rect(Rect2(at + Vector2(3, 8), Vector2(8, 6)), color.darkened(0.25))
	Txt.draw(self, label, at + Vector2(9, 22), Color.WHITE, 1, 1)

func _browser() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("e9e6df"))
	draw_rect(Rect2(0, 0, 256, 14), Color("2b2438"))
	Txt.draw(self, "PESTAÑA DE INCÓGNITO", Vector2(6, 3), Color.WHITE)
	draw_rect(Rect2(0, 14, 256, 20), Color("c8c5c0"))
	for x in [219, 229, 239]:
		draw_rect(Rect2(x, 4, 7, 6), Color("746c7c"))
	draw_rect(Rect2(4, 18, 248, 12), Color.WHITE)
	draw_rect(Rect2(4, 18, 248, 12), Color("16101e"), false)
	Txt.draw(self, "WWW.SOLO-POR-TRABAJO.COM.AR", Vector2(8, 21), Color("16101e"), 1, 0, false)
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
		draw_texture_rect(face, Rect2(202, 75, 44, 44), false, Color(0.78, 0.86, 1.0, 0.14))
	for y in range(0, 132, 4):
		draw_rect(Rect2(0, y, 256, 1), Color(0.0, 0.0, 0.04, 0.045))
	draw_rect(Rect2(2, 2, 1, 127), Color(0.65, 0.8, 1.0, 0.08))
	draw_rect(Rect2(3, 2, 248, 1), Color(0.65, 0.8, 1.0, 0.08))

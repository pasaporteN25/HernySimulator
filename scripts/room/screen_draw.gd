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

func _desktop() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), BLUE)
	for i in 8:
		draw_rect(Rect2(0, i * 16, 256, 8), Color(1, 1, 1, 0.04))
	_icon(Vector2(14, 12), "NAVEGADOR", Color("e8b84a"))
	_icon(Vector2(14, 48), Data.game.title.left(11), Color("d8453c"))
	_icon(Vector2(14, 84), "MP3 VIEJOS", Color("7ac6f0"))
	draw_rect(Rect2(0, 132, 256, 12), Color("0e1a38"))
	Txt.draw(self, "INICIO", Vector2(4, 134), Color.WHITE)
	Txt.draw(self, "03:17", Vector2(252, 134), Color.WHITE, 1, 2)

func _icon(at: Vector2, label: String, color: Color) -> void:
	draw_rect(Rect2(at, Vector2(18, 18)), Color("16101e"))
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(16, 16)), color)
	Txt.draw(self, label, at + Vector2(9, 22), Color.WHITE, 1, 1)

func _browser() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("e9e6df"))
	draw_rect(Rect2(0, 0, 256, 14), Color("2b2438"))
	Txt.draw(self, "PESTAÑA DE INCÓGNITO", Vector2(6, 3), Color.WHITE)
	draw_rect(Rect2(4, 18, 248, 12), Color.WHITE)
	draw_rect(Rect2(4, 18, 248, 12), Color("16101e"), false)
	Txt.draw(self, "WWW.SOLO-POR-TRABAJO.COM.AR", Vector2(8, 21), Color("16101e"), 1, 0, false)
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
	var pulse := 1.0 if int(time * 3.0) % 2 == 0 else 0.55
	Txt.draw(self, Data.fmt(Data.game.title), Vector2(128, 14), YELLOW, 3, 1)
	CharSkin.draw(self, Data.game, "hero1", "run", time, 1, Vector2(128, 118), Color.WHITE, 2)
	Txt.draw(self, "CARGANDO...", Vector2(128, 126), Color(1, 1, 1, pulse), 1, 1)

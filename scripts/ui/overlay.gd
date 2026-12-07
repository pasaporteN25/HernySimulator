extends Node2D
## HUD y pantallas completas.

const CharSkin := preload("res://scripts/actors/skin.gd")
const Player := preload("res://scripts/actors/player.gd")
const Leaderboard := preload("res://scripts/core/leaderboard.gd")
const SKY_TEX := preload("res://assets/gen/sky.png")
const SKYLINE_TEX := preload("res://assets/gen/skyline.png")
const STREET_TEX := preload("res://assets/gen/zone1.png")
const INK := Color("16101e")
const YELLOW := Color("ffe066")
const SKY := Color("7ac6f0")
const RED := Color("ff7b6b")

var main: Node2D

func _blink(rate := 2.5) -> bool:
	return int(main.total_time * rate) % 2 == 0

func _draw() -> void:
	match main.state:
		"room":
			_room()
		"title":
			_title()
		"story":
			_story()
		"play":
			_hud()
		"pause":
			_hud()
			_shade(0.6)
			var menu: Dictionary = Data.game.pause
			Txt.draw(self, menu.title, Vector2(192, 18), YELLOW, 3, 1)
			var items := [menu.resume, "%s: %s" % [menu.music, menu.on if Sound.music_on else menu.off], menu.back]
			for i in items.size():
				var chosen: bool = i == main.pause_sel
				Txt.draw(self, items[i], Vector2(192, 58 + i * 14), YELLOW if chosen else Color.WHITE, 1, 1)
				if chosen and _blink(3.0):
					Txt.draw(self, ">", Vector2(192 - Txt.width(items[i]) / 2 - 12, 58 + i * 14), YELLOW)
			_controls(112)
			Txt.draw(self, menu.hint, Vector2(192, 180), Color.WHITE, 1, 1)
		"gameover":
			_hud()
			_shade(0.75)
			Txt.draw(self, "¿SEGUIMOS?", Vector2(192, 50), YELLOW, 3, 1)
			Txt.draw(self, str(ceili(main.CONTINUE_SECONDS - main.state_time)), Vector2(192, 90), Color.WHITE, 5, 1)
			Txt.draw(self, "LA TORTA NO SE RESCATA SOLA", Vector2(192, 148), SKY, 1, 1)
			if _blink():
				Txt.draw(self, "APRETÁ DISPARO PARA CONTINUAR", Vector2(192, 168), Color.WHITE, 1, 1)
		"victory":
			_victory()
		"records":
			_records()
		"record_entry":
			_record_entry()

func _shade(alpha: float) -> void:
	draw_rect(Rect2(0, 0, 384, 216), Color(0.05, 0.02, 0.1, alpha))

func _backdrop(scroll: float) -> void:
	draw_texture(SKY_TEX, Vector2.ZERO)
	var offset := -fmod(roundf(scroll * 0.25), 768.0)
	for i in 2:
		draw_texture(SKYLINE_TEX, Vector2(offset + i * 768.0, 0))

## Encima del cuarto en 3D: lista de acciones, contadores y el comentario de {hero1}.
func _room() -> void:
	var room: Node3D = main.room
	var rows: Array = room.labels()
	draw_rect(Rect2(0, 0, 384, 15), Color(0.05, 0.02, 0.1, 0.7))
	Txt.draw(self, room.header(), Vector2(6, 3), YELLOW)
	var counters: Dictionary = Data.game.room.counters
	var summary := ""
	for id: String in ["smoke", "beer", "pc"]:
		summary += "%s %d   " % [counters[id], room.counts[id]]
	Txt.draw(self, summary.strip_edges(), Vector2(378, 3), SKY, 1, 2)
	var width := 0
	for row: String in rows:
		width = maxi(width, Txt.width(row))
	# Dos opciones visibles; izquierda/derecha mueve el panel entre los bordes.
	var top := 22.0
	var panel_x := 380.0 - float(width + 26) if room.menu_side > 0 else 4.0
	if not room.busy:
		draw_rect(Rect2(panel_x, top - 4, width + 26, 43), Color(0.05, 0.02, 0.1, 0.86))
		draw_rect(Rect2(panel_x, top - 4, width + 26, 43), Color("75637c"), false)
		for row in 2:
			var index: int = posmod(room.selected + row, rows.size())
			if row == 0:
				draw_rect(Rect2(panel_x + 2, top - 1, width + 22, 11), Color(0.36, 0.26, 0.19, 0.8))
			Txt.draw(self, rows[index], Vector2(panel_x + 18, top + row * 13), YELLOW if row == 0 else Color.WHITE)
			if row == 0:
				Txt.draw(self, ">", Vector2(panel_x + 6, top), YELLOW)
		Txt.draw(self, Data.game.room.menu_hint, Vector2(panel_x + 6, top + 27), SKY)
	draw_rect(Rect2(0, 200, 384, 16), Color(0.05, 0.02, 0.1, 0.78))
	Txt.draw(self, room.caption, Vector2(192, 204), Color.WHITE, 1, 1)
	if room.fade > 0.0:
		draw_rect(Rect2(0, 0, 384, 216), Color(0, 0, 0, room.fade))

func _records() -> void:
	_shade(0.87)
	var labels: Dictionary = Data.game.records
	Txt.draw(self, labels.title, Vector2(192, 20), YELLOW, 2, 1)
	if main.leaderboard.entries.is_empty():
		Txt.draw(self, labels.empty, Vector2(192, 88), Color.WHITE, 1, 1)
	else:
		for i in main.leaderboard.entries.size():
			var entry: Dictionary = main.leaderboard.entries[i]
			var y: int = 60 + i * 19
			Txt.draw(self, "%d." % (i + 1), Vector2(74, y), YELLOW)
			Txt.draw(self, str(entry.name), Vector2(100, y), Color.WHITE)
			Txt.draw(self, "%06d" % int(entry.score), Vector2(310, y), SKY, 1, 2)
	Txt.draw(self, labels.back, Vector2(192, 192), Color.WHITE, 1, 1)


func _record_entry() -> void:
	_backdrop(0.0)
	_shade(0.85)
	var labels: Dictionary = Data.game.records
	Txt.draw(self, labels.entry_title, Vector2(192, 20), YELLOW, 2, 1)
	var slot: int = main.record_pending[0]
	Txt.draw(self, str(labels.entry_prompt) % [slot + 1, int(main.session.players[slot].score)], Vector2(192, 54), SKY, 1, 1)
	for i in 10:
		var x := 111 + i * 17
		var selected: bool = i == main.record_cursor
		var letter: int = main.record_letters[i]
		var glyph: String = "_" if letter < 0 else Leaderboard.ALPHABET[letter]
		Txt.draw(self, glyph, Vector2(x, 93), YELLOW if selected else Color.WHITE, 2)
		if selected:
			draw_rect(Rect2(x - 1, 114, 13, 2), SKY)
	Txt.draw(self, labels.entry_hint, Vector2(192, 146), Color.WHITE, 1, 1)
	Txt.draw(self, labels.entry_save, Vector2(192, 166), Color.WHITE, 1, 1)
	if main.record_error:
		Txt.draw(self, labels.entry_error, Vector2(192, 186), RED, 1, 1)


func _title() -> void:
	var scroll := pingpong(main.total_time * 18.0, 1300.0)
	_backdrop(scroll)
	draw_texture(STREET_TEX, Vector2(-roundf(scroll), 0))
	_shade(0.45)
	var bob := roundf(sin(main.total_time * 2.0) * 2.0)
	Txt.draw(self, Data.fmt(Data.game.title), Vector2(192, 14 + bob), YELLOW, 4, 1)
	Txt.draw(self, Data.fmt(Data.game.subtitle), Vector2(192, 54), RED, 2, 1)
	CharSkin.draw(self, Data.game, "hero1", "run", main.total_time, 1, Vector2(42, 132), Color.WHITE, 2)
	CharSkin.draw(self, Data.game, "hero2", "run", main.total_time + 0.2, -1, Vector2(342, 132), Color.WHITE, 2)
	var items := [Data.game.records.start, Data.game.records.menu]
	for i in items.size():
		var chosen: bool = i == main.title_sel
		Txt.draw(self, items[i], Vector2(192, 98 + i * 13), YELLOW if chosen else Color.WHITE, 1, 1)
		if chosen:
			Txt.draw(self, ">", Vector2(128, 98 + i * 13), YELLOW)
	_controls(140)

func _controls(y: float) -> void:
	draw_rect(Rect2(34, y - 5, 316, 60), Color(0.05, 0.02, 0.1, 0.82))
	var rows := [["", "MOVER", "DISPARO", "SALTO", "GRANADA"],
		["TECLADO 1", "W A S D", "J", "K", "L"],
		["TECLADO 2", "FLECHAS", "Z / ,", "X / .", "C / -"],
		["JOYSTICK", "PALANCA", "X", "A", "B"]]
	var columns := [44, 122, 196, 250, 300]
	for r in rows.size():
		for c in columns.size():
			Txt.draw(self, rows[r][c].to_upper(), Vector2(columns[c], y + r * 13), SKY if r == 0 or c == 0 else Color.WHITE)

func story_duration() -> float:
	var chars := 0
	for line: String in Data.game.story:
		chars += Data.fmt(line).length()
	return chars / 38.0

func _story() -> void:
	_backdrop(0.0)
	_shade(0.7)
	var budget := int(main.state_time * 38.0)
	var y := 16.0
	for paragraph: String in Data.game.story:
		for line in Txt.wrap(Data.fmt(paragraph), 330):
			Txt.draw(self, line.left(maxi(budget, 0)), Vector2(27, y), Color.WHITE)
			budget -= line.length() + 1
			y += Txt.LINE
		y += 7
	CharSkin.draw(self, Data.game, "boss_final", "idle", main.total_time, -1, Vector2(328, 162), Color.WHITE, 2)
	for i in 2:
		var x := 52.0 + i * 100.0
		var color := SKY if i == 0 else RED
		if i < main.session.players.size():
			CharSkin.draw(self, Data.game, "hero%d" % (i + 1), "idle", main.total_time, 1, Vector2(x, 162), Color.WHITE, 2)
			Txt.draw(self, Data.char_name("hero%d" % (i + 1)), Vector2(x, 166), color, 1, 1)
			Txt.draw(self, Controls.label(main.session.players[i].source), Vector2(x, 178), Color.WHITE, 1, 1)
		elif _blink(1.5):
			Txt.draw(self, "J%d: APRETÁ" % (i + 1), Vector2(x, 130), color, 1, 1)
			Txt.draw(self, "DISPARO", Vector2(x, 142), color, 1, 1)
	if main.state_time > story_duration() and _blink():
		Txt.draw(self, "J1: DISPARO PARA EMPEZAR", Vector2(192, 198), YELLOW, 1, 1)

func _hud() -> void:
	var world: Node2D = main.world
	if world == null:
		return
	for i in 2:
		var left := i == 0
		var x := 5.0 if left else 379.0
		var align := 0 if left else 2
		var color := SKY if left else RED
		if i >= world.players.size():
			if _blink(1.2):
				Txt.draw(self, "J2: APRETÁ DISPARO", Vector2(x, 4), color, 1, align)
			continue
		var p: Variant = world.players[i]
		Txt.draw(self, Data.char_name(p.char_id), Vector2(x, 4), color, 1, align)
		if p.out:
			Txt.draw(self, "SIN VIDAS", Vector2(x, 15), Color.WHITE, 1, align)
			if world.players.size() > 1 and _blink():
				Txt.draw(self, "DISPARO: PEDIR VIDA", Vector2(x, 26), YELLOW, 1, align)
			continue
		Txt.draw(self, "♥".repeat(maxi(p.hp, 0)) + "  VIDAS %d" % p.lives, Vector2(x, 15), Color("ff5a6e") if p.hp < 2 else Color.WHITE, 1, align)
		var weapon: String = Player.WEAPONS[p.weapon].label
		if p.weapon != "pistola":
			weapon += " %d" % p.ammo
		Txt.draw(self, "%s  G %d" % [weapon, p.grenades], Vector2(x, 26), YELLOW, 1, align)
		Txt.draw(self, "%06d" % p.record.score, Vector2(x, 37), Color.WHITE, 1, align)
	var boss: Variant = world.boss
	if boss != null:
		Txt.draw(self, boss.title(), Vector2(192, 193), Color.WHITE, 1, 1)
		draw_rect(Rect2(91, 204, 202, 8), INK)
		draw_rect(Rect2(92, 205, 200, 6), Color("4a2a3a"))
		draw_rect(Rect2(92, 205, roundf(200.0 * boss.hp / boss.max_hp), 6), Color("ff5a4a"))
	if world.banner_time > 0.0:
		var y := 58.0
		for line in Txt.wrap(world.banner, 180, 2):
			Txt.draw(self, line, Vector2(192, y), YELLOW, 2, 1)
			y += 22
		for line in Txt.wrap(world.banner_sub, 300):
			Txt.draw(self, line, Vector2(192, y + 2), Color.WHITE, 1, 1)
			y += Txt.LINE
	if world.go_time > 0.0 and world.encounter.is_empty() and _blink(4.0):
		Txt.draw(self, "DALE →", Vector2(376, 70), YELLOW, 2, 2)

func _victory() -> void:
	var t: float = main.state_time
	var clock: float = main.total_time
	_backdrop(clock * 20.0)
	_shade(0.5)
	draw_rect(Rect2(0, 168, 384, 48), Color("5a3d4e"))
	draw_rect(Rect2(0, 168, 384, 3), Color("8a6444"))
	# Guirnaldas pixeladas en los extremos, lejos del título y las estadísticas.
	for side in [0, 1]:
		var start_x := 5 if side == 0 else 335
		draw_line(Vector2(start_x, 100), Vector2(start_x + 44, 108), Color("211a33"), 1.0)
		for bulb in 5:
			var bx: int = start_x + bulb * 11
			var by: int = 101 + bulb * 2
			var glow := 0.65 if int(clock * 2.0 + bulb + side) % 2 == 0 else 1.0
			var bulb_color: Color = [RED, YELLOW, SKY, Color("9af07a"), RED][bulb]
			draw_rect(Rect2(bx, by, 3, 3), bulb_color * Color(glow, glow, glow))
	# Luces suaves detrás de los personajes, con bandas de píxeles sobre el piso.
	draw_colored_polygon(PackedVector2Array([Vector2(48, 0), Vector2(81, 0), Vector2(153, 168), Vector2(80, 168)]), Color(1.0, 0.79, 0.49, 0.08))
	draw_colored_polygon(PackedVector2Array([Vector2(299, 0), Vector2(330, 0), Vector2(307, 168), Vector2(230, 168)]), Color(0.49, 0.70, 1.0, 0.07))
	for i in 12:
		draw_rect(Rect2(i * 34, 178 + (i % 2) * 18, 18, 1), Color("704f5b"))
	_party_confetti(clock)
	var guests := ["friend1", "friend2", "friend3", "friend4", "friend5", "boss_final", "boss_bus", "npc1", "npc2"]
	for i in guests.size():
		var x := 20.0 + i * 43.0
		var hop := roundf(maxf(sin(clock * 6.0 + i * 1.7), 0.0) * 5.0)
		draw_rect(Rect2(x - 10, 159, 20, 2), Color(0.06, 0.04, 0.09, 0.4))
		CharSkin.draw(self, Data.game, guests[i], "idle", clock + i, 1 if x < 192 else -1, Vector2(x, 160 - hop))
	# Mesa baja y sombra ubican la torta sobre el piso.
	draw_rect(Rect2(153, 195, 78, 4), Color(0.06, 0.04, 0.09, 0.45))
	_cake(Vector2(192, 196))
	# La sombra fija da apoyo al recorte incluso cuando cambia de postura.
	draw_rect(Rect2(102, 203, 36, 3), Color(0.06, 0.04, 0.09, 0.45))
	if not CharSkin.dance(self, "hero1", clock, 1, Vector2(120, 204), Color.WHITE, 2):
		CharSkin.draw(self, Data.game, "hero1", "jump" if _blink(2.0) else "idle", clock, 1, Vector2(120, 204), Color.WHITE, 2)
	if main.session.players.size() > 1:
		draw_rect(Rect2(246, 203, 36, 3), Color(0.06, 0.04, 0.09, 0.45))
		var partner_hop := roundf(maxf(sin(clock * 4.0), 0.0) * 3.0)
		CharSkin.draw(self, Data.game, "hero2", "idle", clock, -1, Vector2(264, 204 - partner_hop), Color.WHITE, 2)
	var title := Data.fmt(Data.game.party.headline)
	var scale := 3 if Txt.width(title, 3) <= 374 else 2
	var y := 6.0
	for line in Txt.wrap(title, 374, scale):
		Txt.draw(self, line, Vector2(192, y), YELLOW if _blink(3.0) else Color("ff9a6b"), scale, 1)
		y += 10 * scale
	var messages: Array = Data.game.party.messages
	y += 4
	for line in Txt.wrap(Data.fmt(messages[int(t / 4.0) % messages.size()]), 340):
		Txt.draw(self, line, Vector2(192, y), Color.WHITE, 1, 1)
		y += Txt.LINE
	if t > 5.0:
		var s: Dictionary = main.session
		y += 8
		Txt.draw(self, "TIEMPO %d:%02d   BAJAS %d   INVITADOS %d/%d" % [int(s.time) / 60, int(s.time) % 60,
			s.kills, s.rescued.size(), Data.level.hostages.size()], Vector2(192, y), SKY, 1, 1)
		for i in s.players.size():
			Txt.draw(self, "%s: %06d" % [Data.char_name("hero%d" % (i + 1)), s.players[i].score],
				Vector2(192, y + 12 + i * 11), SKY if i == 0 else RED, 1, 1)
	if t > 10.0 and _blink(1.5):
		Txt.draw(self, "DISPARO PARA VOLVER AL INICIO", Vector2(192, 206), Color.WHITE, 1, 1)

func _party_confetti(clock: float) -> void:
	# Detrás de los invitados y los textos, para que el festejo no los tape.
	var colors := [YELLOW, SKY, RED, Color("9af07a"), Color("d8a0ff")]
	for i in 90:
		var x := fmod(i * 67.0 + sin(clock * 2.0 + i) * 12.0, 384.0)
		var fall := fmod(i * 41.0 + clock * (22.0 + i % 5 * 9.0), 230.0) - 8.0
		draw_rect(Rect2(roundf(x), roundf(fall), 2, 2 + i % 2), colors[i % colors.size()])

func _cake(at: Vector2) -> void:
	# Plato con borde oscuro, reflejo y apoyo de metal.
	draw_rect(Rect2(at + Vector2(-35, -3), Vector2(70, 7)), INK)
	draw_rect(Rect2(at + Vector2(-34, -2), Vector2(68, 5)), Color("b7aeb0"))
	draw_rect(Rect2(at + Vector2(-32, -2), Vector2(64, 2)), Color("f4ead2"))
	for tier in [[28.0, -20.0, Color("e8a0b0")], [18.0, -34.0, Color("f4ead2")]]:
		draw_rect(Rect2(at + Vector2(-tier[0] - 1, tier[1] - 1), Vector2(tier[0] * 2 + 2, 20)), INK)
		draw_rect(Rect2(at + Vector2(-tier[0], tier[1]), Vector2(tier[0] * 2, 18)), tier[2])
		# Sombra lateral y detalle de relleno en cada piso.
		draw_rect(Rect2(at + Vector2(tier[0] - 3, tier[1] + 3), Vector2(3, 14)), Color(0.28, 0.12, 0.2, 0.22))
		draw_rect(Rect2(at + Vector2(-tier[0], tier[1] + 12), Vector2(tier[0] * 2, 2)), Color(0.55, 0.24, 0.27, 0.35))
		for i in int(tier[0] / 4.0):
			draw_rect(Rect2(at + Vector2(-tier[0] + i * 8, tier[1]), Vector2(5, 4 + i % 3 * 2)), Color("8a4a32"))
	for i in 5:
		var x := -12.0 + i * 6.0
		draw_rect(Rect2(at + Vector2(x, -42), Vector2(2, 8)), SKY)
		var flicker := int(main.total_time * 9.0 + i) % 2
		draw_rect(Rect2(at + Vector2(x - 1, -44 - flicker), Vector2(4, 3)), Color("ff9a55"))
		draw_rect(Rect2(at + Vector2(x, -46 - flicker), Vector2(2, 4)), YELLOW)

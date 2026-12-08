extends "res://scripts/actors/boss.gd"
## El tanque de Jony: morteros de chorizo, brasas rodantes, lluvia y secuaces.

var taunt_time := 7.0
var taunt_index := 0

func _ready() -> void:
	size = Vector2(96, 58)

func home() -> float:
	return world.cam_x + 318.0

func behave(delta: float) -> void:
	var haste := 0.7 if enraged() else 1.0
	if state != "enter" and state != "taunt":
		taunt_time -= delta
	match state:
		"enter":
			pos.x = move_toward(pos.x, home(), 70.0 * delta)
			if timer <= 0.0:
				next("idle", 1.0)
		"idle":
			pos.x = move_toward(pos.x, home(), 50.0 * delta)
			if timer <= 0.0:
				var taunts: Array = Data.game.boss_lines.grill.get("taunts", [])
				if taunt_time <= 0.0 and taunt_index < taunts.size():
					bubble = Data.fmt(str(taunts[taunt_index]))
					taunt_index += 1
					taunt_time = 11.0
					next("taunt", 3.0)
					return
				var options := ["mortar", "embers", "advance"]
				if world.enemies.size() < 2:
					options.append("spawn")
				if enraged():
					options.append("rain")
				var attack := pick(options)
				next(attack, {"mortar": 2.2, "embers": 2.8, "advance": 3.0, "spawn": 1.0, "rain": 2.8}[attack])
		"taunt":
			# Jony se asoma por la escotilla y deja un respiro para leer el globo.
			pos.x = move_toward(pos.x, home(), 25.0 * delta)
			if timer <= 0.0:
				bubble = ""
				next("idle", 0.7)
		"mortar":
			if step < 3 and timer < 1.8 - step * 0.45 * haste:
				var target: Variant = world.random_player()
				if target != null:
					world.lob(pos + Vector2(-22, -50), Vector2(target.pos.x + (step - 1) * 18.0, target.pos.y - 3.0), 1.15, "chorizo")
					Sound.play("shotgun", 0.6)
				step += 1
			if timer <= 0.0:
				next("idle", 1.1 * haste)
		"embers":
			if step < 3 and timer < 2.2 - step * 0.85:
				world.enemy_shot(Vector2(pos.x - 52, 178), Vector2(-115.0 if enraged() else -92.0, 0), "brasa")
				Sound.play("rocket", 0.6)
				step += 1
			if timer <= 0.0:
				next("idle", 1.0 * haste)
		"advance":
			pos.x = move_toward(pos.x, world.cam_x + 232.0 if timer > 1.3 else home(), 75.0 * delta)
			if step < 4 and timer < 2.5 - step * 0.55:
				world.enemy_shot(pos + Vector2(-50, -27), Vector2(-100, 0), "enemy")
				Sound.play("shoot", 0.5)
				step += 1
			if timer <= 0.0:
				next("idle", 1.0 * haste)
		"rain":
			if step < 7 and timer < 2.6 - step * 0.28:
				var x: float = world.cam_x + 24.0 + fmod(step * 97.0 + shots, 220.0)
				var target: Variant = world.random_player()
				if step % 3 == 0 and target != null:
					x = target.pos.x
				world.lob(Vector2(x, -20), Vector2(x, 181), 1.0, "chorizo")
				step += 1
			if timer <= 0.0:
				shots = randi() % 100
				next("idle", 1.2)
		"spawn":
			if step == 0:
				step = 1
				Sound.play("warning")
				world.spawn_enemy("grunt", Vector2(world.cam_x - 16.0, 184))
				world.spawn_enemy("runner", Vector2(world.cam_x + 220.0, -10))
			if timer <= 0.0:
				next("idle", 2.0 * haste)

func _draw() -> void:
	var ink := Color("16101e")
	var shake := Vector2(randf_range(-2, 2), 0) if dying else Vector2.ZERO
	var armor := Color("50634a") * tint()
	draw_set_transform(shake)
	# Orugas anchas, rodillos y eslabones claramente visibles.
	draw_rect(Rect2(-58, -23, 116, 21), ink)
	draw_rect(Rect2(-55, -21, 110, 17), Color("252b2c"))
	draw_rect(Rect2(-53, -19, 106, 13), Color("555a50"))
	for i in 8:
		var wheel := Vector2(-45 + i * 13, -12)
		draw_circle(wheel, 6.0, ink)
		draw_circle(wheel, 4.4, Color("a0a18c"))
		draw_circle(wheel, 1.5, Color("444943"))
	for x in range(-51, 52, 10):
		draw_line(Vector2(x, -20), Vector2(x + 4, -18), Color("bec0a8"), 1.0)
		draw_line(Vector2(x + 3, -4), Vector2(x + 8, -6), Color("bec0a8"), 1.0)
	# Casco bajo de acero con blindaje inclinado y faldones laterales.
	draw_colored_polygon(PackedVector2Array([Vector2(-54, -31), Vector2(-42, -43),
		Vector2(41, -43), Vector2(54, -34), Vector2(50, -19), Vector2(-53, -19)]), ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-50, -31), Vector2(-39, -40),
		Vector2(39, -40), Vector2(49, -33), Vector2(46, -22), Vector2(-49, -22)]), armor)
	draw_line(Vector2(-46, -30), Vector2(-37, -38), Color("a6b08a"), 2.0)
	# El torso queda detrás de la torreta: Jony sale por la escotilla, no va parado arriba.
	var driver_y := -51.0 + (sin(anim_t * 4.0) * 1.2 if state == "taunt" else 0.0)
	CharSkin.draw(self, Data.game, "boss_final", "idle", anim_t, -1, shake + Vector2(3, driver_y))
	draw_set_transform(shake)
	# Cañón largo y grueso apuntando a los jugadores, con freno de boca.
	draw_rect(Rect2(-79, -54, 43, 10), ink)
	draw_rect(Rect2(-77, -52, 40, 6), Color("899078"))
	draw_rect(Rect2(-81, -56, 8, 14), ink)
	draw_rect(Rect2(-79, -54, 4, 10), Color("c2c4a8"))
	# Torreta moldeada, escotilla y periscopio.
	draw_colored_polygon(PackedVector2Array([Vector2(-46, -61), Vector2(-34, -71),
		Vector2(16, -71), Vector2(29, -64), Vector2(28, -44), Vector2(-45, -44)]), ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-43, -59), Vector2(-32, -68),
		Vector2(14, -68), Vector2(25, -62), Vector2(24, -47), Vector2(-42, -47)]), armor.lightened(0.08))
	draw_rect(Rect2(13, -70, 7, 6), ink)
	draw_rect(Rect2(15, -69, 3, 3), Color("c2c4a8"))
	draw_line(Vector2(-18, -67), Vector2(8, -67), Color("a6b08a"), 1.0)
	# Identificación pintada y remaches del blindaje.
	Txt.draw(self, "JONY", Vector2(2, -33), Color("e1dfc3"), 1, 1)
	for rivet in [Vector2(-42, -26), Vector2(39, -27), Vector2(-31, -38), Vector2(31, -36)]:
		draw_circle(rivet, 1.2, Color("d0cfaf"))
	# Los brazos quedan por encima del blindaje y agarran los dos mandos.
	draw_line(Vector2(-4, -68), Vector2(-15, -58), ink, 6.0)
	draw_line(Vector2(-4, -68), Vector2(-15, -58), Color("22202a"), 3.0)
	draw_line(Vector2(9, -68), Vector2(18, -58), ink, 6.0)
	draw_line(Vector2(9, -68), Vector2(18, -58), Color("22202a"), 3.0)
	draw_rect(Rect2(-19, -63, 3, 9), ink)
	draw_rect(Rect2(-18, -62, 1, 7), Color("b2b4ac"))
	draw_rect(Rect2(17, -63, 3, 9), ink)
	draw_rect(Rect2(18, -62, 1, 7), Color("b2b4ac"))
	draw_circle(Vector2(-15, -58), 3.0, Color("e6b18a"))
	draw_circle(Vector2(18, -58), 3.0, Color("e6b18a"))
	draw_line(Vector2(-15, -58), Vector2(-17, -60), Color("b77e64"), 1.0)
	draw_line(Vector2(18, -58), Vector2(17, -60), Color("b77e64"), 1.0)
	draw_set_transform(Vector2.ZERO)

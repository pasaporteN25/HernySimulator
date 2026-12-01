extends "res://scripts/actors/boss.gd"
## El colectivo: tira ladrillos, boletos (saltar/agacharse), embiste y baja pasajeros.

func _ready() -> void:
	size = Vector2(130, 60)

func home() -> float:
	return world.cam_x + 306.0

func behave(delta: float) -> void:
	var haste := 0.72 if enraged() else 1.0
	match state:
		"enter":
			pos.x = move_toward(pos.x, home(), 110.0 * delta)
			if timer <= 0.0:
				next("idle", 1.0)
		"idle":
			pos.x = move_toward(pos.x, home(), 60.0 * delta)
			if timer <= 0.0:
				var options := ["throw", "tickets", "charge"]
				if world.enemies.size() < 2:
					options.append("spawn")
				var attack := pick(options)
				next(attack, {"throw": 1.9, "tickets": 3.4, "charge": 1.1, "spawn": 1.2}[attack])
				if attack == "charge":
					Sound.play("honk")
					world.effect("word", pos + Vector2(-30, -82), "¡¡BIP BIP!!")
		"throw":
			if step < 3 and timer < 1.4 - step * 0.35 * haste:
				var target: Variant = world.random_player()
				if target != null:
					world.lob(pos + Vector2(-40 + step * 30, -48), target.pos + Vector2(randf_range(-14, 14), -6), 1.05, "brick")
					Sound.play("throw", 0.7)
				step += 1
			if timer <= 0.0:
				next("idle", 1.2 * haste)
		"tickets":
			if step < 4 and timer < 2.9 - step * 0.75:
				var low := randf() < 0.5
				world.enemy_shot(Vector2(pos.x - 68, 184.0 - (7.0 if low else 27.0)), Vector2(-100.0 if not enraged() else -125.0, 0), "ticket")
				Sound.play("blip", 0.6)
				step += 1
			if timer <= 0.0:
				next("idle", 1.0 * haste)
		"charge":
			if timer <= 0.0:
				next("rush", 1.4)
		"rush":
			pos.x = move_toward(pos.x, world.cam_x + 178.0, (210.0 if enraged() else 170.0) * delta)
			if timer <= 0.0:
				next("back", 1.6)
		"back":
			pos.x = move_toward(pos.x, home(), 80.0 * delta)
			if timer <= 0.0:
				next("idle", 0.8 * haste)
		"spawn":
			if step == 0 and timer < 0.7:
				step = 1
				world.spawn_enemy("grunt", Vector2(pos.x - 70, 170))
				world.spawn_enemy("runner" if enraged() else "grunt", Vector2(pos.x - 52, 140))
			if timer <= 0.0:
				next("idle", 1.6 * haste)

func _draw() -> void:
	var ink := Color("16101e")
	var shake := Vector2(randf_range(-1.5, 1.5), randf_range(-1, 1)) if state == "charge" or dying else Vector2.ZERO
	# Pintura de la 549 (Lomas de Zamora): azul marino con franjas blanca-roja-blanca en diagonal.
	var body := Color("1d2b5e") * tint()
	draw_set_transform(shake)
	draw_rect(Rect2(-66, -63, 132, 56), ink)
	draw_rect(Rect2(-65, -62, 130, 54), body)
	draw_rect(Rect2(-65, -62, 130, 8), Color("2c3f86") * tint())
	draw_rect(Rect2(-65, -26, 130, 3), Color("f4f4f4") * tint())
	draw_rect(Rect2(-65, -20, 130, 12), body.darkened(0.3))
	for i in 4:
		var x := -38.0 + i * 25.0
		draw_rect(Rect2(x, -52, 21, 21), ink)
		draw_rect(Rect2(x + 1, -51, 19, 19), Color("7fa8c8"))
		if i % 2 == 1:
			draw_circle(Vector2(x + 10, -38), 6.0, Color("3c4a63"))
	for sx in [-60.0, 44.0]:
		for k in 3:
			var stripe := Color("d8352f") if k == 1 else Color("f4f4f4")
			var x0: float = sx + k * 3.0
			draw_colored_polygon(PackedVector2Array([Vector2(x0, -30), Vector2(x0 + 3, -30), Vector2(x0 - 5, -8), Vector2(x0 - 8, -8)]), stripe * tint())
	# chofer en el parabrisas
	draw_rect(Rect2(-63, -53, 22, 26), ink)
	draw_rect(Rect2(-62, -52, 20, 24), Color("a8d0e8"))
	var face := CharSkin.head(Data.game.boss_lines.bus.get("face", "boss_bus"))
	draw_set_transform(shake + Vector2(-52, -40), 0.0, Vector2(-1, 1))
	draw_texture(face, -(face.get_size() / 2.0).floor())
	draw_set_transform(shake)
	# cartel de destino
	draw_rect(Rect2(-58, -62, 104, 8), Color("0d0d12"))
	Txt.draw(self, Data.game.boss_lines.bus.get("sign", "549 UNIVERSIDAD"), Vector2(-6, -62), Color("ff8a2a"), 1, 1, false)
	draw_rect(Rect2(-67, -22, 6, 8), Color("fff6b0") if int(anim_t * 6.0) % 2 == 0 or state == "rush" else Color("c9b27a"))
	draw_rect(Rect2(-70, -10, 14, 6), Color("55586a"))
	for wx in [-40.0, 42.0]:
		draw_circle(Vector2(wx, -9), 11.0, ink)
		draw_circle(Vector2(wx, -9), 5.0, Color("8f93a6"))
		draw_rect(Rect2(Vector2(wx, -9) + Vector2.from_angle(pos.x * 0.12) * 3.0 - Vector2(1, 1), Vector2(2, 2)), ink)
	if enraged():
		for i in 3:
			var k := fmod(anim_t * 1.5 + i * 0.33, 1.0)
			draw_circle(Vector2(45 + k * 14, -66 - k * 30), 4.0 + k * 6.0, Color(0.25, 0.22, 0.28, 0.8 - k * 0.8))
	draw_set_transform(Vector2.ZERO)

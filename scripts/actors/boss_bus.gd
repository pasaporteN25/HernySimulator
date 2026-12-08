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
					world.lob(pos + Vector2(-40 + step * 30, -48), target.pos + Vector2(randf_range(-14, 14), -6), 1.05, "molotov")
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
	var shade := tint()
	var shake := Vector2(randf_range(-1.5, 1.5), randf_range(-1, 1)) if state == "charge" or dying else Vector2.ZERO
	var navy := Color("1d2b5e") * shade
	var blue := Color("344b8a") * shade
	var silver := Color("aab3bc") * shade
	var glass := Color("7298b5") * shade
	var glass_light := Color("b8d8e4") * shade
	draw_set_transform(shake)

	# Silueta escalonada, techo curvo y zócalo oscuro: el vehículo sigue entrando
	# en la misma caja de daño, sin cambiar velocidades ni ataques.
	draw_rect(Rect2(-64, -66, 126, 3), ink)
	draw_rect(Rect2(-66, -63, 132, 56), ink)
	draw_rect(Rect2(-63, -65, 124, 3), blue)
	draw_rect(Rect2(-65, -62, 130, 54), navy)
	draw_rect(Rect2(-65, -62, 130, 8), blue)
	draw_rect(Rect2(-64, -54, 128, 1), Color("526aa0") * shade)
	draw_rect(Rect2(-65, -19, 130, 11), Color("141e41") * shade)
	draw_rect(Rect2(-64, -12, 128, 2), Color("283758") * shade)

	# Cuatro ventanillas con marcos, división, asientos y reflejos pixelados.
	for i in 4:
		var x := -38.0 + i * 25.0
		draw_rect(Rect2(x, -52, 21, 21), ink)
		draw_rect(Rect2(x + 1, -51, 19, 19), glass)
		draw_rect(Rect2(x + 1, -36, 19, 4), Color("52667c") * shade)
		draw_rect(Rect2(x + 10, -51, 1, 19), Color("34495e") * shade)
		if i % 2 == 1:
			draw_circle(Vector2(x + 6, -39), 4.0, Color("3c4a63") * shade)
			draw_rect(Rect2(x + 2, -36, 9, 4), Color("3c4a63") * shade)
		draw_rect(Rect2(x + 2, -50, 2, 8), glass_light)
		draw_rect(Rect2(x + 5, -50, 7, 1), glass_light)
		draw_rect(Rect2(x + 16, -46, 2, 7), Color("9bbdd0") * shade)

	# Franja lateral continua y las tres bandas diagonales blanca-roja-blanca.
	draw_rect(Rect2(-65, -29, 130, 2), Color("f0eee5") * shade)
	draw_rect(Rect2(-65, -27, 130, 2), Color("b82f33") * shade)
	draw_rect(Rect2(-65, -25, 130, 2), Color("f0eee5") * shade)
	# El primer motivo queda entre las ruedas: antes quedaba tapado por el
	# guardabarros y la pintura se leía como una sola línea horizontal.
	for sx in [-18.0, 54.0]:
		for k in 3:
			var stripe := Color("cb3433") if k == 1 else Color("f0eee5")
			var x0: float = sx + k * 4.0
			draw_colored_polygon(PackedVector2Array([Vector2(x0, -23), Vector2(x0 + 4, -23), Vector2(x0 - 4, -9), Vector2(x0 - 8, -9)]), stripe * shade)

	# Puerta de dos hojas, con escalón; la abertura acompaña la aparición de pasajeros.
	var door_open := state == "spawn" and timer < 0.9
	draw_rect(Rect2(10, -53, 23, 42), ink)
	draw_rect(Rect2(11, -52, 21, 40), Color("1c2946") * shade)
	if not door_open:
		for dx in [12, 22]:
			draw_rect(Rect2(dx, -51, 9, 18), glass)
			draw_rect(Rect2(dx + 1, -50, 1, 7), glass_light)
			draw_rect(Rect2(dx, -30, 9, 17), navy)
			draw_rect(Rect2(dx, -29, 9, 2), Color("f0eee5") * shade)
			draw_rect(Rect2(dx, -27, 9, 2), Color("cb3433") * shade)
			draw_rect(Rect2(dx, -25, 9, 2), Color("f0eee5") * shade)
		draw_rect(Rect2(20, -30, 1, 6), silver)
		draw_rect(Rect2(23, -30, 1, 6), silver)
	else:
		draw_rect(Rect2(13, -48, 17, 31), Color("101725") * shade)
		draw_rect(Rect2(15, -21, 13, 2), silver)
		draw_rect(Rect2(12, -15, 19, 2), silver)
	draw_rect(Rect2(9, -12, 25, 2), silver)

	# Chofer en el parabrisas; conserva la cara existente y sus proporciones.
	draw_rect(Rect2(-63, -53, 22, 26), ink)
	draw_rect(Rect2(-62, -52, 20, 24), Color("a8d0e8") * shade)
	var face := CharSkin.head(Data.game.boss_lines.bus.get("face", "boss_bus"))
	draw_set_transform(shake + Vector2(-52, -40), 0.0, Vector2(-1, 1))
	draw_texture(face, -(face.get_size() / 2.0).floor(), shade)
	draw_set_transform(shake)
	draw_rect(Rect2(-62, -52, 2, 11), glass_light)
	draw_line(Vector2(-61, -29), Vector2(-47, -34), ink, 1.0)
	draw_line(Vector2(-66, -49), Vector2(-69, -47), ink, 1.0)
	draw_rect(Rect2(-71, -50, 3, 7), ink)

	# Cartel y número provienen de los datos existentes, no de texto duplicado.
	var sign: String = Data.game.boss_lines.bus.get("sign", "")
	draw_rect(Rect2(-58, -62, 104, 8), Color("0d0d12"))
	Txt.draw(self, sign, Vector2(-6, -62), Color("ff8a2a") * shade, 1, 1, false)
	var route := sign.get_slice(" ", 0)
	# Evitar que un número de línea personalizado más largo desborde la placa.
	if route != "" and Txt.width(route) <= 18:
		draw_rect(Rect2(-61, -27, 20, 9), Color("eee9d9") * shade)
		Txt.draw(self, route, Vector2(-51, -27), Color("23335d") * shade, 1, 1, false)

	# Rejilla, luces, paragolpes y tapacubos con tornillos que giran con la marcha.
	draw_rect(Rect2(-65, -18, 15, 7), Color("111a38") * shade)
	for y in [-17, -15, -13]:
		draw_rect(Rect2(-64, y, 12, 1), Color("8090a1") * shade)
	draw_rect(Rect2(-67, -22, 5, 7), Color("fff6b0") if int(anim_t * 6.0) % 2 == 0 or state == "rush" else Color("c9b27a"))
	draw_rect(Rect2(-67, -14, 4, 3), Color("e95d34") * shade)
	draw_rect(Rect2(-70, -10, 16, 6), ink)
	draw_rect(Rect2(-69, -9, 14, 3), Color("8b91a0") * shade)
	# Rejilla trasera y luces separadas por una moldura metálica.
	for y in [-22, -20, -18]:
		draw_rect(Rect2(56, y, 7, 1), Color("64718a") * shade)
	draw_rect(Rect2(63, -23, 3, 10), ink)
	draw_rect(Rect2(64, -22, 2, 4), Color("e15a3c") * shade)
	draw_rect(Rect2(64, -17, 2, 3), Color("ffb75c") * shade)
	draw_rect(Rect2(60, -10, 8, 4), silver)
	for wx in [-40.0, 42.0]:
		draw_circle(Vector2(wx, -9), 12.0, ink)
		draw_circle(Vector2(wx, -9), 8.0, Color("333746"))
		draw_circle(Vector2(wx, -9), 5.0, Color("8f93a6") * shade)
		draw_circle(Vector2(wx, -9), 2.0, Color("c2c6ce") * shade)
		for bolt in 3:
			var offset := Vector2.from_angle(pos.x * 0.12 + bolt * TAU / 3.0) * 3.0
			draw_rect(Rect2(Vector2(wx, -9) + offset.round() - Vector2.ONE, Vector2(2, 2)), ink)
	if enraged():
		for i in 3:
			var k := fmod(anim_t * 1.5 + i * 0.33, 1.0)
			draw_circle(Vector2(45 + k * 14, -66 - k * 30), 4.0 + k * 6.0, Color(0.25, 0.22, 0.28, 0.8 - k * 0.8))
	draw_set_transform(Vector2.ZERO)

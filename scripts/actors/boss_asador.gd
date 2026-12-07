extends "res://scripts/actors/boss.gd"
## El jefe final a pie: salta, revolea espátulas, embiste y tira chorizos.

func _ready() -> void:
	size = Vector2(20, 38)
	timer = 2.0
	vel = Vector2(-70, 0)

func vulnerable() -> bool:
	return state != "enter" and not dying

func behave(delta: float) -> void:
	var haste := 0.7 if enraged() else 1.0
	var target: Variant = world.random_player() if shots == 0 else world.nearest_player(pos)
	if state in ["enter", "idle"] and target != null:
		facing = 1 if target.pos.x > pos.x else -1
	match state:
		"enter":
			physics_move(delta)
			vel.x = move_toward(vel.x, 0.0, 30.0 * delta)
			if timer <= 0.0:
				next("idle", 0.8)
		"idle":
			vel.x = 0.0
			physics_move(delta)
			if timer <= 0.0 and target != null:
				var attack := pick(["jump", "throw", "dash", "lob"])
				next(attack, {"jump": 1.0, "throw": 1.7, "dash": 0.8, "lob": 1.2}[attack])
				if attack == "jump":
					vel = Vector2((target.pos.x - pos.x) / 0.9, -325.0)
				elif attack == "dash":
					Sound.play("warning")
		"jump":
			physics_move(delta)
			if on_ground and timer < 0.6:
				world.shake(0.3)
				Sound.play("explosion", 1.4)
				for side in [-1.0, 1.0]:
					world.enemy_shot(Vector2(pos.x + side * 14.0, 178), Vector2(side * 90.0, 0), "brasa")
				next("idle", 1.1 * haste)
		"throw":
			vel.x = 0.0
			physics_move(delta)
			if step < 3 and timer < 1.2 - step * 0.45:
				var height: float = [27.0, 7.0, 27.0][step]
				world.enemy_shot(Vector2(pos.x + facing * 14.0, 184.0 - height), Vector2(facing * 130.0, 0), "spatula")
				Sound.play("throw", 1.2)
				step += 1
			if timer <= 0.0:
				next("idle", 0.9 * haste)
		"dash":
			vel.x = 0.0
			physics_move(delta)
			if timer <= 0.0:
				next("run", 1.3)
		"run":
			vel.x = facing * (185.0 if enraged() else 155.0)
			physics_move(delta)
			if timer <= 0.0 or (facing < 0 and pos.x <= world.cam_x + 28.0) or (facing > 0 and pos.x >= world.cam_x + 356.0):
				next("idle", 1.2 * haste)
		"lob":
			vel.x = 0.0
			physics_move(delta)
			if step < 2 and timer < 0.8 - step * 0.4 and target != null:
				world.lob(pos + Vector2(0, -40), Vector2(target.pos.x, 181), 1.0, "chorizo")
				Sound.play("throw")
				step += 1
			if timer <= 0.0:
				next("idle", 0.8 * haste)
	pos.x = clampf(pos.x, world.cam_x + 20.0, world.cam_x + 364.0)

func _draw() -> void:
	if state == "enter" and not dying:
		# Llega en moto; al terminar la entrada continúa el combate a pie.
		CharSkin.draw(self, Data.game, "boss_final", "crouch", anim_t, -1, Vector2(2, -5), tint())
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
		for x in [-11.0, 12.0]:
			draw_circle(Vector2(x, -6), 7.0, Color("16101e"))
			draw_circle(Vector2(x, -6), 3.0, Color("8f93a6"))
		draw_rect(Rect2(-14, -15, 25, 7), Color("16101e"))
		draw_rect(Rect2(-13, -14, 23, 5), Color("c0423a"))
		draw_line(Vector2(8, -14), Vector2(13, -22), Color("16101e"), 3.0)
		draw_set_transform(Vector2.ZERO)
		return
	var anim := "idle"
	if dying:
		anim = "die"
	elif not on_ground:
		anim = "jump"
	elif state == "run":
		anim = "run"
	elif state == "dash":
		anim = "crouch"
	CharSkin.draw(self, Data.game, "boss_final", anim, anim_t if not dying else 2.6 - timer, facing, Vector2.ZERO, tint())
	if dying:
		return
	draw_set_transform(Vector2(0, -19), 0.0, Vector2(facing, 1))
	var hand := Vector2(-7, -22) if state == "throw" else Vector2(11, -4)
	draw_line(Vector2(0, -3), hand, Color("e8b48a"), 4.0)
	draw_rect(Rect2(hand + Vector2(-1, -2), Vector2(12, 3)), Color("5a3a28"))
	draw_rect(Rect2(hand + Vector2(11, -5), Vector2(7, 9)), Color("c9ccdc"))
	draw_set_transform(Vector2.ZERO)
	if state == "dash" and int(timer * 12.0) % 2 == 0:
		Txt.draw(self, "!!", Vector2(0, -58), Color("ff5a4a"), 2, 1)

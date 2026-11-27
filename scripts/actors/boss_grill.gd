extends "res://scripts/actors/boss.gd"
## La parrilla blindada: morteros de chorizo, brasas rodantes, lluvia y secuaces.

func _ready() -> void:
	size = Vector2(94, 46)

func home() -> float:
	return world.cam_x + 318.0

func behave(delta: float) -> void:
	var haste := 0.7 if enraged() else 1.0
	match state:
		"enter":
			pos.x = move_toward(pos.x, home(), 70.0 * delta)
			if timer <= 0.0:
				next("idle", 1.0)
		"idle":
			pos.x = move_toward(pos.x, home(), 50.0 * delta)
			if timer <= 0.0:
				var options := ["mortar", "embers", "advance"]
				if world.enemies.size() < 2:
					options.append("spawn")
				if enraged():
					options.append("rain")
				var attack := pick(options)
				next(attack, {"mortar": 2.2, "embers": 2.8, "advance": 3.0, "spawn": 1.0, "rain": 2.8}[attack])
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
	var metal := Color("4b4a57") * tint()
	# asador arriba
	var face_id := "boss_final"
	CharSkin.draw(self, Data.game, face_id, "idle", anim_t, -1, shake + Vector2(12, -36))
	draw_set_transform(shake)
	draw_rect(Rect2(-48, -44, 96, 30), ink)
	draw_rect(Rect2(-47, -43, 94, 28), metal)
	draw_rect(Rect2(-47, -43, 94, 4), metal.lightened(0.3))
	for i in 9:
		draw_rect(Rect2(-42 + i * 10, -34, 5, 14), Color("ff8a3c") if (i + int(anim_t * 9.0)) % 3 else Color("ffd24a"))
	draw_rect(Rect2(-68, -34, 24, 12), ink)
	draw_rect(Rect2(-66, -32, 22, 8), Color("8f93a6") * tint())
	draw_rect(Rect2(32, -72, 12, 30), ink)
	draw_rect(Rect2(34, -70, 8, 28), metal)
	for i in 3:
		var k := fmod(anim_t * 0.9 + i * 0.33, 1.0)
		draw_circle(Vector2(38 + k * 18, -76 - k * 36), 3.0 + k * 8.0, Color(0.7, 0.66, 0.72, 0.7 - k * 0.7))
	draw_rect(Rect2(-52, -15, 104, 15), ink)
	draw_rect(Rect2(-50, -13, 100, 11), Color("2f2b33") * tint())
	for i in 6:
		var wheel := Vector2(-40 + i * 16, -7)
		draw_circle(wheel, 6.0, ink)
		draw_circle(wheel, 3.0, Color("8f93a6"))
	Txt.draw(self, "PARRILLA", Vector2(0, -42), Color("f4ead2"), 1, 1)
	draw_set_transform(Vector2.ZERO)

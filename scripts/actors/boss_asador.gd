extends "res://scripts/actors/boss.gd"
## El jefe final a pie: salta, revolea espátulas, embiste y tira chorizos.

const MotorcycleArt := preload("res://scripts/actors/motorcycle_art.gd")

var taunt_time := 4.2
var bubble_time := 0.0
var taunt_index := 0

func _ready() -> void:
	size = Vector2(20, 38)
	timer = 2.0
	vel = Vector2(-70, 0)

func vulnerable() -> bool:
	return state != "enter" and not dying

func behave(delta: float) -> void:
	_tick_dialogue(delta)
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
				var attack := pick(["jump", "punch", "dash", "lob"])
				next(attack, {"jump": 1.0, "punch": 1.35, "dash": 0.8, "lob": 1.2}[attack])
				if attack == "jump":
					vel = Vector2((target.pos.x - pos.x) / 0.9, -325.0)
				elif attack == "punch":
					world.effect("word", pos + Vector2(0, -58), Data.fmt(Data.game.boss_lines.asador.punch_warning))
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
		"punch":
			if target != null:
				var dx: float = target.pos.x - pos.x
				facing = 1 if dx > 0.0 else -1
				vel.x = signf(dx) * 165.0 if absf(dx) > 46.0 and timer > 0.48 else 0.0
			physics_move(delta)
			if step == 0 and timer <= 0.48:
				var victim: Variant = world.nearest_player(pos)
				if victim != null and absf(victim.pos.x - pos.x) <= 48.0 and absf(victim.pos.y - pos.y) <= 42.0:
					victim.hurt(pos.x + facing * 22.0)
					world.shake(0.16)
					Sound.play("melee", 1.2)
				step = 1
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


func _tick_dialogue(delta: float) -> void:
	if dying or state == "enter":
		return
	if bubble_time > 0.0:
		bubble_time -= delta
		if bubble_time <= 0.0:
			bubble = ""
	if world.banner_time > 0.0:
		return
	taunt_time -= delta
	if taunt_time <= 0.0:
		var taunts: Array = Data.game.boss_lines.asador.taunts
		if not taunts.is_empty():
			bubble = Data.fmt(str(taunts[taunt_index % taunts.size()]))
			bubble_time = 2.8
			taunt_index += 1
		taunt_time = 8.5

func _draw() -> void:
	var ink := Color("16101e")
	if state == "enter" and not dying:
		# Llega en moto; al terminar la entrada continúa el combate a pie.
		MotorcycleArt.draw_bike(self, -1, -pos.x / 8.0, tint(), MotorcycleArt.BOSS_PAINT)
		MotorcycleArt.draw_rider(self, "boss_final", -1, tint(), Color("292431"))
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
	var punching := state == "punch"
	var extended := punching and timer <= 0.48
	var hand := Vector2(24, -12) if extended else Vector2(11, -5)
	draw_line(Vector2(0, -3), hand, ink, 7.0)
	draw_line(Vector2(0, -3), hand, Color("e8b48a"), 4.0)
	if punching:
		draw_circle(hand, 7.0, ink)
		draw_circle(hand, 5.5, Color("a93642"))
		draw_circle(hand + Vector2(1, -1), 3.0, Color("e46b68"))
		draw_rect(Rect2(hand + Vector2(-5, 4), Vector2(8, 4)), Color("eee0c8"))
	else:
		draw_circle(hand, 4.0, ink)
		draw_circle(hand, 2.5, Color("c78e72"))
	draw_set_transform(Vector2.ZERO)
	if state == "dash" and int(timer * 12.0) % 2 == 0:
		Txt.draw(self, "!!", Vector2(0, -58), Color("ff5a4a"), 2, 1)

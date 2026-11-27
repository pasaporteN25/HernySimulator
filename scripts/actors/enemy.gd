extends "res://scripts/actors/actor.gd"

const CAMP_LIMIT := 12.0  # segundos máximos arriba de una plataforma

var type := "grunt"
var face := "enemy1"
var hp := 3.0
var speed := 40.0
var state := "move"
var timer := 0.0
var cooldown := 1.0
var entered := false
var dying := false
var preferred := 100.0
var age := 0.0

func setup(kind: String, at: Vector2) -> void:
	type = kind
	var spec: Dictionary = Data.game.enemies[kind]
	hp = spec.hp
	speed = spec.speed * randf_range(0.85, 1.15)
	if not spec.faces.is_empty():
		face = spec.faces.pick_random()
	pos = at
	cooldown = randf_range(0.7, 1.8)
	preferred = randf_range(65.0, 150.0)
	match kind:
		"bouncer":
			size = Vector2(20, 38)
		"pigeon":
			size = Vector2(18, 14)
		"moto":
			size = Vector2(30, 28)
			facing = 1 if at.x < world.cam_x + 192.0 else -1
			state = "warn"
			timer = 1.0
			Sound.play("honk", 1.8)

func take_hit(damage: float, by: Variant = null) -> bool:
	if dying or (type == "moto" and state == "warn"):
		return false
	hp -= damage
	flash = 0.1
	Sound.play("hit", randf_range(0.8, 1.2))
	if hp <= 0.0:
		dying = true
		timer = 0.7
		anim_t = 0.0
		vel = Vector2(-60.0 * facing, -170.0)
		Sound.play("die", randf_range(0.8, 1.3))
		world.enemy_killed(self, by)
	return true

func tick(delta: float) -> void:
	anim_t += delta
	age += delta
	flash -= delta
	timer -= delta
	if dying:
		physics_move(delta)
		if timer <= 0.0:
			removed = true
		sync()
		return
	var target: Variant = world.nearest_player(pos)
	if not entered and pos.x > world.cam_x + 12.0 and pos.x < world.cam_x + 372.0:
		entered = true
	match type:
		"moto":
			_moto(delta)
		"pigeon":
			_pigeon(delta, target)
		_:
			_walker(delta, target)
	if entered and type != "moto":
		pos.x = clampf(pos.x, world.cam_x + 8.0, world.cam_x + 376.0)
	if pos.x < world.cam_x - 140.0 or pos.x > world.cam_x + 540.0 or age > 60.0 and not entered:
		removed = true
	sync()

func _moto(delta: float) -> void:
	if state == "warn":
		if timer <= 0.0:
			state = "ride"
		return
	vel.x = facing * speed
	physics_move(delta)
	for p in world.active_players():
		if hitbox().grow(-2.0).intersects(p.hitbox()):
			p.hurt(pos.x - facing * 20.0)
	if (facing < 0 and pos.x < world.cam_x - 30.0) or (facing > 0 and pos.x > world.cam_x + 414.0):
		removed = true

func _pigeon(delta: float, target: Variant) -> void:
	var goal := Vector2(world.cam_x + 300.0, 70.0)
	if target != null:
		goal = Vector2(target.pos.x + sin(age * 1.3) * 55.0, 74.0 + sin(age * 3.0) * 14.0)
	var step := (goal - pos).limit_length(speed * delta)
	pos += step
	if absf(step.x) > 0.05:
		facing = int(signf(step.x))
	cooldown -= delta
	if entered and cooldown <= 0.0 and target != null and absf(target.pos.x - pos.x) < 26.0:
		cooldown = Data.diff("enemy_attack_cooldown")
		world.enemy_shot(pos, Vector2(0, 25), "poop", 190.0)

func _walker(delta: float, target: Variant) -> void:
	if target == null:
		vel.x = 0.0
		physics_move(delta)
		return
	var dx: float = target.pos.x - pos.x
	var level: bool = absf(target.pos.y - pos.y) < 26.0
	var dist := absf(dx)
	cooldown -= delta
	vel.x = 0.0
	match state:
		"move":
			facing = 1 if dx > 0.0 else -1
			if not entered:
				vel.x = facing * maxf(speed, 45.0)
			else:
				_choose(dx, dist, level, target)
		"aim":
			if timer <= 0.0:
				_fire(target)
				state = "rest"
				timer = 0.4
		"strike":
			if timer <= 0.0:
				if dist < size.x + 12.0 and level:
					target.hurt(pos.x)
				Sound.play("melee", 0.7)
				state = "rest"
				timer = 0.6
		"charge":
			vel.x = facing * 105.0
			if dist < 20.0 and level:
				target.hurt(pos.x)
				state = "rest"
				timer = 0.8
			elif timer <= 0.0:
				state = "rest"
				timer = 0.5
		"tell":
			if timer <= 0.0:
				state = "charge"
				timer = 1.1
		"rest":
			if type == "runner":
				vel.x = -facing * speed * 0.6
			if timer <= 0.0:
				state = "move"
	# Los que están arriba bajan a buscarte; el lanzador aguanta un rato y después también.
	if on_ground and pos.y < GROUND - 1.0 and target.pos.y > pos.y + 20.0:
		if (type != "thrower" and randf() < delta) or age > CAMP_LIMIT:
			drop_timer = 0.22
	physics_move(delta)

func _choose(dx: float, dist: float, level: bool, target: Variant) -> void:
	var attack_cd: float = Data.diff("enemy_attack_cooldown")
	match type:
		"grunt":
			if dist < 24.0 and level and cooldown <= 0.0:
				_start("strike", 0.45, attack_cd)
			elif dist > preferred:
				vel.x = facing * speed
			elif cooldown <= 0.0 and level:
				_start("aim", 0.55, attack_cd * randf_range(0.9, 1.4))
		"runner":
			if dist < 22.0 and level:
				if cooldown <= 0.0:
					_start("strike", 0.3, 1.2)
			else:
				vel.x = facing * speed
		"thrower":
			if pos.y >= GROUND - 1.0 and dist < 70.0 and pos.x - signf(dx) * 20.0 > world.cam_x \
					and pos.x - signf(dx) * 20.0 < world.cam_x + 370.0:
				vel.x = -signf(dx) * speed
			elif dist > 190.0:
				vel.x = facing * speed
			if cooldown <= 0.0:
				_start("aim", 0.6, attack_cd * randf_range(1.0, 1.5))
		"bouncer":
			if dist < 28.0 and level:
				if cooldown <= 0.0:
					_start("strike", 0.55, 1.4)
			elif cooldown <= 0.0 and dist > 80.0 and level and target.on_ground:
				_start("tell", 0.7, 4.0)
				world.effect("word", pos + Vector2(0, -52), "¡EH!")
			else:
				vel.x = facing * speed

func _start(new_state: String, duration: float, next_cooldown: float) -> void:
	state = new_state
	timer = duration
	cooldown = next_cooldown

func _fire(target: Variant) -> void:
	if type == "thrower":
		world.lob(pos + Vector2(facing * 6.0, -34.0), target.pos + Vector2(0, -10), 0.95, "brick")
		Sound.play("throw", 0.8)
	else:
		world.enemy_shot(pos + Vector2(facing * 14.0, -26.0),
			Vector2(facing * float(Data.diff("enemy_bullet_speed")), 0), "enemy")
		Sound.play("shoot", 0.6)

func _draw() -> void:
	var ink := Color("16101e")
	if type == "pigeon":
		if dying:
			draw_circle(Vector2(0, -7), 5.0, Color("b8b8c8"))
			return
		var flap := -8.0 if int(age * 10.0) % 2 == 0 else 3.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
		draw_rect(Rect2(-9, -11, 16, 9), ink)
		draw_rect(Rect2(-8, -10, 14, 7), tint() * Color("9094ad"))
		draw_rect(Rect2(4, -14, 8, 8), ink)
		draw_rect(Rect2(5, -13, 6, 6), tint() * Color("737896"))
		draw_rect(Rect2(9, -12, 2, 2), Color("ff6b3d"))
		draw_rect(Rect2(11, -10, 4, 2), Color("f2c14e"))
		draw_colored_polygon([Vector2(-5, -8), Vector2(4, -8), Vector2(-4, -8 + flap)], Color("c9ccdc"))
		draw_set_transform(Vector2.ZERO)
		return
	if type == "moto":
		if state == "warn":
			var edge: float = (world.cam_x + (14.0 if facing > 0 else 370.0)) - pos.x
			if int(age * 8.0) % 2 == 0:
				Txt.draw(self, "¡!", Vector2(edge, -40), Color("ffe066"), 2, 1)
			return
		if dying:
			CharSkin.draw(self, Data.game, face, "die", anim_t, facing)
		else:
			CharSkin.draw(self, Data.game, face, "crouch", anim_t, facing, Vector2(-facing * 2.0, -5))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
		for wx in [-11.0, 12.0]:
			draw_circle(Vector2(wx, -6), 7.0, ink)
			draw_circle(Vector2(wx, -6), 3.0, Color("8f93a6"))
		draw_rect(Rect2(-14, -15, 25, 7), ink)
		draw_rect(Rect2(-13, -14, 23, 5), tint() * Color("c0423a"))
		draw_line(Vector2(8, -14), Vector2(13, -22), ink, 3.0)
		draw_rect(Rect2(-22, -9, 6, 2), Color(0.8, 0.8, 0.85, 0.7))
		draw_set_transform(Vector2.ZERO)
		return
	if dying:
		if timer > 0.3 or int(timer * 20.0) % 2 == 0:
			CharSkin.draw(self, Data.game, face, "die", anim_t, facing)
		return
	var anim := "run" if absf(vel.x) > 1.0 else "idle"
	if not on_ground:
		anim = "jump"
	elif state == "strike":
		anim = "crouch" if timer > 0.2 else "idle"
	CharSkin.draw(self, Data.game, face, anim, anim_t, facing, Vector2.ZERO, tint())
	draw_set_transform(Vector2(0, -19), 0.0, Vector2(facing, 1))
	match type:
		"grunt":
			draw_rect(Rect2(0, -9, 9, 5), ink)
			draw_rect(Rect2(1, -8, 6, 3), Color("6d7c3a"))
			draw_rect(Rect2(7, -9, 10, 5), ink)
			draw_rect(Rect2(8, -8, 8, 3), Color("55586a"))
		"thrower":
			var hand := Vector2(-6, -24) if state == "aim" else Vector2(9, -2)
			draw_line(Vector2(0, -3), hand, Color("e8b48a"), 3.0)
			if state == "aim":
				draw_rect(Rect2(hand + Vector2(-4, -5), Vector2(8, 6)), Color("b5533c"))
		"runner":
			draw_line(Vector2(0, -3), Vector2(10, -4), Color("e8b48a"), 3.0)
		"bouncer":
			var fist := Vector2(17, -5) if state == "strike" and timer < 0.2 else Vector2(10, -3)
			draw_line(Vector2(0, -5), fist, Color("23222b"), 6.0)
			draw_rect(Rect2(fist + Vector2(-2, -4), Vector2(7, 7)), Color("e8b48a"))
	draw_set_transform(Vector2.ZERO)
	if state in ["aim", "strike", "tell"] and int(timer * 12.0) % 2 == 0:
		Txt.draw(self, "!", Vector2(0, -size.y - 18), Color("ff5a4a"), 1, 1)

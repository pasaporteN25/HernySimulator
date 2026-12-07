extends "res://scripts/actors/actor.gd"

const WEAPONS := {
	"pistola":  {"label": "PISTOLA",  "cooldown": 0.2,  "ammo": 0},
	"metralla": {"label": "METRALLA", "cooldown": 0.075, "ammo": 220},
	"escopeta": {"label": "ESCOPETA", "cooldown": 0.42, "ammo": 40},
	"canita":   {"label": "CAÑITA",   "cooldown": 0.5,  "ammo": 25},
}
const SPEED := 84.0
const JUMP := -290.0

var slot := 0
var source := ""
var char_id := "hero1"
var record: Dictionary  # estado persistente en la sesión (puntaje, bajas)
var hp := 3
var lives := 3
var grenades := 10
var weapon := "pistola"
var ammo := 0
var aim := Vector2.RIGHT
var dead := false
var out := false
var crouching := false
var invuln := 2.0
var cooldown := 0.0
var melee_time := 0.0
var throw_time := 0.0
var dead_time := 0.0
var air_time := 0.0
var knock := 0.0
var idle_time := 0.0  # segundos sin tocar nada

func _ready() -> void:
	hp = Data.diff("player_hp")
	lives = Data.diff("lives")
	grenades = Data.diff("grenades")

func alive() -> bool:
	return not dead and not out

func tick(delta: float) -> void:
	anim_t += delta
	cooldown -= delta
	invuln -= delta
	flash -= delta
	melee_time -= delta
	throw_time -= delta
	knock -= delta
	if out:
		visible = false
		if Controls.confirm_pressed(source):
			idle_time = 0.0
			world.borrow_life(self)
		return
	if dead:
		dead_time -= delta
		vel.x = move_toward(vel.x, 0.0, 120.0 * delta)
		physics_move(delta)
		if dead_time <= 0.0:
			if lives > 0:
				respawn(world.cam_x + 60.0 + slot * 30.0)
			else:
				out = true
		sync()
		return
	var dir := int(Controls.held(source, "right")) - int(Controls.held(source, "left"))
	var up := Controls.held(source, "up")
	var down := Controls.held(source, "down")
	var busy := Controls.ACTIONS.any(func(action: String) -> bool: return Controls.held(source, action))
	idle_time = 0.0 if busy else idle_time + delta
	record.idle_time = idle_time
	crouching = down and on_ground
	if dir != 0:
		facing = dir
	if knock <= 0.0:
		vel.x = 0.0 if crouching else dir * SPEED
	if Controls.pressed(source, "jump") and on_ground:
		if down and pos.y < GROUND - 1.0:
			drop_timer = 0.22
		else:
			vel.y = JUMP
			Sound.play("jump")
	if not Controls.held(source, "jump") and vel.y < -110.0:
		vel.y += 900.0 * delta  # salto corto si se suelta el botón
	physics_move(delta)
	air_time = 0.0 if on_ground else air_time + delta
	crouching = crouching and on_ground
	size.y = 22.0 if crouching else 34.0
	pos.x = clampf(pos.x, world.cam_x + 8.0, world.player_max_x())
	if up:
		aim = Vector2.UP
	elif down and not on_ground:
		aim = Vector2.DOWN
	else:
		aim = Vector2(facing, 0)
	if Controls.held(source, "fire") and cooldown <= 0.0:
		attack()
	if Controls.pressed(source, "grenade") and grenades > 0:
		throw_grenade()
	sync()

func shoulder() -> Vector2:
	return Vector2(facing * 1.0, -12.0 if crouching else -19.0)

func attack() -> void:
	if aim.y == 0.0:
		var reach := Rect2(pos.x + (0.0 if facing > 0 else -24.0), pos.y - 30.0, 24.0, 28.0)
		var victim: Variant = world.melee_target(reach)
		if victim != null:
			cooldown = 0.32
			melee_time = 0.18
			Sound.play("melee")
			world.effect("spark", victim.hitbox().get_center())
			victim.take_hit(5.0, self)
			return
	var spec: Dictionary = WEAPONS[weapon]
	cooldown = spec.cooldown
	var muzzle := pos + shoulder() + aim * 15.0
	var angle := aim.angle()
	match weapon:
		"pistola":
			world.shoot(muzzle, aim * 330.0, "pistol", 1.0, self)
			Sound.play("shoot", randf_range(0.95, 1.05))
		"metralla":
			var a := angle + randf_range(-0.07, 0.07)
			world.shoot(muzzle + aim.orthogonal() * randf_range(-2, 2), Vector2.from_angle(a) * 380.0, "hmg", 1.0, self)
			Sound.play("hmg", randf_range(0.9, 1.1))
		"escopeta":
			for i in range(-3, 4):
				var shot = world.shoot(muzzle, Vector2.from_angle(angle + i * 0.11) * randf_range(290, 340), "pellet", 1.2, self)
				shot.life = 0.34
			Sound.play("shotgun")
		"canita":
			world.shoot(muzzle, aim * 230.0, "rocket", 9.0, self)
			Sound.play("rocket")
	if weapon != "pistola":
		ammo -= 1
		if ammo <= 0:
			weapon = "pistola"

func throw_grenade() -> void:
	throw_time = 0.28
	grenades -= 1
	var v := Vector2(facing * 150.0, -190.0)
	if aim.y < 0.0:
		v = Vector2(facing * 55.0, -300.0)
	world.shoot(pos + Vector2(facing * 6.0, -28.0), v + Vector2(vel.x * 0.4, 0), "grenade", 10.0, self)
	Sound.play("throw")

func give(type: String) -> void:
	match type:
		"chori":
			hp = Data.diff("player_hp")
		"grenades":
			grenades = mini(grenades + 6, 30)
		"life":
			lives += 1
		_:
			weapon = type
			ammo = WEAPONS[type].ammo

func hurt(from_x: float) -> void:
	if not alive() or invuln > 0.0 or world.finished:
		return
	hp -= 1
	invuln = 1.4
	flash = 0.25
	knock = 0.18
	vel = Vector2(70.0 * signf(pos.x - from_x), -90.0)
	world.shake(0.2)
	Sound.play("hurt")
	if hp <= 0:
		dead = true
		lives -= 1
		dead_time = 1.5
		anim_t = 0.0

func respawn(x: float) -> void:
	dead = false
	out = false
	visible = true
	hp = Data.diff("player_hp")
	weapon = "pistola"
	grenades = maxi(grenades, Data.diff("grenades"))
	pos = Vector2(x, -4.0)
	vel = Vector2.ZERO
	invuln = 2.5

func _draw() -> void:
	if dead:
		CharSkin.draw(self, Data.game, char_id, "die", anim_t, facing)
		return
	if invuln > 0.0 and flash <= 0.0 and int(invuln * 14.0) % 2 == 0:
		return
	var anim := "idle"
	var t := anim_t
	if not on_ground:
		anim = "jump"
		t = air_time
	elif crouching:
		anim = "crouch"
	elif absf(vel.x) > 1.0:
		anim = "run"
	CharSkin.draw(self, Data.game, char_id, anim, t, facing, Vector2.ZERO, tint())
	_draw_arm()
	var marker := Color("7ac6f0") if slot == 0 else Color("ff7b6b")
	Txt.draw(self, "J%d" % (slot + 1), Vector2(0, -size.y - 22 - slot * 8), marker, 1, 1)

func _draw_arm() -> void:
	var angle := aim.angle()
	if throw_time > 0.0:
		angle = lerpf(-1.8, -0.3, 1.0 - throw_time / 0.28)
		if facing < 0:
			angle = PI - angle
	elif melee_time > 0.0:
		angle = lerpf(-1.4, 0.7, 1.0 - melee_time / 0.18)
		if facing < 0:
			angle = PI - angle
	draw_set_transform(shoulder(), angle, Vector2(1, facing))
	var sleeve := Color("7ac6f0") if char_id == "hero1" else Color("d8453c")
	draw_rect(Rect2(-1, -3, 9, 5), Color("16101e"))
	draw_rect(Rect2(0, -2, 6, 3), sleeve)
	draw_rect(Rect2(6, -2, 3, 4), Color("e8b48a"))
	if throw_time > 0.0:
		draw_circle(Vector2(10, -1), 3.0, Color("e8b48a"))
	elif melee_time > 0.0:  # ojotazo
		draw_rect(Rect2(8, -4, 12, 6), Color("16101e"))
		draw_rect(Rect2(9, -3, 10, 4), Color("3c6bd8"))
	else:
		var length: int = {"pistola": 6, "metralla": 11, "escopeta": 12, "canita": 13}[weapon]
		var body := Color("c0423a") if weapon == "canita" else Color("8f93a6")
		draw_rect(Rect2(7, -4, length + 2, 5 if weapon != "canita" else 7), Color("16101e"))
		draw_rect(Rect2(8, -3, length, 3 if weapon != "canita" else 5), body)
		draw_rect(Rect2(9, -3, maxi(length - 2, 2), 1), Color("c9d0d4") if weapon != "canita" else Color("f08c60"))
		draw_rect(Rect2(9, 1, 3, 4), Color("34313d"))
		if weapon == "metralla":
			draw_rect(Rect2(12, 0, 3, 4), Color("4b4d5c"))
		elif weapon == "escopeta":
			draw_rect(Rect2(12, -1, 6, 2), Color("77523a"))
		elif weapon == "canita":
			draw_rect(Rect2(14, -4, 2, 7), Color("f1bf50"))
		if cooldown > float(WEAPONS[weapon].cooldown) - 0.05:
			draw_circle(Vector2(11 + length, -1), 4.0, Color("ffe066"))
			draw_circle(Vector2(11 + length, -1), 2.0, Color.WHITE)
	draw_set_transform(Vector2.ZERO)

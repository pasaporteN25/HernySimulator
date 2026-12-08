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
var weapon_inventory: Array[String] = ["pistola"]
var weapon_ammo := {"pistola": 0, "metralla": 0, "escopeta": 0, "canita": 0}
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
	_reset_weapons()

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
	if Controls.pressed(source, "weapon_next"):
		cycle_weapon()
	sync()


func cycle_weapon() -> void:
	if weapon_inventory.size() < 2:
		return
	var index := weapon_inventory.find(weapon)
	var candidate := weapon_inventory[posmod(index + 1, weapon_inventory.size())]
	weapon = candidate
	ammo = int(weapon_ammo.get(candidate, 0))
	Sound.play("select")


func _reset_weapons() -> void:
	weapon_inventory = ["pistola"]
	weapon_ammo = {"pistola": 0, "metralla": 0, "escopeta": 0, "canita": 0}
	weapon = "pistola"
	ammo = 0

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
		weapon_ammo[weapon] = ammo
		if ammo <= 0:
			weapon_inventory.erase(weapon)
			weapon = "pistola"
			ammo = 0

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
			if not WEAPONS.has(type):
				return
			if not weapon_inventory.has(type):
				weapon_inventory.append(type)
			weapon_ammo[type] = mini(int(weapon_ammo[type]) + int(WEAPONS[type].ammo), 999)
			weapon = type
			ammo = int(weapon_ammo.get(type, 0))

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
	_reset_weapons()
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
		# Ajustar el cañón dibujado al origen real del proyectil, sin cambiar su colisión.
		var barrel_end: float = {"pistola": 15.0, "metralla": 22.0, "escopeta": 22.0, "canita": 23.0}[weapon]
		draw_set_transform(shoulder(), angle, Vector2(15.0 / barrel_end, facing))
		# Siluetas distintas: corredera, cargador, bomba y tubo lanzacohetes.
		var ink := Color("16101e")
		var metal := Color("6b7077")
		var shine := Color("b2b4ac")
		var muzzle_x := 15.0
		match weapon:
			"pistola":
				draw_rect(Rect2(7, -5, 9, 5), ink)
				draw_rect(Rect2(8, -4, 7, 3), metal)
				draw_rect(Rect2(9, -4, 5, 1), shine)
				draw_colored_polygon(PackedVector2Array([Vector2(8, -1), Vector2(12, -1), Vector2(11, 5), Vector2(8, 5)]), ink)
				draw_rect(Rect2(9, 0, 2, 4), Color("725343"))
			"metralla":
				draw_rect(Rect2(5, -5, 14, 6), ink)
				draw_rect(Rect2(6, -4, 12, 4), metal)
				draw_rect(Rect2(6, -4, 11, 1), shine)
				draw_rect(Rect2(17, -3, 5, 2), ink)
				draw_rect(Rect2(10, 1, 4, 6), ink)
				draw_rect(Rect2(11, 1, 2, 4), Color("4b4d5c"))
				draw_rect(Rect2(6, -7, 4, 2), ink)
				muzzle_x = 22.0
			"escopeta":
				draw_rect(Rect2(4, -4, 18, 4), ink)
				draw_rect(Rect2(6, -3, 15, 2), metal)
				draw_rect(Rect2(7, -3, 13, 1), shine)
				draw_rect(Rect2(4, -1, 7, 3), Color("6c4933"))
				draw_rect(Rect2(13, -1, 6, 2), Color("9c6a43"))
				muzzle_x = 22.0
			"canita":
				draw_rect(Rect2(5, -7, 18, 10), ink)
				draw_rect(Rect2(6, -6, 16, 8), Color("a83b35"))
				draw_rect(Rect2(7, -6, 12, 2), Color("ee8b61"))
				draw_rect(Rect2(19, -6, 3, 8), Color("e2b454"))
				draw_rect(Rect2(9, 2, 4, 4), ink)
				draw_rect(Rect2(10, 2, 2, 3), metal)
				muzzle_x = 23.0
		if cooldown > float(WEAPONS[weapon].cooldown) - 0.05:
			var flare := PackedVector2Array([Vector2(muzzle_x, -3), Vector2(muzzle_x + 6, -5), Vector2(muzzle_x + 4, -1), Vector2(muzzle_x + 7, 1), Vector2(muzzle_x, 1)])
			draw_colored_polygon(flare, Color("ffb348"))
			draw_rect(Rect2(muzzle_x, -2, 4, 2), Color("fff6c0"))
	draw_set_transform(Vector2.ZERO)

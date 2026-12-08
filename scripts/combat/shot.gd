extends Node2D
## Cualquier proyectil, propio o enemigo.

const GROUND := 184.0
const GRAVITY := {"grenade": 620.0, "brick": 420.0, "molotov": 420.0, "chorizo": 420.0, "poop": 190.0}
const EXPLOSIVE := {"grenade": 34.0, "rocket": 30.0, "chorizo": 17.0, "molotov": 24.0}

var world: Node2D
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var kind := "pistol"
var damage := 1.0
var friendly := true
var owner_player: Variant = null
var life := 4.0
var age := 0.0
var gravity := 0.0
var removed := false

func hitbox() -> Rect2:
	var r: float = {"grenade": 3.0, "rocket": 4.0, "chorizo": 4.0, "brick": 4.0, "molotov": 4.0, "brasa": 4.0, "spatula": 4.0}.get(kind, 2.0)
	return Rect2(pos - Vector2(r, r), Vector2(r, r) * 2.0)

func tick(delta: float) -> void:
	age += delta
	life -= delta
	vel.y += gravity * delta
	pos += vel * delta
	if friendly:
		var victim: Variant = world.target_at(hitbox())
		if victim != null:
			if EXPLOSIVE.has(kind):
				_explode()
			elif victim.take_hit(damage, owner_player):
				world.effect("spark", pos)
				removed = true
	else:
		for p in world.active_players():
			if hitbox().intersects(p.hitbox()):
				if EXPLOSIVE.has(kind):
					_explode()
				else:
					p.hurt(pos.x - vel.x)
					removed = true
				break
	if not removed and pos.y >= GROUND - 1.0 and vel.y > 0.0:
		if EXPLOSIVE.has(kind):
			_explode()
		else:
			world.effect("puff", pos)
			removed = true
	if life <= 0.0 or pos.x < world.cam_x - 24.0 or pos.x > world.cam_x + 408.0 or pos.y < -160.0:
		removed = true
	position = pos.round()
	queue_redraw()

func _explode() -> void:
	if removed:
		return
	removed = true
	world.explode(Vector2(pos.x, minf(pos.y, GROUND - 4.0)), EXPLOSIVE[kind], damage, friendly, owner_player)

func _draw() -> void:
	var ink := Color("16101e")
	var dir := vel.normalized()
	match kind:
		"pistol", "hmg", "pellet":
			var tail := 7.0 if kind != "pellet" else 3.0
			# Un borde oscuro separa el disparo de fondos claros y del fuego enemigo.
			draw_line(-dir * tail, dir * 2.0, ink, 5.0)
			draw_line(-dir * (tail - 1.0), dir, Color("ff9a3c"), 3.0)
			draw_line(-dir * tail * 0.5, dir, Color("fff6b0"), 1.0)
		"rocket":
			var flame_length := 16.0 if int(age * 16.0) % 2 == 0 else 13.0
			draw_line(-dir * flame_length, -dir * 6.0, ink, 6.0)
			draw_line(-dir * (flame_length - 1.0), -dir * 6.0, Color("ff9a3c"), 4.0)
			draw_line(-dir * 12.0, -dir * 6.0, Color("fff6b0"), 1.0)
			draw_line(-dir * 7.0, dir * 6.0, ink, 6.0)
			draw_line(-dir * 6.0, dir * 5.0, Color("d8453c"), 4.0)
			draw_line(-dir * 2.0, dir * 3.0, Color("ffb3a0"), 1.0)
		"grenade":
			draw_set_transform(Vector2.ZERO, age * 9.0)
			draw_circle(Vector2.ZERO, 5.0, ink)
			draw_circle(Vector2.ZERO, 4.0, Color("497b48"))
			draw_rect(Rect2(-2, -3, 4, 1), Color("89b269"))
			draw_rect(Rect2(-1, -3, 1, 6), Color("315836"))
			draw_rect(Rect2(-3, 0, 6, 1), Color("315836"))
			draw_rect(Rect2(-2, -7, 4, 3), ink)
			draw_rect(Rect2(-1, -7, 2, 2), Color("e8cb76"))
			draw_set_transform(Vector2.ZERO)
		"enemy", "ticket":
			# Rosa es el color reservado a las balas enemigas, también sobre cielo claro.
			draw_circle(Vector2.ZERO, 4.5, ink)
			draw_circle(Vector2.ZERO, 3.5, Color("ff3b6b"))
			draw_circle(Vector2(-1, -1), 1.5, Color.WHITE if int(age * 14.0) % 2 == 0 else Color("ffd0e0"))
		"brick", "molotov":
			# Botella con líquido inflamable, cuello y trapo prendido.
			draw_set_transform(Vector2.ZERO, dir.angle() + sin(age * 12.0) * 0.06)
			var glass := PackedVector2Array([
				Vector2(-8, -3), Vector2(-6, -5), Vector2(1, -5), Vector2(4, -3),
				Vector2(6, -2), Vector2(9, -2), Vector2(10, -1), Vector2(10, 1),
				Vector2(9, 2), Vector2(6, 2), Vector2(4, 3), Vector2(1, 5),
				Vector2(-6, 5), Vector2(-8, 3),
			])
			draw_colored_polygon(glass, ink)
			var inner_glass := PackedVector2Array()
			for point in glass:
				inner_glass.append(point * 0.78)
			draw_colored_polygon(inner_glass, Color("46704b"))
			draw_rect(Rect2(-5, 1, 9, 2), Color("bd5937"))
			draw_line(Vector2(-5, -3), Vector2(1, -3), Color("a8c980"), 1.0)
			draw_rect(Rect2(7, -2, 4, 4), Color("d6b582"))
			var flame := PackedVector2Array([
				Vector2(9, -2), Vector2(10, -5), Vector2(12, -9), Vector2(13, -5),
				Vector2(16, -3), Vector2(14, 1), Vector2(11, 2),
			])
			draw_colored_polygon(flame, Color("e84f35"))
			draw_colored_polygon(PackedVector2Array([Vector2(10, -2), Vector2(12, -6),
				Vector2(13, -2), Vector2(12, 0)]), Color("ffd35a"))
			draw_set_transform(Vector2.ZERO)
		"chorizo":
			draw_set_transform(Vector2.ZERO, age * 8.0)
			draw_line(Vector2(-6, 0), Vector2(6, 0), ink, 7.0)
			draw_line(Vector2(-5, 0), Vector2(5, 0), Color("b0452f"), 5.0)
			draw_set_transform(Vector2.ZERO)
		"poop":
			draw_circle(Vector2.ZERO, 3.0, ink)
			draw_circle(Vector2.ZERO, 2.0, Color("f4f4e0"))
		"brasa":
			draw_circle(Vector2.ZERO, 6.0, ink)
			draw_circle(Vector2.ZERO, 5.0, Color("d8453c"))
			draw_circle(Vector2(0, -1), 3.0, Color("ffb13c") if int(age * 12.0) % 2 == 0 else Color("ffe066"))
		"spatula":
			draw_set_transform(Vector2.ZERO, age * 16.0)
			draw_rect(Rect2(-7, -1, 9, 2), Color("5a3a28"))
			draw_rect(Rect2(1, -4, 6, 8), Color("c9ccdc"))
			draw_set_transform(Vector2.ZERO)

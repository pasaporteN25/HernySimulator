extends RefCounted
## Jugador automático para probar que el nivel se puede ganar (--bot=1 o --bot=2).

var main: Node2D
var count := 1
var frame := 0

func setup(new_main: Node2D, players: int) -> void:
	main = new_main
	count = players
	for i in count:
		Controls.bots["bot%d" % i] = {}

func update() -> void:
	frame += 1
	for i in count:
		var source := "bot%d" % i
		Controls.bots[source] = _think(source, i)

func _think(source: String, index: int) -> Dictionary:
	var tap := (frame + index * 7) % 24 < 3
	if main.state != "play":
		# en la historia solo confirma el primero, para no saltear antes de que se sume el otro
		return {"fire": tap} if main.state != "story" or index == 0 or main.session.players.size() < count else {}
	if index == 1 and main.options.has("afk"):
		return {}
	var world: Node2D = main.world
	var me: Variant = null
	for p in world.players:
		if p.source == source:
			me = p
	if me == null or me.out:
		return {"fire": tap}
	if me.dead:
		return {}
	var keys := {}
	var target: Variant = null
	var best := INF
	var foes: Array = world.enemies.filter(func(e: Variant) -> bool: return not e.dying and world.on_screen(e.pos.x))
	if world.boss != null and not world.boss.dying:
		foes.append(world.boss)
	for foe in foes:
		var d: float = me.pos.distance_to(foe.pos)
		if d < best:
			best = d
			target = foe
	if target != null:
		var dx: float = target.pos.x - me.pos.x
		var above: bool = target.pos.y < me.pos.y - 40.0
		var toward := "right" if dx > 0.0 else "left"
		keys.fire = true
		if above:
			if absf(dx) < 10.0 + target.size.x * 0.3:
				keys.up = true
			else:
				keys[toward] = true
				keys.jump = tap  # enemigos en plataformas: tirarles en el salto
		else:
			if me.facing != int(signf(dx)) or absf(dx) > 170.0 + target.size.x * 0.5:
				keys[toward] = true
			if target.pos.y > me.pos.y + 20.0 and me.on_ground:
				keys.down = true
				keys.jump = tap
		if (best < 120.0 and foes.size() >= 3 or world.boss != null) and absf(dx) < 150.0 and not above:
			keys.grenade = frame % 90 < 3
	else:
		var tied: Array = world.hostages.filter(func(h: Variant) -> bool: return h.state == "tied" and world.on_screen(h.pos.x))
		if not tied.is_empty():
			keys["right" if tied[0].pos.x > me.pos.x else "left"] = true
		elif world.encounter.is_empty():
			keys.right = true
		for item in world.pickups:
			if world.on_screen(item.pos.x) and item.pos.y > 150.0 and world.encounter.is_empty() and item.pos.x < me.pos.x - 8.0:
				keys.erase("right")
				keys.left = true
	_dodge(world, me, keys)
	return keys

func _dodge(world: Node2D, me: Variant, keys: Dictionary) -> void:
	var boss: Variant = world.boss
	if boss != null and boss.key == "bus" and boss.state in ["charge", "rush"] and me.pos.x > world.cam_x + 95.0:
		keys.erase("right")
		keys.left = true
	for e in world.enemies:
		if e.type == "moto" and not e.dying and absf(e.pos.x - me.pos.x) < 62.0 and (me.pos.x - e.pos.x) * e.facing > 0.0:
			keys.jump = true
			keys.erase("down")
	for s in world.shots:
		if s.friendly:
			continue
		var dx: float = s.pos.x - me.pos.x
		if s.gravity > 0.0:
			if absf(dx + s.vel.x * 0.3) < 22.0 and s.pos.y < me.pos.y - 20.0:
				keys.erase("left")
				keys.erase("right")
				keys["left" if dx >= 0.0 else "right"] = true
		elif absf(dx) < 46.0 and (dx * s.vel.x < 0.0 or absf(dx) < 14.0):
			if s.pos.y < me.pos.y - 18.0 and s.pos.y > me.pos.y - 40.0:
				keys.down = true
				keys.erase("jump")
			elif s.pos.y > me.pos.y - 16.0 and s.pos.y <= me.pos.y:
				keys.jump = true
				keys.erase("down")

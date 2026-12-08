extends Node2D
## Una corrida del nivel desde un checkpoint: cámara, oleadas, entidades y reglas.

signal game_over
signal victory

const Player := preload("res://scripts/actors/player.gd")
const Enemy := preload("res://scripts/actors/enemy.gd")
const Hostage := preload("res://scripts/actors/hostage.gd")
const Npc := preload("res://scripts/actors/npc.gd")
const Shot := preload("res://scripts/combat/shot.gd")
const Pickup := preload("res://scripts/combat/pickup.gd")
const Effect := preload("res://scripts/combat/effect.gd")
const Scenery := preload("res://scripts/world/scenery.gd")
const Bubbles := preload("res://scripts/world/bubbles.gd")
const BOSSES := {
	"bus": preload("res://scripts/actors/boss_bus.gd"),
	"grill": preload("res://scripts/actors/boss_grill.gd"),
	"asador": preload("res://scripts/actors/boss_asador.gd"),
}
const GROUND := 184.0
const VIEW := 384.0
const IDLE_LIMIT := 5.0  # pasado este tiempo quieto, la cámara deja de esperarte
const ABSENT_LIMIT := 15.0  # ídem para la dificultad y para dar la partida por perdida
const ORDER := ["npcs", "hostages", "pickups", "enemies", "boss", "players", "shots", "effects"]

var session: Dictionary
var god := false
var cam_x := 0.0
var players: Array = []
var enemies: Array = []
var hostages: Array = []
var npcs: Array = []
var pickups: Array = []
var shots: Array = []
var effects: Array = []
var boss: Variant = null
var marks: Array = []
var enc_index := 0
var encounter: Dictionary = {}
var wave := 0
var wave_age := 0.0
var queue: Array = []
var spawn_timer := 0.0
var banner := ""
var banner_sub := ""
var banner_time := 0.0
var go_time := 0.0
var shake_time := 0.0
var end_time := 0.0
var finished := false
var over := false
var started := false

var _stage: Node2D
var _groups: Dictionary = {}
var _back: Node2D
var _near: Node2D
var _bubbles: Node2D

func setup(new_session: Dictionary) -> void:
	session = new_session
	if not session.has("personal_calls"):
		session.personal_calls = {}
	for zone: Dictionary in Data.level.zones:
		for store_x: int in zone.get("personal_stores", []):
			if store_x < cam_x:
				session.personal_calls[str(store_x)] = true
	_back = Scenery.new()
	_back.world = self
	add_child(_back)
	_stage = Node2D.new()
	add_child(_stage)
	_near = Scenery.new()
	_near.world = self
	_near.layer = "near"
	_stage.add_child(_near)
	for group: String in ORDER:
		var node := Node2D.new()
		_stage.add_child(node)
		_groups[group] = node
	_bubbles = Bubbles.new()
	_bubbles.world = self
	_stage.add_child(_bubbles)

	cam_x = float(Data.level.checkpoints[session.checkpoint])
	while enc_index < Data.level.encounters.size() and Data.level.encounters[enc_index].x < cam_x - 1.0:
		enc_index += 1
	for h: Dictionary in Data.level.hostages:
		if h.x > cam_x and not session.rescued.has(h.who):
			var node := _spawn(Hostage, "hostages", hostages)
			node.data = h
			node.pos = Vector2(h.x, GROUND)
			node.facing = -1
	for n: Dictionary in Data.level.npcs:
		if n.x > cam_x:
			var node := _spawn(Npc, "npcs", npcs)
			node.data = n
			node.pos = Vector2(n.x, GROUND)
	for item: Dictionary in Data.level.pickups:
		if item.x > cam_x:
			var node := drop_item(item.type, Vector2(item.x, item.y))
			node.floating = true
	for slot in session.players.size():
		add_player(slot)
	Sound.music(_zone_music())
	started = true
	announce(_zone_name(), "¡A RECUPERAR LA TORTA!" if session.checkpoint == 0 else "DESDE EL CHECKPOINT")

func _spawn(script: Script, group: String, list: Variant) -> Node2D:
	var node: Node2D = script.new()
	node.world = self
	_groups[group].add_child(node)
	if list != null:
		list.append(node)
	return node

func add_player(slot: int) -> void:
	var p := _spawn(Player, "players", players)
	var record: Dictionary = session.players[slot]
	p.slot = slot
	p.record = record
	p.source = record.source
	p.idle_time = record.get("idle_time", 0.0)  # seguir ausente tras un continue
	p.char_id = "hero%d" % (slot + 1)
	p.pos = Vector2(cam_x + 48.0 + slot * 28.0, -4.0 if started else GROUND)
	p.sync()

# ------------------------------------------------------------------ consultas
func floor_below(x: float, prev_y: float, new_y: float, dropping: bool) -> float:
	var best := INF
	if new_y >= GROUND:
		best = GROUND
	if not dropping:
		for p: Dictionary in Data.level.platforms:
			if x >= p.x and x <= p.x + p.w and prev_y <= p.y + 0.5 and new_y >= p.y:
				best = minf(best, p.y)
	return best

func active_players() -> Array:
	return players.filter(func(p: Variant) -> bool: return p.alive())

## Dificultad de a dos: solo si dos jugadores tienen vidas y están usando sus controles.
func coop_active() -> bool:
	return players.filter(func(p: Variant) -> bool: return not p.out and p.idle_time <= ABSENT_LIMIT).size() > 1

## Por cuánto se divide el daño a los jefes; se evalúa en cada golpe.
func boss_toughness() -> float:
	return float(Data.diff("coop_boss_hp_multiplier")) if coop_active() else 1.0

func nearest_player(from: Vector2) -> Variant:
	var best: Variant = null
	for p in active_players():
		if best == null or from.distance_squared_to(p.pos) < from.distance_squared_to(best.pos):
			best = p
	return best

func random_player() -> Variant:
	var list := active_players()
	return null if list.is_empty() else list.pick_random()

func on_screen(x: float) -> bool:
	return x > cam_x and x < cam_x + VIEW

func player_max_x() -> float:
	if boss != null and boss.key != "asador" and not boss.dying and boss.state != "enter":
		return boss.pos.x - boss.size.x / 2.0 - 5.0
	return cam_x + VIEW - 8.0

func target_at(box: Rect2) -> Variant:
	if boss != null and not boss.dying and box.intersects(boss.hitbox()):
		return boss
	for e in enemies:
		if not e.dying and not e.removed and on_screen(e.pos.x) and box.intersects(e.hitbox()):
			return e
	for h in hostages:
		if h.state == "tied" and box.intersects(h.hitbox()):
			return h
	return null

func melee_target(box: Rect2) -> Variant:
	if boss != null and boss.vulnerable() and box.intersects(boss.hitbox()):
		return boss
	for e in enemies:
		if not e.dying and not (e.type == "moto") and box.intersects(e.hitbox()):
			return e
	return null

# ------------------------------------------------------------------ acciones
func shoot(from: Vector2, velocity: Vector2, kind: String, damage: float, by: Variant) -> Node2D:
	var s := _spawn(Shot, "shots", shots)
	s.pos = from
	s.vel = velocity
	s.kind = kind
	s.damage = damage
	s.owner_player = by
	s.gravity = Shot.GRAVITY.get(kind, 0.0)
	s.position = from.round()
	return s

func enemy_shot(from: Vector2, velocity: Vector2, kind: String, gravity := 0.0) -> void:
	var s := shoot(from, velocity, kind, 1.0, null)
	s.friendly = false
	s.gravity = gravity
	s.life = 7.0

## Tiro en arco que cae en `to` después de `time` segundos.
func lob(from: Vector2, to: Vector2, time: float, kind: String) -> void:
	var g: float = Shot.GRAVITY[kind]
	var velocity := Vector2((to.x - from.x) / time, (to.y - from.y - 0.5 * g * time * time) / time)
	enemy_shot(from, velocity, kind, g)
	if kind == "chorizo":
		marks.append({"x": to.x, "time": time})

func effect(kind: String, at: Vector2, text := "", radius := 20.0) -> void:
	var e := _spawn(Effect, "effects", effects)
	e.setup(kind, at, text, radius)

func explode(at: Vector2, radius: float, damage: float, friendly: bool, by: Variant) -> void:
	effect("boom", at, "", radius)
	Sound.play("explosion", randf_range(0.9, 1.2))
	shake(0.18)
	var box := Rect2(at - Vector2(radius, radius), Vector2(radius, radius) * 2.0)
	if not friendly:
		for p in active_players():
			if box.intersects(p.hitbox()):
				p.hurt(at.x)
		return
	for e in enemies.duplicate():
		if box.intersects(e.hitbox()) and on_screen(e.pos.x):
			e.take_hit(damage, by)
	if boss != null and box.intersects(boss.hitbox()):
		boss.take_hit(damage, by)
	for h in hostages:
		if box.intersects(h.hitbox()):
			h.rescue(by)

func spawn_enemy(type: String, at: Vector2) -> void:
	var e := _spawn(Enemy, "enemies", enemies)
	e.setup(type, at)
	e.sync()

func drop_item(type: String, at: Vector2) -> Node2D:
	var item := _spawn(Pickup, "pickups", pickups)
	item.type = type
	item.pos = at
	item.sync()
	return item

func enemy_killed(enemy: Variant, by: Variant) -> void:
	session.kills += 1
	if by != null:
		by.record.score += int(Data.game.enemies[enemy.type].score)
		by.record.kills += 1
	var chance := 0.65 if enemy.type == "bouncer" else 0.07
	if randf() < chance:
		var item := drop_item(["chori", "chori", "grenades", "metralla", "escopeta"].pick_random(), enemy.pos + Vector2(0, -14))
		item.vel = Vector2(0, -150)

func hostage_rescued(hostage: Variant, by: Variant) -> void:
	session.rescued[hostage.data.who] = true
	if by != null:
		by.record.score += 1000
	var item := drop_item(hostage.data.gives, hostage.pos + Vector2(-20, -30))
	item.vel = Vector2(-35, -150)

func borrow_life(p: Variant) -> void:
	for other in players:
		if other != p and not other.out and other.lives >= 2:
			other.lives -= 1
			p.lives = 1
			p.respawn(cam_x + 60.0)
			Sound.play("life")
			return

func boss_dying(dead_boss: Variant, by: Variant) -> void:
	if by != null:
		by.record.score += 5000
	announce(Data.fmt(Data.game.boss_lines[dead_boss.key].defeat), "", 2.6)
	for s in shots:
		s.removed = s.removed or not s.friendly
	marks.clear()
	for e in enemies.duplicate():
		e.take_hit(999.0, null)

func announce(text: String, sub := "", time := 2.6) -> void:
	banner = text
	banner_sub = sub
	banner_time = time

func shake(time: float) -> void:
	shake_time = maxf(shake_time, time)

# ------------------------------------------------------------------ bucle
func tick(delta: float) -> void:
	banner_time -= delta
	go_time -= delta
	shake_time -= delta
	for list: Array in [players, npcs, hostages, enemies, shots, pickups, effects]:
		for node in list.duplicate():
			if not node.removed:
				if god and list == players:
					node.invuln = maxf(node.invuln, 0.1)
				node.tick(delta)
	if boss != null:
		boss.tick(delta)
		if boss.removed:
			_boss_removed()
	for list: Array in [npcs, hostages, enemies, shots, pickups, effects]:
		for i in range(list.size() - 1, -1, -1):
			if list[i].removed:
				list[i].queue_free()
				list.remove_at(i)
	_check_personal_calls()
	for i in range(marks.size() - 1, -1, -1):
		marks[i].time -= delta
		if marks[i].time <= 0.0:
			marks.remove_at(i)
	_camera(delta)
	_encounters(delta)
	_checkpoints()
	if boss == null and not finished and not over:
		Sound.music(_zone_music())
	if finished:
		end_time -= delta
		if end_time <= 0.0:
			finished = false
			over = true
			victory.emit()
	elif not over and _team_down():
		over = true
		game_over.emit()
	var jolt := Vector2(randi_range(-2, 2), randi_range(-1, 1)) if shake_time > 0.0 else Vector2.ZERO
	_stage.position = Vector2(-roundf(cam_x), 0) + jolt
	_back.queue_redraw()
	_near.queue_redraw()
	_bubbles.queue_redraw()


func _check_personal_calls() -> void:
	for zone: Dictionary in Data.level.zones:
		for store_x: int in zone.get("personal_stores", []):
			var key := str(store_x)
			if session.personal_calls.has(key):
				continue
			var passer: Variant = null
			for p in active_players():
				if p.pos.x >= store_x:
					passer = p
					break
			if passer != null:
				session.personal_calls[key] = true
				Sound.play("phone_ring")
				effect("word", Vector2(store_x, 118), Data.fmt(Data.game.phone_ring_text))

## Nadie puede seguir: todos sin vidas, o alguno sin vidas y los demás ausentes.
func _team_down() -> bool:
	return players.any(func(p: Variant) -> bool: return p.out) \
		and players.all(func(p: Variant) -> bool: return p.out or p.idle_time > ABSENT_LIMIT)

func _camera(delta: float) -> void:
	var list := active_players()
	if list.is_empty():
		return
	# Un jugador ausente no frena al resto: la cámara lo ignora y el borde lo arrastra.
	var present := list.filter(func(p: Variant) -> bool: return p.idle_time < IDLE_LIMIT)
	if not present.is_empty():
		list = present
	var lo: float = list[0].pos.x
	var hi: float = lo
	for p in list:
		lo = minf(lo, p.pos.x)
		hi = maxf(hi, p.pos.x)
	var desired := minf((lo + hi) / 2.0 - 150.0, lo - 24.0)
	var limit := float(Data.level.length) - VIEW
	if enc_index < Data.level.encounters.size():
		limit = float(Data.level.encounters[enc_index].x)
	if desired > cam_x:
		cam_x = minf(move_toward(cam_x, desired, 150.0 * delta), maxf(limit, cam_x))

func _encounters(delta: float) -> void:
	if encounter.is_empty():
		if enc_index < Data.level.encounters.size() and cam_x >= Data.level.encounters[enc_index].x - 0.5:
			_start_encounter(Data.level.encounters[enc_index])
		return
	if encounter.has("boss"):
		return
	spawn_timer -= delta
	wave_age += delta
	if not queue.is_empty():
		if spawn_timer <= 0.0:
			spawn_timer = 0.6
			_spawn_entry(queue.pop_front())
		return
	var waves: Array = encounter.waves
	if wave < waves.size():
		if enemies.size() <= 1 or (wave_age > 16.0 and enemies.size() < 4):
			queue = waves[wave].duplicate()
			if coop_active():
				for i in int(Data.diff("coop_extra_enemies")):
					queue.append("grunt@l" if (wave + i) % 2 else "grunt@r")
			wave += 1
			wave_age = 0.0
			spawn_timer = 0.8
	elif enemies.is_empty():
		_end_encounter()

func _spawn_entry(entry: String) -> void:
	var parts := entry.split("@")
	var at := Vector2(cam_x + VIEW + 18.0, GROUND)
	match parts[1]:
		"l":
			at.x = cam_x - 18.0
		"top":
			at = Vector2(cam_x + randf_range(190.0, 360.0), -8.0)
		"air":
			at = Vector2(cam_x + VIEW + 18.0, 60.0)
	spawn_enemy(parts[0], at)

func _start_encounter(data: Dictionary) -> void:
	encounter = data
	wave = 0
	wave_age = 0.0
	queue = []
	spawn_timer = 0.0
	if data.has("boss"):
		# Si ya cayó el tanque, al continuar se retoma directo contra el asador.
		var key: String = "asador" if data.boss == "grill" and session.get("grill_done", false) else data.boss
		_spawn_boss(key, Vector2(cam_x + (VIEW + 90.0 if key != "asador" else 300.0), GROUND if key != "asador" else GROUND - 30.0))
		Sound.music("boss")
		Sound.play("warning")

func _spawn_boss(key: String, at: Vector2) -> void:
	boss = _spawn(BOSSES[key], "boss", null)
	boss.setup(key, at)
	boss.sync()
	announce(boss.title(), Data.fmt(Data.game.boss_lines[key].intro), 2.6)

func _boss_removed() -> void:
	var key: String = boss.key
	var at: Vector2 = boss.pos
	boss.queue_free()
	boss = null
	if key == "grill":
		session.grill_done = true
		drop_item("chori", Vector2(cam_x + 90.0, 60.0))
		drop_item("grenades", Vector2(cam_x + 140.0, 40.0))
		drop_item("metralla", Vector2(cam_x + 190.0, 50.0))
		_spawn_boss("asador", Vector2(at.x, GROUND - 30.0))
		return
	if key == "asador":
		finished = true
		end_time = 2.0
		Sound.music("")
		Sound.play("clear")
		return
	Sound.music(_zone_music())
	_end_encounter()

func _end_encounter() -> void:
	encounter = {}
	enc_index += 1
	go_time = 4.0
	Sound.play("clear")
	for p in players:
		if p.out and p.lives <= 0:
			p.lives = 1
			p.respawn(cam_x + 60.0)

func _checkpoints() -> void:
	var points: Array = Data.level.checkpoints
	var next_index: int = session.checkpoint + 1
	if next_index < points.size() and encounter.is_empty() and cam_x >= points[next_index] - 1.0:
		session.checkpoint = next_index
		for p in players:
			if p.out:
				p.lives = Data.diff("lives")
				p.respawn(cam_x + 60.0)
			elif p.lives < Data.diff("lives"):
				p.lives += 1
		var zone := _zone_name()
		announce("CHECKPOINT", zone)
		Sound.play("rescue")

func _zone_name() -> String:
	var name := ""
	for z: Dictionary in Data.level.zones:
		if cam_x + VIEW * 0.5 >= z.x:
			name = z.name
	return name


func _zone_music() -> String:
	var track := "level"
	for zone: Dictionary in Data.level.zones:
		if cam_x + VIEW * 0.5 >= zone.x:
			track = str(zone.get("music", "level"))
	return track

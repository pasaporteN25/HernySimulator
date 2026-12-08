extends "res://scripts/actors/actor.gd"
## Base de jefes. Cada jefe implementa behave() y _draw().

var key := "bus"
var hp := 100.0
var max_hp := 100.0
var state := "enter"
var timer := 2.2
var step := 0
var shots := 0
var last_attack := ""
var dying := false
var boom_timer := 0.0
var bubble := ""

func setup(boss_key: String, at: Vector2) -> void:
	key = boss_key
	max_hp = float(Data.game.difficulty.bosses[key])
	hp = max_hp
	pos = at
	facing = -1

func title() -> String:
	return Data.fmt(Data.game.boss_lines[key].name)

func enraged() -> bool:
	return hp < max_hp * 0.5

func vulnerable() -> bool:
	return state != "enter" and not dying

func take_hit(damage: float, by: Variant = null) -> bool:
	if not vulnerable():
		return not dying
	hp -= damage / world.boss_toughness()
	flash = 0.06
	Sound.play("hit", 0.7)
	if hp <= 0.0:
		hp = 0.0
		dying = true
		timer = 2.6
		world.boss_dying(self, by)
	return true

func tick(delta: float) -> void:
	anim_t += delta
	flash -= delta
	timer -= delta
	if dying:
		boom_timer -= delta
		if boom_timer <= 0.0:
			boom_timer = 0.16
			var box := hitbox()
			world.effect("boom", box.position + Vector2(randf() * box.size.x, randf() * box.size.y), "", randf_range(9, 20))
			Sound.play("explosion", randf_range(0.8, 1.3))
			world.shake(0.2)
		if timer <= 0.0:
			removed = true
		sync()
		return
	behave(delta)
	for p in world.active_players():
		if hitbox().grow(-3.0).intersects(p.hitbox()):
			p.hurt(pos.x)
	sync()

func behave(_delta: float) -> void:
	pass

func next(new_state: String, duration: float) -> void:
	state = new_state
	timer = duration
	step = 0
	shots = 0

## Elige un ataque distinto al anterior.
func pick(options: Array) -> String:
	var filtered := options.filter(func(o: String) -> bool: return o != last_attack)
	last_attack = filtered.pick_random()
	return last_attack

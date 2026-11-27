extends "res://scripts/actors/actor.gd"
## Amigo atado: se libera tocándolo o disparándole a las sogas; deja un premio y se va.

var data: Dictionary
var state := "tied"
var timer := 0.0
var bubble := ""

func rescue(by: Variant = null) -> void:
	if state != "tied":
		return
	state = "talk"
	timer = 3.4
	bubble = Data.fmt(data.line)
	Sound.play("rescue")
	world.hostage_rescued(self, by)

func take_hit(_damage: float, by: Variant = null) -> bool:
	rescue(by)
	return true

func tick(delta: float) -> void:
	anim_t += delta
	timer -= delta
	physics_move(delta)
	if state == "tied":
		bubble = "¡DESATAME!" if int(anim_t / 2.5) % 2 == 0 and world.on_screen(pos.x) else ""
		for p in world.active_players():
			if hitbox().grow(3.0).intersects(p.hitbox()):
				rescue(p)
	elif state == "talk" and timer <= 0.0:
		state = "leave"
		bubble = ""
		facing = -1
		vel.x = -95.0
	elif state == "leave" and pos.x < world.cam_x - 30.0:
		removed = true
	sync()

func _draw() -> void:
	var anim: String = {"tied": "tied", "talk": "idle", "leave": "run"}[state]
	CharSkin.draw(self, Data.game, data.who, anim, anim_t, facing)
	if state != "leave":
		Txt.draw(self, Data.char_name(data.who), Vector2(0, 4), Color("ffe066"), 1, 1)

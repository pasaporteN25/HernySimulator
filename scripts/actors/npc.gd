extends "res://scripts/actors/actor.gd"

var data: Dictionary
var bubble := ""
var talk_time := 0.0

func tick(delta: float) -> void:
	anim_t += delta
	physics_move(delta)
	var p: Variant = world.nearest_player(pos)
	bubble = ""
	if p != null and absf(p.pos.x - pos.x) < 90.0:
		facing = 1 if p.pos.x > pos.x else -1
		talk_time += delta
		bubble = Data.fmt(data.lines[int(talk_time / 3.5) % data.lines.size()])
	if pos.x < world.cam_x - 40.0:
		removed = true
	sync()

func _draw() -> void:
	CharSkin.draw(self, Data.game, data.who, "idle", anim_t, facing)
	Txt.draw(self, Data.char_name(data.who), Vector2(0, 4), Color("b8f0a0"), 1, 1)

extends "res://scripts/actors/actor.gd"

const LABELS := {"metralla": "M", "escopeta": "E", "canita": "C", "chori": "CHORI", "grenades": "G+", "life": "1UP"}
const NAMES := {"metralla": "¡METRALLA!", "escopeta": "¡ESCOPETA!", "canita": "¡CAÑITA VOLADORA!",
	"chori": "¡UN CHORI! VIDA LLENA", "grenades": "+6 GRANADAS", "life": "¡VIDA EXTRA!"}

var type := "chori"
var floating := false

func _ready() -> void:
	size = Vector2(16, 14)

func tick(delta: float) -> void:
	anim_t += delta
	if not floating:
		vel.x = move_toward(vel.x, 0.0, 60.0 * delta)
		physics_move(delta)
	for p in world.active_players():
		if hitbox().grow(3.0).intersects(p.hitbox()) and anim_t > 0.35:
			if type == "germany":
				p.record.score += int(Data.game.bonus.germany_score)
			else:
				p.give(type)
				p.record.score += 250
			Sound.play("life" if type == "life" else "pickup")
			world.effect("word", pos + Vector2(0, -24), Data.game.bonus.germany_text if type == "germany" else NAMES[type])
			removed = true
			break
	if pos.x < world.cam_x - 30.0:
		removed = true
	sync()

func _draw() -> void:
	var bob := roundf(sin(anim_t * 5.0) * 1.5) - 1.0
	var ink := Color("16101e")
	if type == "chori":
		# Pan abierto, chorizo y chimichurri: silueta distinta a la bandera.
		draw_rect(Rect2(-10, -13 + bob, 20, 12), ink)
		draw_rect(Rect2(-9, -12 + bob, 18, 10), Color("c88b42"))
		draw_rect(Rect2(-8, -11 + bob, 16, 3), Color("f1cc80"))
		draw_rect(Rect2(-9, -8 + bob, 18, 4), Color("81382b"))
		draw_rect(Rect2(-7, -8 + bob, 14, 1), Color("d56a46"))
		draw_rect(Rect2(-6, -9 + bob, 3, 1), Color("6d9c52"))
		draw_rect(Rect2(2, -9 + bob, 3, 1), Color("6d9c52"))
		draw_rect(Rect2(-8, -3 + bob, 16, 1), Color("f1cc80"))
		return
	if type == "germany":
		draw_rect(Rect2(-10, -16 + bob, 20, 13), ink)
		draw_rect(Rect2(-9, -15 + bob, 18, 3), Color("29252b"))
		draw_rect(Rect2(-9, -12 + bob, 18, 3), Color("d83c39"))
		draw_rect(Rect2(-9, -9 + bob, 18, 4), Color("f1c84c"))
		return
	var color: Color = {"life": Color("d8453c"), "grenades": Color("3f7550")}.get(type, Color("b8862f"))
	var w := float(maxi(Txt.width(LABELS[type]) + 6, 15))
	draw_rect(Rect2(-w / 2.0 - 1, -15 + bob, w + 2, 15), ink)
	draw_rect(Rect2(-w / 2.0, -14 + bob, w, 13), color)
	draw_rect(Rect2(-w / 2.0, -14 + bob, w, 2), color.lightened(0.4))
	Txt.draw(self, LABELS[type], Vector2(0, -13 + bob), Color.WHITE, 1, 1)

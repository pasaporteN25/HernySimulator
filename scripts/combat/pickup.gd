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
			p.give(type)
			p.record.score += 250
			Sound.play("life" if type == "life" else "pickup")
			world.effect("word", pos + Vector2(0, -24), NAMES[type])
			removed = true
			break
	if pos.x < world.cam_x - 30.0:
		removed = true
	sync()

func _draw() -> void:
	var bob := roundf(sin(anim_t * 5.0) * 1.5) - 1.0
	var ink := Color("16101e")
	if type == "chori":
		draw_line(Vector2(-9, -6 + bob), Vector2(9, -6 + bob), ink, 11.0)
		draw_line(Vector2(-8, -5 + bob), Vector2(8, -5 + bob), Color("e8b86a"), 7.0)
		draw_line(Vector2(-8, -8 + bob), Vector2(8, -8 + bob), Color("a03c2a"), 4.0)
		return
	var color: Color = {"life": Color("d8453c"), "grenades": Color("3f7550")}.get(type, Color("b8862f"))
	var w := float(maxi(Txt.width(LABELS[type]) + 6, 15))
	draw_rect(Rect2(-w / 2.0 - 1, -15 + bob, w + 2, 15), ink)
	draw_rect(Rect2(-w / 2.0, -14 + bob, w, 13), color)
	draw_rect(Rect2(-w / 2.0, -14 + bob, w, 2), color.lightened(0.4))
	Txt.draw(self, LABELS[type], Vector2(0, -13 + bob), Color.WHITE, 1, 1)

extends Node2D

var world: Node2D
var pos := Vector2.ZERO
var kind := "spark"
var text := ""
var radius := 20.0
var life := 0.2
var age := 0.0
var removed := false

func setup(new_kind: String, at: Vector2, new_text := "", new_radius := 20.0) -> void:
	kind = new_kind
	pos = at
	text = new_text
	radius = new_radius
	life = {"spark": 0.12, "puff": 0.25, "boom": 0.45, "word": 1.3}[kind]
	position = pos.round()

func tick(delta: float) -> void:
	age += delta
	life -= delta
	removed = life <= 0.0
	if kind == "word":
		pos.y -= 14.0 * delta
	position = pos.round()
	queue_redraw()

func _draw() -> void:
	match kind:
		"spark":
			for i in 5:
				var d := Vector2.from_angle(i * TAU / 5.0 + age * 20.0)
				draw_line(d * 2.0, d * (4.0 + age * 50.0), Color("fff6b0"), 1.0)
		"puff":
			for i in 4:
				draw_circle(Vector2((i - 1.5) * 4.0 * (1.0 + age * 5.0), -age * 18.0), 3.0 - age * 8.0, Color(0.85, 0.78, 0.7, 0.8))
		"boom":
			var k := age / 0.45
			var r := radius * (0.45 + 0.65 * sqrt(k))
			draw_circle(Vector2.ZERO, r, Color(0.85, 0.27, 0.2, 1.0 - k))
			draw_circle(Vector2(0, -k * 6.0), r * 0.7, Color(1.0, 0.65, 0.2, 1.0 - k))
			draw_circle(Vector2(0, -k * 9.0), r * 0.38 * (1.0 - k), Color("fff6c0"))
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0 + radius)
				draw_rect(Rect2(d * r * (1.0 + k * 0.6) + Vector2(0, k * k * 20.0), Vector2(2, 2)), Color("ffe066"))
		"word":
			Txt.draw(self, text, Vector2.ZERO, Color("ffe066"), 1, 1)

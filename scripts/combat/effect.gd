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
			# Destello inicial, ondas de fuego y humo: todo visual, sin alterar el radio de daño.
			var k := clampf(age / 0.45, 0.0, 1.0)
			var r := radius * (0.25 + 0.75 * sqrt(k))
			draw_circle(Vector2(0, -k * 3.0), r * 0.55, Color(1.0, 0.62, 0.18, 1.0 - k))
			if k < 0.40:
				draw_circle(Vector2.ZERO, r * (0.4 + 0.5 * (1.0 - k)), Color(1.0, 0.93, 0.65, 1.0 - k * 2.0))
			for i in 9:
				var angle := float(i) * TAU / 9.0 + 0.25
				var d := Vector2.from_angle(angle)
				var puff_pos := (d * r * 0.48 + Vector2(0, -k * 8.0)).round()
				var size := maxf(1.0, r * (0.36 - k * 0.13))
				draw_circle(puff_pos, size + 1.0, Color(0.12, 0.07, 0.10, 1.0 - k))
				draw_circle(puff_pos, size, Color(0.74, 0.20 + 0.15 * (1.0 - k), 0.10, 1.0 - k))
				draw_circle(puff_pos * 0.65, size * 0.67, Color(1.0, 0.55 + 0.22 * (1.0 - k), 0.16, 1.0 - k))
			if k > 0.25:
				for i in 5:
					var sx := (float(i) - 2.0) * r * 0.25
					var sy := -r * 0.30 - k * (8.0 + i * 2.0)
					draw_circle(Vector2(roundf(sx), roundf(sy)), r * 0.19, Color(0.23, 0.20, 0.22, (1.0 - k) * 0.7))
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8.0 + 0.4)
				var start := (d * r * (0.8 + k * 0.4)).round()
				draw_line(start, start + (d * (3.0 + 5.0 * (1.0 - k))).round(), Color(1.0, 0.83, 0.32, 1.0 - k), 2.0)
		"word":
			Txt.draw(self, text, Vector2.ZERO, Color("ffe066"), 1, 1)

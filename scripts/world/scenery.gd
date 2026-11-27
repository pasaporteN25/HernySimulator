extends Node2D
## Fondos por zona, cielo con parallax, plataformas y marcas de caída.

var world: Node2D
var layer := "back"  # "back" = cielo (sin cámara) · "near" = escenario (con cámara)
var _tex: Dictionary = {}

func texture(name: String) -> Texture2D:
	if not _tex.has(name):
		var path := "res://assets/backgrounds/%s.png" % name
		if not ResourceLoader.exists(path):
			path = "res://assets/gen/%s.png" % name
		_tex[name] = load(path)
	return _tex[name]

func _draw() -> void:
	if layer == "back":
		draw_texture(texture("sky"), Vector2.ZERO)
		var offset := -fmod(roundf(world.cam_x * 0.25), 768.0)
		for i in 2:
			draw_texture(texture("skyline"), Vector2(offset + i * 768.0, 0))
		return
	var zones: Array = Data.level.zones
	for z: Dictionary in zones:
		var tex := texture(z.bg)
		if z.x < world.cam_x + 400.0 and z.x + tex.get_width() > world.cam_x - 16.0:
			draw_texture(tex, Vector2(z.x, 0))
	for p: Dictionary in Data.level.platforms:
		if p.x < world.cam_x + 400.0 and p.x + p.w > world.cam_x - 16.0:
			_platform(Rect2(p.x, p.y, p.w, 6), p.style)
	for mark: Dictionary in world.marks:
		var k := int(Time.get_ticks_msec() / 90.0) % 2
		draw_rect(Rect2(mark.x - 8 - k, 182, 16 + k * 2, 3), Color(1.0, 0.25, 0.2, 0.85))

func _platform(r: Rect2, style: String) -> void:
	var ink := Color("16101e")
	match style:
		"awning":
			draw_rect(r.grow(1), ink)
			for i in int(r.size.x / 8.0):
				var c := Color("d8453c") if i % 2 == 0 else Color("f4ead2")
				draw_rect(Rect2(r.position.x + i * 8, r.position.y, 8, 6), c)
				draw_rect(Rect2(r.position.x + i * 8 + 1, r.position.y + 6, 6, 3), c.darkened(0.2))
		"balcony":
			draw_rect(r.grow(1), ink)
			draw_rect(r, Color("d9c9a8"))
			draw_rect(Rect2(r.position.x + 4, r.end.y, 5, 7), Color("93847c"))
			draw_rect(Rect2(r.end.x - 9, r.end.y, 5, 7), Color("93847c"))
		"scaffold":
			for x in [r.position.x + 3.0, r.end.x - 5.0]:
				draw_rect(Rect2(x, r.position.y, 2, 184 - r.position.y), Color("55586a"))
			draw_line(Vector2(r.position.x + 4, r.position.y + 6), Vector2(r.end.x - 4, 182), Color("55586a"), 1.0)
			draw_rect(r.grow(1), ink)
			draw_rect(r, Color("b8862f"))
			draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("e8b86a"))
		_:  # cajones de gaseosa apilados
			var rows := int(ceilf((184.0 - r.position.y) / 14.0))
			for row in rows:
				for col in int(r.size.x / 18.0):
					var box := Rect2(r.position.x + col * 18 + (row % 2) * 3, r.position.y + row * 14, 17, minf(13, 184 - r.position.y - row * 14))
					draw_rect(box, ink)
					draw_rect(box.grow(-1), Color("c0423a") if (col + row) % 3 else Color("35588a"))
					draw_rect(Rect2(box.position + Vector2(3, 4), Vector2(11, 2)), ink)

extends Node2D
## Globos de diálogo por encima de todo el escenario.

var world: Node2D

func _draw() -> void:
	if world.banner_time > 0.0:
		return  # no pisar los carteles grandes
	for node in world.npcs + world.hostages:
		if node.bubble == "":
			continue
		var lines := Txt.wrap(node.bubble, 124)
		var w := 0
		for line in lines:
			w = maxi(w, Txt.width(line))
		var h := lines.size() * Txt.LINE + 5
		var x := roundf(clampf(node.pos.x - w / 2.0 - 4, world.cam_x + 3, world.cam_x + 373 - w))
		var y := roundf(maxf(node.pos.y - node.size.y - 24 - h, 34))
		var box := Rect2(x, y, w + 8, h)
		draw_rect(box.grow(1), Color("16101e"))
		draw_rect(box, Color("fff8e8"))
		var tip := roundf(clampf(node.pos.x, x + 6, x + w))
		draw_colored_polygon([Vector2(tip - 4, box.end.y), Vector2(tip + 4, box.end.y), Vector2(tip, box.end.y + 6)], Color("fff8e8"))
		for i in lines.size():
			Txt.draw(self, lines[i], Vector2(x + 4, y + 3 + i * Txt.LINE), Color("2b2340"), 1, 0, false)

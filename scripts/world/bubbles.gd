extends Node2D
## Globos de diálogo por encima de todo el escenario.

var world: Node2D

func _draw() -> void:
	if world.banner_time > 0.0:
		return  # no pisar los carteles grandes
	for node in world.npcs + world.hostages:
		if node.bubble != "":
			_draw_bubble(node, node.bubble, 124)
	if world.boss != null and not world.boss.dying and world.boss.bubble != "":
		_draw_bubble(world.boss, world.boss.bubble, 176)


func _draw_bubble(node: Variant, text: String, max_width: int) -> void:
	var lines := Txt.wrap(text, max_width)
	var w := 0
	for line in lines:
		w = maxi(w, Txt.width(line))
	var h := lines.size() * Txt.LINE + 5
	var box_width := w + 8
	var x := roundf(clampf(node.pos.x - box_width / 2.0, world.cam_x + 3, world.cam_x + 381 - box_width))
	var y := roundf(maxf(node.pos.y - node.size.y - 24 - h, 34))
	var box := Rect2(x, y, box_width, h)
	draw_rect(box.grow(1), Color("16101e"))
	draw_rect(box, Color("fff8e8"))
	var tip := roundf(clampf(node.pos.x, x + 6, box.end.x - 6))
	draw_colored_polygon([Vector2(tip - 4, box.end.y), Vector2(tip + 4, box.end.y), Vector2(tip, box.end.y + 6)], Color("fff8e8"))
	for i in lines.size():
		Txt.draw(self, lines[i], Vector2(x + 4, y + 3 + i * Txt.LINE), Color("2b2340"), 1, 0, false)

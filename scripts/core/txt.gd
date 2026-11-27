extends Node
## Fuente pixel propia (data/font.json). Solo mayúsculas, con tildes y ñ.

const HEIGHT := 9
const LINE := 11

var _atlas: ImageTexture
var _glyphs: Dictionary = {}  # char -> Rect2 dentro del atlas

func _ready() -> void:
	var font: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/font.json"))
	var total := 0
	for ch: String in font:
		total += str(font[ch][0]).length() + 1
	var image := Image.create_empty(total, HEIGHT, false, Image.FORMAT_RGBA8)
	var x := 0
	for ch: String in font:
		var rows: Array = font[ch]
		var w := str(rows[0]).length()
		for y in HEIGHT:
			for i in w:
				if rows[y][i] == "1":
					image.set_pixel(x + i, y, Color.WHITE)
		_glyphs[ch] = Rect2(x, 0, w, HEIGHT)
		x += w + 1
	_atlas = ImageTexture.create_from_image(image)

func width(text: String, scale := 1) -> int:
	var w := 0
	for ch in text:
		w += int(_glyphs.get(ch, _glyphs[" "]).size.x) + 1
	return maxi(w - 1, 0) * scale

## align: 0 izquierda, 1 centro, 2 derecha
func draw(ci: CanvasItem, text: String, pos: Vector2, color := Color.WHITE, scale := 1, align := 0,
		with_shadow := true) -> void:
	var x := pos.x - width(text, scale) * align * 0.5
	var at := Vector2(roundf(x), roundf(pos.y))
	var shadow := Color(0.07, 0.03, 0.1, color.a)
	for ch in text:
		var src: Rect2 = _glyphs.get(ch, _glyphs[" "])
		var size := src.size * scale
		if with_shadow:
			ci.draw_texture_rect_region(_atlas, Rect2(at + Vector2(scale, scale), size), src, shadow)
		ci.draw_texture_rect_region(_atlas, Rect2(at, size), src, color)
		at.x += size.x + scale

func wrap(text: String, max_width: int, scale := 1) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" ", false):
		var candidate := word if line == "" else line + " " + word
		if line != "" and width(candidate, scale) > max_width:
			lines.append(line)
			line = word
		else:
			line = candidate
	if line != "":
		lines.append(line)
	return lines

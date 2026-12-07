extends RefCounted
## Dibujo de personajes. Cuerpo = hoja de animación; cara = imagen aparte pegada al cuello.
## Arte final: assets/characters/<id>/head.png (cara) y/o sheet.png (cuerpo). Ver docs/ASSETS.md.

const FPS := {"idle": 3.0, "run": 13.0, "jump": 5.0, "crouch": 3.0, "die": 9.0, "tied": 4.0}

static var _anchors: Dictionary = {}
static var _textures: Dictionary = {}

static func _find(paths: Array) -> Texture2D:
	for path: String in paths:
		if not _textures.has(path):
			_textures[path] = load(path) if ResourceLoader.exists(path) else null
		if _textures[path] != null:
			return _textures[path]
	return null

static func head(id: String) -> Texture2D:
	return _find(["res://assets/characters/%s/head_recut.png" % id, "res://assets/characters/%s/head.png" % id, "res://assets/gen/heads/%s.png" % id])

static func draw(ci: CanvasItem, game: Dictionary, id: String, anim: String, t: float,
		facing: int, origin := Vector2.ZERO, tint := Color.WHITE, scale := 1) -> void:
	if _anchors.is_empty():
		_anchors = JSON.parse_string(FileAccess.get_file_as_string("res://assets/gen/bodies/anchors.json"))
	var info: Dictionary = _anchors.anims[anim]
	var count := int(info.frames)
	var frame := int(t * FPS[anim])
	frame = mini(frame, count - 1) if anim in ["die", "jump"] else frame % count
	var fw := int(_anchors.frame[0])
	var fh := int(_anchors.frame[1])
	var custom := "res://assets/characters/%s/sheet.png" % id
	var sheet := _find([custom, "res://assets/gen/bodies/%s.png" % game.characters[id].body])
	ci.draw_set_transform(origin, 0.0, Vector2(facing * scale, scale))
	ci.draw_texture_rect_region(sheet, Rect2(-fw / 2.0, -fh, fw, fh),
		Rect2(frame * fw, int(info.row) * fh, fw, fh), tint)
	# Una hoja propia ya trae la cabeza, salvo que además exista head.png.
	var own_head := "res://assets/characters/%s/head.png" % id
	if _textures.get(custom) == null or ResourceLoader.exists(own_head) or ResourceLoader.exists("res://assets/characters/%s/head_recut.png" % id):
		var face := head(id)
		if face != null:
			var neck: Array = info.neck[frame]
			var at := Vector2(neck[0] - fw / 2.0 - floorf(face.get_width() / 2.0) + 1,
				neck[1] - fh - face.get_height() + 3)
			ci.draw_texture(face, at, tint)
	ci.draw_set_transform(Vector2.ZERO)

const DANCE_FRAMES := 12
const DANCE_FPS := 6.5

## Baile propio de un personaje (assets/characters/<id>/dance.png: tira de cuadros de 40x48).
## Devuelve false si no existe, para que quien llama dibuje otra animación.
static func dance(ci: CanvasItem, id: String, t: float, facing: int, origin := Vector2.ZERO,
		tint := Color.WHITE, scale := 1) -> bool:
	var strip := _find(["res://assets/characters/%s/dance.png" % id])
	if strip == null:
		return false
	var fw := strip.get_width() / DANCE_FRAMES
	var fh := strip.get_height()
	var frame := int(t * DANCE_FPS) % DANCE_FRAMES
	ci.draw_set_transform(origin, 0.0, Vector2(facing * scale, scale))
	ci.draw_texture_rect_region(strip, Rect2(-fw / 2.0, -fh, fw, fh), Rect2(frame * fw, 0, fw, fh), tint)
	ci.draw_set_transform(Vector2.ZERO)
	return true

extends Node
## Carga los JSON de datos. Todo texto admite {id_de_personaje} (ej: {hero1}).

var game: Dictionary = {}
var level: Dictionary = {}

func _ready() -> void:
	game = _read("res://data/game.json")
	level = _read("res://data/level_01.json")

func _read(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_error("JSON inválido: " + path)
		return {}
	return parsed

func fmt(text: String) -> String:
	for id: String in game.characters:
		text = text.replace("{%s}" % id, str(game.characters[id].name))
	return text.to_upper()

func char_name(id: String) -> String:
	return str(game.characters.get(id, {}).get("name", id)).to_upper()

func diff(key: String) -> Variant:
	return game.difficulty[key]

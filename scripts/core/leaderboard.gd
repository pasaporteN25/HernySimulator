extends RefCounted
## Récords locales: cinco puntajes individuales, guardados en user://.

const PATH := "user://leaderboard.json"
const LIMIT := 5
const ALPHABET := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
var entries: Array = []
var path := PATH

func load_scores() -> void:
	entries.clear()
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var raw: Variant = JSON.parse_string(file.get_as_text())
	if not raw is Array:
		return
	for item: Variant in raw:
		if not item is Dictionary or not item.has("name") or not item.has("score"):
			continue
		if not (item.score is int or item.score is float):
			continue
		var name := clean_name(str(item.name))
		var value := int(item.score)
		if name != "" and value >= 0:
			entries.append({"name": name, "score": value})
	_sort_and_trim()

func clean_name(value: String) -> String:
	var result := ""
	for c in value.to_upper():
		if ALPHABET.contains(c):
			result += c
			if result.length() == 10:
				break
	return result

func qualifies(score: int) -> bool:
	return score >= 0 and (entries.size() < LIMIT or score > int(entries.back().score))

func add_score(value: String, score: int) -> bool:
	var name := clean_name(value)
	if name.is_empty() or not qualifies(score):
		return false
	var previous := entries.duplicate(true)
	entries.append({"name": name, "score": score})
	_sort_and_trim()
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		entries = previous
		push_warning("No se pudieron guardar los récords locales.")
		return false
	file.store_string(JSON.stringify(entries))
	return true

func _sort_and_trim() -> void:
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.score) > int(b.score))
	if entries.size() > LIMIT:
		entries.resize(LIMIT)

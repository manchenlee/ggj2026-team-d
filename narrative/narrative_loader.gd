class_name NarrativeLoader
extends RefCounted

var prologue: Dictionary
var day_one: Dictionary
var day_two_wake: Dictionary
var dreams: Dictionary
var miracles: Dictionary
var endings: Dictionary
var ui: Dictionary
var ids := {}


static func texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if path.begins_with("res://") and ResourceLoader.exists(path, "Texture2D"):
		var asset := load(path) as Texture2D
		if asset:
			return asset
	push_warning("ART_MISSING: " + path)
	return null


func daily(table: Dictionary, game: GameManager) -> Dictionary:
	return table[game.route][str(game.day)][game.result]


func load_all() -> bool:
	ids.clear()
	prologue = _read("prologue")
	day_one = _read("day_one")
	day_two_wake = _read("day_two_wake")
	dreams = _read("dreams")
	miracles = _read("miracles")
	endings = _read("endings")
	ui = _read("ui")
	for key in (
		GameManager.ROUTES + GameManager.RESULTS + ["day", "good", "bad", "offer", "miracle"]
	):
		if not _text(ui, key):
			return _invalid("ui/" + key)
	if not _valid_prologue():
		return _invalid("prologue")
	if not _identified_dialogue(day_two_wake):
		return _invalid("day_two_wake")
	return _load_day_one() and _valid_routes()


func _load_day_one() -> bool:
	for key in ["intro", "good", "bad", "bedtime"] + GameManager.ROUTES:
		if not _identified_dialogue(_child(day_one, key)):
			return _invalid("day_one/" + key)
	for choice in ["good", "bad"]:
		if day_one[choice].dialogue.size() != 5:
			return _invalid("day_one/" + choice)
	for route in GameManager.ROUTES:
		if not dreams.has(route) or not dreams[route] is Dictionary:
			return _invalid("dreams/" + route)
		dreams[route]["1"] = {"positive": day_one[route], "negative": day_one[route]}
	return true


func _valid_routes() -> bool:
	for route in GameManager.ROUTES:
		for suffix in ["_good", "_bad"]:
			if not _dialogue(_child(endings, route + suffix)):
				return _invalid("endings/" + route + suffix)
		for day in range(1, 6):
			for result in GameManager.RESULTS:
				var key := "%s/%s/%s" % [route, day, result]
				if not _dialogue(_branch(dreams, route, str(day), result)):
					return _invalid("dreams/" + key)
				if not _objects(_branch(miracles, route, str(day), result)):
					return _invalid("miracles/" + key)
	return true


func _valid_prologue() -> bool:
	var branches := _child(prologue, "branches")
	var choices := _child(prologue, "choices")
	var routes := _child(prologue, "routes")
	var sections := [prologue]
	for action in GameManager.ACTIONS:
		if not _text(choices, action) or not branches.get(action) is Array:
			return _invalid("prologue/" + action)
		sections.append({"dialogue": branches[action]})
	for route in GameManager.ROUTES:
		if not _text(routes, route):
			return _invalid("prologue/routes/" + route)
	for section in sections:
		if not _identified_dialogue(section):
			return false
	return true


func _identified_dialogue(section: Dictionary) -> bool:
	if not _dialogue(section):
		return false
	for line in section.dialogue:
		if not _text(line, "id") or ids.has(line.id):
			return _invalid("dialogue/" + str(line.get("id")))
		ids[line.id] = true
	return true


func _read(id: String) -> Dictionary:
	var path := "res://data/%s.json" % id
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) == OK and parser.data is Dictionary:
		return parser.data
	push_error(
		"JSON_INVALID %s:%s %s" % [path, parser.get_error_line(), parser.get_error_message()]
	)
	return {}


func _invalid(key: String) -> bool:
	push_error("CONTENT_INVALID: " + key)
	return false


func _child(parent: Dictionary, key: String) -> Dictionary:
	return parent[key] if parent.get(key) is Dictionary else {}


func _branch(table: Dictionary, route: String, day: String, result: String) -> Dictionary:
	return _child(_child(_child(table, route), day), result)


func _text(item: Dictionary, key: String) -> bool:
	return item.get(key) is String and not item[key].strip_edges().is_empty()


func _dialogue(entry: Dictionary) -> bool:
	if not entry.get("dialogue") is Array or entry.dialogue.is_empty():
		return false
	for line in entry.dialogue:
		if not line is Dictionary or not _text(line, "text") or not line.get("speaker") is String:
			return false
		for field in ["background", "portrait"]:
			if not line.get(field, "") is String:
				return false
			texture(line.get(field, ""))
	return true


func _objects(entry: Dictionary) -> bool:
	if not entry.get("objects") is Array or entry.objects.is_empty():
		return false
	for item in entry.objects:
		if not item is Dictionary or not _text(item, "id") or ids.has(item.id):
			return false
		ids[item.id] = true
		if not _text(item, "placeholder_label") or not item.get("texture", "") is String:
			return false
		var pos: Variant = item.get("position")
		if not pos is Array or pos.size() != 2 or not pos[0] is float or not pos[1] is float:
			return false
		texture(item.get("texture", ""))
	return true

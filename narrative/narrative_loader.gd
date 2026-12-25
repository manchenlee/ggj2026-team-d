class_name NarrativeLoader
extends RefCounted

var prologue: Dictionary
var day_one: Dictionary
var day_two_wake: Dictionary
var later: Dictionary
var dreams: Dictionary
var miracles: Dictionary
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


func offering_lines(game: GameManager) -> Array:
	if game.day == 1:
		if game.phase == GameManager.Phase.REQUEST_OFFERING:
			return day_one.intro.dialogue
		var branch: Array = day_one[game.offering].dialogue
		if game.phase == GameManager.Phase.PRESENT_OFFERING:
			return branch.slice(0, 1)
		return branch.slice(1) + day_one.bedtime.dialogue
	var common: Dictionary = later.common[str(game.day)]
	if game.phase == GameManager.Phase.REQUEST_OFFERING:
		return common.intro
	if game.phase == GameManager.Phase.PRESENT_OFFERING:
		return common[game.offering + "_before"]
	var bedtime: Array = common.bedtime if game.day == 2 else common[game.result]
	return common[game.offering + "_after"] + bedtime


func route_lines(game: GameManager, event: String, result: String) -> Array:
	var parts: Dictionary = later[game.route][event]
	var lines: Array = parts.intro + parts[result]
	var selected := []
	for line in lines:
		if not line.has("requires_reality_2") or line.requires_reality_2 == game.history[0]:
			selected.append(line)
	return selected


func dream_lines(game: GameManager) -> Array:
	var branch := game.dream_result()
	if game.day in [2, 3] and later[game.route].has("dream_" + str(game.day)):
		return route_lines(game, "dream_" + str(game.day), branch)
	return dreams[game.route][str(game.day)][branch].dialogue


func ending_lines(game: GameManager) -> Array:
	return route_lines(game, "ending", game.ending_result()).slice(0, -1)


func ending_caption(game: GameManager) -> String:
	var marker: Dictionary = later[game.route].ending[game.ending_result()].back()
	return marker.text.replace("——", "")


func load_all() -> bool:
	ids.clear()
	prologue = _read("prologue")
	day_one = _read("day_one")
	day_two_wake = _read("day_two_wake")
	later = _read("later_days")
	dreams = _read("dreams")
	miracles = _read("miracles")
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
	return _load_day_one() and _valid_later_days() and _valid_routes()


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


func _valid_later_days() -> bool:
	for day in ["2", "3"]:
		var common := _child(_child(later, "common"), day)
		var keys := ["intro", "good_before", "good_after", "bad_before", "bad_after"]
		keys.append_array(["bedtime"] if day == "2" else ["wake", "positive", "negative"])
		for key in keys:
			if not _identified_dialogue({"dialogue": common.get(key)}):
				return _invalid("later_days/common/" + day + "/" + key)
	for route in GameManager.ROUTES:
		var events := ["reality_2", "reality_3", "ending"]
		if route != "wealth":
			events.append_array(["dream_2", "dream_3"])
		for event in events:
			var parts := _child(_child(later, route), event)
			for key in ["intro", "positive", "negative"]:
				var lines: Variant = parts.get(key)
				if key == "intro" and lines is Array and lines.is_empty():
					continue
				if not _identified_dialogue({"dialogue": lines}):
					return _invalid("later_days/" + route + "/" + event + "/" + key)
				if event == "ending" and key != "intro":
					var marker: Dictionary = lines.back()
					if not marker.text.contains("結局——\n——") or not marker.text.contains("END"):
						return _invalid(marker.id)
				for line in lines:
					if line.get("requires_reality_2", "") not in GameManager.RESULTS + [""]:
						return _invalid(line.id)
	return true


func _valid_routes() -> bool:
	for route in GameManager.ROUTES:
		for day in range(1, 6):
			for result in GameManager.RESULTS:
				var key := "%s/%s/%s" % [route, day, result]
				if not _dialogue(_branch(dreams, route, str(day), result)):
					return _invalid("dreams/" + key)
				# Both outcomes share the introduction in the wealth dream snapshot.
				if route == "wealth" and day in [2, 3]:
					for line in dreams[route][str(day)][result].dialogue:
						if not _text(line, "id"):
							return _invalid("dreams/" + key)
						ids[line.id] = true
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

extends SceneTree

const PHASE := GameManager.Phase

var main: Node
var game: GameManager
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _press(screen: String, id: String) -> void:
	var button: Button = main.get_node(screen).get_node("%" + id)
	_check(button.is_visible_in_tree() and not button.disabled, "Unavailable: " + id)
	button.pressed.emit()


func _read(lines: Array) -> void:
	for line in lines:
		_check(main.get_node("narrative").get_node("%words").text == line.text, line.text)
		_press("narrative", "advance")


func _run() -> void:
	main = preload("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	game = main.game
	if game == null:
		quit(1)
		return
	_test_rng()
	game.config.debug_enabled = true
	for days in [3, 5]:
		game.config.total_days = days
		for route in GameManager.ROUTES:
			for good in [true, false]:
				_play(route, good)
	print("12 playthroughs, failures: ", failures)
	quit(int(failures > 0))


func _test_rng() -> void:
	var settings := GameConfig.new()
	settings.total_days = 0
	_check(not settings.is_valid(), "Invalid day count accepted")
	settings.total_days = 3
	var roller := Divination.new()
	for offering in ["good", "bad"]:
		roller.rng.seed = 42
		var wins := 0
		for i in 10000:
			wins += int(roller.roll(offering, settings) == "success")
		var expected := (
			settings.good_probability if offering == "good" else settings.bad_probability
		)
		_check(absf(float(wins) / 10000 - expected) < 0.02, offering)


func _play(route: String, good: bool) -> void:
	var story: NarrativeLoader = main.story
	_press("title", "start")
	_check(game.history.is_empty() and game.route == "" and game.day == 1, "Reset")
	_read(story.prologue.dialogue)
	_press("route_selection", route)
	game.choose_route("invalid")
	for day in range(1, game.config.total_days + 1):
		_check(game.day == day and game.offering == "" and game.phase == PHASE.OFFERING, "Day")
		game.roll()
		_check(game.result == "", "Early roll")
		_press("altar", "bad" if good else "good")
		game.offer("good" if good else "bad")
		game.enter_dream()
		_check(game.offering == ("bad" if good else "good"), "Offering overwritten")
		var result := "success" if (day % 2 == 1) == good else "failure"
		game.divination.forced_result = result
		_press("altar", "roll")
		game.roll()
		_check(game.history.size() == day and game.result == result, "Roll")
		_press("altar", "proceed")
		_read(story.dreams[route][str(day)][result].dialogue)
		var objects: Node = main.get_node("altar").get_node("%objects")
		var expected: Array = story.miracles[route][str(day)][result].objects
		_check(game.day == day and objects.get_child_count() == expected.size(), "Miracle")
		for item in expected:
			_check(objects.get_node(item.id).is_visible_in_tree(), item.id)
		_press("altar", "finish")
		game.finish_miracle()
	var ending := route + ("_good" if good else "_bad")
	_check(game.phase == PHASE.ENDING and game.ending_id() == ending, ending)
	_read(story.endings[ending].dialogue)
	_check(game.phase == PHASE.TITLE, "Title")

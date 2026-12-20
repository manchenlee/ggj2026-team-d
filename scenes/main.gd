extends MarginContainer

const BAD_END_IDS := ["prologue_burn_end", "prologue_eat_end"]
const PHASE := GameManager.Phase

const DAY_ONE_MUSIC := {
	"lust": preload("res://assets/audio/bgm/shallow_night_blue.ogg"),
	"wealth": preload("res://assets/audio/bgm/yume_no_youna_jikan.ogg"),
	"power": preload("res://assets/audio/bgm/noel.ogg"),
}
const DAY_TWO_MORNING := preload("res://assets/audio/bgm/asa_no_machinami.ogg")

const DAY_ONE_BACKGROUNDS := {
	"wealth": preload("res://assets/backgrounds/dream_d1_wealth.png"),
	"power": preload("res://assets/backgrounds/dream_d1_power.png"),
	"lust": preload("res://assets/backgrounds/dream_d1_lust.png"),
}

@export var settings: GameConfig = preload("res://config/game_config.tres")
var game: GameManager
var story := NarrativeLoader.new()


func _ready() -> void:
	if not settings.is_valid() or not story.load_all():
		push_error("BOOT_INVALID: check config/game_config.tres and data/*.json")
		$error.show()
		return
	$backdrop/pattern.texture = preload("res://scenes/navy_ui.gd").install(self, $narrative)
	game = GameManager.new(settings.duplicate())
	game.changed.connect(_on_game_changed)
	$title.get_node("%start").pressed.connect(game.start)
	for action in GameManager.ACTIONS:
		var button: Button = $narrative.get_node("%" + action)
		button.text = story.prologue.choices[action]
		button.pressed.connect(game.choose_action.bind(action))
	for route in GameManager.ROUTES:
		var button: Button = $narrative.get_node("%" + route)
		button.text = story.prologue.routes[route]
		button.pressed.connect(game.choose_route.bind(route))
	$narrative.completed.connect(_on_dialogue_completed)
	$altar.offered.connect(game.offer)
	$altar.rolled.connect(game.roll)
	$altar.dream_requested.connect(game.enter_dream)
	$altar.miracle_finished.connect(game.finish_miracle)
	set_process_unhandled_key_input(OS.is_debug_build() and settings.debug_enabled)
	if is_processing_unhandled_key_input():
		var menu := preload("res://scenes/debug_jump.gd").new()
		menu.name = "debug_jump"
		add_child(menu)
		menu.setup(game, story.ui)
		menu.jump_requested.connect(_on_debug_jump)
	_render()


func _on_debug_jump(route: String, day: int, ending: String) -> void:
	$altar.clear_objects()
	game.debug_jump(route, day, ending)


func _on_dialogue_completed(source: GameManager.Phase) -> void:
	if source == PHASE.PROLOGUE_BRANCH:
		var branch: Array = story.prologue.branches[game.prologue_action]
		if branch.back().get("id") in BAD_END_IDS:
			$black_fade.show_bad_end()
			await $black_fade.finished
	game.finish_dialogue(source)


func _on_game_changed() -> void:
	if (
		game.phase in [PHASE.DREAM, PHASE.WAKE]
		or (game.phase == PHASE.MIRACLE and game.day > 2)
		or (game.phase == PHASE.ENDING and $narrative.source == PHASE.DREAM and $narrative.visible)
	):
		# Keep the first line of dialogue paused until the curtain clears.
		$narrative.process_mode = Node.PROCESS_MODE_DISABLED
		$black_fade.play(_render)
		await $black_fade.finished
		$narrative.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		_render()


func _render() -> void:
	_update_music()
	$title.visible = game.phase == PHASE.TITLE
	var choosing_route := game.phase == PHASE.ROUTE_SELECTION
	$narrative.visible = (
		game.phase
		in [
			PHASE.PROLOGUE,
			PHASE.PROLOGUE_CHOICE,
			PHASE.PROLOGUE_BRANCH,
			PHASE.ROUTE_SELECTION,
			PHASE.REQUEST_OFFERING,
			PHASE.PRESENT_OFFERING,
			PHASE.OFFERING_REPLY,
			PHASE.DREAM,
			PHASE.WAKE,
			PHASE.REALITY,
			PHASE.ENDING
		]
	)
	$narrative.get_node("%actions").visible = choosing_route or game.phase == PHASE.PROLOGUE_CHOICE
	for action in GameManager.ACTIONS:
		$narrative.get_node("%" + action).visible = not choosing_route
	for route in GameManager.ROUTES:
		$narrative.get_node("%" + route).visible = choosing_route
	$altar.visible = (
		game.phase in [PHASE.OFFERING, PHASE.PRESENT_OFFERING, PHASE.DIVINATION, PHASE.MIRACLE]
	)
	if $altar.visible:
		$altar.render(game, story.ui)
	else:
		$altar/environment.visible = $title.visible
	match game.phase:
		PHASE.PROLOGUE:
			$altar.clear_objects()
			$narrative.play(story.prologue.dialogue, game.phase)
		PHASE.PROLOGUE_BRANCH:
			var branch: Array = story.prologue.branches[game.prologue_action]
			if branch.back().get("id") in BAD_END_IDS:
				branch = branch.slice(0, -1)
			$narrative.play(branch, game.phase)
		PHASE.REQUEST_OFFERING, PHASE.PRESENT_OFFERING, PHASE.OFFERING_REPLY:
			$narrative.play(story.offering_lines(game), game.phase)
		PHASE.DREAM:
			var backdrop: Texture2D = DAY_ONE_BACKGROUNDS.get(game.route) if game.day == 1 else null
			$narrative.play(story.dream_lines(game), game.phase, backdrop)
		PHASE.WAKE:
			var wake: Array = (
				story.day_two_wake.dialogue if game.day == 1 else story.later.common["3"].wake
			)
			$narrative.play(wake, game.phase)
		PHASE.REALITY:
			var event := "reality_" + str(game.day + 1)
			$narrative.play(story.route_lines(game, event, game.result), game.phase)
		PHASE.MIRACLE:
			$altar.display_objects(
				story.daily(story.miracles, game).objects, game.config.replace_miracles
			)
		PHASE.ENDING:
			$narrative.play(story.ending_lines(game), game.phase)


func _update_music() -> void:
	var track: AudioStream
	if game.day == 1 and game.phase == PHASE.DREAM:
		track = DAY_ONE_MUSIC.get(game.route)
	elif game.day == 1 and game.phase in [PHASE.WAKE, PHASE.REALITY, PHASE.MIRACLE]:
		track = DAY_TWO_MORNING
	elif (
		game.day == 2
		and (
			game.phase
			in [
				PHASE.REQUEST_OFFERING,
				PHASE.OFFERING,
				PHASE.PRESENT_OFFERING,
				PHASE.DIVINATION,
				PHASE.OFFERING_REPLY
			]
		)
	):
		track = DAY_TWO_MORNING
	var player: AudioStreamPlayer = $bgm
	if player.stream == track:
		return
	player.stop()
	player.stream = track
	if track:
		player.play()


func _unhandled_key_input(event: InputEvent) -> void:
	if not game or not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_1:
			game.divination.forced_result = "positive"
		KEY_2:
			game.divination.forced_result = "negative"
		KEY_0:
			game.divination.forced_result = ""
		KEY_3, KEY_5:
			if game.phase == PHASE.TITLE:
				game.config.total_days = 3 if event.keycode == KEY_3 else 5
		KEY_I:
			pass
		_:
			return
	print(
		"RUN_STATE ",
		[
			game.route,
			game.day,
			game.config.total_days,
			PHASE.keys()[game.phase],
			game.history,
			game.divination.forced_result
		]
	)

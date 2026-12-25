extends MarginContainer

const BAD_END_IDS := ["prologue_burn_end", "prologue_eat_end"]
const PHASE := GameManager.Phase

const ROUTE_MUSIC := {
	"lust": preload("res://assets/audio/bgm/shallow_night_blue.ogg"),
	"wealth": preload("res://assets/audio/bgm/yume_no_youna_jikan.ogg"),
	"power": preload("res://assets/audio/bgm/noel.ogg"),
}
const TITLE_MUSIC := preload("res://assets/audio/bgm/antan.ogg")
const DAILY_MUSIC := preload("res://assets/audio/bgm/asa_no_machinami.ogg")

const DIVINATION_MUSIC := preload("res://assets/audio/bgm/dark_slow_to_beat.ogg")
const MEMORY := preload("res://assets/audio/bgm/breath_tenderly.ogg")
const CONFLICT := preload("res://assets/audio/bgm/rise_of_will.ogg")
const THREAT := preload("res://assets/audio/bgm/tetsuya_ake_no_iraira_kibun.ogg")
const THREAT_TRIM_DB := -6.0
const MUSIC_CUES := {
	"day_one_intro_request": DIVINATION_MUSIC,
	"day_2_intro_01": DIVINATION_MUSIC,
	"day_3_intro_02": DIVINATION_MUSIC,
	"lust_reality_3_positive_03": MEMORY,
	"lust_dream_3_intro_03": CONFLICT,
	"lust_dream_3_positive_15": MEMORY,
	"power_dream_2_negative_11": THREAT,
	"power_dream_3_positive_10": MEMORY,
	"power_dream_3_negative_07": THREAT,
	"power_ending_negative_05": THREAT,
}

@export var settings: GameConfig = preload("res://config/game_config.tres")
@export_range(0.1, 5.0, 0.1) var music_fade_duration := 0.8
var game: GameManager
var story := NarrativeLoader.new()
var music_player: AudioStreamPlayer
var _music_fades: Dictionary[AudioStreamPlayer, Tween] = {}

@onready var _music_gain: float = $bgm.volume_linear


func _ready() -> void:
	if not settings.is_valid() or not story.load_all():
		push_error("BOOT_INVALID: check config/game_config.tres and data/*.json")
		$error.show()
		return
	$backdrop/pattern.texture = preload("res://scenes/navy_ui.gd").install(self, $narrative)
	game = GameManager.new(settings.duplicate())
	game.changed.connect(_on_game_changed)
	$title.start_requested.connect(game.start)
	$credits.bind_start($title.get_node("%start"))
	for action in GameManager.ACTIONS:
		var button: Button = $narrative.get_node("%" + action)
		button.text = story.prologue.choices[action]
		button.pressed.connect($sfx.play_ui)
		button.pressed.connect(game.choose_action.bind(action))
	for route in GameManager.ROUTES:
		var button: Button = $narrative.get_node("%" + route)
		button.text = story.prologue.routes[route]
		button.pressed.connect($sfx.play_ui)
		button.pressed.connect(game.choose_route.bind(route))
	$narrative.line_shown.connect(_on_line_shown)
	$narrative.line_shown.connect($sfx.on_line_shown)
	$narrative.completed.connect(_on_dialogue_completed)
	$altar.offered.connect(game.offer)
	$altar.offered.connect($sfx.on_offered)
	$narrative.manual_advance.connect($sfx.play_ui.bind($sfx.ADVANCE))
	$narrative.history_closed.connect($sfx.play_ui.bind($sfx.CANCEL))
	$credits.closed.connect($sfx.play_ui.bind($sfx.CANCEL))
	$title.start_requested.connect($sfx.play_ui)
	$altar.dream_requested.connect($sfx.play_ui)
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
	var caption := ""
	if source == PHASE.PROLOGUE_BRANCH:
		var branch: Array = story.prologue.branches[game.prologue_action]
		if branch.back().get("id") in BAD_END_IDS:
			caption = branch.back().text.get_slice("\n", 1).replace("——", "")
	elif source == PHASE.ENDING:
		caption = story.ending_caption(game)
	if not caption.is_empty():
		$black_fade.show_ending(caption)
		await $black_fade.finished
	game.finish_dialogue(source)


func _on_game_changed() -> void:
	$sfx.on_game_changed(game)
	if (
		game.phase in [PHASE.DREAM, PHASE.WAKE]
		or (game.phase == PHASE.MIRACLE and game.day > 2)
		or (game.phase == PHASE.ENDING and $narrative.source == PHASE.DREAM and $narrative.visible)
	):
		# Keep the first line paused until the eyes refocus.
		$narrative.process_mode = Node.PROCESS_MODE_DISABLED
		$eyelid_transition.play(_render, game.phase != PHASE.DREAM)
		await $eyelid_transition.finished
		$narrative.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		_render()


func _render() -> void:
	_update_music()
	$title.visible = game.phase == PHASE.TITLE
	$credits.visible = $title.visible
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
		PHASE.TITLE:
			$narrative.reset_background()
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
			$narrative.play(story.dream_lines(game), game.phase)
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
	match game.phase:
		PHASE.TITLE:
			track = TITLE_MUSIC
		PHASE.PROLOGUE_BRANCH:
			track = DIVINATION_MUSIC if game.prologue_action == "cast" else THREAT
		PHASE.REQUEST_OFFERING:
			# Keep the previous track through narration until the divination blocks speak.
			return
		PHASE.ROUTE_SELECTION, PHASE.OFFERING, PHASE.PRESENT_OFFERING, PHASE.DIVINATION:
			track = DIVINATION_MUSIC
		PHASE.DREAM, PHASE.ENDING:
			track = ROUTE_MUSIC[game.route]
		_:
			track = DAILY_MUSIC
	_play_music(track)


func _on_line_shown(id: String) -> void:
	if id == "power_ending_negative_09":
		$sfx.silence()
		music_player = null
		# Rapid advances can leave both sides of a crossfade playing.
		for player in _music_fades.keys():
			_music_fades[player].kill()
			_stop_music(player)
	elif MUSIC_CUES.has(id):
		_play_music(MUSIC_CUES[id])


func _play_music(track: AudioStream) -> void:
	if music_player and music_player.stream == track:
		return
	if music_player:
		_fade_music(music_player, 0.0)
		music_player = null
	if not track:
		return

	# Reverse an unfinished fade when fast dialogue returns to the same track.
	for player in _music_fades:
		if player.stream == track:
			music_player = player
			break
	if not music_player:
		music_player = $bgm
		if _music_fades.has(music_player):
			music_player = $bgm.duplicate()
			add_child(music_player)
		music_player.stream = track
		music_player.volume_linear = 0.0
		music_player.play()
	var trim := db_to_linear(THREAT_TRIM_DB) if track == THREAT else 1.0
	_fade_music(music_player, _music_gain * trim)


func _fade_music(player: AudioStreamPlayer, gain: float) -> void:
	if _music_fades.has(player):
		_music_fades[player].kill()
	var fade := create_tween()
	_music_fades[player] = fade
	fade.tween_property(player, "volume_linear", gain, music_fade_duration)
	if gain == 0.0:
		fade.tween_callback(_stop_music.bind(player))


func _stop_music(player: AudioStreamPlayer) -> void:
	_music_fades.erase(player)
	player.stop()
	player.stream = null
	if player != $bgm:
		player.queue_free()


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

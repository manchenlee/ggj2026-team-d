extends SceneTree

const COMMON := preload("res://tests/common_checks.gd")
const TOUCH := preload("res://tests/touch_input.gd")
const MAIN_SCENE := preload("res://scenes/main.tscn")
const PHASE := GameManager.Phase

var main: Node
var game: GameManager
var failures := 0
var filter_checks := preload("res://tests/filter_checks.gd").new(self)


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)


func _check_sheet(picture: TextureRect) -> void:
	var frame := picture.texture as AtlasTexture
	_check(frame != null, "Missing sheet on " + picture.name)
	if frame == null:
		return
	_check(frame.region.size * Vector2(3, 1) == frame.atlas.get_size(), "Three equal frames")
	var step: float = 1.0 / picture.get("frames_per_second")
	for index in [1, 2, 0]:
		picture.call("_process", step)
		_check(frame.region.position.x == index * frame.region.size.x, "Loop " + picture.name)


func _press(screen: String, id: String) -> void:
	var button: Button = main.get_node(screen).get_node("%" + id)
	_check(button.is_visible_in_tree() and not button.disabled, "Unavailable: " + id)
	button.pressed.emit()


func _click(position: Vector2) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = position
	click.pressed = true
	root.push_input(click, true)
	click.pressed = false
	root.push_input(click, true)


func _check_hand_position(hand: TextureRect) -> void:
	_check(
		hand.get_global_rect().get_center().x == main.get_global_rect().get_center().x,
		"Horizontally centered hand"
	)
	_check(
		hand.get_global_rect().end.y - 11 == main.get_global_rect().end.y,
		"Hand at bottom excluding transparent padding"
	)


func _test_music_fade() -> void:
	main.music_fade_duration = 0.3
	main._play_music(null)
	await create_timer(0.4).timeout
	main._play_music(main.DAILY_MUSIC)
	var first: AudioStreamPlayer = main.music_player
	_check(is_zero_approx(first.volume_linear), "Music starts silent")
	await create_timer(0.4).timeout
	var gain := first.volume_linear
	main._play_music(main.MEMORY)
	var second: AudioStreamPlayer = main.music_player
	await create_timer(0.12).timeout
	_check(first.volume_linear > 0 and first.volume_linear < gain, "Old track fades out")
	_check(second.volume_linear > 0 and second.volume_linear < gain, "New track fades in")
	main._play_music(main.DAILY_MUSIC)
	_check(main.music_player == first, "Reuse fading track")
	await create_timer(0.4).timeout
	_check(not is_instance_valid(second) and first.playing, "Only resumed track remains")
	main._play_music(null)
	await create_timer(0.4).timeout
	_check(not first.playing, "Stop after fade to silence")


func _check_effect(effect: String) -> void:
	var player: AudioStreamPlayer = main.get_node("sfx/ui" if effect == "confirm" else "sfx")
	_check(player.playing and player.bus == &"SFX", "Play effect " + effect)
	var file := player.stream.resource_path.get_file() if player.stream else ""
	_check(file == effect + ".mp3", effect)


func _check_music(track: String) -> void:
	var player: AudioStreamPlayer = main.music_player
	_check(player.playing and player.stream.loop, "Looping music " + track)
	_check(player.stream.resource_path.ends_with("/%s.ogg" % track), "Playing " + track)


func _read(lines: Array, hide_at: String = "") -> void:
	var holding := not hide_at.is_empty()
	var white: ColorRect = main.get_node("narrative").get_node("%dream_background")
	var dreaming := game.phase == PHASE.DREAM
	_check(white.is_visible_in_tree() == dreaming, "Dream backdrop only during dreams")
	if dreaming:
		var art: TextureRect = white.get_node("dream_art")
		if game.day == 1:
			var art_name := "power_cg" if game.route == "power" else game.route
			var path := "res://assets/backgrounds/dream_d1_%s.png" % art_name
			_check(art.texture != null and art.texture.resource_path == path, path)
			_check(art.get_global_rect() == main.get_global_rect(), "Full screen dream art")

		_check(white.color == Color.WHITE, "White dream background")
		_check(white.get_global_rect() == main.get_global_rect(), "Full screen dream background")
	var memory_player: AudioStreamPlayer
	for line in lines:
		if line.get("id") == "power_dream_3_positive_10":
			memory_player = main.music_player
		if memory_player:
			_check_music("breath_tenderly")
			_check(main.music_player == memory_player, "Keep memory music until dream ends")
		COMMON.check_sound(line.get("id", ""), _check_effect)
		match line.get("id"):
			"day_one_intro_request", "day_2_intro_01", "day_3_intro_02", "day_3_intro_03":
				_check_music("dark_slow_to_beat")
			"lust_reality_3_positive_03":
				_check_music("breath_tenderly")
			"lust_dream_3_intro_03":
				_check_music("rise_of_will")
			"power_dream_2_positive_04":
				_check_effect("crowd_cheer")
			"power_dream_2_negative_11", "power_ending_negative_05":
				_check_music("tetsuya_ake_no_iraira_kibun")
		filter_checks.check_line(line.get("id", ""))
		filter_checks.check_scene_art(line, dreaming)
		var displayed: RichTextLabel = main.get_node("narrative/%words")
		var inset := displayed.get_theme_stylebox("normal").content_margin_top
		var gap := displayed.get_theme_constant("line_separation")
		if line.get("id") == "prologue_intro_devotion":
			_check(inset < 14 and gap >= 6, "Balance enlarged text spacing")
		elif (
			line.get("id") == "power_ending_negative_04b"
			or line.get("id") in main.get_node("narrative").POWER_SHOUTS
		):
			_check(inset == 4 and gap == 12, "Single emphasis step " + line.id)
			_check(displayed.get_line_count() == 1, "Keep shout on one line " + line.id)
		else:
			_check(inset == 14 and gap == 12, "Restore regular dialogue spacing")
		var expected: String = line.text
		if expected.count("\n") > 1:
			expected = expected.replace("\n", "")
			_check(displayed.get_parsed_text().replace("\n", "") == expected, line.text)
		else:
			_check(displayed.get_parsed_text() == expected, line.text)
		_check(displayed.get_theme_font_size("normal_font_size") == 40, "Keep dialogue font size")
		_check(displayed.get_line_count() <= 2, "Two dialogue lines: " + line.text)
		var speaker: Label = main.get_node("narrative/%speaker")
		_check(speaker.visible and speaker.text == line.speaker, "Reserve speaker row")
		if ResourceLoader.exists("res://assets/ui/navy/speaker_divider.png"):
			var divider: TextureRect = main.get_node("narrative/%speaker_divider")
			_check(divider.visible, "Speaker divider")
		var blocks: TextureRect = main.get_node("narrative").get_node("%jiaobei")
		var hand: TextureRect = main.get_node("narrative").get_node("%hand")
		if line.get("id") == "prologue_intro_dizzy":
			_check(main.get_node("narrative/%reveal").modulate.a == 0.0, "Fade starts transparent")
			_check_hand_position(hand)
			_check(blocks.is_visible_in_tree() and blocks.texture != null, "Reveal blocks")
			_check(
				hand.is_visible_in_tree() and hand.get_index() < blocks.get_index(),
				"Hand behind blocks"
			)
		elif holding and line.get("id") != hide_at:
			_check(hand.is_visible_in_tree() and blocks.is_visible_in_tree(), line.id)
			_check(main.get_node("narrative/%reveal").modulate.a == 1.0, "Fully visible")
		elif line.get("id") == "prologue_intro_devotion" or game.phase != PHASE.PROLOGUE:
			holding = false
			_check(
				not blocks.is_visible_in_tree() and not hand.is_visible_in_tree(),
				"Hide hand and blocks outside reveal"
			)
		var words: RichTextLabel = main.get_node("narrative").get_node("%words")
		if words.get_total_character_count() > 0 and words.visible_characters != -1:
			var index: int = main.get_node("narrative").index
			if line.speaker.is_empty():
				TOUCH.tap(root, Vector2(500, 900))
			else:
				var key := InputEventKey.new()
				key.keycode = KEY_ENTER
				key.pressed = true
				root.push_input(key, true)
				key.pressed = false
				root.push_input(key, true)
			_check(words.visible_characters == -1, "Reveal full line")
			_check(main.get_node("narrative").index == index, "Skip keeps current line")
		_click(Vector2(500, 900) if line.speaker.is_empty() else Vector2(50, 50))


func _test_typewriter() -> void:
	var words := RichTextLabel.new()
	words.size = Vector2(240, 240)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_font_size_override("normal_font_size", 34)
	var typing := preload("res://scenes/typewriter.gd").new()
	words.add_child(typing)
	root.add_child(words)
	for sample: String in ["夢境與奇蹟", "夢境與奇蹟\n黑天鵝的故事繼續展開"]:
		words.text = sample
		typing.start()
		_check(words.visible_characters == 0, "Start hidden")
		typing._process(0.15)
		_check(words.visible_characters == 3, "Default typing speed")
		_check(words.get_parsed_text() == sample, "Keep full text")
		var height := words.get_content_height()
		var lines := words.get_line_count()
		typing._process(2.0)
		_check(words.visible_characters == -1, "Automatic completion")
		_check(words.get_content_height() == height, "Stable height")
		_check(words.get_line_count() == lines, "Stable wrapping")
	words.free()


func _test_art_fade() -> void:
	var screen := preload("res://scenes/narrative.tscn").instantiate()
	root.add_child(screen)
	var branch: Array = main.story.later.power.dream_3.positive
	var cue := branch.find_custom(
		func(line: Dictionary) -> bool: return line.id == "power_dream_3_positive_22"
	)
	_check(cue > 0, "Power dream white screen cue exists")
	if cue > 0:
		screen.play(branch.slice(cue - 1), PHASE.DREAM)
		var overlay: ColorRect = screen.get_node("%previous_art")
		var old: Texture2D = screen.get_node("%dream_art").texture
		_click(Vector2(50, 50))
		if screen.index == 0:
			_click(Vector2(50, 50))
		_check(screen.get_node("%dream_art").texture == null, "Fade to white")
		_check(overlay.visible and overlay.get_node("image").texture == old, "Fade from room")
		await create_timer(screen.fade_duration * 0.5).timeout
		_check(overlay.modulate.a > 0 and overlay.modulate.a < 1, "Art crossfade in progress")
		await create_timer(screen.fade_duration).timeout
		_check(not overlay.visible, "Art crossfade finished")
	var shadow: ColorRect = screen.get_node("%ending_filter")
	var cues := ["power_dream_2_negative_11", "power_dream_2_negative_16"]
	var dream: Array = main.story.later.power.dream_2.negative
	screen.play(dream.filter(func(line): return line.id in cues), PHASE.DREAM)
	var alpha := shadow.color.a
	_click(Vector2(50, 50))
	if screen.index == 0:
		_click(Vector2(50, 50))
	await create_timer(screen.fade_duration * 0.5).timeout
	_check(shadow.visible and shadow.color.a > 0 and shadow.color.a < alpha, "Shadow fading")
	await create_timer(screen.fade_duration).timeout
	_check(not shadow.visible, "Shadow fade finished")
	await filter_checks.check_transitions(screen)
	await filter_checks.check_prologue(screen)
	screen.free()


func _run() -> void:
	_test_typewriter()
	main = MAIN_SCENE.instantiate()
	main.settings = main.settings.duplicate()
	main.settings.debug_enabled = true
	main.get_node("black_fade").fade_duration = 0.05
	root.add_child(main)
	var start: Button = main.get_node("title").get_node("%start")
	var regular := preload("res://assets/fonts/gen_wan_min_2_tw/gen_wan_min_2_tw_regular.otf")
	_check(start.get_theme_font("font") == regular, "Start button should use GenWanMin2 TW Regular")
	await process_frame
	game = main.game
	if game == null:
		quit(1)
		return
	if ResourceLoader.exists("res://assets/ui/navy/pattern.png"):
		var buttons := [main.get_node("narrative/%cast"), main.get_node("altar/%good")]
		for button: Button in buttons:
			var normal := button.get_theme_stylebox("normal") as StyleBoxTexture
			_check(normal.texture.resource_path.ends_with("/log_panel.png"), button.name + " frame")
			for state in ["hover", "pressed", "disabled"]:
				var style := button.get_theme_stylebox(state) as StyleBoxTexture
				_check(style.texture == normal.texture, button.name + " " + state)
				_check(style.modulate_color != normal.modulate_color, button.name + " feedback")
	for button: Button in [
		start,
		main.get_node("altar/%roll"),
		main.get_node("altar/%proceed"),
		main.get_node("altar/%finish")
	]:
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			_check(button.get_theme_stylebox(state) is StyleBoxEmpty, button.name + " text only")
		if button != start:
			_check(button.get_theme_constant("outline_size") > 10, button.name + " outline")
	var art: TextureRect = start.get_node("%title_art")
	_check(art.texture != null and art.is_visible_in_tree(), "Title artwork")
	_check(start.self_modulate.a == 0 and start.text == "開始遊戲", "Invisible start button")
	var entrance: float = main.get_node("title").entrance_duration
	await create_timer(entrance * 0.58).timeout
	_check(art.scale.x > 1.0 and art.pivot_offset == art.size / 2, "Centered title rebound")
	await create_timer(entrance * 0.5).timeout
	_check(art.scale == Vector2.ONE, "Title settles at full size")
	await preload("res://tests/credits_checks.gd").run(self, start, art)
	start.button_down.emit()
	_check(art.scale.x < 1.0 and art.modulate.r < 1.0, "Title press feedback")
	start.button_up.emit()
	_check(art.scale == Vector2.ONE and art.modulate == Color.WHITE, "Title release")
	start.mouse_entered.emit()
	await create_timer(0.2).timeout
	_check(start.scale.x > 1.0 and start.pivot_offset == start.size / 2, "Centered hover")
	start.mouse_exited.emit()
	await create_timer(0.2).timeout
	_check(start.scale == Vector2.ONE, "Restore button size")
	var heading: Label = main.get_node("title").get_node("%heading")
	var subtitle: Label = main.get_node("title").get_node("%subtitle")
	var title_text := heading.text + "\n" + subtitle.text
	_check(title_text == ProjectSettings.get_setting("application/config/name"), "Game title")
	_check(not heading.visible and not subtitle.visible, "Hide previous title")
	_check(main.get_node("altar/environment").visible, "Title altar lighting")
	_check(not main.get_node("altar").visible, "Hide altar controls on title")
	for id in main.get_node("sfx").LINE_CUES:
		_check(main.story.ids.has(id), "Unknown sound cue " + id)
	_check_music("antan")
	await _test_music_fade()
	await _test_art_fade()
	_test_story_branches()
	await _test_prologue()
	_test_rng()
	_test_carryover()
	_test_limits()
	_debug_key(KEY_2)
	_debug_key(KEY_0)
	_check(game.divination.forced_result.is_empty(), "Restore random divination")
	for days in [3, 5]:
		_debug_key(KEY_3 if days == 3 else KEY_5)
		_check(game.config.total_days == days, "Debug day count")
		for route in GameManager.ROUTES:
			for good in [true, false]:
				await _play(route, good)
	await _test_debug_jump()
	main.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	print("12 playthroughs, failures: ", failures)
	quit(int(failures > 0))


func _test_debug_jump() -> void:
	var normal := MAIN_SCENE.instantiate()
	normal.settings = normal.settings.duplicate()
	normal.settings.debug_enabled = false
	root.add_child(normal)
	_check(not normal.has_node("debug_jump"), "Debug menu disabled")
	normal.game.debug_jump("lust", 2)
	_check(normal.game.phase == PHASE.TITLE, "Disabled jump ignored")
	normal.free()
	var box: VBoxContainer = main.get_node("debug_jump").get_child(0)
	var toggle: Button = box.get_child(0)
	var grid: GridContainer = box.get_child(1)
	for row in range(GameManager.ROUTES.size()):
		for column in range(1, 6):
			await process_frame
			var index: int = main.get_node("narrative").index
			_click(toggle.get_global_rect().get_center())
			await process_frame
			await process_frame
			_check(grid.visible, "Debug menu opens")
			_check(main.get_node("narrative").index == index, "Menu preserves dialogue")
			var button: Button = grid.get_child(row * grid.columns + column)
			_click(button.get_global_rect().get_center())
			_check(not grid.visible and game.route == GameManager.ROUTES[row], "Jump route")
			if column <= 3:
				_check(game.day == column and game.history.size() == column - 1, "Jump day")
				_check(
					game.phase == (PHASE.REQUEST_OFFERING if column == 1 else PHASE.OFFERING),
					"Day start"
				)
				if column > 1:
					game.offer("good")
					game.finish_dialogue(PHASE.PRESENT_OFFERING)
					game.roll()
					_check(not game.result.is_empty(), "Roll after jump")
			else:
				var suffix := "_good" if column == 4 else "_bad"
				_check(
					game.phase == PHASE.ENDING and game.ending_id() == game.route + suffix,
					"Jump ending"
				)


func _debug_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	root.push_input(event)


func _start_prologue() -> void:
	var title := main.get_node("title")
	var art: TextureRect = title.get_node("%title_art")
	await create_timer(title.entrance_duration + 0.05).timeout
	_check(art.position == Vector2.ZERO and art.scale == Vector2.ONE, "Reset title artwork")
	TOUCH.tap(root, title.get_node("%start").get_global_rect().get_center())
	_check(title.get_node("%start").disabled and title.visible, "Lock start during exit")
	await create_timer(title.rebound_duration).timeout
	_check(art.scale.x > 1.0, "Title rebounds before shrinking")
	await create_timer(title.shrink_duration * 0.65).timeout
	_check(art.position == Vector2.ZERO and art.modulate.a == 1.0, "No slide or fade")
	_check(art.scale.x >= title.exit_scale and art.scale.x < 1.0, "Shrink title in place")
	if title.visible:
		await game.changed
	_check(not title.visible and game.phase == GameManager.Phase.PROLOGUE, "Enter prologue")
	_check(not main.get_node("narrative/%previous_art").visible, "No crossfade from last run")


func _test_prologue() -> void:
	var story: Dictionary = main.story.prologue
	for action in ["burn", "eat"]:
		await _start_prologue()
		_check(not main.get_node("altar/environment").visible, "Hide altar during prologue")
		_check(game.prologue_action.is_empty(), "Reset prologue")
		await process_frame
		await process_frame
		await preload("res://tests/dialogue_checks.gd").run(self, action == "eat")
		var panel: Control = main.get_node("narrative/%dialogue")
		var close: Control = main.get_node("narrative/%close_dialogue")
		var words: RichTextLabel = main.get_node("narrative/%words")
		var count := words.visible_characters
		_click(close.get_global_rect().get_center())
		_check(not panel.visible and words.visible_characters == count, "Hide without skipping")
		TOUCH.tap(root, Vector2(500, 900))
		_check(panel.visible and main.get_node("narrative").index == 0, "Restore same line")
		_read(story.dialogue)
		_check(game.phase == PHASE.PROLOGUE_CHOICE, "Wait for choice")
		_click(close.get_global_rect().get_center())
		_check(not panel.visible, "Hide while choosing")
		_click(Vector2(50, 50))
		_check(panel.visible, "Restore while choosing")
		_check(story.branches.burn.back().speaker == "", "Unnamed narrator")
		game.choose_action("invalid")
		game.choose_route("lust")
		_check(game.phase == PHASE.PROLOGUE_CHOICE, "Invalid choice")
		_check(
			main.get_node("narrative").get_node("%" + action).text == story.choices[action], action
		)
		_press("narrative", action)
		var hide_at := "prologue_burn_lighter" if action == "burn" else "prologue_eat_cook"
		_read(story.branches[action].slice(0, -1), hide_at)
		var fade := main.get_node("black_fade")
		var label: Label = fade.get_node("ending_label")
		_check(fade.visible and not label.visible, "Fade before BAD END")
		_click(Vector2(50, 50))
		for frame in 120:
			if label.visible:
				break
			await process_frame
		_check(game.phase == PHASE.PROLOGUE_BRANCH, "Ignore clicks during fade")
		_check(fade.get_node("curtain").color == Color.BLACK, "Black ending screen")
		_check(label.is_visible_in_tree() and label.text == "BAD END", "Show BAD END")
		_click(Vector2(50, 50))
		_check(not fade.visible and not label.visible, "Clear ending screen")
		_check(game.phase == PHASE.TITLE and game.history.is_empty(), "Bad end " + action)


func _test_rng() -> void:
	var settings := GameConfig.new()
	settings.total_days = 0
	_check(not settings.is_valid(), "Invalid day count accepted")
	settings.total_days = 3
	var roller := Divination.new()
	for chance in [0, 30, 70, 100]:
		roller.rng.seed = 42
		var positives := 0
		for i in 10000:
			positives += int(roller.roll(chance, settings) == "positive")
		var tolerance := 0 if chance in [0, 100] else 200
		_check(absi(positives - chance * 100) <= tolerance, "Sampling %d" % chance)
	_test_sequence(
		["good", "good", "good", "good", "good"], [70, 80, 90, 100, 100], [60, 70, 80, 90, 100]
	)
	_test_sequence(["bad", "bad", "bad", "bad", "bad"], [30, 20, 10, 0, 0], [40, 30, 20, 10, 0])
	_test_sequence(
		["good", "bad", "good", "bad", "good"], [70, 40, 70, 40, 70], [60, 50, 60, 50, 60]
	)


func _test_sequence(choices: Array, chances: Array, updated: Array) -> void:
	var settings := GameConfig.new()
	settings.total_days = 5
	settings.debug_enabled = true
	var run := GameManager.new(settings)
	for forced in GameManager.RESULTS:
		run.start()
		_check(run.baseline == 50 and run.locked_probability == 0, "Reset baseline")
		run.finish_dialogue(PHASE.PROLOGUE)
		run.choose_action("cast")
		run.finish_dialogue(PHASE.PROLOGUE_BRANCH)
		run.choose_route("lust")
		run.finish_dialogue(PHASE.REQUEST_OFFERING)
		for i in choices.size():
			var before := run.baseline
			_check(run.hover_preview(choices[i]) == updated[i], "Hover day %d" % run.day)
			run.offer(choices[i])
			run.offer("bad" if choices[i] == "good" else "good")
			_check(run.baseline == before and run.locked_probability == chances[i], "Lock")
			if i < 3:
				run.finish_dialogue(PHASE.PRESENT_OFFERING)
			run.divination.forced_result = forced
			run.roll()
			run.roll()
			_check(run.result == forced and run.history.size() == i + 1, "One result")
			_check(run.baseline == updated[i], "Baseline day %d" % run.day)
			run.enter_dream()
			if run.day <= 3:
				run.finish_dialogue(PHASE.OFFERING_REPLY)
			run.finish_dialogue(PHASE.DREAM)
			if run.day <= 2:
				run.finish_dialogue(PHASE.WAKE)
				run.finish_dialogue(PHASE.REALITY)
				run.finish_dialogue(PHASE.REQUEST_OFFERING)
			else:
				run.finish_miracle()
		run.finish_dialogue(PHASE.ENDING)


func _test_limits() -> void:
	for choice in ["good", "bad"]:
		var settings := GameConfig.new()
		var high: bool = choice == "good"
		settings.initial_baseline = 95 if high else 5
		var limit := 100 if high else 0
		var run := GameManager.new(settings)
		run.divination.rng.seed = 42
		run.start()
		run.finish_dialogue(PHASE.PROLOGUE)
		run.choose_action("cast")
		run.finish_dialogue(PHASE.PROLOGUE_BRANCH)
		run.choose_route("lust")
		run.finish_dialogue(PHASE.REQUEST_OFFERING)
		_check(run.hover_preview(choice) == limit, "Clamp hover")
		run.offer(choice)
		run.finish_dialogue(PHASE.PRESENT_OFFERING)
		_check(run.locked_probability == limit, "Clamp probability")
		run.roll()
		_check(run.result == ("positive" if high else "negative"), "Certain outcome")
		_check(run.baseline == limit, "Clamp baseline")


func _test_carryover() -> void:
	var settings := GameConfig.new()
	settings.permanent_baseline_delta = 0
	_check(not settings.is_valid(), "Zero shift accepted")
	settings.permanent_baseline_delta = 10
	for first in ["good", "bad"]:
		var positives := 0
		for i in 10000:
			var run := GameManager.new(settings)
			run.divination.rng.seed = i
			run.start()
			run.finish_dialogue(PHASE.PROLOGUE)
			run.choose_action("cast")
			run.finish_dialogue(PHASE.PROLOGUE_BRANCH)
			run.choose_route("lust")
			run.finish_dialogue(PHASE.REQUEST_OFFERING)
			run.offer(first)
			run.finish_dialogue(PHASE.PRESENT_OFFERING)
			run.roll()
			run.enter_dream()
			if run.day <= 3:
				run.finish_dialogue(PHASE.OFFERING_REPLY)
			run.finish_dialogue(PHASE.DREAM)
			if run.day <= 2:
				run.finish_dialogue(PHASE.WAKE)
				run.finish_dialogue(PHASE.REALITY)
				run.finish_dialogue(PHASE.REQUEST_OFFERING)
			else:
				run.finish_miracle()
			run.offer("good")
			run.finish_dialogue(PHASE.PRESENT_OFFERING)
			run.roll()
			positives += int(run.result == "positive")
			_check(run.baseline == (70 if first == "good" else 50), "Two-day shift")
		var expected := 0.80 if first == "good" else 0.60
		_check(absf(positives / 10000.0 - expected) < 0.02, "Carryover " + first)


func _check_fade(destination: GameManager.Phase) -> void:
	var fade := main.get_node("black_fade")
	var curtain: ColorRect = fade.get_node("curtain")
	_check(game.phase == destination and fade.visible, "Dream transition starts")
	if not fade.visible:
		return
	_check(curtain.get_global_rect() == main.get_global_rect(), "Full screen curtain")
	_click(Vector2(50, 50))
	# The tween can round to opaque one frame before its completion callback.
	var altar := main.get_node("altar") as Control
	var show_altar := destination == PHASE.MIRACLE
	while fade.visible and (curtain.color.a < 1.0 or altar.visible != show_altar):
		await process_frame
	_check(curtain.color == Color.BLACK, "Fully black at scene change")
	_check(altar.visible == show_altar, "Switch at black")
	_click(Vector2(50, 50))
	if fade.visible:
		await fade.finished
	_check(not fade.visible and curtain.color.a == 0.0, "Curtain cleared")
	_check(game.phase == destination, "Transition consumes clicks")
	if destination in [PHASE.DREAM, PHASE.WAKE]:
		_check(main.get_node("narrative").index == 0, "First dialogue line preserved")


func _play(route: String, good: bool) -> void:
	var bar: Control = main.get_node("altar").get_node("%probability_bar")
	var locked := 50
	var story: NarrativeLoader = main.story
	await _start_prologue()
	await process_frame
	var narrative := main.get_node("narrative")
	var background: Control = narrative.get_node("%background")
	var dialogue: Control = narrative.get_node("%dialogue")
	_check(background.get_global_rect() == main.get_global_rect(), "Full scene background")
	var panel := dialogue.get_global_rect()
	_check(panel.get_center().x == main.get_global_rect().get_center().x, "Centered dialogue")
	_check(panel.size.x == main.size.x - 120 and panel.end.y == main.size.y - 30, "Frame inset")
	var words: RichTextLabel = narrative.get_node("%words")

	_check(words.size.y > dialogue.size.y / 2, "Dialogue fills available height")
	_check(game.history.is_empty() and game.route == "" and game.day == 1, "Reset")
	_read(story.prologue.dialogue)
	await process_frame
	var first_choice: Rect2 = narrative.get_node("%actions").get_global_rect()
	_check(
		first_choice.get_center().y == main.get_global_rect().get_center().y,
		"Vertically centered choices"
	)
	_check(first_choice.end.y < panel.position.y, "Choices clear dialogue")
	_check(narrative.get_node("%cast").position.y < narrative.get_node("%eat").position.y, "Rows")
	var reveal: TextureRect = narrative.get_node("%jiaobei")
	_check(
		reveal.get_global_rect().get_center() == main.get_global_rect().get_center(),
		"Centered prologue blocks"
	)
	if route == "lust" and good:
		await create_timer(narrative.fade_duration + 0.1).timeout
		_check(reveal.modulate.a == 1.0, "Fade completes")
	TOUCH.tap(root, narrative.get_node("%cast").get_global_rect().get_center())
	_read(story.prologue.branches.cast)
	_check(game.phase == PHASE.ROUTE_SELECTION and game.history.is_empty(), "Wish selection")
	var curtain: ColorRect = narrative.get_node("%curtain")
	_check(curtain.is_visible_in_tree() and curtain.color == Color.BLACK, "Black wish selection")
	_check(narrative.get_node("%actions").get_index() > curtain.get_index(), "Choices above black")
	_check(
		main.get_node("narrative").get_node("%" + route).text == story.prologue.routes[route], route
	)
	await process_frame
	_click(Vector2(50, 50))
	_check(narrative.get_node("%actions").get_global_rect() == first_choice, "Same choice layout")
	_check(not narrative.get_node("%cast").is_visible_in_tree(), "Hide previous choices")
	_check(
		narrative.get_node("%words").get_parsed_text() == story.prologue.branches.cast.back().text,
		"Keep wish prompt"
	)
	_press("narrative", route)
	_check(game.phase == PHASE.REQUEST_OFFERING, "Request first offering")
	_check(not curtain.visible, "Clear wish selection backdrop")
	_read(story.day_one.intro.dialogue)
	await process_frame
	var status: Label = main.get_node("altar").get_node("%status")
	_check(status.get_node("divider").get_global_rect().end.x < bar.global_position.x, "HUD gap")
	_check(bar.get_global_rect().end.y < main.size.y * 0.15, "Bias bar near top")
	var altar_background: TextureRect = main.get_node("altar").get_node("%background")
	_check(altar_background.texture != null, "Altar background texture")
	_check(altar_background.get_global_rect() == main.get_global_rect(), "Full altar background")
	var hand: TextureRect = main.get_node("altar").get_node("%hand")
	_check(hand.texture != null, "Altar hand")
	_check_sheet(hand)
	_check(hand.size == hand.texture.get_size(), "Original hand size")
	_check_sheet(reveal)
	for picture in main.get_node("altar/%jiaobei").get_children():
		_check_sheet(picture)
	_check_hand_position(hand)
	_check(main.get_node("altar").get_node("%jiaobei").z_index > hand.z_index, "Blocks above hand")
	var caption: Control = main.get_node("altar").get_node("%caption")
	var layer: Control = main.get_node("altar").get_node("%objects")
	_check(layer.size.y > 0 and layer.size == caption.size, "Altar object layer")
	_check(layer.get_global_rect().get_center().x == main.size.x / 2, "Centered altar")
	var blocks := main.get_node("altar").get_node("%jiaobei")
	for ui in [
		status,
		bar,
		main.get_node("altar/%message"),
		main.get_node("altar/%roll"),
		main.get_node("altar/%choices"),
		main.get_node("altar/%proceed")
	]:
		_check(blocks.z_index < ui.z_index, "Blocks below " + ui.name)
	var resting: Control = blocks.get_node("jiaobei_default")

	game.choose_route("invalid")
	await process_frame
	await process_frame
	var baseline: float = main.get_node("altar/%good").get_global_rect().end.y
	_check(baseline < main.get_node("altar/%message").global_position.y, "Offerings above prompt")
	for day in range(1, game.config.total_days + 1):
		if day in [2, 3]:
			_check(game.phase == PHASE.REQUEST_OFFERING, "Request after reality")
			_read(story.later.common[str(day)].intro)
		_check_music("dark_slow_to_beat")
		var offering_music: AudioStreamPlayer = main.music_player
		await process_frame
		await process_frame
		_check(
			not hand.is_visible_in_tree() and not blocks.is_visible_in_tree(),
			"Hide hand and blocks during offering"
		)
		var altar := main.get_node("altar")
		for choice in ["good", "bad"]:
			var button: Button = altar.get_node("%" + choice)
			_check(button.is_visible_in_tree(), "Visible offering")
			_check(button.get_global_rect().end.y == baseline, "Shared offering baseline")
			if day == 3:
				var plate_x := 500.0 if choice == "good" else 1420.0
				var center_x := button.get_global_rect().get_center().x
				_check(absf(center_x - plate_x) <= 1.0, "D3 centered on plate " + choice)
			if day <= 3 and route == "lust" and good:
				for i in 3:
					button.mouse_entered.emit()
					button.mouse_exited.emit()
				button.mouse_entered.emit()
				await create_timer(altar.hover_duration + 0.05).timeout
				var delta: float = (bar.value * 100 - locked) * (1 if choice == "good" else -1)
				_check(is_equal_approx(delta, 10.0), "Hover direction and magnitude")
				_check(
					(
						game.baseline == locked
						and game.locked_probability == 0
						and game.offering == ""
					),
					"Visual only"
				)
				_check(button.scale.is_equal_approx(Vector2.ONE * altar.hover_scale), "Hover zoom")
				button.mouse_exited.emit()
				await create_timer(altar.hover_duration + 0.05).timeout
				_check(button.scale == Vector2.ONE, "Hover reset")
				_check(is_equal_approx(bar.value, locked / 100.0), "Bar reset")
			if day <= 3:
				var items := {
					"good":
					[["巧克力", "chocolate"], ["滷肉飯", "braised_pork_rice"], ["烤鵝", "roast_goose"]],
					"bad":
					[["洋芋片", "potato_chips"], ["豬血湯", "pork_blood_soup"], ["魚翅羹", "shark_fin_soup"]]
				}
				var expected: Array = items[choice][day - 1]
				var hint: Label = altar.get_node("%offering_hint")
				button.mouse_entered.emit()
				_check(
					hint.is_visible_in_tree() and hint.text == expected[0],
					"Immediate offering hint"
				)
				_check(hint.get_theme_font_size("font_size") == 40, "Offering hint font")
				var rect := hint.get_global_rect()
				_check(
					absf(rect.get_center().x - button.get_global_rect().get_center().x) <= 1,
					"Centered hint"
				)
				_check(rect.end.y <= button.global_position.y, "Hint above offering")
				button.mouse_exited.emit()
				_check(not hint.visible, "Hide hint on exit")
				_check(
					button.icon == load("res://assets/offerings/%s.png" % expected[1]),
					"D%d %s" % [day, choice]
				)
				_check(
					altar.get_global_rect().encloses(button.get_global_rect()),
					"Offering within altar"
				)
				_check(button.flat and button.text.is_empty(), "Image offering")
				_check(
					(
						not button.expand_icon
						and button.size.x >= button.icon.get_width()
						and button.size.y >= button.icon.get_height()
					),
					"Native icon"
				)
			else:
				button.mouse_entered.emit()
				_check(not altar.get_node("%offering_hint").visible, "No hint for text offering")
				button.mouse_exited.emit()
				_check(button.size == Vector2(360, 86), "Original offering size")
				_check(
					button.icon == null and not button.flat and button.text != "", "Text offering"
				)
		var prompt: Label = altar.get_node("%message")
		_check(prompt.text == story.ui.offer, "Offering prompt")
		_check(not altar.get_node("%caption").visible, "Hide altar caption")
		_check(game.day == day and game.offering == "" and game.phase == PHASE.OFFERING, "Day")
		_check(game.baseline == locked and bar.is_visible_in_tree(), "Locked bias")
		_check(is_equal_approx(bar.value, locked / 100.0), "Daily bar position")
		game.roll()
		_check(game.result == "", "Early roll")
		_press("altar", "bad" if good else "good")
		_check_effect("confirm")
		if day <= 3:
			game.roll()
			_check(game.result == "" and game.phase == PHASE.PRESENT_OFFERING, "Before roll")
			_check(bar.is_visible_in_tree(), "Bias visible during offering dialogue")
			_check(not status.is_visible_in_tree(), "Keep altar status out of dialogue")
			if day == 1:
				_read(story.day_one[game.offering].dialogue.slice(0, 1))
			else:
				_read(story.later.common[str(day)][game.offering + "_before"])
		_check(bar.is_visible_in_tree(), "Bias visible before roll")
		game.offer("good" if good else "bad")
		game.enter_dream()
		_check(game.offering == ("bad" if good else "good"), "Offering overwritten")
		var target := locked + (-10 if good else 10)
		var chance := clampi(locked + (-20 if good else 20), 0, 100)
		altar.get_node("%good").mouse_entered.emit()
		altar.get_node("%bad").mouse_exited.emit()
		_check(game.baseline == locked and game.locked_probability == chance, "Selection lock")
		if route == "lust" and day == 1:
			await create_timer(bar.duration * 0.5).timeout
			var distance := absf(bar.value * 100 - locked)
			_check(distance > 0 and distance < 20, "Intermediate animation position")
			await create_timer(bar.duration * 0.5 + 0.05).timeout
			_check(is_equal_approx(bar.value, chance / 100.0), "Selected probability")
		_check(hand.is_visible_in_tree(), "Hands ready")
		var roll_y := resting.position.y
		_check(roll_y == altar.roll_y_offset, "Ready offset")
		_check(blocks.get_node("jiaobei_default").is_visible_in_tree(), "Default blocks")
		var result := "positive" if (day % 2 == 1) == good else "negative"
		_debug_key(KEY_1 if result == "positive" else KEY_2)
		_check_music("dark_slow_to_beat")
		_debug_key(KEY_ENTER)
		_check(altar.get_node("%roll").is_visible_in_tree(), "Enter advanced roll")
		TOUCH.tap(root, Vector2(50, 50))
		_check_effect("jiaobei")
		_check_music("dark_slow_to_beat")
		_check(main.music_player == offering_music, "Keep offering music through roll")
		var outcome: Control = blocks.get_node("jiaobei_" + result)
		_check(not hand.is_visible_in_tree(), "Hide hand at result")
		_check(outcome.position.y == roll_y, "Start at ready position")
		game.roll()
		locked = target
		_check(game.baseline == locked and game.locked_probability == chance, "Commit once")
		if route == "lust" and day <= 2:
			await create_timer(altar.result_duration * 0.5).timeout
			_check(is_equal_approx(bar.value, chance / 100.0), "Hold during divination")
			_check(outcome.position.y > 0 and outcome.position.y < roll_y * 0.5, "Ease out")
			await create_timer(altar.result_duration * 0.5 + bar.duration + 0.1).timeout
			_check(is_zero_approx(outcome.position.y), "Result at original position")
			_check(is_equal_approx(bar.value, chance / 100.0), "Keep probability after roll")
		_check(game.history.size() == day and game.result == result, "Roll")
		_check(game.divination.forced_result.is_empty(), "Forced result persisted")
		_check(prompt.text.is_empty(), "No result message")
		for picture in blocks.get_children():
			_check(picture.size == picture.texture.get_size(), "Original block size")
			_check(picture.is_visible_in_tree() == (picture.name == "jiaobei_" + result), "Blocks")
		_debug_key(KEY_ENTER)
		_check(altar.get_node("%proceed").is_visible_in_tree(), "Enter advanced proceed")
		TOUCH.tap(root, Vector2(50, 50))
		if day == 1:
			_check(game.phase == PHASE.OFFERING_REPLY, "After roll")
			_read(story.day_one[game.offering].dialogue.slice(1))
			_check(game.phase == PHASE.OFFERING_REPLY, "Shared bedtime before dream")
			_read(story.day_one.bedtime.dialogue)
		elif day <= 3:
			var common: Dictionary = story.later.common[str(day)]
			_read(common[game.offering + "_after"])
			_read(common.bedtime if day == 2 else common[result])
		await _check_fade(PHASE.DREAM)
		var bgm: AudioStreamPlayer = main.music_player
		_check(bgm.bus == &"BGM" and AudioServer.get_bus_index(&"SFX") > 0, "Audio buses")
		var tracks := {
			"lust": "shallow_night_blue", "wealth": "yume_no_youna_jikan", "power": "noel"
		}
		_check_music(tracks[route])
		if day == 1:
			_read(story.day_one[route].dialogue)
		elif route != "wealth" and day in [2, 3]:
			_read(_expected_branch(story.later[route]["dream_" + str(day)], result))
		else:
			_read(story.dreams[route][str(day)][result].dialogue)
		if day == game.config.total_days:
			await _check_fade(PHASE.ENDING)
			break
		if day <= 2:
			await _check_fade(PHASE.WAKE)
			_check(background.is_visible_in_tree(), "Morning uses dialogue background")
			if day == 1:
				_check(story.day_two_wake.dialogue.size() == 24, "Complete morning dialogue")
				_check(
					main.music_player.stream == main.DAILY_MUSIC and main.music_player.playing,
					"Morning music"
				)
				_read(story.day_two_wake.dialogue)
			else:
				COMMON.run(story.later.common, _check)
				_read(story.later.common["3"].wake)
			_check(game.phase == PHASE.REALITY and game.result == result, "Wake to reality")
			_read(_expected_branch(story.later[route]["reality_" + str(day + 1)], result))
			continue
		else:
			await _check_fade(PHASE.MIRACLE)
		_check(game.phase == PHASE.MIRACLE, "Fallback miracle")
		_check(not hand.is_visible_in_tree(), "No hands during miracle")
		_check(not bar.is_visible_in_tree(), "Bar hidden during miracle")
		_check(prompt.text.is_empty(), "No miracle message")
		var objects: Node = main.get_node("altar").get_node("%objects")
		var expected: Array = story.miracles[route][str(day)][result].objects
		_check(game.day == day and objects.get_child_count() == expected.size(), "Miracle")
		for item in expected:
			var picture := objects.get_node(item.id)
			_check(picture.is_visible_in_tree(), item.id)
			_check(picture is TextureRect, "Miracle art without placeholder text")
		_click(Vector2(50, 50))
		game.finish_miracle()
	var ending := route + ("_good" if good else "_bad")
	_check(game.phase == PHASE.ENDING and game.ending_id() == ending, ending)
	var parts: Dictionary = story.later[route].ending
	var lines: Array = parts.intro + (parts.positive if good else parts.negative)
	_read(lines.slice(0, -1))
	var fade := main.get_node("black_fade")
	var label: Label = fade.get_node("ending_label")
	_check(fade.visible and not label.visible, "Fade before ending")
	_click(Vector2(50, 50))
	for frame in 120:
		if label.visible:
			break
		await process_frame
	_check(game.phase == PHASE.ENDING and label.is_visible_in_tree(), ending)
	_check(fade.get_node("curtain").color == Color.BLACK, "Black ending screen")
	_check(label.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT, "Right aligned")
	_check(label.text == lines.back().text.replace("——", ""), ending + " caption")
	_click(Vector2(50, 50))
	_check(game.phase == PHASE.TITLE, "Title")
	filter_checks.check_title_background(ending)
	_check_music("antan")


func _expected_branch(parts: Dictionary, result: String) -> Array:
	var lines: Array = parts.intro.duplicate()
	for line in parts[result]:
		if line.has("note") and line.note.begins_with("if DAY2"):
			if line.note.ends_with("=1") != (game.history[0] == "positive"):
				continue
		lines.append(line)
	return lines


func _test_story_branches() -> void:
	var story: NarrativeLoader = main.story
	var font: Font = main.get_node("narrative/%words").get_theme_font("normal_font")
	for ch in "˘◡":
		_check(font.has_char(ch.unicode_at(0)), "Offering symbol " + ch)
	var run := GameManager.new(GameConfig.new())
	run.route = "lust"
	run.day = 2
	for first in GameManager.RESULTS:
		run.history.assign([first, "positive"])
		var dream := story.dream_lines(run)
		_check(dream.size() == 22, "Only one candy line")
		_check(dream[11].requires_reality_2 == first, "Candy remembers the first roll")
		var reality := story.route_lines(run, "reality_3", run.result)
		_check(reality.size() == (29 if first == "positive" else 28), "Conditional memory")
		_check(reality[23].id == "lust_reality_3_positive_24", "Childhood memory always plays")
		_check(
			(reality[24].id == "lust_reality_3_positive_25") == (first == "positive"),
			"Candy memory"
		)
	run.day = 3
	run.history.assign(["negative", "negative", "positive"])
	_check(run.ending_result() == "negative", "Majority differs from final roll")
	for route in GameManager.ROUTES:
		run.route = route
		for first in GameManager.RESULTS:
			for second in GameManager.RESULTS:
				for third in GameManager.RESULTS:
					run.history.assign([first, second, third])
					var expected: String = first if first == second else third
					var lines: Array
					if route == "wealth":
						lines = story.dreams.wealth["3"][expected].dialogue
					else:
						var parts: Dictionary = story.later[route].dream_3
						lines = parts.intro + parts[expected]
					_check(
						story.dream_lines(run) == lines, "%s DAY3 dream %s" % [route, run.history]
					)
					_check(run.result == third, "Dream preserves the roll")
	run.route = "wealth"
	run.history.assign(["negative", "negative", "positive"])
	var black := story.dream_lines(run)
	_check(black.size() == 6 and black[0].scene == "豪宅", "Wealth DAY3 black dream")
	_check(black[1].scene == "豪宅" and black[2].scene == "教堂", "Wedding scene change")
	_check(story.ending_caption(run) == "財慾．黑天鵝結局\nBAD END", "Wealth majority black")
	run.history.assign(["positive", "positive", "negative"])
	var white := story.dream_lines(run)
	_check(white.size() == 15 and white[0].scene == "神明廳", "Wealth DAY3 white dream")
	_check(white[13].speaker.is_empty(), "Wealth DAY3 unnamed speaker")
	_check(story.ending_caption(run) == "財慾．白天鵝結局\nGOOD END", "Wealth majority white")

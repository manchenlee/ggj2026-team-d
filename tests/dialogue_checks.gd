extends RefCounted


static func run(game: SceneTree, replay: bool) -> void:
	var main: Node = game.main
	var screen := main.get_node("narrative")
	var controls: Control = screen.get_node("%controls")
	var auto: Button = controls.get_node("auto")
	var skip: Button = controls.get_node("skip")
	var log_button: Button = controls.get_node("log")
	var history: Control = screen.get_node("%history")
	var entries: RichTextLabel = screen.get_node("%entries")
	var words: RichTextLabel = screen.get_node("%words")
	if replay:
		game._check(not skip.disabled, "Read status survives return to title")
		game._check(
			(
				entries.get_parsed_text().strip_edges()
				== main.story.prologue.dialogue[0].speaker + "\n" + words.get_parsed_text()
			),
			"New run log"
		)
		return
	var lines: Array = main.story.prologue.dialogue.slice(0, 3)
	screen.reset_background()
	screen.play(lines, GameManager.Phase.PROLOGUE)
	await game.process_frame
	await game.process_frame
	var right := words.get_global_rect().end.x - 48
	game._check(is_equal_approx(controls.get_global_rect().end.x, right), "Align dialogue controls")
	var count := words.visible_characters
	game._click(skip.get_global_rect().get_center())
	game._check(skip.disabled and words.visible_characters == count, "Unread skip blocked")
	game._click(auto.get_global_rect().get_center())
	game._check(auto.button_pressed and words.visible_characters == count, "Auto preserves typing")
	controls.call("_process", 5.0)
	game._check(screen.index == 0, "Auto waits for text")
	game._click(log_button.get_global_rect().get_center())
	game._check(history.get_global_rect() == screen.get_global_rect(), "Fullscreen history")
	game._check(entries.get_parent() == history, "History text directly on mask")
	game._check(history.visible and not auto.button_pressed, "Log stops auto")
	game._click(Vector2(500, 500))
	game._check(screen.index == 0 and words.visible_characters == count, "Log blocks advance")
	# The test runner enables a debug menu over the release close button.
	var debug: CanvasLayer = main.get_node("debug_jump")
	debug.hide()
	game._click(screen.get_node("%close_history").get_global_rect().get_center())
	debug.show()
	game._check(not history.visible, "Close log")
	game._click(auto.get_global_rect().get_center())
	screen.get_node("%typewriter").finish()
	controls.call("_process", controls.get("auto_delay"))
	game._check(screen.index == 1, "Auto advances")
	screen.get_node("%typewriter").finish()
	controls.call("_process", controls.get("auto_delay"))
	screen.reset_background()
	screen.play(lines, GameManager.Phase.PROLOGUE)
	game._check(not skip.disabled, "Read status survives log reset")
	game._click(auto.get_global_rect().get_center())
	game._click(skip.get_global_rect().get_center())
	game._check(skip.button_pressed and not auto.button_pressed, "Skip replaces auto")
	controls.call("_process", controls.get("skip_interval"))
	game._check(screen.index == 1 and words.visible_characters == -1, "Skip reveals read line")
	game._check(entries.get_parsed_text().contains(lines[1].text), "Log includes skipped lines")
	controls.call("_process", controls.get("skip_interval"))
	game._check(screen.index == 2 and words.visible_characters == 0, "Unread starts normally")
	game._check(skip.disabled and not skip.button_pressed, "Stop at unread line")
	screen.reset_background()
	game._check(entries.get_parsed_text().is_empty(), "Reset clears log")
	screen.play(main.story.prologue.dialogue, GameManager.Phase.PROLOGUE)
	await game.process_frame

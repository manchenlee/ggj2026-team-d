extends RefCounted

const TOUCH := preload("res://tests/touch_input.gd")


static func run(test: SceneTree, start: Button, art: TextureRect) -> void:
	var main: Node = test.main
	var credits := main.get_node("credits")
	var button: Button = credits.get_node("open")
	var back: Button = credits.get_node("page/back")
	var bgm: AudioStreamPlayer = main.get_node("bgm")
	var playback := bgm.get_stream_playback()
	test._check(button.get_global_rect().end == main.size - Vector2(48, 36), "Credits margins")
	for escape in [false, true]:
		TOUCH.tap(test.root, button.get_global_rect().get_center())
		await test.create_timer(credits.fade_duration + 0.05).timeout
		test._check(back.is_visible_in_tree() and start.disabled, "Credits cover title")
		test._check(back.text == "Back", "English return label")
		test._check(back.get_global_rect().end == main.size - Vector2(72, 60), "Back margins")
		if escape:
			var key := InputEventKey.new()
			key.keycode = KEY_ESCAPE
			key.pressed = true
			test.root.push_input(key)
		else:
			TOUCH.tap(test.root, back.get_global_rect().get_center())
		await test.create_timer(credits.fade_duration + 0.05).timeout
		test._check(button.is_visible_in_tree() and not start.disabled, "Credits return")
		test._check(
			art.scale == Vector2.ONE and test.game.phase == GameManager.Phase.TITLE,
			"Title stays settled"
		)
		test._check(bgm.get_stream_playback() == playback, "Title playback continues")

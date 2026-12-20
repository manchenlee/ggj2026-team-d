extends RefCounted

var _game: SceneTree


func _init(game: SceneTree) -> void:
	_game = game


func check_line(id: String) -> void:
	var overlay: ColorRect = _game.main.get_node("narrative/%ending_filter")
	var step := id.get_slice("_", 3).to_int() if id.begins_with("power_ending_negative_") else 0
	var intro := id in ["power_ending_intro_01", "power_ending_intro_02"]
	if id in ["power_ending_positive_01", "power_ending_negative_01"]:
		_game._check(
			not _game.main.get_node("narrative/%previous_art").visible, "No hidden backdrop flash"
		)
	var dream_step := (
		id.get_slice("_", 4).to_int() if id.begins_with("power_dream_2_negative_") else 0
	)
	if dream_step >= 16:
		# Rapid clicks can advance the dialogue while the shadow is fading.
		return
	var shadow := dream_step >= 11
	if id.begins_with("power_dream_3_negative_"):
		shadow = id.get_slice("_", 4).to_int() >= 7
	elif id.begins_with("power_ending_positive_"):
		shadow = id in ["power_ending_positive_03", "power_ending_positive_04"]
	elif id.begins_with("lust_dream_3_negative_"):
		shadow = id.get_slice("_", 4).to_int() >= 7
	elif id.begins_with("lust_ending_negative_"):
		shadow = id.get_slice("_", 3).to_int() >= 6
	_game._check(
		overlay.visible == (shadow or intro or step >= 5), "Background filter visibility " + id
	)
	if intro or step >= 9:
		_game._check(overlay.color == Color.BLACK, "Black screen " + id)
		_game._check(not _game.main.get_node("narrative/%portrait").visible, "Hide portrait " + id)
	elif shadow or step >= 5:
		var tint := overlay.color
		if dream_step >= 11 or step >= 5:
			_game._check(tint.a > 0, "Visible temple shadow " + id)
		_game._check(
			tint.r > tint.g and tint.r > tint.b and tint.a >= 0 and tint.a < 1, "Red tint " + id
		)


func check_transitions(screen: Node) -> void:
	var curtain := screen.get_node("%curtain") as ColorRect
	var tint := screen.get_node("%ending_filter") as ColorRect
	var art := screen.get_node("%dream_art") as TextureRect
	_game._check(curtain.get_index() > screen.get_node("%portrait").get_index(), "Cover portraits")
	_game._check(curtain.get_index() < screen.get_node("%dialogue").get_index(), "Keep words")
	curtain.flash_duration = 0.1
	curtain.white_duration = 0.1
	curtain.black_duration = 0.1
	screen.fade_duration = 0.1
	var story: NarrativeLoader = _game.main.story
	await _check_power(screen, story.later.power)
	for branch in [
		story.later.lust.dream_3.positive,
		story.later.lust.dream_3.negative,
		story.later.lust.ending.negative,
		story.dreams.wealth["3"].positive.dialogue,
		story.dreams.wealth["3"].negative.dialogue,
		story.later.wealth.ending.negative,
	]:
		var ending: bool = "_ending_" in branch[0].id
		screen.play(branch, GameManager.Phase.ENDING if ending else GameManager.Phase.DREAM)
		for i in branch.size():
			if i > 0:
				screen.index = i
				screen._show_line()
			var id: String = branch[i].id
			match id:
				"lust_dream_3_positive_04":
					_game._check(art.scale.y > 1.0, "Shake overscan")
				"lust_dream_3_positive_05":
					_game._check(art.position == Vector2.ZERO and art.scale == Vector2.ONE, id)
				"lust_dream_3_negative_07", "lust_ending_negative_06":
					await _game.create_timer(0.2).timeout
					_game._check(tint.color == screen.temple_shadow, id)
				"lust_dream_3_positive_14", "lust_dream_3_negative_10":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.WHITE, id)
				"wealth_dream_3_positive_12", "wealth_dream_3_negative_04":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.WHITE, id)
				"lust_dream_3_positive_15", "lust_dream_3_negative_11", "wealth_dream_3_positive_13":
					await _game.create_timer(0.2).timeout
					_game._check(not curtain.visible, id)
				"lust_ending_negative_08":
					await _game.create_timer(0.2).timeout
					_game._check(not curtain.visible and tint.color.a < screen.temple_shadow.a, id)
				"lust_dream_3_negative_19", "lust_ending_negative_07", "lust_ending_negative_18":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.BLACK, id)
				"wealth_dream_3_negative_06":
					_game._check(curtain.visible and curtain.color == Color.BLACK, id)
			if id.begins_with("wealth_ending_negative_"):
				_game._check(curtain.visible and curtain.color == Color.BLACK, id)


func _check_power(screen: Node, power: Dictionary) -> void:
	var curtain: ColorRect = screen.get_node("%curtain")
	var tint: ColorRect = screen.get_node("%ending_filter")
	for branch in [
		power.dream_2.intro,
		power.dream_2.negative,
		power.dream_3.positive,
		power.dream_3.negative,
		power.ending.positive,
		power.ending.negative
	]:
		var ending: bool = "_ending_" in branch[0].id
		var art: TextureRect = screen.get_node("%background" if ending else "%dream_art")
		screen.play(branch, GameManager.Phase.ENDING if ending else GameManager.Phase.DREAM)
		_game._check(not curtain.visible and not tint.visible, "Reset power effects")
		for i in range(1, branch.size()):
			screen.index = i
			screen._show_line()
			var id: String = branch[i].id
			match id:
				"power_dream_2_intro_08":
					await _game.create_timer(0.2).timeout
					_game._check(
						curtain.visible and is_equal_approx(curtain.color.a, curtain.miracle_alpha),
						id
					)
				"power_dream_2_negative_11":
					_game._check(art.scale.y > 1.0 and curtain.color == Color.WHITE, id)
					await _game.create_timer(0.2).timeout
					_game._check(not curtain.visible and tint.color == screen.temple_shadow, id)
				"power_dream_3_positive_11", "power_ending_positive_17":
					_game._check(curtain.visible and curtain.color == Color.WHITE, id)
				"power_dream_3_positive_33", "power_ending_positive_04":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.WHITE, id)
				"power_dream_3_positive_12", "power_ending_positive_05":
					await _game.create_timer(0.2).timeout
					_game._check(not curtain.visible and not tint.visible, id)
				"power_dream_3_negative_12":
					_game._check(art.scale.y > 1.0, id)
					await _game.create_timer(0.2).timeout
					_game._check(tint.color.a > screen.temple_shadow.a, id)
				"power_dream_3_negative_13":
					await _game.create_timer(0.2).timeout
					_game._check(tint.color.a < screen.temple_shadow.a, id)
				"power_dream_3_negative_21":
					_game._check(curtain.visible and curtain.color == Color.BLACK, id)
				"power_ending_negative_05":
					_game._check(art.scale.y > 1.0 and tint.color == screen.temple_shadow, id)
				"power_ending_negative_06":
					_game._check(art.position == Vector2.ZERO and art.scale == Vector2.ONE, id)

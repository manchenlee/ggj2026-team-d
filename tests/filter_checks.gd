extends RefCounted

var _game: SceneTree


func _init(game: SceneTree) -> void:
	_game = game


func check_title_background(ending: String) -> void:
	var screen: Node = _game.main.get_node("narrative")
	var altar: Node = _game.main.get_node("altar/%background")
	_game._check(
		screen.get_node("%previous_art/image").texture == null, ending + " cleared overlay"
	)
	_game._check(
		screen.get_node("%background").texture == altar.texture, ending + " restored altar"
	)


func check_scene_art(line: Dictionary, dreaming: bool) -> void:
	var main: Node = _game.main
	var expected: String = (
		{
			"主角房間": "protagonist_room",
			"女主房間": "protagonist_room",
			"豪宅": "mansion",
			"倉庫": "warehouse",
			"教堂": "church",
			"彩券行": "lottery_shop",
			"公園": "park",
			"神殿": "dream_d1_power",
			"餐廳": "fine_dining_restaurant",
			"電影院": "cinema_lobby",
		}
		. get(line.get("scene", ""), "")
	)
	if (
		line.get("id", "")
		in [
			"lust_reality_3_negative_20", "lust_reality_3_negative_21", "lust_reality_3_negative_22"
		]
	):
		expected = "cinema_auditorium"
	var id: String = line.get("id", "")
	if id.begins_with("day_one_bedtime_"):
		expected = "protagonist_room"
	elif id.begins_with("lust_ending_negative_") and id.get_slice("_", 3).to_int() < 8:
		expected = "protagonist_room"
	elif id.begins_with("lust_ending_negative_"):
		expected = "ending_lust_negative"
		_game._check(not main.get_node("narrative/%portrait").visible, "No portrait over ending CG")
	elif (
		id
		in [
			"day_one_power_gifts",
			"day_one_power_pottery",
			"day_one_power_business",
			"day_one_power_priest",
			"day_one_power_familiar",
			"day_one_power_memory",
			"day_one_power_closing"
		]
	):
		expected = "dream_d1_power"
	elif (
		id.begins_with("day_one_power_")
		or (id.begins_with("power_dream_2_positive_") and id.get_slice("_", 4).to_int() <= 3)
		or (id.begins_with("power_dream_2_negative_") and id.get_slice("_", 4).to_int() <= 10)
	):
		expected = "dream_d1_power_cg"
	elif (
		id.begins_with("power_dream_3_positive_") and id.get_slice("_", 4).to_int() in range(22, 27)
	):
		expected = ""
		_game._check(
			not main.get_node("narrative/%portrait").visible, "White screen hides portrait"
		)
	elif id == "power_dream_3_negative_21":
		expected = "protagonist_room"
	elif id.begins_with("lust_dream_3_negative_"):
		expected = "park"
	elif id.begins_with("lust_dream_2_negative_"):
		expected = (
			"dream_d2_lust_negative" if id.get_slice("_", 4).to_int() >= 11 else "protagonist_room"
		)
	elif id.begins_with("power_dream_3_positive_") and id.get_slice("_", 4).to_int() >= 27:
		expected = "dream_d3_power_positive"
	elif id.begins_with("wealth_dream_3_positive_"):
		expected = "altar_background"
	var node := "%dream_art" if dreaming else "%background"
	var art: TextureRect = main.get_node("narrative").get_node(node)
	if expected:
		var path := "res://assets/backgrounds/%s.png" % expected
		_game._check(
			art.texture != null and art.texture.resource_path == path,
			line.get("id", "") + " " + path
		)
	elif dreaming:
		if _game.game.day != 1:
			_game._check(art.texture == null, "Unmapped dreams keep white backdrop")
	elif line.get("background", "") == "":
		_game._check(
			art.texture == main.get_node("altar").get_node("%background").texture,
			"Default dialogue background"
		)


func check_line(id: String) -> void:
	var overlay: ColorRect = _game.main.get_node("narrative/%ending_filter")
	var step := id.get_slice("_", 3).to_int() if id.begins_with("power_ending_negative_") else 0
	if step == 8:
		# Leave an effect playing to exercise the cut on the next line.
		_game.main.get_node("sfx").on_offered("good")
	elif step >= 9:
		_game._check(not _game.main.get_node("sfx/ui").playing, "Silent UI: " + id)
		for player in _game.main.get_children():
			if player is AudioStreamPlayer and player.bus in [&"BGM", &"SFX"]:
				_game._check(not player.playing, "Silent blackout: " + id + " " + player.name)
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
		var line := id.get_slice("_", 4).to_int()
		if line >= 18:
			return  # Rapid clicks may advance during the fade.
		shadow = line >= 7
	elif id.begins_with("power_ending_positive_"):
		shadow = id.get_slice("_", 3).to_int() in [3, 4, 10, 11, 12, 13, 14, 15, 16]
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
		story.later.lust.ending.positive,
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
				"lust_dream_3_positive_13", "lust_dream_3_negative_10":
					if id == "lust_dream_3_negative_10":
						await (
							_game
							. create_timer(screen.get_node("%portrait/duel").dissolve_duration)
							. timeout
						)
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.WHITE, id)
				"wealth_dream_3_negative_03":
					var previous: ColorRect = screen.get_node("%previous_art")
					_game._check(previous.visible and not curtain.visible, "Church without flash")
					_game._check(
						previous.get_node("image").texture.resource_path.ends_with("mansion.png"),
						id
					)
					await _game.create_timer(0.2).timeout
					_game._check(not previous.visible and not curtain.visible, "Church visible")
				"wealth_dream_3_negative_05":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.BLACK, id)
				"lust_ending_positive_18", "wealth_dream_3_positive_12":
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
		if branch[0].id == "power_ending_positive_01":
			_game._check(curtain.visible and curtain.color == Color.BLACK, "Warehouse starts black")
			await _game.create_timer(screen.fade_duration * 0.5).timeout
			_game._check(0 < curtain.color.a and curtain.color.a < 1, "Warehouse fades in")
			await _game.create_timer(screen.fade_duration).timeout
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
				"power_dream_2_negative_10":
					_game._check(art.texture == screen.CROWD, id)
				"power_dream_2_negative_11":
					_game._check(
						(
							art.texture != screen.CROWD
							and not screen.get_node("%previous_art").visible
						),
						"Thunder cuts directly to temple"
					)
					_game._check(art.scale.y > 1.0 and curtain.color == Color.WHITE, id)
					await _game.create_timer(0.2).timeout
					_game._check(not curtain.visible and tint.color == screen.temple_shadow, id)
				"power_dream_3_positive_11", "power_dream_3_positive_11b", "power_ending_positive_17":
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
				"power_dream_3_positive_31", "power_dream_3_negative_13":
					_game._check(art.scale.y > 1.0, id)
				"power_dream_3_negative_17":
					var deep := Color(screen.temple_shadow, curtain.deep_shadow_alpha)
					_game._check(tint.visible and tint.color == deep, id)
				"power_dream_3_negative_18":
					await _game.create_timer(0.2).timeout
					_game._check(not tint.visible, id)
				"power_ending_positive_10", "power_ending_positive_16":
					await _game.create_timer(0.2).timeout
					_game._check(tint.visible and tint.color == screen.temple_shadow, id)
				"power_dream_3_negative_21":
					_game._check(curtain.visible and curtain.color == Color.BLACK, id)
				"power_ending_negative_05":
					_game._check(art.scale.y > 1.0 and tint.color == screen.temple_shadow, id)
				"power_ending_negative_06":
					_game._check(art.position == Vector2.ZERO and art.scale == Vector2.ONE, id)


func check_prologue(screen: Node) -> void:
	var story: Dictionary = _game.main.story.prologue
	var curtain: ColorRect = screen.get_node("%curtain")
	var art: TextureRect = screen.get_node("%background")
	var reveal: Control = screen.get_node("%reveal")
	for lines in [story.dialogue, story.branches.burn, story.branches.eat, story.branches.cast]:
		var intro: bool = lines == story.dialogue
		var phase := GameManager.Phase.PROLOGUE if intro else GameManager.Phase.PROLOGUE_BRANCH
		screen.play(lines, phase)
		for i in lines.size():
			if i > 0:
				screen.index = i
				screen._show_line()
			var id: String = lines[i].id
			match id:
				"prologue_intro_dawn", "prologue_burn_lighter", "prologue_burn_silence":
					_game._check(not curtain.visible, id)
				"prologue_intro_stomach", "prologue_intro_shock":
					_game._check(art.scale == Vector2.ONE and reveal.position == Vector2.ZERO, id)
				"prologue_intro_noise":
					_game._check(art.scale.y > 1.0, id)
				"prologue_intro_pause", "prologue_intro_chance", "prologue_cast_throw":
					_game._check(not curtain.visible and art.scale == Vector2.ONE, id)
				"prologue_eat_stomach", "prologue_eat_wail", "prologue_eat_meal":
					_game._check(not curtain.visible and art.scale == Vector2.ONE, id)
				"prologue_intro_devotion":
					await _game.create_timer(0.2).timeout
					_game._check(
						curtain.visible and curtain.color.r == 1 and curtain.color.a > 0, id
					)
				"prologue_intro_voice", "prologue_intro_command":
					_game._check(art.scale.y > 1.0, id)
					await _game.create_timer(0.2).timeout
					var tint := Color(screen.temple_shadow, curtain.command_alpha)
					_game._check(
						curtain.visible and curtain.color == tint and 0 < tint.a and tint.a <= 0.15,
						id
					)
				"prologue_intro_protest", "prologue_eat_strange":
					await _game.create_timer(0.2).timeout
					_game._check(not curtain.visible and reveal.position == Vector2.ZERO, id)
				"prologue_burn_neighbors", "prologue_cast_desire":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.BLACK, id)
				"prologue_eat_feast":
					_game._check(reveal.scale.x > 1.0 and art.scale.y > 1.0, id)
				"prologue_eat_feathers":
					_game._check(
						reveal.scale == Vector2.ONE and reveal.position == Vector2.ZERO, id
					)
				"prologue_eat_aroma":
					_game._check(not curtain.visible and not reveal.visible, id)
				"prologue_eat_delicious":
					await _game.create_timer(0.2).timeout
					_game._check(curtain.visible and curtain.color == Color.WHITE, id)

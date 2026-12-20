extends SceneTree

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)


func _run() -> void:
	var scene := preload("res://scenes/narrative.tscn").instantiate()
	root.add_child(scene)
	var portrait := scene.get_node("%portrait") as TextureRect
	var deity := portrait.get_node("deity") as TextureRect
	var story := NarrativeLoader.new()
	_check(story.load_all(), "Load dialogue")
	_check_deity_layout(scene, story)
	_check_lust_dream(scene, story.later.lust.dream_3)
	_check_prop_reveals(scene, story)
	var lines: Array = story.later.lust.dream_2.positive
	var by_id := {}
	for line in lines:
		by_id[line.id] = line
	var panel := scene.get_node("%prop_panel") as PanelContainer
	for line in story.later.lust.reality_2.positive:
		if line.id == "lust_reality_2_positive_05":
			scene.play([line], GameManager.Phase.REALITY)
	var art := panel.get_node("art") as TextureRect
	_check(
		panel.visible and art.texture == preload("res://assets/props/milk_candy.png"),
		"Reality candy cue"
	)
	scene.play(
		[by_id.lust_dream_2_positive_11, by_id.lust_dream_2_positive_12], GameManager.Phase.DREAM
	)
	_check(panel.visible, "Dream candy cue")
	scene.index = 1
	scene._show_line()
	_check(not panel.visible, "Clear candy on next line")
	var variant: Dictionary = by_id.lust_dream_2_positive_11.duplicate()
	variant.cue = "顯示道具：牛奶糖"
	scene.play([variant], GameManager.Phase.DREAM)
	_check(panel.visible, "Alternate candy cue")
	variant.id = "wealth_dream_2_test"
	scene.play([variant], GameManager.Phase.DREAM)
	_check(not panel.visible, "Only the lust route shows candy")
	var card_seen := false
	for line in story.later.wealth.reality_2.intro:
		scene.play([line], GameManager.Phase.REALITY)
		if line.id == "wealth_reality_2_intro_04":
			card_seen = (
				panel.visible and art.texture == preload("res://assets/props/black_card.png")
			)
			_check(panel.get_global_rect().get_center() == scene.size / 2, "Centered prop")
		else:
			_check(not panel.visible, line.id)
	_check(card_seen, "Black card revealed with the note")
	scene.play([by_id.lust_dream_2_positive_18], GameManager.Phase.DREAM)
	_check(deity.visible and not portrait.texture, "Deity shown")
	var frame := deity.texture as AtlasTexture
	_check(frame.atlas.get_width() == frame.region.size.x * 3, "Three frames")
	deity._process(1.0 / deity.frames_per_second)
	portrait.show_line(by_id.lust_dream_2_positive_19, false)
	_check(deity.visible and frame.region.position.x > 0, "Animation continues during reply")
	portrait.show_line(by_id.lust_dream_2_positive_20, false)
	_check(not deity.visible and not portrait.texture, "Narration clears portrait")
	portrait.show_line({"speaker": "青梅竹馬"}, false)
	portrait.show_line({"speaker": "我"}, false)
	_check(portrait.texture != null and not deity.visible, "Friend stays during reply")
	portrait.show_line({"speaker": "信徒"}, false)
	_check(not portrait.texture and not deity.visible, "Other speaker clears portrait")
	portrait.show_line({"speaker": "邪神"}, false)
	_check(deity.visible, "Deity alias")
	scene.play([by_id.lust_dream_2_positive_19], GameManager.Phase.DREAM)
	_check(not deity.visible and not portrait.texture, "New dialogue resets portrait")
	portrait.show_line({"speaker": "？？？", "id": "prologue_intro_voice"}, false)
	_check(not deity.visible and not portrait.texture, "Prologue voice stays hidden")
	for speaker in ["服務生", "祭司？", "執事"]:
		portrait.show_line({"speaker": speaker}, true)
		_check(portrait.texture == portrait.FRIEND, speaker)
	for line in story.day_one.power.dialogue:
		if line.id == "day_one_power_priest":
			scene.play([line], GameManager.Phase.DREAM)
			_check(portrait.texture == portrait.FRIEND, "Priest narration")
	_check_dreams(scene, story)
	quit(int(failures > 0))


func _check_deity_layout(scene: Control, story: NarrativeLoader) -> void:
	var deity := scene.get_node("%portrait/deity") as TextureRect
	var dreams := [
		story.dreams.wealth["2"].negative.dialogue,
		story.dreams.wealth["3"].negative.dialogue,
		story.later.lust.dream_2.positive,
		story.later.lust.dream_3.negative,
		story.later.power.dream_3.negative,
	]
	for lines: Array in dreams:
		scene.play(lines, GameManager.Phase.DREAM)
		var found := false
		for i in lines.size():
			scene.index = i
			scene._show_line()
			if lines[i].speaker not in ["彩券行老闆", "黑天額魔神", "邪神"]:
				continue
			found = true
			_check(deity.is_visible_in_tree() and deity.is_processing(), lines[i].id)
			_check(
				(
					deity.get_global_rect().has_area()
					and deity.get_global_rect() == scene.get_global_rect()
				),
				"Deity fills viewport at " + lines[i].id
			)
			break
		_check(found, "Missing deity dialogue in " + lines[0].id)


func _check_dreams(scene: Node, story: NarrativeLoader) -> void:
	var portrait := scene.get_node("%portrait") as TextureRect
	var deity := portrait.get_node("deity") as TextureRect
	for route in ["wealth", "lust", "power"]:
		scene.play(story.day_one[route].dialogue, GameManager.Phase.DREAM)
		for i in scene.lines.size():
			scene.index = i
			scene._show_line()
			_check(not portrait.visible, scene.lines[i].id)
	var branch: Array = story.later.lust.dream_2.negative
	scene.play(branch, GameManager.Phase.DREAM)
	_check(not portrait.visible, "CG hides portraits")
	for i in branch.size():
		if branch[i].speaker == "黑天額魔神":
			scene.index = i
			scene._show_line()
			_check(not portrait.visible, "CG takes priority over deity")
	for result in ["positive", "negative"]:
		for line in story.dreams.wealth["2"][result].dialogue:
			if line.speaker != "彩券行老闆":
				continue
			scene.play([line], GameManager.Phase.DREAM)
			_check(portrait.visible, "Lottery shop restores portraits")
			_check(deity.visible == (result == "negative"), line.id)
			_check((portrait.texture == portrait.FRIEND) == (result == "positive"), line.id)


func _check_lust_dream(scene: Node, dream: Dictionary) -> void:
	var portrait := scene.get_node("%portrait") as TextureRect
	var deity := portrait.get_node("deity") as TextureRect
	for result in ["positive", "negative"]:
		scene.play(dream.intro + dream[result], GameManager.Phase.DREAM)
		for i in range(1, scene.lines.size()):
			scene.index = i
			scene._show_line()
			var id: String = scene.lines[i].id
			match id:
				"lust_dream_3_positive_01", "lust_dream_3_positive_16", "lust_dream_3_positive_29":
					_check(portrait.texture == portrait.FRIEND and not deity.visible, id)
					_check(portrait.self_modulate == Color.WHITE, id)
				"lust_dream_3_negative_01", "lust_dream_3_negative_09":
					_check(portrait.texture == portrait.FRIEND and not deity.visible, id)
					_check(portrait.self_modulate == Color.BLACK, id)
				"lust_dream_3_positive_09", "lust_dream_3_negative_11", "lust_dream_3_negative_14":
					_check(deity.is_visible_in_tree() and deity.is_processing(), id)
					_check(not portrait.texture, id)
				"lust_dream_3_positive_12", "lust_dream_3_negative_10":
					_check(not portrait.texture and not deity.visible, id)


func _check_prop_reveals(scene: Node, story: NarrativeLoader) -> void:
	var panel := scene.get_node("%prop_panel") as PanelContainer
	var art := panel.get_node("art") as TextureRect
	var expected := {
		"lust_reality_3_positive_15": "old_tin_box",
		"wealth_dream_2_positive_09": "lottery_ticket",
		"wealth_dream_2_negative_09": "lottery_ticket",
		"wealth_reality_3_intro_01": "lottery_ticket",
		"wealth_dream_3_positive_02": "will_letter",
	}
	var groups := [
		story.later.lust.reality_3.positive,
		story.later.wealth.reality_3.intro,
		story.dreams.wealth["2"].positive.dialogue,
		story.dreams.wealth["2"].negative.dialogue,
		story.dreams.wealth["3"].positive.dialogue,
	]
	for lines in groups:
		for line in lines:
			var phase := (
				GameManager.Phase.DREAM if "_dream_" in line.id else GameManager.Phase.REALITY
			)
			scene.play([line], phase)
			if not expected.has(line.id):
				_check(not panel.visible, line.id)
				continue
			var path := "res://assets/props/%s.png" % expected[line.id]
			_check(
				panel.visible and art.texture != null and art.texture.resource_path == path, line.id
			)
			expected.erase(line.id)
	_check(expected.is_empty(), "Missing prop reveals: %s" % str(expected.keys()))

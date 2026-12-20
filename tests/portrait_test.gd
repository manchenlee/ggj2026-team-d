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
	var lines: Array = story.later.lust.dream_2.positive
	var by_id := {}
	for line in lines:
		by_id[line.id] = line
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


func _check_dreams(scene: Node, story: NarrativeLoader) -> void:
	var portrait := scene.get_node("%portrait") as TextureRect
	var deity := portrait.get_node("deity") as TextureRect
	for route in ["wealth", "lust"]:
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

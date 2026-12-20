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
	var lines: Array = (
		JSON
		. parse_string(FileAccess.get_file_as_string("res://data/later_days.json"))
		. lust
		. dream_2
		. positive
	)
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
	quit(int(failures > 0))

extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var screen := preload("res://scenes/narrative.tscn").instantiate()
	root.add_child(screen)
	var words: RichTextLabel = screen.get_node("%words")
	var story = JSON.parse_string(FileAccess.get_file_as_string("res://data/later_days.json"))
	var counts: Array[int] = []
	for line in story.power.ending.negative:
		screen._show_words(line.text, line.id)
		screen.get_node("%typewriter").set_process(false)
		words.visible_characters = -1
		await process_frame
		await process_frame
		if words.get_parsed_text() != line.text or words.get_line_count() > 2:
			push_error(line.id)
			quit(1)
			return
		if line.id not in screen.erosion_strength:
			continue
		var font := words.get_theme_font("normal_font").get_rids()[0]
		var effect := preload("res://scenes/text_erosion.gd").new()
		var changed := 0
		for i in line.text.length():
			var fx := CharFXTransform.new()
			fx.font = font
			fx.relative_index = i
			fx.env = {"strength": screen.erosion_strength[line.id]}
			effect._process_custom_fx(fx)
			changed += int(fx.glyph_index != 0)
		print(line.id, " ", changed)
		counts.append(changed)
	if (
		counts.size() != 3
		or not (0 < counts[0] and counts[0] < counts[1] and counts[1] < counts[2])
	):
		push_error("Expected three increasing erosion levels")
		quit(1)
		return
	quit()

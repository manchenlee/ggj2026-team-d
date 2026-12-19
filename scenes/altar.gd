extends Control

signal offered(value: String)
signal rolled
signal dream_requested
signal miracle_finished

const PHASE := GameManager.Phase


func _ready() -> void:
	%good.pressed.connect(offered.emit.bind("good"))
	%bad.pressed.connect(offered.emit.bind("bad"))
	%roll.pressed.connect(rolled.emit)
	%proceed.pressed.connect(dream_requested.emit)
	%finish.pressed.connect(miracle_finished.emit)


func render(game: GameManager, ui: Dictionary) -> void:
	%status.text = ui.day % [game.day, game.config.total_days, ui[game.route]]
	%probability_bar.visible = game.phase in [PHASE.OFFERING, PHASE.DIVINATION]
	if game.phase == PHASE.OFFERING:
		%probability_bar.show_bias(game.locked_bias, false)
	elif game.phase == PHASE.DIVINATION and game.result.is_empty():
		%probability_bar.show_bias(game.preview_bias, true)
	%jiaobei.visible = game.phase == PHASE.DIVINATION
	%caption.visible = not %jiaobei.visible and %objects.get_child_count() == 0
	%objects.visible = not %jiaobei.visible
	%jiaobei_default.visible = game.result.is_empty()
	%jiaobei_positive.visible = game.result == "positive"
	%jiaobei_negative.visible = game.result == "negative"
	%choices.visible = game.phase == PHASE.OFFERING
	%roll.visible = game.phase == PHASE.DIVINATION and game.result.is_empty()
	%proceed.visible = game.phase == PHASE.DIVINATION and not game.result.is_empty()
	%finish.visible = game.phase == PHASE.MIRACLE
	%message.text = ui.offer if game.offering.is_empty() else ui[game.offering]
	if %finish.visible:
		%message.text = ui.miracle
	elif %proceed.visible:
		%message.text = ui[game.result]


func clear_objects() -> void:
	for child in %objects.get_children():
		child.free()
	%caption.show()


func display_objects(items: Array, replace: bool) -> void:
	if replace:
		clear_objects()
	%caption.hide()
	for item in items:
		var art := NarrativeLoader.texture(item.get("texture", ""))
		var node: Control
		if art:
			var picture := TextureRect.new()
			picture.texture = art
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			node = picture
		else:
			var label := Label.new()
			label.text = item.placeholder_label
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", 40)
			node = label
		node.name = item.id
		%objects.add_child(node)
		node.size = Vector2(760, 360)
		node.set_anchors_preset(Control.PRESET_CENTER)
		node.position = (
			(%objects.size - node.size) / 2 + Vector2(item.position[0], item.position[1])
		)

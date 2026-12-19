extends Control

signal offered(value: String)
signal rolled
signal dream_requested
signal miracle_finished

const PHASE := GameManager.Phase

@export_group("Jiaobei")
@export var offering_y_offset: float = 44.0
@export var roll_y_offset: float = 24.0
@export_range(0.05, 2.0, 0.05) var result_duration: float = 0.4

var _result_motion: Tween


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
	_show_jiaobei(game)
	%choices.visible = game.phase == PHASE.OFFERING
	%roll.visible = game.phase == PHASE.DIVINATION and game.result.is_empty()
	%proceed.visible = game.phase == PHASE.DIVINATION and not game.result.is_empty()
	%finish.visible = game.phase == PHASE.MIRACLE
	%message.text = ui.offer if game.offering.is_empty() else ui[game.offering]
	if %finish.visible:
		%message.text = ui.miracle
	elif %proceed.visible:
		%message.text = ui[game.result]


func _show_jiaobei(game: GameManager) -> void:
	var choosing := game.phase == PHASE.OFFERING
	var rolling := game.phase == PHASE.DIVINATION
	var was_ready: bool = %hand.visible
	%hand.visible = rolling and game.result.is_empty()
	if not rolling and _result_motion:
		_result_motion.kill()
		_result_motion = null
	%jiaobei.visible = choosing or rolling
	%caption.visible = not %jiaobei.visible and %objects.get_child_count() == 0
	%objects.visible = not rolling
	%jiaobei_default.visible = choosing or game.result.is_empty()
	%jiaobei_default.position.y = offering_y_offset if choosing else roll_y_offset
	%jiaobei_positive.visible = rolling and game.result == "positive"
	%jiaobei_negative.visible = rolling and game.result == "negative"
	if was_ready and rolling and not game.result.is_empty():
		var picture: TextureRect = (
			%jiaobei_positive if %jiaobei_positive.visible else %jiaobei_negative
		)
		picture.position.y = %jiaobei_default.position.y
		_result_motion = create_tween()
		_result_motion.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_result_motion.tween_property(picture, "position:y", 0.0, result_duration)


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

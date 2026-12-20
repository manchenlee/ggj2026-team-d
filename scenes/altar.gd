extends Control

signal offered(value: String)
signal rolled
signal dream_requested
signal miracle_finished

const PHASE := GameManager.Phase

const WHITE_ART := [
	preload("res://assets/offerings/chocolate.png"),
	preload("res://assets/offerings/braised_pork_rice.png"),
	preload("res://assets/offerings/roast_goose.png"),
]
const BLACK_ART := [
	preload("res://assets/offerings/potato_chips.png"),
	preload("res://assets/offerings/pork_blood_soup.png"),
	preload("res://assets/offerings/shark_fin_soup.png"),
]

@export_group("Jiaobei")
@export var roll_y_offset: float = 24.0
@export_range(0.05, 2.0, 0.05) var result_duration: float = 0.4

@export_group("Offerings")
@export var day_three_plate_spacing: float = 920.0
@export var white_names: PackedStringArray
@export var black_names: PackedStringArray
@export_range(1.0, 1.2, 0.01) var hover_scale: float = 1.05
@export_range(0.05, 0.5, 0.01) var hover_duration: float = 0.15

var _game: GameManager
var _hover_motion: Dictionary[Button, Tween] = {}
var _result_motion: Tween

@onready var _hint: Label = %offering_hint
@onready var _good_label: String = %good.text
@onready var _bad_label: String = %bad.text


func _ready() -> void:
	for button: Button in [%good, %bad]:
		button.mouse_entered.connect(_hover_offering.bind(button, true))
		button.mouse_exited.connect(_hover_offering.bind(button, false))
		button.hidden.connect(_reset_hover.bind(button))
	%good.pressed.connect(offered.emit.bind("good"))
	%bad.pressed.connect(offered.emit.bind("bad"))
	%roll.pressed.connect(rolled.emit)
	%proceed.pressed.connect(dream_requested.emit)
	%finish.pressed.connect(miracle_finished.emit)


func render(game: GameManager, ui: Dictionary) -> void:
	_game = game
	%status.text = ui.day % [game.day, game.config.total_days, ui[game.route]]
	var presenting := game.phase == PHASE.PRESENT_OFFERING
	var was_presenting: bool = not $content.visible
	$content.visible = not presenting
	$environment.visible = not presenting
	%status.visible = not presenting
	%probability_bar.visible = game.phase != PHASE.MIRACLE
	if game.phase == PHASE.OFFERING:
		_set_offering(%good, _good_label, WHITE_ART, game.day)
		_set_offering(%bad, _bad_label, BLACK_ART, game.day)
		%probability_bar.show_bias(game.baseline, false)
	elif (
		presenting
		or (game.phase == PHASE.DIVINATION and game.result.is_empty() and not was_presenting)
	):
		%probability_bar.show_bias(game.locked_probability, true)
	_show_jiaobei(game)
	%choices.visible = game.phase == PHASE.OFFERING
	%roll.visible = game.phase == PHASE.DIVINATION and game.result.is_empty()
	%proceed.visible = game.phase == PHASE.DIVINATION and not game.result.is_empty()
	%finish.visible = game.phase == PHASE.MIRACLE
	%message.text = ui.offer if %choices.visible else ""
	if game.phase == PHASE.MIRACLE:
		%typewriter.start()


func _input(event: InputEvent) -> void:
	# Godot maps the primary touch to a mouse click. Handle only that event.
	if not event is InputEventMouseButton or not %typewriter.accepts_confirm(event):
		return
	for button: Button in [%roll, %proceed, %finish]:
		if button.is_visible_in_tree() and not button.disabled:
			get_viewport().set_input_as_handled()
			button.pressed.emit()
			return


func _set_offering(button: Button, label: String, images: Array, day: int) -> void:
	var index := day - 1
	var art: Texture2D = images[index] if index >= 0 and index < images.size() else null
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.icon = art
	button.flat = art != null
	button.text = "" if art else label
	_hint.hide()
	button.size = Vector2(360, 86)
	button.position.y = -button.size.y
	var is_white := button == %good
	var width: float = %choices.size.x
	button.position.x = -button.size.x if is_white else width
	if day == 3:
		var spacing := -day_three_plate_spacing if is_white else day_three_plate_spacing
		button.position.x = (width + spacing - button.size.x) / 2.0


func _reset_hover(button: Button) -> void:
	if _hover_motion.has(button):
		_hover_motion[button].kill()
		_hover_motion.erase(button)
	_hint.hide()
	button.scale = Vector2.ONE


func _hover_offering(button: Button, hovered: bool) -> void:
	if not _game or _game.phase != PHASE.OFFERING or not button.is_visible_in_tree():
		return
	var target_bias := float(_game.baseline)
	if hovered:
		var choice := "good" if button == %good else "bad"
		target_bias = _game.hover_preview(choice)
	%probability_bar.show_bias(target_bias, true, hover_duration)
	if not button.icon:
		return
	var names := white_names if button == %good else black_names
	var index := _game.day - 1
	_hint.visible = hovered and index >= 0 and index < names.size()
	if _hint.visible:
		_hint.text = names[index]
		_hint.reset_size()
		var center := button.position + button.size / 2
		_hint.position = (
			center - Vector2(_hint.size.x / 2, button.size.y * hover_scale / 2 + _hint.size.y)
		)
	if _hover_motion.has(button):
		_hover_motion[button].kill()
	button.pivot_offset = button.size / 2
	var motion := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_hover_motion[button] = motion
	var target := Vector2.ONE * hover_scale if hovered else Vector2.ONE
	motion.tween_property(button, "scale", target, hover_duration)


func _show_jiaobei(game: GameManager) -> void:
	var choosing := game.phase == PHASE.OFFERING
	var rolling := game.phase == PHASE.DIVINATION
	var was_ready: bool = %hand.visible
	%hand.visible = rolling and game.result.is_empty()
	if not rolling and _result_motion:
		_result_motion.kill()
		_result_motion = null
	%jiaobei.visible = rolling
	%caption.visible = not choosing and not rolling and %objects.get_child_count() == 0
	%objects.visible = not rolling
	%jiaobei_default.visible = rolling and game.result.is_empty()
	%jiaobei_default.position.y = roll_y_offset
	%jiaobei_positive.visible = rolling and game.result == "positive"
	%jiaobei_negative.visible = rolling and game.result == "negative"
	if was_ready and rolling and not game.result.is_empty():
		var picture: TextureRect = (
			%jiaobei_positive if %jiaobei_positive.visible else %jiaobei_negative
		)
		picture.position.y = %jiaobei_default.position.y
		# A quick roll can interrupt the selection tween.
		%probability_bar.show_bias(game.locked_probability, false)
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
		var node := TextureRect.new()
		node.texture = art
		node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.name = item.id
		%objects.add_child(node)
		node.size = Vector2(760, 360)
		node.set_anchors_preset(Control.PRESET_CENTER)
		node.position = (
			(%objects.size - node.size) / 2 + Vector2(item.position[0], item.position[1])
		)

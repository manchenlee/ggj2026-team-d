extends Node

@export_range(0.1, 200.0, 0.1, "or_greater") var characters_per_second := 20.0

var excluded_controls: Array[Control] = []

var _progress := 0.0
var _total := 0

@onready var _label := get_parent()


func _ready() -> void:
	assert(_label is Label or _label is RichTextLabel)
	_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	finish()


func start() -> void:
	_progress = 0.0
	_total = _label.get_total_character_count()
	if _total == 0:
		finish()
		return
	_label.visible_characters = 0
	set_process(true)
	set_process_input(true)


func _process(delta: float) -> void:
	_progress += delta * characters_per_second
	if _progress >= _total:
		finish()
	elif int(_progress) != _label.visible_characters:
		_label.visible_characters = int(_progress)


func finish() -> void:
	_label.visible_characters = -1
	set_process(false)
	set_process_input(false)


func _input(event: InputEvent) -> void:
	if _label.is_visible_in_tree() and accepts_confirm(event):
		get_viewport().set_input_as_handled()
		finish()


func accepts_confirm(event: InputEvent) -> bool:
	# Input reaches typing and line advancement before GUI buttons.
	if event is InputEventMouseButton:
		for control in excluded_controls:
			if control.is_visible_in_tree() and control.get_global_rect().has_point(event.position):
				return false
	return is_confirm(event)


static func is_confirm(event: InputEvent) -> bool:
	return (
		event.is_action_pressed("ui_accept")
		or (
			event is InputEventMouseButton
			and not event.has_meta(&"debug_menu_click")
			and event.button_index == MOUSE_BUTTON_LEFT
			and event.pressed
		)
	)

extends Control

signal completed(source: GameManager.Phase)

var lines: Array
var index: int
var source: GameManager.Phase

@onready var _default_background: Texture2D = %background.texture


func play(dialogue: Array, phase: GameManager.Phase) -> void:
	source = phase
	lines = dialogue
	index = 0
	_show_line()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or %actions.visible or index >= lines.size():
		return
	if (
		not event is InputEventMouseButton
		or event.button_index != MOUSE_BUTTON_LEFT
		or not event.pressed
	):
		return
	get_viewport().set_input_as_handled()
	index += 1
	if index == lines.size():
		completed.emit(source)
	else:
		_show_line()


func _show_line() -> void:
	var line: Dictionary = lines[index]
	%speaker.text = line.speaker
	%words.text = line.text
	%scroll.scroll_vertical = 0
	var background := NarrativeLoader.texture(line.get("background", ""))
	%background.texture = background if background else _default_background
	%portrait.texture = NarrativeLoader.texture(line.get("portrait", ""))

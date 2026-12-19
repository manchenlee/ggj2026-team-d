extends Control

signal completed(source: GameManager.Phase)

var lines: Array
var index: int
var source: GameManager.Phase

@onready var _default_background: Texture2D = %background.texture


func _ready() -> void:
	%advance.pressed.connect(_advance)


func play(dialogue: Array, phase: GameManager.Phase) -> void:
	source = phase
	lines = dialogue
	index = 0
	_show_line()


func _advance() -> void:
	if not visible or index >= lines.size():
		return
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

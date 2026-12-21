extends HBoxContainer

signal advance_requested

const ACCENT := Color("#efb896")

@export_range(0.1, 10.0, 0.1) var auto_delay := 2.0
@export_range(0.05, 1.0, 0.01) var skip_interval := 0.15

var _elapsed := 0.0
var _typing: Node

@onready var _auto: Button = $auto
@onready var _skip: Button = $skip
@onready var _log: Control = %history
@onready var _entries: RichTextLabel = %entries


func _ready() -> void:
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 31
	for button: Button in [_auto, _skip, $log]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			button.add_theme_stylebox_override(state, empty)
		button.add_theme_color_override("font_color", Color("#fff4eb"))
		for state in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(state, ACCENT)
		button.draw.connect(_draw_icon.bind(button))
	_auto.pressed.connect(_toggle.bind(_auto, _skip))
	_skip.pressed.connect(_toggle.bind(_skip, _auto))
	$log.pressed.connect(_open_log)
	%close_history.pressed.connect(_log.hide)
	visibility_changed.connect(stop)
	stop()


func setup(typing: Node) -> void:
	_typing = typing


func record(line: Dictionary, already_read: bool) -> void:
	if not already_read and _skip.button_pressed:
		stop()
	_skip.disabled = not already_read
	_skip.modulate.a = 1.0 if already_read else 0.45
	_elapsed = 0.0
	if _skip.button_pressed:
		_typing.finish()
	if _entries.get_total_character_count() > 0:
		_entries.add_text("\n\n")
	if not line.speaker.is_empty():
		_entries.push_color(ACCENT)
		_entries.add_text(line.speaker + "\n")
		_entries.pop()
	_entries.add_text(line.text)


func reset() -> void:
	stop()
	_log.hide()
	_entries.clear()


func stop() -> void:
	_auto.button_pressed = false
	_skip.button_pressed = false
	set_process(false)


func _toggle(button: Button, other: Button) -> void:
	other.button_pressed = false
	_elapsed = 0.0
	set_process(button.button_pressed)
	if _skip.button_pressed:
		_typing.finish()


func _process(delta: float) -> void:
	if _typing.is_processing():
		return
	_elapsed += delta
	if _elapsed >= (skip_interval if _skip.button_pressed else auto_delay):
		_elapsed = 0.0
		advance_requested.emit()


func _open_log() -> void:
	stop()
	_log.show()
	_entries.scroll_to_line(_entries.get_line_count() - 1)


func _draw_icon(button: Button) -> void:
	var y := button.size.y / 2.0
	if button == $log:
		for offset in [-7, 0, 7]:
			var width := 14 if offset == 7 else 20
			button.draw_rect(Rect2(2, y + offset - 1, width, 2), ACCENT)
		return
	var double := button == _skip
	var w := 11 if double else 16
	for x in [1, 12] if double else [5]:
		var points := PackedVector2Array([Vector2(x, y - 9), Vector2(x + w, y), Vector2(x, y + 9)])
		button.draw_colored_polygon(points, ACCENT)

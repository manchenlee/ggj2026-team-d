extends Control

signal closed

const COPY := preload("res://config/credits.gd")
const GOLD := Color("c9ad79")
const IVORY := Color("e6ddcf")
const LILAC := Color("b9adc9")
const MEDIUM := preload("res://assets/fonts/gen_wan_min_2_tw/gen_wan_min_2_tw_medium.otf")

@export var fade_duration := 0.3

var _start: Button
var _fade: Tween

@onready var _page: ColorRect = $page
@onready var _open: Button = $open
@onready var _back: Button = $page/back


func bind_start(button: Button) -> void:
	_start = button


func _ready() -> void:
	_open.text = COPY.OPEN
	_back.text = COPY.BACK
	_open.pressed.connect(_show_page.bind(true))
	_back.pressed.connect(_show_page.bind(false))
	_page.draw.connect(_ornaments)
	_build_page()


func _input(event: InputEvent) -> void:
	if _page.is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_show_page(false)


func _show_page(opening: bool) -> void:
	if opening and _start.disabled:
		return
	if _fade:
		_fade.kill()
	if not _page.visible:
		_page.modulate.a = 0.0
	_start.disabled = true
	_open.hide()
	_page.show()
	_back.disabled = not opening
	_fade = create_tween()
	_fade.tween_property(_page, "modulate:a", 1.0 if opening else 0.0, fade_duration)
	if not opening:
		closed.emit()
		_fade.tween_callback(_close)


func _close() -> void:
	_page.hide()
	_open.show()
	_start.disabled = false


func _label(value: String, y: float, pixels: int, ink: Color, column := 0) -> void:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", ink)
	if ink == GOLD:
		label.add_theme_font_override("font", MEDIUM)
	_page.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.size = Vector2(maxf(480, label.get_minimum_size().x), pixels * 2)
	label.position = _page.size / 2 + Vector2(column * 490, y - 540) - label.size / 2


func _build_page() -> void:
	_label(COPY.TITLE, 99, 56, GOLD)
	_label(COPY.SUBTITLE, 158, 29, GOLD)
	_label(COPY.MEMBERS, 252, 34, GOLD)
	_label(COPY.TEAM, 305, 36, IVORY)
	var column := -1
	for role in COPY.ROLES:
		_label(role, 396, 34, GOLD, column)
		_label(COPY.ROLES[role], 448, 32, IVORY, column)
		column += 1
	_label(COPY.SCRIPT_HEADING, 565, 38, GOLD)
	var y := 631
	for writer in COPY.WRITERS:
		_label(writer, y, 33, IVORY)
		_label(COPY.WRITERS[writer], y + 45, 27, LILAC)
		y += 110
	_label(COPY.FOOTER, 1008, 27, GOLD)


func _ornaments() -> void:
	var edge := Color(GOLD, 0.55)
	_page.draw_rect(Rect2(Vector2(24, 24), _page.size - Vector2(48, 48)), edge, false)
	var center := _page.size / 2
	for y in [-335, -31, 417]:
		var p := center + Vector2(0, y)
		_page.draw_line(p - Vector2(0, 15), p + Vector2(0, 18), GOLD, 2)
		_page.draw_line(p - Vector2(9, 4), p + Vector2(9, -4), GOLD, 2)
		for side in [-1, 1]:
			var axis := Vector2(side, 0)
			_page.draw_line(p + axis * 36, p + axis * 445, edge)
			var tip := p + axis * 30
			_page.draw_colored_polygon(
				PackedVector2Array(
					[tip + Vector2.UP * 4, tip + axis * 6, tip + Vector2.DOWN * 4, tip - axis * 6]
				),
				GOLD
			)
	for side in [-1, 1]:
		var x: float = center.x + side * 245
		_page.draw_line(Vector2(x, center.y - 157), Vector2(x, center.y - 81), edge)

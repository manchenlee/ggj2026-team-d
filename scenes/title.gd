extends VBoxContainer

@export_range(0.8, 1.0, 0.01) var press_scale := 0.94
@export var press_color := Color(0.8, 0.8, 0.8)

@onready var _start: Button = %start
@onready var _art: TextureRect = %title_art


func _ready() -> void:
	_start.button_down.connect(_set_pressed.bind(true))
	_start.button_up.connect(_set_pressed.bind(false))
	visibility_changed.connect(_set_pressed.bind(false))


func _set_pressed(active: bool) -> void:
	_art.pivot_offset = _art.size / 2.0
	_art.scale = Vector2.ONE * press_scale if active else Vector2.ONE
	_art.modulate = press_color if active else Color.WHITE

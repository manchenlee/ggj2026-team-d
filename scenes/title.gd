extends VBoxContainer

const GLOW_LAYERS := 22

@export var ink_color := Color("#292122")
@export var glow_color := Color("#fff2ce")
@export_range(1.0, 12.0) var glow_period := 5.5

var _phase := 0.0

@onready var _start: Button = %start
@onready var _caption: Label = %start_caption
@onready var _labels: Array[Label] = [%heading, %subtitle, _caption]


func _ready() -> void:
	# The button keeps its accessible text and input while the label renders the glow.
	_caption.text = _start.text
	_caption.add_theme_font_size_override("font_size", _start.get_theme_font_size("font_size"))
	_start.button_down.connect(func() -> void: _caption.self_modulate = Color.LIGHT_GRAY)
	_start.button_up.connect(func() -> void: _caption.self_modulate = Color.WHITE)
	for label: Label in _labels:
		var settings := LabelSettings.new()
		settings.font_size = label.get_theme_font_size("font_size")
		settings.font_color = ink_color
		settings.stacked_outline_count = GLOW_LAYERS
		for layer in GLOW_LAYERS:
			settings.set_stacked_outline_size(layer, layer + 1)
		label.label_settings = settings
	_update_glow()


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_phase = fmod(_phase + TAU * delta / glow_period, TAU)
		_update_glow()


func _update_glow() -> void:
	var intensity := 1.0 + 0.09 * sin(_phase) + 0.03 * sin(2.0 * _phase)
	for label: Label in _labels:
		var settings := label.label_settings
		for layer in GLOW_LAYERS:
			# Overlapping ivory edges fade out with distance from the ink.
			var color := glow_color
			color.a *= 0.15 * exp(-0.12 * layer) * intensity
			settings.set_stacked_outline_color(layer, color)

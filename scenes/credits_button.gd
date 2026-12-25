extends Button

const GOLD := Color("c9ad79")
const IVORY := Color("e6ddcf")

@export var duration := 0.15
@export var press_scale := 0.96

var _motion: Tween
var _line := ColorRect.new()


func _ready() -> void:
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, empty)
	add_theme_font_size_override("font_size", 32)
	add_theme_constant_override("outline_size", 3)
	add_theme_color_override("font_outline_color", Color("211c1f"))
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_line.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_line)
	_line.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_line.offset_top = -3
	_line.offset_bottom = -2
	_tint(0.0)
	for event in [
		mouse_entered,
		mouse_exited,
		focus_entered,
		focus_exited,
		button_down,
		button_up,
		visibility_changed
	]:
		event.connect(_animate.call_deferred)


func _animate() -> void:
	if _motion:
		_motion.kill()
	pivot_offset = size / 2
	var active := is_visible_in_tree() and (is_hovered() or has_focus())
	var factor := press_scale if button_pressed else 1.0
	_motion = create_tween().set_parallel()
	_motion.tween_property(self, "scale", Vector2.ONE * factor, duration)
	_motion.tween_method(_tint, _line.color.a, 1.0 if active else 0.0, duration)


func _tint(amount: float) -> void:
	_line.color = Color(GOLD, amount)
	for state in [
		"font_color",
		"font_hover_color",
		"font_focus_color",
		"font_pressed_color",
		"font_hover_pressed_color"
	]:
		add_theme_color_override(state, IVORY.lerp(GOLD, amount))

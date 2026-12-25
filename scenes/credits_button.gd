extends Button

const GOLD := Color("c9ad79")
const IVORY := Color("f2e5c8")
const HOVER_GOLD := Color("ffda80")
const SERIF := preload("res://assets/fonts/gen_wan_min_2_tw/gen_wan_min_2_tw_semi_bold.otf")

@export var duration := 0.15
@export var press_scale := 0.96

var _motion: Tween
var _highlight := 0.0


func _ready() -> void:
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, empty)
	var bold := FontVariation.new()
	bold.base_font = SERIF
	bold.variation_embolden = 0.35
	add_theme_font_override("font", bold)
	add_theme_font_size_override("font_size", 40)
	add_theme_constant_override("outline_size", 4)
	add_theme_color_override("font_outline_color", Color("211c1f"))
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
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
	_motion.tween_method(_tint, _highlight, 1.0 if active else 0.0, duration)


func _tint(amount: float) -> void:
	_highlight = amount
	queue_redraw()
	for state in [
		"font_color",
		"font_hover_color",
		"font_focus_color",
		"font_pressed_color",
		"font_hover_pressed_color"
	]:
		add_theme_color_override(state, IVORY.lerp(HOVER_GOLD, amount))


func _draw() -> void:
	var extension := 10.0 * _highlight
	var left := Vector2(-extension, size.y + 8)
	var right := Vector2(size.x + extension, left.y)
	draw_line(left, right, GOLD, 2.0)
	for tip: Vector2 in [left, right]:
		draw_colored_polygon(
			PackedVector2Array(
				[
					tip + Vector2.UP * 5,
					tip + Vector2.RIGHT * 5,
					tip + Vector2.DOWN * 5,
					tip + Vector2.LEFT * 5
				]
			),
			GOLD
		)

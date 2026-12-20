extends Button

@export_range(1.0, 1.3, 0.01) var hover_scale := 1.12
@export_range(0.01, 0.5, 0.01) var hover_duration := 0.12

var _motion: Tween


func _ready() -> void:
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, empty)
	for state in ["font_color", "font_hover_color", "font_focus_color"]:
		add_theme_color_override(state, Color.WHITE)
	for state in ["font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(state, Color.LIGHT_GRAY)
	mouse_entered.connect(_animate.bind(true))
	mouse_exited.connect(_animate.bind(false))
	focus_entered.connect(_animate.bind(true))
	focus_exited.connect(_animate.bind(false))
	visibility_changed.connect(_reset)


func _animate(active: bool) -> void:
	_reset_motion()
	pivot_offset = size / 2.0
	var target := Vector2.ONE * hover_scale if active and not disabled else Vector2.ONE
	_motion = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion.tween_property(self, "scale", target, hover_duration)


func _reset_motion() -> void:
	if _motion:
		_motion.kill()


func _reset() -> void:
	_reset_motion()
	scale = Vector2.ONE

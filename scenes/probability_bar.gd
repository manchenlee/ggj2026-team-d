extends Control

@export_range(0.05, 2.0, 0.05) var duration: float = 0.4

var value := 0.5:
	set(next):
		value = clampf(next, 0.0, 1.0)
		queue_redraw()

var _motion: Tween


func show_bias(points: int, animate: bool) -> void:
	var target := points / 100.0
	if _motion:
		_motion.kill()
	if not animate:
		value = target
		return
	_motion = create_tween()
	_motion.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_motion.tween_property(self, "value", target, duration)


func _draw() -> void:
	var width := size.x - 60.0
	var start := Vector2(30, 52)
	var split := width * value
	var pointer := start + Vector2(split, 0)
	draw_rect(Rect2(start, Vector2(width, 18)), Color.BLACK)
	draw_rect(Rect2(start, Vector2(split, 18)), Color.WHITE)
	draw_rect(Rect2(start, Vector2(width, 18)), Color.LIGHT_GRAY, false, 2)
	var accent := Color("ffcf80")
	draw_line(pointer, pointer + Vector2(0, 22), accent, 4)
	draw_colored_polygon(
		PackedVector2Array([pointer + Vector2(-10, -14), pointer + Vector2(10, -14), pointer]),
		accent
	)
	draw_string(
		get_theme_default_font(),
		Vector2(pointer.x - 30, 30),
		str(roundi(value * 100)),
		HORIZONTAL_ALIGNMENT_CENTER,
		60,
		28,
		accent
	)

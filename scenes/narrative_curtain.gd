extends ColorRect

@export_range(0.05, 3.0, 0.05) var flash_duration := 0.15
@export_range(0.05, 3.0, 0.05) var white_duration := 1.2
@export_range(0.05, 3.0, 0.05) var black_duration := 1.5
@export_range(0.05, 1.0, 0.05) var shake_duration := 0.2
@export_range(0.0, 20.0) var shake_pixels := 8.0
@export_range(0.0, 1.0) var room_shadow_alpha := 0.3

var _fade: Tween
var _tint: Tween
var _shake: Tween


func reset() -> void:
	if _fade:
		_fade.kill()
	if _tint:
		_tint.kill()
	_stop_shake()
	hide()
	%ending_filter.hide()


func show_line(id: String, shadow: Color, duration: float) -> void:
	_stop_shake()
	match id:
		"lust_dream_3_positive_04":
			_shake_park()
		"lust_dream_3_positive_13", "lust_dream_3_negative_10":
			_cover(Color.WHITE, flash_duration)
		"lust_dream_3_positive_15", "lust_dream_3_negative_11", "wealth_dream_3_positive_13":
			_uncover(duration)
		"lust_dream_3_negative_07", "lust_ending_negative_06":
			_tint_background(shadow, duration)
		"lust_dream_3_negative_15", "lust_ending_negative_07", "lust_ending_negative_18":
			_cover(Color.BLACK, black_duration)
		"wealth_dream_3_negative_05":
			_cover(Color.BLACK, black_duration)
		"lust_ending_negative_08":
			_tint_background(Color(shadow, room_shadow_alpha), duration)
			_uncover(duration)
		"wealth_dream_3_positive_10", "wealth_dream_3_negative_03":
			_cover(Color.WHITE, white_duration)
		"wealth_dream_3_negative_06", "wealth_ending_negative_01":
			_cover(Color.BLACK, 0.0)


func _cover(target: Color, duration: float) -> void:
	if not visible:
		color = Color(target, 0.0)
		show()
	_transition(target, duration)


func _uncover(duration: float) -> void:
	if visible:
		_transition(Color(color, 0.0), duration)
		_fade.tween_callback(hide)


func _transition(target: Color, duration: float) -> void:
	if _fade:
		_fade.kill()
	if duration == 0.0:
		color = target
		return
	_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_fade.tween_property(self, "color", target, duration)


func _tint_background(target: Color, duration: float) -> void:
	if _tint:
		_tint.kill()
	if not %ending_filter.visible:
		%ending_filter.color = Color(target, 0.0)
		%ending_filter.show()
	_tint = create_tween()
	_tint.tween_property(%ending_filter, "color", target, duration)


func _shake_park() -> void:
	var art: TextureRect = %dream_art
	# Overscan the moving image so the white backdrop stays covered.
	art.pivot_offset = art.size / 2.0
	art.scale = Vector2.ONE * (1.0 + 2.0 * shake_pixels / art.size.y)
	_shake = create_tween()
	for offset in [1.0, -0.75, 0.5, -0.25, 0.0]:
		_shake.tween_property(art, "position:y", shake_pixels * offset, shake_duration / 5.0)
	_shake.tween_property(art, "scale", Vector2.ONE, 0.0)


func _stop_shake() -> void:
	if _shake:
		_shake.kill()
		_shake = null
		%dream_art.position = Vector2.ZERO
		%dream_art.scale = Vector2.ONE

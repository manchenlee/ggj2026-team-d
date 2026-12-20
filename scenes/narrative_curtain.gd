extends ColorRect

@export_range(0.05, 3.0, 0.05) var flash_duration := 0.15
@export_range(0.05, 3.0, 0.05) var white_duration := 1.2
@export_range(0.05, 3.0, 0.05) var black_duration := 1.5
@export_range(0.05, 1.0, 0.05) var shake_duration := 0.2
@export_range(0.0, 20.0) var shake_pixels := 8.0
@export_range(0.0, 1.0) var room_shadow_alpha := 0.3

@export_range(0.0, 1.0) var deep_shadow_alpha := 0.85
@export_range(0.0, 1.0) var miracle_alpha := 0.7

var _shaking_art: TextureRect
var _fade: Tween
var _tint: Tween
var _shake: Tween


func reset() -> void:
	_clear_curtain()
	if _tint:
		_tint.kill()
	_stop_shake()
	%ending_filter.hide()


func show_line(id: String, shadow: Color, duration: float) -> void:
	_stop_shake()
	if id.begins_with("power_"):
		_power_line(id, shadow, duration)
		return
	match id:
		"lust_dream_3_positive_04":
			_shake_background()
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


func _power_line(id: String, shadow: Color, duration: float) -> void:
	match id:
		"power_dream_2_intro_08":
			_cover(Color(Color.WHITE, miracle_alpha), white_duration)
		"power_dream_2_intro_09", "power_dream_3_positive_12":
			_uncover(duration)
		"power_dream_2_intro_10":
			_clear_curtain()
		"power_dream_2_negative_11":
			_shake_background()
			_cover(Color.WHITE, 0.0)
			_uncover(flash_duration)
		"power_dream_3_positive_10":
			_cover(Color.WHITE, flash_duration)
		"power_dream_3_positive_11", "power_ending_positive_17":
			_cover(Color.WHITE, 0.0)
		"power_dream_3_positive_33", "power_ending_positive_16":
			_cover(Color.WHITE, white_duration)
		"power_dream_3_negative_07", "power_ending_positive_03":
			_tint_background(shadow, duration)
		"power_dream_3_negative_12":
			_tint_background(Color(shadow, deep_shadow_alpha), duration)
			_shake_background(0.5)
		"power_dream_3_negative_13":
			_tint_background(Color(shadow, room_shadow_alpha), flash_duration)
		"power_dream_3_negative_20":
			_cover(Color.BLACK, black_duration)
		"power_dream_3_negative_21":
			_cover(Color.BLACK, 0.0)
		"power_ending_positive_04":
			_shake_background()
			_cover(Color.WHITE, flash_duration)
		"power_ending_positive_05":
			if _tint:
				_tint.kill()
			%ending_filter.hide()
			_uncover(white_duration)
		"power_ending_negative_05":
			_shake_background()


func _clear_curtain() -> void:
	if _fade:
		_fade.kill()
	hide()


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


func _shake_background(strength := 1.0) -> void:
	var art: TextureRect = %dream_art if %dream_background.visible else %background
	_shaking_art = art
	var amplitude := shake_pixels * strength
	# Overscan the moving image so the white backdrop stays covered.
	art.pivot_offset = art.size / 2.0
	art.scale = Vector2.ONE * (1.0 + 2.0 * amplitude / art.size.y)
	_shake = create_tween()
	for offset in [1.0, -0.75, 0.5, -0.25, 0.0]:
		_shake.tween_property(art, "position:y", amplitude * offset, shake_duration / 5.0)
	_shake.tween_property(art, "scale", Vector2.ONE, 0.0)


func _stop_shake() -> void:
	if _shake:
		_shake.kill()
		_shake = null
		_shaking_art.position = Vector2.ZERO
		_shaking_art.scale = Vector2.ONE
		_shaking_art = null

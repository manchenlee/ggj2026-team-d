extends CanvasLayer

signal finished

@export_range(0.05, 3.0, 0.05) var fade_duration := 0.6


func play(at_black: Callable) -> void:
	if visible:
		return
	show()
	await _fade_to(1.0)
	at_black.call()
	await _fade_to(0.0)
	hide()
	finished.emit()


func _fade_to(alpha: float) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($curtain, "color:a", alpha, fade_duration)
	await tween.finished


func show_bad_end() -> void:
	show()
	await _fade_to(1.0)
	$bad_end.show()


func _input(event: InputEvent) -> void:
	if visible:
		get_viewport().set_input_as_handled()
		if $bad_end.visible and preload("res://scenes/typewriter.gd").is_confirm(event):
			$bad_end.hide()
			hide()
			$curtain.color.a = 0.0
			finished.emit()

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


func show_ending(caption: String) -> void:
	show()
	await _fade_to(1.0)
	$ending_label.text = caption
	$ending_label.show()


func _input(event: InputEvent) -> void:
	if visible:
		get_viewport().set_input_as_handled()
		if $ending_label.visible and preload("res://scenes/typewriter.gd").is_confirm(event):
			$ending_label.hide()
			hide()
			$curtain.color.a = 0.0
			finished.emit()

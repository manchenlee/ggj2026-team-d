extends CanvasLayer

signal scene_switched
signal finished

const OPENNESS := ^"shader_parameter/openness"
const BLACKOUT := ^"shader_parameter/blackout"
const DEFOCUS := ^"shader_parameter/defocus"

@export_group("Appearance")
@export_range(0.0, 6.0) var blur_strength := 3.5
@export_range(0.0, 0.5) var curvature := 0.24
@export_range(0.001, 0.15) var edge_softness := 0.045
@export_group("Timing (seconds)")
@export_range(0.01, 3.0) var closed_hold := 0.15
@export_range(0.01, 3.0) var entry_fade := 0.85
@export_range(0.01, 3.0) var entry_open := 0.65
@export_range(0.01, 3.0) var entry_refocus := 0.8
@export_range(0.01, 3.0) var wake_close := 0.55
@export_range(0.01, 3.0) var wake_fade := 1.0

@onready var _material: ShaderMaterial = $overlay.material


func play(at_black: Callable, waking: bool) -> void:
	if visible:
		return
	_material.set_shader_parameter("blur_strength", blur_strength)
	_material.set_shader_parameter("curvature", curvature)
	_material.set_shader_parameter("softness", edge_softness)
	show()
	var close := _tween()
	if waking:
		close.tween_property(_material, OPENNESS, 0.0, wake_close)
		close.parallel().tween_property(_material, DEFOCUS, 1.0, wake_close)
	else:
		close.tween_property(_material, BLACKOUT, 1.0, entry_fade)
	await close.finished
	at_black.call()
	scene_switched.emit()

	# Exchange the two masks while both can cover the entire screen.
	_material.set_indexed(BLACKOUT, 1.0 if waking else 0.0)
	_material.set_indexed(OPENNESS, 1.0 if waking else 0.0)
	_material.set_indexed(DEFOCUS, 0.0 if waking else 1.0)
	var reopen := _tween()
	reopen.tween_interval(closed_hold)
	if waking:
		reopen.tween_property(_material, BLACKOUT, 0.0, wake_fade)
	else:
		reopen.tween_property(_material, OPENNESS, 1.0, entry_open)
		reopen.parallel().tween_property(_material, DEFOCUS, 0.0, entry_refocus)
	await reopen.finished
	hide()
	finished.emit()


func _tween() -> Tween:
	return create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _input(_event: InputEvent) -> void:
	if visible:
		get_viewport().set_input_as_handled()

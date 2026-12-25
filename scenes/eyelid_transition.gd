extends CanvasLayer

signal finished

const OPENNESS := ^"shader_parameter/openness"
const DEFOCUS := ^"shader_parameter/defocus"

@export_group("Appearance")
@export_range(0.0, 6.0) var blur_strength := 3.5
@export_range(0.0, 0.5) var curvature := 0.24
@export_range(0.001, 0.15) var edge_softness := 0.045
@export_group("Timing (seconds)")
@export_range(0.01, 3.0) var closed_hold := 0.15
@export_range(0.01, 3.0) var entry_defocus := 0.55
@export_range(0.01, 3.0) var entry_close := 0.85
@export_range(0.01, 3.0) var entry_open := 0.65
@export_range(0.01, 3.0) var entry_refocus := 0.8
@export_range(0.01, 3.0) var wake_close := 0.14
@export_range(0.01, 3.0) var partial_open := 0.25
@export_range(0.01, 3.0) var blink_close := 0.11
@export_range(0.01, 3.0) var wake_open := 0.4
@export_range(0.01, 3.0) var wake_refocus := 1.0

@onready var _material: ShaderMaterial = $overlay.material


func play(at_closed: Callable, waking: bool) -> void:
	if visible:
		return
	_material.set_shader_parameter("blur_strength", blur_strength)
	_material.set_shader_parameter("curvature", curvature)
	_material.set_shader_parameter("softness", edge_softness)
	show()
	var close := _tween()
	close.tween_property(_material, DEFOCUS, 1.0, wake_close if waking else entry_defocus)
	if waking:
		close.parallel()
	close.tween_property(_material, OPENNESS, 0.0, wake_close if waking else entry_close)
	await close.finished
	at_closed.call()

	# Start a fresh tween so a slow frame cannot skip the closed pose.
	var reopen := _tween()
	reopen.tween_interval(closed_hold)
	if waking:
		reopen.tween_property(_material, OPENNESS, 0.42, partial_open)
		reopen.tween_property(_material, OPENNESS, 0.0, blink_close)
	reopen.tween_property(_material, OPENNESS, 1.0, wake_open if waking else entry_open)
	reopen.parallel().tween_property(
		_material, DEFOCUS, 0.0, wake_refocus if waking else entry_refocus
	)
	await reopen.finished
	hide()
	finished.emit()


func _tween() -> Tween:
	return create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _input(_event: InputEvent) -> void:
	if visible:
		get_viewport().set_input_as_handled()

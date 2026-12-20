extends VBoxContainer

signal start_requested

@export_range(0.15, 1.0, 0.01) var entrance_duration := 0.48
@export_range(0.05, 0.3, 0.01) var rebound_duration := 0.12
@export_range(0.1, 0.5, 0.01) var shrink_duration := 0.18
@export_range(0.7, 0.99, 0.01) var exit_scale := 0.86
@export_range(0.8, 1.0, 0.01) var press_scale := 0.94
@export var press_color := Color(0.8, 0.8, 0.8)

var _motion: Tween

@onready var _start: Button = %start
@onready var _art: TextureRect = %title_art


func _ready() -> void:
	_start.button_down.connect(_set_pressed.bind(true))
	_start.button_up.connect(_set_pressed.bind(false))
	_start.pressed.connect(_play_exit)
	_art.resized.connect(_center_pivot)
	visibility_changed.connect(_reset_title)
	_reset_title()


func _center_pivot() -> void:
	_art.pivot_offset = _art.size / 2.0


func _stop_motion() -> void:
	if _motion:
		_motion.kill()
		_motion = null


func _set_pressed(active: bool) -> void:
	if _start.disabled:
		return
	_stop_motion()
	_art.scale = Vector2.ONE * press_scale if active else Vector2.ONE
	_art.modulate = press_color if active else Color.WHITE


func _play_exit() -> void:
	if _start.disabled or not is_visible_in_tree():
		return
	_stop_motion()
	_start.disabled = true
	_art.scale = Vector2.ONE * press_scale
	_motion = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion.tween_property(_art, "scale", Vector2.ONE * 1.03, rebound_duration)
	_motion.tween_property(_art, "scale", Vector2.ONE * exit_scale, shrink_duration).set_ease(
		Tween.EASE_IN
	)
	await _motion.finished
	_motion = null
	start_requested.emit()


func _reset_title() -> void:
	_start.disabled = false
	_set_pressed(false)
	if is_visible_in_tree():
		_center_pivot()
		_art.scale = Vector2.ONE * 0.78
		_motion = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_motion.tween_property(_art, "scale", Vector2.ONE, entrance_duration)

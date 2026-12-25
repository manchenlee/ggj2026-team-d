extends TextureRect

@export var dream: Texture2D

@onready var _awake := texture


func _ready() -> void:
	$controls/enter.pressed.connect(_preview.bind(false))
	$controls/wake.pressed.connect(_preview.bind(true))


func _preview(waking: bool) -> void:
	texture = dream if waking else _awake
	$controls.hide()
	$eyelid_transition.play(set_texture.bind(_awake if waking else dream), waking)
	await $eyelid_transition.finished
	$controls.show()

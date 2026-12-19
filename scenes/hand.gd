extends "res://scenes/looping_sheet.gd"

@export var transparent_bottom: float = 11.0


func _ready() -> void:
	super()
	# Web exports can reset the instanced scene root to the top left.
	size = texture.get_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_KEEP_SIZE)
	position.y += transparent_bottom

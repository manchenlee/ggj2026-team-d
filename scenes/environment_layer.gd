@tool
extends CanvasLayer


func _ready() -> void:
	# CanvasLayer does not inherit visibility from its screen's Control.
	var screen := get_parent() as Control
	screen.visibility_changed.connect(_sync_visibility.bind(screen))
	_sync_visibility(screen)


func _sync_visibility(screen: Control) -> void:
	visible = screen.is_visible_in_tree()

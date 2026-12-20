extends RefCounted


static func tap(viewport: Viewport, position: Vector2) -> void:
	for pressed in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = viewport.get_final_transform() * position
		touch.pressed = pressed
		Input.parse_input_event(touch)
		Input.flush_buffered_events()

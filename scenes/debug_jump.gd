extends CanvasLayer

signal jump_requested(route: String, day: int, ending: String)

var _box := VBoxContainer.new()
var _toggle: Button
var _grid := GridContainer.new()


func setup(game: GameManager, ui: Dictionary) -> void:
	layer = 90
	add_child(_box)
	_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_box.position += Vector2(-16, 16)
	_toggle = _button("Debug", _box)
	_toggle.size_flags_horizontal = Control.SIZE_SHRINK_END
	_toggle.toggle_mode = true
	_toggle.toggled.connect(_grid.set_visible)
	_box.add_child(_grid)
	_grid.columns = 1 + mini(3, game.config.total_days) + 2
	_grid.hide()
	for route: String in GameManager.ROUTES:
		var label := _button(ui[route], _grid)
		label.disabled = true
		for day in range(1, mini(3, game.config.total_days) + 1):
			_button("Day %d" % day, _grid).pressed.connect(_jump.bind(route, day, ""))
		_button("好結局", _grid).pressed.connect(_jump.bind(route, 1, "good"))
		_button("壞結局", _grid).pressed.connect(_jump.bind(route, 1, "bad"))


func _button(title: String, parent: Container) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(108, 48)
	button.add_theme_font_size_override("font_size", 24)
	button.focus_mode = Control.FOCUS_NONE
	parent.add_child(button)
	return button


func _jump(route: String, day: int, ending: String) -> void:
	_toggle.button_pressed = false
	jump_requested.emit(route, day, ending)


func _input(event: InputEvent) -> void:
	# Dialogue and typing handle clicks before Godot dispatches them to buttons.
	if event is InputEventMouseButton and event.pressed:
		for control: Control in _box.get_children():
			if control.visible and control.get_global_rect().has_point(event.position):
				event.set_meta(&"debug_menu_click", true)
				return

extends SceneTree

const DEMO := preload("res://tests/lighting_demo.tscn")
const COMPONENT := preload("res://scenes/ambient_lighting.tscn")

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)


func _run() -> void:
	var scene := DEMO.instantiate()
	root.add_child(scene)
	var background: TextureRect = scene.get_node("background")
	var manager := background.get_node("ambient_lighting")
	await process_frame
	await process_frame
	var lights := manager.get_node("generated_lights")
	var first := lights.get_child(0, true) as PointLight2D
	var second := lights.get_child(1, true) as PointLight2D
	_check(lights.get_child_count(true) == 4, "Demo light count")
	_check(first.texture == second.texture, "Shared gradient")
	_check(first.get_canvas() != scene.get_node("ui/label").get_canvas(), "UI canvas isolation")
	var energy := first.energy
	var offset := first.offset
	await process_frame
	_check(energy != first.energy and offset != first.offset, "Runtime flicker and movement")
	_check(first.energy != second.energy and first.offset != second.offset, "Independent noise")
	background.size = Vector2(960, 540)
	await process_frame
	_check(first.position.is_equal_approx(Vector2(144.5, 177.5)), "Half-size background")
	background.size = Vector2(1080, 1080)
	await process_frame
	_check(first.position.is_equal_approx(Vector2(-131, 355)), "Centered cover crop")
	scene.free()
	_test_preview()
	await _test_production(preload("res://scenes/altar.tscn"), "%status")
	await _test_production(preload("res://scenes/narrative.tscn"), "%dialogue")
	print("Lighting failures: ", failures)
	quit(int(failures > 0))


func _test_preview() -> void:
	var manager := COMPONENT.instantiate()
	root.add_child(manager)
	manager.set_process(false)
	manager._sync(0, true)
	var lights := manager.get_node("generated_lights")
	var ambient := manager.get_node("canvas_modulate")
	var positions := manager.get_node("candle_positions") as Node2D
	_check(lights.get_child_count(true) == 0, "Empty component")
	var marker := Marker2D.new()
	positions.add_child(marker)
	marker.owner = manager
	manager._sync(0, true)
	var light := lights.get_child(0, true) as PointLight2D
	_check(is_equal_approx(light.energy, 1.2) and light.offset == Vector2.ZERO, "Static preview")
	positions.scale = Vector2(2, 2)
	marker.position = Vector2(45, 30)
	manager.light_radius = 128
	manager.light_color = Color.RED
	manager.base_energy = 2.0
	manager.ambient_color = Color.BLUE
	manager._sync(0.1, true)
	_check(light.global_position == marker.global_position, "Moved marker under scaled parent")
	_check(light.energy == 2 and light.texture_scale == 0.5, "Updated energy and radius")
	_check(ambient.color == Color(0.5, 0.5, 1.0), "Default half-strength tint")
	manager.ambient_strength = 0.0
	manager._sync(0, true)
	_check(ambient.color == Color.WHITE and light.energy == 2, "No tint, candle still lit")
	manager.ambient_strength = 100.0
	manager._sync(0, true)
	_check(light.color == Color.RED and ambient.color == Color.BLUE, "Updated colors")
	var copy := marker.duplicate()
	positions.add_child(copy)
	manager._sync(0, true)
	_check(lights.get_child_count(true) == 2, "Duplicated marker")
	copy.free()
	manager.editor_animated_preview = true
	manager._sync(0.1, true)
	_check(
		lights.get_child_count(true) == 1 and light.offset != Vector2.ZERO, "Animated after removal"
	)
	manager.editor_preview = false
	manager._sync(0, true)
	_check(not ambient.visible and not lights.visible, "Preview off")
	manager.lighting_enabled = false
	manager._sync(0, false)
	_check(not ambient.visible and not lights.visible, "Runtime disabled")
	var packed := PackedScene.new()
	_check(packed.pack(manager) == OK, "Pack lighting")
	manager.free()
	var reopened := packed.instantiate()
	_check(not reopened.has_node("generated_lights"), "Preview nodes excluded")
	root.add_child(reopened)
	reopened._sync(0, true)
	reopened._sync(0, true)
	_check(reopened.get_node("generated_lights").get_child_count(true) == 1, "Reopened once")
	reopened.free()


func _test_production(packed: PackedScene, ui_path: String) -> void:
	var screen := packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Control
	root.add_child(screen)
	var background: TextureRect = screen.get_node("%background")
	var manager := background.get_node("ambient_lighting")
	var shared := preload("res://scenes/altar_background.tscn").instantiate()
	var defaults := shared.get_node("ambient_lighting")
	for key in ["lighting_enabled", "target_background", "ambient_color", "ambient_strength"]:
		_check(manager.get(key) == defaults.get(key), screen.name + " shared " + key)
	shared.free()
	var layer := background.get_canvas_layer_node()
	var ui := screen.get_node(ui_path) as Control
	_check(screen.is_editable_instance(manager), screen.name + " editable lighting")
	_check(manager.has_node("candle_positions"), screen.name + " marker group")
	_check(layer.layer < 0 and background.get_canvas() != ui.get_canvas(), "Separate canvas")
	_check(background.size == screen.size, "Full-size background")
	_check(background.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED, "Cover crop")
	screen.hide()
	_check(not layer.visible and not background.is_visible_in_tree(), "Hidden background")
	screen.show()
	await process_frame
	var lights := manager.get_node("generated_lights")
	_check(
		manager.lighting_enabled and lights.visible and lights.get_child_count(true) > 0,
		"Default candles"
	)
	var original := background.texture
	background.texture = GradientTexture2D.new()
	await process_frame
	_check(not lights.visible and not manager.get_node("canvas_modulate").visible, "Other artwork")
	background.texture = original
	await process_frame
	_check(lights.visible, "Candles restored")
	_check(background.is_visible_in_tree() and ui.is_visible_in_tree(), "Screen restored")
	var ambient := manager.get_node("canvas_modulate") as CanvasModulate
	_check(
		ambient.is_visible_in_tree() and ambient.get_canvas() == background.get_canvas(),
		"Lit environment"
	)
	manager.lighting_enabled = false
	await process_frame
	_check(
		not ambient.visible and not manager.get_node("generated_lights").visible, "Original colors"
	)
	screen.free()

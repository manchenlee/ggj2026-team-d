extends RefCounted

const PHASE := GameManager.Phase


static func speed_up(main: Node) -> void:
	var eyes := main.get_node("eyelid_transition")
	for timing in [
		"entry_defocus",
		"entry_close",
		"entry_open",
		"entry_refocus",
		"closed_hold",
		"wake_close",
		"partial_open",
		"blink_close",
		"wake_open",
		"wake_refocus"
	]:
		eyes.set(timing, 0.02)


static func run(test: SceneTree, destination: GameManager.Phase) -> void:
	var main: Node = test.main
	var eyes := main.get_node("eyelid_transition")
	var overlay: ColorRect = eyes.get_node("overlay")
	var shader: ShaderMaterial = overlay.material
	test._check(test.game.phase == destination and eyes.visible, "Dream transition starts")
	if not eyes.visible:
		return
	test._check(overlay.get_global_rect() == main.get_global_rect(), "Full screen eyelids")
	test._click(Vector2(50, 50))
	var altar := main.get_node("altar") as Control
	var show_altar := destination == PHASE.MIRACLE
	# Tween values can round to zero one frame before the render callback.
	var narrative := main.get_node("narrative")
	while eyes.visible and (not altar.visible if show_altar else narrative.source != destination):
		await test.process_frame
	test._check(shader.get_shader_parameter("openness") == 0.0, "Fully closed at scene change")
	test._check(shader.get_shader_parameter("defocus") == 1.0, "Maximum blur when closed")
	test._check(altar.visible == show_altar, "Switch at black")
	test._click(Vector2(50, 50))
	if eyes.visible:
		await eyes.finished
	test._check(not eyes.visible and shader.get_shader_parameter("openness") == 1.0, "Eyes open")
	test._check(shader.get_shader_parameter("defocus") == 0.0, "Focus restored")
	test._check(test.game.phase == destination, "Transition consumes clicks")
	if destination in [PHASE.DREAM, PHASE.WAKE]:
		test._check(main.get_node("narrative").index == 0, "First dialogue line preserved")

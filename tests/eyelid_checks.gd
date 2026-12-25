extends RefCounted

const PHASE := GameManager.Phase


static func speed_up(main: Node) -> void:
	var eyes := main.get_node("eyelid_transition")
	for timing in [
		"entry_fade", "entry_open", "entry_refocus", "closed_hold", "wake_close", "wake_fade"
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
	await eyes.scene_switched
	var waking := destination != PHASE.DREAM
	test._check(
		shader.get_shader_parameter("openness") == (0.0 if waking else 1.0), "Close only on wake"
	)
	test._check(
		shader.get_shader_parameter("blackout") == (0.0 if waking else 1.0),
		"Fade only on entry before switch"
	)
	if not show_altar:
		test._check(main.get_node("narrative").source == destination, "Dialogue switched at black")
	test._check(altar.visible == show_altar, "Switch at black")
	test._click(Vector2(50, 50))
	if eyes.visible:
		await eyes.finished
	test._check(not eyes.visible and shader.get_shader_parameter("openness") == 1.0, "Eyes open")
	test._check(shader.get_shader_parameter("defocus") == 0.0, "Focus restored")
	test._check(shader.get_shader_parameter("blackout") == 0.0, "Blackout cleared")
	test._check(test.game.phase == destination, "Transition consumes clicks")
	if destination in [PHASE.DREAM, PHASE.WAKE]:
		test._check(main.get_node("narrative").index == 0, "First dialogue line preserved")

extends RefCounted

const OUTLINE_SIZE := 16
const DIRECTORY := "res://assets/ui/navy/"


static func install(screen: Control, narrative: Control) -> Texture2D:
	if not screen.theme:
		screen.theme = Theme.new()
	screen.theme.set_type_variation("OutlinedLabel", "Label")
	screen.theme.set_type_variation("TextButton", "Button")
	for variation in ["OutlinedLabel", "TextButton"]:
		screen.theme.set_color("font_color", variation, Color.WHITE)
		screen.theme.set_color("font_outline_color", variation, Color.BLACK)
		screen.theme.set_constant("outline_size", variation, OUTLINE_SIZE)
	# A checkout without the licensed pack uses the prototype's default theme.
	if not ResourceLoader.exists(DIRECTORY + "pattern.png"):
		return null
	var panel := StyleBoxTexture.new()
	panel.texture = load(DIRECTORY + "log_panel.png")
	panel.set_texture_margin_all(20)
	screen.theme.set_stylebox("panel", "PanelContainer", panel)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var button := panel.duplicate() as StyleBoxTexture
		button.set_content_margin_all(10)
		match state:
			"hover":
				button.modulate_color = Color(1.45, 1.4, 1.5)
			"pressed", "hover_pressed":
				button.modulate_color = Color(0.8, 0.8, 0.9)
			"disabled":
				button.modulate_color = Color(1, 1, 1, 0.5)
		screen.theme.set_stylebox(state, "Button", button)
	var dialogue := narrative.get_node("%dialogue") as Control
	var frame := StyleBoxTexture.new()
	if ResourceLoader.exists(DIRECTORY + "textwindow.png"):
		if ResourceLoader.exists(DIRECTORY + "speaker_divider.png"):
			var divider := load(DIRECTORY + "speaker_divider.png")
			narrative.get_node("%speaker_divider").texture = divider
			screen.get_node("altar/%status/divider").texture = divider
		frame.texture = load(DIRECTORY + "textwindow.png")
		frame.modulate_color.a = 0.88
		dialogue.add_theme_stylebox_override("panel", frame)
		return load(DIRECTORY + "pattern.png")
	frame.texture = load(DIRECTORY + "frame_message.png")
	frame.texture_margin_top = 70
	frame.texture_margin_bottom = 44
	frame.set_content_margin_all(0)
	dialogue.add_theme_stylebox_override("panel", frame)
	return load(DIRECTORY + "pattern.png")

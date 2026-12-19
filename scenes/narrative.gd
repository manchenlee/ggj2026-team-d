extends Control

signal completed(source: GameManager.Phase)

const TYPEWRITER := preload("res://scenes/typewriter.gd")

@export_range(1, 20) var emphasis_step := 12

@export_range(0.05, 3.0, 0.05) var fade_duration := 0.6

var lines: Array
var index: int
var source: GameManager.Phase

var _fade: Tween

@onready var _default_background: Texture2D = %background.texture


func play(dialogue: Array, phase: GameManager.Phase, backdrop: Texture2D = null) -> void:
	if _fade:
		_fade.kill()
	%reveal.visible = false
	source = phase
	%dream_background.visible = phase == GameManager.Phase.DREAM
	%dream_art.texture = backdrop
	%background.visible = not %dream_background.visible
	lines = dialogue
	index = 0
	_show_line()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or %actions.visible or index >= lines.size():
		return
	if not TYPEWRITER.is_confirm(event):
		return
	get_viewport().set_input_as_handled()
	index += 1
	if index == lines.size():
		completed.emit(source)
	else:
		_show_line()


func _show_line() -> void:
	var line: Dictionary = lines[index]
	%speaker.text = line.speaker
	%speaker.visible = not line.speaker.is_empty()
	%speaker_divider.visible = %speaker.visible and %speaker_divider.texture != null
	var id: String = line.get("id", "")
	if id == "prologue_intro_dizzy":
		%reveal.modulate.a = 0.0
		%reveal.show()
		_fade = create_tween()
		_fade.tween_property(%reveal, "modulate:a", 1.0, fade_duration)
	_show_words(line.text, id == "prologue_intro_devotion")
	var background := NarrativeLoader.texture(line.get("background", ""))
	%background.texture = background if background else _default_background
	%portrait.texture = NarrativeLoader.texture(line.get("portrait", ""))


func _show_words(text: String, emphasize: bool) -> void:
	var words: RichTextLabel = %words
	words.clear()
	# Keep the first authored break and flow subsequent phrases together.
	var first_break := text.find("\n")
	if first_break >= 0:
		text = text.left(first_break + 1) + text.substr(first_break + 1).replace("\n", "")
	var parts := text.split("！", true, 2)
	if emphasize and parts.size() == 3:
		var base := words.get_theme_font_size("normal_font_size")
		words.add_text(parts[0] + "！")
		words.push_font_size(base + emphasis_step)
		words.add_text(parts[1] + "！")
		words.pop()
		words.push_font_size(base + 2 * emphasis_step)
		var last := parts[2].get_slice("\n", 0)
		words.add_text(last)
		words.pop()
		words.add_text(parts[2].substr(last.length()))
	else:
		words.add_text(text)
	words.scroll_to_line(0)
	%typewriter.start()

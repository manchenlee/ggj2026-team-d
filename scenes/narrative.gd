extends Control

signal completed(source: GameManager.Phase)

const TYPEWRITER := preload("res://scenes/typewriter.gd")

@export_range(1, 20) var emphasis_step := 12

@export_range(0.05, 3.0, 0.05) var fade_duration := 0.6

var lines: Array
var index: int
var source: GameManager.Phase

var _fade: Tween

@onready var _word_style := %words.get_theme_stylebox("normal").duplicate() as StyleBox
@onready var _top_padding := int(_word_style.content_margin_top)
@onready var _line_gap: int = %words.get_theme_constant("line_separation")
@onready var _default_background: Texture2D = %background.texture


func play(dialogue: Array, phase: GameManager.Phase, backdrop: Texture2D = null) -> void:
	if _fade:
		_fade.kill()
	var first_id: String = dialogue.front().get("id", "")
	%reveal.visible = first_id in ["prologue_burn_fear", "prologue_eat_hunger"]
	%reveal.modulate.a = 1.0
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
	%speaker_divider.visible = %speaker_divider.texture != null
	var id: String = line.get("id", "")
	if id == "prologue_intro_dizzy":
		%reveal.modulate.a = 0.0
		%reveal.show()
		_fade = create_tween()
		_fade.tween_property(%reveal, "modulate:a", 1.0, fade_duration)
	elif id in ["prologue_burn_lighter", "prologue_eat_cook"]:
		%reveal.hide()
	_show_words(line.text, id == "prologue_intro_devotion")
	var background := NarrativeLoader.texture(line.get("background", ""))
	%background.texture = background if background else _default_background
	%portrait.texture = NarrativeLoader.texture(line.get("portrait", ""))


func _fit_emphasis(enabled: bool) -> int:
	# Keep the second baseline fixed and retain at least half the normal line gap.
	var gap_budget := floori(_line_gap * 0.5)
	var step := mini(emphasis_step, floori((_top_padding + gap_budget) * 0.5)) if enabled else 0
	var growth := 2 * step
	_word_style.content_margin_top = maxi(0, _top_padding - growth)
	%words.add_theme_stylebox_override("normal", _word_style)
	%words.add_theme_constant_override(
		"line_separation", _line_gap - maxi(0, growth - _top_padding)
	)
	return step


func _show_words(text: String, emphasize: bool) -> void:
	var words: RichTextLabel = %words
	words.clear()
	# Keep the first authored break and flow subsequent phrases together.
	var first_break := text.find("\n")
	if first_break >= 0:
		text = text.left(first_break + 1) + text.substr(first_break + 1).replace("\n", "")
	var parts := text.split("！", true, 2)
	var step := _fit_emphasis(emphasize and parts.size() == 3)
	if step > 0:
		var base := words.get_theme_font_size("normal_font_size")
		words.add_text(parts[0] + "！")
		words.push_font_size(base + step)
		words.add_text(parts[1] + "！")
		words.pop()
		words.push_font_size(base + 2 * step)
		var last := parts[2].get_slice("\n", 0)
		words.add_text(last)
		words.pop()
		words.add_text(parts[2].substr(last.length()))
	else:
		words.add_text(text)
	words.scroll_to_line(0)
	%typewriter.start()

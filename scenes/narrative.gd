extends Control

signal manual_advance
signal history_closed
signal line_shown(id: String)
signal completed(source: GameManager.Phase)

# 每天的共同事件 B4, B9, B50, B63. CSV exports omit rich text colors.
const POWER_SHOUTS := [
	"day_one_power_call",
	"day_one_power_chant",
	"day_one_power_praise",
	"power_dream_2_positive_03",
	"power_dream_2_negative_02",
	"power_dream_2_negative_07",
	"power_dream_2_negative_09",
	"power_dream_2_negative_11",
	"power_dream_2_negative_18",
	"power_ending_negative_03",
	"power_ending_negative_04b",
]
const HIGHLIGHTED_OFFERINGS := {
	"day_one_good_chocolate": "一小顆有點融化的巧克力",
	"day_one_bad_chips": "一包只剩下碎屑的洋芋片",
	"day_3_good_before_01": "整隻已經片好的烤鵝",
	"day_3_bad_before_01": "一品魚翅羹",
}
# These reveals have no item cue in the imported script.
const LOTTERY_TICKET := preload("res://assets/props/lottery_ticket.png")
const RED_ENVELOPE := preload("res://assets/props/red_envelope.png")
const PROP_REVEALS := {
	"wealth_reality_2_intro_02": RED_ENVELOPE,
	"wealth_reality_2_intro_03": RED_ENVELOPE,
	"lust_reality_3_positive_15": preload("res://assets/props/old_tin_box.png"),
	"wealth_dream_2_positive_09": LOTTERY_TICKET,
	"wealth_dream_2_negative_09": LOTTERY_TICKET,
	"wealth_reality_3_intro_01": LOTTERY_TICKET,
	"wealth_dream_3_positive_02": preload("res://assets/props/will_letter.png"),
}
const CROWD := preload("res://assets/backgrounds/dream_d1_power_cg.png")
const RETURN_TO_TEMPLE := [
	"day_one_power_gifts", "power_dream_2_positive_04", "power_dream_2_negative_11"
]
const DREAM_ART_CUES := {
	"day_one_power_opening": CROWD,
	"power_dream_2_positive_01": CROWD,
	"power_dream_2_negative_01": CROWD,
	"day_one_lust_opening": preload("res://assets/backgrounds/dream_d1_lust.png"),
	"day_one_wealth_opening": preload("res://assets/backgrounds/dream_d1_wealth.png"),
	"lust_dream_2_negative_11": preload("res://assets/backgrounds/dream_d2_lust_negative.png"),
	"power_dream_3_positive_22": null,  # Show the white backdrop until the next cue.
	"power_dream_3_positive_27": preload("res://assets/backgrounds/dream_d3_power_positive.png"),
}
const LUST_ENDING_CG := preload("res://assets/backgrounds/ending_lust_negative.png")
const ROOM := preload("res://assets/backgrounds/protagonist_room.png")
const SCENE_ART := {
	"主角房間": ROOM,
	"女主房間": ROOM,
	"教堂": preload("res://assets/backgrounds/church.png"),
	"倉庫": preload("res://assets/backgrounds/warehouse.png"),
	"豪宅": preload("res://assets/backgrounds/mansion.png"),
	"彩券行": preload("res://assets/backgrounds/lottery_shop.png"),
	"公園": preload("res://assets/backgrounds/park.png"),
	"餐廳": preload("res://assets/backgrounds/fine_dining_restaurant.png"),
	"神殿": preload("res://assets/backgrounds/dream_d1_power.png"),
	"電影院": preload("res://assets/backgrounds/cinema_lobby.png"),
}
const AUDITORIUM := preload("res://assets/backgrounds/cinema_auditorium.png")
const AUDITORIUM_LINES := [
	"lust_reality_3_negative_20",
	"lust_reality_3_negative_21",
	"lust_reality_3_negative_22",
]

@export var erosion_strength: Dictionary[String, float] = {
	"power_ending_negative_07": 0.12,
	"power_ending_negative_10b": 0.38,
	"power_ending_negative_10c": 0.78,
}
@export var temple_shadow := Color(0.25, 0.0, 0.0, 0.65)
@export_range(1, 20) var emphasis_step := 12

@export_range(0.05, 3.0, 0.05) var fade_duration := 0.6

var lines: Array
var index: int
var source: GameManager.Phase

var _read_ids: Dictionary[String, bool] = {}
var _art_fade: Tween
var _dream_art_cue := ""
var _fade: Tween

@onready var _word_style := %words.get_theme_stylebox("normal").duplicate() as StyleBox
@onready var _top_padding := int(_word_style.content_margin_top)
@onready var _line_gap: int = %words.get_theme_constant("line_separation")
@onready var _default_background: Texture2D = %background.texture


func _ready() -> void:
	%typewriter.excluded_controls.assign([%close_dialogue, %controls, %history])
	%controls.setup(%typewriter)
	%controls.advance_requested.connect(_advance)
	%actions.visibility_changed.connect(_update_controls)
	%close_history.pressed.connect(history_closed.emit)
	%history.visibility_changed.connect(_update_controls)


func _update_controls() -> void:
	%dialogue.modulate.a = 0.0 if %history.visible else 1.0
	%controls.visible = not %actions.visible and index < lines.size()
	%typewriter.set_process_input(not %history.visible and %typewriter.is_processing())


func reset_background() -> void:
	%controls.reset()
	_clear_previous_art()
	%previous_art/image.texture = null
	%background.texture = _default_background
	%dream_art.texture = null


func play(dialogue: Array, phase: GameManager.Phase) -> void:
	%controls.stop()
	%history.hide()
	%dialogue.show()
	if _fade:
		_fade.kill()
	var first_id: String = dialogue.front().get("id", "")
	%reveal.visible = first_id in ["prologue_burn_fear", "prologue_eat_hunger"]
	%reveal.modulate.a = 1.0
	%curtain.reset()
	source = phase
	%dream_background.visible = phase == GameManager.Phase.DREAM
	_dream_art_cue = ""
	%background.visible = not %dream_background.visible
	lines = dialogue
	index = 0
	_update_controls()
	_show_line()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if %history.visible:
		if event.is_action_pressed("ui_cancel"):
			history_closed.emit()
			%history.hide()
			get_viewport().set_input_as_handled()
		return
	if not %typewriter.accepts_confirm(event):
		return
	if not %dialogue.visible:
		get_viewport().set_input_as_handled()
		%dialogue.show()
		return
	if %actions.visible or index >= lines.size():
		return
	get_viewport().set_input_as_handled()
	%controls.stop()
	if (
		index + 1 < lines.size()
		and not (
			source == GameManager.Phase.ENDING
			and lines[index].get("id", "").begins_with("power_ending_negative_")
		)
	):
		manual_advance.emit()
	_advance()


func _advance() -> void:
	var id: String = lines[index].get("id", "")
	if not id.is_empty():
		_read_ids[id] = true
	index += 1
	if index == lines.size():
		%prop_panel.hide()
		if lines.back().get("id", "") == "prologue_cast_desire":
			%curtain.finish_wish_prompt()
		%controls.hide()
		completed.emit(source)
	else:
		_show_line()


func _prop_texture(id: String, cue: String) -> Texture2D:
	if id in PROP_REVEALS:
		return PROP_REVEALS[id]
	if not ("出現" in cue or "顯示" in cue or "展示" in cue):
		return null
	if id.begins_with("lust_") and "牛奶糖" in cue:
		return preload("res://assets/props/milk_candy.png")
	if id.begins_with("wealth_") and "黑卡" in cue:
		return preload("res://assets/props/black_card.png")
	return null


func _show_line() -> void:
	var line: Dictionary = lines[index]
	%speaker.text = line.speaker
	%speaker_divider.visible = %speaker_divider.texture != null
	var id: String = line.get("id", "")
	var prop := _prop_texture(id, line.get("cue", ""))
	%prop_panel/art.texture = prop
	%prop_panel.visible = prop != null
	line_shown.emit(id)
	if id == "prologue_intro_dizzy":
		%reveal.modulate.a = 0.0
		%reveal.show()
		_fade = create_tween()
		_fade.tween_property(%reveal, "modulate:a", 1.0, fade_duration)
	elif id in ["prologue_burn_lighter", "prologue_eat_cook"]:
		%reveal.hide()
	_show_words(line.text, id)
	%controls.record(line, _read_ids.has(id))
	_show_art(line, id)
	%curtain.show_line(id, temple_shadow, fade_duration)
	if id == "lust_dream_3_negative_10":
		%curtain.flash_after(%portrait.get_node("duel").dissolve_duration)
	match id:
		"power_dream_2_negative_16":
			_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_fade.tween_property(%ending_filter, "color:a", 0.0, fade_duration)
			_fade.tween_callback(%ending_filter.hide)
		"power_dream_2_negative_11", "power_ending_negative_05":
			%ending_filter.color = temple_shadow
			%ending_filter.show()
		"power_ending_positive_01", "power_ending_negative_01":
			_clear_previous_art()
			%ending_filter.hide()
		"power_ending_intro_01", "power_ending_intro_02", "power_ending_negative_09":
			%ending_filter.color = Color.BLACK
			%ending_filter.show()
	var blackout: bool = %ending_filter.visible and %ending_filter.color == Color.BLACK
	%portrait.visible = (
		_dream_art_cue.is_empty() and not blackout and %background.texture != LUST_ENDING_CG
	)
	%portrait.show_line(line if %portrait.visible else {}, index == 0 or not %portrait.visible)


func _show_art(line: Dictionary, id: String) -> void:
	var background := NarrativeLoader.texture(line.get("background", ""))
	%memory_blur.visible = id == "power_reality_2_positive_06"
	if id.begins_with("lust_ending_negative_"):
		background = ROOM if id.get_slice("_", 3).to_int() < 8 else LUST_ENDING_CG
	elif id.begins_with("day_one_bedtime_") or id.begins_with("lust_dream_2_negative_"):
		background = ROOM
	elif not background:
		background = AUDITORIUM if id in AUDITORIUM_LINES else SCENE_ART.get(line.get("scene", ""))
	if %dream_background.visible:
		if id.begins_with("lust_dream_3_negative_") and not background:
			background = SCENE_ART["公園"]
		if id == "power_dream_3_negative_21":
			background = ROOM
		if id in RETURN_TO_TEMPLE:
			_dream_art_cue = ""
		elif DREAM_ART_CUES.has(id):
			_dream_art_cue = id
		_crossfade(
			%dream_art,
			DREAM_ART_CUES.get(_dream_art_cue, background),
			id == "power_dream_2_negative_11"
		)
		%background.texture = _default_background
	else:
		_crossfade(%background, background if background else _default_background)
		%dream_art.texture = null


func _crossfade(target: TextureRect, next: Texture2D, instant := false) -> void:
	# Phase changes already switch behind the full-screen black curtain.
	if instant or not can_process():
		_clear_previous_art()
	elif target.texture == next:
		return
	else:
		_clear_previous_art()
		%previous_art.get_node("image").texture = target.texture
		%previous_art.modulate.a = 1.0
		%previous_art.show()
		_art_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_art_fade.tween_property(%previous_art, "modulate:a", 0.0, fade_duration)
		_art_fade.tween_callback(%previous_art.hide)
	target.texture = next


func _clear_previous_art() -> void:
	if _art_fade:
		_art_fade.kill()
	%previous_art.hide()


func _fit_emphasis(levels: int) -> int:
	# Keep the second baseline fixed and retain at least half the normal line gap.
	var gap_budget := floori(_line_gap * 0.5)
	var step := mini(emphasis_step, floori((_top_padding + gap_budget) * 0.5))
	var growth := levels * step
	_word_style.content_margin_top = maxi(0, _top_padding - growth)
	%words.add_theme_stylebox_override("normal", _word_style)
	%words.add_theme_constant_override(
		"line_separation", _line_gap - maxi(0, growth - _top_padding)
	)
	return step


func _show_words(text: String, id: String) -> void:
	var words: RichTextLabel = %words
	words.clear()
	# Keep the first authored break and flow subsequent phrases together.
	var first_break := text.find("\n")
	if first_break >= 0:
		text = text.left(first_break + 1) + text.substr(first_break + 1).replace("\n", "")
	var parts := text.split("！", true, 2)
	var crescendo := id == "prologue_intro_devotion" and parts.size() == 3
	var shout := id in POWER_SHOUTS
	var step := _fit_emphasis(2 if crescendo else int(shout))
	var offering: String = HIGHLIGHTED_OFFERINGS.get(id, "")
	var start := text.find(offering) if not offering.is_empty() else -1
	if id in erosion_strength:
		var effect := preload("res://scenes/text_erosion.gd").new()
		words.push_customfx(effect, {"strength": erosion_strength[id]})
		words.add_text(text)
		words.pop()
	elif shout:
		words.push_font_size(words.get_theme_font_size("normal_font_size") + step)
		words.add_text(text)
		words.pop()
	elif crescendo:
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
	elif start >= 0:
		words.add_text(text.left(start))
		words.push_color(Color("#ffdf44"))
		words.add_text(offering)
		words.pop()
		words.add_text(text.substr(start + offering.length()))
	else:
		words.add_text(text)
	words.scroll_to_line(0)
	%typewriter.start()

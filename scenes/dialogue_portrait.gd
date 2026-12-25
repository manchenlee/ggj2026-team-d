extends TextureRect

const FRIEND := preload("res://assets/portraits/childhood_friend.png")
const FRIEND_CUES := [
	"lust_dream_3_positive_15",
	"lust_dream_3_positive_18",
	"lust_dream_3_positive_21",
	"lust_dream_3_positive_24",
	"lust_dream_3_positive_26",
	"lust_dream_3_positive_29",
]
const DEITY_CUES := [
	"lust_dream_3_negative_11",
	"lust_dream_3_negative_14",
	"lust_dream_3_negative_15",
]


func _holds_deity(id: String) -> bool:
	var step := id.get_slice("_", 4).to_int()
	if id.begins_with("lust_dream_2_positive_"):
		return step in range(17, 22)
	if id.begins_with("lust_dream_2_negative_"):
		return step in range(5, 10)
	if id.begins_with("lust_reality_3_negative_"):
		return step in range(5, 14) or step in range(18, 20) or step in range(25, 33)
	return id.begins_with("lust_ending_negative_") and id.get_slice("_", 3).to_int() in range(1, 7)


func show_line(line: Dictionary, first_line: bool) -> void:
	var custom := NarrativeLoader.texture(line.get("portrait", ""))
	var id: String = line.get("id", "")
	var speaker: String = line.get("speaker", "")
	var was_duel: bool = $duel.visible
	$duel.reset($deity)
	self_modulate = Color.WHITE
	if not custom and $duel.stage(id, $deity):
		texture = null
		return
	if not custom and _holds_deity(id):
		texture = null
		$deity.show()
		return
	if (
		id
		in [
			"lust_reality_3_negative_14",
			"lust_dream_2_positive_22",
			"lust_dream_2_negative_10",
			"lust_ending_negative_07"
		]
	):
		texture = null
		$deity.hide()
		return
	if not first_line and not was_duel and speaker == "我" and not custom and id not in FRIEND_CUES:
		return

	_show_speaker(id, speaker, custom)


func _show_speaker(id: String, speaker: String, custom: Texture2D) -> void:
	if not custom and (id in DEITY_CUES or speaker in ["黑天額魔神", "邪神"]):
		texture = null
		$deity.show()
		return
	texture = custom
	$deity.hide()
	if custom:
		return
	if id in ["lust_ending_positive_08", "lust_ending_positive_09"]:
		self_modulate.a = 0.5
		texture = FRIEND
		return
	if id == "day_one_power_priest" or id in FRIEND_CUES:
		texture = FRIEND
		return
	match speaker:
		"青梅竹馬", "服務生", "祭司？", "執事":
			texture = FRIEND
		"彩券行老闆":
			if id.begins_with("wealth_dream_2_positive_"):
				texture = FRIEND
			elif id.begins_with("wealth_dream_2_negative_"):
				$deity.show()

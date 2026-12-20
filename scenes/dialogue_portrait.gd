extends TextureRect

const FRIEND := preload("res://assets/portraits/childhood_friend.png")
const FRIEND_CUES := [
	"lust_dream_3_positive_01",
	"lust_dream_3_positive_02",
	"lust_dream_3_positive_03",
	"lust_dream_3_positive_07",
	"lust_dream_3_positive_10",
	"lust_dream_3_positive_15",
	"lust_dream_3_positive_18",
	"lust_dream_3_positive_21",
	"lust_dream_3_positive_24",
	"lust_dream_3_positive_26",
	"lust_dream_3_positive_29",
]
const SHADOW_CUES := ["lust_dream_3_negative_01", "lust_dream_3_negative_08"]
const DEITY_CUES := [
	"lust_dream_3_positive_05",
	"lust_dream_3_positive_08",
	"lust_dream_3_positive_11",
	"lust_dream_3_negative_03",
	"lust_dream_3_negative_07",
	"lust_dream_3_negative_11",
	"lust_dream_3_negative_14",
	"lust_dream_3_negative_15",
]


func show_line(line: Dictionary, first_line: bool) -> void:
	var custom := NarrativeLoader.texture(line.get("portrait", ""))
	var id: String = line.get("id", "")
	if not first_line and line.speaker == "我" and not custom and id not in FRIEND_CUES:
		return

	self_modulate = Color.WHITE
	if not custom and (id in DEITY_CUES or line.speaker in ["黑天額魔神", "邪神"]):
		texture = null
		$deity.show()
		return
	texture = custom
	$deity.hide()
	if custom:
		return
	if id in SHADOW_CUES:
		self_modulate = Color.BLACK
		texture = FRIEND
		return
	if id == "day_one_power_priest" or id in FRIEND_CUES:
		texture = FRIEND
		return
	match line.speaker:
		"青梅竹馬", "服務生", "祭司？", "執事":
			texture = FRIEND
		"彩券行老闆":
			if id.begins_with("wealth_dream_2_positive_"):
				texture = FRIEND
			elif id.begins_with("wealth_dream_2_negative_"):
				$deity.show()

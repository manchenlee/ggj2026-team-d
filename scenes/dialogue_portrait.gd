extends TextureRect

const FRIEND := preload("res://assets/portraits/childhood_friend.png")


func show_line(line: Dictionary, first_line: bool) -> void:
	var custom := NarrativeLoader.texture(line.get("portrait", ""))
	var id: String = line.get("id", "")
	if not first_line and line.speaker == "我" and not custom:
		return

	texture = custom
	$deity.hide()
	if custom:
		return
	if id == "day_one_power_priest":
		texture = FRIEND
		return
	match line.speaker:
		"黑天額魔神", "邪神":
			$deity.show()
		"青梅竹馬", "服務生", "祭司？", "執事":
			texture = FRIEND
		"彩券行老闆":
			if id.begins_with("wealth_dream_2_positive_"):
				texture = FRIEND
			elif id.begins_with("wealth_dream_2_negative_"):
				$deity.show()

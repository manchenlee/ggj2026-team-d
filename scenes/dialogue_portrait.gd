extends TextureRect

const FRIEND := preload("res://assets/portraits/childhood_friend.png")


func show_line(line: Dictionary, first_line: bool) -> void:
	var custom := NarrativeLoader.texture(line.get("portrait", ""))
	if not first_line and line.speaker == "我" and not custom:
		return

	texture = custom
	$deity.hide()
	if custom:
		return
	match line.speaker:
		"黑天額魔神", "邪神":
			$deity.show()
		"青梅竹馬":
			texture = FRIEND

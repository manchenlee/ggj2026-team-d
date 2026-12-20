extends RefCounted


static func run(common: Dictionary, check: Callable) -> void:
	for offering in ["good", "bad"]:
		var before: Array = common["2"][offering + "_before"]
		var after: Array = common["2"][offering + "_after"]
		check.call(before.back().id == "day_2_" + offering + "_after_01", "Reply before roll")
		check.call(after.front().id == "day_2_" + offering + "_after_02", "Resume after reply")
	var wake: Array = common["3"].wake
	check.call(wake.size() == 6, "Six separate DAY3 wake lines")
	for line in wake.slice(0, 3):
		check.call(line.scene == "主角房間", "DAY3 wake in bedroom")
	check.call(wake[3].scene == "神明廳", "Return to altar for prayer")

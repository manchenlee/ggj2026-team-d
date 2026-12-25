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


static func check_sound(id: String, check_effect: Callable) -> void:
	match id:
		"day_one_power_call", "day_one_power_chant", "day_one_power_praise":
			check_effect.call("crowd_cheer")
		"power_dream_2_positive_03", "wealth_reality_3_negative_04":
			check_effect.call("crowd_cheer")
		"power_dream_2_negative_02", "power_dream_2_negative_07", "power_dream_2_negative_09":
			check_effect.call("crowd_cheer")
		"power_dream_2_negative_18", "power_ending_negative_03", "power_ending_negative_04b":
			check_effect.call("crowd_cheer")
		"day_two_wake_footsteps":
			check_effect.call("steps")
		"day_3_wake_03":
			check_effect.call("faucet")
		"day_one_wealth_payment":
			check_effect.call("payment")
		"lust_dream_3_negative_07", "power_dream_3_positive_22":
			check_effect.call("crack")
		"day_two_wake_chime":
			check_effect.call("doorbell")
		"prologue_cast_throw":
			check_effect.call("jiaobei")
		"power_reality_2_intro_01":
			check_effect.call("phone_ring")
		"power_dream_2_negative_11", "power_ending_negative_05":
			check_effect.call("thunder")

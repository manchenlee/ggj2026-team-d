class_name Divination
extends RefCounted

var rng := RandomNumberGenerator.new()
var forced_result := ""


func roll(offering: String, config: GameConfig, bonus_points: int = 0) -> String:
	if OS.is_debug_build() and config.debug_enabled and forced_result != "":
		var result := forced_result
		forced_result = ""
		return result
	var chance := (
		config.good_offering_positive_probability
		if offering == "good"
		else config.bad_offering_positive_probability
	)
	chance = clampf(chance + bonus_points / 100.0, 0.0, 1.0)
	return "positive" if chance == 1 or rng.randf() < chance else "negative"

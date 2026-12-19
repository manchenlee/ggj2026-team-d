class_name Divination
extends RefCounted

var rng := RandomNumberGenerator.new()
var forced_result := ""


func roll(probability: int, config: GameConfig) -> String:
	if OS.is_debug_build() and config.debug_enabled and forced_result != "":
		var result := forced_result
		forced_result = ""
		return result
	return "positive" if rng.randi_range(1, 100) <= probability else "negative"

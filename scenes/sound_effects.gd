extends AudioStreamPlayer

const CONFIRM := preload("res://assets/audio/sfx/confirm.mp3")
const JIAOBEI := preload("res://assets/audio/sfx/jiaobei.mp3")
const DOORBELL := preload("res://assets/audio/sfx/doorbell.mp3")
const PAYMENT := preload("res://assets/audio/sfx/payment.mp3")
const WRAPPER := preload("res://assets/audio/sfx/wrapper.mp3")
const METAL := preload("res://assets/audio/sfx/metal.mp3")
const WING := preload("res://assets/audio/sfx/wing.mp3")
const THUNDER := preload("res://assets/audio/sfx/thunder.mp3")
const CROWD_CHEER := preload("res://assets/audio/sfx/crowd_cheer.mp3")
const LINE_CUES := {
	"day_one_power_call": CROWD_CHEER,
	"day_one_power_chant": CROWD_CHEER,
	"day_one_power_praise": CROWD_CHEER,
	"power_dream_2_positive_03": CROWD_CHEER,
	"power_dream_2_negative_02": CROWD_CHEER,
	"power_dream_2_negative_07": CROWD_CHEER,
	"power_dream_2_negative_09": CROWD_CHEER,
	"power_dream_2_negative_18": CROWD_CHEER,
	"power_ending_negative_03": CROWD_CHEER,
	"power_ending_negative_04b": CROWD_CHEER,
	"power_ending_negative_05": THUNDER,
	"wealth_reality_3_negative_04": CROWD_CHEER,
	"prologue_cast_throw": JIAOBEI,
	"day_two_wake_chime": DOORBELL,
	"lust_ending_positive_11": DOORBELL,
	"wealth_reality_2_positive_09": PAYMENT,
	"wealth_reality_2_negative_08": PAYMENT,
	"power_reality_2_intro_01": preload("res://assets/audio/sfx/phone_ring.mp3"),
	"power_dream_2_negative_11": THUNDER,
	"lust_reality_2_positive_13": WRAPPER,
	"lust_dream_2_positive_14": WRAPPER,
	"lust_dream_2_positive_20": METAL,
	"lust_reality_3_positive_12": METAL,
	"lust_reality_3_positive_17": preload("res://assets/audio/sfx/tin_lid.mp3"),
	"lust_dream_3_positive_02": WING,
	"lust_dream_3_positive_12": preload("res://assets/audio/sfx/wood_break.mp3"),
	"lust_dream_3_negative_03": WING,
	"lust_dream_3_negative_10": preload("res://assets/audio/sfx/shatter.mp3"),
}
const TRIM_DB := {
	CONFIRM: 5,
	JIAOBEI: 1,
	THUNDER: 3,
	DOORBELL: -3,
	METAL: -3,
	WING: -7,
	WRAPPER: 5,
	PAYMENT: 2,
}

@onready var _base_db := volume_db


func on_line_shown(id: String) -> void:
	if LINE_CUES.has(id):
		_play_effect(LINE_CUES[id])


func on_offered(_value: String) -> void:
	_play_effect(CONFIRM)


func on_game_changed(game: GameManager) -> void:
	match game.phase:
		GameManager.Phase.TITLE:
			stop()
		GameManager.Phase.DIVINATION:
			if not game.result.is_empty():
				_play_effect(JIAOBEI)


func _play_effect(effect: AudioStream) -> void:
	stream = effect
	volume_db = _base_db + TRIM_DB.get(effect, 0)
	play()

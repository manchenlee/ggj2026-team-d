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
const ADVANCE := preload("res://assets/audio/sfx/advance.mp3")
const CANCEL := preload("res://assets/audio/sfx/cancel.mp3")
const MURMUR_SOUND := preload("res://assets/audio/sfx/murmur.mp3")
const SWEEP_SOUND := preload("res://assets/audio/sfx/sweep.mp3")
const STATIC_SOUND := preload("res://assets/audio/sfx/static.mp3")
const BOWL_SOUND := preload("res://assets/audio/sfx/bowl.mp3")
const WOOD_BREAK_SOUND := preload("res://assets/audio/sfx/wood_break.mp3")
const CHAIR_SOUND := preload("res://assets/audio/sfx/chair.mp3")
const GRILL_SOUND := preload("res://assets/audio/sfx/grill.mp3")
const LINE_CUES := {
	"day_one_wealth_payment": PAYMENT,
	"wealth_reality_3_positive_02": PAYMENT,
	"lust_dream_3_positive_04": METAL,
	"lust_dream_3_intro_03": WING,
	"lust_dream_3_positive_10": WING,
	"power_dream_2_negative_12": WOOD_BREAK_SOUND,
	"power_dream_2_negative_14": THUNDER,
	"prologue_eat_cook": GRILL_SOUND,
	"day_one_lust_grill": GRILL_SOUND,
	"prologue_burn_lighter": preload("res://assets/audio/sfx/fire.mp3"),
	"day_two_wake_footsteps": preload("res://assets/audio/sfx/steps.mp3"),
	"day_3_wake_03": preload("res://assets/audio/sfx/faucet.mp3"),
	"lust_dream_2_negative_10": SWEEP_SOUND,
	"lust_dream_3_negative_15": SWEEP_SOUND,
	"wealth_dream_3_negative_05": SWEEP_SOUND,
	"lust_dream_3_negative_07": preload("res://assets/audio/sfx/crack.mp3"),
	"lust_dream_2_negative_23": preload("res://assets/audio/sfx/pour.mp3"),
	"lust_dream_2_negative_13": CHAIR_SOUND,
	"lust_reality_3_negative_24": CHAIR_SOUND,
	"lust_ending_negative_14": CHAIR_SOUND,
	"lust_ending_positive_17": CHAIR_SOUND,
	"day_one_wealth_static": STATIC_SOUND,
	"wealth_dream_2_positive_15": STATIC_SOUND,
	"wealth_dream_2_negative_13": STATIC_SOUND,
	"wealth_dream_3_positive_02": preload("res://assets/audio/sfx/envelope.mp3"),
	"wealth_dream_3_positive_04": preload("res://assets/audio/sfx/page.mp3"),
	"wealth_dream_3_negative_03": preload("res://assets/audio/sfx/bells.mp3"),
	"day_one_power_crowd": MURMUR_SOUND,
	"power_dream_2_intro_02": MURMUR_SOUND,
	"power_dream_2_intro_13": MURMUR_SOUND,
	"power_dream_2_intro_09": preload("res://assets/audio/sfx/heal.mp3"),
	"power_dream_3_positive_22": preload("res://assets/audio/sfx/seal.mp3"),
	"power_dream_3_positive_26": preload("res://assets/audio/sfx/light.mp3"),
	"power_ending_positive_03": preload("res://assets/audio/sfx/candle.mp3"),
	"power_ending_positive_04": preload("res://assets/audio/sfx/ritual.mp3"),
	"day_one_lust_waiter": BOWL_SOUND,
	"day_2_good_before_01": BOWL_SOUND,
	"day_2_bad_before_01": BOWL_SOUND,
	"day_3_good_before_01": BOWL_SOUND,
	"day_3_bad_before_01": BOWL_SOUND,
	"day_one_good_chocolate": WRAPPER,
	"day_one_bad_chips": WRAPPER,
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
	"lust_dream_3_positive_12": WOOD_BREAK_SOUND,
	"lust_dream_3_negative_03": WING,
	"lust_dream_3_negative_10": preload("res://assets/audio/sfx/shatter.mp3"),
}
const TRIM_DB := {
	GRILL_SOUND: -6,
	MURMUR_SOUND: -9,
	STATIC_SOUND: -9,
	JIAOBEI: 1,
	THUNDER: 3,
	DOORBELL: -3,
	METAL: -3,
	WING: -7,
	WRAPPER: 5,
	PAYMENT: 2,
}

@onready var _base_db := volume_db
@onready var _ui := AudioStreamPlayer.new()


func _ready() -> void:
	_ui.name = "ui"
	_ui.bus = bus
	add_child(_ui)


func play_ui(effect: AudioStream = CONFIRM) -> void:
	_ui.stream = effect
	_ui.volume_db = _base_db - (14.0 if effect == ADVANCE else 4.0)
	_ui.play()


func silence() -> void:
	stop()
	_ui.stop()


func on_line_shown(id: String) -> void:
	if id in ["power_dream_2_intro_15", "prologue_eat_crispy", "day_two_wake_bell"]:
		stop()
	if LINE_CUES.has(id):
		_play_effect(LINE_CUES[id])
		if id == "power_dream_2_negative_14":
			volume_db -= 12.0


func on_offered(_value: String) -> void:
	play_ui()


func on_game_changed(game: GameManager) -> void:
	match game.phase:
		GameManager.Phase.TITLE:
			silence()
		GameManager.Phase.DIVINATION:
			if not game.result.is_empty():
				_play_effect(JIAOBEI)


func _play_effect(effect: AudioStream) -> void:
	stream = effect
	volume_db = _base_db + TRIM_DB.get(effect, 0)
	play()

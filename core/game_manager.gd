class_name GameManager
extends RefCounted

signal changed

enum Phase {
	TITLE,
	PROLOGUE,
	PROLOGUE_CHOICE,
	PROLOGUE_BRANCH,
	ROUTE_SELECTION,
	REQUEST_OFFERING,
	OFFERING,
	PRESENT_OFFERING,
	DIVINATION,
	OFFERING_REPLY,
	DREAM,
	WAKE,
	REALITY,
	MIRACLE,
	ENDING
}

const ACTIONS := ["cast", "eat", "burn"]
const ROUTES := ["lust", "wealth", "power"]
const RESULTS := ["positive", "negative"]

var config: GameConfig
var divination := Divination.new()
var phase := Phase.TITLE
var prologue_action := ""
var route := ""
var day := 1
var offering := ""
var baseline: int
var locked_probability := 0
var history: Array[String] = []
var result: String:
	get:
		return history.back() if history.size() == day else ""


func _init(settings: GameConfig) -> void:
	config = settings


func start() -> void:
	if phase != Phase.TITLE or not config.is_valid():
		return
	_reset_run()
	_enter(Phase.PROLOGUE)


func debug_jump(target_route: String, target_day: int, ending := "") -> void:
	if not OS.is_debug_build() or not config.debug_enabled or not config.is_valid():
		return
	if target_route not in ROUTES or target_day not in range(1, config.total_days + 1):
		return
	if ending not in ["", "good", "bad"]:
		return
	_reset_run()
	prologue_action = "cast"
	route = target_route
	if not ending.is_empty():
		day = config.total_days
		history.resize(day)
		history.fill("positive" if ending == "good" else "negative")
		_enter(Phase.ENDING)
		return
	day = target_day
	# Alternate skipped rolls so the next roll occupies the correct history slot.
	for index in range(day - 1):
		history.append(RESULTS[index % RESULTS.size()])
	_enter(Phase.REQUEST_OFFERING if day == 1 else Phase.OFFERING)


func _reset_run() -> void:
	prologue_action = ""
	route = ""
	day = 1
	offering = ""
	baseline = config.initial_baseline
	locked_probability = 0
	history.clear()
	divination.forced_result = ""


func finish_dialogue(source: Phase) -> void:
	if source != phase:
		return
	match phase:
		Phase.PROLOGUE:
			_enter(Phase.PROLOGUE_CHOICE)
		Phase.PROLOGUE_BRANCH:
			_enter(Phase.ROUTE_SELECTION if prologue_action == "cast" else Phase.TITLE)
		Phase.REQUEST_OFFERING:
			_enter(Phase.OFFERING)
		Phase.PRESENT_OFFERING:
			_enter(Phase.DIVINATION)
		Phase.OFFERING_REPLY:
			_enter(Phase.DREAM)
		Phase.DREAM:
			if day == config.total_days:
				_enter(Phase.ENDING)
			elif day <= 2:
				_enter(Phase.WAKE)
			else:
				_enter(Phase.MIRACLE)
		Phase.WAKE:
			_enter(Phase.REALITY)
		Phase.REALITY:
			_next_day()
		Phase.ENDING:
			_enter(Phase.TITLE)


func choose_action(value: String) -> void:
	if phase == Phase.PROLOGUE_CHOICE and value in ACTIONS:
		prologue_action = value
		_enter(Phase.PROLOGUE_BRANCH)


func choose_route(value: String) -> void:
	if phase == Phase.ROUTE_SELECTION and value in ROUTES:
		route = value
		_enter(Phase.REQUEST_OFFERING)


func hover_preview(choice: String) -> int:
	if phase != Phase.OFFERING or choice not in ["good", "bad"]:
		return baseline
	return _shifted_baseline(choice, config.hover_offset)


func offer(value: String) -> void:
	if phase == Phase.OFFERING and value in ["good", "bad"]:
		offering = value
		locked_probability = _shifted_baseline(value, config.offering_probability_offset)
		_enter(Phase.PRESENT_OFFERING if day <= 3 else Phase.DIVINATION)


func roll() -> void:
	if phase == Phase.DIVINATION and result.is_empty():
		history.append(divination.roll(locked_probability, config))
		baseline = _shifted_baseline(offering, config.permanent_baseline_delta)
		changed.emit()


func enter_dream() -> void:
	if phase == Phase.DIVINATION and not result.is_empty():
		_enter(Phase.OFFERING_REPLY if day <= 3 else Phase.DREAM)


func finish_miracle() -> void:
	if phase != Phase.MIRACLE:
		return
	if day == config.total_days:
		_enter(Phase.ENDING)
	else:
		_next_day()


func _next_day() -> void:
	day += 1
	locked_probability = 0
	offering = ""
	_enter(Phase.REQUEST_OFFERING if day <= 3 else Phase.OFFERING)


func dream_result() -> String:
	if day == 3 and history.size() >= 2 and history[0] == history[1]:
		return history[0]
	return result


func ending_result() -> String:
	var good := history.count("positive") > config.total_days * config.positive_ratio_threshold
	return "positive" if good else "negative"


func ending_id() -> String:
	return route + ("_good" if ending_result() == "positive" else "_bad")


func _shifted_baseline(choice: String, amount: int) -> int:
	return clampi(baseline + (amount if choice == "good" else -amount), 0, 100)


func _enter(next: Phase) -> void:
	phase = next
	changed.emit()

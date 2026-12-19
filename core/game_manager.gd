class_name GameManager
extends RefCounted

signal changed

enum Phase { TITLE, PROLOGUE, ROUTE_SELECTION, OFFERING, DIVINATION, DREAM, MIRACLE, ENDING }

const ROUTES := ["lust", "wealth", "power"]
const RESULTS := ["positive", "negative"]

var config: GameConfig
var divination := Divination.new()
var phase := Phase.TITLE
var route := ""
var day := 1
var offering := ""
var history: Array[String] = []
var result: String:
	get:
		return history.back() if history.size() == day else ""


func _init(settings: GameConfig) -> void:
	config = settings


func start() -> void:
	if phase != Phase.TITLE or not config.is_valid():
		return
	route = ""
	day = 1
	offering = ""
	history.clear()
	divination.forced_result = ""
	_enter(Phase.PROLOGUE)


func finish_dialogue(source: Phase) -> void:
	if source != phase:
		return
	match phase:
		Phase.PROLOGUE:
			_enter(Phase.ROUTE_SELECTION)
		Phase.DREAM:
			_enter(Phase.MIRACLE)
		Phase.ENDING:
			_enter(Phase.TITLE)


func choose_route(value: String) -> void:
	if phase == Phase.ROUTE_SELECTION and value in ROUTES:
		route = value
		_enter(Phase.OFFERING)


func offer(value: String) -> void:
	if phase == Phase.OFFERING and value in ["good", "bad"]:
		offering = value
		_enter(Phase.DIVINATION)


func roll() -> void:
	if phase == Phase.DIVINATION and result.is_empty():
		history.append(divination.roll(offering, config))
		changed.emit()


func enter_dream() -> void:
	if phase == Phase.DIVINATION and not result.is_empty():
		_enter(Phase.DREAM)


func finish_miracle() -> void:
	if phase != Phase.MIRACLE:
		return
	if day == config.total_days:
		_enter(Phase.ENDING)
	else:
		day += 1
		offering = ""
		_enter(Phase.OFFERING)


func ending_id() -> String:
	var good := history.count("positive") > config.total_days * config.positive_ratio_threshold
	return route + ("_good" if good else "_bad")


func _enter(next: Phase) -> void:
	phase = next
	changed.emit()

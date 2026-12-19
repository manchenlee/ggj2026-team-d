extends TextureRect

@export_range(1, 30) var frames_per_second: int = 6

var _elapsed := 0.0
var _frame: AtlasTexture


func _ready() -> void:
	_frame = texture.duplicate() as AtlasTexture
	texture = _frame
	visibility_changed.connect(_reset)
	_reset()


func _reset() -> void:
	set_process(is_visible_in_tree())
	_elapsed = 0.0
	_frame.region.position.x = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	var width := _frame.region.size.x
	var count := int(_frame.atlas.get_width() / width)
	var index := int(_elapsed * frames_per_second) % count
	if _frame.region.position.x != index * width:
		_frame.region.position.x = index * width

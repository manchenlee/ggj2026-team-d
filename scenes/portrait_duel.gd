extends TextureRect

@export var deity_effect: ShaderMaterial
@export_range(0.1, 1.0) var movement_duration := 0.32
@export_range(0.1, 2.0) var dissolve_duration := 0.75

var active := false
var _motion: Tween


func reset(deity: TextureRect) -> void:
	if not active:
		return
	active = false
	if _motion:
		_motion.kill()
	hide()
	deity.material = null
	deity.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	deity.pivot_offset = Vector2.ZERO
	deity.scale = Vector2.ONE
	deity_effect.set_shader_parameter("loss", 0.0)
	material.set_shader_parameter("loss", 0.0)


func stage(id: String, deity: TextureRect) -> bool:
	var dark := id.begins_with("lust_dream_3_negative_")
	if not dark and not id.begins_with("lust_dream_3_positive_"):
		return false
	var step := id.get_slice("_", 4).to_int()
	if step < 1 or step > (10 if dark else 14):
		return false
	active = true
	visible = dark or step not in range(3, 6)
	deity.visible = dark or step != 6
	pivot_offset = size * Vector2(0.5, 1.0)
	deity.pivot_offset = pivot_offset
	material.set_shader_parameter("blurred", dark)
	material.set_shader_parameter("glow", 0.35 if dark and step >= 7 else 0.0)
	# Reconstruct the pose on each line so skipping never leaves a half-finished move.
	var strike := 3 if dark else 2
	var fallen := step == strike or (dark and step > strike)
	var blocking := not dark and step in range(7, 10)
	position = size * (Vector2(-0.12, 0.17) if fallen else Vector2(-0.24, 0))
	rotation = -0.48 if fallen else 0.0
	scale = Vector2.ONE * 0.89
	deity.position = size * Vector2(0.15 if step == strike else 0.22, 0)
	deity.scale = Vector2.ONE * (1.08 if not dark and step == 5 else 0.89)
	if not dark:
		if step == strike:
			position.y = size.y
		elif step in range(3, 6):
			deity.position.x = 0.0
		elif step == 6:
			position = Vector2.ZERO
			scale = Vector2.ONE
	if blocking:
		position.x = -0.09 * size.x
		deity.position.x = 0.12 * size.x
	if step == strike:
		_move(deity, "position:x", 0.22 * size.x, deity.position.x)
		_move(self, "position:x", -0.24 * size.x, position.x)
		_move(self, "position:y", 0.0, position.y)
		_move(self, "rotation", 0.0, rotation)
		if not dark:
			_motion.chain().tween_callback(hide)
	elif not dark and step == 5:
		_move(deity, "scale", Vector2.ONE * 0.89, deity.scale)
	elif not dark and step in [7, 10]:
		_move(self, "position:x", size.x * (-0.24 if blocking else -0.09), position.x)
		_move(deity, "position:x", size.x * (0.22 if blocking else 0.12), deity.position.x)
	elif step == (10 if dark else 14):
		if not dark:
			deity.material = deity_effect
		_motion = create_tween()
		_motion.tween_property(
			material if dark else deity_effect, "shader_parameter/loss", 1.0, dissolve_duration
		)
	return true


func _move(actor: Control, key: NodePath, start: Variant, finish: Variant) -> void:
	if not _motion or not _motion.is_valid():
		_motion = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD)
	_motion.tween_property(actor, key, finish, movement_duration).from(start)

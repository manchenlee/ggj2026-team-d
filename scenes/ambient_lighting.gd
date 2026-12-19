@tool
extends Node2D

const DESIGN_SIZE := Vector2(1920, 1080)
const TEXTURE_SIZE := 512

@export_group("Environment")
@export var lighting_enabled := true
@export var target_background: Texture2D
@export_color_no_alpha var ambient_color := Color("#3a3d52")
@export_range(0, 100, 1, "suffix:%") var ambient_strength := 50.0

@export_group("Candle Light")
@export var light_color := Color("#ffaa55")
@export_range(1, 2000, 1, "or_greater") var light_radius := 320.0
@export_range(0, 10, 0.01, "or_greater") var base_energy := 1.2

@export_group("Flicker")
@export_range(0, 5, 0.01, "or_greater") var energy_variation := 0.35
@export_range(0, 30, 0.1, "or_greater") var flicker_speed := 6.0
@export_range(0, 100, 0.1, "or_greater") var sway_amount := 6.0

@export_group("Preview")
@export var editor_preview := true
@export var editor_animated_preview := false

var _texture := _make_texture()
var _noise := FastNoiseLite.new()
var _time := 0.0


func _make_texture() -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.width = TEXTURE_SIZE
	texture.height = TEXTURE_SIZE
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1, 0.5)
	texture.gradient = Gradient.new()
	texture.gradient.offsets = PackedFloat32Array([0, 0.5, 1])
	texture.gradient.colors = PackedColorArray(
		[Color.WHITE, Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)]
	)
	texture.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	return texture


func _process(delta: float) -> void:
	_sync(delta, Engine.is_editor_hint())


func _sync(delta: float, editor: bool) -> void:
	# Reuse internal nodes after tool script reloads. Preview changes stay out of saves.
	var positions := get_node_or_null("candle_positions")
	var lights := get_node_or_null("generated_lights") as Node2D
	var ambient := get_node_or_null("canvas_modulate") as CanvasModulate
	if not positions:
		return
	if not lights:
		lights = Node2D.new()
		lights.name = "generated_lights"
		add_child(lights, false, Node.INTERNAL_MODE_BACK)
	if not ambient:
		ambient = CanvasModulate.new()
		ambient.name = "canvas_modulate"
		add_child(ambient, false, Node.INTERNAL_MODE_BACK)

	var active := lighting_enabled and (not editor or editor_preview)
	if target_background:
		var background := get_parent() as TextureRect
		active = active and background != null and background.texture == target_background
	var animate := active and (not editor or editor_animated_preview)
	ambient.visible = active
	ambient.color = Color.WHITE.lerp(Color(ambient_color, 1.0), ambient_strength / 100.0)
	lights.visible = active
	if animate:
		_time += delta * flicker_speed

	var markers := positions.find_children("*", "Marker2D", true, false)
	_resize_lights(lights, markers.size())
	if not active:
		return
	var mapping := _background_mapping()
	var canvas_layer := get_canvas_layer_node()
	var layer := canvas_layer.layer if canvas_layer else 0
	for index in markers.size():
		var marker := markers[index] as Marker2D
		var light := lights.get_child(index, true) as PointLight2D
		light.range_layer_min = layer
		light.range_layer_max = layer
		light.texture = _texture
		light.texture_scale = light_radius * 2.0 / TEXTURE_SIZE
		light.color = light_color
		light.visible = marker.is_visible_in_tree()
		light.transform = mapping * (global_transform.affine_inverse() * marker.global_transform)
		_update_flicker(light, marker.get_instance_id() % 65536, animate)


func _resize_lights(lights: Node, count: int) -> void:
	# Internal, ownerless nodes survive script reloads but are never packed.
	while lights.get_child_count(true) > count:
		var obsolete := lights.get_child(-1, true)
		lights.remove_child(obsolete)
		obsolete.queue_free()
	while lights.get_child_count(true) < count:
		lights.add_child(PointLight2D.new(), false, Node.INTERNAL_MODE_BACK)


func _update_flicker(light: PointLight2D, phase: float, animate: bool) -> void:
	if not animate:
		light.energy = base_energy
		light.offset = Vector2.ZERO
		return
	# FastNoiseLite defaults to frequency 0.01. Sample slower paths for sway.
	var t := _time * 100.0
	var y := phase * 100.0
	light.energy = maxf(0, base_energy + energy_variation * _noise.get_noise_2d(t, y))
	light.offset = (
		sway_amount
		* Vector2(
			_noise.get_noise_2d(t * 0.37, y + 25000), _noise.get_noise_2d(t * 0.29, y + 50000)
		)
	)


func _background_mapping() -> Transform2D:
	# TextureRect changes its drawing rectangle without transforming its children.
	var rect := get_parent() as TextureRect
	if not rect or not rect.texture or rect.size == DESIGN_SIZE:
		return Transform2D.IDENTITY
	if rect.stretch_mode == TextureRect.STRETCH_SCALE:
		return Transform2D.IDENTITY.scaled(rect.size / DESIGN_SIZE)
	if rect.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_COVERED:
		return Transform2D.IDENTITY
	var image := rect.texture.get_size()
	var current := rect.size / image
	var design := DESIGN_SIZE / image
	var factor := maxf(current.x, current.y) / maxf(design.x, design.y)
	return Transform2D(0, Vector2.ONE * factor, 0, (rect.size - DESIGN_SIZE * factor) / 2)

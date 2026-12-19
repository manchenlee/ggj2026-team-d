extends RefCounted

# Web lacks desktop font fallback. Rasterize only the non-ASCII glyphs in this prototype.
const SIZE := 64
const COLUMNS := 16


static func install(screen: Control, story: NarrativeLoader) -> void:
	var content := str(
		[story.ui, story.prologue, story.day_one, story.dreams, story.miracles, story.endings]
	)
	for node in screen.find_children("*", "Control"):
		if node is Button or node is Label:
			content += node.text
	var codes := {}
	for code in content.to_utf32_buffer().to_int32_array():
		if code > 127:
			codes[code] = true
	if codes.is_empty():
		return
	var canvas = JavaScriptBridge.get_interface("document").createElement("canvas")
	canvas.width = SIZE * COLUMNS
	canvas.height = SIZE * ceili(float(codes.size()) / COLUMNS)
	var context = canvas.getContext("2d")
	context.font = "58px sans-serif"
	context.fillStyle = "white"
	context.textBaseline = "middle"
	context.textAlign = "center"
	var font := FontFile.new()
	font.fixed_size = SIZE
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	font.set_cache_ascent(0, SIZE, 52)
	font.set_cache_descent(0, SIZE, 12)
	var key := Vector2i(SIZE, 0)
	var index := 0
	for code in codes:
		var pos := Vector2i(index % COLUMNS, floori(float(index) / COLUMNS)) * SIZE
		context.fillText(String.chr(code), pos.x + 32, pos.y + 32)
		font.set_glyph_advance(0, SIZE, code, Vector2(60, 0))
		font.set_glyph_offset(0, key, code, Vector2(-2, -52))
		font.set_glyph_size(0, key, code, Vector2(SIZE, SIZE))
		font.set_glyph_uv_rect(0, key, code, Rect2(pos, Vector2(SIZE, SIZE)))
		font.set_glyph_texture_idx(0, key, code, 0)
		index += 1
	var pixels = context.getImageData(0, 0, canvas.width, canvas.height).data
	var image := Image.create_from_data(
		canvas.width,
		canvas.height,
		false,
		Image.FORMAT_RGBA8,
		JavaScriptBridge.js_buffer_to_packed_byte_array(pixels.buffer)
	)
	font.set_texture_image(0, key, 0, image)
	font.fallbacks = [ThemeDB.fallback_font]
	screen.theme = Theme.new()
	screen.theme.default_font = font

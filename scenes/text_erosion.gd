extends RichTextEffect

const BLOCKS := "░▒▓█"


func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var index := char_fx.relative_index
	var fraction: float = char_fx.env.strength
	if index < 2 or (index * 37 + 19) % 100 >= fraction * 100:
		return true
	var phase := floori(char_fx.elapsed_time * 4.0 + index * 0.3)
	var symbol := BLOCKS.unicode_at((index + phase) % BLOCKS.length())
	var server := TextServerManager.get_primary_interface()
	var glyph := server.font_get_glyph_index(char_fx.font, 40, symbol, 0)
	if glyph != 0:
		char_fx.glyph_index = glyph
	return true

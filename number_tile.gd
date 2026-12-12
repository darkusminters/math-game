extends Button

func _get_drag_data(_at_position: Vector2):
	var preview = Label.new()
	preview.text = text
	preview.add_theme_font_size_override("font_size", 32)

	set_drag_preview(preview)

	return int(text)

extends Panel

func _can_drop_data(_at_position: Vector2, data) -> bool:
	return data is int


func _drop_data(_at_position: Vector2, data) -> void:
	get_parent().get_parent().check_answer(data)

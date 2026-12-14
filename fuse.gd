extends StaticBody2D

var holding = false

func _process(delta: float) -> void:
	if holding == true:
		global_position = get_viewport().get_mouse_position()

func pressed() -> void:
	holding = true

func _on_button_button_up() -> void:
	holding = false

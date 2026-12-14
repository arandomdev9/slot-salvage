extends StaticBody2D




func _on_mouse_entered() -> void:
	print("E2")
	$".".modulate = Color(0.529, 0.529, 0.529)
	print($".".modulate)

extends CanvasLayer

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var done = true
	for i in get_tree().get_nodes_in_group("Weld"):
		if i.modulate != Color(0.529, 0.529, 0.529):
			done = false
	if done == true:
		$"../../CharacterBody3D".minigameEnd()

func  resetGame():
	for i in get_tree().get_nodes_in_group("Weld"):
		i.modulate = Color(0.325, 0.325, 0.325)

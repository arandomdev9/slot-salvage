extends AnimatableBody2D

var holding = false
var done = true

func _process(delta: float) -> void:
	for i in $Area2D.get_overlapping_bodies():
		if i.is_in_group("Fire"):
			if i.scale < Vector2(0.1, 0.1):
				i.visible = false
			else:
				i.scale += Vector2(-5 * delta, -5 * delta)
	
	var done = true
	for i in get_tree().get_nodes_in_group("Fire"):
		if i.visible == true:
			done = false
	if done == true:
		$"../../../CharacterBody3D".minigameEnd()
	if holding == true:
		global_position = get_viewport().get_mouse_position()

func pressed() -> void:
	holding = true
	$Area2D/ExtingSmoke.emitting = true
	$Sprite2D2.visible = true
	$Sprite2D.visible = false

func _on_button_button_up() -> void:
	holding = false
	$Area2D/ExtingSmoke.emitting = false
	$Sprite2D2.visible = false
	$Sprite2D.visible = true

func resetGame():
	for i in get_tree().get_nodes_in_group("Fire"):
		i.visible = true
		i.scale = Vector2(1, 1)
	global_position = Vector2(850, 350)
	$Area2D/ExtingSmoke.emitting = false

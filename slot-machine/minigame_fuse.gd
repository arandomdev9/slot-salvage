extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	for i in $Area2D.get_overlapping_bodies():
		if i.is_in_group("Fuse"):
			if i.holding == false:
				if i == $Area2D.get_overlapping_bodies()[5]:
					i.global_position = $Area2D.global_position
					if i.is_in_group("fuseWin"):
						$"../../CharacterBody3D".minigameEnd()
				else:
					i.global_position = Vector2(415, 375)

func resetGame():
	$StaticBody2D2.global_position = Vector2(415, 375)
	$StaticBody2D.global_position = Vector2(600, 275)

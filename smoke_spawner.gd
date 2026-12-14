extends Node3D

var smoke = preload("res://Scenes/Smoke.tscn")
var range = Vector2(0.05, 0.1)
var time = 0.2
var smoking = false

func _process(delta: float) -> void:
	if smoking == true:
		time += -delta
		if time <= 0:
			var smokeInstance = smoke.instantiate()
			add_child(smokeInstance)
			smokeInstance.global_position = global_position + Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.5, 0.5))
			time = randf_range(range.x, range.y)

extends AnimatedSprite3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play("default")
	await get_tree().create_timer(1).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	global_position += Vector3(0, 5 * delta, 0)

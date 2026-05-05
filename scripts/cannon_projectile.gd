extends CharacterBody2D


func setup(goRight: bool, speed: float) -> void:
	var direction: float = 1.0 if goRight else -1.0
	velocity = Vector2(direction * speed, 0.0)


func _physics_process(delta: float) -> void:
	var collision: KinematicCollision2D = move_and_collide(velocity * delta)
	if collision == null:
		return
	if collision.get_collider() == Globals.playerInstance:
		Globals.cannonHitPlayer.emit()
	queue_free()

extends Area2D

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 1.0

func _ready() -> void:
	var timer = get_tree().create_timer(lifetime)
	timer.timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += velocity * delta


func setVelocity(new_velocity: Vector2) -> void:
	velocity = new_velocity


func _on_area_entered(area: Area2D) -> void:
	if area.name in ["LeftMonitorHitbox", "RightMonitorHitbox", "MovableNodeHitbox"]:
		match area.name:
			"MovableNodeHitbox":
				Globals.ProjectileHitCPU.emit(0)
			"LeftMonitorHitbox":
				Globals.ProjectileHitCPU.emit(1)
			"RightMonitorHitbox":
				Globals.ProjectileHitCPU.emit(2)
		queue_free()

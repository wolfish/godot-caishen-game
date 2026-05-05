extends Area2D

signal playerHit

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 5.0

func _ready() -> void:
	var timer = get_tree().create_timer(lifetime, false)
	timer.timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += velocity * delta

func setVelocity(newVelocity: Vector2) -> void:
	velocity = newVelocity

func _on_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		playerHit.emit()
		queue_free()

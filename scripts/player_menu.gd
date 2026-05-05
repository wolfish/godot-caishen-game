extends CharacterBody2D

const SPEED = 70.0

var controlsActive: bool = false
var direction: Vector2 = Vector2.ZERO
var lastDirection: String = "idle"

signal descentStarted
signal descentFinished


func _physics_process(_delta: float) -> void:
	if !controlsActive:
		return
	
	direction.x = Input.get_axis("walk_left", "walk_right")
	direction.y = Input.get_axis("walk_up", "walk_down")
	
	if direction != Vector2.ZERO:
		direction = direction.normalized()
		velocity = direction * SPEED
		updateWalkAnimation()
	else:
		velocity = Vector2.ZERO
		updateIdleAnimation()
	
	move_and_slide()


func _input(event: InputEvent) -> void:
	if controlsActive and event.is_action_pressed("map_action"):
		descent()


func updateWalkAnimation() -> void:
	if abs(direction.x) >= abs(direction.y):
		if direction.x > 0:
			setAnimation("walk_right")
		else:
			setAnimation("walk_left")
	else:
		if direction.y > 0:
			setAnimation("walk_down")
		else:
			setAnimation("walk_up")


func updateIdleAnimation() -> void:
	match lastDirection:
		"walk_left":
			setAnimation("stand_left")
		"walk_right":
			setAnimation("stand_right")
		_:
			setAnimation("idle")


func setAnimation(anim: String) -> void:
	if $AnimatedSprite2D.animation != anim:
		lastDirection = anim
		$AnimatedSprite2D.play(anim)


func wakeUp() -> void:
	$CPUParticles2D.emitting = false
	$AnimatedSprite2D.play('wake_up')


func descent() -> void:
	descentStarted.emit()
	$StartSound.play()
	controlsActive = false
	$AnimatedSprite2D.play('spin_start')
	
	var currentFps: float = 8.0
	while currentFps < 16.0:
		await get_tree().create_timer(0.5).timeout
		currentFps += 2.0
		$AnimatedSprite2D.speed_scale = currentFps / 2.0
	
	$FireballEffect.visible = true
	await get_tree().create_timer(2.0).timeout
	
	$FireballSound.play()
	var tween: Tween = create_tween()
	tween.tween_property(self, "position:y", 700.0, 0.4).set_ease(Tween.EASE_IN)
	await tween.finished
	descentFinished.emit()


func menuControl() -> void:
	controlsActive = true
	$AnimatedSprite2D.play('idle')

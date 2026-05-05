extends Node2D

@export var flicker: bool = false

func _ready() -> void:
	randomize()
	if flicker:
		$FlickerTimer.start()


func switchOn() -> void:
	if $LampSprite/LampLight.visible:
		return
	$SwitchSound.play()
	$LampSprite/LampLight.visible = true


func _on_flicker_timer_timeout() -> void:
	if !$LampSprite/LampLight.visible:
		$FlickerTimer.start()
		return
	
	$FlickerSound.play()
	for i in randi_range(2,4):
		await get_tree().create_timer(randf_range(0.1, 0.3)).timeout
		$LampSprite/LampLight.visible = !$LampSprite/LampLight.visible
	
	$LampSprite/LampLight.visible = true
	$FlickerTimer.wait_time = randf_range(4.0,6.0)
	$FlickerTimer.start()

extends CanvasLayer

func _ready() -> void:
	Globals.connect('dialogueStarted', hideControls)
	Globals.connect('dialogueEnded', showControls)


func hideControls() -> void:
	$VirtualJoystick.visible = false
	$Buttons.visible = false
	$ButtonStart.visible = false


func showControls() -> void:
	await get_tree().create_timer(0.3).timeout
	$VirtualJoystick.visible = true
	$Buttons.visible = true
	$ButtonStart.visible = true

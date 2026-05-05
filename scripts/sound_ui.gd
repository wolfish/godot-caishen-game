extends Node2D

func _on_button_focus_entered() -> void:
	if Globals.controllerEnabled:
		$Focus.play()


func _on_button_mouse_entered() -> void:
	$Focus.play()


func _on_warning_displayed() -> void:
	$Warning.play()


func _on_action_confirmed() -> void:
	$Confirm.play()


func _on_action_cancelled() -> void:
	$Cancel.play()


func _on_button_click() -> void:
	$Enter.play()


func _on_switch_enabled() -> void:
	$SwitchOn.play()


func _on_switch_disabled() -> void:
	$SwitchOff.play()

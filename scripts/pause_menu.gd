extends CanvasLayer

var isSceneReady: bool = false
var menuDisabled: bool = false
var originalIcons: Dictionary = {}

const CONTROLLER_A_TEXTURE: Texture2D = preload("res://sprites/ui/controller/button_a_icon.png")


func _ready() -> void:
	setupControllerHints()
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	$ResetConfirmationBox.confirmationText = "Exit will NOT save your progress!\n\nAre you sure you want to abandon this game?"
	isSceneReady = true


func _input(event: InputEvent) -> void:
	if event.is_action_pressed('pause_menu') and !$OptionsMenu.visible and !menuDisabled:
		self.visible = !self.visible


func _on_visibility_changed() -> void:
	if self.visible:
		if isSceneReady:
			get_tree().paused = true
			Globals.PAUSED = true
			%ButtonContinue.grab_focus()
	else:
		if isSceneReady:
			Globals.PAUSED = false
			get_tree().paused = false
			if Globals.PLAYER_IN_DIALOGUE:
				for node in get_tree().get_nodes_in_group("dialogue_balloon"):
					node.regrabFocus()


func _on_button_continue_pressed() -> void:
	self.visible = false


func _on_button_restart_pressed() -> void:
	$ResetConfirmationBox.visible = true


func _on_reset_confirmation_box_rejected(_action: int) -> void:
	$ResetConfirmationBox.visible = false
	%ButtonContinue.grab_focus()


func _on_reset_confirmation_box_confirmed(_action: int) -> void:
	get_tree().paused = false
	Globals.PAUSED = false
	if is_instance_valid(Globals.CPU):
		Globals.CPU.inFight = false
		Globals.CPU.duringFight = false
	Globals.CPU = null
	Globals.playerInstance = null
	Globals.allowSkipIntro = true
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_button_options_pressed() -> void:
	$OptionsMenu.visible = true


func _on_options_menu_visibility_changed() -> void:
	if !$OptionsMenu.visible:
		%ButtonContinue.grab_focus()


func setupControllerHints() -> void:
	var buttons: Array[Button] = [
		%ButtonContinue,
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer/ButtonOptions,
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer/VBoxContainer/ButtonRestart,
	]
	for button: Button in buttons:
		addControllerHintToButton(button)


func addControllerHintToButton(button: Button) -> void:
	originalIcons[button] = button.icon
	button.focus_entered.connect(func(): _on_menu_button_focus_entered(button))
	button.focus_exited.connect(func(): _on_menu_button_focus_exited(button))


func _on_menu_button_focus_entered(button: Button) -> void:
	if Globals.controllerEnabled:
		button.icon = CONTROLLER_A_TEXTURE


func _on_menu_button_focus_exited(button: Button) -> void:
	button.icon = originalIcons[button]


func _on_controller_connection_changed(connected: bool) -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	if not focused is Button:
		return
	var button: Button = focused as Button
	if not originalIcons.has(button):
		return
	if connected:
		button.icon = CONTROLLER_A_TEXTURE
	else:
		button.icon = originalIcons[button]

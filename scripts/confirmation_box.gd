extends CanvasLayer

@export var confirmationText: String = ''
@export var confirmationAction: Globals.CONFIRM_ACTION

signal confirmed(action: Globals.CONFIRM_ACTION)
signal rejected(action: Globals.CONFIRM_ACTION)

const CONTROLLER_A_TEXTURE: Texture2D = preload("res://sprites/ui/controller/button_a_icon.png")

var originalIcons: Dictionary = {}


func _ready() -> void:
	setupControllerHints()
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)


func _on_visibility_changed() -> void:
	if self.visible:
		$SoundUI._on_warning_displayed()
		%LabelText.clear()
		%LabelText.append_text(confirmationText.replace("\\n", "\n"))
		get_viewport().gui_release_focus()
		call_deferred("deferredGrabConfirmFocus")


func deferredGrabConfirmFocus() -> void:
	if not visible:
		return
	%ButtonConfirm.grab_focus()


func _on_button_confirm_pressed() -> void:
	confirmed.emit(confirmationAction)


func _on_button_reject_pressed() -> void:
	rejected.emit(confirmationAction)


func setupControllerHints() -> void:
	var buttons: Array[Button] = [
		%ButtonConfirm,
		%ButtonReject,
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

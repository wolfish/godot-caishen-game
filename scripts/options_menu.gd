extends CanvasLayer

const CONTROLLER_A_TEXTURE: Texture2D = preload("res://sprites/ui/controller/button_a_icon.png")

var changesUnsaved: bool = false
var originalIcons: Dictionary = {}

var audioBus = {
	"master": AudioServer.get_bus_index("Master"),
	"music": AudioServer.get_bus_index("Music"),
	"effect": AudioServer.get_bus_index("Effect"),
	"speech": AudioServer.get_bus_index("Speech")
}

const configFilename: String = 'user://caishenGameSettings.cfg'
const configAudioSection: String = 'audio'
const configScreen: String = 'screen'

var masterLastVolume: float = -10.0
var musicLastVolume: float = -10.0
var effectLastVolume: float = -10.0
var speechLastVolume: float = -10.0
var fullscreenSwitch: bool = false
var config: ConfigFile

func _ready() -> void:
	setupControllerHints()
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	$ConfirmationBox.confirmationText = "You have unsaved changes - do you want to discard them?"
	config = ConfigFile.new()
	var loadError = config.load(configFilename)
	if loadError == OK:
		masterLastVolume = config.get_value(configAudioSection, 'masterVolume', -10.0)
		musicLastVolume = config.get_value(configAudioSection, 'musicVolume', -10.0)
		effectLastVolume = config.get_value(configAudioSection, 'effectVolume', -10.0)
		speechLastVolume = config.get_value(configAudioSection, 'speechVolume', -10.0)
		fullscreenSwitch = config.get_value(configScreen, 'fullscreen', false) if !Globals.screenController else true
	setLastAudioSettings()
	changesUnsaved = false
	
	if %FullscreenSwitch.button_pressed:
		%FullscreenOn.modulate = Color('00ff00')
	else:
		%FullscreenOff.modulate = Color('f33427')
	
	if OS.has_feature('web_android') or OS.has_feature('web_ios'):
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer7.visible = false


func _on_visibility_changed() -> void:
	if self.visible:
		%MasterVolumeSlider.value = AudioServer.get_bus_volume_db(audioBus["master"])
		%MusicVolumeSlider.value = AudioServer.get_bus_volume_db(audioBus["music"])
		%EffectVolumeSlider.value = AudioServer.get_bus_volume_db(audioBus["effect"])
		%SpeechVolumeSlider.value = AudioServer.get_bus_volume_db(audioBus["speech"])
		%FullscreenSwitch.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		changesUnsaved = false
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonSave.grab_focus()


func _on_master_volume_slider_value_changed(value: float) -> void:
	updateAudioOnSlide('master', value)


func _on_music_volume_slider_value_changed(value: float) -> void:
	updateAudioOnSlide('music', value)


func _on_effect_volume_slider_value_changed(value: float) -> void:
	updateAudioOnSlide('effect', value)


func _on_speech_volume_slider_value_changed(value: float) -> void:
	updateAudioOnSlide('speech', value)


func updateAudioOnSlide(bus: String, value: float) -> void:
	if value == -40:
		AudioServer.set_bus_mute(audioBus[bus], true)
		$SoundUI._on_switch_disabled()
	else:
		AudioServer.set_bus_mute(audioBus[bus], false)
	AudioServer.set_bus_volume_db(audioBus[bus], value)
	if !changesUnsaved: changesUnsaved = true


func _on_button_cancel_pressed() -> void:
	if !changesUnsaved:
		self.visible = false
	else:
		$ConfirmationBox.visible = true


func _on_button_save_pressed() -> void:
	config = ConfigFile.new()
	config.set_value(configAudioSection, 'masterVolume', %MasterVolumeSlider.value)
	config.set_value(configAudioSection, 'musicVolume', %MusicVolumeSlider.value)
	config.set_value(configAudioSection, 'effectVolume', %EffectVolumeSlider.value)
	config.set_value(configAudioSection, 'speechVolume', %SpeechVolumeSlider.value)
	config.set_value(configScreen, 'fullscreen', %FullscreenSwitch.button_pressed)
	config.save(configFilename)
	masterLastVolume = %MasterVolumeSlider.value
	musicLastVolume = %MusicVolumeSlider.value
	effectLastVolume = %EffectVolumeSlider.value
	speechLastVolume = %SpeechVolumeSlider.value
	fullscreenSwitch = %FullscreenSwitch.button_pressed
	
	if !OS.has_feature('web_android') and !OS.has_feature('web_ios'):
		if fullscreenSwitch: #or Globals.screenController:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	self.visible = false


func _on_confirmation_box_rejected(_action: int) -> void:
	$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonCancel.grab_focus()
	$ConfirmationBox.visible = false


func setLastAudioSettings() -> void:
	AudioServer.set_bus_volume_db(audioBus['master'], masterLastVolume)
	AudioServer.set_bus_volume_db(audioBus['music'], musicLastVolume)
	AudioServer.set_bus_volume_db(audioBus['effect'], effectLastVolume)
	AudioServer.set_bus_volume_db(audioBus['speech'], speechLastVolume)
	if !OS.has_feature('web_android') and !OS.has_feature('web_ios'):
		if fullscreenSwitch: # or Globals.screenController:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _on_confirmation_box_confirmed(_action: int) -> void:
	setLastAudioSettings()
	$ConfirmationBox.visible = false
	self.visible = false


func _on_fullscreen_switch_pressed() -> void:
	if !changesUnsaved: changesUnsaved = true


func _on_fullscreen_switch_toggled(toggled_on: bool) -> void:
	if !changesUnsaved: changesUnsaved = true
	if toggled_on:
		$SoundUI._on_switch_enabled()
		%FullscreenSwitch.modulate = Color('00ff00')
		%FullscreenOn.modulate = Color('00ff00')
		%FullscreenOff.modulate = Color('ffffff')
	else:
		$SoundUI._on_switch_disabled()
		%FullscreenSwitch.modulate = Color('f33427')
		%FullscreenOn.modulate = Color('ffffff')
		%FullscreenOff.modulate = Color('f33427')


func _on_fullscreen_off_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		%FullscreenSwitch.button_pressed = false


func _on_fullscreenon_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		%FullscreenSwitch.button_pressed = true


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_right") and $PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonSave.has_focus():
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonCancel.grab_focus()
	if event.is_action_pressed("ui_focus_left") and $PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonCancel.has_focus():
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonSave.grab_focus()


func setupControllerHints() -> void:
	var buttons: Array[Button] = [
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonSave,
		$PanelContainer/HBoxContainer/VBoxContainer/HBoxContainer5/ButtonCancel,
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

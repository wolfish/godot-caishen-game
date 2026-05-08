extends Node2D

const CONFIG_FILENAME: String = 'user://caishenGameSettings.cfg'
const CONFIG_GAMEPLAY_SECTION: String = 'gameplay'

const FIREWORKS_SOUNDS: Array[AudioStream] = [
	preload("res://sound/effect/ui/intro/fw_01.ogg"),
	preload("res://sound/effect/ui/intro/fw_02.ogg"),
	preload("res://sound/effect/ui/intro/fw_03.ogg"),
	preload("res://sound/effect/ui/intro/fw_04.ogg"),
	preload("res://sound/effect/ui/intro/fw_05.ogg"),
	preload("res://sound/effect/ui/intro/fw_06.ogg"),
]

func _ready() -> void:
	setupControllerHints()
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	_on_controller_connection_changed(Globals.controllerEnabled)
	%NewGameButton.grab_focus()
	Globals.restartGame()
	$PauseMenu.menuDisabled = true
	$CloudSpawner/CloudSpawnTimer.start()
	var config: ConfigFile = ConfigFile.new()
	if config.load(CONFIG_FILENAME) == OK:
		Globals.allowSkipIntro = Globals.allowSkipIntro or config.get_value(CONFIG_GAMEPLAY_SECTION, 'allowSkipIntro', false)
	$MenuMusic.play()


func startFireworks() -> void:
	$FireworksEffect.stream = FIREWORKS_SOUNDS[randi() % FIREWORKS_SOUNDS.size()]
	$FireworksEffect.play()
	$FireworksTimer.start(randf_range(0.3, 2.0))


func _on_fireworks_timer_timeout() -> void:
	startFireworks()


func _on_exit_button_pressed() -> void:
	if OS.has_feature('web'):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		$WebExit.visible = true
		return
	get_tree().quit()


func _on_options_button_pressed() -> void:
	$OptionsMenu.visible = true


func _on_credits_button_pressed() -> void:
	if !$Credits.visible:
		$Credits.visible = true


func _on_achievments_button_pressed() -> void:
	if !$Achievements.visible:
		$Achievements.visible = true


func _on_new_game_button_pressed() -> void:
	if Globals.allowSkipIntro:
		$SkipIntro.visible = true
		$SoundUI._on_warning_displayed()
		return
	
	var config: ConfigFile = ConfigFile.new()
	config.load(CONFIG_FILENAME)
	config.set_value(CONFIG_GAMEPLAY_SECTION, 'allowSkipIntro', true)
	config.save(CONFIG_FILENAME)
	
	$SoundUI._on_action_confirmed()
	$GameLogo/AnimationPlayer.play('hide_part')
	$IntroAnimation.play('start_intro')


func _on_intro_finish_animation_finished(_anim_name: StringName) -> void:
	get_tree().change_scene_to_file("res://scenes/main_game.tscn")


func _on_player_menu_descent_finished() -> void:
	$IntroFinishAnimation.play('finish_intro')


func _on_player_menu_descent_started() -> void:
	var mobileController: CanvasLayer = self.get_node_or_null('MobileController')
	if mobileController != null:
		mobileController.visible = false
	$IntroAnimation.play('end_intro')


func _on_skip_intro_confirmed(_action: int) -> void:
	$SkipIntro.visible = false
	$IntroFinishAnimation.play('finish_intro')


func _on_skip_intro_rejected(_action: int) -> void:
	$SkipIntro.visible = false
	$GameLogo/AnimationPlayer.play('hide_part')
	$IntroAnimation.play('start_intro')


func _on_intro_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'start_intro':
		$PauseMenu.menuDisabled = false
		if Globals.screenController:
			self.add_child(Globals.mobileController.instantiate())


func _on_options_menu_visibility_changed() -> void:
	if !$OptionsMenu.visible:
		%OptionsButton.grab_focus()


func _on_credits_visibility_changed() -> void:
	if !$Credits.visible:
		%CreditsButton.grab_focus()


func _on_achievements_visibility_changed() -> void:
	if !$Achievements.visible:
		%AchievmentsButton.grab_focus()


func setupControllerHints() -> void:
	var buttons: Array[Button] = [
		%NewGameButton,
		%AchievmentsButton,
		%OptionsButton,
		%CreditsButton,
		%ExitButton
	]
	for button: Button in buttons:
		addControllerHintToButton(button)


func addControllerHintToButton(button: Button) -> void:
	var icon: TextureRect = $ControllerHintIcon.duplicate()
	button.add_child(icon)
	button.focus_entered.connect(func(): _on_menu_button_focus_entered(icon))
	button.focus_exited.connect(func(): icon.visible = false)


func _on_menu_button_focus_entered(icon: TextureRect) -> void:
	icon.visible = Globals.controllerEnabled


func _on_controller_connection_changed(connected: bool) -> void:
	$Controls/KeyW.visible = !connected
	$Controls/KeyS.visible = !connected
	$Controls/KeyD.visible = !connected
	$Controls/KeyA.visible = !connected
	$Controls/KeySpace.visible = !connected
	$Controls/KeyEsc.visible = !connected
	$Controls/KeyF1.visible = !connected
	$Controls/KeyEscController.visible = connected
	$Controls/KeyMoveDpad.visible = connected
	$Controls/KeyMoveStick.visible = connected
	$Controls/KeyAController.visible = connected
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == null:
		return
	var hint: Node = focused.get_node_or_null("ControllerHint")
	if hint == null:
		return
	hint.visible = connected


func _on_web_exit_confirmed(action: int) -> void:
	$WebExit.visible = false

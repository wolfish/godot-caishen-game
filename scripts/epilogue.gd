extends Node2D

const CONTROLLER_A_TEXTURE: Texture2D = preload("res://sprites/ui/controller/button_a.png")
const CONTROLLER_ICON_SIZE: int = 36

var cameraDetached: bool = false


func _ready() -> void:
	setupControllerHints()
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	_on_controller_connection_changed(Globals.controllerEnabled)
	$PauseMenu.visibility_changed.connect(_on_pause_menu_visibility_changed)
	$Credits.visibility_changed.connect(_on_credits_visibility_changed)
	$WorldMap/MapMusic.stop()
	$WorldMap/EpilogueSky/CloudSpawner/CloudSpawnTimer.start()
	$PlayerMenu/FireballEffect.rotation_degrees = 270.0
	$PlayerMenu/FireballEffect.position = Vector2(-20, 42)
	$PlayerMenu/CPUParticles2D.emitting = false
	$PlayerMenu/AnimatedSprite2D.animation = 'idle'
	$PlayerMenu/CollisionShape2D.disabled = true
	$PlayerMenu.position = $WorldMap/HouseExitMarker.position
	$TransitionAnimation.play('reveal')


func _process(_delta: float) -> void:
	if not cameraDetached and $PlayerMenu.position.y <= -1200.0:
		cameraDetached = true
		var camera: Camera2D = $PlayerMenu/Camera2D
		var screenCenter: Vector2 = camera.get_screen_center_position()
		camera.top_level = true
		camera.position_smoothing_enabled = false
		camera.drag_vertical_enabled = false
		camera.global_position = screenCenter
		camera.reset_smoothing()
		ascendFinished()


func ascendFinished() -> void:
	$EpilogueImage.visible = true
	$EpilogueImage.startEpilogueImage()


func setupControllerHints() -> void:
	var buttons: Array[Button] = [
		$EpilogueScreen/ButtonCredits,
		$EpilogueScreen/ButtonExit,
	]
	for button: Button in buttons:
		addControllerHintToButton(button)


func addControllerHintToButton(button: Button) -> void:
	var icon: TextureRect = TextureRect.new()
	icon.name = "ControllerHint"
	icon.texture = CONTROLLER_A_TEXTURE
	icon.anchor_left = 1.0
	icon.anchor_top = 0.5
	icon.anchor_right = 1.0
	icon.anchor_bottom = 0.5
	icon.offset_left = -(CONTROLLER_ICON_SIZE + 8)
	icon.offset_top = -(CONTROLLER_ICON_SIZE / 2.0)
	icon.offset_right = -8
	icon.offset_bottom = CONTROLLER_ICON_SIZE / 2.0
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.visible = false
	button.add_child(icon)
	button.focus_entered.connect(func(): _on_menu_button_focus_entered(icon))
	button.focus_exited.connect(func(): icon.visible = false)


func _on_menu_button_focus_entered(icon: TextureRect) -> void:
	icon.visible = Globals.controllerEnabled


func _on_controller_connection_changed(connected: bool) -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused == null:
		return
	var hint: Node = focused.get_node_or_null("ControllerHint")
	if hint == null:
		return
	hint.visible = connected


func _on_epilogue_image_ended() -> void:
	$EpilogueScreen/EpilogueScreenAnimation.play('show_epilogue_screen')
	$EpilogueScreen/ButtonCredits.grab_focus()


func _on_button_exit_pressed() -> void:
	$EpilogueScreen/EpilogueScreenAnimation.play('exit_to_menu')


func _on_button_credits_pressed() -> void:
	$Credits.visible = true


func _on_credits_visibility_changed() -> void:
	if not $Credits.visible:
		$EpilogueScreen/ButtonCredits.grab_focus()


func _on_pause_menu_visibility_changed() -> void:
	if not $PauseMenu.visible:
		$EpilogueScreen/ButtonCredits.grab_focus()


func _on_epilogue_screen_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'exit_to_menu':
		Globals.allowSkipIntro = true
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _on_transition_animation_finished(_anim_name: StringName) -> void:
	$PlayerMenu/AnimatedSprite2D.animation = 'spin_start'
	$PlayerMenu/StartSound.play()
	
	var currentFPS: float = 8.0
	while currentFPS < 16.0:
		await get_tree().create_timer(0.5).timeout
		currentFPS += 2.0
		$PlayerMenu/AnimatedSprite2D.speed_scale = currentFPS / 2.0
	
	var camera: Camera2D = $PlayerMenu/Camera2D
	camera.zoom = Vector2(4.0, 4.0)
	$PlayerMenu/FireballSound.play()
	$PlayerMenu/FireballEffect.visible = true
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property($PlayerMenu, "position:y", -1500.0, 4.0).set_ease(Tween.EASE_IN)
	tween.tween_property(camera, "zoom", Vector2(1.0, 1.0), 4.0).set_ease(Tween.EASE_IN)
	await tween.finished
	$MenuMusic.play()

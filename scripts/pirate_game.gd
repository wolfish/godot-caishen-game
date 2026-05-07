extends Node2D

const cameraLimitLeft: int = 10
const cameraLimitRight: int = 1140
const swayAngleAmplitude: float = 1.5
const swayZoomAmplitude: float = 0.02
const swayFrequency: float = 0.2
const timerStringStartPositive: String = '[color=forest_green]'
const timerStringStartNormal: String = '[color=white]'
const timerStringEnd: String = '[/color]'
const burnField = preload("res://scenes/burn_field.tscn")

var swayTime: float = 0.0
var baseZoom: Vector2 = Vector2.ZERO
var camera: Camera2D
var gameMin: int = 0
var gameSec: int = 0
var gameMilisec: int = 0
var controlsShown: bool = false
var elapsed: float = 0.0
var timerRunning: bool = false


func _ready() -> void:
	if Globals.screenController:
		$PlayerPirate.add_child(Globals.mobileController.instantiate())
	resetGameTime()
	$PlayerPirate/LoadingText.position.x = -100
	disableLadder()
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	_on_controller_connection_changed(Globals.controllerEnabled)
	Globals.enteredShip = true
	Globals.pirateFlagHang.connect(_on_pirate_flag_hang)
	Globals.cannonHitPlayer.connect(_on_cannon_hit)
	Globals.pirateStart.connect(_on_pirate_start)
	Globals.pirateLost.connect(_on_pirate_lost)
	Globals.pirateZoomOnLadder.connect(zoomOnLadder)
	Globals.pirateZoomOnPlayer.connect(zoomOnPlayer)
	Globals.pirateDisableLadder.connect(disableLadder)
	Globals.speakerInstance = $NPCPirate
	$PlayerPirate/TransitionAnimation.play('trans_out')
	$PlayerPirate/PlayerCamera.limit_left = cameraLimitLeft
	$PlayerPirate/PlayerCamera.limit_right = cameraLimitRight
	baseZoom = $PlayerPirate/PlayerCamera.zoom
	$NPCPirate/NPCCollission.disabled = true
	camera = $PlayerPirate/PlayerCamera
	if Globals.pirateDuringGame:
		$PirateFlag.queue_free()


func _process(delta: float) -> void:
	if timerRunning:
		elapsed += delta
		updateHUD()
	
	if not Globals.pirateSway:
		camera.ignore_rotation = true
		camera.rotation = 0.0
		camera.zoom = baseZoom
		swayTime = 0.0
		return
	
	camera.ignore_rotation = false
	swayTime += delta
	
	var swayPhase: float = swayTime * swayFrequency * TAU
	var zoomVariation: float = sin(swayPhase * 0.7 + 1.2) * swayZoomAmplitude
	
	camera.rotation = deg_to_rad((sin(swayPhase) * swayAngleAmplitude) + (sin(swayPhase * 0.2) * swayAngleAmplitude * 0.2))
	camera.zoom = baseZoom + Vector2(zoomVariation, zoomVariation)


func _on_exit_prompt_enter_action(_ID: int) -> void:
	$PlayerPirate/ExitPrompt.visible = false
	$PlayerPirate/TransitionAnimation.play("trans_in")
	Globals.PLAYER_IN_DIALOGUE = true


func _on_player_map_transition_finished(anim_name: StringName) -> void:
	if anim_name == 'trans_out':
		Globals.PLAYER_IN_DIALOGUE = false
		return
	if anim_name == 'trans_in':
		get_tree().change_scene_to_file("res://scenes/main_game.tscn")


func _on_pirate_flag_hang() -> void:
	Globals.pirateDuringGame = false
	timerRunning = false
	$PlayerPirate/PirateHUD/HUDAnimation.play('pulse')
	$GameMusic.stop()
	if gameMin == 0 and (gameSec < 30 or (gameSec == 30 and gameMilisec == 0)):
		Globals.grantAchievement(Globals.ACHIEVEMENTS.PIRATE_MASTER)
	$PlayerPirate.jumpBlock = true
	$PirateMap/PirateFlag.visible = true
	$GeneralWin.play()
	$PlayerPirate.showNotify('[rainbow]FLAG RAISED![/rainbow]', 1, true)
	await get_tree().create_timer(0.5).timeout
	$PlayerPirate.jumpBlock = false
	await get_tree().create_timer(2).timeout
	$PirateMusic.play()


func _on_cannon_hit() -> void:
	timerRunning = false
	Globals.PLAYER_PARALYSED = true
	$PlayerPirate/PlayerHit.play()
	var burnFieldInstance = burnField.instantiate()
	burnFieldInstance.position = $PlayerPirate.position
	add_child(burnFieldInstance)
	await get_tree().create_timer(0.5, true, true).timeout
	$PlayerPirate.position = $PirateMap/RestartMarker.position
	burnFieldInstance.position = $PlayerPirate.position
	await get_tree().create_timer(0.5, true, true).timeout
	Globals.PLAYER_PARALYSED = false
	resetGameTime()
	if Globals.pirateDuringGame:
		timerRunning = true


func resetGameTime() -> void:
	elapsed = 0.0
	gameMilisec = 0
	gameSec = 0
	gameMin = 0


func updateHUD() -> void:
	var totalCentisec: int = int(elapsed * 100)
	gameMin = totalCentisec / 6000
	gameSec = (totalCentisec / 100) % 60
	gameMilisec = totalCentisec % 100
	
	var strColor: String = timerStringStartPositive if gameSec < 30 and gameMin == 0 else timerStringStartNormal
	
	$PlayerPirate/PirateHUD/GameTimeMin.clear()
	$PlayerPirate/PirateHUD/GameTimeMin.append_text(strColor + '0' + (str(gameMin) if gameMin < 10 else str(gameMin)) + timerStringEnd)
	$PlayerPirate/PirateHUD/GameTimeSep1.clear()
	$PlayerPirate/PirateHUD/GameTimeSep1.append_text(strColor + ':' + timerStringEnd)
	$PlayerPirate/PirateHUD/GameTimeSec.clear()
	$PlayerPirate/PirateHUD/GameTimeSec.append_text(strColor + ('0' + str(gameSec) if gameSec < 10 else str(gameSec)) + timerStringEnd)
	$PlayerPirate/PirateHUD/GameTimeSep2.clear()
	$PlayerPirate/PirateHUD/GameTimeSep2.append_text(strColor + ':' + timerStringEnd)
	$PlayerPirate/PirateHUD/GameTimeMilisec.clear()
	$PlayerPirate/PirateHUD/GameTimeMilisec.append_text(strColor + ('0' + str(gameMilisec) if gameMilisec < 10 else str(gameMilisec)) + timerStringEnd)


func _on_game_timer_timeout() -> void:
	pass


func _on_pirate_lost() -> void:
	$PirateMusic.play()
	$GameMusic.stop()
	timerRunning = false
	$PlayerPirate/PirateHUD.visible = false
	$PlayerPirate.showNotify('[color=red]FAILED[/color]', 1, true)
	$NPCPirate.NPCDialoguePart = 'flagFailed'


func _on_pirate_start() -> void:
	$PirateMusic.stop()
	$GameMusic.play()
	timerRunning = true
	Globals.pirateDuringGame = true
	$ExitDoor/DoorActionArea.monitoring = false


func enableLadder() -> void:
	$PirateMap/Main/Ladder.visible = true
	$PirateMap/Main/Ladder.ladderDisabled = false


func disableLadder() -> void:
	$ExitDoor/DoorActionArea.monitoring = true
	$PirateMap/Main/Ladder.visible = false
	$PirateMap/Main/Ladder.ladderDisabled = true


func zoomOnLadder() -> void:
	enableLadder()
	camera.global_position = $PirateMap/Main/Ladder.global_position


func zoomOnPlayer() -> void:
	camera.global_position = $PlayerPirate.global_position


func _on_controls_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'fade_in':
		$PlayerPirate/PirateControls/ControlsAnimation.play('pulse')
	if anim_name == 'pulse':
		$PlayerPirate/PirateControls/ControlsAnimation.play('fade_out')


func _on_controls_info_area_body_entered(body: Node2D) -> void:
	if body == $PlayerPirate and not controlsShown:
		$PlayerPirate/PirateControls/ControlsAnimation.play('fade_in')
		controlsShown = true


func _on_controller_connection_changed(toggled: bool) -> void:
	$PlayerPirate/PirateControls/Controls/Controller.visible = toggled
	$PlayerPirate/PirateControls/Controls/Keyboard.visible = not toggled

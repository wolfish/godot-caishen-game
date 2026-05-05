extends Node2D

const lockedDoorDialogue = preload('res://dialogue/closedDoor.dialogue')
const goldDialogue = preload('res://dialogue/mayor.dialogue')
const epilogueDialogue = preload('res://dialogue/epilogue.dialogue')

var originalEpilogueCameraOffset: Vector2
var isShaking: bool = false
var shakeMagnitude: float = 0.0
var shakeTimeRemaining: float = 0.0
var mobileController: CanvasLayer


func _ready() -> void:
	if Globals.screenController:
		mobileController = Globals.mobileController.instantiate()
		$PlayerMap.add_child(mobileController)
	$CPUBoss.shutdownSceneCheck = false
	$CPUBoss/MovableNode/DialogueArea/CollisionShape2D.queue_free()
	$CPUBoss/MovableNode/DialogueArea/EpilogueCollision.disabled = false
	Globals.epilogueEnd.connect(_on_end_epilogue)
	Globals.shakeEpilogueCamera.connect(_on_shake_epilogue_camera)
	$NPCExchanger.NPCReachedTarget.connect(_on_mayor_gold_pickup)
	Globals.changeArea(Globals.MAP_AREA.HOUSE)
	$PlayerMap.visible = true
	$PlayerMap/DoorAction.visible = false
	$PlayerMap/TransitionRect.material.set_shader_parameter("progress", 1.0)
	$PlayerMap/TransitionAnimation.play("trans_out")
	Globals.endDialogue()
	if Globals.cpuKilled or Globals.cpuSpared:
		$DoorExit/DoorActionArea.monitoring = false
	else:
		$NPCExchanger.enableNPC()


func beginEpilogue() -> void:
	if mobileController != null:
		mobileController.hideControls()
	$DoorLivingroom/DoorPlayer.play()
	Globals.endingNPC = {
		'mayor': $NPCExchanger,
		'parish': $NPCParish,
		'orchard': $NPCOrchard,
		'woodsman': $NPCWoodsman,
		'pirate': $NPCPirate
	}
	$GoldArea.monitoring = false
	$PlayerMap.moveToMarker($PlayerEpilogueMarker)
	$NPCExchanger.NPCSprite = 'mayor_side'
	$NPCExchanger.NPCWalkAnimation = 'mayor_walk'
	$NPCExchanger.position = $MayorEpilogueMarker.position
	$NPCExchanger.disableNPC()
	$NPCExchanger.NPCDialogue = 'epilogue'
	$NPCParish.visible = true
	$NPCParish.flipSprite()
	$NPCWoodsman.visible = true
	$NPCOrchard.visible = true
	$NPCPirate.visible = true
	$PlayerMap/PlayerCamera.enabled = false
	$EpilogueCamera.reset_physics_interpolation()
	$EpilogueCamera.enabled = true
	while Globals.playerInstance.isMovingToMarker:
		await get_tree().process_frame
	Globals.PLAYER_IN_DIALOGUE = true
	DialogueManager.show_dialogue_balloon(epilogueDialogue, 'start')


func endEpilogue() -> void:
	Globals.PLAYER_IN_DIALOGUE = false
	$NPCParish.enableNPC()
	$NPCWoodsman.enableNPC()
	$NPCOrchard.enableNPC()
	$NPCPirate.enableNPC()
	$EpilogueCamera.enabled = false
	$PlayerMap/PlayerCamera.reset_physics_interpolation()
	$PlayerMap/PlayerCamera.enabled = true


func _on_door_action_enter_action(ID: int) -> void:
	$PlayerMap/DoorAction.visible = false
	match ID:
		Globals.DOORID.LIVINGROOM_ENTER:
			$PlayerMap.position = $LivingroomEnterMarker.position
			if (Globals.cpuKilled or Globals.cpuSpared) and !Globals.gameFinished:
				beginEpilogue()
		Globals.DOORID.LIVINGROOM_EXIT:
			$PlayerMap.position = $LivingroomExitMarker.position
		Globals.DOORID.BEDROOM_ENTER:
			Globals.PLAYER_IN_DIALOGUE = true
			DialogueManager.show_dialogue_balloon(lockedDoorDialogue, "bedroom")
		Globals.DOORID.UPSTAIRS_ENTER:
			Globals.PLAYER_IN_DIALOGUE = true
			DialogueManager.show_dialogue_balloon(lockedDoorDialogue, "upstairs")
		Globals.DOORID.HOUSE_EXIT:
			$PlayerMap/TransitionAnimation.play("trans_in")
			Globals.PLAYER_IN_DIALOGUE = true


func _on_player_map_transition_finished(anim_name: StringName) -> void:
	if anim_name == "trans_in":
		if Globals.gameFinished:
			get_tree().change_scene_to_file("res://scenes/epilogue.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/main_game.tscn")


func _on_exchange_window_visibility_changed() -> void:
	$PlayerMap/ActionPrompt.visible = !$PlayerMap/ExchangeWindowLayer/ExchangeWindow.visible


func openChest() -> void:
	$EnvironmentChestClosed.visible = false
	$EnvironmentChestClosed.process_mode = Node.PROCESS_MODE_DISABLED
	$EnvironmentChestOpen.visible = true
	$EnvironmentChestOpen.process_mode = Node.PROCESS_MODE_INHERIT
	$EnvironmentChestOpen/EnvironmentPlayer.play()


func _on_prompt_interact_action(ID: int) -> void:
	if ID == Globals.ENVIRONMENT_TYPE.CHEST_CLOSED:
		openChest()


func _on_gold_area_body_entered(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap.moveToMarker($GoldMarker)
		Globals.PLAYER_IN_DIALOGUE = true
		Globals.speakerInstance = $NPCExchanger
		DialogueManager.show_dialogue_balloon(goldDialogue, 'gold')


func _on_mayor_gold_pickup(marker: Marker2D) -> void:
	if marker.name == 'GoldEpilogueMarker':
		$WoodenHouseInterior.hideGold()
		$GoldPickupSound.play()
		await get_tree().create_timer(0.5).timeout
		$NPCExchanger.moveToMarker($MayorEpilogueMarker)
		DialogueManager.show_dialogue_balloon(epilogueDialogue, 'epilogueGoldPick')
	if marker.name == 'LivingroomExitMarker':
		$DoorClosedEpilogue.play()
		$NPCExchanger.disableNPC()
		$NPCExchanger.visible = false
		DialogueManager.show_dialogue_balloon(epilogueDialogue, 'epilogueEnding')


func _on_end_epilogue() -> void:
	if mobileController != null:
		mobileController.hideControls()
	$EpilogueCamera.enabled = false
	$NPCParish/NPCSprite.animation = 'master'
	$NPCParish.NPCSprite = 'master'
	$PlayerMap/PlayerCamera.position = Vector2.ZERO
	$PlayerMap/PlayerCamera.reset_smoothing()
	$PlayerMap/PlayerCamera.reset_physics_interpolation()
	$PlayerMap/PlayerCamera.enabled = true
	$NPCParish.enableNPC()
	$NPCWoodsman.enableNPC()
	$NPCOrchard.enableNPC()
	$NPCPirate.enableNPC()
	$DoorExit/DoorActionArea.monitoring = true
	Globals.gameFinished = true


func _process(delta: float) -> void:
	if isShaking:
		shakeTimeRemaining -= delta
	
		if shakeTimeRemaining <= 0:
			isShaking = false
			$EpilogueCamera.offset = originalEpilogueCameraOffset
		else:
			applyEpilogueShake(shakeMagnitude)


func _on_shake_epilogue_camera(magnitude: float, speed: float) -> void:
	if isShaking:
		return
	
	isShaking = true
	shakeMagnitude = magnitude
	shakeTimeRemaining = speed
	originalEpilogueCameraOffset = $EpilogueCamera.offset
	applyEpilogueShake(magnitude)


func applyEpilogueShake(magnitude: float) -> void:
	if !isShaking:
		return
	
	var shakeOffset: Vector2 = Vector2(
		randf_range(-magnitude, magnitude),
		randf_range(-magnitude, magnitude)
	)
	$EpilogueCamera.offset = originalEpilogueCameraOffset + shakeOffset


func _on_cpu_boss_drop_finished() -> void:
	Globals.CPU.groundHitSound(true)
	$SplashEffect.play()
	$NPCExchanger.visible = false
	$NPCExchanger.disableNPC()
	Globals.shakeEpilogueCamera.emit(2,1)
	await get_tree().create_timer(1.0).timeout
	DialogueManager.show_dialogue_balloon(epilogueDialogue, 'epilogueDrop')

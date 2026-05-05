extends Node2D

var currentDoor: Globals.DOORID
var duringWarthogDying: bool = false
var shipEntered: bool = false
var burnField = preload("res://scenes/burn_field.tscn")

func _ready() -> void:
	if Globals.screenController:
		$PlayerMap.add_child(Globals.mobileController.instantiate())
	Globals.loadAchievements()
	Globals.warthogInstance = $Forest/FaunaNPC
	Globals.orchardActionStarted.connect(_on_orchard_start)
	Globals.orchardFailedTrees.connect(_on_orchard_failed)
	Globals.orchardTimeEnded.connect(_on_orchard_ended)
	Globals.trashFinished.connect(_on_trash_finished)
	Globals.chestOpen.connect(_on_chest_open)
	if Globals.pirateFlagDone:
		$PirateShip/ShipSprite/ShipFlagSprite.visible = true
	if Globals.pirateFlagDone or Globals.pirateFailed:
		$ShipEnter.queue_free()
	if ((Globals.cpuKilled or Globals.cpuSpared) and !Globals.orchardSaved):
		Globals.orchardFailed = true
	if Globals.orchardSaved or Globals.orchardFailed:
		for i in range(21):
			$Orchard/NavigationRegion2D.get_node('Starling' + str(i+1)).queue_free()
	if Globals.orchardFailed:
		for i in range(8):
			var tree: OrchardTree = $Orchard.get_node('OrchardTree' + str(i+1))
			tree.health = 0
			tree.setTreeTexture()
	if Globals.enteredShip:
		Globals.enteredShip = false
		$PlayerMap.position = $ShipExit.position
		$PlayerMap/PlayerCamera.reset_smoothing()
		$PlayerMap/ActionPrompt.suppressActions = true
		$PlayerMap/TransitionAnimation.play("trans_out")
		$WorldMap/MapMusic.play()
		return
	if Globals.cpuKilled or Globals.cpuSpared:
		_on_chest_open()
		$CaveBlockade.enabled = true
		$BossDoor.queue_free()
		$NPCHatman.queue_free()
		$Orchard/NPCOrchard.queue_free()
	if Globals.caveExit:
		$PlayerMap/ColdBreathTimer.start()
		Globals.caveExit = false
		$CaveInSound.play()
		$PlayerMap.shakeGround(2,1.5)
		$WorldMap/SnowAnimation.play('snow_fade_in')
		$PlayerMap/DoorActionPrompt.visible = false
		$WorldMap/MapMusic.stop()
		Globals.changeArea(Globals.MAP_AREA.NORTH)
		$WorldMap.changeMusic($WorldMap.musicSnow)
		$PlayerMap.position = $CaveExitMarker.position
		$PlayerMap/PlayerCamera.reset_physics_interpolation()
		$PlayerMap/PlayerCamera.reset_smoothing()
		$PlayerMap/ActionPrompt.suppressActions = true
		$PlayerMap/TransitionAnimation.play("trans_out")
		return
	if Globals.enteredHouse:
		$PlayerMap.position = $WorldMap/HouseExitMarker.position
		$PlayerMap/ActionPrompt.suppressActions = true
		$PlayerMap/TransitionAnimation.play("trans_out")
		$WorldMap/MapMusic.play()
	if Globals.introStart:
		$PlayerMap/TransitionAnimation.play("RESET")
		Globals.PLAYER_IN_DIALOGUE = true
		Globals.grantAchievement(Globals.ACHIEVEMENTS.GAME_STARTED)
		Globals.restartDialogueTopic()
		CpuData.loadAllAsciiFiles()
		$WorldMap/MapMusic.stop()
		$WorldMap/SnowAnimation.play('RESET')
		Globals.introStart = false
		var burnFieldInstance = burnField.instantiate()
		burnFieldInstance.position = $PlayerMap.position
		add_child(burnFieldInstance)
		$PlayerMap.shakeGround(2,1)
		burnFieldInstance.burnDone.connect(func():
			$WorldMap/MapMusic.play()
			$NPCMaster.startDialogue(Globals.NPCID.MASTER)
		)


func _on_action_prompt_enter_action(ID: Globals.DOORID) -> void:
	currentDoor = ID
	if ID == Globals.DOORID.HOUSE_ENTER:
		if Globals.cpuSpared or Globals.cpuKilled:
			Globals.PLAYER_IN_DIALOGUE = true
			$EpilogueConfirmation.visible = true
			return
		Globals.enteredHouse = true
		$PlayerMap/DoorActionPrompt.visible = false
		$PlayerMap/TransitionAnimation.play("trans_in")
		Globals.PLAYER_IN_DIALOGUE = true
	elif ID == Globals.DOORID.BOSS_ENTER:
		$CaveEntryConfirmation.visible = true
		Globals.PLAYER_IN_DIALOGUE = true
	elif ID == Globals.DOORID.PIRATE_ENTER:
		shipEntered = true
		Globals.PLAYER_IN_DIALOGUE = true
		$PlayerMap/DoorActionPrompt.visible = false
		$PlayerMap/TransitionAnimation.play("trans_in")


func _on_player_map_transition_finished(anim_name: StringName) -> void:
	if anim_name == "trans_in":
		if currentDoor == Globals.DOORID.HOUSE_ENTER:
			get_tree().change_scene_to_file("res://scenes/wooden_house.tscn")
		elif currentDoor == Globals.DOORID.BOSS_ENTER:
			get_tree().change_scene_to_file("res://scenes/boss_cave.tscn")
		elif currentDoor == Globals.DOORID.PIRATE_ENTER:
			get_tree().change_scene_to_file("res://scenes/pirate/pirate_game.tscn")
	elif anim_name == "trans_out":
		$PlayerMap/ActionPrompt.suppressActions = false
		Globals.endDialogue()


func _on_cave_entry_confirmation_rejected(_action: int) -> void:
	Globals.PLAYER_IN_DIALOGUE = false
	$CaveEntryConfirmation.visible = false


func _on_cave_entry_confirmation_confirmed(_action: int) -> void:
	$PlayerMap/DoorActionPrompt.visible = false
	$CaveEntryConfirmation.visible = false
	$PlayerMap/TransitionAnimation.play("trans_in")


func _on_honk_action_prompt() -> void:
	$PlayerMap/HonkActionPrompt.hideAction()


func _on_orchard_start() -> void:
	$PlayerMap.SPEED = 120.0
	$PlayerMap/HonkActionPrompt.showAction()
	$WorldMap/MapMusic.stop()
	$Orchard/OrchardMusic.play()
	$Orchard/OrchardBlockade.enabled = true
	$PlayerMap/ActionPrompt._on_npc_action_area_exit()
	$Orchard/NPCOrchard._on_npc_dialogue_area_body_exited($PlayerMap)
	$PlayerMap/OrchardHUD/OrchardTimer.start()
	$PlayerMap/OrchardHUD.visible = true


func _on_orchard_failed() -> void:
	$PlayerMap/OrchardHUD/OrchardTimer.stop()
	$Orchard/OrchardMusic.stop()
	$Orchard/OrchardLose.play()
	$PlayerMap.showNotify('FAILED', 0, true)
	$PlayerMap.SPEED = 70.0
	Globals.orchardFailed = true
	Globals.orchardInProgress = false
	$PlayerMap/OrchardHUD.visible = false
	$Orchard/OrchardBlockade.enabled = false


func _on_orchard_ended() -> void:
	if Globals.livingTrees < 3:
		_on_orchard_failed()
		return
	if Globals.livingTrees >= 6:
		Globals.grantAchievement(Globals.ACHIEVEMENTS.CROW_MASTER)
	$Orchard/OrchardMusic.stop()
	$Orchard/OrchardWin.play()
	$PlayerMap.showNotify('[rainbow]SUCCESS![/rainbow]', 1, true)
	$PlayerMap.SPEED = 70.0
	Globals.orchardSaved = true
	Globals.orchardInProgress = false
	$PlayerMap/OrchardHUD.visible = false
	$Orchard/OrchardBlockade.enabled = false


func _on_orchard_sound_finished() -> void:
	$WorldMap/MapMusic.play()


func _on_fauna_npc_player_hit() -> void:
	if duringWarthogDying: return
	duringWarthogDying = true
	Globals.PLAYER_PARALYSED = true
	$PlayerMap/PlayerHit.play()
	await get_tree().create_timer(0.5, true, true).timeout
	var burnFieldInstance = burnField.instantiate()
	burnFieldInstance.position = $PlayerMap.position
	add_child(burnFieldInstance)
	$PlayerMap.shakeGround(1,1)
	await get_tree().create_timer(0.5, true, true).timeout
	$PlayerMap.position = $Forest/ForestRespawnMarker.position
	burnFieldInstance.position = $PlayerMap.position
	await get_tree().create_timer(0.5, true, true).timeout
	duringWarthogDying = false
	Globals.PLAYER_PARALYSED = false


func _on_trash_finished() -> void:
	$GeneralWin.play()
	$PlayerMap.showNotify('[rainbow]BEACH CLEANED![/rainbow]', 1, true)


func _on_gate_interaction_enter(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/EnvironmentActionPrompt._on_environment_action_area_enter(Globals.ENVIRONMENT_TYPE.GATE)


func _on_gate_interaction_exit(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/EnvironmentActionPrompt._on_environment_action_area_exit(Globals.ENVIRONMENT_TYPE.GATE)


func _on_fauna_npc_dialogue_enter(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/FaunaActionPrompt._on_npc_action_area_entered(Globals.NPCID.WARTHOG)


func _on_fauna_npc_dialogue_exit(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/FaunaActionPrompt._on_npc_action_area_exit()


func _on_epilogue_confirmation_rejected(_action: int) -> void:
	$EpilogueConfirmation.visible = false
	Globals.PLAYER_IN_DIALOGUE = false


func _on_epilogue_confirmation_confirmed(_action: int) -> void:
	$HouseDoor/DoorPlayer.play()
	$EpilogueConfirmation.visible = false
	Globals.enteredHouse = true
	$PlayerMap/DoorActionPrompt.visible = false
	$PlayerMap/TransitionAnimation.play("trans_in")


func _on_chest_open() -> void:
	$Forest/MayorChest.environmentType = Globals.ENVIRONMENT_TYPE.CHEST_OPEN
	$Forest/MayorChest.setEnvironmentSprite()

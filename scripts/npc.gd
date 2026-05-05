class_name NPC
extends AnimatableBody2D

@export var ID: Globals.NPCID
@export var NPCName: String = "Master"
@export var NPCSprite: String = "master"
@export var NPCDialogue: String = "start"
@export var NPCDialoguePart: String = "start"
@export var disabledNPC: bool = false
@export var orchardDisable: bool = false
@export var epilogueGoldMarker: Marker2D
@export var epilogueMayorMarker: Marker2D
@export var epilogueExitMarker: Marker2D
@export var NPCWalkAnimation: String = ""
@export var dialogueRadius: float = 20.0

var dialogue: DialogueResource

const ORCHARD_WALK_SPEED: float = 30.0
var orchardWalking: bool = false
var orchardGoingLeft: bool = false
var orchardInDialogue: bool = false
var orchardLeftMarker: Marker2D = null
var orchardRightMarker: Marker2D = null
var stopIdle: bool = false

const NPC_WALK_SPEED: float = 100.0
var targetMarker: Marker2D = null
var isMovingToMarker: bool = false

signal NPCActionAreaEntered(IDEntered: Globals.NPCID)
signal NPCActionAreaExit()
signal NPCReachedTarget(marker: Marker2D)

func _ready() -> void:
	sync_to_physics = false
	$NPCLabelLayer/NPCLabel.clear()
	$NPCLabelLayer/NPCLabel.append_text('[wave freq=8 amp=12][center]' + NPCName + '[/center][/wave]')
	$NPCSprite.animation = NPCSprite
	$NPCSprite.play()
	$NPCDialogueArea/NPCDialogueCollission.shape = $NPCDialogueArea/NPCDialogueCollission.shape.duplicate()
	$NPCDialogueArea/NPCDialogueCollission.shape.radius = dialogueRadius
	dialogue = load('res://dialogue/' + NPCDialogue + '.dialogue')
	if ID == Globals.NPCID.ORCHARD and !orchardDisable:
		orchardSetup()
	if disabledNPC:
		disableNPC()


func setSprite(spr: String) -> void:
	$NPCSprite.animation = spr


func setDialogueRadius(rad: float) -> void:
	$NPCDialogueArea/NPCDialogueCollission.shape.radius = rad


func disableNPC() -> void:
	disabledNPC = true
	$NPCDialogueArea.monitoring = false
	$NPCCollission.disabled = true


func enableNPC() -> void:
	disabledNPC = false
	$NPCDialogueArea.monitoring = true
	$NPCCollission.disabled = false


func flipSprite() -> void:
	$NPCSprite.flip_h = !$NPCSprite.flip_h


func orchardShouldBeStatic() -> bool:
	return Globals.orchardSaved or Globals.orchardFailed or Globals.orchardInProgress


func orchardSetup() -> void:
	sync_to_physics = false
	var parent = get_parent()
	orchardLeftMarker = parent.get_node("OrchardWalkLeft")
	orchardRightMarker = parent.get_node("OrchardWalkRight")
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	if not orchardShouldBeStatic():
		call_deferred("orchardStartWalkingRight")


func handleOrchardWalk(left: bool) -> void:
	orchardGoingLeft = left
	orchardWalking = true
	$NPCSprite.animation = "orchard_walk"
	$NPCSprite.flip_h = left
	$NPCSprite.play()
	$NavigationAgent2D.target_position = orchardRightMarker.global_position if !left else orchardLeftMarker.global_position


func orchardStartWalkingRight() -> void:
	handleOrchardWalk(false)


func orchardStartWalkingLeft() -> void:
	handleOrchardWalk(true)


func orchardStopStatic() -> void:
	orchardWalking = false
	$NPCSprite.animation = "orchard"
	$NPCSprite.flip_h = false
	$NPCSprite.play()


func moveToMarker(marker: Marker2D) -> void:
	targetMarker = marker
	isMovingToMarker = true
	$NavigationAgent2D.target_position = marker.global_position


func handleMarkerMovement(delta: float) -> void:
	if $NavigationAgent2D.is_navigation_finished():
		isMovingToMarker = false
		var reachedMarker: Marker2D = targetMarker
		targetMarker = null
		$NPCSprite.animation = NPCSprite
		$NPCSprite.flip_h = false
		$NPCSprite.play()
		NPCReachedTarget.emit(reachedMarker)
		return

	var nextPos: Vector2 = $NavigationAgent2D.get_next_path_position()
	var direction: Vector2 = (nextPos - global_position).normalized()
	move_and_collide(direction * NPC_WALK_SPEED * delta)

	var walkAnim: String = NPCWalkAnimation if NPCWalkAnimation != "" else NPCSprite + "_walk"
	if $NPCSprite.sprite_frames.has_animation(walkAnim):
		if abs(direction.x) > abs(direction.y):
			$NPCSprite.flip_h = direction.x < 0
			if $NPCSprite.animation != walkAnim:
				$NPCSprite.play(walkAnim)


func _physics_process(delta: float) -> void:
	if isMovingToMarker:
		handleMarkerMovement(delta)
		return
	if ID != Globals.NPCID.ORCHARD:
		return
	if not orchardWalking:
		return
	if orchardShouldBeStatic():
		orchardStopStatic()
		return

	var nav_agent = $NavigationAgent2D
	if nav_agent.is_navigation_finished():
		$Honk.play()
		if orchardGoingLeft:
			orchardStartWalkingRight()
		else:
			orchardStartWalkingLeft()
		return

	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - global_position).normalized()
	move_and_collide(direction * ORCHARD_WALK_SPEED * delta)


func _on_dialogue_ended(_resource: DialogueResource) -> void:
	Globals.speakerInstance = null
	if ID != Globals.NPCID.ORCHARD or not orchardInDialogue:
		return
	orchardInDialogue = false
	if orchardShouldBeStatic():
		orchardStopStatic()
	else:
		orchardStartWalkingRight()


func _on_npc_dialogue_area_body_entered(body: Node2D) -> void:
	if body != Globals.playerInstance or Globals.orchardInProgress:
		return
	$NPCAnimation.play('label_fade_in')
	NPCActionAreaEntered.emit(ID)


func startDialogue(DialogueNPCID: Globals.NPCID) -> void:
	if ID != DialogueNPCID:
		return
	Globals.speakerInstance = self
	Globals.currentNPC = ID
	Globals.PLAYER_IN_DIALOGUE = true
	Globals.playerInstance.jumpBlock = true
	if ID == Globals.NPCID.ORCHARD:
		orchardInDialogue = true
		orchardWalking = false
		$NPCSprite.animation = "orchard"
		$NPCSprite.flip_h = false
		$NPCSprite.play()
	DialogueManager.show_dialogue_balloon(dialogue, NPCDialoguePart)


func _on_npc_dialogue_area_body_exited(body: Node2D) -> void:
	if body != Globals.playerInstance:
		return
	$NPCAnimation.play('label_fade_out')
	NPCActionAreaExit.emit()


func _on_action_prompt_dialog_action(ID: Globals.NPCID) -> void:
	startDialogue(ID)


func speakingSprite() -> void:
	if $NPCSprite.sprite_frames.has_animation(NPCSprite + '_talk'):
		$NPCSprite.animation = NPCSprite + '_talk'


func idleSprite() -> void:
	$NPCSprite.animation = NPCSprite


func epilogueHonk() -> void:
	for i in 7:
		$Honk.play()
		await get_tree().create_timer(randf_range(0.2,0.5)).timeout


func playBlink() -> void:
	$Blink.play()

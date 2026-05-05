extends CanvasLayer

@export var actionText: String = "TALK"
@export var actionType: Globals.ACTION_TYPE = Globals.ACTION_TYPE.DIALOGUE

signal dialogAction(ID: Globals.NPCID)
signal enterAction(ID: Globals.DOORID)
signal pickupAction(ID: Globals.ITEMS)
signal interactAction(ID: Globals.ENVIRONMENT_TYPE)
signal honkAction()

var currentNPCID: Globals.NPCID
var currentDOORID: Globals.DOORID
var currentITEMID: Globals.ITEMS
var currentENVIRONMENT: Globals.ENVIRONMENT_TYPE
var playerInActionArea: bool = false
var suppressActions: bool = false


func _ready() -> void:
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	_on_controller_connection_changed(Globals.controllerEnabled)


func _on_controller_connection_changed(connected: bool) -> void:
	if connected:
		$Control/ActionButtonImage.texture = preload('res://sprites/ui/controller/button_a_icon.png')
		$Control/ActionButtonImage.size = Vector2(36, 36)
	else:
		$Control/ActionButtonImage.texture = preload('res://sprites/ui/key_space.png')
		$Control/ActionButtonImage.size = Vector2(64, 40)


func _input(event: InputEvent) -> void:
	if playerInActionArea and event.is_action_pressed("map_action") and !Globals.PLAYER_IN_DIALOGUE:
		match actionType:
			Globals.ACTION_TYPE.DIALOGUE:
				dialogAction.emit(currentNPCID)
			Globals.ACTION_TYPE.ENTER:
				enterAction.emit(currentDOORID)
			Globals.ACTION_TYPE.PICKUP:
				pickupAction.emit(currentITEMID)
			Globals.ACTION_TYPE.INTERACT:
				interactAction.emit(currentENVIRONMENT)
			Globals.ACTION_TYPE.HONK:
				honkAction.emit()


func showAction() -> void:
	if suppressActions:
		return
	playerInActionArea = true
	$Control/ActionLabel.clear()
	$Control/ActionLabel.append_text("[wave]" + actionText + '[/wave]')
	$Control/ActionAnimation.play("actionFadeIn")
	$Control/KeyAnimation.play("float")


func hideAction() -> void:
	playerInActionArea = false
	if suppressActions:
		return
	$Control/ActionAnimation.play("actionFadeOut")


func _on_key_animation_animation_finished(_anim_name: StringName) -> void:
	$Control/KeyAnimation.play("float")


func _on_npc_action_area_entered(ID: Globals.NPCID) -> void:
	if Globals.orchardInProgress: return
	currentNPCID = ID
	showAction()


func _on_npc_action_area_exit() -> void:
	hideAction()


func _on_door_action_area_entered(ID: Globals.DOORID) -> void:
	currentDOORID = ID
	showAction()


func _on_door_action_area_exited() -> void:
	hideAction()


func _on_item_action_area_enter(ItemID: Globals.ITEMS) -> void:
	currentITEMID = ItemID
	showAction()


func _on_item_action_area_exit(_ItemID: Globals.ITEMS) -> void:
	hideAction()


func _on_environment_action_area_enter(EnvironmentID: Globals.ENVIRONMENT_TYPE) -> void:
	currentENVIRONMENT = EnvironmentID
	showAction()


func _on_environment_action_area_exit(_EnvironmentID: Globals.ENVIRONMENT_TYPE) -> void:
	hideAction()


func _on_cpu_boss_cpu_dialogue_area_exit() -> void:
	hideAction()

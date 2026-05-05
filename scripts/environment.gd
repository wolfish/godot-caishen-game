@tool
extends StaticBody2D

@export var environmentType: Globals.ENVIRONMENT_TYPE
@export var environmentName: String

signal EnvironmentActionAreaEnter(EnvironmentID: Globals.ENVIRONMENT_TYPE)
signal EnvironmentActionAreaExit(EnvironmentID: Globals.ENVIRONMENT_TYPE)

var currentEnvironmentType: Globals.ENVIRONMENT_TYPE

func _ready() -> void:
	setEnvironmentSprite()
	$EnvironmentLabelLayer/EnvironmentLabel.clear()
	$EnvironmentLabelLayer/EnvironmentLabel.append_text('[wave freq=8 amp=12][center]' + environmentName + '[/center][/wave]')


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if currentEnvironmentType != environmentType:
			setEnvironmentSprite()


func setEnvironmentSprite() -> void:
	currentEnvironmentType = environmentType
	match environmentType:
		Globals.ENVIRONMENT_TYPE.CHEST_CLOSED:
			$EnvironmentSprite.texture = load('res://sprites/interior/chest_closed.png')
			$ChestCollission.disabled = false
			$ChestCollission.visible = true
			$EnvironmentLabelLayer/EnvironmentLabel.position.y = -30
		Globals.ENVIRONMENT_TYPE.CHEST_OPEN:
			$EnvironmentSprite.texture = load('res://sprites/interior/chest_open.png')
			$ChestCollission.disabled = false
			$ChestCollission.visible = true
			$EnvironmentLabelLayer/EnvironmentLabel.position.y = -30
			$EnvironmentPlayer.stream = load('res://sound/effect/env/chest_open.ogg')


func _on_environment_action_area_body_entered(body: Node2D) -> void:
	if body.name != "PlayerMap":
		return
	$EnvironmentAnimation.play("label_fade_in")
	EnvironmentActionAreaEnter.emit(environmentType)


func _on_environment_action_area_body_exited(body: Node2D) -> void:
	if body.name != "PlayerMap":
		return
	$EnvironmentAnimation.play("label_fade_out")
	EnvironmentActionAreaExit.emit(environmentType)

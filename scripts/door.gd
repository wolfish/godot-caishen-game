@tool
extends StaticBody2D

@export var ID: Globals.DOORID
@export var sprite: doorSprite
@export var enterance: doorEnterance
@export var target: Marker2D
@export var pirate: bool = false

signal doorActionAreaEntered(ID: Globals.DOORID)
signal doorActionAreaExited()

enum doorSprite {
	NONE,
	BIG,
	SMALL,
	EXTERNAL,
	CAVE
}

enum doorEnterance {
	TOP,
	BOTTOM
}

const doorSpriteTexture = {
	doorSprite.NONE: null,
	doorSprite.BIG: preload("res://sprites/interior/door_big.png"),
	doorSprite.SMALL: preload("res://sprites/interior/door_small.png"),
	doorSprite.EXTERNAL: preload("res://sprites/interior/door_external.png"),
	doorSprite.CAVE: preload('res://sprites/worldmap/cave.png')
}

const doorCollission = {
	doorSprite.NONE: Vector2(0,-2.5),
	doorSprite.BIG: Vector2(0,-2.5),
	doorSprite.SMALL: Vector2(0,-2),
	doorSprite.EXTERNAL: Vector2(0,0),
	doorSprite.CAVE: Vector2(0,0)
}

const doorEnterancePosition = {
	doorEnterance.TOP: Vector2(0,-8),
	doorEnterance.BOTTOM: Vector2(0,8)
}

const doorEffect = {
	Globals.DOORID.HOUSE_ENTER: preload('res://sound/effect/env/door_open.ogg'),
	Globals.DOORID.HOUSE_EXIT: preload('res://sound/effect/env/door_open.ogg'),
	Globals.DOORID.LIVINGROOM_ENTER: preload('res://sound/effect/env/door_inner_open.ogg'),
	Globals.DOORID.LIVINGROOM_EXIT: preload('res://sound/effect/env/door_inner_open.ogg'),
	Globals.DOORID.BEDROOM_ENTER: preload('res://sound/effect/env/door_closed.ogg'),
	Globals.DOORID.UPSTAIRS_ENTER: preload('res://sound/effect/env/door_closed.ogg'),
}


func _ready() -> void:
	$DoorSprite.texture = doorSpriteTexture[sprite]
	$DoorCollission.position = doorCollission[sprite]
	$DoorActionArea/DoorActionCollission.position = doorEnterancePosition[enterance]
	if pirate:
		$DoorActionArea/DoorActionCollission.disabled = true
		$DoorActionArea/PirateActionCollission.disabled = false


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		if $DoorSprite.texture != doorSpriteTexture[sprite] or \
		$DoorActionArea/DoorActionCollission.position != doorEnterancePosition[enterance]:
			$DoorSprite.texture = doorSpriteTexture[sprite]
			$DoorCollission.position = doorCollission[sprite]
			$DoorActionArea/DoorActionCollission.position = doorEnterancePosition[enterance]


func _on_door_action_area_body_entered(body: Node2D) -> void:
	if body != Globals.playerInstance:
		return
	doorActionAreaEntered.emit(ID)


func _on_door_action_area_body_exited(body: Node2D) -> void:
	if body != Globals.playerInstance:
		return
	doorActionAreaExited.emit()


func _on_prompt_enter_action(doorID: Globals.DOORID) -> void:
	if ID == doorID: # and (!Globals.cpuKilled and !Globals.cpuSpared):
		if ID == Globals.DOORID.HOUSE_ENTER and (Globals.cpuKilled or Globals.cpuSpared):
			return
		$DoorPlayer.stream = doorEffect[doorID]
		$DoorPlayer.play()

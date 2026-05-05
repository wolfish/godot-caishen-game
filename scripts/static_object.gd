@tool
extends StaticBody2D

@export var objectType: ObjectEnum = ObjectEnum.BOX1
var currentType: ObjectEnum = ObjectEnum.BOX1

enum ObjectEnum {
	BOX1,
	BOX2,
	BARREL
}

const objectTexture = {
	ObjectEnum.BOX1: preload("res://sprites/pirate/box1.png"),
	ObjectEnum.BOX2: preload("res://sprites/pirate/box2.png"),
	ObjectEnum.BARREL: preload("res://sprites/pirate/barrel.png")
}

const objectCollission = {
	ObjectEnum.BOX1: Vector2(22,19),
	ObjectEnum.BOX2: Vector2(18,15),
	ObjectEnum.BARREL: Vector2(16,23)
}


func _ready() -> void:
	$Sprite2D.texture = objectTexture[objectType]
	$CollisionShape2D.shape.size = objectCollission[objectType]


func _process(delta):
	if Engine.is_editor_hint() and currentType != objectType:
		$Sprite2D.texture = objectTexture[objectType]
		$CollisionShape2D.shape.size = objectCollission[objectType]
		currentType = objectType

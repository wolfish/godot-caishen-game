@tool
extends Node2D

enum lightColors {
	NORMAL,
	RED
}

const lightColor = {
	lightColors.NORMAL: 'db7800',
	lightColors.RED: 'f15251'
}

const canvasColor = {
	lightColors.NORMAL: 'ffffff',
	lightColors.RED: 'f15251'
}

@export var currentColor: lightColors
@export var currentLightColor: lightColors

func _ready() -> void:
	$TorchLight.color = Color(lightColor[currentLightColor])
	self.modulate = Color(canvasColor[currentColor])


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if $TorchLight.color != Color(lightColor[currentLightColor]):
			$TorchLight.color = Color(lightColor[currentLightColor])
		if self.modulate != Color(canvasColor[currentColor]):
			self.modulate = Color(canvasColor[currentColor])

extends Node2D


const eyeWhiteMoveBounds: float = 10.0
const eyeColorMoveBounds: float = 10.0
const eyePupilMoveBounds: float = 8.0
const smoothSpeed: float = 8.0

@export var left: bool = true
@export var eyeIris: Texture = preload('res://sprites/boss/cpu_custom/eye_blue.png')
var target: Node2D = null

@onready var eyeWhite: Sprite2D = $EyeWhite
@onready var eyeColor: Sprite2D = $EyeWhite/EyeColor
@onready var eyePupil: Sprite2D = $EyeWhite/EyeColor/EyePupil
var dead: bool = false

func _ready() -> void:
	$EyeWhite/EyeColor.texture = eyeIris


func switchStartingPose(startingPose: String) -> void:
	match startingPose:
		'open':
			$EyelidAnimation.play('wake_up')
		'angry':
			$EyelidAnimation.play('angry_left' if left else 'angry_right')
		'bored':
			$EyelidAnimation.play('bored')


func _process(delta: float) -> void:
	if dead: return
	var gazeTarget: Vector2 = to_local(target.global_position) if target != null else to_local($CenterMarker.global_position)
	var lerpWeight: float = clampf(smoothSpeed * delta, 0.0, 1.0)
	eyeWhite.position = eyeWhite.position.lerp(gazeTarget.limit_length(eyeWhiteMoveBounds), lerpWeight)
	eyeColor.position = eyeColor.position.lerp(gazeTarget.limit_length(eyeColorMoveBounds), lerpWeight)
	eyePupil.position = eyePupil.position.lerp(gazeTarget.limit_length(eyePupilMoveBounds), lerpWeight)


func _on_eyelid_animation_finished(anim_name: StringName) -> void:
	$EyelidAnimation.speed_scale = 1.0


func setBloody() -> void:
	$EyeWhite.texture = preload('res://sprites/boss/cpu_custom/eye_bloody.png')


func _on_eye_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'death':
		dead = true

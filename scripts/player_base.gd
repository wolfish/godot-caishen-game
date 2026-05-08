class_name PlayerBase
extends CharacterBody2D

const KNOCKBACK_FRICTION: float = 600.0
const notifyLabel: PackedScene = preload("res://scenes/player_notify.tscn")
const achievementNotify: PackedScene = preload("res://scenes/achievement_notify.tscn")

var lastDirection: String = "walk_down"
var direction: Vector2 = Vector2.ZERO
var knockbackVelocity: Vector2 = Vector2.ZERO
var originalCameraOffset: Vector2 = Vector2.ZERO
var isShaking: bool = false
var shakeMagnitude: float = 0.0
var shakeTimeRemaining: float = 0.0
var shakeCamera: Camera2D = null
var jumpBlock: bool = false

signal transitionFinished(anim_name: StringName)


func _ready() -> void:
	Globals.playerInstance = self
	Globals.achievementGranted.connect(_on_achievement_granted)
	Globals.areaChanged.connect(_on_area_changed)
	$TransitionRect.visible = true


func _process(delta: float) -> void:
	if isShaking:
		shakeTimeRemaining -= delta
		if shakeTimeRemaining <= 0:
			isShaking = false
			shakeCamera.offset = originalCameraOffset
		else:
			applyShake(shakeMagnitude)


func updateIdleAnimation() -> void:
	var stopAnimation: String = "stand_down"
	match lastDirection:
		"walk_up":
			stopAnimation = "stand_up"
		"walk_down":
			stopAnimation = "stand_down"
		"walk_right":
			stopAnimation = "stand_right"
		"walk_left":
			stopAnimation = "stand_left"
	$PlayerSprite.animation = stopAnimation
	$PlayerSprite.play()


func setWalkAnimation(anim: String) -> void:
	if $PlayerSprite.animation != anim:
		lastDirection = anim
		$PlayerSprite.animation = anim
		$PlayerSprite.play()


func showNotify(text: String, color: int, longer: bool = false) -> void:
	var notifyInstance: CanvasLayer = notifyLabel.instantiate()
	notifyInstance.offset = Vector2(450, 240)
	notifyInstance.notifyText = text
	notifyInstance.notifyColor = color
	notifyInstance.longer = longer
	add_child(notifyInstance)


func _on_achievement_granted(achievement: Globals.ACHIEVEMENTS) -> void:
	var achievementInstance: CanvasLayer = achievementNotify.instantiate()
	achievementInstance.achievementType = achievement
	add_child(achievementInstance)


func _on_area_changed(area: Globals.MAP_AREA) -> void:
	$PlayerWalkEffect.volume_db = 10 if area == Globals.MAP_AREA.CENTER else 0
	$PlayerWalkEffect.stop()


func applyKnockback(impulse: Vector2) -> void:
	knockbackVelocity = impulse


func shakeGround(magnitude: float, shakeDuration: float, camera: Camera2D = null) -> void:
	if isShaking:
		return
	isShaking = true
	shakeMagnitude = magnitude
	shakeTimeRemaining = shakeDuration
	shakeCamera = camera if camera != null else $PlayerCamera
	originalCameraOffset = shakeCamera.offset
	applyShake(magnitude)


func applyShake(magnitude: float) -> void:
	if not isShaking:
		return
	var shakeOffset: Vector2 = Vector2(
		randf_range(-magnitude, magnitude),
		randf_range(-magnitude, magnitude)
	)
	shakeCamera.offset = originalCameraOffset + shakeOffset


func _on_transition_animation_animation_finished(anim_name: StringName) -> void:
	transitionFinished.emit(anim_name)


func _on_transition_animation_start(anim_name: StringName) -> void:
	if anim_name == 'trans_in':
		var mobileController: CanvasLayer = get_node_or_null('MobileController')
		if mobileController != null:
			mobileController.visible = false

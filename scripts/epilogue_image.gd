extends Node2D

const sparkleBrightnessMultiplier: float = 3.0
const sparkleFadeDuration: float = 1.0

const shimmerAmount: float = 0.3
const shimmerMinDuration: float = 0.05
const shimmerMaxDuration: float = 0.18

const windowPulsePower: float = 0.2
const windowPulseMinDuration: float = 0.5
const windowPulseMaxDuration: float = 1.5

const crowFlightSpeed: float = 200.0
const honkMinInterval: float = 0.3
const honkMaxInterval: float = 0.8

@onready var sparklesNode: Node2D = $Frame/Sky/Sparkles
@onready var villageLightsNode: Node2D = $Frame/VillageHouses/VillageLights
@onready var killedBackNode: TextureRect = $Frame/KilledBack
@onready var killedFrontNode: TextureRect = $Frame/KilledFront
@onready var crow1Node: AnimatedSprite2D = $Frame/Crow1
@onready var crow2Node: AnimatedSprite2D = $Frame/Crow2
@onready var crow3Node: AnimatedSprite2D = $Frame/Crow3
@onready var crowMarker1: Marker2D = $CrowMarker1
@onready var crowMarker2: Marker2D = $CrowMarker2
@onready var crowMarker3: Marker2D = $CrowMarker3
@onready var honkPlayer: AudioStreamPlayer2D = $Honk
@onready var worldEnvironment: WorldEnvironment = $WorldEnvironment
@onready var sparedBackNode: TextureRect = $Frame/SparedBack
@onready var sparedFrontNode: TextureRect = $Frame/SparedFront

var originalColors: Dictionary = {}
var villageLightOriginalColors: Dictionary = {}
var shimmerSpeeds: Dictionary = {}
var crowsArrived: int = 0
var worldEnvParent: Node = null

signal epilogueImageEnded

func _ready() -> void:
	if Globals.cpuSpared:
		$Frame/CPUBoss.toggleAngryEyelids(false)
		$Frame/CPUBoss.setExpression('HAPPY_SINGLE')
		$Frame/CPUBoss.dropFinished.connect(_on_cpu_drop_finished)
	toggleStreetLamps(false)
	worldEnvParent = worldEnvironment.get_parent()
	worldEnvParent.remove_child(worldEnvironment)
	
	for child in sparklesNode.get_children():
		if child is Sprite2D:
			originalColors[child] = child.modulate
	
	for child in villageLightsNode.get_children():
		if child is Sprite2D:
			villageLightOriginalColors[child] = child.modulate
			shimmerSpeeds[child] = randf_range(shimmerMinDuration, shimmerMaxDuration)
	
	_on_village_lights_shimmer()
	startWindowLightPulse()


func toggleStreetLamps(toggle: bool) -> void:
	$Frame/StreetLights/StreetLamp1.enabled = toggle
	$Frame/StreetLights/StreetLamp2.enabled = toggle
	$Frame/StreetLights/StreetLamp3.enabled = toggle
	$Frame/StreetLights/StreetLamp4.enabled = toggle
	$Frame/StreetLights/StreetLamp5.enabled = toggle
	$Frame/StreetLights/StreetLamp6.enabled = toggle


func scaledRGB(color: Color, multiplier: float) -> Color:
	return Color(color.r * multiplier, color.g * multiplier, color.b * multiplier, color.a)


func tweenModulate(target: CanvasItem, colorA: Color, colorB: Color, durationA: float, \
	durationB: float, loop: bool) -> void:
	var tween: Tween = create_tween()
	if loop:
		tween.set_loops()
		tween.tween_property(target, "modulate", colorA, durationA).set_trans(Tween.TRANS_SINE).\
			set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(target, "modulate", colorB, durationB).set_trans(Tween.TRANS_SINE).\
			set_ease(Tween.EASE_IN_OUT)
	else:
		tween.tween_property(target, "modulate", colorA, durationA)
		tween.tween_property(target, "modulate", colorB, durationB)


func _on_sparkle_timer_timeout() -> void:
	var sprites: Array = sparklesNode.get_children().filter(func(child: Node): 
		return child is Sprite2D
	)
	if sprites.is_empty():
		return
	var sprite: Sprite2D = sprites.pick_random()
	var originalColor: Color = originalColors[sprite]
	tweenModulate(sprite, scaledRGB(originalColor, sparkleBrightnessMultiplier), originalColor, 0.1, \
		sparkleFadeDuration, false)


func _on_village_lights_shimmer() -> void:
	for sprite in villageLightOriginalColors.keys():
		var originalColor: Color = villageLightOriginalColors[sprite]
		var duration: float = shimmerSpeeds[sprite]
		tweenModulate(sprite, scaledRGB(originalColor, 1.0 + shimmerAmount), originalColor, duration, \
			duration, true)


func startWindowLightPulse() -> void:
	startContainerPulse(killedBackNode)
	startContainerPulse(killedFrontNode)
	startNestedContainerPulse(sparedBackNode)
	startNestedContainerPulse(sparedFrontNode)


func startNestedContainerPulse(container: TextureRect) -> void:
	for child in container.get_children():
		if child is Node2D and not (child is Sprite2D) and not (child is Polygon2D):
			startContainerPulse(child)


func startContainerPulse(container: Node) -> void:
	var duration: float = randf_range(windowPulseMinDuration, windowPulseMaxDuration)
	for child in container.get_children():
		if not (child is Sprite2D or child is Polygon2D):
			continue
		var originalColor: Color = child.modulate
		tweenModulate(child, scaledRGB(originalColor, 1.0 + windowPulsePower), \
			scaledRGB(originalColor, 1.0 - windowPulsePower), duration, duration, true)


func _on_epilogue_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'epilogue_started':
		if Globals.cpuKilled:
			$EpilogueAnimation.play('killed_ending')
		if Globals.cpuSpared:
			$EpilogueAnimation.play('spared_ending')
	if anim_name == 'epilogue_ended':
		$Frame/Crow1/CrowSound.stop()
		$Frame/Crow2/CrowSound.stop()
		$Frame/Crow3/CrowSound.stop()
		self.visible = false
		epilogueImageEnded.emit()
	if anim_name == 'killed_ending':
		startHonkSequence()
		flyAllCrows()
	if anim_name == 'spared_ending':
		$Frame/CPUBoss.dropEpilogue(1.0)


func startHonkSequence() -> void:
	var honkTween: Tween = create_tween()
	for i in range(4):
		honkTween.tween_callback(honkPlayer.play)
		if i < 3:
			honkTween.tween_interval(randf_range(honkMinInterval, honkMaxInterval))


func flyAllCrows() -> void:
	crowsArrived = 0
	flyCrowToMarker(crow1Node, crowMarker1)
	flyCrowToMarker(crow2Node, crowMarker2)
	flyCrowToMarker(crow3Node, crowMarker3)


func flyCrowToMarker(crow: AnimatedSprite2D, marker: Marker2D) -> void:
	var distance: float = crow.global_position.distance_to(marker.global_position)
	var duration: float = distance / crowFlightSpeed
	var crowSound: AudioStreamPlayer2D = crow.get_node("CrowSound") as AudioStreamPlayer2D
	crowSound.play()
	var tween: Tween = create_tween()
	tween.tween_property(crow, "global_position", marker.global_position, duration)
	tween.tween_callback(_on_crow_arrived)


func _on_crow_arrived() -> void:
	crowsArrived += 1
	if crowsArrived >= 3:
		epilogueFinished()


func startEpilogueImage() -> void:
	toggleEnv(true)
	toggleStreetLamps(true)
	$EpilogueAnimation.play('epilogue_started')
	$SkyAnimation.play('scroll_sky')


func epilogueFinished() -> void:
	toggleEnv(false)
	toggleStreetLamps(false)
	$EpilogueAnimation.play('epilogue_ended')


func toggleEnv(toggle: bool) -> void:
	if toggle and not worldEnvironment.is_inside_tree():
		worldEnvParent.add_child(worldEnvironment)
	elif not toggle and worldEnvironment.is_inside_tree():
		worldEnvParent.remove_child(worldEnvironment)


func _on_cpu_drop_finished() -> void:
	$Frame/CPUBoss.groundHitSound(true)
	await get_tree().create_timer(1.0).timeout
	$Frame/CPUBoss.toggleSillyEyes(true)
	$Frame/CPUBoss.setExpression('CREEPY_SMILE')
	$Frame/CPUBoss.showArms()
	$Frame/CPUBoss.moveArm('BOTH_OUTER_UP', 0.5)
	$Frame/CPUBoss.playEffect('LAUGHTER')
	$Frame/CPUBoss.handWaveLeft(15.0,0.5)
	$Frame/CPUBoss.handWaveRight(15.0,0.5)
	await get_tree().create_timer(5.0).timeout
	epilogueFinished()

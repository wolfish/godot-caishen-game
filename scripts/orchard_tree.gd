@tool
class_name OrchardTree
extends StaticBody2D

@export var treeType: int = 1
@export var crowCount: int = 0

signal treeDead()
signal treeChangeState(state: String)

var health: int = 2
var stateSprite: Texture
var healthDownTime: float = 0.0
var duringOrchardAction: bool = false

const treeTextures = {
	1: [
		preload('res://sprites/orchard/tree_clean_1.png'),
		preload('res://sprites/orchard/tree_low_1.png'),
		preload('res://sprites/orchard/tree_high_1.png')
	],
	2: [
		preload('res://sprites/orchard/tree_clean_2.png'),
		preload('res://sprites/orchard/tree_low_2.png'),
		preload('res://sprites/orchard/tree_high_2.png')
	],
	3: [
		preload('res://sprites/orchard/tree_clean_3.png'),
		preload('res://sprites/orchard/tree_low_3.png'),
		preload('res://sprites/orchard/tree_high_3.png')
	],
	4: [
		preload('res://sprites/orchard/tree_clean_4.png'),
		preload('res://sprites/orchard/tree_low_4.png'),
		preload('res://sprites/orchard/tree_high_4.png')
	]
}

func setTreeTexture() -> void:
	$TreeSprite.texture = treeTextures[treeType][health]


func _ready() -> void:
	setTreeTexture()
	if not Engine.is_editor_hint():
		Globals.orchardActionStarted.connect(_on_orchard_start)
		Globals.orchardActionEnded.connect(_on_orchard_end)
		if treeType > 2:
			$CollissionLow.disabled = false
		else:
			$CollissionHigh.disabled = false


func addCrow(count: int) -> void:
	treeChangeState.emit('attacked')
	crowCount += count
	if $HealthDownTimer.is_stopped():
		$HealthDownTimer.start(healthDownTime)


func removeCrow(count: int) -> void:
	crowCount -= count
	if crowCount <= 0 and !$HealthDownTimer.is_stopped():
		treeChangeState.emit('safe')
		healthDownTime = $HealthDownTimer.time_left
		$HealthDownTimer.stop()


func _on_health_down_timer_timeout() -> void:
	if !health: return
	health -= 1
	$HealthDownSound.play()
	$HealthDownAnimation.play('health_down')
	treeChangeState.emit('attacked')
	if health == 0:
		Globals.livingTrees -= 1
		treeDead.emit()
		if Globals.livingTrees == 0:
			Globals.orchardFailedTrees.emit()
	else:
		if crowCount > 0:
			healthDownTime = 16.0
			$HealthDownTimer.start(healthDownTime)


func _on_health_down_animation_finished(anim_name: StringName) -> void:
	setTreeTexture()


func _on_orchard_start() -> void:
	treeChangeState.emit('attacked')
	$HealthDownTimer.start()
	duringOrchardAction = true


func _on_orchard_end() -> void:
	$HealthDownTimer.stop()
	duringOrchardAction = false

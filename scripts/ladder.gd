extends Node2D

@export var ladderDisabled: bool = false

var playerNode: Node2D = null
var ladderAreaCount: int = 0


func _ready() -> void:
	$LadderTop/LadderArea.body_entered.connect(_on_ladder_area_entered.bind($LadderTop))
	$LadderMid/LadderArea.body_entered.connect(_on_ladder_area_entered.bind($LadderMid))
	$LadderLow/LadderArea.body_entered.connect(_on_ladder_area_entered.bind($LadderLow))


func _on_ladder_area_entered(body: Node2D, ladderPart: RigidBody2D) -> void:
	if ladderDisabled or not body.has_method("enterLadder") or not body.enterLadder(ladderPart):
		return
	$LadderLow.sleeping = true
	$LadderMid.sleeping = true
	$LadderTop.sleeping = true
	ladderAreaCount += 1
	playerNode = body


func _on_ladder_area_exited(body: Node2D) -> void:
	if body != playerNode:
		return
	ladderAreaCount = maxi(0, ladderAreaCount - 1)
	if ladderAreaCount == 0:
		playerNode.exitLadder()
		playerNode = null
		$LadderLow.sleeping = false
		$LadderMid.sleeping = false
		$LadderTop.sleeping = false

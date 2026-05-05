extends Node2D

const openColor: Color = Color('42ff1b')

@export var bounceForce: float = 400.0

signal GateInteractionEnter(body: Node2D)
signal GateInteractionExit(body: Node2D)

func _ready() -> void:
	Globals.openCPUGate.connect(_on_openCPUGate)
	if Globals.gateOpen:
		doorOpen()


func doorOpen() -> void:
	$CardReader/CardReaderLightSprite/PointLight2D.visible = false
	$CardReader/CardReaderLightSprite.modulate = Color(0,0,0)
	$LeftLightSprite.modulate = openColor
	$LeftLightSprite/PointLight2D.color = openColor
	$RightLightSprite.modulate = openColor
	$RightLightSprite/PointLight2D.color = openColor
	$Forcefield.queue_free()
	$ForcefieldArea.queue_free()
	$GateInteraction.monitoring = false
	$GateInteraction/CollisionShape2D.disabled = true
	$GateHumEffect.stop()


func _on_forcefield_area_body_entered(body: Node2D) -> void:
	if body.has_method("applyKnockback"):
		var bounceDirection: Vector2 = (body.global_position - $ForcefieldArea.global_position).normalized()
		body.applyKnockback(bounceDirection * bounceForce)
		$GateKnockbackEffect.play()


func _on_gate_interaction_body_entered(body: Node2D) -> void:
	GateInteractionEnter.emit(body)


func _on_gate_interaction_body_exited(body: Node2D) -> void:
	GateInteractionExit.emit(body)


func _on_openCPUGate() -> void:
	$GateOpenAnimation.play('open_gate')
	$GateHumEffect.stop()
	$GateOpenEffect.play()


func _on_gate_open_animation_finished(anim_name: StringName) -> void:
	GateInteractionExit.emit(Globals.playerInstance)
	self.doorOpen()
	Globals.gateOpen = true
	Globals.endDialogue()

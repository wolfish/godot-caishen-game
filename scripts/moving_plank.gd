class_name Seesaw2D
extends StaticBody2D

const IMPACT_DAMPING: float = 0.000025

var player: CharacterBody2D
var maxAngleDegrees: float = 35.0
var springStiffness: float = 4.0
var dampingFactor: float = 1.0
var playerTorque: float = 0.3
var landingImpact: float = 5.0
var angularVelocity: float = 0.0
var currentAngle: float = 0.0
var wasPlayerOnPlank: bool = false
var previousPlayerVelocity: Vector2 = Vector2.ZERO


func isPlayerOnPlank() -> bool:
	if player == null or not player.is_on_floor():
		return false
	for i in player.get_slide_collision_count():
		if player.get_slide_collision(i).get_collider() == self:
			return true
	return false


func _physics_process(delta: float) -> void:
	var playerOnPlank: bool = isPlayerOnPlank()
	if playerOnPlank and not wasPlayerOnPlank:
		var xOffset: float = player.global_position.x - global_position.x
		angularVelocity += previousPlayerVelocity.y * xOffset * (landingImpact * IMPACT_DAMPING)
	
	var torque: float = -springStiffness * currentAngle
	if playerOnPlank:
		var xOffset: float = player.global_position.x - global_position.x
		torque += xOffset * playerTorque
	
	angularVelocity += torque * delta
	angularVelocity -= angularVelocity * dampingFactor * delta
	currentAngle += angularVelocity * delta
	
	var maxRad: float = deg_to_rad(maxAngleDegrees)
	if abs(currentAngle) > maxRad:
		currentAngle = sign(currentAngle) * maxRad
		if sign(angularVelocity) == sign(currentAngle):
			angularVelocity = 0.0
	
	self.rotation = currentAngle
	if player != null:
		previousPlayerVelocity = player.velocity
	
	wasPlayerOnPlank = playerOnPlank

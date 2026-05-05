extends AnimatableBody2D

enum Direction { 
	LEFT, 
	RIGHT, 
	UP, 
	DOWN 
}

enum State { 
	RESTING, 
	ALERT, 
	ALERT_COOLDOWN, 
	ATTACK_WAITING, 
	DASHING, 
	ATTACK_ANIMATION, 
	ATTACK_IDLE, 
	HIT_WAITING, 
	RETURN_WAITING, 
	RETURNING 
}

@export var ID: Globals.NPCID
@export var NPCName: String = "???"
@export var NPCSprite: String = "warthog"
@export var homeMarker: Marker2D

const CHASE_SPEED: float = 200.0
const ATTACK_WAIT_DURATION: float = 0.3
const ATTACK_IDLE_DURATION: float = 0.5
const ALERT_REST_DELAY: float = 2.0
const KNOCKBACK_FORCE: float = 200.0
const HIT_RETURN_DELAY: float = 1.0
const RETURN_WAIT_DURATION: float = 2.0
const DIRECTION_NAMES: Array = ["left", "right", "up", "down"]
const dialogue = preload('res://dialogue/warthog.dialogue')

signal faunaPlayerHit()
signal faunaDialogueEnter(body: Node2D)
signal faunaDialogueExit(body: Node2D)

var state: State = State.RESTING
var facing: Direction = Direction.LEFT
var playerRef: Node2D = null
var timer: float = 0.0
var tame: bool = false

var sprite: AnimatedSprite2D
var navAgent: NavigationAgent2D
var actionArea: Area2D
var alertArea: Area2D
var attackArea: Area2D


func _ready() -> void:
	sprite = $FaunaSprite
	navAgent = $NavigationAgent2D
	actionArea = $FaunaActionArea
	alertArea = $FaunaAlertArea
	attackArea = $FaunaAttackCollission
	randomize()
	setLabel()
	sprite.play("rest_left")
	navAgent.navigation_finished.connect(_on_navigation_finished)
	Globals.petWarthog.connect(_on_pet_warthog)
	if Globals.cpuKilled or Globals.cpuSpared:
		tame = true
		$DialogueArea.monitoring = true


func _physics_process(delta: float) -> void:
	match state:
		State.ALERT_COOLDOWN:
			timer -= delta
			if timer <= 0.0:
				state = State.RESTING
				playAnim("rest", facing)
		State.ATTACK_WAITING:
			timer -= delta
			if timer <= 0.0:
				startDash()
		State.DASHING:
			moveDashing(delta)
		State.ATTACK_IDLE:
			timer -= delta
			if timer <= 0.0:
				if playerRef != null:
					startAttackWait()
				else:
					beginLeaveResponse()
		State.HIT_WAITING:
			timer -= delta
			if timer <= 0.0:
				beginLeaveResponse()
		State.RETURN_WAITING:
			timer -= delta
			if timer <= 0.0:
				startReturn()
		State.RETURNING:
			moveReturning(delta)


func directionToEnum(target: Vector2) -> Direction:
	var diff: Vector2 = target - global_position
	if abs(diff.x) >= abs(diff.y):
		return Direction.RIGHT if diff.x > 0 else Direction.LEFT
	else:
		return Direction.DOWN if diff.y > 0 else Direction.UP


func playAnim(animPrefix: String, dir: Direction) -> void:
	facing = dir
	sprite.play(animPrefix + "_" + DIRECTION_NAMES[dir])


func beginHitReturn() -> void:
	state = State.HIT_WAITING
	timer = HIT_RETURN_DELAY
	playAnim("idle", facing)


func beginLeaveResponse() -> void:
	if homeMarker != null:
		state = State.RETURN_WAITING
		timer = RETURN_WAIT_DURATION
	else:
		state = State.ALERT_COOLDOWN
		timer = ALERT_REST_DELAY


func startAttackWait() -> void:
	state = State.ATTACK_WAITING
	timer = ATTACK_WAIT_DURATION


func startDash() -> void:
	if playerRef == null:
		beginLeaveResponse()
		return
	$IdleSoundTimer.paused = true
	$AttackSound.play()
	var target: Vector2 = playerRef.global_position
	navAgent.target_position = target
	playAnim("walk", directionToEnum(target))
	state = State.DASHING
	$IdleSoundTimer.paused = false


func moveDashing(delta: float) -> void:
	var nextPos: Vector2 = navAgent.get_next_path_position()
	move_and_collide((nextPos - global_position).normalized() * CHASE_SPEED * delta)


func startReturn() -> void:
	if homeMarker == null:
		state = State.RESTING
		playAnim("rest", facing)
		return
	navAgent.target_position = homeMarker.global_position
	playAnim("walk", directionToEnum(homeMarker.global_position))
	state = State.RETURNING


func moveReturning(delta: float) -> void:
	var nextPos: Vector2 = navAgent.get_next_path_position()
	var dir: Direction = directionToEnum(nextPos)
	if dir != facing:
		playAnim("walk", dir)
	move_and_collide((nextPos - global_position).normalized() * CHASE_SPEED * delta)


func findPlayerInAreas() -> Node2D:
	for body in actionArea.get_overlapping_bodies():
		if body.name == "PlayerMap":
			return body
	for body in attackArea.get_overlapping_bodies():
		if body.name == "PlayerMap":
			return body
	for body in alertArea.get_overlapping_bodies():
		if body.name == "PlayerMap":
			return body
	return null


func _on_navigation_finished() -> void:
	match state:
		State.DASHING:
			playAnim("attack", facing)
			if playerRef != null and actionArea.overlaps_body(playerRef):
				faunaPlayerHit.emit()
				var knockbackDir: Vector2 = (playerRef.global_position - global_position).normalized()
				playerRef.applyKnockback(knockbackDir * KNOCKBACK_FORCE)
				beginHitReturn()
			else:
				state = State.ATTACK_ANIMATION
		State.RETURNING:
			var player: Node2D = findPlayerInAreas()
			if player != null and actionArea.overlaps_body(player) and not tame:
				playerRef = player
				faunaPlayerHit.emit()
				beginHitReturn()
			elif player != null and attackArea.overlaps_body(player) and not tame:
				playerRef = player
				startAttackWait()
			elif player != null:
				playerRef = player
				state = State.ALERT
				playAnim("stand", directionToEnum(player.global_position))
			else:
				state = State.RESTING
				playAnim("rest", facing)


func _on_fauna_sprite_animation_finished() -> void:
	match state:
		State.ALERT:
			if sprite.animation.begins_with("stand_"):
				playAnim("idle", facing)
		State.ATTACK_ANIMATION:
			if sprite.animation.begins_with("attack_"):
				state = State.ATTACK_IDLE
				timer = ATTACK_IDLE_DURATION
				playAnim("idle", facing)


func _on_fauna_alert_area_body_entered(body: Node2D) -> void:
	if body.name != "PlayerMap":
		return
	playerRef = body
	if state in [State.RESTING, State.ALERT_COOLDOWN, State.RETURN_WAITING, State.RETURNING]:
		state = State.ALERT
		playAnim("stand", directionToEnum(body.global_position))


func _on_fauna_alert_area_body_exited(body: Node2D) -> void:
	if body.name != "PlayerMap":
		return
	playerRef = null
	match state:
		State.ALERT, State.ATTACK_WAITING, State.ATTACK_IDLE, State.ALERT_COOLDOWN:
			beginLeaveResponse()


func _on_fauna_attack_collission_body_entered(body: Node2D) -> void:
	if body.name != "PlayerMap" or tame:
		return
	playerRef = body
	if state == State.ALERT:
		startAttackWait()


func _on_fauna_attack_collission_body_exited(body: Node2D) -> void:
	if body.name != "PlayerMap" or tame:
		return
	if state == State.ATTACK_WAITING:
		state = State.ALERT
		playAnim("idle", facing)


func setLabel() -> void:
	$FaunaLabel.clear()
	$FaunaLabel.append_text('[wave freq=8 amp=12][center]' + NPCName + '[/center][/wave]')


func _on_idle_sound_timer_timeout() -> void:
	$IdleSound.play()
	$IdleSoundTimer.wait_time = randf_range(1.0, 3.0)
	$IdleSoundTimer.start()


func _on_fauna_action_area_body_entered(body: Node2D) -> void:
	if body.name != "PlayerMap" or tame:
		return
	if state == State.DASHING:
		return
	faunaPlayerHit.emit()
	beginHitReturn()


func _on_dialogue_area_body_entered(body: Node2D) -> void:
	faunaDialogueEnter.emit(body)


func _on_dialogue_area_body_exited(body: Node2D) -> void:
	faunaDialogueExit.emit(body)


func _on_pet_warthog() -> void:
	Globals.grantAchievement(Globals.ACHIEVEMENTS.PET_WARTHOG)
	$PetSound.play()
	$LoveParticles.emitting = true


func _on_environment_prompt_dialog_action(_actionID: int) -> void:
	Globals.PLAYER_IN_DIALOGUE = true
	DialogueManager.show_dialogue_balloon(dialogue, 'start')

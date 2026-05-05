extends PlayerBase

const PIRATE_WALK_SPEED: float = 230.0
const PIRATE_MAX_WALK_SPEED: float = 445.0
const PIRATE_ACCEL: float = 550.0
const PIRATE_MAX_FALL_SPEED: float = 650.0
const PIRATE_ANIM_SPEED_MIN: float = 1.0
const PIRATE_ANIM_SPEED_MAX: float = 2.8
const PIRATE_JUMP_VELOCITY: float = -360.0
const PIRATE_JUMP_BOOST: float = 1500.0
const PIRATE_JUMP_HOLD_MAX: float = 0.28
const PIRATE_JUMP_MAX_VELOCITY: float = -640.0
const LADDER_CLIMB_SPEED: float = 80.0
const LADDER_GRACE_DURATION: float = 1.0

var pirateGravityUp: float = 1850.0
var pirateGravityDown: float = 2100.0
var PIRATE_DECEL: float = 1000.0
var PIRATE_COYOTE_TIME: float = 0.18

var isOnRope: bool = false
var isOnLadder: bool = false
var snappedLadderBody: RigidBody2D = null
var ladderGraceTimer: float = 0.0
var pirateCoyoteTimer: float = 0.0
var pirateWasOnFloor: bool = false
var pirateJumpHeld: float = 0.0
var pirateIsJumping: bool = false


func _ready() -> void:
	super._ready()
	if Globals.screenController:
		PIRATE_DECEL = 1400.0
		PIRATE_COYOTE_TIME = 0.25


func _physics_process(delta: float) -> void:
	if Globals.PLAYER_IN_DIALOGUE:
		return
	
	if ladderGraceTimer > 0.0:
		ladderGraceTimer -= delta
	
	if isOnRope:
		velocity = Vector2.ZERO
		return
	
	if isOnLadder:
		var usedDirectMove: bool = handleLadderMovement(delta)
		if not usedDirectMove:
			move_and_slide()
		return
	
	if not Globals.PLAYER_PARALYSED:
		handlePirateMovement(delta)
	else:
		velocity = Vector2.ZERO
	
	velocity += knockbackVelocity
	move_and_slide()
	knockbackVelocity = knockbackVelocity.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)


func _input(_event: InputEvent) -> void:
	if Globals.PLAYER_IN_DIALOGUE and $PlayerSprite.animation != "idle":
		_on_idle_timer_timeout()


func handlePirateMovement(delta: float) -> void:
	var onFloor: bool = is_on_floor()
	if onFloor and not pirateWasOnFloor:
		$LandingDust.restart()
		$LandingDust.emitting = true
		$Land.play()
	
	if onFloor:
		pirateCoyoteTimer = PIRATE_COYOTE_TIME
	else:
		pirateCoyoteTimer = maxf(0.0, pirateCoyoteTimer - delta)
	
	pirateWasOnFloor = onFloor
	var inputX: float = Input.get_axis("walk_left", "walk_right")
	if inputX != 0.0:
		velocity.x = move_toward(velocity.x, inputX * PIRATE_WALK_SPEED, PIRATE_ACCEL * delta)
		velocity.x = clampf(velocity.x, -PIRATE_MAX_WALK_SPEED, PIRATE_MAX_WALK_SPEED)
		var speedRatio: float = clampf(abs(velocity.x) / PIRATE_WALK_SPEED, 0.0, 1.0)
		$PlayerSprite.speed_scale = lerpf(PIRATE_ANIM_SPEED_MIN, PIRATE_ANIM_SPEED_MAX, speedRatio)
		if inputX > 0.0:
			setWalkAnimation("walk_right")
		else:
			setWalkAnimation("walk_left")
		if onFloor and not $PlayerWalkEffect.playing:
			playStep()
		$IdleTimer.stop()
	else:
		velocity.x = move_toward(velocity.x, 0.0, PIRATE_DECEL * delta)
		if abs(velocity.x) >= 2.0:
			var speedRatio: float = clampf(abs(velocity.x) / PIRATE_WALK_SPEED, 0.0, 1.0)
			$PlayerSprite.speed_scale = lerpf(PIRATE_ANIM_SPEED_MIN, PIRATE_ANIM_SPEED_MAX, speedRatio)
		else:
			$PlayerSprite.speed_scale = 1.0
		if $PlayerWalkEffect.playing:
			$PlayerWalkEffect.stop()
		if abs(velocity.x) < 2.0:
			if $PlayerSprite.animation != "idle":
				updateIdleAnimation()
			if $IdleTimer.is_stopped():
				$IdleTimer.start()
	
	if Input.is_action_just_pressed("map_action") and pirateCoyoteTimer > 0.0 and not jumpBlock:
		pirateIsJumping = true
		pirateJumpHeld = 0.0
		velocity.y = PIRATE_JUMP_VELOCITY
		pirateCoyoteTimer = 0.0
		if not $PlayerJump.playing:
			$PlayerJump.play()
	
	if pirateIsJumping and Input.is_action_pressed("map_action"):
		if pirateJumpHeld < PIRATE_JUMP_HOLD_MAX:
			pirateJumpHeld += delta
			velocity.y -= PIRATE_JUMP_BOOST * delta
			velocity.y = maxf(velocity.y, PIRATE_JUMP_MAX_VELOCITY)
		else:
			pirateIsJumping = false
	
	if Input.is_action_just_released("map_action"):
		pirateIsJumping = false
	
	if velocity.y < 0.0:
		velocity.y += pirateGravityUp * delta
	else:
		velocity.y += pirateGravityDown * delta
		velocity.y = minf(velocity.y, PIRATE_MAX_FALL_SPEED)


func enterLadder(rung: RigidBody2D) -> bool:
	if ladderGraceTimer > 0.0:
		return false
	if pirateIsJumping and velocity.y < 0.0:
		return false
	isOnLadder = true
	snappedLadderBody = rung
	velocity = Vector2.ZERO
	if $PlayerWalkEffect.playing:
		$PlayerWalkEffect.stop()
	return true


func exitLadder() -> void:
	isOnLadder = false
	snappedLadderBody = null
	ladderGraceTimer = LADDER_GRACE_DURATION


func handleLadderMovement(delta: float) -> bool:
	if snappedLadderBody == null:
		exitLadder()
		return false
	
	global_position.x = snappedLadderBody.global_position.x
	velocity.x = 0.0
	
	var inputY: float = Input.get_axis("walk_up", "walk_down")
	velocity.y = inputY * LADDER_CLIMB_SPEED
	
	if inputY > 0.0:
		global_position.y += LADDER_CLIMB_SPEED * delta
		velocity.y = 0.0
	
	if inputY != 0.0:
		setWalkAnimation("walk_up")
	else:
		if $PlayerSprite.animation != "stand_up":
			$PlayerSprite.animation = "stand_up"
			$PlayerSprite.play()
	
	if Input.is_action_just_pressed("map_action"):
		exitLadder()
		pirateIsJumping = true
		pirateJumpHeld = 0.0
		velocity.y = PIRATE_JUMP_VELOCITY
		pirateCoyoteTimer = 0.0
		if not $PlayerJump.playing:
			$PlayerJump.play()
		return false
	
	return inputY > 0.0


func _on_idle_timer_timeout() -> void:
	if not Globals.PLAYER_IN_DIALOGUE:
		$PlayerSprite.animation = "idle"
		$PlayerSprite.play()


func playStep() -> void:
	if Globals.PLAYER_IN_DIALOGUE:
		return
	$PlayerWalkEffect.play()


func _on_prompt_pickup_action(ID: int) -> void:
	match ID:
		Globals.ITEMS.PIRATE_FLAG:
			jumpBlock = true
			showNotify("FLAG GAINED", 1)
			await get_tree().create_timer(0.5).timeout
			jumpBlock = false


func _on_transition_animation_started(anim_name: StringName) -> void:
	super._on_transition_animation_start(anim_name)

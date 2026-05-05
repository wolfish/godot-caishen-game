extends PlayerBase

var SPEED = 70.0
const BOSS_SPEED = 180.0
const JUMP_VELOCITY = -500.0
const GRAVITY = 1800.0
const PROJECTILE_COOLDOWN = 0.5
const PROJECTILE_SPEED = 500.0

const FOOTSTEP_INTERVAL: float = 10.0
const FOOTSTEP_RADIUS: int = 2
const FOOTSTEP_AMOUNT: int = 3
const FOOTSTEP_LIFETIME: float = 2.5

const playerProjectile: PackedScene = preload("res://scenes/player_projectile.tscn")
const stepLoop = {
	Globals.MAP_AREA.CENTER: [
		preload('res://sound/effect/steps/stepgrass_1.wav'),
		preload("res://sound/effect/steps/stepgrass_2.wav")
	],
	Globals.MAP_AREA.NORTH: [
		preload("res://sound/effect/steps/stepsnow_1.wav"),
		preload("res://sound/effect/steps/stepsnow_2.wav")
	],
	Globals.MAP_AREA.EAST: [
		preload("res://sound/effect/steps/stepdirt_1.wav"),
		preload("res://sound/effect/steps/stepdirt_2.wav")
	],
	Globals.MAP_AREA.WEST: [
		preload("res://sound/effect/steps/stepstone_1.wav"),
		preload("res://sound/effect/steps/stepstone_2.wav")
	],
	Globals.MAP_AREA.HOUSE: [
		preload("res://sound/effect/steps/stepwood_1.wav"),
		preload("res://sound/effect/steps/stepwood_2.wav")
	],
	Globals.MAP_AREA.BOSS: [
		preload("res://sound/effect/steps/stepstone_1.wav"),
		preload("res://sound/effect/steps/stepstone_2.wav")
	],
}
const hearthFull: Texture = preload('res://sprites/player/heart_full.png')
const hearthEmpty: Texture = preload('res://sprites/player/heart_empty.png')

var stepIterator: int = 0
var health: int = 3
var bossMovement: bool = false
var isMovingToMarker: bool = false
var targetMarker: Marker2D = null
var moveSpeed: float = SPEED
var hitGrace: bool = false
var projectileCooldownTimer: float = 0.0
var isShooting: bool = false
var footstepLeft: bool = true
var footstepDistanceAccum: float = 0.0
var footstepTileLayers: Array[TileMapLayer] = []
var lastFootstepTile: Vector2i = Vector2i(-9999, -9999)
var footstepActive: bool = false

signal playerDeath()


func _ready() -> void:
	super._ready()
	for layerPath in ["WorldMap/Ground", "WorldMap/Snow", "WorldMap/ForestGround", "WorldMap/Beach", "WorldMap/Desert"]:
		var layer: TileMapLayer = get_parent().get_node_or_null(layerPath)
		if layer:
			footstepTileLayers.append(layer)
	$FootstepTrail/FootLeft.texture = $FootstepTexture.texture
	$FootstepTrail/FootLeft.amount = FOOTSTEP_AMOUNT
	$FootstepTrail/FootLeft.lifetime = FOOTSTEP_LIFETIME
	$FootstepTrail/FootRight.texture = $FootstepTexture.texture
	$FootstepTrail/FootRight.amount = FOOTSTEP_AMOUNT
	$FootstepTrail/FootRight.lifetime = FOOTSTEP_LIFETIME


func _physics_process(delta: float) -> void:
	if Globals.PLAYER_IN_DIALOGUE:
		return
	
	if not Globals.PLAYER_PARALYSED:
		if isMovingToMarker:
			handleMarkerMovement(delta)
		elif bossMovement:
			handleBossMovement(delta)
		else:
			handleNormalMovement()
	else:
		velocity = Vector2.ZERO
	
	velocity += knockbackVelocity
	move_and_slide()
	knockbackVelocity = knockbackVelocity.move_toward(Vector2.ZERO, KNOCKBACK_FRICTION * delta)
	checkFootstepTile()
	if velocity.length() > 0:
		footstepDistanceAccum += velocity.length() * delta
		if footstepDistanceAccum >= FOOTSTEP_INTERVAL:
			footstepDistanceAccum -= FOOTSTEP_INTERVAL
			spawnFootstep()


func handleNormalMovement() -> void:
	direction.x = Input.get_axis("walk_left", "walk_right")
	direction.y = Input.get_axis("walk_up", "walk_down")
	
	if direction != Vector2.ZERO:
		if !$PlayerWalkEffect.playing:
			playStep()
		direction = direction.normalized()
		velocity = direction * SPEED
		updateWalkAnimation()
		$IdleTimer.stop()
	else:
		if $PlayerWalkEffect.playing:
			$PlayerWalkEffect.stop()
		velocity = Vector2.ZERO
		if $PlayerSprite.animation != "idle":
			updateIdleAnimation()
			if $IdleTimer.is_stopped():
				$IdleTimer.start()


func moveToMarker(marker: Marker2D) -> void:
	targetMarker = marker
	isMovingToMarker = true
	moveSpeed = BOSS_SPEED if bossMovement else SPEED


func handleMarkerMovement(_delta: float) -> void:
	if targetMarker == null:
		isMovingToMarker = false
		return
	
	var distance_to_marker = global_position.distance_to(targetMarker.global_position)
	if distance_to_marker < 10.0:
		isMovingToMarker = false
		targetMarker = null
		velocity = Vector2.ZERO
		if $PlayerWalkEffect.playing:
			$PlayerWalkEffect.stop()
		updateIdleAnimation()
		return
	
	var direction_to_marker = (targetMarker.global_position - global_position).normalized()
	velocity = direction_to_marker * moveSpeed
	updateWalkAnimation()
	
	if !$PlayerWalkEffect.playing:
		playStep()
		
	$IdleTimer.stop()


func handleBossMovement(delta: float) -> void:
	direction.x = Input.get_axis("walk_left", "walk_right")
	direction.y = 0
	
	if projectileCooldownTimer > 0:
		projectileCooldownTimer -= delta
		if projectileCooldownTimer <= 0:
			isShooting = false
	
	if Input.is_action_just_pressed("map_action") and is_on_floor():
		if !$PlayerJump.playing:
			$PlayerJump.play()
		velocity.y = JUMP_VELOCITY
	
	if Input.is_action_just_pressed("shoot_up") and projectileCooldownTimer <= 0:
		shootProjectile()
		projectileCooldownTimer = PROJECTILE_COOLDOWN
	
	velocity.y += GRAVITY * delta
	
	if direction.x != 0:
		if !$PlayerWalkEffect.playing:
			playStep()
		velocity.x = direction.x * BOSS_SPEED
		isShooting = false
		updateWalkAnimation()
		$IdleTimer.stop()
	else:
		if $PlayerWalkEffect.playing:
			$PlayerWalkEffect.stop()
		velocity.x = 0
		if $PlayerSprite.animation != "idle" and not isShooting:
			updateIdleAnimation()
			if $IdleTimer.is_stopped():
				$IdleTimer.start()


func _on_idle_timer_timeout() -> void:
	if !isMovingToMarker and !Globals.PLAYER_IN_DIALOGUE:
		if Globals.CPU != null:
			if Globals.CPU.inFight:
				return
		$PlayerSprite.animation = "idle"
		$PlayerSprite.play()


func updateWalkAnimation() -> void:
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			setWalkAnimation("walk_right")
		else:
			setWalkAnimation("walk_left")
	else:
		if direction.y > 0:
			setWalkAnimation("walk_down")
		else:
			setWalkAnimation("walk_up")


func _input(_event: InputEvent) -> void:
	if Globals.PLAYER_IN_DIALOGUE and $PlayerSprite.animation != "idle":
		_on_idle_timer_timeout()
	if Input.is_action_just_pressed('map_action') and Globals.orchardInProgress:
		$Horn.play()


func _on_prompt_pickup_action(ID: int) -> void:
	match ID:
		Globals.ITEMS.TRASH_BOTTLE_BEER,Globals.ITEMS.TRASH_BOTTLE_SOFT,Globals.ITEMS.TRASH_BOTTLE_WATER,\
		Globals.ITEMS.TRASH_CAN_BIG,Globals.ITEMS.TRASH_CAN_SMALL,Globals.ITEMS.TRASH_CUP,Globals.ITEMS.TRASH_MUG,\
		Globals.ITEMS.TRASH_PIZZA,Globals.ITEMS.TRASH_SODA,Globals.ITEMS.TRASH_BAG:
			showNotify('+1 CLEANLINESS', 1)


func _on_prompt_interact_action(ID: int) -> void:
	match ID:
		Globals.ENVIRONMENT_TYPE.CHEST_CLOSED:
			if !Globals.chestKey:
				showNotify('YOU DO NOT HAVE A KEY', 0)
				Globals.dialogueTopic['woodsman.chest'] = true
				$Closed.play()
				return
			if !Globals.gateKeyPicked:
				showNotify('[rainbow]ACCESS CARD GAINED[/rainbow]', 1, true)
				$Gain.play()
				Globals.gateKeyPicked = true
				Globals.chestOpen.emit()
				return
			showNotify('CHEST IS EMPTY', 0)
		Globals.ENVIRONMENT_TYPE.CHEST_OPEN:
			showNotify('CHEST IS EMPTY', 0)
		Globals.ENVIRONMENT_TYPE.GATE:
			var gateDialogue: DialogueResource = load('res://dialogue/gate.dialogue')
			Globals.PLAYER_IN_DIALOGUE = true
			DialogueManager.show_dialogue_balloon(gateDialogue, 'start')


func playStep() -> void:
	if Globals.PLAYER_IN_DIALOGUE:
		return
	$PlayerWalkEffect.stream = stepLoop[Globals.currentArea][stepIterator]
	stepIterator += 1
	if stepIterator == 2:
		stepIterator = 0
	$PlayerWalkEffect.play()


func checkFootstepTile() -> void:
	if footstepTileLayers.is_empty():
		return
	var tilePos: Vector2i = footstepTileLayers[0].local_to_map(footstepTileLayers[0].to_local(global_position))
	if tilePos == lastFootstepTile:
		return
	lastFootstepTile = tilePos
	var footprintsOn: bool = false
	for layer: TileMapLayer in footstepTileLayers:
		var tileData: TileData = layer.get_cell_tile_data(tilePos)
		if tileData and tileData.get_custom_data("Footprints"):
			footprintsOn = true
			break
	footstepActive = footprintsOn


func spawnFootstep() -> void:
	if not footstepActive:
		return
	var template: CPUParticles2D = $FootstepTrail/FootLeft if footstepLeft else $FootstepTrail/FootRight
	footstepLeft = !footstepLeft
	var mark: CPUParticles2D = template.duplicate() as CPUParticles2D
	$FootstepTrail.add_child(mark)
	mark.restart()
	get_tree().create_timer(FOOTSTEP_LIFETIME).timeout.connect(mark.queue_free)


func healthDrop() -> void:
	if hitGrace or !bossMovement or health == 0:
		return
	$PlayerHit.play()
	var hearth: Sprite2D = get_node('PlayerHealthBar/Health' + str(4-health))
	hearth.texture = hearthEmpty
	$HitGraceAnimation.play('player_hit_grace')
	match health:
		3:
			$HealthAnimation.play('health_down_1')
		2:
			$HealthAnimation.play('health_down_2')
		1:
			Globals.PLAYER_IN_DIALOGUE = true
			$HealthAnimation.play('health_zero')
			$PlayerSprite.animation = 'stand_right'
			$PlayerDeath.play()
			await get_tree().create_timer(1.0).timeout
			$PlayerSprite.rotation_degrees = -90.0
			playerDeath.emit()
	health -= 1


func _on_hit_grace_animation_started(_anim_name: StringName) -> void:
	hitGrace = true


func _on_hit_grace_animation_finished(_anim_name: StringName) -> void:
	hitGrace = false


func healthFightStart() -> void:
	$HealthAnimation.play('health_start')


func healthRestore() -> void:
	$PlayerHealthBar/Health1.texture = hearthFull
	$PlayerHealthBar/Health2.texture = hearthFull
	$PlayerHealthBar/Health3.texture = hearthFull
	health = 3
	$PlayerHealing.play()
	$HealthAnimation.play('health_restore')


func shootProjectile() -> void:
	isShooting = true
	$PlayerSprite.animation = 'stand_up'
	var projectile = playerProjectile.instantiate()
	projectile.global_position = global_position + Vector2(0, -20)
	get_parent().add_child(projectile)
	projectile.setVelocity(Vector2(0, -PROJECTILE_SPEED))


func triggerSpriteExplosion() -> void:
	$PlayerSprite.visible = false
	$SpriteExplosion.emitting = true


func _on_cold_breath_timer_timeout() -> void:
	$ColdBreath.emitting = true


func _on_transition_animation_started(anim_name: StringName) -> void:
	super._on_transition_animation_start(anim_name)

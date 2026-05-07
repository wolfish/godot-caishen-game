extends StaticBody2D


signal CPUDialogueAreaEnter(ID: Globals.NPCID)
signal CPUDialogueAreaExit()
signal CPUFight()
signal CPUHitGround(arm)
signal CPUScreenHitPlayer()
signal CPUFightStage(stage: int)
signal CPUDeath()
signal CPUKilled()
signal CPUSpared()
signal dropFinished


@export var caveReady: bool = false
@export var CPUHealth: int = 130
@export var dropMarker: Marker2D

const ATTACK_CHANCE_PUNCH = 3
const STAGE_1_LIMIT: int = 100
const STAGE_2_LIMIT: int = 70
const STAGE_3_LIMIT: int = 40
const LAST_LIMIT: int = 10
const PROJECTILE_SPEED: float = 150.0


var dialogue = preload('res://dialogue/cpu_boss.dialogue')
const hitSound = [
	preload('res://sound/effect/boss/cpu_hit1.wav'),
	preload('res://sound/effect/boss/cpu_hit2.wav'),
	preload('res://sound/effect/boss/cpu_hit3.wav')
]

@onready var fightCamera: Camera2D = get_node_or_null("../FightCamera")


var currentArmSound: int = 2
var inFight: bool = false
var armAnimationQueue = []
var armMoving: bool = false
var armMoveGeneration: int = 0
var browserMock: String = "I can see you are so determined that you run this game on your system instead of playing in a browser"
var duringAttack: bool = false
var waveTweenLeft: Tween
var waveTweenRight: Tween
var idleTween: Tween
var cameraZoomTween: Tween
var dropEpilogueTween: Tween
var duringFight: bool = false
var fightStage: int = 1
var currentFightMoveRange: int = 400
var currentFightMoveSpeed: float = 0.8
var punchPrepareSpeed: float = 0.2
var punchHitSpeed: float = 0.1
var punchBreakSpeed: float = 1.0
var punchReturnSpeed: float = 0.5
var punchBetweenSpeed: float = 2.0
var floppyAttackSpeed: float = 0.3
var floppyBreakSpeed: float = 2.5
var floppyReturnSpeed: float = 0.5
var floppyAttackCount: int = 3
var userBrowser: String = 'system'
var CPUDead: bool = false
var shutdownSceneCheck: bool = false
var pinkNoise: bool = false
var angryExpression: bool = false
var sadExpression: bool = false
var boredExpression: bool = false
var projectileScene = preload("res://scenes/cpu_floppy_projectile.tscn")


func _ready() -> void:
	Globals.CPU = self
	randomize()
	if Globals.cpuSpared:
		setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.LEFT, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
		setupCaveMode()
		CpuData.loadAllAsciiFiles()
		toggleAngryEyelids(true)
		setExpression('TROLL_SINGLE')
		return
	
	Globals.ProjectileHitCPU.connect(hitCPU)
	
	setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
	setScreenColor(CpuData.SCREEN.LEFT, CpuData.SCREEN_COLOR["GREEN"])
	setScreenColor(CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
	userBrowser = CpuData.getUserBrowser()
	
	if caveReady:
		setupCaveMode()
	
	if Globals.playerDeathcount:
		$MovableNode/CPUMainScreenShader.material.set_shader_parameter("static_noise_intensity", 0.1)
	
	if Globals.playerDeathcount > 1:
		toggleBoredEyelids(true)
		CPUHealth = 110
	elif Globals.playerDeathcount == 1:
		toggleAngryEyelids(true)
	
	CpuData.loadAllAsciiFiles()
	setExpression('MARKET_SINGLE')
	if userBrowser != 'system':
		browserMock = "I see you are using " + userBrowser + " - that's really sad.\nNo wonder you cannot keep up with newest technology if you are living in the past"


func setupCaveMode() -> void:
	$MovableNode/RightArm.visible = false
	$MovableNode/LeftArm.visible = false
	$MovableNode/ScreenOff.visible = false
	$MovableNode/CPUMainScreenShader.visible = true
	$MovableNode/CPUMainScreenLabel.visible = true
	if !Globals.gameFinished:
		$MovableNode/CPUBossBaseSprite/RightMonitorLight/CPUEyeRight.target = Globals.playerInstance
		$MovableNode/CPUBossBaseSprite/LeftMonitorLight/CPUEyeLeft.target = Globals.playerInstance


func setExpression(expression: String) -> void:
	var e = CpuData.EXPRESSION[expression]
	if e.has(CpuData.SCREEN.MAIN):
		applyScreenTexture(%CPUMainScreenLabel, e[CpuData.SCREEN.MAIN])
	if e.has(CpuData.SCREEN.LEFT):
		applyScreenTexture(%LeftScreenLabel, e[CpuData.SCREEN.LEFT])
	if e.has(CpuData.SCREEN.RIGHT):
		applyScreenTexture(%RightScreenLabel, e[CpuData.SCREEN.RIGHT])
	if e.has(CpuData.SCREEN.ARMS):
		applyScreenTexture(%LeftScreenLabel, e[CpuData.SCREEN.ARMS])
		applyScreenTexture(%RightScreenLabel, e[CpuData.SCREEN.ARMS])


func applyScreenTexture(label: TextureRect, screen_data: Dictionary) -> void:
	if screen_data.has('texture') and screen_data['texture'] != null:
		label.texture = screen_data['texture']
	elif screen_data.has('image') and screen_data['image'] != null:
		label.texture = CpuData.createTextureFromAscii(screen_data['image'])


func setScreenColor(screen: int, color: Color = CpuData.SCREEN_COLOR["GREEN"]) -> void:
	match screen:
		CpuData.SCREEN.MAIN:
			%CPUMainScreenLabel.modulate = color
			$MovableNode/LightMainScreen.color = color
		CpuData.SCREEN.LEFT:
			%LeftScreenLabel.modulate = color
			%LightLeftScreen.color = color
		CpuData.SCREEN.RIGHT:
			%RightScreenLabel.modulate = color
			%LightRightScreen.color = color


func fightMove(moveRange: float, speed: float) -> void:
	var cameraCenter: float
	if fightCamera != null:
		cameraCenter = fightCamera.global_position.x
	else:
		cameraCenter = $MovableNode.global_position.x
	
	var leftTarget = cameraCenter - (moveRange+900)
	var rightTarget = cameraCenter + moveRange
	var tween = create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property($MovableNode, "position:x", rightTarget, speed)
	tween.tween_property($MovableNode, "position:x", cameraCenter, speed)
	tween.tween_property($MovableNode, "position:x", leftTarget, speed)
	tween.tween_property($MovableNode, "position:x", cameraCenter, speed)


func moveToCenter() -> void:
	$MovableNode.position.x = 0


func stopMove() -> void:
	var tweens = get_tree().get_processed_tweens()
	for tween in tweens:
		if tween.is_valid():
			tween.kill()


func dropEpilogue(speed: float) -> void:
	if dropEpilogueTween is Tween:
		dropEpilogueTween.kill()
	
	$MovableNode/CPUDrop.play()
	var targetPosition: Vector2 = to_local(dropMarker.global_position)
	
	dropEpilogueTween = create_tween()
	dropEpilogueTween.set_trans(Tween.TRANS_SINE)
	dropEpilogueTween.set_ease(Tween.EASE_IN_OUT)
	dropEpilogueTween.tween_property($MovableNode, "position", targetPosition, speed)
	dropEpilogueTween.tween_callback(func(): dropFinished.emit())


func lastStageMusic() -> void:
	$CPUFightMusic.play(93.0)


func handleZoom(scale: float, speed: float, targetPosition: Vector2) -> void:
	if cameraZoomTween is Tween:
		cameraZoomTween.kill()
	
	var targetZoom = Vector2(scale, scale)
	var cameraParent = fightCamera.get_parent()
	
	cameraZoomTween = create_tween()
	cameraZoomTween.set_trans(Tween.TRANS_SINE)
	cameraZoomTween.set_ease(Tween.EASE_IN_OUT)
	cameraZoomTween.parallel().tween_property(fightCamera, "zoom", targetZoom, speed)
	cameraZoomTween.parallel().tween_property(fightCamera, "position", targetPosition, speed)


func zoomOnCPU(zoom: float, speed: float = 0.5) -> void:
	$MovableNode/CPUBossBaseSprite/RightMonitorLight/CPUEyeRight.target = null
	$MovableNode/CPUBossBaseSprite/LeftMonitorLight/CPUEyeLeft.target = null
	var cameraParent = fightCamera.get_parent()
	handleZoom(zoom, speed, cameraParent.to_local(%CPUZoomMarker.global_position))


func zoomOut(speed: float = 0.5) -> void:
	$MovableNode/CPUBossBaseSprite/RightMonitorLight/CPUEyeRight.target = Globals.playerInstance
	$MovableNode/CPUBossBaseSprite/LeftMonitorLight/CPUEyeLeft.target = Globals.playerInstance
	handleZoom(2, speed, Vector2(316, 100))


func awaitArmMoving() -> void:
	while armMoving:
		await get_tree().process_frame
		if !is_inside_tree():
			return


func moveArm(anim: String, speed: float = 1.0) -> void:
	var myGeneration: int = armMoveGeneration
	await awaitArmMoving()
	if armMoveGeneration != myGeneration:
		return
	
	$MovableNode/ArmsShroud.visible = anim == "BOTH_HIDDEN"
	
	armMoving = true
	var tween = create_tween()
	tween.finished.connect(func(): _on_arm_move_finished(anim))
	
	for arm in CpuData.ARM_POSITION[anim]:
		var bone = get_node(arm)
		tween.parallel().tween_property(bone, "rotation_degrees", CpuData.ARM_POSITION[anim][arm], speed)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN_OUT)


func _on_arm_move_finished(anim: String) -> void:
	armMoving = false
	match anim:
		'PUNCH_LEFT':
			%LeftArmHitSound.play()
			%LeftArmGroundParticles.emitting = true
			CPUHitGround.emit(CpuData.SCREEN.LEFT)
		'PUNCH_RIGHT':
			%RightArmHitSound.play()
			%RightArmGroundParticles.emitting = true
			CPUHitGround.emit(CpuData.SCREEN.RIGHT)


func handleWave(hand: Bone2D, power: float, speed: float) -> void:
	await awaitArmMoving()
	
	var tw = create_tween()
	if hand == %LeftArmBone2:
		waveTweenLeft = tw
	elif hand == %RightArmBone2:
		waveTweenRight = tw
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_IN_OUT)
	
	var origin: float = hand.rotation_degrees
	tw.tween_property(hand, 'rotation_degrees', hand.rotation_degrees + power, speed)
	tw.tween_property(hand, 'rotation_degrees', hand.rotation_degrees - power, speed)
	tw.tween_property(hand, 'rotation_degrees', origin, speed)
	if hand == %LeftArmBone2:
		tw.tween_callback(func(): handWaveLeft(power, speed))
	elif hand == %RightArmBone2:
		tw.tween_callback(func(): handWaveRight(power, speed))


func handWaveLeft(power: float = 5.0, speed: float = 1.0) -> void:
	handleWave(%LeftArmBone2, power, speed)


func handWaveRight(power: float = 5.0, speed: float = 1.0) -> void:
	handleWave(%RightArmBone2, power, speed)


func stopWave() -> void:
	if waveTweenLeft is Tween:
		waveTweenLeft.kill()
	if waveTweenRight is Tween:
		waveTweenRight.kill()


func startIdle() -> void:
	await awaitArmMoving()
	
	var tw = create_tween()
	idleTween = tw
	tw.set_trans(Tween.TRANS_EXPO)
	tw.set_loops()
	
	var originRight1: float = %RightArmBone1.rotation_degrees
	var originRight2: float = %RightArmBone2.rotation_degrees
	var originLeft1: float = %LeftArmBone1.rotation_degrees
	var originLeft2: float = %LeftArmBone2.rotation_degrees
	
	tw.tween_property(%RightArmBone1, 'rotation_degrees', %RightArmBone1.rotation_degrees + 5, 0.4)
	tw.parallel().tween_property(%RightArmBone2, 'rotation_degrees', %RightArmBone2.rotation_degrees + 5, 0.4)
	tw.parallel().tween_property(%LeftArmBone1, 'rotation_degrees', %LeftArmBone1.rotation_degrees + 5, 0.4)
	tw.parallel().tween_property(%LeftArmBone2, 'rotation_degrees', %LeftArmBone2.rotation_degrees + 5, 0.4)
	
	tw.tween_property(%RightArmBone1, 'rotation_degrees', %RightArmBone1.rotation_degrees - 5, 0.4)
	tw.parallel().tween_property(%RightArmBone2, 'rotation_degrees', %RightArmBone2.rotation_degrees - 5, 0.4)
	tw.parallel().tween_property(%LeftArmBone1, 'rotation_degrees', %LeftArmBone1.rotation_degrees - 5, 0.4)
	tw.parallel().tween_property(%LeftArmBone2, 'rotation_degrees', %LeftArmBone2.rotation_degrees - 5, 0.4)
	
	tw.tween_property(%RightArmBone1, 'rotation_degrees', originRight1, 0.2)
	tw.parallel().tween_property(%RightArmBone2, 'rotation_degrees', originRight2, 0.2)
	tw.parallel().tween_property(%LeftArmBone1, 'rotation_degrees', originLeft1, 0.2)
	tw.parallel().tween_property(%LeftArmBone2, 'rotation_degrees', originLeft2, 0.2)


func stopIdle() -> void:
	if idleTween is Tween:
		idleTween.kill()
	moveArm('FIGHT_IDLE')


func floppyAttack() -> void:
	if !duringFight or !inFight or Globals.PAUSED:
		return
	$MovableNode/CPUFloppyAttack.play()
	$CPUFloppyLightsAnimation.play('blink_floppy')
	if fightStage == 1:
		stopMove()
	duringAttack = true
	stopWave()
	stopIdle()
	setExpression('ATTACK_FLOPPY')
	$CPUFloppyAnimation.play('floppy_start')
	setScreenColor(CpuData.SCREEN.LEFT, CpuData.SCREEN_COLOR["BLUE"])
	setScreenColor(CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["BLUE"])
	setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["RED"])
	moveArm('FLOPPY_ATTACK', 0.2)
	await get_tree().create_timer(1.0, false).timeout
	if !inFight:
		$CPUFloppyAnimation.play('floppy_end')
		$MovableNode/CPUFloppyAttack.stop()
		setScreenColor(CpuData.SCREEN.LEFT, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
		duringAttack = false
		return
	for bullet in range(floppyAttackCount):
		if !inFight:
			$CPUFloppyAnimation.play('floppy_end')
			$MovableNode/CPUFloppyAttack.stop()
			setScreenColor(CpuData.SCREEN.LEFT, CpuData.SCREEN_COLOR["GREEN"])
			setScreenColor(CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
			setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
			duringAttack = false
			return
		spawnFloppyProjectiles()
		await get_tree().create_timer(floppyAttackSpeed, false).timeout
		if (bullet+1) % 3 == 0 and (bullet+1) != floppyAttackCount:
			await get_tree().create_timer(1, false).timeout
	await get_tree().create_timer(floppyBreakSpeed, false).timeout
	$CPUFloppyAnimation.play('floppy_end')
	$MovableNode/CPUFloppyAttack.stop()
	if inFight:
		setExpression('CREEPY_SMILE')
	setScreenColor(CpuData.SCREEN.LEFT, CpuData.SCREEN_COLOR["GREEN"])
	setScreenColor(CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
	setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
	if inFight:
		moveArm('FIGHT_IDLE', floppyReturnSpeed)
	duringAttack = false
	if duringFight and inFight:
		startIdle()
		fightMove(currentFightMoveRange,currentFightMoveSpeed)


func spawnFloppyProjectiles() -> void:
	var parentScene = get_parent()
	if parentScene == null:
		return
	
	for i in range(3):
		var floppyMarker = $MovableNode.get_node('Floppy' + str(i+1) + 'Marker')
		var projectile = projectileScene.instantiate()
		projectile.position = floppyMarker.global_position
		projectile.rotation = floppyMarker.global_rotation
		projectile.connect('playerHit', parentScene._on_ground_projectile_hit_player)
		var direction = Vector2(sin(floppyMarker.global_rotation), cos(floppyMarker.global_rotation))
		projectile.setVelocity(direction * PROJECTILE_SPEED)
		parentScene.add_child(projectile)


func punchGround(arm: int) -> void:
	if !duringFight or !inFight or Globals.PAUSED:
		return
	stopMove()
	armMoveGeneration += 1
	armMoving = false
	duringAttack = true
	var screen: String
	var secondScreen: String
	match arm:
		CpuData.SCREEN.LEFT:
			screen = 'LEFT'
			if fightStage > 1:
				secondScreen = 'RIGHT'
		CpuData.SCREEN.RIGHT:
			screen = 'RIGHT'
			if fightStage > 1:
				secondScreen = 'LEFT'
	
	stopWave()
	stopIdle()
	setExpression('ATTACK_HAMMER')
	setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["RED"])
	setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["RED"])
	moveArm("PUNCH_" + screen + "_PREPARE", punchPrepareSpeed)
	$MovableNode/ArmHitReady.play()
	if !inFight:
		duringAttack = false
		setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.LEFT if secondScreen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
		return
	moveArm('PUNCH_' + screen, punchHitSpeed)
	if fightStage > 1:
		await get_tree().create_timer(punchBetweenSpeed, false).timeout
		if !inFight:
			duringAttack = false
			setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
			setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
			setScreenColor(CpuData.SCREEN.LEFT if secondScreen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
			return
		setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.LEFT if secondScreen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["RED"])
		moveArm('PUNCH_' + secondScreen, punchHitSpeed)
	if fightStage == 4:
		setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["YELLOW"])
		setExpression('WINK_SINGLE')
		$CPUBlink.play()
		await get_tree().create_timer(punchBetweenSpeed, false).timeout
		if !inFight:
			duringAttack = false
			setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
			setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
			setScreenColor(CpuData.SCREEN.LEFT if secondScreen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
			return
		setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
		setScreenColor(CpuData.SCREEN.LEFT if secondScreen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["RED"])
		setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["RED"])
		moveArm('PUNCH_' + screen, punchHitSpeed)
	await get_tree().create_timer(punchBreakSpeed, false).timeout
	if inFight:
		setExpression('CREEPY_SMILE')
	setScreenColor(CpuData.SCREEN.MAIN, CpuData.SCREEN_COLOR["GREEN"])
	setScreenColor(CpuData.SCREEN.LEFT if screen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
	if fightStage > 1:
		setScreenColor(CpuData.SCREEN.LEFT if secondScreen == "LEFT" else CpuData.SCREEN.RIGHT, CpuData.SCREEN_COLOR["GREEN"])
	if inFight:
		moveArm('FIGHT_IDLE', punchReturnSpeed)
	duringAttack = false
	if duringFight and inFight:
		startIdle()
		fightMove(currentFightMoveRange,currentFightMoveSpeed)


func startFight() -> void:
	$PowerOnArea.monitoring = false
	$PowerOnArea/CollisionShape2D.disabled = true
	$PowerOnArea/CollisionShape2D2.disabled = true
	$PowerOnArea/CollisionShape2D3.disabled = true
	$PowerOnArea/CollisionShape2D4.disabled = true
	inFight = true
	duringFight = true
	showArms()
	$CPUHorrorMusic.stop()
	$CPUFightMusic.play()
	
	stopWave()
	moveArm("FIGHT_IDLE")
	handWaveLeft(30.0, 0.4)
	handWaveRight(30.0, 0.4)
	CPUFight.emit()
	await get_tree().create_timer(3.0).timeout
	
	var punchChance: int
	while duringFight:
		if !is_inside_tree():
			return
		if duringAttack or !inFight or Globals.PAUSED:
			await get_tree().process_frame
			continue
		await get_tree().create_timer(randf_range(3.0,5.0)).timeout
		if !is_inside_tree():
			return
		punchChance = randi_range(1,ATTACK_CHANCE_PUNCH)
		if punchChance == 1:
			punchGround(CpuData.SCREEN.LEFT)
		if punchChance == 2:
			punchGround(CpuData.SCREEN.RIGHT)
		if punchChance == 3:
			floppyAttack()


func showArms() -> void:
	$MovableNode/LeftArm.visible = true
	$MovableNode/RightArm.visible = true


func disableArmHitboxes(arm: Node2D) -> void:
	for area in arm.find_children("*", "Area2D", true, false):
		area.monitoring = false
		area.monitorable = false


func shutdownScene() -> void:
	shutdownSceneCheck = true
	$MovableNode/CPUEffect.stream = CpuData.CPUEffect["POWER_OFF"]
	$MovableNode/CPULoop.stop()
	$MovableNode/CPUEffect.play()
	$CPUMainScreenAnimation.play('power_off')
	$MovableNode/LightMainScreen.visible = false
	$PowerOnArea.monitoring = true
	$PowerOnArea/CollisionShape2D.disabled = false
	$PowerOnArea/CollisionShape2D2.disabled = false
	$PowerOnArea/CollisionShape2D3.disabled = false
	$PowerOnArea/CollisionShape2D4.disabled = false
	CPUDialogueAreaExit.emit()


func playHitSound() -> void:
	$MovableNode/CPUHit.stream = hitSound[randi_range(0,2)]
	$MovableNode/CPUHit.play()


func nextFightStage(stage: int) -> void:
	if !duringFight:
		return
	Globals.dialogueEnded.emit()
	moveArm('FIGHT_IDLE')
	if stage == 2:
		currentFightMoveRange = 600
		currentFightMoveSpeed = 0.5
		punchBreakSpeed = 0.5
		punchHitSpeed = 0.2
		punchReturnSpeed = 0.3
		floppyAttackSpeed = 0.2
		floppyBreakSpeed = 1.0
		floppyAttackCount = 4
	elif stage == 3:
		currentFightMoveRange = 600
		currentFightMoveSpeed = 0.4
		floppyAttackCount = 6
		%CPUEyeLeft.setBloody()
		toggleAngryEyelids(true)
	elif stage == 4:
		currentFightMoveSpeed = 0.3
		floppyAttackCount = 7
		%CPUEyeRight.setBloody()
	
	fightStage = stage
	$CPUFightMusic.volume_db = 4
	Globals.playerInstance.hitGrace = false
	Globals.playerInstance.healthRestore()
	inFight = true
	fightMove(currentFightMoveRange,currentFightMoveSpeed)


func hitCPU(screen: int) -> void:
	CPUHealth -= 1
	if CPUHealth == LAST_LIMIT:
		$MovableNode/CPUMainScreenBroken2.visible = true
		$MovableNode/CPUMainScreenBroken2/BrokenSparks.startEffect()
		CPUFightStage.emit(fightStage)
		$CPUGlassBreak.play()
	
	if CPUHealth == STAGE_1_LIMIT or CPUHealth == STAGE_2_LIMIT or CPUHealth == STAGE_3_LIMIT or CPUHealth == 0:
		var stageDialogue: String
		var nextStage: int = 2
		if CPUHealth == STAGE_1_LIMIT:
			%LeftScreenBroken.visible = true
			%LeftScreenBroken/BrokenSparks.startEffect()
			stageDialogue = "firstStageBreak"
		elif CPUHealth == STAGE_2_LIMIT:
			%RightScreenBroken.visible = true
			%RightScreenBroken/BrokenSparks.startEffect()
			stageDialogue = "secondStageBreak"
			nextStage = 3
		elif CPUHealth == STAGE_3_LIMIT:
			pinkNoise = true
			$PinkNoiseTimer.start()
			$MovableNode/CPUMainScreenBroken1.visible = true
			$MovableNode/CPUMainScreenBroken1/BrokenSparks.startEffect()
			nextStage = 4
			if Globals.stage3Reached:
				stageDialogue = "thirdStageBreakShort"
			else:
				stageDialogue = "thirdStageBreak"
				Globals.stage3Reached = true
		elif CPUHealth == 0:
			$MovableNode/CPUMainScreenBroken3.visible = true
			$MovableNode/CPUMainScreenBroken3/BrokenSparks.startEffect()
			cpuDeath()
			return
		moveToCenter()
		armMoveGeneration += 1
		armMoving = false
		$CPUFightMusic.volume_db = -8
		inFight = false
		Globals.playerInstance.hitGrace = true
		CPUFightStage.emit(fightStage)
		$CPUGlassBreak.play()
		if Globals.playerDeathcount > 1 and nextStage < 4:
			duringAttack = false
			nextFightStage(nextStage)
			return
		stopMove()
		Globals.PLAYER_IN_DIALOGUE = true
		moveArm('FIGHT_IDLE')
		DialogueManager.show_dialogue_balloon(dialogue, stageDialogue)
		return
	playHitSound()

	var screenSprite: Sprite2D
	var screenTexture: TextureRect
	var lastTextureModulate: Color
	match screen:
		CpuData.SCREEN.RIGHT:
			screenSprite = %RightScreenSprite
			screenTexture = screenSprite.get_node('TextureRect')
		CpuData.SCREEN.LEFT:
			screenSprite = %LeftScreenSprite
			screenTexture = screenSprite.get_node('TextureRect')
		CpuData.SCREEN.MAIN:
			screenSprite = $MovableNode/CPUBossBaseSprite
			screenTexture = %CPUMainScreenLabel
			lastTextureModulate = screenTexture.modulate
	
	screenTexture.modulate = Color(255,255,255)
	screenSprite.modulate = Color(255,255,255)
	await get_tree().create_timer(0.1).timeout
	if !is_inside_tree():
		return
	screenTexture.modulate = lastTextureModulate if screen == CpuData.SCREEN.MAIN else Color(1,1,1,1)
	screenSprite.modulate = Color(1,1,1,1)


func playerDeath() -> void:
	duringFight = false
	$CPUFightMusic.stop()
	stopIdle()
	stopMove()
	stopWave()
	setExpression('CREEPY_SMILE')
	moveArm("FIGHT_IDLE")
	handWaveLeft(30.0, 0.4)
	handWaveRight(30.0, 0.4)


func cpuDeath() -> void:
	CPUDead = true
	moveToCenter()
	armMoveGeneration += 1
	armMoving = false
	inFight = false
	Globals.playerInstance.hitGrace = true
	$CPUGlassBreak.play()
	stopMove()
	$MovableNode/RightArm.visible = false
	$MovableNode/LeftArm.visible = false
	%LeftScreenBroken/BrokenSparks.queue_free()
	%RightScreenBroken/BrokenSparks.queue_free()
	$CPUDeathAnimation.play('cpu_death')
	$CPUFightMusic.stop()
	$MovableNode/CPUDeath.play()
	CPUDeath.emit()
	setExpression('EYE_SINGLE')
	toggleAngryEyelids(false)
	$MovableNode/DialogueArea.position = Vector2(375,-200)


func playHorrorMusic(quick: bool = false) -> void:
	if $CPUHorrorMusic.playing: return
	var tween = create_tween()
	$CPUHorrorMusic.play()
	tween.tween_property($CPUHorrorMusic, "volume_db", 0, 5.0 if !quick else 2.0)


func stopHorrorMusic() -> void:
	var tween = create_tween()
	tween.tween_property($CPUHorrorMusic, "volume_db", -60, 5.0)
	$CPUHorrorMusic.stop()


func stopFightMusic() -> void:
	$CPUFightMusic.stop()


func playEffect(effect: String) -> void:
	$MovableNode/CPUEffect.stream = CpuData.CPUEffect[effect]
	$MovableNode/CPUEffect.play()


func playLoop(loop: String) -> void:
	$MovableNode/CPULoop.stream = CpuData.CPUEffect[loop]
	$MovableNode/CPULoop.play()


func stopLoop() -> void:
	$MovableNode/CPULoop.stream = CpuData.CPUEffect["HUM_LOOP"]
	$MovableNode/CPULoop.play()


func getArmProjectileMarker(arm) -> Marker2D:
	match arm:
		CpuData.SCREEN.LEFT:
			return $MovableNode/LeftArm/LeftArmBone1/LeftArmBone2/LeftArmBone3/LeftScreenSprite/LeftProjectileMarker
		CpuData.SCREEN.RIGHT:
			return $MovableNode/RightArm/RightArmBone1/RightArmBone2/RightArmBone3/RightScreenSprite/RightProjectileMarker
	return


func _on_dialogue_area_body_entered(body: Node2D) -> void:
	if body.name != "PlayerMap" or shutdownSceneCheck:
		return
	CPUDialogueAreaEnter.emit(Globals.NPCID.CPU_BOSS)


func _on_dialogue_area_body_exited(body: Node2D) -> void:
	if body.name != "PlayerMap":
		return
	CPUDialogueAreaExit.emit()


func _on_dialog_action(_ID: int) -> void:
	if inFight:
		return
	Globals.PLAYER_IN_DIALOGUE = true
	var cpuDialog: String = "start" if Globals.playerDeathcount == 0 else "fightRetry"
	if Globals.playerDeathcount == 2:
		cpuDialog = 'bored'
	if Globals.playerDeathcount > 2:
		cpuDialog = 'immediateStart'
	if CPUDead:
		cpuDialog = "deathScene"
	if Globals.gameFinished:
		cpuDialog = "epilogue"
	DialogueManager.show_dialogue_balloon(dialogue, cpuDialog)


func _on_power_on_area_body_entered(body: Node2D) -> void:
	if body.name != "PlayerMap" or inFight:
		return
	$PowerOnArea.set_deferred("monitoring", false)
	$PowerOnArea/CollisionShape2D.set_deferred("disabled", true)
	$PowerOnArea/CollisionShape2D2.set_deferred("disabled", true)
	$PowerOnArea/CollisionShape2D3.set_deferred("disabled", true)
	$PowerOnArea/CollisionShape2D4.set_deferred("disabled", true)
	
	Globals.playerInstance.moveToMarker($PowerOnPosition)
	while Globals.playerInstance.isMovingToMarker:
		await get_tree().process_frame
	
	%CPUEyeRight/EyelidAnimation.play('wake_up')
	%CPUEyeLeft/EyelidAnimation.play('wake_up')
	Globals.PLAYER_IN_DIALOGUE = true
	$MovableNode/CPUEffect.stream = CpuData.CPUEffect["POWER_ON"]
	$MovableNode/CPUEffect.play()
	await get_tree().create_timer(2.0).timeout
	Globals.playerInstance.setWalkAnimation('stand_up')
	$CPUMainScreenAnimation.play('power_on')
	await $CPUMainScreenAnimation.animation_finished
	setExpression('EXTATIC_SINGLE')
	$MovableNode/LightMainScreen.visible = true
	$MovableNode/CPULoop.play()
	await get_tree().create_timer(3.0).timeout
	DialogueManager.show_dialogue_balloon(dialogue, "afterShutdown")


func _on_left_monitor_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		CPUScreenHitPlayer.emit()


func _on_right_monitor_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		CPUScreenHitPlayer.emit()


func _on_cpu_death_finished() -> void:
	toggleSadEyelids(true)
	$MovableNode/CPUMainScreenBroken1/BrokenSparks/CPUParticles2D.lifetime = 0.5
	$MovableNode/CPUMainScreenBroken2/BrokenSparks/CPUParticles2D.lifetime = 0.5
	$MovableNode/CPUMainScreenBroken3/BrokenSparks/CPUParticles2D.lifetime = 0.5


func pinkNoiseEffect(sound: AudioStreamPlayer2D, shader: ColorRect, timer: Timer) -> void:
	shader.material.set_shader_parameter("static_noise_intensity", 1.0)
	sound.play()
	await get_tree().create_timer(randf_range(0.5, 1.0)).timeout
	sound.stop()
	shader.material.set_shader_parameter("static_noise_intensity", 0.1)
	timer.wait_time = randf_range(3.0, 6.0)
	timer.start()


func _on_pink_noise_timer_timeout() -> void:
	if !pinkNoise:
		return
	pinkNoiseEffect(%PinkNoise, $MovableNode/CPUMainScreenShader, $PinkNoiseTimer)


func cpuSpared() -> void:
	Globals.endDialogue()
	$MovableNode/DialogueArea.queue_free()
	%CPUMainScreenLabel.visible = false
	$MovableNode/LightMainScreen.visible = false
	$MovableNode/CPUMainScreenShader.visible = false
	$MovableNode/CPUEffect.stream = CpuData.CPUEffect["POWER_OFF"]
	$MovableNode/CPULoop.stop()
	$MovableNode/CPUEffect.play()
	pinkNoise = false
	$CPUFinalAnimation.play('cpu_spare')
	%CPUEyeLeft/EyelidAnimation.play('spare')
	%CPUEyeRight/EyelidAnimation.play('spare')
	Globals.cpuSpared = true
	Globals.cpuKilled = false
	CPUSpared.emit()


func cpuKilled() -> void:
	Globals.endDialogue()
	$MovableNode/DialogueArea.queue_free()
	$MovableNode/CPUKilled.play()
	%CPUMainScreenLabel.visible = false
	$MovableNode/LightMainScreen.visible = false
	$MovableNode/CPUMainScreenShader.visible = false
	$MovableNode/CPUEffect.stream = CpuData.CPUEffect["POWER_OFF"]
	$MovableNode/CPULoop.stop()
	$MovableNode/CPUEffect.play()
	pinkNoise = false
	$CPUFinalAnimation.play('cpu_kill')
	%CPUEyeLeft/EyeAnimation.play('death')
	%CPUEyeRight/EyeAnimation.play('death')
	%CPUOscillator/BackgroundLightAnimation.play('death')
	stopBlinkTimer()
	Globals.cpuSpared = false
	Globals.cpuKilled = true
	CPUKilled.emit()


func _on_cpu_final_animation_finished(anim_name: StringName) -> void:
	$MovableNode/CPUMainScreenBroken1/BrokenSparks.queue_free()
	$MovableNode/CPUMainScreenBroken2/BrokenSparks.queue_free()
	$MovableNode/CPUMainScreenBroken3/BrokenSparks.queue_free()
	if anim_name == 'cpu_kill':
		$MovableNode/CPUKilled.stop()


func startBlinkTimer() -> void:
	$BlinkTimer.start()


func stopBlinkTimer() -> void:
	$BlinkTimer.stop()


func _on_blink_timer_timeout() -> void:
	var blinkSpeed: float = randf_range(1.0, 2.0)
	var blinkRight: String
	var blinkLeft: String
	if sadExpression:
		blinkRight = 'blink_angry_left'
		blinkLeft = 'blink_angry_right'
	elif angryExpression:
		blinkRight = 'blink_angry_right'
		blinkLeft = 'blink_angry_left'
	elif boredExpression:
		blinkRight = 'bored_blink'
		blinkLeft = 'bored_blink'
	else:
		blinkRight = 'blink'
		blinkLeft = 'blink'
	%CPUEyeRight/EyelidAnimation.speed_scale = blinkSpeed
	%CPUEyeRight/EyelidAnimation.play(blinkRight)
	%CPUEyeLeft/EyelidAnimation.speed_scale = blinkSpeed
	%CPUEyeLeft/EyelidAnimation.play(blinkLeft)
	
	$BlinkTimer.wait_time = randf_range(3.0,5.0)
	if !CPUDead:
		$BlinkTimer.start()


func expandEyes(forward: bool) -> void:
	if forward:
		%CPUEyeRight/EyeAnimation.play("expand")
		%CPUEyeLeft/EyeAnimation.play("expand")
	else:
		%CPUEyeRight/EyeAnimation.play_backwards("expand")
		%CPUEyeLeft/EyeAnimation.play_backwards("expand")


func toggleSillyEyes(toggle: bool) -> void:
	if toggle:
		$CPUMawAnimation.play('tounge')
		%CPUEyeLeft.target = %CPUEyeLeft/LeftInnerMarker
		%CPUEyeRight.target = %CPUEyeRight/RightInnerMarker
	else:
		$CPUMawAnimation.play_backwards('tounge')
		%CPUEyeLeft.target = Globals.playerInstance
		%CPUEyeRight.target = Globals.playerInstance


func toggleAngryEyelids(toggle: bool) -> void:
	if toggle and !angryExpression:
		angryExpression = true
		%CPUEyeRight/EyelidAnimation.play('angry_right')
		%CPUEyeLeft/EyelidAnimation.play('angry_left')
	elif !toggle and angryExpression:
		angryExpression = false
		%CPUEyeRight/EyelidAnimation.play_backwards('angry_right')
		%CPUEyeLeft/EyelidAnimation.play_backwards('angry_left')


func toggleSadEyelids(toggle: bool) -> void:
	if toggle and !sadExpression:
		sadExpression = true
		%CPUEyeRight/EyelidAnimation.play('angry_left')
		%CPUEyeLeft/EyelidAnimation.play('angry_right')
	elif !toggle and sadExpression:
		sadExpression = false
		%CPUEyeRight/EyelidAnimation.play_backwards('angry_left')
		%CPUEyeLeft/EyelidAnimation.play_backwards('angry_right')


func toggleBoredEyelids(toggle: bool) -> void:
	if toggle and !boredExpression:
		boredExpression = true
		%CPUEyeRight/EyelidAnimation.play('bored')
		%CPUEyeLeft/EyelidAnimation.play('bored')
	elif !toggle and boredExpression:
		boredExpression = false
		%CPUEyeRight/EyelidAnimation.play_backwards('bored')
		%CPUEyeLeft/EyelidAnimation.play_backwards('bored')


func _on_cpu_floppy_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'floppy_end':
		$CPUFloppyLightsAnimation.play('RESET')


func groundHitSound(both: bool = false) -> void:
	%LeftArmHitSound.play()
	if both:
		%RightArmHitSound.play()


func _on_action_prompt_dialog_action(ID: Globals.NPCID) -> void:
	if ID != Globals.NPCID.CPU_BOSS: return
	Globals.currentNPC = ID
	Globals.PLAYER_IN_DIALOGUE = true
	DialogueManager.show_dialogue_balloon(dialogue, 'epilogue')

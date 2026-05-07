extends Node2D

signal CPUDead

const PROJECTILE_SPEED: float = 500.0

var entranceSoundPassed: bool = false
var shakeTimer: Timer
var originalCameraOffset: Vector2
var isShaking: bool = false
var shakeMagnitude: float = 0.0
var shakeTimeRemaining: float = 0.0
var mainScene: PackedScene = preload("res://scenes/main_game.tscn")


func _ready() -> void:
	if Globals.screenController:
		$PlayerMap.add_child(Globals.mobileController.instantiate())
	Globals.controllerConnectionChanged.connect(_on_controller_connection_changed)
	_on_controller_connection_changed(Globals.controllerEnabled)
	$CaveExitArea/CollisionShape2D.disabled = true
	$PlayerMap.connect('playerDeath',_on_playerDeath)
	Globals.changeArea(Globals.MAP_AREA.BOSS)
	$PlayerMap.z_index = 5
	$PlayerMap/PlayerLightOccluder.visible = false
	$PlayerMap/PlayerCamera.zoom = Vector2(2.0,2.0)
	$PlayerMap/LoadingText.position = Vector2(50, -20)
	if Globals.playerDeathcount:
		$BossBlockade.enabled = true
		$RestartBackground.material.set_shader_parameter("progress", 1.0)
		$RestartAnimation.play('restart_finished')
		$PlayerMap.position = $RestartMarker.position
		$PlayerMap/PlayerWalkEffect.bus = 'Cave'
		$PlayerMap/PlayerLightOccluder.visible = true
		$BossCaveMap/WallLamp.switchOn()
		$BossCaveMap/WallLamp2.switchOn()
		$BossCaveMap/WallLamp3.switchOn()
		$BossCaveMap/WallLamp4.switchOn()
		$BossCaveMap/WallLamp5.switchOn()
		$BossCaveMap/WallLamp6.switchOn()
		$PlayerMap/PlayerCamera.reset_smoothing()
		$PlayerMap/PlayerCamera.reset_physics_interpolation()
		$PlayerMap/PlayerCamera.offset = Vector2(0,-140)
		var burn_field = preload("res://scenes/burn_field.tscn").instantiate()
		burn_field.position = $PlayerMap.position
		$PlayerMap.shakeGround(2,1)
		add_child(burn_field)
		burn_field.burnDone.connect(func():
			Globals.endDialogue()
		)
	else:
		$PlayerMap/PlayerCamera.offset = Vector2(0,-140)
		$PlayerMap/TransitionRect.material.set_shader_parameter("progress", 1.0)
		$PlayerMap/TransitionAnimation.play("trans_out")
		Globals.endDialogue()
	
	shakeTimer = Timer.new()
	shakeTimer.one_shot = true
	add_child(shakeTimer)
	$CPUBoss.CPUScreenHitPlayer.connect(_on_cpu_screen_hit_player)


func _on_controller_connection_changed(connected: bool) -> void:
	$FightControlsInfo/FightControlsNode/ButtonA.visible = !connected
	$FightControlsInfo/FightControlsNode/ButtonD.visible = !connected
	$FightControlsInfo/FightControlsNode/DpadControl.visible = connected
	$FightControlsInfo/FightControlsNode/StickControl.visible = connected
	$FightControlsInfo/FightControlsNode/ButtonAControl.visible = connected
	$FightControlsInfo/FightControlsNode/ButtonW.texture = preload('res://sprites/ui/key_w.png') if !connected else preload('res://sprites/ui/controller/button_x_icon.png')
	$FightControlsInfo/FightControlsNode/ButtonSpace.visible = !connected


func _process(delta: float) -> void:
	if isShaking:
		shakeTimeRemaining -= delta
		if shakeTimeRemaining <= 0:
			isShaking = false
			$FightCamera.offset = originalCameraOffset
		else:
			applyShake(shakeMagnitude)


func _on_cpu_boss_cpu_fight() -> void:
	$BossBlockade.enabled = true
	$PlayerMap/DialogueAction.visible = false
	$FightAnimation.play('fight_start')
	$BossCaveMap/CanvasModulate.visible = false
	$FightFloor/CollisionShape2D.disabled = false
	$FightAreaLimits/FightAreaLimitLeft.disabled = false
	$FightAreaLimits/FightAreaLimitRight.disabled = false
	$PlayerMap/PlayerCamera.enabled = false
	$PlayerMap/PlayerSprite.animation = 'stand_up'
	$FightCamera.reset_physics_interpolation()
	$FightCamera.enabled = true
	$FightControlsInfo/FightControlsNode/FightControlsAnimation.play('controls_show')


func _on_enterance_sound_body_entered(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/PlayerLightOccluder.visible = !$PlayerMap/PlayerLightOccluder.visible
	if entranceSoundPassed or body.name != "PlayerMap":
		return
	$PlayerMap/PlayerWalkEffect.bus = 'Cave' if $PlayerMap/PlayerWalkEffect.bus == 'Effect' else 'Effect'


func shakeGround(magnitude: float, shakeDuration: float) -> void:
	if isShaking:
		return
	
	isShaking = true
	shakeMagnitude = magnitude
	shakeTimeRemaining = shakeDuration
	originalCameraOffset = $FightCamera.offset
	applyShake(magnitude)


func applyShake(magnitude: float) -> void:
	if !isShaking:
		return
	
	var shakeOffset = Vector2(
		randf_range(-magnitude, magnitude),
		randf_range(-magnitude, magnitude)
	)
	$FightCamera.offset = originalCameraOffset + shakeOffset


func _on_fight_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fight_start":
		$PlayerMap.bossMovement = true
		$PlayerMap.healthFightStart()
		await get_tree().create_timer(0.5).timeout
		Globals.endDialogue()
	elif anim_name == "fight_end":
		shakeGround(25.0,1.0)
		$FightFloor.queue_free()


func _on_cpu_fight_stage(stage: int) -> void:
	shakeGround(25.0, 2.0)


func fireGroundProjectile(projectileInstance: Area2D, marker: Marker2D, left: bool) -> void:
	projectileInstance.connect('playerHit', _on_ground_projectile_hit_player)
	projectileInstance.position = marker.global_position
	projectileInstance.setVelocity(Vector2(-PROJECTILE_SPEED if left else PROJECTILE_SPEED, 0))
	add_child(projectileInstance)


func _on_cpu_hit_ground(arm) -> void:
	shakeGround(10.0, 0.5)
	var marker: Marker2D = $CPUBoss.getArmProjectileMarker(arm)
	var projectileScene = preload("res://scenes/cpu_ground_projectile.tscn")
	var projectileLeft = projectileScene.instantiate()
	var projectileRight = projectileScene.instantiate()
	fireGroundProjectile(projectileLeft, marker, true)
	fireGroundProjectile(projectileRight, marker, false)


func _on_ground_projectile_hit_player() -> void:
	$PlayerMap.healthDrop()


func _on_cpu_screen_hit_player() -> void:
	$PlayerMap.healthDrop()


func _on_fight_controls_animation_finished(anim_name: StringName) -> void:
	Globals.CPU.shutdownSceneCheck = false
	Globals.CPU.fightMove(400,0.8)


func _on_playerDeath() -> void:
	Globals.playerDeathcount += 1
	$CPUBoss/CPUFightMusic.stop()
	$DeathAnimation.play('player_death')
	$DeathMusic1.play()
	$CPUBoss.playerDeath()
	$GameOverScreen.visible = true
	$GameOverScreen/Panel/RestartButton.grab_focus()


func _on_death_music_1_finished() -> void:
	$DeathMusic2.play()


func _on_restart_button_pressed() -> void:
	var burnField = preload("res://scenes/burn_field.tscn").instantiate()
	burnField.position = $PlayerMap.position
	add_child(burnField)
	shakeGround(2,1)
	$RestartAnimation.play('restart_fight')
	Globals.PLAYER_IN_DIALOGUE = true


func _on_restart_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'restart_fight':
		get_tree().change_scene_to_file("res://scenes/boss_cave.tscn")


func _on_cpu_death() -> void:
	$BossCaveMap/CanvasModulate.visible = true
	$FightAreaLimits/FightAreaLimitLeft.set_deferred("disabled", true)
	$FightAreaLimits/FightAreaLimitRight.set_deferred("disabled", true)
	$PlayerMap/PlayerCamera.offset = Vector2(0,-80)
	$FightCamera.enabled = false
	$PlayerMap/PlayerCamera.reset_physics_interpolation()
	$PlayerMap/PlayerCamera.enabled = true
	$PlayerMap.bossMovement = false
	$FightAnimation.play('fight_end')


func _on_lamp_switch_1_body_entered(body: Node2D) -> void:
	if body == $PlayerMap:
		$BossCaveMap/WallLamp.switchOn()
		$BossCaveMap/WallLamp2.switchOn()


func _on_lamp_switch_2_body_entered(body: Node2D) -> void:
	if body == $PlayerMap:
		$BossCaveMap/WallLamp3.switchOn()
		$BossCaveMap/WallLamp4.switchOn()


func _on_lamp_switch_3_body_entered(body: Node2D) -> void:
	if body == $PlayerMap:
		$BossCaveMap/WallLamp5.switchOn()
		$BossCaveMap/WallLamp6.switchOn()


func _on_cpu_boss_cpu_killed() -> void:
	$PlayerMap/DialogueAction.visible = false
	$CaveExitArea/CollisionShape2D.disabled = false
	$PlayerMap.shakeGround(3,2)
	await get_tree().create_timer(3.0).timeout
	$RAMGained.showItem()
	$BossBlockade.enabled = false


func _on_cpu_boss_cpu_spared() -> void:
	$PlayerMap/DialogueAction.visible = false
	$CaveExitArea/CollisionShape2D.disabled = false
	await get_tree().create_timer(3.0).timeout
	$CPUGained.showItem()
	$BossBlockade.enabled = false


func _on_pause_menu_visibility_changed() -> void:
	if !$PlayerMap/PauseMenu.visible and $GameOverScreen.visible:
		$GameOverScreen/Panel/RestartButton.grab_focus()


func _on_door_action_enter_action(ID: int) -> void:
	if ID == Globals.DOORID.BOSS_EXIT:
		Globals.caveExit = true
		$PlayerMap/DoorAction.visible = false
		$PlayerMap/TransitionAnimation.play("trans_in")
		Globals.PLAYER_IN_DIALOGUE = true
		await get_tree().create_timer(1.0).timeout
		get_tree().change_scene_to_packed(mainScene)


func _on_cave_exit_area_body_entered(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/DoorAction._on_door_action_area_entered(Globals.DOORID.BOSS_EXIT)


func _on_cave_exit_area_body_exited(body: Node2D) -> void:
	if body == $PlayerMap:
		$PlayerMap/DoorAction._on_door_action_area_exited()

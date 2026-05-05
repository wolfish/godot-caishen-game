extends Node2D

@export var spawnMarker: Marker2D
@export var speed: float = 80.0
@export var flip: bool = false
@export var orchardTree: OrchardTree

var moving: bool = false
var returning: bool = false
var playerInArea: bool = false
var origin: Vector2
var duringOrchardAction: bool = false

func _ready() -> void:
	origin = global_position
	$StarlingSprite.flip_h = flip
	orchardTree.connect('treeDead', _on_treeDead)
	Globals.orchardActionStarted.connect(func(): duringOrchardAction = true)
	Globals.orchardActionEnded.connect(_on_treeDead)
	Globals.orchardTimeEnded.connect(_on_treeDead)


func _physics_process(delta: float) -> void:
	if not moving:
		return
	if $NavigationAgent2D.is_navigation_finished():
		moving = false
		if returning:
			returning = false
			visible = true
			$RunningSound.stop()
			$IdleSoundTimer.start(randf_range(1.0, 3.0))
			$StarlingSprite.play("idle")
			orchardTree.addCrow(1)
			playerInArea = $ScareArea.overlaps_body(Globals.playerInstance)
		else:
			visible = false
			$RespawnTimer.start(randf_range(10.0, 20.0))
		return
	var next_pos: Vector2 = $NavigationAgent2D.get_next_path_position()
	var direction: Vector2 = next_pos - global_position
	if direction.x != 0:
		$StarlingSprite.flip_h = direction.x < 0
	global_position += direction.normalized() * speed * delta


func crowRun() -> void:
	playerInArea = false
	$NavigationAgent2D.target_position = spawnMarker.global_position
	$StarlingSprite.play("flying")
	moving = true
	returning = false
	$IdleSoundTimer.stop()
	$RunningSound.play()
	orchardTree.removeCrow(1)


func _process(_delta: float) -> void:
	if playerInArea and not moving and duringOrchardAction and Input.is_action_just_pressed("map_action"):
		crowRun()


func _on_scare_area_body_entered(body: Node2D) -> void:
	if body == Globals.playerInstance and not moving:
		playerInArea = true


func _on_scare_area_body_exited(body: Node2D) -> void:
	if body == Globals.playerInstance:
		playerInArea = false


func _on_respawn_timer_timeout() -> void:
	if orchardTree.health <= 0 or !Globals.orchardInProgress: return
	global_position = spawnMarker.global_position
	$NavigationAgent2D.target_position = origin
	$StarlingSprite.play("flying")
	moving = true
	returning = true
	visible = true
	$RunningSound.play()


func _on_idle_sound_timer_timeout() -> void:
	$IdleSound.play()
	$IdleSoundTimer.start(randf_range(1.0, 3.0))


func _on_treeDead() -> void:
	crowRun()


func _on_visibility_changed() -> void:
	if not visible and not Globals.orchardInProgress:
		queue_free()

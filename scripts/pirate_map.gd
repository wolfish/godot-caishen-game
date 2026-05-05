extends StaticBody2D

@export var playerNode: CharacterBody2D

func _ready() -> void:
	$FlagSquare/Seesaw.player = playerNode
	$FlagSquare/Seesaw2.player = playerNode
	$Main/Seesaw.player = playerNode
	for i in range(9):
		if !i: continue
		$Main.get_node('Seesaw' + str(i+1)).player = playerNode
	$CloudSpawner/CloudSpawnTimer.start()


func _on_gulls_timer_timeout() -> void:
	$Effects/Gulls1.play()
	$Effects/Gulls2.play()
	$Effects/GullsTimer.wait_time = randf_range(5.0,10.0)

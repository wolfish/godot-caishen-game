extends Node2D


func _ready() -> void:
	randomize()
	Globals.CURRENT_MUSIC = $MapMusic
	Globals.currentArea = Globals.MAP_AREA.CENTER


func _on_snow_area_music_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		$SnowAnimation.play('snow_fade_in')
		Globals.playerInstance.get_node('ColdBreathTimer').start()
		Globals.changeArea(Globals.MAP_AREA.NORTH)


func _on_map_area_music_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		if Globals.currentArea == Globals.MAP_AREA.NORTH:
			Globals.playerInstance.get_node('ColdBreathTimer').stop()
			$SnowAnimation.play('snow_fade_out')
		Globals.changeArea(Globals.MAP_AREA.CENTER)


func _on_gulls_timer_timeout() -> void:
	$GullsAudio.play()
	$GullsAudio2.play()
	$GullsTimer.wait_time = randf_range(5.0,10.0)

extends Node2D

const musicMap = preload('res://sound/music/map.ogg')
const musicSnow = preload('res://sound/music/Snowland.ogg')
const musicForest = preload('res://sound/music/TheForest.ogg')
const musicDesert = preload('res://sound/music/desert.ogg') 

var musicFadeDuration: float = 0.3
var fadeTime: float = 0.0
var topVolume: float = 0.0
var lowVolume: float = -40.0
var fadeOut: bool = false
var fadeIn: bool = false
var nextSong: AudioStream = null

var streamsWarm: Array[AudioStream] = []
var warmIndex: int = 0


func _ready() -> void:
	randomize()
	Globals.CURRENT_MUSIC = $MapMusic
	Globals.currentArea = Globals.MAP_AREA.CENTER
	streamsWarm = [musicMap, musicSnow, musicForest, musicDesert]
	prewarmNextStream()


func _process(delta: float) -> void:
	if fadeOut:
		fadeTime += delta
		var t = clamp(fadeTime / musicFadeDuration, 0.0, 1.0)
		$MapMusic.volume_db = lerp(topVolume, lowVolume, t)
		if t >= 1.0:
			fadeOut = false
			$MapMusic.stream = nextSong
			$MapMusic.play()
			fadeTime = 0.0
			fadeIn = true

	if fadeIn:
		fadeTime += delta
		var t = clamp(fadeTime / musicFadeDuration, 0.0, 1.0)
		$MapMusic.volume_db = lerp(lowVolume, topVolume, t)
		if t >= 1.0:
			fadeIn = false
			fadeTime = 0.0


func _on_map_music_finished() -> void:
	$MapMusic.play()


func prewarmNextStream() -> void:
	if warmIndex >= streamsWarm.size():
		return
	var stream = streamsWarm[warmIndex]
	var temp = AudioStreamPlayer.new()
	temp.stream = stream
	temp.volume_db = -100
	add_child(temp)
	temp.play()
	temp.stop()
	temp.queue_free()
	warmIndex += 1
	call_deferred("prewarmNextStream")


func changeMusic(nextMusic: AudioStream) -> void:
	if $MapMusic.stream != nextMusic:
		nextSong = nextMusic
		fadeOut = true
		return


func _on_snow_area_music_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		$SnowAnimation.play('snow_fade_in')
		Globals.playerInstance.get_node('ColdBreathTimer').start()
		Globals.changeArea(Globals.MAP_AREA.NORTH)
		changeMusic(musicSnow)


func _on_map_area_music_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		if Globals.currentArea == Globals.MAP_AREA.NORTH:
			Globals.playerInstance.get_node('ColdBreathTimer').stop()
			$SnowAnimation.play('snow_fade_out')
		Globals.changeArea(Globals.MAP_AREA.CENTER)
		changeMusic(musicMap)


func _on_forest_area_music_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		Globals.changeArea(Globals.MAP_AREA.EAST)
		changeMusic(musicForest)


func _on_desert_area_music_body_entered(body: Node2D) -> void:
	if body.name == "PlayerMap":
		Globals.changeArea(Globals.MAP_AREA.WEST)
		changeMusic(musicDesert)


func _on_gulls_timer_timeout() -> void:
	$GullsAudio.play()
	$GullsAudio2.play()
	$GullsTimer.wait_time = randf_range(5.0,10.0)

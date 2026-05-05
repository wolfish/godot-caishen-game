extends Node2D


func _ready() -> void:
	Globals.CURRENT_MUSIC = $WoodenHouseMusic


func _on_wooden_house_music_finished() -> void:
	$WoodenHouseMusic.play()


func hideGold() -> void:
	$FloorDecor/Gold.visible = false
	$FloorDecor/Gold.enabled = false

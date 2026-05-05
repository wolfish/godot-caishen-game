extends Node2D

const CLOUD_MAX_SPEED: float = 60.0
const CLOUD_DIRS: Array[String] = ["Frosty", "Gloomy", "Pale", "Sunny"]
const CLOUD_NUMBERS: Array[int] = [2, 5, 7, 10, 21, 23, 25, 27, 31, 43]


func _on_cloud_spawn_timer_timeout() -> void:
	var marker: Marker2D = get_node("CloudSpawn%d" % randi_range(1, 8))
	var dir: String = CLOUD_DIRS[randi() % CLOUD_DIRS.size()]
	var number: int = CLOUD_NUMBERS[randi() % CLOUD_NUMBERS.size()]

	var cloud: TextureRect = TextureRect.new()
	cloud.texture = load("res://sprites/clouds/%s/Cloud-%d.png" % [dir, number])
	cloud.position = marker.position
	cloud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cloud)

	var speed: float = randf_range(10.0, CLOUD_MAX_SPEED)
	var duration: float = (marker.position.x + 200.0) / speed

	var tween: Tween = create_tween()
	tween.tween_property(cloud, "position:x", -200.0, duration)
	tween.tween_callback(cloud.queue_free)

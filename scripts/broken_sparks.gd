extends Node2D

const timeMin: float = 3.0
const timeMax: float = 8.0


func startEffect() -> void:
	$BrokenSparksTimer.start()


func _on_broken_sparks_timer_timeout() -> void:
	$CPUParticles2D.emitting = true
	$AudioStreamPlayer2D.play()
	$BrokenSparksTimer.start(randf_range(timeMin, timeMax))

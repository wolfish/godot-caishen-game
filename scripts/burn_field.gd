extends Node2D

signal burnDone

func _on_animation_finished(anim_name: StringName) -> void:
	burnDone.emit()
	self.queue_free()

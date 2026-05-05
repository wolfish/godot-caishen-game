extends CanvasLayer

@export var notifyText: String
@export var notifyColor: notifyColorEnum
@export var longer: bool = false

enum notifyColorEnum {
	NEGATIVE,
	POSITIVE
}

const labelColor = {
	notifyColorEnum.NEGATIVE: Color('dc3545'),
	notifyColorEnum.POSITIVE: Color('28a745')
}

func _ready() -> void:
	$PlayerNotifyLabel.add_theme_color_override("default_color", labelColor[notifyColor])
	$PlayerNotifyLabel.clear()
	$PlayerNotifyLabel.append_text(notifyText)
	if longer:
		$PlayerNotifyAnimation.play("longer_snh")
	else:
		$PlayerNotifyAnimation.play("show_n_hide")


func _on_animation_finished(anim_name: StringName) -> void:
	if is_instance_valid(self):
		self.queue_free()

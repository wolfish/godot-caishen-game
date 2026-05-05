extends CanvasLayer

@export var itemType: Globals.BIG_ITEM
@export var itemName: String

var stateHidden: bool = true


func _ready() -> void:
	$ItemName.clear()
	$ItemName.append_text(itemName)
	$ItemTexture.texture = CpuData.itemImages[itemType]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("map_action") and !stateHidden:
		$HideTimer.stop()
		hideItem()


func showItem() -> void:
	$RevealAnimation.play('show')
	$HideTimer.start()


func hideItem() -> void:
	stateHidden = true
	$LightAnimation.stop()
	$RevealAnimation.play('hide')


func _on_hide_timer_timeout() -> void:
	hideItem()


func _on_reveal_animation_animation_finished(anim_name: StringName) -> void:
	if anim_name == 'show':
		stateHidden = false
		$ItemGainedSound.play()
		$LightAnimation.play('item_shine')

extends CanvasLayer

@export var tree1: OrchardTree
@export var tree2: OrchardTree
@export var tree3: OrchardTree
@export var tree4: OrchardTree
@export var tree5: OrchardTree
@export var tree6: OrchardTree
@export var tree7: OrchardTree
@export var tree8: OrchardTree

var remainingSeconds: int = 120


func _enter_tree() -> void:
	$TreeIcons/TreeIcon1.orchardTree = tree1
	$TreeIcons/TreeIcon2.orchardTree = tree2
	$TreeIcons/TreeIcon3.orchardTree = tree3
	$TreeIcons/TreeIcon4.orchardTree = tree4
	$TreeIcons/TreeIcon5.orchardTree = tree5
	$TreeIcons/TreeIcon6.orchardTree = tree6
	$TreeIcons/TreeIcon7.orchardTree = tree7
	$TreeIcons/TreeIcon8.orchardTree = tree8


func presentGood() -> void:
	for i in range(8):
		$TreeIcons.get_node('TreeIcon' + str(i+1)).setColor('good')


func presentBad() -> void:
	for i in range(8):
		$TreeIcons.get_node('TreeIcon' + str(i+1)).setColor('bad')


func presentMedium() -> void:
	for i in range(8):
		$TreeIcons.get_node('TreeIcon' + str(i+1) + '/Sprite2D').texture = $TreeIcons.get_node('TreeIcon' + str(i+1)).normalIcon
		$TreeIcons.get_node('TreeIcon' + str(i+1)).setColor('medium')


func presentDead() -> void:
	for i in range(8):
		$TreeIcons.get_node('TreeIcon' + str(i+1))._on_tree_death()


func resetVisibility() -> void:
	$HUDAnimation.stop()
	$OrchardTime.visible = false
	$TreeIcons.visible = false


func showAll() -> void:
	presentMedium()
	$OrchardTime.visible = true
	$TreeIcons.visible = true


func _on_orchard_timer_timeout() -> void:
	remainingSeconds -= 1
	if remainingSeconds == 0:
		Globals.orchardTimeEnded.emit()
	var formatted: String = "%02d:%02d" % [remainingSeconds / 60, remainingSeconds % 60]
	if remainingSeconds <= 0:
		$OrchardTime.text = formatted
		$OrchardTimer.stop()
	elif remainingSeconds <= 15:
		if remainingSeconds == 15:
			$LastSeconds.play()
		if remainingSeconds <= 5 and remainingSeconds > 0:
			$ClockTick.play()
		$OrchardTime.text = "[shake]%s[/shake]" % formatted
	else:
		$OrchardTime.text = formatted

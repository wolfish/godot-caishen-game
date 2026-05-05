extends Node2D

@export var orchardTree: OrchardTree

const outlineColor = {
	'bad': Color('da0000'),
	'medium': Color('f1bd00'),
	'good': Color('62bf00'),
	'clean': Color(0,0,0,0)
}

const normalIcon: Texture = preload('res://sprites/orchard/tree_icon.png')
const deadIcon: Texture = preload('res://sprites/orchard/tree_icon_dead.png')


func _ready() -> void:
	orchardTree.connect('treeDead', _on_tree_death)
	orchardTree.connect('treeChangeState', _on_tree_change_state)


func setColor(c: String) -> void:
	$Sprite2D.material.set_shader_parameter('color', outlineColor[c])


func _on_tree_death() -> void:
	setColor('clean')
	$Sprite2D.texture = deadIcon
	$TreeIconAnimation.play('blink')


func _on_tree_change_state(state: String) -> void:
	match state:
		'attacked':
			if orchardTree.health == 2:
				setColor('medium')
			elif orchardTree.health == 1:
				setColor('bad')
		'safe':
			setColor('good')

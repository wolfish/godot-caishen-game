@tool
extends AnimatableBody2D

@export var itemType: Globals.ITEMS
@export var itemName: String

signal ItemActionAreaEnter(ItemID: Globals.ITEMS)
signal ItemActionAreaExit(ItemID: Globals.ITEMS)

var currentItemType: Globals.ITEMS

func _ready() -> void:
	setItemSprite()
	$ItemLabelLayer/ItemLabel.clear()
	$ItemLabelLayer/ItemLabel.append_text('[wave freq=8 amp=12][center]' + itemName + '[/center][/wave]')
	if !Engine.is_editor_hint() and Globals.itemsPicked.has(itemType):
		pickItem()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		if currentItemType != itemType:
			setItemSprite()


func setItemSprite() -> void:
	currentItemType = itemType
	match itemType:
		Globals.ITEMS.SHOVEL:
			$ItemSprite.animation = 'shovel'
		Globals.ITEMS.TRASH_BOTTLE_BEER:
			$ItemSprite.animation = 'trash_bottle_beer'
		Globals.ITEMS.TRASH_BOTTLE_SOFT:
			$ItemSprite.animation = 'trash_bottle_soft'
		Globals.ITEMS.TRASH_BOTTLE_WATER:
			$ItemSprite.animation = 'trash_bottle_water'
		Globals.ITEMS.TRASH_CAN_BIG:
			$ItemSprite.animation = 'trash_can_big'
		Globals.ITEMS.TRASH_CAN_SMALL:
			$ItemSprite.animation = 'trash_can_small'
		Globals.ITEMS.TRASH_CUP:
			$ItemSprite.animation = 'trash_cup'
		Globals.ITEMS.TRASH_MUG:
			$ItemSprite.animation = 'trash_mug'
		Globals.ITEMS.TRASH_PIZZA:
			$ItemSprite.animation = 'trash_pizza'
		Globals.ITEMS.TRASH_SODA:
			$ItemSprite.animation = 'trash_soda'
		Globals.ITEMS.TRASH_BAG:
			$ItemSprite.animation = 'trash_bag'
		Globals.ITEMS.PIRATE_FLAG:
			$ItemSprite.animation = 'pirate_flag'
			$ItemSprite.play("pirate_flag")
		Globals.ITEMS.PIRATE_TOP:
			$ItemSprite.visible = false


func _on_item_action_area_body_entered(body: Node2D) -> void:
	if body != Globals.playerInstance:
		return
	$ItemLabelAnimation.play("label_fade_in")
	ItemActionAreaEnter.emit(itemType)


func _on_item_action_area_body_exited(body: Node2D) -> void:
	if body != Globals.playerInstance:
		return
	$ItemLabelAnimation.play("label_fade_out")
	ItemActionAreaExit.emit(itemType)


func dropItem() -> void:
	self.visible = true
	$ItemActionArea.monitoring = true


func pickItem() -> void:
	if !Globals.itemsPicked.has(itemType):
		Globals.itemsPicked[itemType] = true
	self.visible = false
	$ItemActionArea.monitoring = false


func _on_prompt_pickup_action(ID: int) -> void:
	if ID == itemType:
		$PickupSound.play()
		pickItem()
		match ID:
			Globals.ITEMS.SHOVEL:
				Globals.playerShovel = true
			Globals.ITEMS.PIRATE_FLAG:
				Globals.pirateFlag = true
			Globals.ITEMS.PIRATE_TOP:
				Globals.pirateFlagDone = true
				Globals.pirateFlagHang.emit()
			Globals.ITEMS.TRASH_BOTTLE_BEER,Globals.ITEMS.TRASH_BOTTLE_SOFT,Globals.ITEMS.TRASH_BOTTLE_WATER,\
			Globals.ITEMS.TRASH_CAN_BIG,Globals.ITEMS.TRASH_CAN_SMALL,Globals.ITEMS.TRASH_CUP,Globals.ITEMS.TRASH_MUG,\
			Globals.ITEMS.TRASH_PIZZA,Globals.ITEMS.TRASH_SODA,Globals.ITEMS.TRASH_BAG:
				Globals.trashPicked += 1
				if Globals.trashPicked >= Globals.maxTrash and !Globals.cpuKilled and !Globals.cpuSpared:
					Globals.workDone += 1
					await get_tree().create_timer(0.8).timeout
					Globals.trashFinished.emit()

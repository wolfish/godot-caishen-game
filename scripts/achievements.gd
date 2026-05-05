extends CanvasLayer

func _ready() -> void:
	Globals.loadAchievements()
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.GAME_STARTED):
		showAchievement(%GAME_STARTED)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.BEACH_CLEANER):
		showAchievement(%BEACH_CLEANER)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.PIRATE_MASTER):
		showAchievement(%PIRATE_MASTER)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.CROW_MASTER):
		showAchievement(%CROW_MASTER)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.MAIN_BOSS):
		showAchievement(%MAIN_BOSS)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.PET_WARTHOG):
		showAchievement(%PET_WARTHOG)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.BAD_ENDING):
		showAchievement(%BAD_ENDING)
	if Globals.hasAchievement(Globals.ACHIEVEMENTS.GOOD_ENDING):
		showAchievement(%GOOD_ENDING)


func showAchievement(node: HBoxContainer) -> void:
	node.modulate.a = 1.0
	node.get_node("AchievementIcon/Firework1").visible = true
	node.get_node("AchievementIcon/Firework2").visible = true


func hideAchievement(node: HBoxContainer) -> void:
	node.modulate.a = 0.7
	node.get_node("AchievementIcon/Firework1").visible = false
	node.get_node("AchievementIcon/Firework2").visible = false


func _input(event: InputEvent) -> void:
	if not self.visible:
		return
	var scrollBar: VScrollBar = $PanelContainer/VBoxContainer/ScrollContainer.get_v_scroll_bar()
	if event.is_action_pressed("ui_down", true):
		scrollBar.value += 40
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up", true):
		scrollBar.value -= 40
		get_viewport().set_input_as_handled()


func _on_close_button_pressed() -> void:
	self.visible = false


func _on_visibility_changed() -> void:
	if self.visible:
		$PanelContainer/VBoxContainer/HBoxContainer/ClearAchievementsButton.grab_focus()


func _on_clear_achievements_button_pressed() -> void:
	$AchievementClearConfirmation.visible = true


func _on_achievement_clear_confirmation_rejected(action: int) -> void:
	$AchievementClearConfirmation.visible = false
	$PanelContainer/VBoxContainer/HBoxContainer/ClearAchievementsButton.grab_focus()


func _on_achievement_clear_confirmation_confirmed(action: int) -> void:
	if FileAccess.file_exists("user://achievements.dat"):
		var dir = DirAccess.open('user://')
		dir.remove('user://achievements.dat')

	hideAchievement(%GAME_STARTED)
	hideAchievement(%BEACH_CLEANER)
	hideAchievement(%PIRATE_MASTER)
	hideAchievement(%CROW_MASTER)
	hideAchievement(%MAIN_BOSS)
	hideAchievement(%PET_WARTHOG)
	hideAchievement(%BAD_ENDING)
	hideAchievement(%GOOD_ENDING)

	$AchievementClearConfirmation.visible = false

extends CanvasLayer

var achievementType: Globals.ACHIEVEMENTS

func _ready() -> void:
	$AchievementPlayer.play()
	%AchievementTitle.clear()
	%AchievementText.clear()
	match achievementType:
		Globals.ACHIEVEMENTS.BEACH_CLEANER:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/seashell.png')
			%AchievementTitle.append_text('ECO ACTIVIST')
			%AchievementText.append_text('You cleaned the beach of trash')
		Globals.ACHIEVEMENTS.GAME_STARTED:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/fireball.png')
			%AchievementTitle.append_text('DESCENT')
			%AchievementText.append_text('You appeared to help the village')
		Globals.ACHIEVEMENTS.MAIN_BOSS:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/face.png')
			%AchievementTitle.append_text('GENERATIVE NIGHTMARE')
			%AchievementText.append_text('You defeated the main boss')
		Globals.ACHIEVEMENTS.PET_WARTHOG:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/pet_warthog.png')
			%AchievementTitle.append_text('PRIORITIES')
			%AchievementText.append_text('You pet the warthog before finishing the story')
		Globals.ACHIEVEMENTS.BAD_ENDING:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/bad_ending.png')
			%AchievementTitle.append_text('FREEDOM')
			%AchievementText.append_text('You freed the village from AI')
		Globals.ACHIEVEMENTS.GOOD_ENDING:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/good_ending.png')
			%AchievementTitle.append_text('SYNERGY')
			%AchievementText.append_text('You established cooperation with the AI')
		Globals.ACHIEVEMENTS.CROW_MASTER:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/crow_master.png')
			%AchievementTitle.append_text('AIRHORN MASTER')
			%AchievementText.append_text('You saved most of the trees in the orchard')
		Globals.ACHIEVEMENTS.PIRATE_MASTER:
			%AchievementIcon.texture = load('res://sprites/ui/achievments/pirate_master.png')
			%AchievementTitle.append_text('REAL PIRATE')
			%AchievementText.append_text('You raised the flag in under 30 seconds')
	$AchievementAnimation.play('achievement_show')


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "achievement_show":
		$AchievementTimer.start()
	if anim_name == "achievement_hide":
		if is_instance_valid(self):
			self.queue_free()


func _on_achievement_timer_timeout() -> void:
	$AchievementAnimation.play('achievement_hide')

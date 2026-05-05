extends Node

signal achievementGranted(achievement: ACHIEVEMENTS)
signal areaChanged(area: MAP_AREA)
signal ProjectileHitCPU(screen: int)
signal orchardActionStarted
signal orchardActionEnded
signal orchardFailedTrees
signal orchardTimeEnded
signal openCPUGate
signal petWarthog
signal controllerConnectionChanged(connected: bool)
signal epilogueEnd
signal trashFinished
signal shakeEpilogueCamera(magnitude: float, speed: float)
signal pirateFlagHang
signal pirateStart
signal pirateLost
signal pirateZoomOnLadder
signal pirateZoomOnPlayer
signal pirateDisableLadder
signal cannonHitPlayer
signal chestOpen
signal dialogueStarted
signal dialogueEnded

enum ACTION_TYPE {
	DIALOGUE,
	ENTER,
	INTERACT,
	PICKUP,
	DIG,
	HONK
}

enum NPCID {
	MASTER,
	GUARD_WOODS,
	GUARD_SNOW1,
	GUARD_SNOW2,
	GUARD_DESERT,
	WARTHOG,
	EXCHANGER,
	CPU_BOSS,
	ORCHARD,
	PIRATE,
	NONE = 999
}

enum DOORID {
	HOUSE_ENTER,
	HOUSE_EXIT,
	LIVINGROOM_ENTER,
	LIVINGROOM_EXIT,
	BEDROOM_ENTER,
	BEDROOM_EXIT,
	UPSTAIRS_ENTER,
	UPSTAIRS_EXIT,
	BOSS_ENTER,
	BOSS_EXIT,
	PIRATE_ENTER,
	PIRATE_EXIT
}

enum CONFIRM_ACTION {
	RESET,
	OPTIONS_RESET,
	AI_BATTLE,
	SKIP_INTRO,
	CLEAR_ACHIEVEMENTS,
	EPILOGUE
}

enum ITEMS {
	SHOVEL,
	TRASH_BOTTLE_BEER,
	TRASH_BOTTLE_SOFT,
	TRASH_BOTTLE_WATER,
	TRASH_PIZZA,
	TRASH_CAN_SMALL,
	TRASH_CAN_BIG,
	TRASH_MUG,
	TRASH_CUP,
	TRASH_SODA,
	TRASH_BAG,
	PIRATE_FLAG,
	PIRATE_TOP
}

enum BIG_ITEM {
	RAM,
	CPU,
	SHOVEL
}

enum ACHIEVEMENTS {
	BEACH_CLEANER,
	WOLF_STATUE,
	MAIN_BOSS,
	GAME_STARTED,
	BAD_ENDING,
	GOOD_ENDING,
	PIRATE_MASTER,
	CROW_MASTER,
	PET_WARTHOG
}

enum ENVIRONMENT_TYPE {
	WOLF_STATUE,
	CHEST_CLOSED,
	CHEST_OPEN,
	GATE
}

enum MAP_AREA {
	CENTER,
	EAST,
	WEST,
	NORTH,
	HOUSE,
	BOSS
}

const maxTrash: int = 10
const achievementsFilePassword: String = Secrets.ACHIEVEMENTS_PASSWORD
const mobileController: PackedScene = preload('res://scenes/mobile_controller.tscn')

var DEBUG: bool = false
var PAUSED: bool = false
var PLAYER_IN_DIALOGUE: bool = true
var PLAYER_PARALYSED: bool = false
var CURRENT_MUSIC: AudioStreamPlayer = null
var CURRENT_MUSIC_POSITION: float = 0.0
var playerDeathcount: int = 0
var currentArea: MAP_AREA
var currentNPC: NPCID = NPCID.NONE
var speakerInstance: NPC = null
var controllerEnabled: bool = false
var screenController: bool = false

var playerShovel: bool = false
var enteredHouse: bool = false
var enteredShip: bool = false
var tinnitusActive: bool = false
var trashPicked: int = 0
var warthogInstance = null
var playerInstance = null
var CPU = null
var CPUName: bool = false
var tinnitusPlayer: AudioStreamPlayer
var allowSkipIntro: bool = false
var gameFinished: bool = false
var introStart: bool = true
var caveExit: bool = false
var stage3Reached: bool = false
var orchardTalked: bool = false

var cpuSpared: bool = false
var cpuKilled: bool = false
var workDone: int = 0
var orchardSaved: bool = false
var orchardFailed: bool = false
var orchardInProgress: bool = false
var livingTrees: int = 8
var gateOpen: bool = false
var gateKeyPicked: bool = false
var warthogPet: bool = false
var pirateSway: bool = true
var pirateFlag: bool = false
var pirateFlagDone: bool = false
var pirateDuringGame: bool = false
var pirateFailed: bool = false
var chestKey: bool = false

var dialogueTopic = {}
var itemsPicked = {}
var playerAchievements = {}
var endingNPC = {}


func _ready() -> void:
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
	checkController()
	if checkMobile():
		controllerEnabled = true
		screenController = true


func checkMobile() -> bool:
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	return false


func checkController() -> void:
	controllerEnabled = Input.get_connected_joypads().size() > 0


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected and device >= 0:
		controllerEnabled = true
		controllerConnectionChanged.emit(controllerEnabled)
		return
	checkController()
	controllerConnectionChanged.emit(controllerEnabled)


func restartDialogueTopic() -> void:
	dialogueTopic = {
		'parish.questAsk': false,
		'parish.intro': false,
		'parish.trashInformed': false,
		'parish.orchardInformed': false,
		'parish.pirateInformed': false,
		'parish.mayorTalked': false,
		'parish.cpuKilled': false,
		'parish.cpuSpared': false,
		'parish.gateOpen': false,
		'parish.gateKey': false,
		'parish.gateKeyLocation': false,
		'parish.finalEnding': false,
		'parish.pirateTalked': false,
		'woodsman.intro': false,
		'woodsman.questAsk': false,
		'woodsman.chest': false,
		'mayor.intro': false,
		'mayor.gateKeyTalked': false,
		'cpu.mayorInformed': false,
		'pirate.about': false,
		'pirate.software': false,
		'pirate.flag': false
	}


func restartGame() -> void:
	restartDialogueTopic()
	workDone = 0
	cpuKilled = false
	cpuSpared = false
	orchardTalked = false
	orchardFailed = false
	orchardSaved = false
	orchardInProgress = false
	introStart = true
	trashPicked = 0
	playerDeathcount = 0
	itemsPicked = {}
	endingNPC = {}
	livingTrees = 8
	stage3Reached = false
	caveExit = false
	enteredHouse = false
	enteredShip = false
	playerShovel = false
	PLAYER_IN_DIALOGUE = false
	PLAYER_PARALYSED = false
	gateOpen = false
	gameFinished = false
	warthogPet = false
	gateKeyPicked = false
	pirateSway = true
	pirateFlag = false
	pirateFlagDone = false
	pirateDuringGame = false
	pirateFailed = false
	chestKey = false


func pauseMusic() -> void:
	CURRENT_MUSIC_POSITION = CURRENT_MUSIC.get_playback_position()
	CURRENT_MUSIC.stop()


func resumeMusic() -> void:
	CURRENT_MUSIC.play(CURRENT_MUSIC_POSITION)


func saveAchievements() -> void:
	var file = FileAccess.open_encrypted_with_pass("user://achievements.dat", FileAccess.WRITE, achievementsFilePassword)
	if file:
		var json_string = JSON.stringify(playerAchievements)
		file.store_string(json_string)
		file.close()


func loadAchievements() -> void:
	if not FileAccess.file_exists("user://achievements.dat"):
		playerAchievements = {}
		return

	var file = FileAccess.open_encrypted_with_pass("user://achievements.dat", FileAccess.READ, achievementsFilePassword)
	if file:
		var json_string = file.get_as_text()
		var result = JSON.parse_string(json_string)
		if result is Dictionary:
			playerAchievements = result


func hasAchievement(achievement: ACHIEVEMENTS) -> bool:
	return playerAchievements.has(str(achievement))


func grantAchievement(achievement: ACHIEVEMENTS) -> void:
	if !playerAchievements.has(str(achievement)):
		playerAchievements[str(achievement)] = true
		achievementGranted.emit(achievement)
		saveAchievements()


func changeArea(area: MAP_AREA) -> void:
	currentArea = area
	areaChanged.emit(area)


func endDialogue() -> void:
	dialogueEnded.emit()
	if speakerInstance != null and speakerInstance.has_method('idleSprite'):
		speakerInstance.idleSprite()
	currentNPC = NPCID.NONE
	PLAYER_IN_DIALOGUE = false
	speakerInstance = null
	await get_tree().create_timer(0.5).timeout
	playerInstance.jumpBlock = false

extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


enum SCREEN {
	MAIN,
	LEFT,
	RIGHT,
	ARMS
}


const SCREEN_COLOR = {
	"GREEN": Color('009c00'),
	"RED": Color('ad2330'),
	"BLUE": Color('2347b9'),
	"YELLOW": Color('ffff2f')
}


const ARM_POSITION = {
	"BOTH_HIDDEN": {
		'%RightArmBone1': -95.0,
		'%RightArmBone2': 180.0,
		'%LeftArmBone1': -120.0,
		'%LeftArmBone2': -150.0
	},
	"BOTH_OUTER_UP": {
		'%RightArmBone1': 20.0,
		'%RightArmBone2': -80.0,
		'%LeftArmBone1': 20.0,
		'%LeftArmBone2': 45.0
	},
	"BOTH_OUTER_DOWN": {
		'%RightArmBone1': 44.0,
		'%RightArmBone2': -80.0,
		'%LeftArmBone1': 0.0,
		'%LeftArmBone2': 37.0
	},
	"BOTH_INNER_DOWN_SHORT": {
		'%RightArmBone1': -265.0,
		'%RightArmBone2': -135.0,
		'%LeftArmBone1': -50.0,
		'%LeftArmBone2': 85.0
	},
	"CAT_EARS": {
		'%RightArmBone1': -105.0,
		'%RightArmBone2': 75.0,
		'%LeftArmBone1': 145.0,
		'%LeftArmBone2': -115.0
	},
	"BOTH_DOWN": {
		'%RightArmBone1': 80.0,
		'%RightArmBone2': 10.0,
		'%LeftArmBone1': -40.0,
		'%LeftArmBone2': -50.0
	},
	"PUNCH_RIGHT": {
		'%RightArmBone1': 105.0,
		'%RightArmBone2': -15.0,
		'%LeftArmBone1': 55.0,
		'%LeftArmBone2': -120.0
	},
	"PUNCH_LEFT": {
		'%RightArmBone1': -5.0,
		'%RightArmBone2': 75.0,
		'%LeftArmBone1': -60.0,
		'%LeftArmBone2': -30.0
	},
	"FIGHT_IDLE": {
		'%RightArmBone1': -10.0,
		'%RightArmBone2': 80.0,
		'%LeftArmBone1': 60.0,
		'%LeftArmBone2': -130.0
	},
	"FLOPPY_ATTACK": {
		'%RightArmBone1': 30.0,
		'%RightArmBone2': 20.0,
		'%LeftArmBone1': 10.0,
		'%LeftArmBone2': -65.0
	},
	"PUNCH_RIGHT_PREPARE": {
		'%RightArmBone1': -18.0,
		'%RightArmBone2': 92.0,
		'%LeftArmBone1': -23.0,
		'%LeftArmBone2': -60.0
	},
	"PUNCH_LEFT_PREPARE": {
		'%RightArmBone1': 66.0,
		'%RightArmBone2': 16.0,
		'%LeftArmBone1': 57.0,
		'%LeftArmBone2': -135.0
	}
}


const CPUEffect = {
	"POWER_ON": preload('res://sound/effect/boss/power_up.ogg'),
	"POWER_OFF": preload('res://sound/effect/boss/power_off.ogg'),
	"LAUGHTER": preload('res://sound/effect/boss/laughter.ogg'),
	"PROCESSING_LOOP": preload('res://sound/effect/boss/processing_loop.ogg'),
	"PROCESSING_START": preload('res://sound/effect/boss/processing_start.ogg'),
	"HUM_LOOP": preload('res://sound/effect/boss/hum_loop.ogg'),
	"DIALTONE": preload('res://sound/effect/boss/dialtone.ogg'),
	"DIAL_SHORT": preload('res://sound/effect/boss/dial_short.ogg'),
	"DIAL_LONG": preload('res://sound/effect/boss/dial_long.ogg'),
	"HISS_LOW": preload('res://sound/effect/boss/hiss_low.ogg'),
	"HISS_HIGH": preload('res://sound/effect/boss/hiss_high.ogg'),
	"WHITE_NOISE": preload('res://sound/effect/boss/white_noise.ogg'),
	"SCRATCH": preload("res://sound/effect/boss/scratch.ogg")
}

const OUTPUT_WIDTH: int = 1200
const OUTPUT_HEIGHT: int = 1100


var EXPRESSION = {
	"MARKET_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'percent'
		}
	},
	"EXTATIC_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'excited'
		}
	},
	"SWEATY_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'sweat'
		}
	},
	"HAPPY_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'smile'
		}
	},
	"SAD_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'sad'
		}
	},
	"TROLL_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'troll'
		}
	},
	"EYE_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'tear'
		}
	},
	"HEART_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'hearth'
		}
	},
	"WINK_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'wink'
		}
	},
	"ANGRY_SINGLE": {
		SCREEN.MAIN: {
			'ascii': 'maw'
		}
	},
	"NORMAL": {
		SCREEN.ARMS: {
			'ascii': 'eye'
		},
		SCREEN.MAIN: {
			'ascii': 'lips'
		}
	},
	"CREEPY_SMILE": {
		SCREEN.ARMS: {
			'ascii': 'eye'
		},
		SCREEN.MAIN: {
			'ascii': 'maw'
		}
	},
	"CRYING": {
		SCREEN.ARMS: {
			'ascii': 'tear'
		},
		SCREEN.MAIN: {
			'ascii': 'sadlips'
		}
	},
	"RAGE": {
		SCREEN.ARMS: {
			'ascii': 'eyeangry'
		},
		SCREEN.MAIN: {
			'ascii': 'mawangry'
		}
	},
	"BORED": {
		SCREEN.ARMS: {
			'ascii': 'bored_eye'
		},
		SCREEN.MAIN: {
			'ascii': 'bored_lips'
		}
	},
	"ATTACK_HAMMER": {
		SCREEN.ARMS: {
			'ascii': 'hammer'
		},
		SCREEN.MAIN: {
			'ascii': 'mawangry'
		}
	},
	"ATTACK_FLOPPY": {
		SCREEN.ARMS: {
			'ascii': 'floppy'
		},
		SCREEN.MAIN: {
			'ascii': 'maw'
		}
	}
}


var itemImages = {
	Globals.BIG_ITEM.RAM: preload('res://sprites/items/ram.png') as Texture2D,
	Globals.BIG_ITEM.CPU: preload('res://sprites/items/cpu_gained.png') as Texture2D
}


func getUserBrowser() -> String:
	if not OS.has_feature("web"):
		return 'system'
	var userAgentResult = JavaScriptBridge.eval("navigator.userAgent;", true)
	if userAgentResult == null:
		return 'unknown'
	var userAgent: String = str(userAgentResult).to_lower()
	if 'duckduckgo' in userAgent:
		return 'duckduckgo'
	elif 'edg' in userAgent or 'edge' in userAgent:
		return 'edge'
	elif 'firefox' in userAgent:
		return 'firefox'
	elif 'chrome' in userAgent:
		return 'chrome'
	elif 'safari' in userAgent:
		return 'safari'
	else:
		return 'unknown'


func loadTextFile(path: String) -> String:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file:
		return file.get_as_text()
	return "Load failed"


func createTextureFromAscii(asciiText: String) -> Texture2D:
	var lines: PackedStringArray = asciiText.split("\n")
	var maxWidth: int = 0
	for line in lines:
		maxWidth = max(maxWidth, line.length())
	var width: int = maxi(maxWidth, 1)
	var height: int = maxi(lines.size(), 1)
	var image: Image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	var texture: ImageTexture
	image.fill(Color(0, 0, 0, 0))
	
	for y in range(lines.size()):
		var line: String = lines[y]
		for x in range(line.length()):
			if line[x] != " ":
				image.set_pixel(x, y, Color(1, 1, 1, 1))
	image.resize(OUTPUT_WIDTH, OUTPUT_HEIGHT, Image.INTERPOLATE_NEAREST)
	
	if OS.has_feature("web"):
		texture = ImageTexture.new()
		texture.set_image(image)
	else:
		texture = ImageTexture.create_from_image(image)
	return texture


func loadAsciiImage(emotion: String) -> void:
	for screen in EXPRESSION[emotion]:
		var screenData = EXPRESSION[emotion][screen]
		if screenData.has('ascii'):
			var asciiFile: String = 'res://ascii/boss/' + screenData['ascii'] + '.txt'
			var fileContent: String = loadTextFile(asciiFile)
			if fileContent != "Load failed":
				screenData['texture'] = createTextureFromAscii(fileContent)


func loadAllAsciiFiles() -> void:
	for emotion in EXPRESSION:
		loadAsciiImage(emotion)

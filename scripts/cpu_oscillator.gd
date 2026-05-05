extends Node2D

const DEFAULT_AMPLITUDE: float = 0.01
const DEFAULT_FREQUENCY: float = 45.0
const MAX_AMPLITUDE: float = 0.25
const SMOOTHING: float = 12.0
const AUDIO_BUS_NAME: String = "CPUSpeak"

var waveMaterial: ShaderMaterial
var currentAmplitude: float = DEFAULT_AMPLITUDE
@onready var cpuSpeakBusIndex: int = AudioServer.get_bus_index(AUDIO_BUS_NAME)


func _ready() -> void:
	waveMaterial = $WaveLine.material as ShaderMaterial
	waveMaterial.set_shader_parameter("wave_amplitude", DEFAULT_AMPLITUDE)
	waveMaterial.set_shader_parameter("wave_frequency", DEFAULT_FREQUENCY)


func _process(delta: float) -> void:
	var peak_db: float = max(
		AudioServer.get_bus_peak_volume_left_db(cpuSpeakBusIndex, 0),
		AudioServer.get_bus_peak_volume_right_db(cpuSpeakBusIndex, 0)
	)
	var peakLinear: float = clamp(db_to_linear(peak_db), 0.0, 1.0)
	if peakLinear > 0.001:
		var targetAmplitude: float = lerp(DEFAULT_AMPLITUDE, MAX_AMPLITUDE, peakLinear)
		currentAmplitude = lerp(currentAmplitude, targetAmplitude * 4, SMOOTHING * delta)
	else:
		currentAmplitude = lerp(currentAmplitude, DEFAULT_AMPLITUDE, SMOOTHING * delta)
		if abs(currentAmplitude - DEFAULT_AMPLITUDE) < 0.0001:
			currentAmplitude = DEFAULT_AMPLITUDE

	waveMaterial.set_shader_parameter("wave_amplitude", currentAmplitude)

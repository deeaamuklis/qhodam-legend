class_name TorchFlicker
extends Node3D
## Subtle flickering light and flame bob for Majapahit village torches.

var _light: OmniLight3D = null
var _flame: Node3D = null
var _base_energy: float = 1.65
var _phase: float = 0.0


func setup(light: OmniLight3D, flame: Node3D) -> void:
	_light = light
	_flame = flame
	_phase = randf() * TAU
	if _light != null:
		_base_energy = _light.light_energy


func _process(delta: float) -> void:
	_phase += delta * 6.5
	var flicker: float = sin(_phase) * 0.14 + cos(_phase * 2.3) * 0.08
	if _light != null:
		_light.light_energy = _base_energy + flicker
	if _flame != null:
		var s: float = 1.0 + flicker * 0.35
		_flame.scale = Vector3(s, 1.0 + absf(flicker) * 0.65, s)

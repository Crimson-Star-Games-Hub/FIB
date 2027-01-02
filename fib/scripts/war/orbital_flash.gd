class_name OrbitalFlash
extends OmniLight3D
## Els canons del Tecnat cremen la rereguarda de la Horda, a l'altra banda de l'horitzó, abans que baixi ningú.

const WHERE := Vector3(10.0, 60.0, -190.0)
const POWER := 14.0


static func burn(parent: Node3D) -> void:
	var light := OrbitalFlash.new()
	light.position = WHERE
	light.omni_range = 260.0
	light.light_color = Color(1.0, 0.82, 0.62)
	light.light_energy = 0.0
	parent.add_child(light)
	var tween := light.create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(light, "light_energy", POWER, 0.12)
	tween.tween_property(light, "light_energy", 0.0, 2.6)
	tween.tween_callback(light.queue_free)

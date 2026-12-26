class_name RanchWindpump
extends Node3D
## **Molí de vent** de la casa ranchera: torre de gelosia (`RA_WaterPump`) amb
## el rodet (`RA_PumpRotor`) muntat al capdamunt, que gira suaument amb el vent.
## El rodet és un node separat perquè pugui girar sense deformar la torre.

const ROTOR_OFFSET := Vector3(0.0, 5.40, 0.16)
const SPIN_SPEED := 0.72
const SPIN_WOBBLE := 0.14

var _rotor: Node3D
var _spin := 0.0
var _time := 0.0


func _ready() -> void:
	# El rodet penja de l'embolcall de la torre: així l'auditoria el compta com
	# una sola peça (prop) i no com dos props encavalcats, i gira amb ell.
	var tower := RanchAssets.spawn(self, "water_pump", Vector3.ZERO, 0.0, 1.0,
		false, "TorreMoliVent")
	if tower == null:
		return
	_rotor = RanchAssets.spawn(tower, "pump_rotor", ROTOR_OFFSET, 0.0, 1.0,
		false, "RodeMoliVent")


func _process(delta: float) -> void:
	_time += delta
	if _rotor == null:
		return
	_spin += (SPIN_SPEED + sin(_time * 0.37) * SPIN_WOBBLE) * delta
	_rotor.rotation.z = _spin


func rotor() -> Node3D:
	return _rotor

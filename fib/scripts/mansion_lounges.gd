class_name MansionLounges
extends RefCounted
## Racons de conversa que omplen les sales grans de la mansió: sofà, butaques,
## taula baixa, catifa i llum. Cap moble d'aquí no porta botí ni tapa portes o
## els recorreguts dels convidats (vegeu `npc_spawner.gd`).

const F1 := 7.0
## [centre de la catifa, gir, llum]
const LOUNGES := [
	[Vector3(-12.0, F1, -24.5), 90.0, true],     # despatx, racó de lectura
	[Vector3(10.0, F1, -15.0), 180.0, true],     # habitació nord
	[Vector3(26.5, F1, -14.5), 180.0, true],     # suite nord-est
	[Vector3(-27.6, F1, 5.0), 180.0, false], [Vector3(-23.0, F1, 21.5), 180.0, true],
	[Vector3(27.6, F1, 5.0), 180.0, false], [Vector3(23.0, F1, 21.5), 180.0, true],
]


static func build(dresser: PropDresser) -> void:
	for spec in LOUNGES:
		_lounge(dresser, spec[0], spec[1], spec[2])
	# Piano de cua del saló de ball, amb el teclat cap a la sala.
	dresser._hero("piano", Vector3(22.0, 0.0, 22.0), 160.0, 1.0, true)
	# Palmeres i consoles de la galeria noble.
	for sx in [-1.0, 1.0]:
		dresser._hero("planter", Vector3(sx * 15.7, F1, -6.7), 20.0, 1.0, true)
		dresser._hero("planter", Vector3(sx * 15.7, F1, 26.7), 70.0, 1.0, true)
		dresser._hero("sofa", Vector3(sx * 10.5, F1, 26.6), 180.0, 1.0, true)


static func _lounge(dresser: PropDresser, center: Vector3, yaw: float, lamp: bool) -> void:
	var turn := Basis(Vector3.UP, deg_to_rad(yaw))
	dresser._rug(center, yaw, 1.05)
	dresser._hero("sofa", center + turn * Vector3(0.0, 0.0, -1.45), yaw, 1.0, true)
	for s in [-1.0, 1.0]:
		dresser._hero("armchair", center + turn * Vector3(s * 1.75, 0.0, 0.75), yaw - s * 115.0, 1.0, true)
	dresser._hero("coffee_table", center, yaw, 1.0, true)
	dresser._hero("books", center + turn * Vector3(-0.30, 0.41, 0.05), yaw + 14.0)
	if lamp:
		var foot := center + turn * Vector3(1.75, 0.0, -1.5)
		dresser._hero("table_lamp", foot, 0.0, 2.35)
		dresser._lamp_on(foot + Vector3(0.0, 1.5, 0.0), 1.7, 8.5)

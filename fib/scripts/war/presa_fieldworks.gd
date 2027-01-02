class_name PresaFieldworks
extends Node3D
## Obra de campanya a la Presa: els sacs del pont, les torres de guaita, la metralladora i les caixes de la
## Confederació, i l'avançada de la Horda a l'altra riba, davant del seu campament (`HordaCamp`). S'aixeca quan les dues parts ja saben que hi haurà
## batalla i es queda després. Aquí només hi ha les coses; qui les serveix ho decideix `PresaBattle`.

const SACK := "KC_MilSacsRecte"
## L'avançada de la Horda, entre la muralla i el riu: [peça, posició, gir en graus].
const CAMP: Array = [
	["HOR_CamionAriete", Vector3(35.6, 5.0, -58.6), 0.0],
	["HOR_CarroGuerra", Vector3(41.0, 5.0, -62.0), 14.0],
	["HOR_BanderaCapote", Vector3(40.4, 5.0, -55.4), 0.0],
	["HOR_TorreBidones", WarBanks.NORTH_TOWER_WEST, 0.0],
	["HOR_TorreBidones", PresaGround.NORTH_TOWER, 0.0],
	["HOR_BanderaCapote", Vector3(-39.6, 5.0, -56.8), 0.0],
	["HOR_HogueraBidon", Vector3(-40.6, 5.0, -66.0), 30.0],
]

var gun: WarMachineGun
## `lloc: torre`.
var towers := {}


func _ready() -> void:
	name = "ObraDeCampanya"
	for i in PresaGround.SACKS.size():
		CityKit.spawn(self, SACK, PresaGround.SACKS[i], 180.0, true)
	for post: StringName in PresaGround.TOWERS:
		towers[post] = WarSniper.place(self, PresaGround.TOWERS[post], PI)
	gun = WarMachineGun.place(self, PresaGround.GUN, PresaGround.GUN_YAW)
	for post: StringName in PresaGround.CRATES:
		WarCrate.place(self, PresaGround.CRATES[post], 90.0 if post == PresaForces.POST_GATES else 0.0)


func raise_camp() -> void:
	if has_node("Campament"):
		return
	var camp := Node3D.new()
	camp.name = "Campament"
	add_child(camp)
	for row: Array in CAMP:
		CityKit.spawn(camp, row[0], row[1], row[2], true)

extends Node3D
## Fa aparèixer uns quants sentinelles enemics a la mansió, repartits com a
## seguretat de la festa: dos flanquegen el monument central, i la resta
## vigilen el saló de ball, la sala de banquets i la zona de servei.

const ENEMY_COUNT := 5

# Configuració de cada sentinella: [posició, nom, PV, mal, tipus, XP, Vaines del cadàver]
const SENTINELS: Array = [
	[Vector3(-6, 0, 9), "Sentinella de Plom", 70.0, 8.0, Attribute.PLOM, 30, 6],
	[Vector3(6, 0, 9), "Sentinella Rovell", 90.0, 11.0, Attribute.ROVELL, 40, 8],
	[Vector3(24, 0, 9), "Sentinella de Voltage", 60.0, 9.0, Attribute.VOLTAGE, 45, 10],
	[Vector3(-24, 0, 9), "Sentinella de Violència", 110.0, 14.0, Attribute.VIOLENCIA, 50, 12],
	[Vector3(-15, 0, -20), "Sentinella vella", 50.0, 6.0, Attribute.PLOM, 20, 4],
]


func _ready() -> void:
	for i in range(ENEMY_COUNT):
		var cfg: Array = SENTINELS[i % SENTINELS.size()]
		_spawn_sentinel(cfg)


func _spawn_sentinel(cfg: Array) -> void:
	var enemy := Enemy.new()
	enemy.setup(cfg[1], cfg[2], cfg[3], cfg[4], cfg[5], cfg[6])
	enemy.position = cfg[0]
	add_child(enemy)

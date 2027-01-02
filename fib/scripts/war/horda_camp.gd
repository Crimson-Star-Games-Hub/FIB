class_name HordaCamp
extends Node3D
## El campament de la Segona Gran Horda fora muralla, al nord de Zaragoza. No hi és al principi del joc: el planten
## quan cau el Control Norte (`EbreFront.camp_raised()`), i d'aquí surten a peu tots els que baixen al riu
## (`PresaGround.CAMP_DOORS`). Amb la Horda hi viu gent i hi forma la colla que atacarà; amb la Confederació,
## qui el vigila el posa `WarOccupation`. Si la Confederació guanya la batalla, queda dret i buit.

const Y := 5.0
## [peça, x, z, gir en graus]. Tres fileres de tendes i dos carrers (z -113 i z -131), amb l'entrada pel camí.
const PIECES: Array = [
	["HOR_Yurta", 29.0, -103.0, 180.0], ["HOR_Yurta", 15.0, -103.0, 180.0], ["KC_MilTenda", 1.0, -104.4, 0.0],
	["HOR_Yurta", -13.0, -103.0, 180.0], ["HOR_Yurta", -27.0, -103.0, 180.0], ["HOR_Yurta", -59.0, -104.0, 180.0],
	["HOR_Yurta", 22.0, -123.0, 0.0], ["KC_MilTenda", -6.0, -122.6, 0.0], ["HOR_Yurta", -20.0, -123.0, 0.0],
	["HOR_Yurta", -34.0, -123.0, 0.0], ["KC_MilTenda", -58.0, -123.0, 0.0],
	["KC_MilTenda", 27.0, -138.6, 0.0], ["HOR_Yurta", 13.0, -139.0, 0.0], ["KC_MilTenda", -14.0, -138.6, 0.0],
	["HOR_Yurta", -28.0, -139.0, 0.0], ["KC_MilTenda", -42.0, -138.6, 0.0],
	# Entrada: la porta de banyes i l'estacada que dona al camí
	["HOR_PuertaCuernos", 39.0, -111.0, 90.0], ["HOR_TotemCascos", 36.0, -104.6, 90.0],
	["HOR_Empalizada", 39.0, -103.6, 90.0], ["HOR_Empalizada", 39.0, -99.6, 90.0], ["HOR_Empalizada", 39.0, -95.6, 90.0],
	# Els dos trams del sud s'encavalquen perquè la palissada tanqui fins al mur de la CdE (z = -87).
	["HOR_Empalizada", 39.0, -92.4, 90.0], ["HOR_Empalizada", 39.0, -89.1, 90.0],
	["HOR_Empalizada", 39.0, -119.0, 90.0], ["HOR_Empalizada", 39.0, -123.0, 90.0], ["HOR_Empalizada", 39.0, -127.0, 90.0],
	["HOR_Empalizada", 39.0, -131.0, 90.0], ["HOR_Empalizada", 39.0, -135.0, 90.0], ["HOR_Empalizada", 39.0, -139.0, 90.0],
	# Carrer de davant
	["HOR_BanderaCapote", 33.0, -117.6, 0.0], ["HOR_SoporteEspadas", 9.0, -106.6, 180.0], ["HOR_BanderaCapote", -44.0, -115.6, 0.0],
	# Carrer de darrere: cuina, gàbies, carros i el toro
	["HOR_JaulaPresos", -34.0, -132.0, 0.0], ["HOR_CarroGuerra", 33.6, -125.0, 180.0], ["HOR_MotoGuerra", 29.6, -131.6, 60.0],
	["HOR_MotoGuerra", 27.4, -130.4, 75.0], ["HOR_ToroChatarra", -56.0, -137.0, 90.0], ["KC_MilCaixes", 1.0, -139.6, 10.0],
	["HOR_CarroGuerra", -38.4, -98.6, 15.0],
]
## El que fa foc: només mentre hi ha algú que l'alimenti.
const FIRES: Array = [
	["HOR_HogueraBidon", 21.0, -113.6, 0.0], ["HOR_HogueraBidon", -7.0, -113.0, 40.0], ["HOR_HogueraBidon", -33.0, -111.4, 80.0],
	["HOR_HogueraBidon", -48.0, -127.0, 20.0], ["HOR_CocinaAsador", 2.0, -130.6, 0.0],
]
const MORTARS := ["HOR_CamionAriete", -2.0, -96.6, 90.0]
## Gent del campament quan el jugador hi és benvingut: volta que fa cadascú, i on mira si no se'n mou.
const LIFE: Array = [
	{"kind": &"horda", "ruta": [Vector3(24.4, 5.1, -111.0)], "gir": 1.1}, {"kind": &"horda", "ruta": [Vector3(17.4, 5.1, -114.6)], "gir": -1.3},
	{"kind": &"horda", "ruta": [Vector3(-3.6, 5.1, -112.0)], "gir": 1.3}, {"kind": &"matador", "ruta": [Vector3(-10.4, 5.1, -114.0)], "gir": -1.3},
	{"kind": &"horda", "ruta": [Vector3(-30.0, 5.1, -113.0), Vector3(-2.0, 5.1, -117.6), Vector3(12.0, 5.1, -110.0)]},
	{"kind": &"horda", "ruta": [Vector3(3.6, 5.1, -127.8)], "gir": 0.4}, {"kind": &"horda", "ruta": [Vector3(-0.6, 5.1, -133.6)], "gir": PI},
	{"kind": &"matador", "ruta": [Vector3(42.0, 5.1, -106.4), Vector3(42.0, 5.1, -118.0)]},
	{"kind": &"horda", "ruta": [Vector3(20.0, 5.1, -130.0), Vector3(-24.0, 5.1, -130.5)]},
	{"kind": &"horda", "ruta": [Vector3(-44.5, 5.1, -98.0), Vector3(-45.6, 5.1, -77.0)]},
]
const WALK := 1.25
const PAUSE := 7.0
const COMPANY := 12

## Els que formen a la vora del camí esperant la banya; els agafa `PresaAssault`.
var company: Array[NPC] = []
var people: Array[NPC] = []


func _ready() -> void:
	name = "CampamentNord"
	for row: Array in PIECES:
		_put(row)
	var lived := EbreFront.camp_lived_in(DialogueManager.flags)
	if lived:
		for row: Array in FIRES:
			_put(row)
		_put(MORTARS)
	if not lived or not bool(DialogueManager.get_flag("marxa_costat_horda", false)):
		return
	for i in LIFE.size():
		var row: Dictionary = LIFE[i]
		var route: Array = row["ruta"]
		_settle(WarFighters.spawn(self, row["kind"], "campament_gent_%d" % i, i, route[0], float(row.get("gir", 0.0)),
			{"persistent_id": &"", "patrol_route": route, "patrol_speed": WALK if route.size() > 1 else 0.0, "patrol_wait": PAUSE}))


func _put(row: Array) -> void:
	CityKit.spawn(self, row[0], Vector3(row[1], Y, row[2]), row[3], true)


func _settle(npc: NPC) -> void:
	if npc != null:
		npc.brother_in_arms = true
		people.append(npc)


## La colla que atacarà amb el jugador forma a la vora del camí. Surt caminant de les tendes si `walking`.
func muster(walking: bool) -> void:
	if not company.is_empty():
		return
	for i in mini(COMPANY, PresaForces.limit(PresaForces.MAX_FRIENDS) - 2):
		var spot := PresaGround.muster_spot(i)
		var way := PresaGround.from_camp(PresaForces.POST_BRIDGE, i)
		var npc := WarFighters.troop(self, &"matador" if i % 5 == 4 else &"horda", "campament_colla_%d" % i, i, way[0] if walking else spot, PI)
		if npc == null:
			continue
		npc.brother_in_arms = true
		company.append(npc)
		if walking:
			npc.gather_at(spot, way.slice(1, 3), 3.2, 0.6, spot, spot + Vector3(0.0, 0.0, 10.0))


## Ara lluita: deixa la formació i passa a mans de la batalla. Buit si ja no en queda cap.
func next_fighter() -> NPC:
	while not company.is_empty():
		var npc: NPC = company.pop_front()
		if is_instance_valid(npc) and not npc.is_dead():
			return npc
	return null

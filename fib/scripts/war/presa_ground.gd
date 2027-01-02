class_name PresaGround
extends RefCounted
## El terreny de la batalla de la Presa, en coordenades de l'escena de
## Zaragoza. La riba esquerra (z negativa) és per on baixa la Horda; la dreta
## (z positiva), la ciutat. Només hi ha dos passos: el Puente de Piedra i la
## passera de l'assut, de dos metres i mig, on s'arriba per
## l'empostissat que la Horda posa damunt la resclosa (`SiegeGangway`). Si es mou la
## maqueta, torneu a passar `tests/test_presa_batalla.gd` i la simulació de
## `tools/presa_batalla_check.gd`.

## Centre, radi i nom visible de cada lloc.
const POSTS := {
	&"pont": {"nom": "Puente de Piedra", "centre": Vector3(46.0, 5.1, -5.0), "radi": 12.0},
	&"comportes": {"nom": "Comportes", "centre": Vector3(-45.3, 5.1, -12.0), "radi": 16.5},
	&"sala": {"nom": "Sala de turbines", "centre": Vector3(-28.2, 5.1, 3.0), "radi": 12.0},
}

## On es planta qui defensa cada lloc. El mig del pont queda lliure: és la línia de tir de la metralladora.
const STANDS := {
	&"pont": [Vector3(44.0, 5.1, -6.5), Vector3(48.2, 5.1, -6.0), Vector3(43.6, 5.1, -2.5), Vector3(48.4, 5.1, -2.5),
		Vector3(43.6, 5.1, 2.6), Vector3(48.8, 5.1, 3.0), Vector3(41.9, 5.1, 2.8), Vector3(50.8, 5.1, 4.6),
		Vector3(47.4, 5.1, 5.8), Vector3(52.0, 5.1, 2.2)],
	&"comportes": [Vector3(-45.3, 5.1, -13.0), Vector3(-45.3, 5.1, -9.5), Vector3(-45.3, 5.1, -6.2),
		Vector3(-45.3, 5.1, -16.5), Vector3(-45.3, 5.1, -20.0), Vector3(-45.3, 5.1, -11.2), Vector3(-45.3, 5.1, -7.8),
		Vector3(-46.8, 5.1, 1.8), Vector3(-43.6, 5.1, 1.8), Vector3(-45.3, 5.1, 3.6)],
	&"sala": [Vector3(-28.2, 5.1, 3.0), Vector3(-25.5, 5.1, 2.5), Vector3(-31.0, 5.1, 2.5),
		Vector3(-23.0, 5.1, 5.5), Vector3(-33.5, 5.1, 5.5), Vector3(-28.2, 5.1, 6.5), Vector3(-21.0, 5.1, 6.2),
		Vector3(-34.5, 5.1, 2.4), Vector3(-26.0, 5.1, 8.6), Vector3(-31.0, 5.1, 8.6)],
}

## Portes de les tendes d'on surt la gent de la Horda cap a cada pas, i el camí fins a la riba: els del pont van pel
## Control Norte, i els de les comportes, per l'esvoranc del mur (`NorthWall`).
const CAMP_DOORS := {
	&"pont": [Vector3(29.0, 5.1, -108.2), Vector3(22.0, 5.1, -117.8), Vector3(15.0, 5.1, -108.2), Vector3(1.0, 5.1, -109.6)],
	&"comportes": [Vector3(-27.0, 5.1, -108.2), Vector3(-34.0, 5.1, -117.8), Vector3(-13.0, 5.1, -108.2), Vector3(-59.0, 5.1, -109.2)],
}
const CAMP_ROAD := {
	&"pont": [Vector3(33.0, 5.1, -111.0), Vector3(44.0, 5.1, -110.5), Vector3(47.0, 5.1, -98.0), Vector3(47.5, 5.1, -84.0)],
	&"comportes": [Vector3(-45.0, 5.1, -106.0), Vector3(-46.0, 5.1, -94.0), Vector3(-46.0, 5.1, -80.0)],
}
## Carrers per on baixa la gent de la ciutat: a llevant i a ponent del Pilar.
const CITY_ROAD := {
	&"pont": [Vector3(43.0, 5.4, 42.0), Vector3(41.5, 5.2, 24.0), Vector3(44.0, 5.1, 10.5)],
	&"comportes": [Vector3(-49.0, 5.4, 39.0), Vector3(-50.3, 5.2, 25.0), Vector3(-50.3, 5.1, 13.0), Vector3(-48.0, 5.1, 9.0), Vector3(-43.0, 5.1, 5.0)],
	&"sala": [Vector3(-49.0, 5.4, 39.0), Vector3(-50.3, 5.2, 25.0), Vector3(-50.3, 5.1, 13.0), Vector3(-46.0, 5.1, 9.0), Vector3(-33.0, 5.1, 9.0)],
}
## Camí de la Horda fins a cada lloc, des de dins de la muralla. El pont es passa fent ziga-zaga entre els sacs.
const MARCH_IN := {
	&"pont": [Vector3(47.6, 5.1, -77.0), Vector3(47.5, 5.1, -71.5), Vector3(46.0, 5.1, -58.0), Vector3(46.0, 5.1, -46.0),
		Vector3(44.4, 5.1, -33.0), Vector3(47.7, 5.1, -25.0), Vector3(44.4, 5.1, -17.0), Vector3(47.7, 5.1, -9.0), Vector3(46.0, 5.1, -3.5)],
	&"comportes": [Vector3(-46.5, 5.1, -69.0), Vector3(-45.9, 5.1, -57.0), Vector3(-45.9, 6.3, -48.0),
		Vector3(-45.7, 5.1, -38.5), Vector3(-45.3, 5.1, -26.0), Vector3(-45.3, 5.1, -12.0)],
	&"sala": [Vector3(-46.5, 5.1, -69.0), Vector3(-45.9, 5.1, -57.0), Vector3(-45.9, 6.3, -48.0),
		Vector3(-45.7, 5.1, -38.5), Vector3(-45.3, 5.1, -2.0), Vector3(-42.0, 5.1, 3.0), Vector3(-31.0, 5.1, 4.0)],
}
## Pel passeig d'un lloc a un altre: com se'n surt i com s'hi entra.
const LEAVE := {
	&"pont": [Vector3(48.4, 5.1, 2.0), Vector3(46.5, 5.1, 9.0), Vector3(34.0, 5.1, 9.0)],
	&"comportes": [Vector3(-45.3, 5.1, -2.0), Vector3(-42.0, 5.1, 3.0)],
	&"sala": [Vector3(-24.0, 5.1, 7.5)],
}
const REACH := {
	&"pont": [Vector3(34.0, 5.1, 9.0), Vector3(46.5, 5.1, 9.0)],
	&"comportes": [Vector3(-42.0, 5.1, 4.0), Vector3(-45.3, 5.1, 0.5)],
	&"sala": [Vector3(-27.0, 5.1, 6.0)],
}
## La metralladora tapa el cap del pont i mira al nord. Per darrere s'hi arriba nedant per sota dels arcs, per les escales del moll.
const GUN := Vector3(46.0, 5.0, 1.6)
const GUN_YAW := PI
## Torres de guaita de la riba de la ciutat: `lloc que cobreix: posició`. Totes miren al riu.
const TOWERS := {&"pont": Vector3(38.5, 5.0, 3.2), &"comportes": Vector3(-52.6, 5.0, 3.8)}
## Torre de bidons del campament de la Horda, i on es posa el tirador que hi puja quan l'assalt s'encalla.
const NORTH_TOWER := Vector3(14.0, 5.0, -56.0)
const NORTH_DECK := Vector3(0.0, 4.35, 1.1)
## Sacs alternats del pont: posició.
const SACKS: Array[Vector3] = [Vector3(44.5, 5.05, -9.0), Vector3(47.5, 5.05, -17.0), Vector3(44.5, 5.05, -25.0), Vector3(47.5, 5.05, -33.0)]
## Caixes de munició i benes de cada lloc.
const CRATES := {&"pont": Vector3(51.0, 5.0, 7.4), &"comportes": Vector3(-41.6, 5.0, 6.6), &"sala": Vector3(-19.6, 5.0, 7.6)}
## Llocs on la Capitana fa l'última resistència.
const LAST_STAND := {&"pont": Vector3(46.0, 5.1, 4.6), &"comportes": Vector3(-45.3, 5.1, -5.0), &"sala": Vector3(-28.2, 5.1, 3.4)}
## On forma la colla del jugador abans d'atacar, a la vora del camí, i per on hi entra.
const HORDA_MUSTER := Vector3(56.0, 5.1, -99.0)
## La banya del campament.
const HORN := Vector3(20.0, 12.0, -100.0)
const MUSTER_ROAD: Array[Vector3] = [Vector3(49.5, 5.1, -95.0), Vector3(47.5, 5.1, -84.0)]
const OFFICER_CDE := Vector3(-36.0, 5.1, 4.5)
const OFFICER_HORDA := Vector3(50.6, 5.1, -95.0)
## En Rejón, abans que hi hagi campament: al camí, amb els carros.
const OFFICER_HORDA_ROAD := Vector3(50.6, 5.1, -131.0)
## Els dos quadres de maniobra de les comportes, a la passera.
const GATE_PANELS: Array[Vector3] = [Vector3(-46.7, 5.1, -4.2), Vector3(-46.7, 5.1, -25.9)]
## Quadre general, dins de la sala de turbines, a la paret de la porta.
const MAIN_PANEL := Vector3(-35.6, 5.1, -1.35)
## El designador del tret orbital, al costat del quadre general, i la palanca que obre les comportes, al quadre de la
## passera més proper a la ciutat.
const DESIGNATOR := MAIN_PANEL + Vector3(2.2, 0.0, -0.4)
const GATE_LEVER := Vector3(-44.9, 5.1, -2.6)
## On es replega la Capitana a la segona fase, pel passeig, segons l'últim lloc que defensava.
const RETREAT := {&"pont": Vector3(4.0, 5.1, 9.0), &"comportes": Vector3(-37.5, 5.1, 5.0), &"sala": Vector3(-28.2, 5.1, 3.4)}
## Al sud d'aquí ja són els carrers de la ciutat.
const CITY_EDGE_Z := 17.0
## L'entrada del pont des de la riba nord, i fins on el camí que hi baixa és recte.
const BRIDGE_HEAD := Vector3(45.2, 5.1, -53.0)
const BRIDGE_ROAD_Z := -62.0
## Al nord d'aquí encara s'ha de passar el riu.
const NORTH_BANK_Z := -50.0
## Per sota d'aquesta cota només hi ha llit de riu.
const DECK_Y := 3.6

static func centre(post: StringName) -> Vector3:
	return POSTS[post]["centre"]


static func post_name(post: StringName) -> String:
	return POSTS[post]["nom"]


static func stand(post: StringName, index: int) -> Vector3:
	var spots: Array = STANDS[post]
	return spots[index % spots.size()]


static func is_at(where: Vector3, post: StringName) -> bool:
	var to: Vector3 = where - centre(post)
	return absf(to.y) < 2.5 and Vector2(to.x, to.z).length() <= float(POSTS[post]["radi"])


## Pas de sortida del campament cap a un lloc: a la sala s'hi va per les comportes.
static func camp_side(post: StringName) -> StringName:
	return &"pont" if post == &"pont" else &"comportes"


## De la porta d'una tenda fins al davant de la muralla, per entrar per `post`.
static func from_camp(post: StringName, index: int) -> Array:
	var doors: Array = CAMP_DOORS[camp_side(post)]
	return [doors[index % doors.size()]] + CAMP_ROAD[camp_side(post)]


## El que queda de camí fins a `target` per a qui encara és a la riba nord: fins al riu no es pot tallar en línia
## recta, que hi ha les tendes i la muralla. Buit si ja ha passat el riu.
static func rest_of_way(from: Vector3, target: StringName) -> Array:
	if from.z > NORTH_BANK_Z:
		return []
	var best: Array = []
	var nearest := INF
	for side: StringName in CAMP_ROAD:
		var road: Array = CAMP_ROAD[side] + march_through(side, target)
		for i in CAMP_ROAD[side].size() + 2:
			var gap := from.distance_squared_to(road[i])
			if gap < nearest:
				nearest = gap
				best = road.slice(i)
	return best


## Camí dels que guardaven la riba nord fins a `post`. Els que són de costat al pont han de fer la volta a la barana:
## si anessin drets al punt següent, s'hi quedarien clavats.
static func from_bank(from: Vector3, post: StringName) -> Array:
	if post == &"pont" and from.z > BRIDGE_ROAD_Z and from.z < NORTH_BANK_Z:
		return [BRIDGE_HEAD] + MARCH_IN[post].slice(3)
	return MARCH_IN[post]


static func from_city(post: StringName) -> Array:
	return CITY_ROAD[post]


## On forma cada un de la colla que espera el senyal.
static func muster_spot(index: int) -> Vector3:
	return HORDA_MUSTER + Vector3(float(index % 4) * 1.7 - 2.6, 0.0, 1.8 * float(index / 4) - 3.6)


## Camí de la Horda fins a un lloc passant per un altre que ja és seu.
static func march_through(post: StringName, target: StringName) -> Array:
	return MARCH_IN[target] if post == target else MARCH_IN[post] + between(post, target)


static func between(from: StringName, to: StringName) -> Array:
	return [] if from == to else LEAVE[from] + REACH[to]


## Camins de la Capitana, un per fase: l'últim lloc, mig passeig i davant de la sala. Tots surten de l'últim lloc; els
## punts que ja s'han passat, `NpcMarch` se'ls salta.
static func captain_stages(post: StringName) -> Array[Array]:
	var last: Vector3 = LAST_STAND[post]
	if post == &"sala":
		return [[last], [last], [last]]
	var back: Array = LEAVE[post] + [RETREAT[post]]
	return [[last], back, back + REACH[&"sala"] + [stand(&"sala", 0)]]


## Un punt a recer dels sacs del pont, a la banda del riu. El primer parapet, a tocar de la metralladora, no compta.
static func behind_sacks(index: int) -> Vector3:
	var sack := SACKS[1 + index / 3 % (SACKS.size() - 1)]
	return sack + Vector3((index % 3 - 1) * 0.75, 0.05, -1.25 - 0.95 * (index / 9 % 2))


## Un punt del lloc per a qui hi arriba: no s'hi amunteguen tots al mig.
static func spread(post: StringName, index: int) -> Vector3:
	return stand(post, index * 3 + 1)

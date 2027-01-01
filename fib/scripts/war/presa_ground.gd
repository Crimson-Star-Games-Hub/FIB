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
	&"pont": {"nom": "Puente de Piedra", "centre": Vector3(46.0, 5.1, -4.0), "radi": 9.0},
	&"comportes": {"nom": "Comportes", "centre": Vector3(-45.3, 5.1, -15.0), "radi": 10.0},
	&"sala": {"nom": "Sala de turbines", "centre": Vector3(-28.2, 5.1, 2.0), "radi": 9.0},
}

## On es planta qui defensa cada lloc.
const STANDS := {
	&"pont": [Vector3(44.0, 5.1, -3.0), Vector3(48.0, 5.1, -3.0), Vector3(46.0, 5.1, 0.0),
		Vector3(43.5, 5.1, 2.5), Vector3(48.5, 5.1, 2.5), Vector3(46.0, 5.1, 4.5), Vector3(43.0, 5.1, 4.0)],
	&"comportes": [Vector3(-45.3, 5.1, -13.0), Vector3(-45.3, 5.1, -9.5), Vector3(-45.3, 5.1, -6.2),
		Vector3(-45.3, 5.1, -16.5), Vector3(-45.3, 5.1, -20.0), Vector3(-45.3, 5.1, -11.2), Vector3(-45.3, 5.1, -7.8)],
	&"sala": [Vector3(-28.2, 5.1, 3.0), Vector3(-25.5, 5.1, 2.5), Vector3(-31.0, 5.1, 2.5),
		Vector3(-23.0, 5.1, 5.5), Vector3(-33.5, 5.1, 5.5), Vector3(-28.2, 5.1, 6.5), Vector3(-20.5, 5.1, 4.5)],
}

## Camí de la Horda fins a cada lloc: el primer punt és d'on surt.
const MARCH_IN := {
	&"pont": [Vector3(46.0, 5.1, -60.0), Vector3(46.0, 5.1, -48.0), Vector3(46.0, 5.1, -16.0)],
	&"comportes": [Vector3(-45.9, 5.1, -62.0), Vector3(-45.9, 5.1, -57.0), Vector3(-45.9, 6.3, -48.0),
		Vector3(-45.7, 5.1, -38.5), Vector3(-45.3, 5.1, -26.0)],
	&"sala": [Vector3(-45.9, 5.1, -62.0), Vector3(-45.9, 5.1, -57.0), Vector3(-45.9, 6.3, -48.0),
		Vector3(-45.7, 5.1, -38.5), Vector3(-45.3, 5.1, -2.0), Vector3(-42.0, 5.1, 3.0), Vector3(-35.0, 5.1, 3.0)],
}
## Camí de la reserva confederada que surt de la ciutat a recuperar un lloc.
const MARCH_OUT := {
	&"pont": [Vector3(20.0, 5.1, 7.0), Vector3(38.0, 5.1, 6.0)],
	&"comportes": [Vector3(0.0, 5.1, 7.0), Vector3(-30.0, 5.1, 8.0), Vector3(-43.0, 5.1, 5.0)],
	&"sala": [Vector3(10.0, 5.1, 7.0), Vector3(-10.0, 5.1, 6.5)],
}
## D'on surt la colla del jugador quan ataca: ell arriba pel Control Norte.
const HORDA_MUSTER := Vector3(46.0, 5.2, -66.0)
const OFFICER_CDE := Vector3(-36.0, 5.1, 4.5)
const OFFICER_HORDA := Vector3(50.0, 5.2, -70.0)
## Els dos quadres de maniobra de les comportes, a la passera.
const GATE_PANELS: Array[Vector3] = [Vector3(-46.7, 5.1, -4.2), Vector3(-46.7, 5.1, -25.9)]
## Quadre general, dins de la sala de turbines, a la paret de la porta.
const MAIN_PANEL := Vector3(-35.6, 5.1, -1.35)
## Per sota d'aquesta cota només hi ha llit de riu.
const DECK_Y := 3.6
## Separació entre els homes d'una colla que marxa en fila.
const FILE_SPACING := 2.2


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


## Punt de sortida del `index`-èsim d'una colla: en fila, mai de costat, que la
## passera no dona per a més.
static func file_spot(route: Array, index: int) -> Vector3:
	var first: Vector3 = route[0]
	var back: Vector3 = (first - (route[1] as Vector3)).normalized()
	return first + back * (FILE_SPACING * index)
